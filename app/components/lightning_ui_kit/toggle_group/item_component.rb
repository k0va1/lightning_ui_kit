class LightningUiKit::ToggleGroup::ItemComponent < LightningUiKit::BaseComponent
  attr_reader :value

  def initialize(value:, disabled: false, **options)
    @value = value
    @disabled = disabled
    @options = options
  end

  def disabled?
    @disabled
  end

  def item_class
    @options[:class]
  end

  def item_data
    @options[:data] || {}
  end

  def item_aria
    @options[:aria] || {}
  end

  # Extra HTML attributes (title:, id:, ...) passed through to the item's <button>.
  def html_attributes
    @options.except(:class, :data, :aria)
  end
end
