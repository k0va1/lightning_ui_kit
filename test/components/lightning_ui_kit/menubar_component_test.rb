require "test_helper"

class LightningUiKit::MenubarComponentTest < ViewComponent::TestCase
  def test_renders_menus_and_items
    result = render_inline(LightningUiKit::MenubarComponent.new) do |menubar|
      menubar.with_menu(title: "File") do |menu|
        menu.with_item { "New Tab" }
        menu.with_item { "Print" }
      end
      menubar.with_menu(title: "Edit") do |menu|
        menu.with_item { "Undo" }
      end
    end

    assert_includes result.to_html, "File"
    assert_includes result.to_html, "Edit"
    assert_includes result.to_html, "New Tab"
    assert_includes result.to_html, "Undo"
  end

  def test_wires_controller
    result = render_inline(LightningUiKit::MenubarComponent.new) do |menubar|
      menubar.with_menu(title: "File") do |menu|
        menu.with_item { "New Tab" }
      end
    end

    assert_includes result.to_html, 'data-controller="lui-menubar"'
    assert_includes data_actions(result), "click->lui-menubar#toggle"
  end

  def test_menu_content_hidden_by_default
    result = render_inline(LightningUiKit::MenubarComponent.new) do |menubar|
      menubar.with_menu(title: "File") do |menu|
        menu.with_item { "New Tab" }
      end
    end

    assert_includes result.to_html, "lui:hidden"
    assert_equal 1, result.css('[data-lui-menubar-target="menu"]').size
  end

  def test_menu_aria_wiring
    result = render_inline(LightningUiKit::MenubarComponent.new) do |menubar|
      menubar.with_menu(title: "File") do |menu|
        menu.with_item { "New Tab" }
        menu.with_item { "Print" }
      end
    end

    assert result.at_css('[role="menubar"]')
    trigger = result.at_css('[data-lui-menubar-target="trigger"]')
    content = result.at_css('[data-lui-menubar-target="content"]')

    assert_equal "menuitem", trigger["role"]
    assert_equal "menu", trigger["aria-haspopup"]
    assert_equal "false", trigger["aria-expanded"]
    assert_equal content["id"], trigger["aria-controls"]
    assert_equal "menu", content["role"]
    assert_equal trigger["id"], content["aria-labelledby"]
    assert_includes trigger["data-action"], "keydown->lui-menubar#triggerKeydown"
    assert_includes content["data-action"], "keydown->lui-menubar#contentKeydown"

    items = content.css('[role="menuitem"]')
    assert_equal 2, items.size
    items.each { |item| assert_equal "-1", item["tabindex"] }
  end

  def test_trigger_has_focus_ring
    result = render_inline(LightningUiKit::MenubarComponent.new) do |menubar|
      menubar.with_menu(title: "File") { |menu| menu.with_item { "New Tab" } }
    end
    trigger_class = result.at_css('[data-lui-menubar-target="trigger"]')["class"]

    assert_includes trigger_class, LightningUiKit::BaseComponent::FOCUS_RING
    refute_includes trigger_class, "lui:outline-none"
  end

  def test_content_is_not_css_positioned_below_trigger
    result = render_inline(LightningUiKit::MenubarComponent.new) do |menubar|
      menubar.with_menu(title: "File") { |menu| menu.with_item { "New Tab" } }
    end

    refute_includes result.at_css('[data-lui-menubar-target="content"]')["class"], "lui:top-full"
  end
end
