class LightningUiKit::CommandComponent < LightningUiKit::BaseComponent
  renders_many :items, LightningUiKit::Command::ItemComponent

  def initialize(placeholder: "Type a command or search...", empty_text: "No results", label: "Search commands", **options)
    @placeholder = placeholder
    @empty_text = empty_text
    @label = label
    @options = options
  end

  attr_reader :placeholder, :empty_text, :label

  def classes
    merge_classes([
      "lui:flex lui:w-full lui:flex-col lui:overflow-hidden lui:rounded-lg lui:border lui:border-border lui:bg-surface lui:text-foreground lui:shadow-md",
      @options[:class]
    ].compact.join(" "))
  end

  # The input itself has no outline, so the wrapper shows the keyboard focus
  # indicator. Inset so the card's overflow-hidden doesn't clip it.
  def input_wrapper_classes
    "lui:flex lui:items-center lui:gap-2 lui:border-b lui:border-border lui:px-3 lui:focus-within:ring-2 lui:focus-within:ring-inset lui:focus-within:ring-focus"
  end

  def input_classes
    "lui:h-11 lui:w-full lui:bg-transparent lui:text-base/6 lui:text-foreground lui:outline-hidden lui:placeholder:text-foreground-muted lui:sm:text-sm/6"
  end

  def item_classes
    "lui:flex lui:cursor-pointer lui:items-center lui:gap-2 lui:rounded-sm lui:px-2 lui:py-1.5 lui:text-sm lui:text-foreground lui:outline-none lui:data-[active]:bg-surface-hover lui:aria-selected:bg-surface-hover lui:hover:bg-surface-hover"
  end

  # Unique per instance so several command palettes on one page don't collide.
  def list_id
    @list_id ||= "lui-command-#{object_id}-list"
  end

  def item_id(index)
    "#{list_id}-item-#{index}"
  end

  def data
    {controller: "lui-command"}.merge(@options[:data] || {})
  end
end
