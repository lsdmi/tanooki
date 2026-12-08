import { Controller } from "@hotwired/stimulus"

/**
 * Counts a stat up to its final value once it scrolls into view. The server-rendered text is the final value, so
 * without JS or with reduced motion the number already reads correctly and nothing animates.
 */
export default class extends Controller {
  static values = { to: Number, duration: { type: Number, default: 900 } }

  connect() {
    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return

    this.finalText = this.element.textContent
    this.element.textContent = "0"
    this.observer = new IntersectionObserver((entries) => {
      if (!entries.some((entry) => entry.isIntersecting)) return

      this.observer.disconnect()
      this.animate()
    })
    this.observer.observe(this.element)
  }

  disconnect() {
    this.observer?.disconnect()
  }

  animate() {
    const start = performance.now()
    const step = (now) => {
      const progress = Math.min((now - start) / this.durationValue, 1)
      const eased = 1 - (1 - progress) ** 3
      this.element.textContent = Math.round(this.toValue * eased).toLocaleString("uk-UA")
      if (progress < 1) {
        requestAnimationFrame(step)
      } else {
        this.element.textContent = this.finalText
      }
    }
    requestAnimationFrame(step)
  }
}
