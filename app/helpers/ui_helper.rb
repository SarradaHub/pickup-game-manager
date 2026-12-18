module UiHelper
  CARD_CLASSES = "bg-white rounded-xl border border-gray-200 shadow-xs p-4 sm:p-5".freeze
  PAGE_TITLE_CLASSES = "text-2xl font-bold text-gray-900 tracking-tight".freeze
  PAGE_SUBTITLE_CLASSES = "text-sm text-gray-500".freeze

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
    render("shared/page_header", title: title, wrapper: wrapper, **slots)
  end
end
