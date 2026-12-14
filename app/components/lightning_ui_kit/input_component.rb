class LightningUiKit::InputComponent < LightningUiKit::BaseComponent
  include LightningUiKit::Errors
  include LightningUiKit::Labelable

  INPUT_TYPES = {
    text: :text_field,
    email: :email_field,
    password: :password_field,
    number: :number_field,
    date: :date_field,
    datetime: :datetime_local_field,
    datetime_local: :datetime_local_field,
    month: :month_field,
    week: :week_field,
    time: :time_field,
    url: :url_field,
    search: :search_field,
    telephone: :telephone_field,
    phone: :telephone_field
  }.freeze

  STANDARD_INPUT_TYPES = INPUT_TYPES.keys.freeze

  # Browsers switch off macOS text replacements (and autocorrect) in
  # type="email" fields, so by default the email input renders as type="text",
  # keeping the email keyboard (inputmode), autofill (autocomplete) and a format
  # check (pattern). Pass allow_text_replacement: false for a native type="email".
  EMAIL_PATTERN = '[^@\\s]+@[^@\\s]+\\.[^@\\s]+'

  def initialize(name:, value: nil, label: nil, form: nil, type: :text, description: nil, disabled: false, placeholder: nil, error: nil, allow_text_replacement: true, input_options: {}, **options)
    @name = name
    @value = value
    @disabled = disabled
    @error = error
    @label = label
    @form = form
    @type = type
    @description = description
    @placeholder = placeholder
    @allow_text_replacement = allow_text_replacement
    @input_options = input_options
    @options = options
  end

  def classes
    merge_classes(["lui:[&>[data-slot=label]+[data-slot=control]]:mt-3 lui:[&>[data-slot=label]+[data-slot=description]]:mt-1 lui:[&>[data-slot=description]+[data-slot=control]]:mt-3 lui:[&>[data-slot=control]+[data-slot=description]]:mt-3 lui:[&>[data-slot=control]+[data-slot=error]]:mt-3 lui:*:data-[slot=label]:font-medium", @options[:class]].compact.join(" "))
  end

  def data
    {controller: "lui-field"}.merge(@options[:data] || {})
  end

  def input_data
    {lui_field_target: "field"}.merge(@options[:input_data] || {}).dup.tap do |data|
      data[:invalid] = "true" if has_errors?
      data[:disabled] = "true" if @disabled
    end
  end

  def label_data
    {slot: "label"}.merge(@options[:label_data] || {}).dup.tap do |data|
      data[:disabled] = "true" if @disabled
    end
  end

  def description_data
    {slot: "description"}.merge(@options[:description_data] || {}).dup.tap do |data|
      data[:disabled] = "true" if @disabled
    end
  end

  def error_data
    {slot: "error"}.merge(@options[:error_data] || {}).dup.tap do |data|
      data[:disabled] = "true" if @disabled
    end
  end

  def input_classes
    "lui:peer lui:relative lui:block lui:w-full lui:appearance-none lui:rounded-lg lui:px-[calc(--spacing(3.5)-1px)] lui:py-[calc(--spacing(2.5)-1px)] lui:sm:px-[calc(--spacing(3)-1px)] lui:sm:py-[calc(--spacing(1.5)-1px)] lui:text-base/6 lui:text-foreground lui:placeholder:text-foreground-muted lui:sm:text-sm/6 lui:border lui:border-border-input lui:data-[hover]:border-border-input-hover lui:bg-transparent lui:focus:outline-hidden lui:data-invalid:border-destructive-border lui:data-invalid:data-[hover]:border-destructive-border/60 lui:data-disabled:border-border-hover"
  end

  def input_html_options
    base_options = {
      data: input_data,
      class: input_classes,
      disabled: @disabled,
      placeholder: @placeholder
    }

    # Add type-specific options from **options (Rails convention)
    case @type
    when :number
      base_options[:min] = @options[:min]
      base_options[:max] = @options[:max]
      base_options[:step] = @options[:step]
    when :date, :datetime, :datetime_local, :month, :week, :time
      base_options[:min] = @options[:min]
      base_options[:max] = @options[:max]
    end

    base_options.merge!(text_replacement_email_options) if text_replacement_email?

    base_options.merge(@input_options).compact
  end

  def range_html_options
    {
      data: input_data,
      class: range_classes,
      disabled: @disabled,
      min: @options[:min],
      max: @options[:max],
      step: @options[:step]
    }.merge(@input_options).compact
  end

  def hidden_html_options
    {data: input_data}.merge(@input_options).compact
  end

  def color_html_options
    {
      data: {lui_field_target: "field"},
      class: color_classes,
      disabled: @disabled
    }.merge(@input_options).compact
  end

  def color_classes
    "lui:h-10 lui:w-14 lui:cursor-pointer lui:appearance-none lui:rounded-lg lui:border lui:border-border-input lui:bg-transparent lui:p-1 " \
    "lui:data-[hover]:border-border-input-hover lui:focus:outline-none lui:focus:ring-2 lui:focus:ring-focus " \
    "lui:[&::-webkit-color-swatch-wrapper]:p-0 lui:[&::-webkit-color-swatch]:rounded-md lui:[&::-webkit-color-swatch]:border-0 " \
    "lui:[&::-moz-color-swatch]:rounded-md lui:[&::-moz-color-swatch]:border-0 " \
    "lui:disabled:opacity-50 lui:disabled:cursor-not-allowed"
  end

  def range_classes
    "lui:w-full lui:h-2 lui:appearance-none lui:cursor-pointer lui:bg-surface-tertiary lui:rounded-full lui:focus:outline-none #{FOCUS_RING} " \
    "lui:[&::-webkit-slider-thumb]:appearance-none lui:[&::-webkit-slider-thumb]:w-4 lui:[&::-webkit-slider-thumb]:h-4 lui:[&::-webkit-slider-thumb]:bg-surface-invert lui:[&::-webkit-slider-thumb]:rounded-full lui:[&::-webkit-slider-thumb]:cursor-pointer lui:[&::-webkit-slider-thumb]:shadow-sm lui:[&::-webkit-slider-thumb]:transition-transform lui:[&::-webkit-slider-thumb]:hover:scale-110 " \
    "lui:[&::-moz-range-thumb]:appearance-none lui:[&::-moz-range-thumb]:w-4 lui:[&::-moz-range-thumb]:h-4 lui:[&::-moz-range-thumb]:bg-surface-invert lui:[&::-moz-range-thumb]:rounded-full lui:[&::-moz-range-thumb]:border-0 lui:[&::-moz-range-thumb]:cursor-pointer lui:[&::-moz-range-thumb]:shadow-sm lui:[&::-moz-range-thumb]:transition-transform lui:[&::-moz-range-thumb]:hover:scale-110 " \
    "lui:[&::-moz-range-track]:bg-surface-tertiary lui:[&::-moz-range-track]:rounded-full " \
    "lui:disabled:opacity-50 lui:disabled:cursor-not-allowed"
  end

  def label_html_options
    {
      class: "lui:text-base/6 lui:text-foreground lui:select-none lui:data-disabled:opacity-50 lui:sm:text-sm/6",
      data: label_data
    }
  end

  def render_label
    return unless render_label?

    label_text = effective_label
    if @form
      @form.label(@name, label_text, **label_html_options)
    else
      helpers.label_tag(@name, label_text, **label_html_options)
    end
  end

  def control_classes
    "lui:relative lui:block lui:w-full lui:before:pointer-events-none lui:before:absolute lui:before:inset-px lui:before:rounded-[7px] lui:before:bg-surface-input lui:before:shadow-sm lui:after:pointer-events-none lui:after:absolute lui:after:inset-0 lui:after:rounded-lg lui:after:ring-transparent lui:after:ring-inset lui:focus-within:after:ring-2 lui:focus-within:after:ring-focus lui:has-data-disabled:opacity-50 lui:has-data-disabled:before:bg-surface-hover lui:has-data-disabled:before:shadow-none lui:has-data-invalid:before:shadow-destructive-border/10"
  end

  def standard_input_type?
    STANDARD_INPUT_TYPES.include?(@type)
  end

  def text_replacement_email?
    @type == :email && @allow_text_replacement
  end

  def text_replacement_email_options
    {
      inputmode: "email",
      autocomplete: "email",
      autocapitalize: "none",
      spellcheck: "false",
      pattern: EMAIL_PATTERN,
      title: I18n.t("lightning_ui_kit.input.email_format", default: "Enter an email address, like name@example.com")
    }
  end

  def render_input
    method_name = text_replacement_email? ? :text_field : INPUT_TYPES[@type]
    if @form
      @form.public_send(method_name, @name, **input_html_options)
    else
      tag_method = "#{method_name}_tag"
      helpers.public_send(tag_method, @name, @value, **input_html_options)
    end
  end

  def render_range_input
    if @form
      @form.range_field(@name, **range_html_options)
    else
      helpers.range_field_tag(@name, @value, **range_html_options)
    end
  end

  def render_color_input
    if @form
      @form.color_field(@name, **color_html_options)
    else
      helpers.color_field_tag(@name, @value, **color_html_options)
    end
  end

  def render_hidden_input
    if @form
      @form.hidden_field(@name, **hidden_html_options)
    else
      helpers.hidden_field_tag(@name, @value, **hidden_html_options)
    end
  end
end
