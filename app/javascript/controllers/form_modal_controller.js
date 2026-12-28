import { Controller } from "@hotwired/stimulus"

// Opens the shared form dialog when a link targets the form_modal frame.
export default class extends Controller {
  static targets = ["title", "frame"]

  connect() {
    this.opener = null
    this.onClick = (event) => this.rememberOpener(event)
    this.onLoad = () => this.reveal()
    document.addEventListener("click", this.onClick)
    this.frameTarget.addEventListener("turbo:frame-load", this.onLoad)
  }

  disconnect() {
    document.removeEventListener("click", this.onClick)
    this.frameTarget.removeEventListener("turbo:frame-load", this.onLoad)
  }

  rememberOpener(event) {
    const link = event.target.closest("a[data-turbo-frame='form_modal']")
    if (!link) return

    this.opener = link
    if (!this.element.open) this.element.showModal()
  }

  reveal() {
    const titled = this.frameTarget.querySelector("[data-form-modal-title]")
    this.titleTarget.textContent = titled?.dataset.formModalTitle || ""
    if (!this.element.open) this.element.showModal()
    const field = this.frameTarget.querySelector("input:not([type=hidden]), select, textarea")
    field?.focus()
  }

  close() {
    if (this.element.open) this.element.close()
    this.frameTarget.innerHTML = ""
    this.titleTarget.textContent = ""
    this.opener?.focus()
    this.opener = null
  }
}
