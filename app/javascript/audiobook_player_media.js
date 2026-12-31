// Keep the <audio> source playable after Turbo swaps or restores a page.
// Cached clones keep the src attribute, but the element often stays inert until src is set again.

export function mediaSource(audio) {
  return audio?.getAttribute("src") || ""
}

export function hasMediaSource(audio) {
  return Boolean(mediaSource(audio) || audio?.src)
}

export function reviveMediaSource(audio) {
  const src = mediaSource(audio)
  if (!src) return Boolean(audio?.src)

  audio.src = src
  return true
}
