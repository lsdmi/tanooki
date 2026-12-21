import { Controller } from "@hotwired/stimulus"
import consumer from "channels/consumer"

export default class extends Controller {
  static targets = ["toggle", "window", "close", "messages", "input", "send", "resizeHandleTopLeft"]
  static turboNavigationPending = false
  static turboNavigationBound = false

  connect() {
    this.bindTurboNavigationTracking()

    this.isSignedIn = this.element.querySelector('[data-chat-widget-target="input"]') !== null

    this.restoreNavigationState()
    if (!this.initialized) {
      this.initialized = this.hasExistingMessages()
    }
    this.isLoading = false

    if (this.initialized) {
      this.setupFullEventListeners()
      this.connectSubscription()
    }

    this.setupBasicEventListeners()
    this.bindMobileViewport()

    if (this.hasResizeHandleTopLeftTarget && this.hasWindowTarget) {
      this.resizeHandleTopLeftTarget.addEventListener('mousedown', this.startResizeTopLeft)
    }
  }

  disconnect() {
    if (this.constructor.turboNavigationPending) {
      this.preserveNavigationState()
      if (this.subscription) {
        this.subscription.unsubscribe()
        this.subscription = null
      }
    } else {
      this.cleanup()
    }

    this.removeBasicEventListeners()
    this.removeFullEventListeners()
    this.unbindMobileViewport()
    this.unlockMobileChat()

    if (this.hasResizeHandleTopLeftTarget) {
      this.resizeHandleTopLeftTarget.removeEventListener('mousedown', this.startResizeTopLeft)
    }
    this.removeResizeListeners()
  }

  static bindTurboNavigationTracking() {
    if (this.turboNavigationBound) return
    this.turboNavigationBound = true

    document.addEventListener("turbo:before-visit", () => {
      this.turboNavigationPending = true
    })

    document.addEventListener("turbo:load", () => {
      this.turboNavigationPending = false
    })
  }

  bindTurboNavigationTracking() {
    this.constructor.bindTurboNavigationTracking()
  }

  preserveNavigationState() {
    this.element._chatWidgetState = { initialized: this.initialized }
  }

  restoreNavigationState() {
    const preserved = this.element._chatWidgetState
    if (!preserved) return

    this.initialized = preserved.initialized
    delete this.element._chatWidgetState
  }

  hasExistingMessages() {
    return this.hasMessagesTarget && this.messagesTarget.querySelector("[data-message-id]") !== null
  }

  cleanup() {
    try {
      if (this.subscription) {
        this.subscription.unsubscribe()
        this.subscription = null
      }
      this.initialized = false
    } catch (error) {
      console.error("Error during cleanup:", error)
    }
  }

  setupBasicEventListeners() {
    try {
      this.boundHandleToggleClick = this.boundHandleToggleClick || (() => this.handleToggleClick())
      this.boundCloseChat = this.boundCloseChat || (() => this.closeChat())

      if (this.hasToggleTarget && this.toggleTarget) {
        this.toggleTarget.addEventListener('click', this.boundHandleToggleClick)
      }

      if (this.hasCloseTarget && this.closeTarget) {
        this.closeTarget.addEventListener('click', this.boundCloseChat)
      }
    } catch (error) {
      console.error("Error setting up basic event listeners:", error)
    }
  }

  removeBasicEventListeners() {
    if (this.hasToggleTarget && this.toggleTarget && this.boundHandleToggleClick) {
      this.toggleTarget.removeEventListener('click', this.boundHandleToggleClick)
    }

    if (this.hasCloseTarget && this.closeTarget && this.boundCloseChat) {
      this.closeTarget.removeEventListener('click', this.boundCloseChat)
    }
  }

  async handleToggleClick() {
    try {
      if (!this.initialized && !this.isLoading) {
        await this.initializeChat()
      }

      this.toggleChat()
    } catch (error) {
      console.error("Error handling toggle click:", error)
    }
  }

  async initializeChat() {
    try {
      if (this.initialized || this.isLoading) return

      this.isLoading = true
      this.showLoadingState()
      this.setupFullEventListeners()

      await this.loadRecentMessages()

      this.connectSubscription()
      this.initialized = true
    } catch (error) {
      console.error("Error initializing chat:", error)
      this.showLoadError()
    } finally {
      this.isLoading = false
    }
  }

  connectSubscription() {
    if (this.subscription) return

    this.subscription = consumer.subscriptions.create("ChatChannel", {
      received: (data) => {
        this.addMessage(data)
      }
    })
  }

  showLoadingState() {
    try {
      if (this.hasMessagesTarget && this.messagesTarget) {
        this.messagesTarget.innerHTML = `
          <div class="flex items-center justify-center h-full">
            <div class="flex items-center space-x-2 text-fg-muted">
              <div class="animate-spin rounded-full h-4 w-4 border-b-2 border-brand"></div>
              <span class="text-sm">Завантаження чату...</span>
            </div>
          </div>
        `
      }
    } catch (error) {
      console.error("Error showing loading state:", error)
    }
  }

  showLoadError() {
    try {
      if (!this.hasMessagesTarget || !this.messagesTarget) return

      this.messagesTarget.innerHTML = `
        <div class="flex items-center justify-center h-full px-4 text-center">
          <p class="text-sm text-fg-muted">
            Не вдалося завантажити чат. Спробуйте оновити сторінку.
          </p>
        </div>
      `
    } catch (error) {
      console.error("Error showing load error:", error)
    }
  }

  setupFullEventListeners() {
    try {
      if (!this.isSignedIn) return

      this.boundSendMessage = this.boundSendMessage || (() => this.sendMessage())
      this.boundInputKeypress = this.boundInputKeypress || ((e) => {
        if (e.key === 'Enter' && !e.shiftKey) {
          e.preventDefault()
          this.sendMessage()
        }
      })

      if (this.hasSendTarget && this.sendTarget) {
        this.sendTarget.addEventListener('click', this.boundSendMessage)
      }

      if (this.hasInputTarget && this.inputTarget) {
        this.inputTarget.addEventListener('keypress', this.boundInputKeypress)
        this.boundInputFocus = this.boundInputFocus || (() => this.scheduleMobileViewportSync())
        this.inputTarget.addEventListener('focus', this.boundInputFocus)
        this.inputTarget.addEventListener('blur', this.boundInputFocus)
      }
    } catch (error) {
      console.error("Error setting up full event listeners:", error)
    }
  }

  removeFullEventListeners() {
    if (this.hasSendTarget && this.sendTarget && this.boundSendMessage) {
      this.sendTarget.removeEventListener('click', this.boundSendMessage)
    }

    if (this.hasInputTarget && this.inputTarget && this.boundInputKeypress) {
      this.inputTarget.removeEventListener('keypress', this.boundInputKeypress)
    }

    if (this.hasInputTarget && this.inputTarget && this.boundInputFocus) {
      this.inputTarget.removeEventListener('focus', this.boundInputFocus)
      this.inputTarget.removeEventListener('blur', this.boundInputFocus)
    }
  }

  toggleChat() {
    try {
      if (this.hasWindowTarget && this.windowTarget) {
        this.windowTarget.classList.toggle('hidden')
        if (!this.windowTarget.classList.contains('hidden')) {
          if (this.hasInputTarget && this.inputTarget && this.isSignedIn && this.shouldFocusInput()) {
            this.inputTarget.focus({ preventScroll: true })
          }
          this.scrollToBottom()
        }
        this.syncMobileChat()
      }
    } catch (error) {
      console.error("Error toggling chat:", error)
    }
  }

  shouldFocusInput() {
    return window.matchMedia("(hover: hover) and (pointer: fine)").matches
  }

  bindMobileViewport() {
    this.boundSyncMobileViewport = this.boundSyncMobileViewport || (() => this.scheduleMobileViewportSync())
    window.visualViewport?.addEventListener("resize", this.boundSyncMobileViewport)
    window.visualViewport?.addEventListener("scroll", this.boundSyncMobileViewport)
    window.addEventListener("resize", this.boundSyncMobileViewport)
  }

  unbindMobileViewport() {
    if (!this.boundSyncMobileViewport) return

    window.visualViewport?.removeEventListener("resize", this.boundSyncMobileViewport)
    window.visualViewport?.removeEventListener("scroll", this.boundSyncMobileViewport)
    window.removeEventListener("resize", this.boundSyncMobileViewport)
  }

  mobileChat() {
    return window.matchMedia("(max-width: 767px)").matches
  }

  chatOpen() {
    return this.hasWindowTarget && !this.windowTarget.classList.contains("hidden")
  }

  syncMobileChat() {
    if (!this.mobileChat() || !this.chatOpen()) {
      this.unlockMobileChat()
      this.clearMobileChatFrame()
      return
    }

    this.lockMobileChat()
    this.scheduleMobileViewportSync()
  }

  scheduleMobileViewportSync() {
    this.syncMobileViewport()
    requestAnimationFrame(() => this.syncMobileViewport())
    window.clearTimeout(this.mobileViewportTimer)
    this.mobileViewportTimer = window.setTimeout(() => this.syncMobileViewport(), 300)
  }

  syncMobileViewport() {
    if (!this.mobileChat() || !this.chatOpen() || !this.hasWindowTarget) return

    const viewport = window.visualViewport
    const offsetTop = viewport?.offsetTop || 0
    const visibleHeight = viewport?.height || window.innerHeight
    const keyboardInset = Math.max(0, window.innerHeight - visibleHeight - offsetTop)
    const keyboardOpen = keyboardInset > 80
    const bottomGap = keyboardOpen ? keyboardInset + 8 : 80
    const maxHeight = Math.max(220, visibleHeight - bottomGap - 12)

    this.element.style.bottom = `${bottomGap}px`
    this.element.style.transform = offsetTop ? `translateY(${offsetTop}px)` : ""
    this.windowTarget.style.height = `${Math.min(384, maxHeight)}px`

    if (this.bodyLocked) window.scrollTo(0, 0)
  }

  clearMobileChatFrame() {
    this.element.style.bottom = ""
    this.element.style.transform = ""
    if (this.hasWindowTarget) this.windowTarget.style.height = ""
  }

  lockMobileChat() {
    if (this.bodyLocked) return

    this.lockedScrollY = window.scrollY
    document.documentElement.classList.add("chat-mobile-open")
    document.body.style.position = "fixed"
    document.body.style.top = `-${this.lockedScrollY}px`
    document.body.style.left = "0"
    document.body.style.right = "0"
    document.body.style.width = "100%"
    this.bodyLocked = true
  }

  unlockMobileChat() {
    if (!this.bodyLocked) return

    const scrollY = this.lockedScrollY || 0
    document.documentElement.classList.remove("chat-mobile-open")
    document.body.style.position = ""
    document.body.style.top = ""
    document.body.style.left = ""
    document.body.style.right = ""
    document.body.style.width = ""
    this.bodyLocked = false
    window.scrollTo(0, scrollY)
  }

  closeChat() {
    try {
      if (this.hasWindowTarget && this.windowTarget) {
        this.windowTarget.classList.add('hidden')
        this.syncMobileChat()
      }
    } catch (error) {
      console.error("Error closing chat:", error)
    }
  }

  sendMessage() {
    try {
      if (!this.isSignedIn) return

      if (this.hasInputTarget && this.inputTarget) {
        const message = this.inputTarget.value.trim()
        if (message && this.subscription) {
          this.stickToBottom = true
          this.subscription.perform('speak', { message: message })
          this.inputTarget.value = ''
        }
      }
    } catch (error) {
      console.error("Error sending message:", error)
    }
  }

  async loadRecentMessages() {
    const response = await fetch('/chat/recent_messages')
    if (!response.ok) throw new Error(`HTTP ${response.status}`)

    const data = await response.json()
    if (!data.messages || !Array.isArray(data.messages)) return

    if (this.hasMessagesTarget && this.messagesTarget) {
      this.messagesTarget.innerHTML = ''
    }

    data.messages.forEach(message => {
      this.addMessage(message)
    })
    this.scrollToBottom()
  }

  addMessage(data) {
    try {
      if (!this.hasMessagesTarget || !this.messagesTarget || !data) return

      const authorName = data.user_name || 'User'
      const lastMessage = this.messagesTarget.lastElementChild
      const dayKey = data.created_at ? new Date(data.created_at).toDateString() : ''
      const newDay = Boolean(dayKey) && (!lastMessage || lastMessage.dataset.day !== dayKey)
      const grouped = Boolean(!newDay && lastMessage && lastMessage.dataset.userName === authorName)

      if (newDay) {
        this.messagesTarget.insertAdjacentHTML('beforeend', `
        <div class="-mx-3.5 flex items-center gap-3 py-1.5" data-day="${dayKey}">
          <span class="h-px flex-1 bg-line/70"></span>
          <span class="text-[10px] font-semibold uppercase tracking-[0.14em] text-fg-muted">${this.dayLabel(data.created_at)}</span>
          <span class="h-px flex-1 bg-line/70"></span>
        </div>
      `)
      }

      const defaultAvatar = `data:image/svg+xml;base64,${this.safeBtoa(`
        <svg xmlns="http://www.w3.org/2000/svg" width="28" height="28" viewBox="0 0 28 28">
          <circle cx="14" cy="14" r="14" fill="#d97706"/>
          <text x="14" y="18" text-anchor="middle" fill="#09090b" font-size="11" font-weight="600" font-family="Arial, sans-serif">
            ${authorName.charAt(0).toUpperCase()}
          </text>
        </svg>
      `)}`

      const avatarUrl = data.user_avatar || defaultAvatar
      const messageHtml = grouped
        ? `
        <div class="-mx-3.5 py-0.5 pl-[3.25rem] pr-3.5 transition-colors hover:bg-brand-subtle/30" data-message-id="${data.id || Date.now()}" data-user-name="${this.escapeHtml(authorName)}" data-day="${dayKey}">
          <p class="text-[13px] leading-snug text-fg break-words">
            ${this.escapeHtml(data.content || '')}
          </p>
        </div>
      `
        : `
        <div class="-mx-3.5 flex items-start gap-2.5 px-3.5 transition-colors hover:bg-brand-subtle/30 ${newDay || !lastMessage ? 'pt-1' : 'border-t border-line/50 pt-2.5'}" data-message-id="${data.id || Date.now()}" data-user-name="${this.escapeHtml(authorName)}" data-day="${dayKey}">
          <div class="shrink-0 pt-0.5">
            <img src="${avatarUrl}" alt="${this.escapeHtml(authorName)}" class="size-7 rounded-full object-cover ring-1 ring-brand/40">
          </div>
          <div class="min-w-0 flex-1">
            <div class="flex items-baseline gap-2">
              <span class="truncate text-[13px] font-semibold text-fg">
                ${this.escapeHtml(authorName)}
              </span>
              <span class="shrink-0 text-[11px] text-fg-muted">
                ${this.escapeHtml(data.formatted_time || 'now')}
              </span>
            </div>
            <p class="mt-0.5 text-[13px] leading-snug text-fg break-words">
              ${this.escapeHtml(data.content || '')}
            </p>
          </div>
        </div>
      `

      this.messagesTarget.insertAdjacentHTML('beforeend', messageHtml)

      if (this.stickToBottom || this.isNearBottom()) {
        this.scrollToBottom(this.messagesTarget)
        this.stickToBottom = false
      }
    } catch (error) {
      console.error("Error adding message:", error)
    }
  }

  dayLabel(isoDate) {
    const date = new Date(isoDate)
    const today = new Date()
    const yesterday = new Date(today)
    yesterday.setDate(today.getDate() - 1)

    if (date.toDateString() === today.toDateString()) return 'Сьогодні'
    if (date.toDateString() === yesterday.toDateString()) return 'Вчора'
    return date.toLocaleDateString('uk-UA', { day: '2-digit', month: '2-digit' })
  }

  scrollToBottom(container = this.messagesTarget) {
    try {
      if (!container) return

      const scroll = () => {
        container.scrollTop = container.scrollHeight
      }

      scroll()
      requestAnimationFrame(scroll)

      const lastMessage = container.lastElementChild
      lastMessage?.querySelectorAll('img').forEach((img) => {
        if (img.complete) return
        img.addEventListener('load', scroll, { once: true })
      })
    } catch (error) {
      console.error("Error scrolling to bottom:", error)
    }
  }

  isNearBottom() {
    if (!this.hasMessagesTarget || !this.messagesTarget) return true

    const { scrollTop, scrollHeight, clientHeight } = this.messagesTarget
    return scrollHeight - scrollTop - clientHeight < 48
  }

  escapeHtml(text) {
    try {
      if (!text) return ''
      const div = document.createElement('div')
      div.textContent = text
      return div.innerHTML
    } catch (error) {
      console.error("Error escaping HTML:", error)
      return text || ''
    }
  }

  safeBtoa(str) {
    try {
      return btoa(unescape(encodeURIComponent(str)))
    } catch (error) {
      console.error("Error encoding to base64:", error)
      return btoa(`
        <svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 32 32">
          <circle cx="16" cy="16" r="16" fill="#0891b2"/>
          <text x="16" y="20" text-anchor="middle" fill="white" font-size="12" font-family="Arial, sans-serif">U</text>
        </svg>
      `)
    }
  }

  startResizeTopLeft = (e) => {
    e.preventDefault()
    this._startX = e.clientX
    this._startY = e.clientY
    this._startWidth = this.windowTarget.offsetWidth
    this._startHeight = this.windowTarget.offsetHeight
    document.addEventListener('mousemove', this.doResizeTopLeft)
    document.addEventListener('mouseup', this.stopResizeTopLeft)
  }

  doResizeTopLeft = (e) => {
    const minWidth = 240
    const minHeight = 240
    const maxWidth = 600
    const maxHeight = 800
    let dx = e.clientX - this._startX
    let dy = e.clientY - this._startY
    let newWidth = this._startWidth - dx
    let newHeight = this._startHeight - dy
    newWidth = Math.max(minWidth, Math.min(maxWidth, newWidth))
    newHeight = Math.max(minHeight, Math.min(maxHeight, newHeight))
    this.windowTarget.style.width = newWidth + 'px'
    this.windowTarget.style.height = newHeight + 'px'
  }

  stopResizeTopLeft = () => {
    document.removeEventListener('mousemove', this.doResizeTopLeft)
    document.removeEventListener('mouseup', this.stopResizeTopLeft)
  }

  removeResizeListeners() {
    document.removeEventListener('mousemove', this.doResizeTopLeft)
    document.removeEventListener('mouseup', this.stopResizeTopLeft)
  }
}
