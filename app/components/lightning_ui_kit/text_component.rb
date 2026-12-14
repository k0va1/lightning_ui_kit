class LightningUiKit::TextComponent < LightningUiKit::BaseComponent
  # Complete class names so Tailwind can detect them. :md is the body size
  # (text-base); Tailwind has no text-md utility.
  SIZES = {
    xs: "lui:text-xs",
    sm: "lui:text-sm",
    md: "lui:text-base",
    lg: "lui:text-lg",
    xl: "lui:text-xl"
  }.freeze

  DEFAULT_SIZE = :md

  def initialize(size: DEFAULT_SIZE, **options)
    @size = SIZES.key?(size&.to_sym) ? size.to_sym : DEFAULT_SIZE
    @options = options
  end

  def classes
    merge_classes(["lui:text-foreground-secondary #{SIZES.fetch(@size)}", @options[:class]].compact.join(" "))
  end
end
