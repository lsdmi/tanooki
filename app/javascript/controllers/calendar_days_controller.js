import { Controller } from "@hotwired/stimulus"

// Below lg: day tabs above, one day's works below. From lg up every day column stays visible.
export default class extends Controller {
  static targets = ["tab", "panel"]
  static values = { index: Number }

  connect() {
    this.show(this.indexValue)
  }

  select(event) {
    this.show(Number(event.params.index))
  }

  show(index) {
    this.indexValue = index

    this.tabTargets.forEach((tab, tabIndex) => {
      tab.setAttribute("aria-selected", tabIndex === index ? "true" : "false")
    })

    this.panelTargets.forEach((panel, panelIndex) => {
      panel.classList.toggle("max-lg:hidden", panelIndex !== index)
    })
  }
}
