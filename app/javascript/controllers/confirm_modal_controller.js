import { Controller } from "@hotwired/stimulus"
import { Turbo } from "@hotwired/turbo-rails"

// Replaces the browser confirm() used by data-turbo-confirm with an accessible alertdialog.
export default class extends Controller {
  static targets = ["message", "cancel", "confirm"]

  connect() {
    Turbo.config.forms.confirm = (message, form) => this.open(message, form)
  }

  disconnect() {
    this.settle(false)
  }

  open(message, form) {
    this.settle(false)
    this.messageTarget.textContent = message
    this.confirmTarget.textContent = form?.dataset.confirmLabel || "Excluir"
    this.element.showModal()
    this.cancelTarget.focus()
    return new Promise((resolve) => { this.resolve = resolve })
  }

  accept() {
    this.settle(true)
  }

  cancel(event) {
    event?.preventDefault()
    this.settle(false)
  }

  settle(result) {
    if (this.element.open) this.element.close()
    this.resolve?.(result)
    this.resolve = null
  }
}
