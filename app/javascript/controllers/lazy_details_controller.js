import { Controller } from "@hotwired/stimulus"

// A closed <details> keeps its turbo frames without +src+. Opening it sets +src+ once, from data-lazy-src.
export default class extends Controller {
  static targets = ["frame"]

  connect() {
    if (this.element.open) this.load()
  }

  load() {
    if (!this.element.open) return

    this.frameTargets.forEach((frame) => {
      if (frame.getAttribute("src")) return

      const src = frame.dataset.lazySrc
      if (src) frame.setAttribute("src", src)
    })
  }
}
