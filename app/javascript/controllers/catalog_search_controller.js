import { Controller } from "@hotwired/stimulus"

const FOCUS_RESTORE_WINDOW_MS = 3000
let pendingFocus = null

/** Debounced live search for the Storage catalog toolbar, preserving focus across Turbo Frame updates. */
export default class extends Controller {
  static targets = ["input"]
  static values = {
    delay: { type: Number, default: 300 },
    minLength: { type: Number, default: 2 }
  }

  connect() {
    this.timer = null
    this.lastSubmitted = this.currentQuery()
    this.restoreFocus()
  }

  disconnect() {
    this.clearTimer()
  }

  queue() {
    this.clearTimer()

    const query = this.currentQuery()
    if (query.length > 0 && query.length < this.minLengthValue) return
    if (query === this.lastSubmitted) return

    this.timer = setTimeout(() => {
      this.timer = null
      this.submitLive()
    }, this.delayValue)
  }

  submit() {
    this.clearTimer()
    this.lastSubmitted = this.currentQuery()
  }

  submitLive() {
    const query = this.currentQuery()
    if (query.length > 0 && query.length < this.minLengthValue) return
    if (query === this.lastSubmitted) return

    this.captureFocus()
    this.lastSubmitted = query
    this.element.requestSubmit()
  }

  currentQuery() {
    return this.hasInputTarget ? this.inputTarget.value.trim() : ""
  }

  captureFocus() {
    if (!this.hasInputTarget || document.activeElement !== this.inputTarget) return

    pendingFocus = {
      start: this.inputTarget.selectionStart,
      end: this.inputTarget.selectionEnd,
      at: Date.now()
    }
  }

  restoreFocus() {
    if (!pendingFocus || !this.hasInputTarget) return

    const saved = pendingFocus
    pendingFocus = null
    if (Date.now() - saved.at > FOCUS_RESTORE_WINDOW_MS) return

    this.inputTarget.focus({ preventScroll: true })
    const length = this.inputTarget.value.length
    const start = Math.min(saved.start ?? length, length)
    const end = Math.min(saved.end ?? length, length)
    this.inputTarget.setSelectionRange(start, end)
  }

  clearTimer() {
    if (!this.timer) return

    clearTimeout(this.timer)
    this.timer = null
  }
}
