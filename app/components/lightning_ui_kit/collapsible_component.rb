class LightningUiKit::CollapsibleComponent < LightningUiKit::BaseComponent
  renders_one :trigger
  renders_one :body

  def initialize(open: false, **options)
    @open = open
    @options = options
  end

  def open? = @open

  def classes
    merge_classes([
      "lui:flex lui:flex-col lui:gap-2",
      @options[:class]
    ].compact.join(" "))
  end

  # The trigger slot is rendered inside this <button>, so it must contain
  # phrasing content only (text, spans, icons) and no interactive elements.
  def trigger_classes
    "lui:block lui:w-full lui:cursor-pointer lui:rounded-md lui:text-start #{FOCUS_RING}"
  end

  def content_classes
    rows = @open ? "lui:grid-rows-[1fr]" : "lui:grid-rows-[0fr]"
    "lui:grid lui:transition-all lui:duration-200 lui:ease-out #{rows}"
  end

  def content_id
    @content_id ||= "lui-collapsible-#{SecureRandom.hex(4)}-content"
  end

  def data
    {
      controller: "lui-collapsible",
      lui_collapsible_open_value: @open,
      state: @open ? "open" : "closed"
    }.merge(@options[:data] || {})
  end
end
