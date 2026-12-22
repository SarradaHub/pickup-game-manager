module ListHelper
  TABLE_WRAPPER_CLASSES = "hidden overflow-hidden rounded-xl border border-gray-200 bg-white shadow-xs md:block".freeze
  TABLE_CLASSES = "w-full text-sm".freeze
  TABLE_HEAD_CLASSES = "px-4 py-3 text-xs font-semibold uppercase tracking-wider text-gray-500".freeze
  TABLE_CELL_CLASSES = "px-4 py-3 align-middle".freeze
  BADGE_TONES = {
    success: "bg-emerald-50 text-emerald-800 border-emerald-200",
    danger: "bg-red-50 text-red-800 border-red-200",
    warning: "bg-amber-50 text-amber-800 border-amber-200",
    neutral: "bg-gray-50 text-gray-700 border-gray-200",
  }.freeze
  PAYMENT_STATUS = {
    "paid" => ["Pago", :success],
    "pending" => ["Pendente", :warning],
  }.freeze

  def list_th(label, align: :left)
    tag.th(label, scope: "col", class: [TABLE_HEAD_CLASSES, align == :right ? "text-right" : "text-left"])
  end

  def list_td(content = nil, align: :left, &block)
    tag.td(block ? capture(&block) : content, class: [TABLE_CELL_CLASSES, ("text-right" if align == :right)])
  end

  def text_badge(text, tone: :neutral)
    tag.span(text, class: "inline-flex items-center rounded-full border px-2 py-0.5 text-xs font-semibold " \
                          "#{BADGE_TONES.fetch(tone, BADGE_TONES[:neutral])}")
  end

  def payment_match_label(payment)
    payment.match ? payment.match.location : "Sem jogo"
  end

  def payment_status_options
    PAYMENT_STATUS.map { |status, (label, _tone)| [label, status] }
  end

  def payment_status_badge(status)
    label, tone = PAYMENT_STATUS.fetch(status.to_s, [status.to_s.humanize, :neutral])
    text_badge(label, tone: tone)
  end

  # Chips describing the filters currently applied to a list.
  def active_list_filters
    chips = []
    chips << "Busca: “#{params[:q].strip}”" if params[:q].present?
    list_filters.each do |filter|
      label = filter[:options].find { |_option_label, value| value.to_s == params[filter[:name]].to_s }&.first
      chips << "#{filter[:label]}: #{label}" if label && params[filter[:name]].present?
    end
    chips
  end

  def list_frame_id(resource)
    "#{resource}_list"
  end

  # Page numbers around the current one, with :gap where pages are skipped.
  def pagination_series(pagy, around: 1)
    pages = [1, pagy.last, *((pagy.page - around)..(pagy.page + around))].grep(1..pagy.last)
    pages.uniq.sort.each_with_object([]) do |page, series|
      series << :gap if series.any? && page - series.last > 1
      series << page
    end
  end
end
