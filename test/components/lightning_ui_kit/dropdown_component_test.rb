require "test_helper"

class LightningUiKit::DropdownComponentTest < ViewComponent::TestCase
  def test_renders_component
    result = render_inline(LightningUiKit::DropdownComponent.new)

    assert_includes result.to_html, "lui-dropdown"
  end

  def test_renders_with_trigger_text
    result = render_inline(LightningUiKit::DropdownComponent.new(trigger_text: "Options"))

    assert_includes result.to_html, "Options"
  end

  def test_renders_bottom_position_by_default
    result = render_inline(LightningUiKit::DropdownComponent.new)

    assert_equal "bottom-start", result.at_css('[data-controller="lui-dropdown"]')["data-lui-dropdown-placement-value"]
  end

  def test_renders_top_position
    result = render_inline(LightningUiKit::DropdownComponent.new(position: :top))

    assert_equal "top-start", result.at_css('[data-controller="lui-dropdown"]')["data-lui-dropdown-placement-value"]
  end

  def test_menu_aria_wiring
    result = render_inline(LightningUiKit::DropdownComponent.new(trigger_text: "Options")) do |dropdown|
      dropdown.with_item { "Edit" }
      dropdown.with_item { "Delete" }
    end

    trigger = result.at_css("button")
    menu = result.at_css('[role="menu"]')

    assert_equal "menu", trigger["aria-haspopup"]
    assert_equal "false", trigger["aria-expanded"]
    assert_equal menu["id"], trigger["aria-controls"]
    assert_equal trigger["id"], menu["aria-labelledby"]
    assert_includes trigger["data-action"], "keydown->lui-dropdown#triggerKeydown"
    assert_includes menu["data-action"], "keydown->lui-dropdown#menuKeydown"

    items = result.css('[role="menuitem"]')
    assert_equal 2, items.size
    items.each do |item|
      assert_equal "-1", item["tabindex"]
      assert_includes item["class"], "lui:focus-visible:bg-surface-hover"
    end
  end

  def test_menu_panel_has_min_width_and_no_dead_transition_classes
    result = render_inline(LightningUiKit::DropdownComponent.new)
    menu_class = result.at_css('[role="menu"]')["class"]

    assert_includes menu_class, "lui:min-w-[12rem]"
    assert_includes menu_class, "lui:bg-surface"
    refute_includes menu_class, "lui:origin-top-left"
    refute_includes menu_class, "lui:transition"
    refute_includes result.to_html, "data-transition-enter-from"
  end
end
