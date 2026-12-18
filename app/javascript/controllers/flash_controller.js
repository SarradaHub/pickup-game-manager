import { Controller } from "@hotwired/stimulus"

// Closes the banner on demand and, when a delay is set, on its own.
export default class extends Controller {
  static values = { delay: Number }

  connect() {
    if (this.delayValue > 0) this.timer = setTimeout(() => this.close(), this.delayValue)
  }

  disconnect() {
    clearTimeout(this.timer)
  }

  close() {
    this.element.remove()
  }
}
