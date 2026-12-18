import { Controller } from "@hotwired/stimulus"

// Debounced search: submits the GET form into its turbo-frame, so the field keeps focus.
export default class extends Controller {
  static values = { delay: { type: Number, default: 300 } }

  queue() {
    clearTimeout(this.timer)
    this.timer = setTimeout(() => this.submit(), this.delayValue)
  }

  submit() {
    clearTimeout(this.timer)
    this.element.requestSubmit()
  }

  flush() {
    clearTimeout(this.timer)
  }

  disconnect() {
    clearTimeout(this.timer)
  }
}
