import { readFileSync } from "node:fs"
import { test } from "node:test"
import assert from "node:assert/strict"

const source = readFileSync(new URL("../../app/javascript/cookie_consent.js", import.meta.url), "utf8")
const adblock = readFileSync(new URL("../../app/javascript/adblock_detect.js", import.meta.url), "utf8")

test("turbo load resyncs adsense and drops the script when ads are off", () => {
  assert.match(source, /document\.addEventListener\('turbo:load', initConsentUi\)/)
  assert.match(source, /function syncAdSense\(\) \{[\s\S]*removeAdSense\(\)/)
  assert.match(source, /document\.body\.dataset\.loadAdsense === 'true'/)
})

test("adblock check stays off when both adsense flags are false", () => {
  assert.match(adblock, /body\.dataset\.loadAdsense === "true" \|\| body\.dataset\.adblockCheck === "true"/)
  assert.match(adblock, /classList\.remove\("adblock-likely"\)/)
})
