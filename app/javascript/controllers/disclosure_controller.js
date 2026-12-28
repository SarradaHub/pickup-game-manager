import { Controller } from "@hotwired/stimulus"

// Collapsible panel: the trigger owns aria-expanded and the body stays hidden until opened.
export default class extends Controller {
  static targets = ["button", "body"]

  toggle() {
    const open = this.buttonTarget.getAttribute("aria-expanded") === "true"
    this.buttonTarget.setAttribute("aria-expanded", String(!open))
    this.bodyTarget.hidden = open
  }
}
