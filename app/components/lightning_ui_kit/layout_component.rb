class LightningUiKit::LayoutComponent < LightningUiKit::BaseComponent
  renders_one :header
  renders_many :sections, LightningUiKit::SidebarSectionComponent
  renders_one :footer
  renders_one :mobile_header

  DEFAULT_SIDEBAR_WIDTH = "w-64"

  # Supported `sidebar_width:` values mapped to literal Tailwind classes, so the
  # Tailwind scanner can see every class. Unknown values fall back to w-64.
  SIDEBAR_WIDTH_CLASSES = {
    "w-56" => "lui:lg:w-56",
    "w-60" => "lui:lg:w-60",
    "w-64" => "lui:lg:w-64",
    "w-72" => "lui:lg:w-72",
    "w-80" => "lui:lg:w-80"
  }.freeze

  # Main content start padding that matches each sidebar width.
  MAIN_PADDING_CLASSES = {
    "lui:lg:w-56" => "lui:lg:ps-56",
    "lui:lg:w-60" => "lui:lg:ps-60",
    "lui:lg:w-64" => "lui:lg:ps-64",
    "lui:lg:w-72" => "lui:lg:ps-72",
    "lui:lg:w-80" => "lui:lg:ps-80"
  }.freeze

  def initialize(sidebar_width: DEFAULT_SIDEBAR_WIDTH, **options)
    @sidebar_width = sidebar_width.to_s
    @options = options
  end

  def sidebar_width_class
    SIDEBAR_WIDTH_CLASSES.fetch(@sidebar_width.delete_prefix("lui:lg:")) do
      SIDEBAR_WIDTH_CLASSES.fetch(DEFAULT_SIDEBAR_WIDTH)
    end
  end

  def main_padding_class
    MAIN_PADDING_CLASSES.fetch(sidebar_width_class)
  end

  def mobile_close_button_classes
    "lui:inline-flex lui:size-10 lui:cursor-pointer lui:items-center lui:justify-center lui:rounded-lg lui:hover:bg-surface-hover #{FOCUS_RING}"
  end

  def mobile_open_button_classes
    "lui:cursor-pointer lui:relative lui:flex lui:min-w-0 lui:items-center lui:gap-3 lui:rounded-lg lui:p-2 lui:text-left lui:text-base/6 lui:font-medium lui:text-foreground lui:sm:text-sm/5 lui:hover:bg-surface-hover #{FOCUS_RING}"
  end
end
