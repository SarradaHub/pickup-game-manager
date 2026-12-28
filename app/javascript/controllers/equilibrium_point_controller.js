import { Controller } from "@hotwired/stimulus"

const brl = new Intl.NumberFormat("pt-BR", { style: "currency", currency: "BRL" })

// Recalculates the break-even summary from the checked income and expense categories.
export default class extends Controller {
  static targets = ["incomeCheckbox", "expenseCheckbox"]

  connect() {
    if (this.selected("incomeCheckbox").length || this.selected("expenseCheckbox").length) this.calculate()
  }

  calculate() {
    const incomeTypes = this.selected("incomeCheckbox")
    const expenseTypes = this.selected("expenseCheckbox")
    if (!incomeTypes.length && !expenseTypes.length) {
      this.renderEmpty()
      return
    }

    fetch("/dashboard/calculate_equilibrium", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "X-CSRF-Token": document.querySelector('meta[name="csrf-token"]')?.content,
      },
      body: JSON.stringify({ income_types: incomeTypes, expenses_types: expenseTypes }),
    })
      .then((response) => {
        if (!response.ok) throw new Error("equilibrium")
        return response.json()
      })
      .then((data) => this.render(data))
      .catch(() => this.renderError())
  }

  selected(target) {
    return this[`${target}Targets`].filter((checkbox) => checkbox.checked).map((checkbox) => checkbox.value)
  }

  render(data) {
    const income = Number(data.income_total || 0)
    const expense = Number(data.expenses_total || 0)
    const balance = income - expense
    const coverage = expense > 0 ? Math.round((income / expense) * 100) : 100
    this.result().innerHTML = `
      <div class="grid grid-cols-1 gap-4 rounded-lg bg-gray-100 p-4 sm:grid-cols-2 lg:grid-cols-4">
        ${this.metric(`Receita selecionada (${data.income_count || 0} itens)`, brl.format(income), "text-emerald-700")}
        ${this.metric(`Despesa selecionada (${data.expenses_count || 0} itens)`, brl.format(expense), "text-red-700")}
        ${this.metric("Saldo resultante", brl.format(balance), balance < 0 ? "text-red-700" : "text-emerald-700")}
        ${this.metric("Cobertura de custos", `${coverage}%`, "text-gray-900")}
      </div>
      <p class="mt-3 text-sm text-gray-600">Ponto de equilíbrio: <span class="font-semibold tabular-nums">${data.equilibrium_point}</span></p>
    `
  }

  metric(label, value, tone) {
    return `<div><p class="text-xs font-medium text-gray-500">${label}</p><p class="text-xl font-semibold tabular-nums ${tone}">${value}</p></div>`
  }

  renderEmpty() {
    this.result().innerHTML = '<p class="text-sm text-gray-600">Selecione categorias de receita e despesa para calcular o ponto de equilíbrio.</p>'
  }

  renderError() {
    this.result().innerHTML = '<p class="text-sm text-red-700">Não foi possível calcular o ponto de equilíbrio. Tente de novo.</p>'
  }

  result() {
    return document.getElementById("equilibrium-point-result")
  }
}
