module FormFieldsHelper
  INPUT_BASE_CLASSES = "w-full min-h-[44px] rounded-lg border bg-white px-4 py-2 text-base text-gray-900 " \
                       "placeholder:text-gray-400 focus:outline-none focus:ring-2 focus:ring-secondary-500 " \
                       "focus:border-transparent".freeze
  INPUT_STATES = {
    normal: "border-gray-300",
    error: "border-red-500 focus:ring-red-500",
  }.freeze
  LABEL_CLASSES = "block text-sm font-medium text-gray-700 mb-1".freeze
  ERROR_CLASSES = "mt-1 text-sm text-red-700".freeze

  def input_classes(*extra, invalid: false)
    [INPUT_BASE_CLASSES, INPUT_STATES.fetch(invalid ? :error : :normal), *extra].compact_blank.join(" ")
  end

  # Titled, optionally numbered block of a long form; keeps DOM order so mobile reads top to bottom.
  def form_section(title, number: nil, description: nil, columns: "sm:grid-cols-2", **options, &)
    options[:class] = card_classes("grid gap-4", options[:class])
    tag.fieldset(**options) do
      legend = tag.legend(class: "float-left w-full text-lg font-semibold text-gray-900") do
        safe_join([(tag.span("#{number}.", class: "text-secondary-700") if number), title].compact, " ")
      end
      safe_join([legend, (tag.p(description, class: "clear-left text-sm text-gray-600") if description),
                 tag.div(capture(&), class: "clear-left grid grid-cols-1 gap-4 #{columns}")])
    end
  end

  # Label + input + inline error with aria-invalid/aria-describedby.
  # Options: as: (form builder method), required:, wrapper_class:, choices: (for selects); the rest go to the input.
  def form_field(form, attribute, label:, as: :text_field, **options)
    required = options.fetch(:required, false)
    html_required = options.delete(:html_required) { required }
    wrapper_class = options.delete(:wrapper_class)
    choices = options.delete(:choices)
    include_blank = options.delete(:include_blank) { required ? "Selecione" : true }
    include_blank = nil if include_blank == false
    errors = form.object.errors[attribute]
    input_id = "#{form.object_name}_#{attribute}"
    error_id = "#{input_id}-error"
    options.merge!(id: input_id, required: html_required, class: input_classes(options[:class], invalid: errors.any?),
                   aria: { invalid: errors.any?, describedby: (error_id if errors.any?) }.compact)

    tag.div(class: wrapper_class) do
      input = if choices
                form.public_send(as, attribute, choices, { include_blank: include_blank }, options)
              else
                form.public_send(as, attribute, options)
              end
      error = tag.p(errors.first, id: error_id, class: ERROR_CLASSES) if errors.any?
      safe_join([form_field_label(form, attribute, label, input_id, required), input, error].compact)
    end
  end

  private

  def form_field_label(form, attribute, label, input_id, required)
    form.label(attribute, for: input_id, class: LABEL_CLASSES) do
      safe_join([label, (tag.span("*", class: "ml-1 text-red-700", aria: { hidden: true }) if required)].compact)
    end
  end
end
