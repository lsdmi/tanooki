import { Controller } from "@hotwired/stimulus"

// Simple click/Escape dropdown positioned purely with CSS (avoids Popper.js offset bugs inside backdrop-filter navbars).
export default class extends Controller {
  static targets = ["button", "menu"]

  toggle() {
    const opening = this.menuTarget.classList.contains("hidden")
    this.menuTarget.classList.toggle("hidden", !opening)
    this.buttonTarget.setAttribute("aria-expanded", String(opening))
  }

  close() {
    this.menuTarget.classList.add("hidden")
    this.buttonTarget.setAttribute("aria-expanded", "false")
  }

  closeOutside(event) {
    if (!this.element.contains(event.target)) this.close()
  }
}
