import { Controller } from "@hotwired/stimulus"

// Shrinks the site navbar once the page is scrolled, so it stops taking reading space.
const SCROLL_THRESHOLD = 24

export default class extends Controller {
  connect() {
    this.update = this.update.bind(this)
    window.addEventListener("scroll", this.update, { passive: true })
    this.update()
  }

  disconnect() {
    window.removeEventListener("scroll", this.update)
  }

  update() {
    this.element.classList.toggle("navbar-compact", window.scrollY > SCROLL_THRESHOLD)
  }
}
