import { Controller } from "@hotwired/stimulus"

// ⌘K / Ctrl+K opens the site search modal from any page and focuses its input.
export default class extends Controller {
  connect() {
    this.onKeydown = this.onKeydown.bind(this)
    document.addEventListener("keydown", this.onKeydown)
  }

  disconnect() {
    document.removeEventListener("keydown", this.onKeydown)
  }

  onKeydown(event) {
    if (!(event.metaKey || event.ctrlKey) || event.key.toLowerCase() !== "k") return

    const modal = document.getElementById("ecommerce-search-modal")
    const button = document.getElementById("eCommerceSearchModalButton")
    if (!modal || !button) return

    event.preventDefault()
    if (modal.classList.contains("hidden")) button.click()
    requestAnimationFrame(() => document.getElementById("search-bar")?.focus())
  }
}
