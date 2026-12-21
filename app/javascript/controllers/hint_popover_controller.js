import { Controller } from "@hotwired/stimulus"

/** Click-to-toggle explanation beside a quiet help mark. */
export default class extends Controller {
  static targets = ["button", "panel"]

  toggle(event) {
    event.preventDefault()
    this.panelTarget.hidden ? this.open() : this.close()
  }

  open() {
    this.panelTarget.hidden = false
    this.buttonTarget.setAttribute("aria-expanded", "true")
  }

  close() {
    if (!this.hasPanelTarget || this.panelTarget.hidden) return

    this.panelTarget.hidden = true
    this.buttonTarget.setAttribute("aria-expanded", "false")
  }

  closeOutside(event) {
    if (!this.element.contains(event.target)) this.close()
  }
}
