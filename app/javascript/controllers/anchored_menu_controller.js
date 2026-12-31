import { Controller } from "@hotwired/stimulus"

// Compact choice menu for inline Studio controls. The native <select> stays in the form for no-JS.
// The open panel is moved to <body> so later cards and stacking contexts cannot clip or cover it.
// Keep a direct element reference: Stimulus drops the menu target once the node leaves the controller.
export default class extends Controller {
  static targets = ["select", "ui", "button", "menu", "label"]

  connect() {
    this.menu = this.menuTarget
    this.selectTarget.hidden = true
    this.uiTarget.hidden = false
    this.syncLabel()
    this.onViewportChange = () => this.placeMenu()
    this.onMenuClick = (event) => this.chooseFromMenu(event)
  }

  disconnect() {
    this.close()
  }

  toggle(event) {
    event.preventDefault()
    event.stopPropagation()
    if (this.menu.hidden) this.open()
    else this.close()
  }

  chooseFromMenu(event) {
    const option = event.target.closest("[data-anchored-menu-value-param]")
    if (!option) return

    event.preventDefault()
    this.chooseValue(option.getAttribute("data-anchored-menu-value-param"))
  }

  chooseValue(value) {
    this.close()
    if (!value || value === this.selectTarget.value) return

    this.selectTarget.value = value
    this.selectTarget.form.requestSubmit()
  }

  closeOutside(event) {
    if (this.element.contains(event.target) || this.menu.contains(event.target)) return

    this.close()
  }

  open() {
    this.menu.hidden = false
    document.body.appendChild(this.menu)
    this.placeMenu()
    this.buttonTarget.setAttribute("aria-expanded", "true")
    this.menu.addEventListener("click", this.onMenuClick)
    window.addEventListener("resize", this.onViewportChange)
    window.addEventListener("scroll", this.onViewportChange, true)
  }

  close() {
    if (!this.menu) return

    this.menu.hidden = true
    this.menu.removeEventListener("click", this.onMenuClick)
    this.clearMenuPosition()
    if (this.hasUiTarget && this.menu.parentElement !== this.uiTarget) this.uiTarget.appendChild(this.menu)
    if (this.hasButtonTarget) this.buttonTarget.setAttribute("aria-expanded", "false")
    this.stopListening()
  }

  placeMenu() {
    if (!this.menu || this.menu.hidden || !this.hasButtonTarget) return

    const rect = this.buttonTarget.getBoundingClientRect()
    this.menu.style.position = "fixed"
    this.menu.style.left = `${rect.left}px`
    this.menu.style.top = `${rect.bottom + 4}px`
    this.menu.style.minWidth = `${rect.width}px`
    this.menu.style.zIndex = "80"

    const menuRect = this.menu.getBoundingClientRect()
    if (menuRect.bottom > window.innerHeight - 8) {
      this.menu.style.top = `${Math.max(8, rect.top - menuRect.height - 4)}px`
    }
  }

  clearMenuPosition() {
    this.menu.style.position = ""
    this.menu.style.left = ""
    this.menu.style.top = ""
    this.menu.style.minWidth = ""
    this.menu.style.zIndex = ""
  }

  syncLabel() {
    const selected = this.selectTarget.selectedOptions[0]
    if (selected) this.labelTarget.textContent = selected.textContent
  }

  stopListening() {
    window.removeEventListener("resize", this.onViewportChange)
    window.removeEventListener("scroll", this.onViewportChange, true)
  }
}
