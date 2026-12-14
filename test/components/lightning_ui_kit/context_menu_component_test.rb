require "test_helper"

class LightningUiKit::ContextMenuComponentTest < ViewComponent::TestCase
  def test_renders_trigger_and_items
    result = render_inline(LightningUiKit::ContextMenuComponent.new) do |menu|
      menu.with_trigger { "Right-click" }
      menu.with_item { "Back" }
      menu.with_item { "Reload" }
    end

    assert_includes result.to_html, "Right-click"
    assert_includes result.to_html, "Back"
    assert_includes result.to_html, "Reload"
  end

  def test_wires_controller_and_contextmenu_action
    result = render_inline(LightningUiKit::ContextMenuComponent.new) do |menu|
      menu.with_trigger { "t" }
      menu.with_item { "i" }
    end

    assert_includes result.to_html, 'data-controller="lui-context-menu"'
    assert_includes data_actions(result), "contextmenu->lui-context-menu#open"
  end

  def test_content_hidden_by_default
    result = render_inline(LightningUiKit::ContextMenuComponent.new) do |menu|
      menu.with_trigger { "t" }
      menu.with_item { "i" }
    end

    assert_includes result.to_html, "lui:hidden"
  end

  def test_trigger_is_keyboard_operable
    result = render_inline(LightningUiKit::ContextMenuComponent.new) do |menu|
      menu.with_trigger { "t" }
      menu.with_item { "i" }
    end
    trigger = result.at_css('[data-lui-context-menu-target="trigger"]')
    content = result.at_css('[role="menu"]')

    assert_equal "0", trigger["tabindex"]
    assert_equal content["id"], trigger["aria-controls"]
    assert_equal "Shift+F10", trigger["aria-keyshortcuts"]
    assert_includes trigger["data-action"], "keydown->lui-context-menu#triggerKeydown"
    assert_includes trigger["class"], LightningUiKit::BaseComponent::FOCUS_RING
  end

  def test_items_are_roving_menuitems
    result = render_inline(LightningUiKit::ContextMenuComponent.new) do |menu|
      menu.with_trigger { "t" }
      menu.with_item { "Back" }
      menu.with_item { "Reload" }
    end

    assert_includes result.at_css('[role="menu"]')["data-action"], "keydown->lui-context-menu#menuKeydown"
    items = result.css('[role="menuitem"]')
    assert_equal 2, items.size
    items.each do |item|
      assert_equal "-1", item["tabindex"]
      assert_includes item["class"], "lui:focus-visible:bg-surface-hover"
    end
  end
end
