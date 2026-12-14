class LightningUiKit::DropdownComponent < LightningUiKit::BaseComponent
  renders_one :trigger
  renders_many :items

  def initialize(trigger_text: nil, anchor: :bottom_right, position: :bottom)
    @trigger_text = trigger_text
    @anchor = anchor
    @position = position
  end

  def menu_id
    @menu_id ||= "lui-dropdown-menu-#{object_id}"
  end

  def trigger_id
    @trigger_id ||= "lui-dropdown-trigger-#{object_id}"
  end

  # Floating UI placement for the menu panel.
  def placement
    (@position.to_s == "top") ? "top-start" : "bottom-start"
  end

  def menu_classes
    "lui:hidden lui:absolute lui:left-0 lui:top-0 lui:z-50 lui:min-w-[12rem] lui:rounded-md lui:bg-surface lui:p-1 lui:shadow-lg lui:ring-1 lui:ring-border"
  end

  def item_classes
    "lui:block lui:cursor-pointer lui:rounded-md lui:px-4 lui:py-2 lui:text-sm/5 lui:font-medium lui:text-foreground lui:outline-hidden lui:hover:bg-surface-hover lui:focus-visible:bg-surface-hover"
  end
end
