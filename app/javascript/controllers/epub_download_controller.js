import { Controller } from "@hotwired/stimulus"
import { showErrorMessage } from "flash_toast"

export default class extends Controller {
  static targets = ["button", "icon", "text"]
  static values = { url: String, params: Object }

  connect() {
    // Store original button content
    this.originalContent = this.buttonTarget.innerHTML
    this.isDownloading = false
  }

  disconnect() {
    if (this._resetTimeout) {
      clearTimeout(this._resetTimeout)
      this._resetTimeout = null
    }
    this.isDownloading = false
  }

  async download(event) {
    event.preventDefault()

    // Prevent multiple clicks if already downloading
    if (this.isDownloading) {
      return
    }

    this.isDownloading = true
    this.disableButton()
    this.showDownloadingState()

    try {
      const exportRequest = await this.startExport()
      this.showPreparingState()
      const downloadUrl = await this.waitForDownloadUrl(exportRequest.status_url)
      await this.downloadFile(downloadUrl)
      this.showSuccessState()
    } catch (error) {
      console.error('Download failed:', error)
      this.showErrorState()
      // Only text the server wrote for the reader (too large, build failed); network errors stay on the button.
      if (error.userMessage) showErrorMessage(error.userMessage)
    } finally {
      // Re-enable button after a short delay
      this._resetTimeout = setTimeout(() => {
        this.enableButton()
        this.resetButtonState()
        this.isDownloading = false
        this._resetTimeout = null
      }, 2000)
    }
  }

  // A 429 means two of the user's own exports are still building; wait for a free slot.
  async startExport() {
    for (let attempt = 0; attempt < 120; attempt++) {
      if (!this.isDownloading) throw new Error('Export cancelled')

      const response = await fetch(this.exportUrl(), {
        method: 'GET',
        headers: {
          'Accept': 'application/json',
          'X-CSRF-Token': this.csrfToken()
        }
      })

      if (response.status === 429 && this.jsonResponse(response)) {
        this.showWaitingState()
        await this.delay(5000)
        continue
      }

      if (response.status === 422 && this.jsonResponse(response)) {
        throw await this.serverError(response)
      }

      if (!response.ok || !this.jsonResponse(response)) {
        throw new Error(`Export request failed with status ${response.status}`)
      }

      return response.json()
    }

    throw new Error('Export queue still busy')
  }

  exportUrl() {
    let url = this.urlValue
    if (!this.hasParamsValue) return url

    const urlParams = new URLSearchParams()
    Object.entries(this.paramsValue).forEach(([key, value]) => {
      if (Array.isArray(value)) {
        value.forEach(v => urlParams.append(`${key}[]`, v))
      } else {
        urlParams.append(key, value)
      }
    })
    return `${url}?${urlParams.toString()}`
  }

  csrfToken() {
    return document.querySelector('meta[name="csrf-token"]')?.getAttribute('content')
  }

  async serverError(response) {
    const payload = await response.json()
    return this.exportError(payload.error_message, `Export request failed with status ${response.status}`)
  }

  exportError(userMessage, fallback) {
    const error = new Error(userMessage || fallback)
    error.userMessage = userMessage
    return error
  }

  jsonResponse(response) {
    return response.headers.get('content-type')?.includes('application/json')
  }

  async waitForDownloadUrl(statusUrl) {
    for (let attempt = 0; attempt < 300; attempt++) {
      const response = await fetch(statusUrl, { headers: { 'Accept': 'application/json' } })
      if (!response.ok) throw new Error(`Status request failed with status ${response.status}`)

      const payload = await response.json()
      if (payload.status === 'ready' && payload.download_url) return payload.download_url
      if (payload.status === 'failed' || payload.status === 'expired') {
        throw this.exportError(payload.error_message, `Export ${payload.status}`)
      }

      await this.delay(2000)
    }

    throw new Error('Export timed out')
  }

  delay(ms) {
    return new Promise(resolve => setTimeout(resolve, ms))
  }

  async downloadFile(downloadUrl) {
    const response = await fetch(downloadUrl)
    if (!response.ok) throw new Error(`Download failed with status ${response.status}`)

    const blob = await response.blob()
    const contentDisposition = response.headers.get('content-disposition')
    const filename = this.filenameFromHeader(contentDisposition)

    const url = window.URL.createObjectURL(blob)
    const link = document.createElement('a')
    link.href = url
    link.download = filename
    document.body.appendChild(link)
    link.click()
    document.body.removeChild(link)
    window.URL.revokeObjectURL(url)
  }

  filenameFromHeader(contentDisposition) {
    if (!contentDisposition) return 'download.epub'

    const filenameMatch = contentDisposition.match(/filename[^;=\n]*=((['"]).*?\2|[^;\n]*)/)
    return filenameMatch ? filenameMatch[1].replace(/['"]/g, '') : 'download.epub'
  }

  disableButton() {
    this.buttonTarget.disabled = true
    this.buttonTarget.classList.add('opacity-50', 'cursor-not-allowed')
    this.buttonTarget.classList.remove('hover:bg-surface-hover', 'hover:text-fg')
  }

  enableButton() {
    this.buttonTarget.disabled = false
    this.buttonTarget.classList.remove('opacity-50', 'cursor-not-allowed')
    this.buttonTarget.classList.add('hover:bg-surface-hover', 'hover:text-fg')
  }

  showDownloadingState() {
    this.showSpinnerState('Завантаження...')
  }

  showWaitingState() {
    this.showSpinnerState('У черзі...')
  }

  showPreparingState() {
    this.showSpinnerState('Готуємо EPUB...')
  }

  showSpinnerState(label) {
    this.buttonTarget.innerHTML = `
      <div class="flex items-center space-x-1">
        <svg class="animate-spin h-4 w-4" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
          <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
          <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
        </svg>
        <span class="text-xs">${label}</span>
      </div>
    `
  }

  showSuccessState() {
    this.buttonTarget.innerHTML = `
      <div class="flex items-center space-x-1">
        <svg class="h-4 w-4 text-green-500" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke="currentColor">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7" />
        </svg>
        <span class="text-xs">Готово!</span>
      </div>
    `
  }

  showErrorState() {
    this.buttonTarget.innerHTML = `
      <div class="flex items-center space-x-1">
        <svg class="h-4 w-4 text-status-danger-solid" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke="currentColor">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
        </svg>
        <span class="text-xs">Помилка!</span>
      </div>
    `
  }

  resetButtonState() {
    this.buttonTarget.innerHTML = this.originalContent
  }
}
