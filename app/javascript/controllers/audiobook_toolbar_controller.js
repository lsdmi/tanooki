import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { playerId: String }

  toggle() {
    const player = document.getElementById(this.playerIdValue)
    if (!player) return

    const controller = this.application.getControllerForElementAndIdentifier(player, "audiobook-player")
    controller?.toggle()
  }
}
