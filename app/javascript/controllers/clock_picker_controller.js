import { Controller } from "@hotwired/stimulus"

// Compact 24-hour time grid (00-23 hours + 00-55 5-min buttons).
// The text input stays the source of truth so any exact minute (e.g. 19:47) can still be typed directly.
const TIME_PATTERN = /^(\d{1,2}):(\d{2})$/
const pad = (n) => String(n).padStart(2, "0")

export default class extends Controller {
  static targets = ["input", "popover", "button", "hour", "minute"]

  connect() {
    this.open = false
    this.onDocumentPointerDown = this.onDocumentPointerDown.bind(this)
    this.onKeydown = this.onKeydown.bind(this)
    document.addEventListener("pointerdown", this.onDocumentPointerDown)
    this.element.addEventListener("keydown", this.onKeydown)
    this.readInput()
  }

  disconnect() {
    document.removeEventListener("pointerdown", this.onDocumentPointerDown)
    this.element.removeEventListener("keydown", this.onKeydown)
  }

  toggle() {
    this.open ? this.close() : this.show()
  }

  show() {
    this.readInput()
    this.open = true
    this.popoverTarget.hidden = false
    this.buttonTarget.setAttribute("aria-expanded", "true")
    this.syncHighlights()
  }

  close() {
    this.open = false
    this.popoverTarget.hidden = true
    this.buttonTarget.setAttribute("aria-expanded", "false")
  }

  typed() {
    this.readInput()
    if (this.open) this.syncHighlights()
  }

  pickHour(event) {
    this.hour = Number(event.currentTarget.dataset.value)
    this.minute ??= 0
    this.commit()
    this.syncHighlights()
  }

  pickMinute(event) {
    this.hour ??= 12
    this.minute = Number(event.currentTarget.dataset.value)
    this.commit()
    this.close()
  }

  readInput() {
    const match = TIME_PATTERN.exec(this.inputTarget.value.trim())
    if (match && Number(match[1]) < 24 && Number(match[2]) < 60) {
      this.hour = Number(match[1])
      this.minute = Number(match[2])
    } else {
      this.hour = null
      this.minute = null
    }
  }

  commit() {
    this.inputTarget.value = `${pad(this.hour)}:${pad(this.minute)}`
    this.inputTarget.dispatchEvent(new Event("change", { bubbles: true }))
  }

  syncHighlights() {
    this.hourTargets.forEach((btn) => {
      btn.setAttribute("aria-pressed", String(Number(btn.dataset.value) === this.hour))
    })
    this.minuteTargets.forEach((btn) => {
      btn.setAttribute("aria-pressed", String(Number(btn.dataset.value) === this.minute))
    })
  }

  onDocumentPointerDown(event) {
    if (this.open && !this.element.contains(event.target)) this.close()
  }

  onKeydown(event) {
    if (event.key === "Escape" && this.open) {
      this.close()
      this.buttonTarget.focus()
    }
  }
}
