import { test } from "node:test"
import assert from "node:assert/strict"
import { hasMediaSource, mediaSource, reviveMediaSource } from "../../app/javascript/audiobook_player_media.js"

function fakeAudio({ attr = "", src = "" } = {}) {
  return {
    src,
    getAttribute(name) {
      return name === "src" ? attr : null
    }
  }
}

test("reads the source from the src attribute", () => {
  assert.equal(mediaSource(fakeAudio({ attr: "/chapters/1/audio" })), "/chapters/1/audio")
  assert.equal(mediaSource(fakeAudio()), "")
})

test("treats a restored player without a source as silent", () => {
  assert.equal(hasMediaSource(fakeAudio()), false)
  assert.equal(hasMediaSource(fakeAudio({ attr: "/chapters/1/audio" })), true)
})

test("revive writes the attribute back onto the element so play can start", () => {
  const audio = fakeAudio({ attr: "/chapters/2/audio", src: "" })

  assert.equal(reviveMediaSource(audio), true)
  assert.equal(audio.src, "/chapters/2/audio")
})

test("revive leaves a library player without a chosen track alone", () => {
  const audio = fakeAudio()

  assert.equal(reviveMediaSource(audio), false)
  assert.equal(audio.src, "")
})
