import { Controller } from "@hotwired/stimulus"

// Switches the cash-flow chart between the monthly and the annual series.
export default class extends Controller {
  static targets = ["tab", "panel"]

  show(event) {
    const period = event.currentTarget.dataset.period
    this.tabTargets.forEach((tab) => {
      const active = tab.dataset.period === period
      tab.setAttribute("aria-pressed", String(active))
      tab.classList.toggle("bg-white", active)
      tab.classList.toggle("font-semibold", active)
      tab.classList.toggle("text-gray-900", active)
      tab.classList.toggle("text-gray-600", !active)
    })
    this.panelTargets.forEach((panel) => {
      panel.hidden = panel.dataset.period !== period
    })
  }
}
