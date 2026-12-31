import { Controller } from "@hotwired/stimulus"
import { hasMediaSource, reviveMediaSource } from "audiobook_player_media"

const RATES = [1, 1.25, 1.5]
const SPEED_KEY = "audiobook.playbackRate"
const POSITION_PREFIX = "audiobook.position."
const SKIP_SECONDS = 15
const SAVE_EVERY_MS = 2000

export default class extends Controller {
  static targets = [
    "audio", "toggle", "playIcon", "pauseIcon", "progress", "speed", "time",
    "heading", "subheading", "dock"
  ]
  static values = {
    title: String,
    chapter: String,
    nextUrl: String,
    nextPage: String,
    chapterId: String,
    reader: Boolean
  }

  connect() {
    this.lastSavedAt = 0
    this.bindMedia(this.audioTarget)
    this.restoreSpeed()
    this.syncSpeedButton()
    this.syncTime()
    this.bindMediaSession()
    if (this.audioTarget.readyState >= 1) this.onMetadata()
  }

  disconnect() {
    this.savePosition()
    this.audioTarget.pause()
    this.unbindMedia()
    this.stopToolbarObserver()
    if (navigator.mediaSession) navigator.mediaSession.metadata = null
  }

  // Page refresh can morph the player in place and swap the chapter without reconnecting.
  chapterIdValueChanged() {
    if (!this.element.isConnected || !this.hasAudioTarget) return

    this.audioTarget.pause()
    reviveMediaSource(this.audioTarget)
    this.restoreSpeed()
    this.syncToggle()
    this.syncTime()
  }

  bindMedia(audio) {
    this.unbindMedia()
    reviveMediaSource(audio)
    audio.addEventListener("timeupdate", this.syncProgress)
    audio.addEventListener("loadedmetadata", this.onMetadata)
    audio.addEventListener("ended", this.onEnded)
    audio.addEventListener("play", this.onPlay)
    audio.addEventListener("pause", this.onPause)
    this.mediaBound = true
  }

  unbindMedia() {
    if (!this.mediaBound || !this.hasAudioTarget) return

    this.audioTarget.removeEventListener("timeupdate", this.syncProgress)
    this.audioTarget.removeEventListener("loadedmetadata", this.onMetadata)
    this.audioTarget.removeEventListener("ended", this.onEnded)
    this.audioTarget.removeEventListener("play", this.onPlay)
    this.audioTarget.removeEventListener("pause", this.onPause)
    this.mediaBound = false
  }

  choose(event) {
    const button = event.currentTarget
    this.titleValue = button.dataset.audiobookPlayerTitleParam
    this.chapterValue = button.dataset.audiobookPlayerChapterParam
    this.nextUrlValue = button.dataset.audiobookPlayerNextUrlParam || ""
    this.nextPageValue = button.dataset.audiobookPlayerNextPageParam || ""
    this.chapterIdValue = button.dataset.audiobookPlayerChapterIdParam || this.chapterIdFromUrl(button.dataset.audiobookPlayerUrlParam)
    this.markCurrentRow(button)
    this.showDock()
    this.syncHeadings()
    this.loadTrack(button.dataset.audiobookPlayerUrlParam)
  }

  toggle() {
    if (!hasMediaSource(this.audioTarget)) return
    if (!this.audioTarget.src) reviveMediaSource(this.audioTarget)
    if (this.audioTarget.paused) this.audioTarget.play()
    else this.audioTarget.pause()
  }

  seek() {
    if (!this.audioTarget.duration) return
    this.audioTarget.currentTime = (this.progressTarget.value / 1000) * this.audioTarget.duration
    this.progressTarget.style.setProperty("--audiobook-progress", `${this.progressTarget.value / 10}%`)
    this.syncTime()
  }

  skipBack() {
    this.skipBy(-SKIP_SECONDS)
  }

  skipForward() {
    this.skipBy(SKIP_SECONDS)
  }

  cycleSpeed() {
    const current = this.audioTarget.playbackRate
    const index = RATES.findIndex((rate) => rate === current)
    const next = RATES[(index + 1) % RATES.length]
    this.applySpeed(next)
  }

  playNext() {
    if (this.nextPageValue) {
      window.location.assign(this.nextPageValue)
      return
    }
    if (!this.nextUrlValue) return

    const row = this.element.querySelector(
      `[data-audiobook-player-url-param="${CSS.escape(this.nextUrlValue)}"]`
    )
    if (row) row.click()
    else this.loadTrack(this.nextUrlValue)
  }

  syncProgress = () => {
    if (this.audioTarget.duration) {
      const progress = Math.round((this.audioTarget.currentTime / this.audioTarget.duration) * 1000)
      this.progressTarget.value = progress
      this.progressTarget.style.setProperty("--audiobook-progress", `${progress / 10}%`)
    }
    this.syncTime()
    this.savePositionThrottled()
  }

  onMetadata = () => {
    this.restorePosition()
    this.syncProgress()
  }

  onPause = () => {
    this.savePosition()
    this.syncToggle()
  }

  onPlay = () => {
    this.pauseOtherPlayers()
    this.syncToggle()
    this.bindMediaSession()
    this.stickReader()
  }

  onEnded = () => {
    this.clearPosition()
    if (this.nextUrlValue || this.nextPageValue) this.playNext()
    else this.syncToggle()
  }

  loadTrack(url) {
    this.savePosition()
    this.audioTarget.src = url
    this.restoreSpeed()
    const begin = () => {
      this.restorePosition()
      this.audioTarget.play()
    }
    if (this.audioTarget.readyState >= 1) begin()
    else this.audioTarget.addEventListener("loadedmetadata", begin, { once: true })
  }

  skipBy(delta) {
    if (!this.audioTarget.duration) return
    const next = Math.min(this.audioTarget.duration, Math.max(0, this.audioTarget.currentTime + delta))
    this.audioTarget.currentTime = next
    this.syncProgress()
    this.savePosition()
  }

  applySpeed(rate) {
    this.audioTarget.playbackRate = rate
    this.writeStorage(SPEED_KEY, String(rate))
    this.syncSpeedButton()
  }

  restoreSpeed() {
    const stored = Number(this.readStorage(SPEED_KEY))
    this.applySpeed(RATES.includes(stored) ? stored : 1)
  }

  restorePosition() {
    const saved = Number(this.readStorage(this.positionKey()))
    const duration = this.audioTarget.duration
    if (!saved || !duration) return
    if (saved > 1 && saved < duration - 5) this.audioTarget.currentTime = saved
  }

  savePositionThrottled() {
    const now = Date.now()
    if (now - this.lastSavedAt < SAVE_EVERY_MS) return
    this.savePosition()
  }

  savePosition() {
    if (!this.audioTarget.getAttribute("src") || !this.positionKey()) return
    this.lastSavedAt = Date.now()
    this.writeStorage(this.positionKey(), String(this.audioTarget.currentTime || 0))
  }

  clearPosition() {
    if (!this.positionKey()) return
    this.removeStorage(this.positionKey())
  }

  positionKey() {
    const id = this.chapterIdValue || this.chapterIdFromUrl(this.audioTarget.getAttribute("src"))
    return id ? `${POSITION_PREFIX}${id}` : ""
  }

  chapterIdFromUrl(url) {
    const match = String(url || "").match(/\/chapters\/(\d+)\/audio/)
    return match ? match[1] : ""
  }

  syncToggle = () => {
    const playing = !this.audioTarget.paused
    this.toggleTarget.setAttribute("aria-label", playing ? "Пауза" : "Слухати")
    if (this.hasPlayIconTarget) this.playIconTarget.classList.toggle("hidden", playing)
    if (this.hasPauseIconTarget) this.pauseIconTarget.classList.toggle("hidden", !playing)
  }

  syncTime() {
    if (!this.hasTimeTarget) return
    const current = this.formatClock(this.audioTarget.currentTime)
    const total = this.audioTarget.duration ? this.formatClock(this.audioTarget.duration) : (this.timeTarget.textContent.split(" / ")[1] || "--:--")
    this.timeTarget.textContent = `${current} / ${total}`
  }

  formatClock(seconds) {
    const value = Math.max(0, Math.floor(Number(seconds) || 0))
    const hours = Math.floor(value / 3600)
    const minutes = Math.floor((value % 3600) / 60)
    const rest = String(value % 60).padStart(2, "0")
    if (hours > 0) return `${hours}:${String(minutes).padStart(2, "0")}:${rest}`
    return `${minutes}:${rest}`
  }

  showDock() {
    if (!this.hasDockTarget) return
    this.dockTarget.hidden = false
    this.dockTarget.classList.remove("hidden")
  }

  syncHeadings() {
    if (this.hasHeadingTarget) this.headingTarget.textContent = this.chapterValue
    if (this.hasSubheadingTarget) this.subheadingTarget.textContent = this.titleValue
  }

  syncSpeedButton() {
    if (!this.hasSpeedTarget) return
    const rate = this.audioTarget.playbackRate || 1
    this.speedTarget.textContent = `${rate}×`
  }

  markCurrentRow(button) {
    this.element.querySelectorAll("[data-audiobook-player-row]").forEach((row) => {
      row.classList.toggle("text-fg-brand", row === button)
      row.setAttribute("aria-current", row === button ? "true" : "false")
    })
  }

  pauseOtherPlayers() {
    document.querySelectorAll("audio").forEach((audio) => {
      if (audio !== this.audioTarget) audio.pause()
    })
  }

  bindMediaSession() {
    if (!navigator.mediaSession) return
    navigator.mediaSession.metadata = new MediaMetadata({
      title: this.chapterValue,
      artist: this.titleValue
    })
    navigator.mediaSession.setActionHandler("play", () => this.audioTarget.play())
    navigator.mediaSession.setActionHandler("pause", () => this.audioTarget.pause())
    navigator.mediaSession.setActionHandler("seekbackward", () => this.skipBack())
    navigator.mediaSession.setActionHandler("seekforward", () => this.skipForward())
  }

  stickReader() {
    if (!this.readerValue) return
    this.element.classList.add("sticky", "z-40", "shadow-sm", "backdrop-blur-md")
    this.observeToolbar()
    this.syncReaderOffset()
  }

  observeToolbar() {
    if (this.toolbarObserver) return
    this.toolbar = this.element.closest(".immersive-reader")?.querySelector(".reader-toolbar")
    if (!this.toolbar) return
    this.toolbarObserver = new MutationObserver(() => this.syncReaderOffset())
    this.toolbarObserver.observe(this.toolbar, { attributes: true, attributeFilter: ["class"] })
  }

  stopToolbarObserver() {
    this.toolbarObserver?.disconnect()
    this.toolbarObserver = null
  }

  syncReaderOffset() {
    if (!this.readerValue || !this.element.classList.contains("sticky")) return
    const hidden = this.toolbar?.classList.contains("-translate-y-full")
    this.element.classList.toggle("top-0", Boolean(hidden))
    this.element.classList.toggle("top-10", !hidden)
  }

  readStorage(key) {
    try {
      return window.localStorage.getItem(key)
    } catch {
      return null
    }
  }

  writeStorage(key, value) {
    try {
      window.localStorage.setItem(key, value)
    } catch {
      // Private mode can block localStorage; playback still works.
    }
  }

  removeStorage(key) {
    try {
      window.localStorage.removeItem(key)
    } catch {
      // Ignore storage errors on teardown.
    }
  }
}
