import { Controller } from "@hotwired/stimulus"

const SWIPE_THRESHOLD_PX = 48

export default class extends Controller {
  static targets = ["slide", "dot", "thumb", "lightbox", "lightboxImage", "lightboxCounter", "lightboxMeta"]

  connect() {
    this.index = 0
    this.touchStartX = null
    this.touchStartY = null
  }

  disconnect() {
    this.unlockScroll()
  }

  go(event) {
    event.stopPropagation()
    const next = Number.parseInt(event.currentTarget.dataset.index, 10)
    if (Number.isNaN(next)) return

    this.show(next)
  }

  prev(event) {
    event.preventDefault()
    event.stopPropagation()
    this.show(this.index - 1)
  }

  next(event) {
    event.preventDefault()
    event.stopPropagation()
    this.show(this.index + 1)
  }

  openLightbox(event) {
    if (event.target.closest("button")) return
    if (!this.hasLightboxTarget) return

    this.syncLightbox()
    document.documentElement.classList.add("overflow-hidden")
    this.lightboxTarget.showModal()
  }

  closeLightbox(event) {
    event?.stopPropagation()
    if (this.hasLightboxTarget && this.lightboxTarget.open) {
      this.lightboxTarget.close()
    }
  }

  unlockScroll() {
    document.documentElement.classList.remove("overflow-hidden")
  }

  backdropClose(event) {
    if (event.target === this.lightboxTarget) {
      this.closeLightbox()
    }
  }

  touchStart(event) {
    const touch = event.touches[0]
    if (!touch) return

    this.touchStartX = touch.clientX
    this.touchStartY = touch.clientY
  }

  touchEnd(event) {
    if (this.touchStartX === null) return

    const touch = event.changedTouches[0]
    const dx = touch ? touch.clientX - this.touchStartX : 0
    const dy = touch ? touch.clientY - this.touchStartY : 0
    this.touchCancel()

    if (Math.abs(dx) < SWIPE_THRESHOLD_PX || Math.abs(dx) <= Math.abs(dy)) return

    this.show(dx < 0 ? this.index + 1 : this.index - 1)
  }

  touchCancel() {
    this.touchStartX = null
    this.touchStartY = null
  }

  show(targetIndex) {
    const total = this.slideTargets.length
    if (total === 0) return

    this.index = ((targetIndex % total) + total) % total

    this.slideTargets.forEach((slide, i) => {
      const active = i === this.index
      slide.setAttribute("aria-hidden", active ? "false" : "true")
      slide.classList.toggle("opacity-100", active)
      slide.classList.toggle("z-10", active)
      slide.classList.toggle("opacity-0", !active)
      slide.classList.toggle("z-0", !active)
      slide.classList.toggle("pointer-events-none", !active)
    })

    this.dotTargets.forEach((dot, i) => {
      const active = i === this.index
      dot.setAttribute("aria-current", active ? "true" : "false")
      const pill = dot.querySelector("[data-cover-gallery-dot-pill]")
      if (!pill) return

      pill.classList.toggle("w-5", active)
      pill.classList.toggle("bg-brand", active)
      pill.classList.toggle("w-1.5", !active)
      pill.classList.toggle("bg-fg/35", !active)
      pill.classList.toggle("group-hover/dot:bg-fg/65", !active)
    })

    this.thumbTargets.forEach((thumb, i) => {
      const active = i === this.index
      thumb.setAttribute("aria-current", active ? "true" : "false")
      thumb.classList.toggle("opacity-100", active)
      thumb.classList.toggle("ring-2", active)
      thumb.classList.toggle("ring-brand", active)
      thumb.classList.toggle("opacity-50", !active)
      thumb.classList.toggle("hover:opacity-85", !active)
    })

    if (this.hasLightboxTarget && this.lightboxTarget.open) {
      this.syncLightbox()
    }
  }

  syncLightbox() {
    const slide = this.slideTargets[this.index]
    const img = slide?.querySelector("img")
    if (this.hasLightboxImageTarget) {
      this.lightboxImageTarget.src = slide?.dataset.fullSrc || img?.currentSrc || img?.src || ""
      this.lightboxImageTarget.alt = img?.alt || ""
    }
    if (this.hasLightboxCounterTarget) {
      this.lightboxCounterTarget.textContent = `${this.index + 1} / ${this.slideTargets.length}`
    }
    if (this.hasLightboxMetaTarget) {
      this.lightboxMetaTarget.textContent = slide?.dataset.meta || ""
    }
    this.thumbTargets[this.index]?.scrollIntoView({ behavior: "smooth", inline: "center", block: "nearest" })
  }
}
