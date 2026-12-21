import { Controller } from "@hotwired/stimulus"

const FADE_MS = 640
const SWIPE_THRESHOLD_PX = 48
const AUTOPLAY_MS = 10000
const HOVER_QUERY = "(hover: hover) and (pointer: fine)"
const ORIGIN_BADGE_CLASS = "pointer-events-none absolute top-2 right-2 z-20 h-8 w-auto sm:top-3 sm:right-4 sm:h-10 lg:top-4 lg:right-8 lg:h-12"

/** Arrows, keys, swipe, pager pills, and timed autoplay rotate the catalog showcase. */
export default class extends Controller {
  static targets = ["prev", "next", "goto", "gotoIndex", "pager"]
  static values = { slides: Array, originBadgeUrl: String, originBadgeAlt: String }

  connect() {
    this.rotationId = 0
    this.pendingIndex = null
    this.swipeStartX = null
    this.suppressClick = false
    this.paused = false
    this.remainingMs = AUTOPLAY_MS
    this.preloaded = new Set()
    this.persistChain = Promise.resolve()
    this.hoverMq = window.matchMedia(HOVER_QUERY)
    this.onKeydown = this.onKeydown.bind(this)
    this.onVisibility = this.onVisibility.bind(this)
    window.addEventListener("keydown", this.onKeydown)
    document.addEventListener("visibilitychange", this.onVisibility)
    this.preloadAll()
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
    this.requestStep(-1)
  }

  next() {
    this.requestStep(1)
  }

  goto(event) {
    const index = Number(event.params.index)
    if (!Number.isInteger(index) || index === this.queuedIndex()) return

    this.requestIndex(index)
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

  requestStep(delta) {
    const size = this.slideCount()
    if (size < 2) {
      this.rotate(delta < 0 ? this.prevTarget : this.nextTarget)
      return
    }

    this.requestIndex((this.queuedIndex() + delta + size) % size)
  }

  requestIndex(index) {
    this.pendingIndex = index
    this.pump()
  }

  async pump() {
    if (this.busy) return

    this.busy = true
    this.clearAutoplay()
    this.element.setAttribute("aria-busy", "true")

    try {
      while (this.pendingIndex !== null) {
        const index = this.pendingIndex
        this.pendingIndex = null
        if (index === this.currentIndex()) continue

        await this.transitionTo(index)
      }
    } finally {
      this.busy = false
      this.element.removeAttribute("aria-busy")
      this.remainingMs = AUTOPLAY_MS
      this.restartFill()
      this.startAutoplay()
    }
  }

  async transitionTo(index) {
    const slide = this.slidesValue[index]
    if (!slide) {
      await this.rotate(this.gotoFormFor(index))
      return
    }

    this.persistIndex(index)
    this.syncPager(index)

    if (this.prefersReducedMotion()) {
      this.paintCurrent(slide)
      this.preloadAround(index)
      return
    }

    const current = this.currentStrip()
    if (!current) {
      this.paintCurrent(slide)
      return
    }

    const incoming = current.cloneNode(true)
    this.paintStrip(incoming, slide)
    incoming.querySelectorAll("img").forEach((image) => image.removeAttribute("fetchpriority"))
    await this.crossfade(incoming)
    this.preloadAround(index)
  }

  async rotate(form) {
    if (!form) return

    form.requestSubmit()
  }

  persistIndex(index) {
    if (!this.hasGotoTarget || !this.hasGotoIndexTarget) return

    this.gotoIndexTarget.value = String(index)
    const action = this.gotoTarget.action
    const body = new FormData(this.gotoTarget)
    this.persistChain = this.persistChain.catch(() => {}).then(() => fetch(action, {
      method: "POST",
      body,
      credentials: "same-origin",
      headers: { Accept: "text/html", "X-Showcase-Rotate": "1" }
    }))
  }

  gotoFormFor(index) {
    if (!this.hasGotoTarget || !this.hasGotoIndexTarget) return this.nextTarget

    this.gotoIndexTarget.value = String(index)
    return this.gotoTarget
  }

  paintCurrent(slide) {
    const strip = this.currentStrip()
    if (strip) this.paintStrip(strip, slide)
  }

  paintStrip(strip, slide) {
    const banner = strip.querySelector(".fictions-showcase-banner img")
    const link = strip.querySelector("a")
    const lettering = link?.querySelector("img")

    if (banner && slide.banner) banner.src = slide.banner
    if (lettering && slide.lettering) {
      lettering.src = slide.lettering
      lettering.alt = slide.title || ""
    }
    if (link && slide.href) link.setAttribute("href", slide.href)
    this.syncOriginBadge(strip, slide)
  }

  syncOriginBadge(strip, slide) {
    const badge = strip.querySelector("[data-showcase-origin-badge]")
    if (!slide.origin) {
      badge?.remove()
      return
    }
    if (badge || !this.originBadgeUrlValue) return

    const image = document.createElement("img")
    image.dataset.showcaseOriginBadge = "true"
    image.src = this.originBadgeUrlValue
    image.alt = this.originBadgeAltValue
    image.width = 648
    image.height = 144
    image.loading = "eager"
    image.decoding = "async"
    image.className = ORIGIN_BADGE_CLASS
    strip.querySelector(".fictions-showcase-banner")?.after(image)
  }

  preloadAll() {
    this.slidesValue.forEach((slide) => this.preloadSlide(slide))
  }

  preloadAround(index) {
    const slides = this.slidesValue
    if (!slides.length) return

    this.preloadSlide(slides[index])
    this.preloadSlide(slides[(index + 1) % slides.length])
    this.preloadSlide(slides[(index - 1 + slides.length) % slides.length])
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
    const current = this.currentStrip()
    const stage = current?.parentElement
    const frame = this.element.querySelector(".fictions-showcase-frame")
    if (!current || !stage || !frame) throw new Error("showcase strip missing")

    stage.style.height = `${stage.offsetHeight}px`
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

  currentStrip() {
    return this.element.querySelector(".fictions-showcase-strip.is-incoming") ||
      this.element.querySelector(".fictions-showcase-strip:not(.is-outgoing)") ||
      this.element.querySelector(".fictions-showcase-strip")
  }

  syncPager(index) {
    this.element.dataset.showcaseIndex = String(index)
    if (!this.hasPagerTarget) return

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
    if (!this.hasPagerTarget) return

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
    const ready = image.decode
      ? image.decode().catch(() => {})
      : this.imageLoad(image)

    return Promise.race([
      ready,
      new Promise((resolve) => window.setTimeout(resolve, 1200))
    ])
  }

  imageLoad(image) {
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
    const stage = this.element.querySelector(".fictions-showcase-banner-stage")
    if (!frame) return

    frame.classList.remove("is-crossfading")
    frame.style.height = ""
    if (stage) stage.style.height = ""
  }

  currentIndex() {
    return Number(this.element.dataset.showcaseIndex || 0)
  }

  queuedIndex() {
    return this.pendingIndex ?? this.currentIndex()
  }

  slideCount() {
    return this.slidesValue.length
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
