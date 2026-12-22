import { Controller } from "@hotwired/stimulus"

/** Chapter-editor glossary panel: filter, copy canonical, remember open, expand list. */
export default class extends Controller {
  static targets = ["panel", "filter", "row", "empty", "list", "more", "footerSep"]
  static values = {
    fictionId: Number,
    previewLimit: { type: Number, default: 12 },
    copiedLabel: { type: String, default: "Скопійовано" }
  }

  connect() {
    this.restoreOpen()
    this.applyFilter()
  }

  togglePersist() {
    if (!this.hasFictionIdValue) return
    try {
      sessionStorage.setItem(this.storageKey(), this.panelTarget.open ? "1" : "0")
    } catch (_) { /* private mode */ }
  }

  filter() {
    this.applyFilter()
  }

  async copy(event) {
    const button = event.currentTarget
    const text = button.dataset.glossaryHintCopy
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

  showAll() {
    this.expanded = true
    this.applyFilter()
  }

  // --- private ---

  restoreOpen() {
    if (!this.hasPanelTarget || !this.hasFictionIdValue) return
    try {
      if (sessionStorage.getItem(this.storageKey()) === "1") this.panelTarget.open = true
    } catch (_) { /* private mode */ }
  }

  storageKey() {
    return `glossary-hint-open:${this.fictionIdValue}`
  }

  applyFilter() {
    const query = this.hasFilterTarget ? this.filterTarget.value.trim().toLowerCase() : ""
    let visible = 0
    let matched = 0

    this.rowTargets.forEach((row) => {
      const haystack = (row.dataset.glossaryHintSearch || "").toLowerCase()
      const matches = !query || haystack.includes(query)
      row.hidden = !matches
      if (matches) matched += 1
    })

    const limit = this.expanded || query ? Infinity : this.previewLimitValue
    this.rowTargets.forEach((row) => {
      if (row.hidden) return
      if (visible >= limit) {
        row.hidden = true
        return
      }
      visible += 1
    })

    if (this.hasEmptyTarget) {
      this.emptyTarget.hidden = matched > 0 || !this.rowTargets.length
      if (!this.rowTargets.length) this.emptyTarget.hidden = false
    }

    if (this.hasMoreTarget) {
      const remaining = matched - visible
      const showMore = !query && !this.expanded && remaining > 0
      this.moreTarget.hidden = !showMore
      if (this.hasFooterSepTarget) this.footerSepTarget.hidden = !showMore
      if (showMore) {
        this.moreTarget.textContent = this.moreTarget.dataset.glossaryHintMoreTemplate.replace("%{count}", String(remaining))
      }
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
    const original = button.dataset.glossaryHintCopy || label.dataset.glossaryHintOriginal || label.textContent
    label.dataset.glossaryHintOriginal = original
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
