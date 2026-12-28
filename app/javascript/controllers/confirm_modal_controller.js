import { Controller } from "@hotwired/stimulus"
import { Turbo } from "@hotwired/turbo-rails"

// Replaces the browser confirm() used by data-turbo-confirm with an accessible alertdialog.
export default class extends Controller {
  static targets = ["title", "message", "hint", "cancel", "confirm"]

  connect() {
    Turbo.config.forms.confirm = (message, form) => this.open(message, form)
  }

  disconnect() {
    this.settle(false)
  }

  open(message, form) {
    this.settle(false)
    const tone = form?.dataset.confirmTone || "destructive"
    this.titleTarget.textContent = form?.dataset.confirmTitle || "Confirmar exclusão"
    this.messageTarget.textContent = message
    this.hintTarget.hidden = tone === "primary"
    this.confirmTarget.textContent = form?.dataset.confirmLabel || "Excluir"
    this.confirmTarget.className = tone === "primary"
      ? "inline-flex min-h-[44px] items-center justify-center rounded-lg bg-secondary-600 px-4 py-2 text-base font-medium text-white hover:bg-secondary-700"
      : "inline-flex min-h-[44px] items-center justify-center rounded-lg bg-red-600 px-4 py-2 text-base font-medium text-white hover:bg-red-700"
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
