import { Controller } from "@hotwired/stimulus"

/**
 * Keeps the studio URL in step with the active section while Turbo Stream swaps the content:
 * /studio/works, /studio/inbox, and so on. The default section (works) lives at /studio.
 * The section URL is the state; no session memory.
 */
export default class extends Controller {
  static values = {
    active: { type: String, default: "" },
    path: { type: String, default: "/studio" }
  }

  connect() {
    this.replaceSectionPath(this.activeValue)
  }

  select(event) {
    const slug = event.currentTarget.dataset.slug
    if (slug !== undefined) this.replaceSectionPath(slug)
  }

  replaceSectionPath(slug) {
    const next = slug ? `${this.pathValue}/${slug}` : this.pathValue
    if (window.location.pathname === next && !window.location.search) return

    window.history.replaceState(window.history.state, "", next)
  }
}
