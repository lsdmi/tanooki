import { Controller } from "@hotwired/stimulus"

// Cover-based fiction picker for bookshelf forms: live search dropdown + selected cards with covers.
export default class extends Controller {
  static targets = ["input", "results", "list", "empty", "count"]
  static values = { url: String }

  connect() {
    this.timer = null
    this.abortController = null
    this.syncState()
  }

  disconnect() {
    clearTimeout(this.timer)
    this.abortController?.abort()
  }

  search() {
    clearTimeout(this.timer)
    const query = this.inputTarget.value.trim()
    this.timer = setTimeout(() => this.fetchResults(query), 180)
  }

  open() {
    if (this.resultsTarget.children.length === 0) {
      this.fetchResults(this.inputTarget.value.trim())
    } else {
      this.resultsTarget.classList.remove("hidden")
    }
  }

  closeOutside(event) {
    if (!this.element.contains(event.target)) {
      this.resultsTarget.classList.add("hidden")
    }
  }

  close() {
    this.resultsTarget.classList.add("hidden")
  }

  add(event) {
    const btn = event.currentTarget
    const id = btn.dataset.id
    if (this.selectedIds().has(id)) return

    const item = {
      id,
      title: btn.dataset.title || "",
      author: btn.dataset.author || "",
      coverUrl: btn.dataset.coverUrl || ""
    }

    this.listTarget.insertAdjacentHTML("beforeend", this.cardHtml(item))
    this.syncState()
    this.markAdded(btn)
  }

  remove(event) {
    const card = event.currentTarget.closest("[data-fiction-id]")
    if (!card) return
    card.remove()
    this.syncState()
    this.refreshDropdownStates()
  }

  async fetchResults(query) {
    this.abortController?.abort()
    this.abortController = new AbortController()

    const url = new URL(this.urlValue, window.location.origin)
    url.searchParams.set("q", query)

    try {
      const response = await fetch(url, {
        headers: { Accept: "application/json" },
        credentials: "same-origin",
        signal: this.abortController.signal
      })
      if (!response.ok) return
      const items = await response.json()
      this.renderResults(items)
    } catch (error) {
      if (error.name !== "AbortError") console.error(error)
    }
  }

  renderResults(items) {
    const selected = this.selectedIds()
    if (items.length === 0) {
      this.resultsTarget.innerHTML = `<p class="px-3 py-2.5 text-xs text-fg-subtle">Нічого не знайдено</p>`
      this.resultsTarget.classList.remove("hidden")
      return
    }

    this.resultsTarget.innerHTML = items.map((item) => {
      const added = selected.has(item.value)
      const cover = item.cover_url
        ? `<img src="${this.escapeAttr(item.cover_url)}" alt="" class="h-10 w-7 shrink-0 object-cover border border-line/60">`
        : `<div class="h-10 w-7 shrink-0 border border-line/60 bg-surface/60"></div>`
      const author = item.author ? `<span class="block truncate text-[11px] text-fg-subtle">${this.escapeHtml(item.author)}</span>` : ""
      const badge = added
        ? `<span class="shrink-0 text-[10px] font-semibold uppercase tracking-[0.1em] text-fg-brand">Додано</span>`
        : `<span class="shrink-0 text-xs text-fg-subtle">+</span>`

      return `<button type="button"
                      data-action="click->bookshelf-fictions#add"
                      data-id="${this.escapeAttr(item.value)}"
                      data-title="${this.escapeAttr(item.text)}"
                      data-author="${this.escapeAttr(item.author || "")}"
                      data-cover-url="${this.escapeAttr(item.cover_url || "")}"
                      ${added ? "disabled" : ""}
                      class="flex w-full items-center gap-2.5 px-3 py-2 text-left transition-colors ${added ? "opacity-55 cursor-default bg-surface/40" : "hover:bg-brand-subtle/35 cursor-pointer"}">
                ${cover}
                <span class="min-w-0 flex-1">
                  <span class="block truncate text-xs font-medium text-fg">${this.escapeHtml(item.text)}</span>
                  ${author}
                </span>
                ${badge}
              </button>`
    }).join("")
    this.resultsTarget.classList.remove("hidden")
  }

  cardHtml({ id, title, author, coverUrl }) {
    const cover = coverUrl
      ? `<img src="${this.escapeAttr(coverUrl)}" alt="" class="h-12 w-8 shrink-0 object-cover border border-line/60">`
      : `<div class="h-12 w-8 shrink-0 border border-line/60 bg-surface/60"></div>`
    const authorHtml = author ? `<p class="truncate text-[11px] text-fg-subtle">${this.escapeHtml(author)}</p>` : ""

    return `<div data-fiction-id="${this.escapeAttr(id)}" class="flex items-center gap-2.5 bg-main p-2">
              <input type="hidden" name="bookshelf[fiction_ids][]" value="${this.escapeAttr(id)}">
              ${cover}
              <div class="min-w-0 flex-1">
                <p class="truncate text-xs font-medium text-fg">${this.escapeHtml(title)}</p>
                ${authorHtml}
              </div>
              <button type="button"
                      data-action="click->bookshelf-fictions#remove"
                      aria-label="Прибрати твір"
                      class="inline-flex size-6 shrink-0 items-center justify-center text-fg-subtle transition-colors hover:text-status-danger-solid">
                <svg class="size-3.5" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2" aria-hidden="true">
                  <path stroke-linecap="round" stroke-linejoin="round" d="M6 18L18 6M6 6l12 12" />
                </svg>
              </button>
            </div>`
  }

  markAdded(btn) {
    btn.disabled = true
    btn.classList.remove("hover:bg-brand-subtle/35", "cursor-pointer")
    btn.classList.add("opacity-55", "cursor-default", "bg-surface/40")
    const badge = btn.lastElementChild
    if (badge) {
      badge.className = "shrink-0 text-[10px] font-semibold uppercase tracking-[0.1em] text-fg-brand"
      badge.textContent = "Додано"
    }
  }

  refreshDropdownStates() {
    const selected = this.selectedIds()
    this.resultsTarget.querySelectorAll("button[data-id]").forEach((btn) => {
      const added = selected.has(btn.dataset.id)
      btn.disabled = added
      btn.classList.toggle("opacity-55", added)
      btn.classList.toggle("cursor-default", added)
      btn.classList.toggle("bg-surface/40", added)
      btn.classList.toggle("hover:bg-brand-subtle/35", !added)
      btn.classList.toggle("cursor-pointer", !added)
      const badge = btn.lastElementChild
      if (badge) {
        badge.className = added
          ? "shrink-0 text-[10px] font-semibold uppercase tracking-[0.1em] text-fg-brand"
          : "shrink-0 text-xs text-fg-subtle"
        badge.textContent = added ? "Додано" : "+"
      }
    })
  }

  selectedIds() {
    return new Set(
      Array.from(this.listTarget.querySelectorAll("[data-fiction-id]")).map((el) => el.dataset.fictionId)
    )
  }

  syncState() {
    const count = this.listTarget.querySelectorAll("[data-fiction-id]").length
    this.emptyTarget.classList.toggle("hidden", count > 0)
    this.listTarget.classList.toggle("hidden", count === 0)
    if (this.hasCountTarget) {
      this.countTarget.textContent = count > 0 ? `${count} обрано` : ""
    }
  }

  escapeHtml(str) {
    return String(str).replace(/[&<>"']/g, (ch) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[ch]))
  }

  escapeAttr(str) {
    return this.escapeHtml(str)
  }
}
