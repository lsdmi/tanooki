import { Controller } from "@hotwired/stimulus"

/**
 * Old Studio links (Telegram digests, the catalog filter hint) point at studio?tab=profile#notifications.
 * The sections moved to the settings page, so a matching hash is forwarded there.
 * Anchors are client-side, so this has to run in the browser.
 */
export default class extends Controller {
  static values = {
    settingsPath: String,
    anchors: { type: Array, default: [] }
  }

  connect() {
    const hash = window.location.hash.slice(1)
    if (!hash || !this.anchorsValue.includes(hash)) return

    window.location.replace(`${this.settingsPathValue}#${hash}`)
  }
}
