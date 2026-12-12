import { Controller } from "@hotwired/stimulus"

// Polls the Studio tab frame while at least one EPUB export is still processing.
export default class extends Controller {
  static values = {
    active: Boolean,
    url: String,
    interval: { type: Number, default: 5000 }
  }

  connect() {
    if (!this.activeValue) return
    this.timer = setTimeout(() => this.reload(), this.intervalValue)
  }

  disconnect() {
    clearTimeout(this.timer)
  }

  reload() {
    const frame = this.element.closest("turbo-frame")
    if (frame) {
      if (frame.src === new URL(this.urlValue, window.location.origin).href) {
        frame.reload()
      } else {
        frame.src = this.urlValue
      }
    } else {
      window.location.reload()
    }
  }
}
