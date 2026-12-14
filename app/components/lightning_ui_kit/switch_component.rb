class LightningUiKit::SwitchComponent < LightningUiKit::BaseComponent
  include LightningUiKit::Errors
  include LightningUiKit::Labelable

  def initialize(name:, form: nil, label: nil, error: nil, description: nil, enabled: false, disabled: false, **options)
    @name = name
    @form = form
    @label = label
    @error = error
    @description = description
    @enabled = enabled
    @disabled = disabled
    @options = options
  end

  def classes
    merge_classes([
      "lui:grid lui:grid-cols-[1fr_auto] lui:items-center lui:gap-x-8 lui:gap-y-1 lui:sm:grid-cols-[1fr_auto]",
      "lui:*:data-[slot=control]:col-start-2 lui:*:data-[slot=control]:self-center lui:*:data-[slot=label]:col-start-1",
      "lui:*:data-[slot=label]:row-start-1 lui:*:data-[slot=label]:justify-self-start lui:*:data-[slot=description]:col-start-1",
      "lui:*:data-[slot=description]:row-start-2 lui:has-data-[slot=description]:**:data-[slot=label]:font-medium",
      "lui:*:data-[slot=error]:col-start-1 lui:*:data-[slot=error]:row-start-3",
      @options[:class]
    ].compact.join(" "))
  end

  def data
    {slot: "field", controller: "lui-switch"}.merge(@options[:data] || {})
  end

  def label_id
    "#{@name}_label"
  end

  def label_data
    {slot: "label"}.merge(@options[:label_data] || {}).tap do |data|
      data[:disabled] = "true" if @disabled
    end
  end

  def description_data
    {slot: "description"}.merge(@options[:description_data] || {}).tap do |data|
      data[:disabled] = "true" if @disabled
    end
  end

  def error_data
    {slot: "error"}.merge(@options[:error_data] || {}).tap do |data|
      data[:disabled] = "true" if @disabled
    end
  end

  def button_classes
    "lui:group lui:relative lui:isolate lui:inline-flex lui:h-6 lui:w-10 lui:cursor-pointer lui:rounded-full " \
    "lui:p-[3px] lui:sm:h-5 lui:sm:w-8 lui:transition lui:duration-200 lui:ease-in-out " \
    "lui:forced-colors:outline lui:forced-colors:[--switch-bg:Highlight] lui:bg-switch-track lui:ring-1 lui:ring-border-subtle lui:ring-inset " \
    "lui:data-checked:bg-(--switch-bg) lui:data-checked:ring-(--switch-bg-ring) lui:focus:outline-hidden #{FOCUS_RING} " \
    "lui:hover:ring-border-strong lui:hover:data-checked:ring-(--switch-bg-ring) " \
    "lui:disabled:cursor-not-allowed lui:data-disabled:opacity-50 lui:data-disabled:data-checked:bg-surface-tertiary lui:data-disabled:data-checked:ring-border-subtle " \
    "lui:[--switch-bg-ring:var(--lui-theme-border-invert)] " \
    "lui:[--switch-bg:var(--lui-theme-surface-invert)] " \
    "lui:[--switch-ring:var(--lui-theme-border-invert)] " \
    "lui:[--switch:var(--lui-theme-foreground-invert)]"
  end

  def button_data
    {
      slot: "control",
      action: "click->lui-switch#toggle"
    }.tap do |data|
      data[:disabled] = "true" if @disabled
      data[:checked] = "true" if @enabled
    end
  end

  def button_aria
    {
      checked: @enabled.to_s,
      labelledby: (label_id if render_label?),
      describedby: (description_id if @description)
    }.compact.merge(@options[:aria] || {})
  end

  def description_id
    "#{@name}_description"
  end

  # The unchecked knob uses the `switch-knob` token (white in both themes): it
  # keeps >=3:1 contrast against `switch-track` in light *and* dark themes
  # (surface would be near-black on the dark track).
  def knob_classes
    "lui:pointer-events-none lui:relative lui:inline-block lui:size-[1.125rem] lui:rounded-full lui:sm:size-3.5 " \
    "lui:translate-x-0 lui:transition lui:duration-200 lui:ease-in-out lui:border lui:border-transparent lui:bg-switch-knob " \
    "lui:ring-1 lui:shadow-sm lui:ring-border-subtle lui:group-data-checked:bg-(--switch) " \
    "lui:group-data-checked:ring-(--switch-ring) lui:group-data-checked:translate-x-4 lui:sm:group-data-checked:translate-x-3 " \
    "lui:group-data-checked:group-data-disabled:bg-switch-knob lui:group-data-checked:group-data-disabled:shadow-sm " \
    "lui:group-data-checked:group-data-disabled:ring-border-subtle"
  end

  def hidden_field_data
    {lui_switch_target: "field"}
  end

  def render_label
    return unless render_label?

    tag.label(effective_label, id: label_id, class: "lui:text-base/6 lui:text-foreground lui:select-none lui:data-disabled:opacity-50 lui:sm:text-sm/6", data: label_data)
  end

  def render_hidden_field
    if @form
      @form.hidden_field(@name, value: @enabled, data: hidden_field_data)
    else
      hidden_field_tag(@name, @enabled, data: hidden_field_data)
    end
  end
end
