class LightningUiKit::ComboboxComponent < LightningUiKit::BaseComponent
  include LightningUiKit::Errors
  include LightningUiKit::Labelable

  def initialize(
    name: nil,
    form: nil,
    label: nil,
    description: nil,
    placeholder: nil,
    disabled: false,
    error: nil,
    multiple: false,
    allow_custom: false,
    options: [],
    selected: nil,
    url: nil,
    min_chars: 0,
    debounce: 300,
    association: nil,
    foreign_key: nil,
    nested_model: nil,
    collection: nil,
    label_method: :to_s,
    value_method: :id,
    empty_text: "No results",
    error_text: "Couldn't load options. Check your connection and try again.",
    **options_hash
  )
    @form = form
    @label = label
    @description = description
    @placeholder = placeholder
    @disabled = disabled
    @error = error
    @allow_custom = allow_custom
    @url = url
    @min_chars = min_chars
    @debounce = debounce
    @empty_text = empty_text
    @error_text = error_text
    @options_hash = options_hash

    @association = association
    @nested_model = nested_model
    @foreign_key = foreign_key || derive_foreign_key
    @collection = collection
    @label_method = label_method
    @value_method = value_method

    if association_mode?
      @name = @association ? nested_attributes_name : name
      @multiple = true
      @options = @collection ? derive_options_from_collection : options
      @selected = @association ? derive_selected_from_association : (selected || [])
    else
      @name = name
      @multiple = multiple
      @options = options
      @selected = selected
    end
  end

  attr_reader :empty_text, :error_text

  # Unique per instance so several comboboxes on one page don't collide.
  # Options get ids "<listbox_id>-option-<index>" from the Stimulus controller.
  def listbox_id
    @listbox_id ||= "lui-combobox-#{object_id}-listbox"
  end

  def classes
    merge_classes([
      "lui:[&>[data-slot=label]+[data-slot=control]]:mt-3",
      "lui:[&>[data-slot=label]+[data-slot=description]]:mt-1",
      "lui:[&>[data-slot=description]+[data-slot=control]]:mt-3",
      "lui:[&>[data-slot=control]+[data-slot=description]]:mt-3",
      "lui:[&>[data-slot=control]+[data-slot=error]]:mt-3",
      "lui:*:data-[slot=label]:font-medium",
      @options_hash[:class]
    ].compact.join(" "))
  end

  def data
    default_data = {
      controller: "lui-combobox",
      action: "click@window->lui-combobox#clickOutside"
    }
    default_data.merge(@options_hash[:data] || {}).merge(combobox_values)
  end

  def combobox_values
    base = {
      "lui-combobox-multiple-value" => @multiple,
      "lui-combobox-allow-custom-value" => @allow_custom,
      "lui-combobox-url-value" => @url,
      "lui-combobox-min-chars-value" => @min_chars,
      "lui-combobox-debounce-value" => @debounce,
      "lui-combobox-options-value" => options_json,
      "lui-combobox-selected-value" => selected_json
    }

    if association_mode?
      base["lui-combobox-foreign-key-value"] = @foreign_key.to_s
      base["lui-combobox-nested-model-value"] = @nested_model.to_s if @nested_model
    end

    base.compact
  end

  # Nested-attributes mode: triggered by `foreign_key:` alone so it can be used
  # without an AR association (options/selected supplied explicitly). Matches the
  # Stimulus controller, which keys off the foreign-key value.
  def association_mode?
    @foreign_key.present?
  end

  def input_data
    {
      "lui-combobox-target" => "input",
      :action => "input->lui-combobox#onInput focus->lui-combobox#onFocus keydown->lui-combobox#onKeydown"
    }.tap do |d|
      d[:invalid] = "true" if has_errors?
    end
  end

  def input_classes
    merge_classes([
      "lui:relative lui:block lui:w-full lui:appearance-none lui:rounded-lg",
      "lui:px-[calc(--spacing(3.5)-1px)] lui:py-[calc(--spacing(2.5)-1px)]",
      "lui:sm:px-[calc(--spacing(3)-1px)] lui:sm:py-[calc(--spacing(1.5)-1px)]",
      "lui:text-base/6 lui:text-foreground lui:placeholder:text-foreground-muted lui:sm:text-sm/6",
      "lui:border lui:border-border lui:data-[hover]:border-border-hover",
      "lui:bg-transparent lui:focus:outline-hidden",
      "lui:data-invalid:border-destructive-border lui:data-invalid:data-[hover]:border-destructive-border/60",
      "lui:data-disabled:border-border-hover",
      "lui:pr-10"
    ].join(" "))
  end

  def label_data
    {slot: "label"}.merge(@options_hash[:label_data] || {}).tap do |data|
      data[:disabled] = "true" if @disabled
    end
  end

  def description_data
    {slot: "description"}.merge(@options_hash[:description_data] || {}).tap do |data|
      data[:disabled] = "true" if @disabled
    end
  end

  def error_data
    {slot: "error"}.merge(@options_hash[:error_data] || {}).tap do |data|
      data[:disabled] = "true" if @disabled
    end
  end

  def hidden_field_name
    base_name = scoped_field_name

    if association_mode?
      base_name
    elsif @multiple
      "#{base_name}[]"
    else
      base_name
    end
  end

  def scoped_field_name
    if @form
      "#{@form.object_name}[#{@name}]"
    else
      @name.to_s
    end
  end

  private

  # When `foreign_key:` is omitted, resolve it from the join model's belongs_to
  # reflection (handles custom foreign keys), falling back to the
  # "<nested_model>_id" naming convention.
  def derive_foreign_key
    return nil unless @nested_model

    reflected_foreign_key || "#{@nested_model}_id"
  end

  def reflected_foreign_key
    owner = @form&.object&.class
    return nil unless @association && owner.respond_to?(:reflect_on_association)

    join_reflection = owner.reflect_on_association(@association)
    return nil unless join_reflection

    join_reflection.klass.reflect_on_association(@nested_model)&.foreign_key&.to_s
  rescue NameError
    nil
  end

  def nested_attributes_name
    "#{@association}_attributes"
  end

  def derive_options_from_collection
    return [] unless @collection

    @collection.map do |item|
      {value: item.public_send(@value_method), label: item.public_send(@label_method)}
    end
  end

  def derive_selected_from_association
    return [] unless @form&.object&.respond_to?(@association)

    @form.object.public_send(@association).map do |join_record|
      {
        join_id: join_record.id,
        value: join_record.public_send(@foreign_key)
      }
    end
  end

  def options_json
    @options.to_json
  end

  def selected_json
    return [].to_json if @selected.nil?

    if association_mode?
      @selected.to_json
    elsif @selected.is_a?(Array)
      @selected.to_json
    else
      [@selected].to_json
    end
  end
end
