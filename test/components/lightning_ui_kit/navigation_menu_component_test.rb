require "test_helper"

class LightningUiKit::NavigationMenuComponentTest < ViewComponent::TestCase
  def test_renders_dropdown_and_link_items
    result = render_inline(LightningUiKit::NavigationMenuComponent.new) do |nav|
      nav.with_item(title: "Products") { "Panel content" }
      nav.with_item(title: "Docs", href: "/docs")
    end

    assert_includes result.to_html, "Products"
    assert_includes result.to_html, "Panel content"
    assert_includes result.to_html, 'href="/docs"'
    assert_includes result.to_html, "Docs"
  end

  def test_wires_controller
    result = render_inline(LightningUiKit::NavigationMenuComponent.new) do |nav|
      nav.with_item(title: "Products") { "x" }
    end

    assert_includes result.to_html, 'data-controller="lui-navigation-menu"'
    assert_includes data_actions(result), "mouseenter->lui-navigation-menu#open"
  end

  def test_link_item_has_no_dropdown_content
    result = render_inline(LightningUiKit::NavigationMenuComponent.new) do |nav|
      nav.with_item(title: "Docs", href: "/docs")
    end

    refute_includes result.to_html, 'data-lui-navigation-menu-target="content"'
  end

  def test_trigger_controls_content_and_has_focus_ring
    result = render_inline(LightningUiKit::NavigationMenuComponent.new) do |nav|
      nav.with_item(title: "Products") { "x" }
      nav.with_item(title: "Docs", href: "/docs")
    end
    button = result.at_css("button")
    content = result.at_css('[data-lui-navigation-menu-target="content"]')

    assert_equal content["id"], button["aria-controls"]
    assert_equal "false", button["aria-expanded"]
    assert_includes button["class"], LightningUiKit::BaseComponent::FOCUS_RING
    refute_includes button["class"], "outline-none"
    assert_includes result.at_css("a")["class"], LightningUiKit::BaseComponent::FOCUS_RING
    assert_includes result.at_css("li")["data-action"], "keydown.esc->lui-navigation-menu#closeOnEscape"
  end

  def test_content_is_not_css_positioned_below_trigger
    result = render_inline(LightningUiKit::NavigationMenuComponent.new) do |nav|
      nav.with_item(title: "Products") { "x" }
    end

    refute_includes result.at_css('[data-lui-navigation-menu-target="content"]')["class"], "lui:top-full"
  end
end
