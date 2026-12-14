class LightningUiKit::CheckboxComponent < LightningUiKit::BaseComponent
  include LightningUiKit::Labelable

  UNCHECKED_VALUE = "false"

  def initialize(name:, value: nil, label: nil, description: nil, form: nil, checked: false, disabled: false, indeterminate: false, **options)
    @form = form
    @name = name
    @value = value
    @description = description
    @label = label
    @checked = checked
    @disabled = disabled
    @indeterminate = indeterminate
    @options = options
  end

  private

  def field_name
    @form ? @form.field_name(@name) : @name.to_s
  end

  def checked_value
    @value.nil? ? "true" : @value.to_s
  end

  def input_id
    @options[:id] || begin
      base = @form ? @form.field_id(@name) : field_name.gsub(/\]\[|[^-a-zA-Z0-9:.]/, "_").sub(/_+$/, "")
      @value.nil? ? base : "#{base}_#{@value.to_s.gsub(/[^-a-zA-Z0-9:.]/, "_")}"
    end
  end

  def description_id
    "#{input_id}_description"
  end

  def wrapper_data
    {slot: "field", controller: "lui-checkbox"}.tap do |data|
      data[:lui_checkbox_indeterminate_value] = true if @indeterminate
    end
  end

  def input_data
    {lui_checkbox_target: "input"}.merge(@options[:control_data] || {})
  end

  def input_aria
    {describedby: (description_id if @description)}.merge(@options[:aria] || {}).compact
  end

  def disabled_data
    @disabled ? {disabled: "true"} : {}
  end
end
