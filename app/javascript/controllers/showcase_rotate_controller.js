import { Controller } from "@hotwired/stimulus"

/** Arrow keys rotate the catalog showcase while focus stays inside the section. */
export default class extends Controller {
  static targets = ["prev", "next"]

  connect() {
    this.onKeydown = this.onKeydown.bind(this)
    window.addEventListener("keydown", this.onKeydown)
  }

  disconnect() {
    window.removeEventListener("keydown", this.onKeydown)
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
    this.prevTarget?.requestSubmit()
  }

  next() {
    this.nextTarget?.requestSubmit()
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
