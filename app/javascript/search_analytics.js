// GA4 search events: `search` once per query, `select_search_result` on a result click.
// window.gtag exists only after cookie consent and only in production (see cookie_consent.js),
// so nothing is sent without consent, and nothing breaks in dev.
;(function () {
  'use strict'

  var CONSENT_KEY = 'baka_cookie_consent_v1'
  var WAIT_ATTEMPTS = 15
  var WAIT_STEP_MS = 200

  // gtag loads asynchronously after consent; wait briefly for it instead of dropping the first event.
  function whenGtag(callback, attempts) {
    if (typeof window.gtag === 'function') return callback()
    if (attempts <= 0 || localStorage.getItem(CONSENT_KEY) !== 'accepted') return
    window.setTimeout(function () {
      whenGtag(callback, attempts - 1)
    }, WAIT_STEP_MS)
  }

  function sendEvent(name, params) {
    whenGtag(function () {
      window.gtag('event', name, params)
    }, WAIT_ATTEMPTS)
  }

  // The server renders a hidden marker once per search. A Сховище frame that keeps the same query
  // (a filter change) is not a new search, so it is skipped. The frame element remembers the last query.
  function trackSearchMarker(root) {
    var marker = root.querySelector && root.querySelector('[data-search-analytics]')
    if (!marker) return

    marker.remove()

    var term = marker.dataset.term
    var frame = marker.closest('turbo-frame')
    if (frame) {
      if (frame.dataset.searchAnalyticsTerm === term) return
      frame.dataset.searchAnalyticsTerm = term
    }

    sendEvent('search', {
      search_term: term,
      results_count: Number(marker.dataset.results),
      search_source: marker.dataset.source
    })
  }

  document.addEventListener('click', function (event) {
    var link = event.target.closest && event.target.closest('[data-search-result]')
    if (!link) return

    sendEvent('select_search_result', {
      result_type: link.dataset.searchResult,
      result_position: Number(link.dataset.searchPosition),
      search_source: link.dataset.searchSource
    })
  })

  document.addEventListener('turbo:load', function () {
    trackSearchMarker(document)
  })

  document.addEventListener('turbo:frame-load', function (event) {
    trackSearchMarker(event.target)
  })

  // Loaded after the window load event, so the first page's marker is already in the DOM.
  trackSearchMarker(document)
})()
