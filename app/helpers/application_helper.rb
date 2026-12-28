module ApplicationHelper
  # Currency and date formatting constants
  CURRENCY_PRECISION = 2
  DATE_FORMAT = "%d/%m/%Y".freeze
  DATE_FORMAT_LONG = "%A, %d de %B de %Y".freeze

  BRL_TONES = {
    income: "text-emerald-700",
    expense: "text-red-700",
    neutral: "text-gray-900",
  }.freeze

  # "R$ 1.250,00" as plain text (negative: "-R$ 1.250,00"); nil stays nil.
  def format_brl_text(value)
    number_to_currency(value, unit: "R$ ", separator: ",", delimiter: ".", precision: 2,
                              format: "%u%n", negative_format: "-%u%n")
  end

  # Money with the semantic color of its meaning: :income (entrada), :expense (saída/dívida), :neutral (total).
  def format_brl(value, tipo: :neutral, class_name: nil)
    tag.span(format_brl_text(value), class: ["tabular-nums", BRL_TONES.fetch(tipo, BRL_TONES[:neutral]), class_name])
  end

  # Buttons run an action: height >= 44px, solid purple only for the primary action.
  # Links navigate: use ui_link_to (blue, never a solid pill).
  def form_modal_request?
    turbo_frame_request_id == "form_modal"
  end

  def button_classes(variant: :primary, size: :base)
    variant = :primary unless %i(primary secondary tertiary danger destructive error).include?(variant)
    size = :base unless %i(sm base lg).include?(size)

    "#{UiHelper::BUTTON_BASE_CLASSES} #{UiHelper::BUTTON_VARIANTS.fetch(variant == :error ? :danger : variant)} " \
      "#{UiHelper::BUTTON_SIZES.fetch(size)}"
  end
end
