import { Controller } from "@hotwired/stimulus"

const HISTORY_KEY = "tanooki_recent_searches"
const MAX_HISTORY = 5

// Instant-search overlay in the navbar: /, Ctrl/⌘+K, debounced Turbo Frame suggestions,
// recent search history, error fallback, and full ARIA combobox/listbox keyboard navigation.
export default class extends Controller {
  static targets = ["dialog", "panel", "input", "frame", "clearButton", "spinner", "searchIcon", "shortHint", "errorBanner"]
  static values = { url: String }

  connect() {
    this.debounceTimer = null
    this.closeTimer = null
    this.activeIndex = -1
    this.onGlobalKeydown = this.onGlobalKeydown.bind(this)
    this.onOpenEvent = this.open.bind(this)
    document.addEventListener("keydown", this.onGlobalKeydown)
    window.addEventListener("search-overlay:open", this.onOpenEvent)
  }

  disconnect() {
    clearTimeout(this.debounceTimer)
    clearTimeout(this.closeTimer)
    document.removeEventListener("keydown", this.onGlobalKeydown)
    window.removeEventListener("search-overlay:open", this.onOpenEvent)
    document.body.classList.remove("overflow-hidden")
  }

  open(event) {
    event?.preventDefault?.()
    if (!this.isHidden) return

    clearTimeout(this.closeTimer)
    this.previousFocus = document.activeElement
    this.dialogTarget.classList.remove("hidden")
    this.dialogTarget.setAttribute("aria-hidden", "false")
    document.body.classList.add("overflow-hidden")
    this.hideError()
    this.toggleClearButton()
    this.toggleShortHint()
    this.resetSelection()
    this.loadFrame(this.inputTarget.value.trim())

    requestAnimationFrame(() => {
      this.dialogTarget.classList.remove("opacity-0")
      if (this.hasPanelTarget) this.panelTarget.classList.remove("translate-y-1")
      this.inputTarget.focus()
    })
  }

  close(event) {
    event?.preventDefault?.()
    if (this.isHidden) return

    clearTimeout(this.debounceTimer)
    this.dialogTarget.classList.add("opacity-0")
    if (this.hasPanelTarget) this.panelTarget.classList.add("translate-y-1")
    this.dialogTarget.setAttribute("aria-hidden", "true")
    document.body.classList.remove("overflow-hidden")
    this.resetSelection()

    this.closeTimer = setTimeout(() => {
      this.dialogTarget.classList.add("hidden")
      this.previousFocus?.focus?.()
    }, 150)
  }

  clear() {
    this.inputTarget.value = ""
    this.hideError()
    this.toggleClearButton()
    this.toggleShortHint()
    this.resetSelection()
    this.loadFrame("")
    this.inputTarget.focus()
  }

  applyRecentQuery(event) {
    const query = event.currentTarget.dataset.query
    if (!query) return

    this.inputTarget.value = query
    this.toggleClearButton()
    this.toggleShortHint()
    this.loadFrame(query)
    this.inputTarget.focus()
  }

  clearHistory() {
    try {
      window.localStorage.removeItem(HISTORY_KEY)
    } catch { /* ignore storage errors */ }
    this.renderRecentQueries()
  }

  backdropClick(event) {
    if (event.target === this.dialogTarget) this.close()
  }

  onFormSubmit() {
    const query = this.inputTarget.value.trim()
    if (query.length >= 2) this.saveRecentQuery(query)
  }

  onInput() {
    clearTimeout(this.debounceTimer)
    this.hideError()
    this.toggleClearButton()
    this.toggleShortHint()
    const query = this.inputTarget.value.trim()
    this.resetSelection()
    this.debounceTimer = setTimeout(() => this.loadFrame(query), 150)
  }

  onInputKeydown(event) {
    if (event.key === "Escape") {
      event.preventDefault()
      this.close()
      return
    }

    if (event.key === "ArrowDown") {
      event.preventDefault()
      this.moveSelection(1)
      return
    }

    if (event.key === "ArrowUp") {
      event.preventDefault()
      this.moveSelection(-1)
      return
    }

    if (event.key === "Enter" && this.activeIndex >= 0) {
      const option = this.options[this.activeIndex]
      if (option) {
        event.preventDefault()
        option.click()
      }
    }
  }

  onFrameLoad() {
    this.frameTarget.classList.remove("opacity-60")
    this.toggleLoading(false)
    this.hideError()
    this.renderRecentQueries()
    this.resetSelection()
    this.trackOverlaySearch()
  }

  onFrameError(event) {
    event?.preventDefault?.()
    this.frameTarget.classList.remove("opacity-60")
    this.toggleLoading(false)
    if (this.hasErrorBannerTarget) this.errorBannerTarget.classList.remove("hidden")
  }

  trackOverlaySearch() {
    if (typeof window.gtag !== "function") return
    const meta = this.frameTarget.querySelector("[data-search-meta]")
    if (!meta) return

    window.gtag("event", "search", {
      search_term: meta.dataset.searchTerm,
      results_count: Number(meta.dataset.resultsCount || 0),
      search_source: "overlay"
    })
  }

  onResultClick(event) {
    const option = event.target.closest("[data-search-option]")
    if (!option) return

    const query = this.inputTarget.value.trim()
    if (query.length >= 2) this.saveRecentQuery(query)

    if (typeof window.gtag !== "function") return
    const position = this.options.indexOf(option) + 1
    window.gtag("event", "select_search_result", {
      result_type: option.dataset.resultType || "overlay_item",
      result_position: position,
      search_source: "overlay"
    })
  }

  onGlobalKeydown(event) {
    if ((event.metaKey || event.ctrlKey) && event.key.toLowerCase() === "k") {
      event.preventDefault()
      this.isHidden ? this.open() : this.close()
      return
    }

    if (event.key === "/" && !event.metaKey && !event.ctrlKey && !event.altKey && this.isHidden && !this.isTypingInField(event.target)) {
      event.preventDefault()
      this.open()
      return
    }

    if (event.key === "Escape" && !this.isHidden) {
      event.preventDefault()
      this.close()
    }
  }

  get isHidden() {
    return this.dialogTarget.classList.contains("hidden")
  }

  get options() {
    return Array.from(this.frameTarget.querySelectorAll("[data-search-option]"))
  }

  toggleClearButton() {
    if (!this.hasClearButtonTarget) return
    this.clearButtonTarget.classList.toggle("hidden", this.inputTarget.value.length === 0)
  }

  toggleShortHint() {
    if (!this.hasShortHintTarget) return
    this.shortHintTarget.classList.toggle("hidden", this.inputTarget.value.trim().length !== 1)
  }

  hideError() {
    if (this.hasErrorBannerTarget) this.errorBannerTarget.classList.add("hidden")
  }

  toggleLoading(loading) {
    if (this.hasSpinnerTarget) this.spinnerTarget.classList.toggle("hidden", !loading)
    if (this.hasSearchIconTarget) this.searchIconTarget.classList.toggle("hidden", loading)
  }

  loadFrame(query) {
    const url = new URL(this.urlValue, window.location.origin)
    if (query.length >= 2) url.searchParams.set("q", query)
    this.frameTarget.classList.add("opacity-60")
    this.toggleLoading(true)
    this.frameTarget.src = url.toString()
  }

  readRecentQueries() {
    try {
      const parsed = JSON.parse(window.localStorage.getItem(HISTORY_KEY) || "[]")
      return Array.isArray(parsed) ? parsed.filter((q) => typeof q === "string" && q.length >= 2).slice(0, MAX_HISTORY) : []
    } catch {
      return []
    }
  }

  saveRecentQuery(query) {
    const list = [query, ...this.readRecentQueries().filter((q) => q.toLowerCase() !== query.toLowerCase())].slice(0, MAX_HISTORY)
    try {
      window.localStorage.setItem(HISTORY_KEY, JSON.stringify(list))
    } catch { /* ignore storage errors */ }
  }

  renderRecentQueries() {
    const section = this.frameTarget.querySelector("[data-recent-queries-section]")
    const listEl = this.frameTarget.querySelector("[data-recent-queries-list]")
    if (!section || !listEl) return

    const queries = this.readRecentQueries()
    listEl.innerHTML = ""
    if (queries.length === 0) {
      section.classList.add("hidden")
      return
    }

    queries.forEach((query) => {
      const li = document.createElement("li")
      const btn = document.createElement("button")
      btn.type = "button"
      btn.setAttribute("role", "option")
      btn.dataset.searchOption = "true"
      btn.dataset.resultType = "recent_query"
      btn.dataset.query = query
      btn.dataset.action = "click->search-overlay#applyRecentQuery"
      btn.className = "inline-flex items-center border border-line-strong/70 bg-surface/60 px-3 py-1.5 text-xs font-medium text-fg transition-colors hover:border-brand/60 hover:bg-brand-subtle/40 hover:text-fg-brand aria-selected:border-brand aria-selected:bg-brand-subtle aria-selected:text-fg-brand"
      btn.textContent = query
      li.appendChild(btn)
      listEl.appendChild(li)
    })
    section.classList.remove("hidden")
  }

  moveSelection(delta) {
    const list = this.options
    if (list.length === 0) return

    this.activeIndex = (this.activeIndex + delta + list.length) % list.length
    list.forEach((el, idx) => {
      const selected = idx === this.activeIndex
      el.setAttribute("aria-selected", selected ? "true" : "false")
      if (selected) {
        if (!el.id) el.id = `search-overlay-option-${idx}`
        this.inputTarget.setAttribute("aria-activedescendant", el.id)
        el.scrollIntoView({ block: "nearest" })
      }
    })
  }

  resetSelection() {
    this.activeIndex = -1
    this.inputTarget.removeAttribute("aria-activedescendant")
    this.options.forEach((el) => el.setAttribute("aria-selected", "false"))
  }

  isTypingInField(target) {
    if (!target) return false
    const tag = target.tagName
    return tag === "INPUT" || tag === "TEXTAREA" || tag === "SELECT" || target.isContentEditable
  }
}
