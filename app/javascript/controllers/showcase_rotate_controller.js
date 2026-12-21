import { Controller } from "@hotwired/stimulus"
import { Turbo } from "@hotwired/turbo-rails"

const FADE_MS = 640
const SWIPE_THRESHOLD_PX = 48
const AUTOPLAY_MS = 10000
const HOVER_QUERY = "(hover: hover) and (pointer: fine)"

/** Arrows, keys, swipe, pager pills, and timed autoplay rotate the catalog showcase. */
export default class extends Controller {
  static targets = ["prev", "next", "goto", "gotoIndex", "pager"]
  static values = { slides: Array }

  connect() {
    this.rotationId = 0
    this.swipeStartX = null
    this.suppressClick = false
    this.paused = false
    this.remainingMs = AUTOPLAY_MS
    this.preloaded = new Set()
    this.hoverMq = window.matchMedia(HOVER_QUERY)
    this.onKeydown = this.onKeydown.bind(this)
    this.onVisibility = this.onVisibility.bind(this)
    window.addEventListener("keydown", this.onKeydown)
    document.addEventListener("visibilitychange", this.onVisibility)
    this.preloadAround(this.currentIndex())
    this.startAutoplay()
  }

  disconnect() {
    this.rotationId += 1
    this.clearAutoplay()
    window.removeEventListener("keydown", this.onKeydown)
    document.removeEventListener("visibilitychange", this.onVisibility)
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

  onVisibility() {
    if (document.hidden) this.pauseAutoplay()
    else this.resumeAutoplay()
  }

  pauseHover() {
    if (this.hoverMq.matches) this.pauseAutoplay()
  }

  resumeHover() {
    if (this.hoverMq.matches) this.resumeAutoplay()
  }

  prev() {
    this.rotate(this.prevTarget)
  }

  next() {
    this.rotate(this.nextTarget)
  }

  goto(event) {
    const index = Number(event.params.index)
    if (!Number.isInteger(index) || index === this.currentIndex()) return

    this.gotoIndexTarget.value = String(index)
    this.rotate(this.gotoTarget)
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

    this.clearAutoplay()

    if (this.prefersReducedMotion()) {
      form.requestSubmit()
      return
    }

    const rotationId = ++this.rotationId
    this.busy = true
    this.element.setAttribute("aria-busy", "true")

    try {
      const incoming = await this.fetchRotation(form)
      if (rotationId !== this.rotationId) return
      if (!incoming) {
        form.requestSubmit()
        return
      }

      await this.crossfade(incoming.strip)
      if (rotationId !== this.rotationId) return
      this.syncPager(incoming.index)
      this.preloadAround(incoming.index)
      Turbo.cache.clear()
    } catch {
      if (rotationId === this.rotationId) form.requestSubmit()
    } finally {
      if (rotationId === this.rotationId) {
        this.busy = false
        this.element.removeAttribute("aria-busy")
        this.remainingMs = AUTOPLAY_MS
        this.restartFill()
        this.startAutoplay()
      }
    }
  }

  async fetchRotation(form) {
    const response = await fetch(form.action, {
      method: "POST",
      body: new FormData(form),
      credentials: "same-origin",
      headers: { Accept: "text/html", "X-Showcase-Rotate": "1" },
      redirect: "follow"
    })
    if (!response.ok) throw new Error("showcase rotate failed")

    const doc = new DOMParser().parseFromString(await response.text(), "text/html")
    const strip = doc.querySelector(".fictions-showcase-strip")
    if (!strip) return null

    const marker = doc.querySelector("[data-showcase-index]")
    return {
      strip: document.importNode(strip, true),
      index: Number(marker?.dataset.showcaseIndex || 0)
    }
  }

  preloadAround(index) {
    const slides = this.slidesValue
    if (!slides.length) return

    const later = window.requestIdleCallback || ((callback) => window.setTimeout(callback, 200))
    later(() => {
      this.preloadSlide(slides[(index + 1) % slides.length])
      window.setTimeout(() => {
        slides.forEach((slide, slideIndex) => {
          if (slideIndex !== index) this.preloadSlide(slide)
        })
      }, 400)
    })
  }

  preloadSlide(slide) {
    if (!slide) return

    this.preloadUrl(slide.banner)
    this.preloadUrl(slide.lettering)
  }

  preloadUrl(url) {
    if (!url || this.preloaded.has(url)) return

    this.preloaded.add(url)
    const image = new Image()
    image.decoding = "async"
    image.src = url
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

  syncPager(index) {
    this.element.dataset.showcaseIndex = String(index)
    this.pagerTarget.querySelectorAll(".fictions-showcase-pager-hit").forEach((hit, hitIndex) => {
      const active = hitIndex === index
      hit.classList.toggle("is-active", active)
      hit.setAttribute("aria-current", active ? "true" : "false")
    })
  }

  startAutoplay() {
    if (this.prefersReducedMotion() || this.busy || document.hidden || this.paused) return

    this.clearAutoplay()
    this.autoplayStartedAt = performance.now()
    this.element.classList.remove("is-autoplay-paused")
    this.autoplayTimer = window.setTimeout(() => this.next(), this.remainingMs)
  }

  pauseAutoplay() {
    if (this.paused) return

    this.paused = true
    if (this.autoplayTimer) {
      const elapsed = performance.now() - this.autoplayStartedAt
      this.remainingMs = Math.max(0, this.remainingMs - elapsed)
      this.clearAutoplay()
    }
    this.element.classList.add("is-autoplay-paused")
  }

  resumeAutoplay() {
    if (!this.paused || document.hidden) return

    this.paused = false
    this.startAutoplay()
  }

  clearAutoplay() {
    if (!this.autoplayTimer) return

    window.clearTimeout(this.autoplayTimer)
    this.autoplayTimer = null
  }

  restartFill() {
    const fill = this.pagerTarget.querySelector(".is-active .fictions-showcase-pager-fill")
    if (!fill) return

    fill.style.animation = "none"
    fill.getBoundingClientRect()
    fill.style.animation = ""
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

  currentIndex() {
    return Number(this.element.dataset.showcaseIndex || 0)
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
