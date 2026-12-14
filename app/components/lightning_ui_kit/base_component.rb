require "tailwind_merge"

class LightningUiKit::BaseComponent < ViewComponent::Base
  include LightningUiKit::HeroiconHelper

  # Shared keyboard focus indicator. Append to any focusable element whose
  # native outline is removed with `outline-hidden` / `outline-none`.
  FOCUS_RING = "lui:focus-visible:outline-solid lui:focus-visible:outline-2 lui:focus-visible:outline-offset-2 lui:focus-visible:outline-focus"

  def merge_classes(classes)
    TailwindMerge::Merger.new.merge(classes)
  end
end
