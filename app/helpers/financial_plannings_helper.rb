module FinancialPlanningsHelper
  STATUS_CLASSES = {
    "Superávit" => "bg-success-50 text-success-800 border-success-200",
    "Desconto viabilizado" => "bg-success-50 text-success-800 border-success-200",
    "Déficit" => "bg-warning-50 text-warning-800 border-warning-200",
    "Falta de caixa" => "bg-error-50 text-error-800 border-error-200",
  }.freeze

  def brl(amount)
    number_to_currency(amount, unit: "R$ ", separator: ",", delimiter: ".", precision: 2)
  end

  def brl_or_dash(amount)
    amount.nil? ? "—" : brl(amount)
  end

  def money_input_value(amount)
    format("%.2f", amount) if amount.present?
  end

  def planning_status_badge(status)
    tag.span(status, class: "inline-block rounded-full border px-2 py-0.5 text-xs font-semibold " \
                            "#{STATUS_CLASSES.fetch(status, "bg-neutral-50 text-neutral-700 border-neutral-200")}")
  end

  def planning_input_classes
    "rounded-lg border border-neutral-300 px-3 py-2 text-sm w-full"
  end

  def planning_card_classes
    "rounded-xl border border-neutral-200 bg-white p-4"
  end
end
