import { Controller } from "@hotwired/stimulus"

const STORAGE_KEY = "color-theme"
const COOKIE = "color_theme"
const DARK_COLOR = "#18181b"
const LIGHT_COLOR = "#f8fafc"
const YEAR = 31536000

// Site light/dark switch. The reader keeps reader-theme, so this controller stays off chapter pages.
export default class extends Controller {
  connect() {
    if (this.readerPage()) return

    const stored = this.readStored()
    if (stored === "light" || stored === "dark") this.apply(stored === "dark")
  }

  toggle() {
    if (this.readerPage()) return

    this.apply(!document.documentElement.classList.contains("dark"))
  }

  apply(isDark) {
    document.documentElement.classList.toggle("dark", isDark)
    this.writeStored(isDark ? "dark" : "light")
    document.cookie = `${COOKIE}=${isDark ? "dark" : "light"}; path=/; max-age=${YEAR}; SameSite=Lax`

    const themeColor = document.querySelector("meta[name='theme-color']")
    if (themeColor) themeColor.setAttribute("content", isDark ? DARK_COLOR : LIGHT_COLOR)

    document.dispatchEvent(new CustomEvent("baka:theme-change", { detail: { dark: isDark } }))
  }

  readerPage() {
    return document.documentElement.getAttribute("data-reader-theme-page") === "true"
  }

  readStored() {
    try {
      return localStorage.getItem(STORAGE_KEY)
    } catch (_error) {
      return null
    }
  }

  writeStored(value) {
    try {
      localStorage.setItem(STORAGE_KEY, value)
    } catch (_error) {
      // Private mode can block storage; the cookie still keeps the next paint in sync.
    }
  }
}
