import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { delay: { type: Number, default: 400 } }

  disconnect() {
    clearTimeout(this.timeout)
  }

  submit() {
    clearTimeout(this.timeout)
    this.timeout = setTimeout(() => {
      this.markBusy()
      this.element.requestSubmit()
    }, this.delayValue)
  }

  markBusy() {
    const frame = document.getElementById(this.element.dataset.turboFrame)
    if (!frame) return

    frame.setAttribute("aria-busy", "true")
    const clear = () => frame.removeAttribute("aria-busy")
    frame.addEventListener("turbo:frame-load", clear, { once: true })
    frame.addEventListener("turbo:fetch-request-error", clear, { once: true })
  }
}
