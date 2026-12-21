import { Controller } from "@hotwired/stimulus"

const FRAME_ID = "fiction-list-page"
const PAGINATION_NAV = 'nav[aria-label="Сторінок"]'
const LIST_GAP_PX = 8

/** After Storage catalog pagination, bring the list start back under the navbar. */
export default class extends Controller {
  connect() {
    this.pending = false
    this.onSubmit = this.onSubmit.bind(this)
    this.onFrameLoad = this.onFrameLoad.bind(this)
    this.onFrameError = this.onFrameError.bind(this)
    document.addEventListener("submit", this.onSubmit, true)
    document.addEventListener("turbo:frame-load", this.onFrameLoad)
    document.addEventListener("turbo:fetch-request-error", this.onFrameError)
    document.addEventListener("turbo:frame-missing", this.onFrameError)
  }

  disconnect() {
    document.removeEventListener("submit", this.onSubmit, true)
    document.removeEventListener("turbo:frame-load", this.onFrameLoad)
    document.removeEventListener("turbo:fetch-request-error", this.onFrameError)
    document.removeEventListener("turbo:frame-missing", this.onFrameError)
  }

  onSubmit(event) {
    const form = event.target
    if (!(form instanceof HTMLFormElement)) return
    if (form.dataset.turboFrame !== FRAME_ID) return
    if (!form.closest(`#${FRAME_ID} ${PAGINATION_NAV}`)) return

    this.pending = true
  }

  onFrameLoad(event) {
    if (event.target?.id !== FRAME_ID || !this.pending) return

    this.pending = false
    this.revealList()
  }

  onFrameError() {
    this.pending = false
  }

  revealList() {
    const frame = document.getElementById(FRAME_ID)
    if (!frame) return

    const navbar = document.getElementById("site-navbar")
    const offset = (navbar?.getBoundingClientRect().height || 0) + LIST_GAP_PX
    const top = window.scrollY + frame.getBoundingClientRect().top - offset
    window.scrollTo({ top: Math.max(0, top), behavior: "instant" })
  }
}
