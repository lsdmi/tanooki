import { Controller } from "@hotwired/stimulus"

/** Copies the text of a code block. Falls back to selecting it when the clipboard is unavailable. */
export default class extends Controller {
  static targets = ["code", "button"]
  static values = { copied: String }

  copy() {
    const text = this.codeTarget.textContent.trim()

    if (!navigator.clipboard) {
      this.select()
      return
    }

    navigator.clipboard.writeText(text).then(() => this.flash()).catch(() => this.select())
  }

  select() {
    const range = document.createRange()
    range.selectNodeContents(this.codeTarget)
    const selection = window.getSelection()
    selection.removeAllRanges()
    selection.addRange(range)
  }

  flash() {
    const button = this.buttonTarget
    const previous = button.textContent
    button.textContent = this.copiedValue
    setTimeout(() => { button.textContent = previous }, 1500)
  }
}
