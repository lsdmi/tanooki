// Cloudflare challenge pages only run on a full browser navigation. Turbo Drive
// fetches the next page and, on 403, swaps that HTML in as an error render, so
// the challenge scripts never start and the reader sees a blank page.

const CHALLENGE_HEADER = "cf-mitigated"
const CHALLENGE_VALUE = "challenge"

export function isCloudflareChallenge(fetchResponse) {
  return fetchResponse?.header?.(CHALLENGE_HEADER) === CHALLENGE_VALUE
}

export function challengeNavigationUrl(fetchResponse) {
  return fetchResponse?.location?.href || fetchResponse?.response?.url || null
}

export function isPrefetchChallengeTarget(target) {
  return target?.tagName === "A"
}

export function promoteCloudflareChallenge(event, navigate = (url) => window.location.assign(url)) {
  const fetchResponse = event.detail?.fetchResponse
  if (!isCloudflareChallenge(fetchResponse)) return false
  if (isPrefetchChallengeTarget(event.target)) return false

  const url = challengeNavigationUrl(fetchResponse)
  if (!url) return false

  event.preventDefault()
  navigate(url)
  return true
}

if (typeof document !== "undefined") {
  document.addEventListener("turbo:before-fetch-response", (event) => {
    promoteCloudflareChallenge(event)
  })
}
