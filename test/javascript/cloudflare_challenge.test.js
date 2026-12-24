import { test } from "node:test"
import assert from "node:assert/strict"
import {
  challengeNavigationUrl,
  isCloudflareChallenge,
  promoteCloudflareChallenge
} from "../../app/javascript/cloudflare_challenge.js"

const AUTHOR_URL = "https://baka.in.ua/fictions/alphabetical?author=Marshal+Carper"

function challengeResponse({ header = "challenge", url = AUTHOR_URL } = {}) {
  return {
    header: (name) => (name === "cf-mitigated" ? header : null),
    location: url ? { href: url } : null,
    response: { url }
  }
}

function challengeEvent({ fetchResponse = challengeResponse(), target = { tagName: "HTML" } } = {}) {
  let prevented = false
  return {
    target,
    detail: { fetchResponse },
    preventDefault() {
      prevented = true
    },
    get prevented() {
      return prevented
    }
  }
}

test("a cf-mitigated challenge header is treated as a Cloudflare challenge", () => {
  assert.equal(isCloudflareChallenge(challengeResponse()), true)
  assert.equal(isCloudflareChallenge(challengeResponse({ header: null })), false)
  assert.equal(isCloudflareChallenge(null), false)
})

test("the challenge URL prefers the fetch location", () => {
  assert.equal(challengeNavigationUrl(challengeResponse()), AUTHOR_URL)
  assert.equal(challengeNavigationUrl({ response: { url: AUTHOR_URL } }), AUTHOR_URL)
  assert.equal(challengeNavigationUrl({}), null)
})

test("a challenged Turbo visit becomes a full browser navigation", () => {
  const event = challengeEvent()
  const navigated = []

  assert.equal(promoteCloudflareChallenge(event, (url) => navigated.push(url)), true)
  assert.equal(event.prevented, true)
  assert.deepEqual(navigated, [AUTHOR_URL])
})

test("a normal Turbo response stays on Drive", () => {
  const event = challengeEvent({ fetchResponse: challengeResponse({ header: null }) })
  const navigated = []

  assert.equal(promoteCloudflareChallenge(event, (url) => navigated.push(url)), false)
  assert.equal(event.prevented, false)
  assert.deepEqual(navigated, [])
})

test("hover prefetch of a challenged link does not navigate away", () => {
  const event = challengeEvent({ target: { tagName: "A" } })
  const navigated = []

  assert.equal(promoteCloudflareChallenge(event, (url) => navigated.push(url)), false)
  assert.equal(event.prevented, false)
  assert.deepEqual(navigated, [])
})
