class LightningUiKit::RadioGroupComponent < LightningUiKit::BaseComponent
  include LightningUiKit::Errors
  include LightningUiKit::Labelable

  renders_many :options, LightningUiKit::RadioGroup::OptionComponent

  def initialize(name:, label: nil, form: nil, error: nil, description: nil, selected: nil, disabled: false, **options)
    @name = name
    @label = label
    @form = form
    @error = error
    @description = description
    @selected = selected
    @disabled = disabled
    @options = options
  end

  def classes
    merge_classes([
      "lui:[&>[data-slot=label]+[data-slot=description]]:mt-1 lui:[&>[data-slot=label]+[data-slot=options]]:mt-3 lui:[&>[data-slot=description]+[data-slot=options]]:mt-3 lui:[&>[data-slot=options]+[data-slot=error]]:mt-3 lui:*:data-[slot=label]:font-medium",
      @options[:class]
    ].compact.join(" "))
  end

  def data
    {
      controller: "lui-radio-group"
    }.merge(@options[:data] || {})
  end

  def group_aria
    {
      labelledby: (label_id if render_label?),
      describedby: (description_id if @description),
      disabled: (true if @disabled)
    }.compact.merge(@options[:aria] || {})
  end

  def base_id
    @options[:id] || @name.to_s.gsub(/\]\[|[^-a-zA-Z0-9:.]/, "_").sub(/_+$/, "")
  end

  def label_id
    "#{base_id}_label"
  end

  def description_id
    "#{base_id}_description"
  end

  def option_id(option, part)
    "#{base_id}_#{option.value.to_s.gsub(/[^-a-zA-Z0-9:.]/, "_")}_#{part}"
  end

  def option_disabled?(option)
    @disabled || option.disabled?
  end

  # Roving tabindex: the selected option is the tab stop; otherwise the first
  # enabled option. A fully disabled group is skipped entirely.
  def focusable_option
    return @focusable_option if defined?(@focusable_option)

    enabled = options.reject { |option| option_disabled?(option) }
    @focusable_option = enabled.find { |option| selected?(option.value) } || enabled.first
  end

  def label_data
    {slot: "label"}.tap do |data|
      data[:disabled] = "true" if @disabled
    end
  end

  def description_data
    {slot: "description"}.tap do |data|
      data[:disabled] = "true" if @disabled
    end
  end

  def error_data
    {slot: "error"}.tap do |data|
      data[:disabled] = "true" if @disabled
    end
  end

  def render_label
    return unless render_label?

    tag.label(
      effective_label,
      id: label_id,
      class: "lui:text-base/6 lui:text-foreground lui:select-none lui:data-disabled:opacity-50 lui:sm:text-sm/6",
      data: label_data
    )
  end

  def render_hidden_field
    if @form
      @form.hidden_field(@name, value: @selected, data: {lui_radio_group_target: "field"})
    else
      helpers.hidden_field_tag(@name, @selected, data: {lui_radio_group_target: "field"})
    end
  end

  def selected?(value)
    @selected.to_s == value.to_s
  end
end
