import { Controller } from "@hotwired/stimulus"

const brl = new Intl.NumberFormat("pt-BR", { style: "currency", currency: "BRL" })

// Live "quantidade × valor unitário" preview on the expense form.
export default class extends Controller {
  static targets = ["quantity", "unitValue", "total"]

  update() {
    const quantity = parseInt(this.quantityTarget.value, 10) || 0
    const unitValue = parseFloat(this.unitValueTarget.value) || 0
    this.totalTarget.textContent = brl.format(quantity * unitValue)
  }
}
