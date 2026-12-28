module UiHelper
  CARD_CLASSES = "bg-white rounded-xl border border-gray-200 shadow-xs p-4 sm:p-5".freeze
  PAGE_TITLE_CLASSES = "font-display text-2xl font-bold text-gray-900 tracking-tight".freeze
  PAGE_SUBTITLE_CLASSES = "text-sm text-gray-500".freeze

  LINK_CLASSES = "text-blue-600 hover:text-blue-800 underline-offset-2 hover:underline".freeze
  TOUCH_CLASSES = "inline-flex min-h-[44px] items-center".freeze

  BUTTON_BASE_CLASSES = "inline-flex min-h-[44px] items-center justify-center rounded-lg font-medium no-underline " \
                        "transition-colors focus:outline-none focus:ring-2 focus:ring-offset-2 " \
                        "disabled:pointer-events-none disabled:opacity-50".freeze
  BUTTON_VARIANTS = {
    primary: "bg-secondary-600 text-white hover:bg-secondary-700 focus:ring-secondary-500 active:bg-secondary-800",
    secondary: "bg-white border border-gray-300 text-gray-700 hover:bg-gray-50 focus:ring-gray-400",
    tertiary: "text-gray-600 hover:text-gray-900 hover:bg-gray-100 focus:ring-gray-400",
    danger: "bg-white border border-red-300 text-red-700 hover:bg-red-50 focus:ring-red-500",
    destructive: "bg-red-600 text-white hover:bg-red-700 focus:ring-red-500 active:bg-red-800",
  }.freeze
  BUTTON_SIZES = {
    sm: "px-3 py-1.5 text-sm gap-1.5",
    base: "px-4 py-2 text-base gap-2",
    lg: "px-6 py-3 text-lg gap-2",
  }.freeze

  # Blue is reserved for navigation links. touch: false keeps the link inline inside running text.
  def ui_link_classes(*extra, touch: true)
    [LINK_CLASSES, (TOUCH_CLASSES if touch), *extra].compact_blank.join(" ")
  end

  def ui_link_to(name = nil, options = nil, html_options = nil, &block)
    if block
      html_options = options
      options = name
    end
    html_options = (html_options || {}).dup
    touch = html_options.delete(:touch) != false
    html_options[:class] = ui_link_classes(html_options[:class], touch: touch)
    block ? link_to(options, html_options, &block) : link_to(name, options, html_options)
  end

  def card_classes(*extra)
    [CARD_CLASSES, *extra].compact_blank.join(" ")
  end

  def card_container(tag: :div, **options, &)
    options[:class] = card_classes(options[:class])
    content_tag(tag, capture(&), **options)
  end

  # Title block shared by every page. Slots: subtitle:, crumbs: (above the h1), extra: (below it)
  # and actions: (aligned to the right).
  def page_header(title, wrapper: "md:col-span-12", **slots)
    slots = { subtitle: nil, crumbs: nil, extra: nil, actions: nil }.merge(slots)
    slots[:crumbs] ||= index_breadcrumb if action_name.in?(%w(index show))
    render("shared/page_header", title: title, wrapper: wrapper, **slots)
  end

  # The page's single solid primary action; full width below 640px.
  def primary_action_link(label, path, icon_name: "plus", **options)
    options[:class] = [button_classes, "w-full sm:w-auto", options[:class]].compact_blank.join(" ")
    options[:data] = { turbo_frame: "form_modal" }.merge(options[:data] || {})
    link_to(path, **options) do
      safe_join([icon(icon_name, class_name: "fa-fw", aria_hidden: true), tag.span(label)])
    end
  end

  # Quita todas as pendências do atleta. Com mais de uma, o alertdialog pede confirmação.
  def settle_debtor_button(debtor, size: :sm)
    count = debtor.pending_count.to_i
    total = debtor.pending_total
    data = { turbo_frame: "_top" }
    if count > 1
      data[:turbo_confirm] = "#{debtor.name} tem #{count} pendências, somando #{format_brl_text(total)}."
      data[:confirm_label] = "Quitar pendências"
      data[:confirm_title] = "Quitar pendências"
      data[:confirm_tone] = "primary"
    end
    button_to("Marcar como pago", settle_debtor_path(debtor), method: :patch,
                                                              class: button_classes(variant: :secondary, size: size),
                                                              form: { data: data })
  end

  def pay_button(payment, size: :base, **options)
    return unless payment.pending?

    classes = [button_classes(variant: :secondary, size: size), options.delete(:class)].compact_blank.join(" ")
    button_to("Marcar como pago", pay_payment_path(payment), method: :patch, class: classes,
                                                             form: { data: { turbo_frame: "_top" } }, **options)
  end

  # Destructive submit confirmed by shared/_confirm_modal (Turbo's confirm method is replaced there).
  def destroy_button(label, path, confirm:, size: :base, **options)
    classes = [button_classes(variant: :danger, size: size), options.delete(:class)].compact_blank.join(" ")
    button_to(label, path, method: :delete, class: classes,
                           form: { data: { turbo_confirm: confirm, confirm_label: label } }, **options)
  end
end
