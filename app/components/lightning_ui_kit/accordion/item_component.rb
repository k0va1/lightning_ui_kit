class LightningUiKit::Accordion::ItemComponent < LightningUiKit::BaseComponent
  def initialize(title:, **options)
    @title = title
    @options = options
    @open = false
  end

  # Called by AccordionComponent (open_first: true) to render this item
  # expanded on the server, so nothing animates open on page load.
  def open!
    @open = true
  end

  def open? = @open

  def classes
    merge_classes([
      "lui:py-1",
      @options[:class]
    ].compact.join(" "))
  end

  def trigger_classes
    "lui:flex lui:w-full lui:items-center lui:justify-between lui:gap-4 lui:rounded-lg lui:py-4 lui:px-1 lui:text-left lui:text-base/6 lui:font-medium lui:text-foreground " \
      "lui:hover:text-foreground-secondary lui:sm:text-sm/6 lui:cursor-pointer lui:focus:outline-hidden #{FOCUS_RING} " \
      "lui:transition-colors lui:duration-150"
  end

  def content_classes
    state = open? ? "lui:grid-rows-[1fr] lui:opacity-100" : "lui:grid-rows-[0fr] lui:opacity-0"
    "lui:grid #{state} lui:transition-all lui:duration-300 lui:ease-[cubic-bezier(0.16,1,0.3,1)]"
  end

  def arrow_classes
    rotation = open? ? " lui:rotate-180" : ""
    "lui:size-4 lui:shrink-0 lui:text-foreground-muted lui:transition-transform lui:duration-300 lui:ease-[cubic-bezier(0.16,1,0.3,1)]#{rotation}"
  end

  def trigger_id
    "#{base_id}-trigger"
  end

  def content_id
    "#{base_id}-content"
  end

  private

  def base_id
    @base_id ||= "lui-accordion-#{SecureRandom.hex(4)}"
  end
end
