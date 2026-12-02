import { Controller } from "@hotwired/stimulus"

// A /library card reads its new chapters as the reader opens it. The link goes straight to the chapter; this only tells
// the server in the background (keepalive survives the page change), so there is no redirect in between.
// The row is flipped to read first, so a Turbo snapshot taken for the Back button already shows it read.
export default class extends Controller {
  static values = { url: String }

  mark() {
    if (this.element.dataset.read === "true") return

    this.element.dataset.read = "true"
    const token = document.querySelector('meta[name="csrf-token"]')?.content
    if (!token) return

    fetch(this.urlValue, {
      method: "PATCH",
      headers: { "X-CSRF-Token": token, "X-Requested-With": "XMLHttpRequest" },
      credentials: "same-origin",
      keepalive: true
    }).catch(() => {
      // Ignore network errors; the row stays unread on the server and shows unread again on the next load.
    })
  }
}
