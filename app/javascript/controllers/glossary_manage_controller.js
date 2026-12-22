import { Controller } from "@hotwired/stimulus"

/** Fiction glossary manage page: live filter, copy canonical, ⌘/Ctrl+K focuses filter. */
export default class extends Controller {
  static targets = ["filter", "row", "empty", "filterStatus", "list"]
  static values = {
    copiedLabel: { type: String, default: "Скопійовано" },
    filterStatusTemplate: { type: String, default: "Знайдено: %{count}" }
  }

  connect() {
    this.onKeydown = this.onKeydown.bind(this)
    document.addEventListener("keydown", this.onKeydown, true)
    this.applyFilter()
  }

  disconnect() {
    document.removeEventListener("keydown", this.onKeydown, true)
  }

  filter() {
    this.applyFilter()
  }

  async copy(event) {
    event.preventDefault()
    event.stopPropagation()

    const button = event.currentTarget
    const text = button.dataset.glossaryManageCopy
    if (!text) return

    try {
      if (navigator.clipboard?.writeText) {
        await navigator.clipboard.writeText(text)
      } else {
        this.fallbackCopy(text)
      }
      this.flashCopied(button)
    } catch (_) {
      this.fallbackCopy(text)
      this.flashCopied(button)
    }
  }

  // --- private ---

  onKeydown(event) {
    if (!(event.metaKey || event.ctrlKey) || event.shiftKey || event.altKey) return
    if (event.key.toLowerCase() !== "k") return
    if (!this.hasFilterTarget) return

    event.preventDefault()
    event.stopPropagation()
    this.filterTarget.focus()
    this.filterTarget.select()
  }

  applyFilter() {
    const query = this.hasFilterTarget ? this.filterTarget.value.trim().toLowerCase() : ""
    let matched = 0

    this.rowTargets.forEach((row) => {
      const haystack = (row.dataset.glossaryManageSearch || "").toLowerCase()
      const matches = !query || haystack.includes(query)
      row.hidden = !matches
      if (matches) matched += 1
    })

    if (this.hasEmptyTarget) {
      const noRows = this.rowTargets.length === 0
      this.emptyTarget.hidden = noRows || matched > 0
    }

    if (this.hasFilterStatusTarget) {
      const filtering = query.length > 0
      this.filterStatusTarget.hidden = !filtering
      if (filtering) {
        this.filterStatusTarget.textContent = this.filterStatusTemplateValue.replace(
          "%{count}",
          String(matched)
        )
      }
    }

    if (this.hasListTarget) {
      this.listTarget.hidden = this.rowTargets.length > 0 && matched === 0
    }
  }

  fallbackCopy(text) {
    const input = document.createElement("textarea")
    input.value = text
    input.setAttribute("readonly", "")
    input.style.position = "fixed"
    input.style.opacity = "0"
    document.body.appendChild(input)
    input.select()
    document.execCommand("copy")
    input.remove()
  }

  flashCopied(button) {
    const label = button.querySelector(".js-glossary-copy-label") || button
    const original = button.dataset.glossaryManageCopy || label.dataset.glossaryManageOriginal || label.textContent
    label.dataset.glossaryManageOriginal = original
    label.textContent = this.copiedLabelValue
    button.classList.add("text-fg-brand")

    this._flashTimers ||= new WeakMap()
    const prev = this._flashTimers.get(button)
    if (prev) clearTimeout(prev)

    const timer = setTimeout(() => {
      label.textContent = original
      button.classList.remove("text-fg-brand")
      this._flashTimers.delete(button)
    }, 1200)
    this._flashTimers.set(button, timer)
  }
}
