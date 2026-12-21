import { Controller } from "@hotwired/stimulus"
import { Turbo } from "@hotwired/turbo-rails"

const FADE_MS = 640
const SWIPE_THRESHOLD_PX = 48

/** Arrows, keys, and a horizontal swipe rotate the catalog showcase. */
export default class extends Controller {
  static targets = ["prev", "next"]

  connect() {
    this.rotationId = 0
    this.swipeStartX = null
    this.suppressClick = false
    this.onKeydown = this.onKeydown.bind(this)
    window.addEventListener("keydown", this.onKeydown)
  }

  disconnect() {
    this.rotationId += 1
    window.removeEventListener("keydown", this.onKeydown)
    this.releaseFrame()
  }

  onKeydown(event) {
    if (event.defaultPrevented || event.metaKey || event.ctrlKey || event.altKey) return
    if (!this.focusInside()) return
    if (this.typingTarget(event.target)) return

    if (event.key === "ArrowLeft") {
      event.preventDefault()
      this.prev()
    } else if (event.key === "ArrowRight") {
      event.preventDefault()
      this.next()
    }
  }

  prev() {
    this.rotate(this.prevTarget)
  }

  next() {
    this.rotate(this.nextTarget)
  }

  swipeStart(event) {
    if (event.pointerType === "mouse") return

    this.suppressClick = false
    this.swipePointerId = event.pointerId
    this.swipeStartX = event.clientX
    this.swipeStartY = event.clientY
  }

  swipeEnd(event) {
    if (this.swipeStartX === null || event.pointerId !== this.swipePointerId) return

    const dx = event.clientX - this.swipeStartX
    const dy = event.clientY - this.swipeStartY
    this.swipeCancel()

    if (Math.abs(dx) < SWIPE_THRESHOLD_PX || Math.abs(dx) <= Math.abs(dy)) return

    this.suppressClick = true
    if (dx < 0) this.next()
    else this.prev()
  }

  swipeCancel() {
    this.swipePointerId = null
    this.swipeStartX = null
    this.swipeStartY = null
  }

  guardClick(event) {
    if (!this.suppressClick) return

    event.preventDefault()
    event.stopPropagation()
    this.suppressClick = false
  }

  async rotate(form) {
    if (!form || this.busy) return

    if (this.prefersReducedMotion()) {
      form.requestSubmit()
      return
    }

    const rotationId = ++this.rotationId
    this.busy = true
    this.element.setAttribute("aria-busy", "true")

    try {
      const incoming = await this.fetchStrip(form)
      if (rotationId !== this.rotationId) return
      if (!incoming) {
        form.requestSubmit()
        return
      }

      await this.crossfade(incoming)
      if (rotationId !== this.rotationId) return
      Turbo.cache.clear()
    } catch {
      if (rotationId === this.rotationId) form.requestSubmit()
    } finally {
      if (rotationId === this.rotationId) {
        this.busy = false
        this.element.removeAttribute("aria-busy")
      }
    }
  }

  async fetchStrip(form) {
    const response = await fetch(form.action, {
      method: "POST",
      body: new FormData(form),
      credentials: "same-origin",
      headers: { Accept: "text/html" },
      redirect: "follow"
    })
    if (!response.ok) throw new Error("showcase rotate failed")

    const doc = new DOMParser().parseFromString(await response.text(), "text/html")
    const strip = doc.querySelector(".fictions-showcase-strip")
    return strip ? document.importNode(strip, true) : null
  }

  async crossfade(incoming) {
    const current = this.element.querySelector(".fictions-showcase-strip")
    const frame = current?.parentElement
    if (!current || !frame) throw new Error("showcase strip missing")

    frame.style.height = `${frame.offsetHeight}px`
    incoming.classList.add("is-incoming")
    current.classList.add("is-outgoing")
    current.after(incoming)

    await this.imagesReady(incoming)
    const faded = this.waitForFade(incoming)
    await this.nextFrame()
    frame.classList.add("is-crossfading")
    await faded

    current.remove()
    incoming.classList.remove("is-incoming")
    this.releaseFrame()
  }

  imagesReady(strip) {
    const images = [...strip.querySelectorAll("img")]
    return Promise.all(images.map((image) => this.imageReady(image)))
  }

  imageReady(image) {
    if (image.decode) {
      return image.decode().catch(() => {})
    }
    if (image.complete) return Promise.resolve()

    return new Promise((resolve) => {
      image.addEventListener("load", resolve, { once: true })
      image.addEventListener("error", resolve, { once: true })
    })
  }

  nextFrame() {
    return new Promise((resolve) => {
      requestAnimationFrame(() => requestAnimationFrame(resolve))
    })
  }

  waitForFade(strip) {
    return new Promise((resolve) => {
      const finish = () => {
        strip.removeEventListener("transitionend", onEnd)
        window.clearTimeout(timer)
        resolve()
      }
      const onEnd = (event) => {
        if (event.target === strip && event.propertyName === "opacity") finish()
      }
      const timer = window.setTimeout(finish, FADE_MS + 80)
      strip.addEventListener("transitionend", onEnd)
    })
  }

  releaseFrame() {
    const frame = this.element.querySelector(".fictions-showcase-frame")
    if (!frame) return

    frame.classList.remove("is-crossfading")
    frame.style.height = ""
  }

  prefersReducedMotion() {
    return window.matchMedia("(prefers-reduced-motion: reduce)").matches
  }

  focusInside() {
    const active = document.activeElement
    return active === this.element || this.element.contains(active)
  }

  typingTarget(target) {
    if (!(target instanceof HTMLElement)) return false

    return target.closest("input, textarea, select, [contenteditable='true']")
  }
}
