import { Controller } from '@hotwired/stimulus'

// Switches a password field between masked and visible text. The button label and aria-pressed follow the state.
export default class extends Controller {
  static targets = ['input', 'button']
  static values = { show: String, hide: String }

  toggle() {
    const visible = this.inputTarget.type === 'text'
    this.inputTarget.type = visible ? 'password' : 'text'
    this.buttonTarget.textContent = visible ? this.showValue : this.hideValue
    this.buttonTarget.setAttribute('aria-pressed', String(!visible))
  }
}
