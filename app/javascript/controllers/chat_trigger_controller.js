import { Controller } from "@hotwired/stimulus"

// Triggers the floating chat widget toggle from the mobile bottom tab bar and mirrors its open state.
export default class extends Controller {
  connect() {
    this.sync = this.sync.bind(this)
    const chatWindow = document.querySelector('[data-chat-widget-target="window"]')
    if (!chatWindow) return

    this.observer = new MutationObserver(this.sync)
    this.observer.observe(chatWindow, { attributes: true, attributeFilter: ["class"] })
    this.sync()
  }

  disconnect() {
    this.observer?.disconnect()
  }

  toggle() {
    document.querySelector('[data-chat-widget-target="toggle"]')?.click()
  }

  sync() {
    const chatWindow = document.querySelector('[data-chat-widget-target="window"]')
    const expanded = Boolean(chatWindow && !chatWindow.classList.contains("hidden"))
    this.element.setAttribute("aria-expanded", expanded ? "true" : "false")
  }
}
