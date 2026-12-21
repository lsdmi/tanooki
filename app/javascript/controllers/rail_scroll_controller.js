import { Controller } from "@hotwired/stimulus"

const EDGE_PX = 4

/** Prev/next controls for a horizontal catalog rail. */
export default class extends Controller {
  static targets = ["scroller", "prev", "next"]

  connect() {
    this.sync = this.sync.bind(this)
    this.scrollerTarget.addEventListener("scroll", this.sync, { passive: true })
    this.resizeObserver = new ResizeObserver(this.sync)
    this.resizeObserver.observe(this.scrollerTarget)
    this.sync()
  }

  disconnect() {
    this.scrollerTarget.removeEventListener("scroll", this.sync)
    this.resizeObserver?.disconnect()
  }

  prev() {
    this.scrollByPage(-1)
  }

  next() {
    this.scrollByPage(1)
  }

  scrollByPage(direction) {
    const scroller = this.scrollerTarget
    const amount = Math.max(Math.round(scroller.clientWidth * 0.85), 180)
    const reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches
    scroller.scrollBy({ left: direction * amount, behavior: reduceMotion ? "auto" : "smooth" })
  }

  sync() {
    const scroller = this.scrollerTarget
    const maxScroll = scroller.scrollWidth - scroller.clientWidth
    const overflow = maxScroll > EDGE_PX

    this.prevTarget.hidden = !overflow || scroller.scrollLeft <= EDGE_PX
    this.nextTarget.hidden = !overflow || scroller.scrollLeft >= maxScroll - EDGE_PX
    this.alignArrows()
  }

  alignArrows() {
    const picture = this.scrollerTarget.querySelector("[data-rail-picture], .book-object")
    if (!picture) return

    const railBox = this.element.getBoundingClientRect()
    const pictureBox = picture.getBoundingClientRect()
    if (pictureBox.height === 0) return

    const top = `${pictureBox.top - railBox.top + pictureBox.height / 2}px`
    this.prevTarget.style.top = top
    this.nextTarget.style.top = top
  }
}
