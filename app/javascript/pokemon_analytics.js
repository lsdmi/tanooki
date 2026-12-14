// GA4 Pokémon funnels (Phase 7). window.gtag exists only after cookie consent in production
// (see cookie_consent.js). Markers use data-pokemon-analytics-event, same idea as search_analytics.
;(function () {
  'use strict'

  var CONSENT_KEY = 'baka_cookie_consent_v1'
  var WAIT_ATTEMPTS = 15
  var WAIT_STEP_MS = 200

  function whenGtag(callback, attempts) {
    if (typeof window.gtag === 'function') return callback()
    if (attempts <= 0 || localStorage.getItem(CONSENT_KEY) !== 'accepted') return
    window.setTimeout(function () {
      whenGtag(callback, attempts - 1)
    }, WAIT_STEP_MS)
  }

  function sendEvent(name, params) {
    whenGtag(function () {
      window.gtag('event', name, params || {})
    }, WAIT_ATTEMPTS)
  }

  function parseParams(raw) {
    if (!raw) return {}
    try {
      var value = JSON.parse(raw)
      return value && typeof value === 'object' ? value : {}
    } catch (_error) {
      return {}
    }
  }

  function trackMarker(marker) {
    if (!marker || marker.dataset.pokemonAnalyticsSent === '1') return

    var name = marker.dataset.pokemonAnalyticsEvent
    if (!name) return

    marker.dataset.pokemonAnalyticsSent = '1'
    sendEvent(name, parseParams(marker.dataset.pokemonAnalyticsParams))
    marker.remove()
  }

  function trackRoot(root) {
    if (!root || !root.querySelectorAll) return
    root.querySelectorAll('[data-pokemon-analytics-event]').forEach(trackMarker)
  }

  window.bakaPokemonAnalytics = {
    track: sendEvent,
    trackMarkers: trackRoot
  }

  document.addEventListener('turbo:load', function () {
    trackRoot(document)
  })

  document.addEventListener('turbo:frame-load', function (event) {
    trackRoot(event.target)
  })

  document.addEventListener('turbo:before-stream-render', function (event) {
    var template = event.target && event.target.templateElement
    if (!template) return
    trackRoot(template.content)
  })

  trackRoot(document)
})()
