require "test_helper"

class LightningUiKit::TabsComponentTest < ViewComponent::TestCase
  def test_renders_tabs
    result = render_inline(LightningUiKit::TabsComponent.new) do |tabs|
      tabs.with_tab(title: "Tab 1") { "Content 1" }
      tabs.with_tab(title: "Tab 2") { "Content 2" }
    end

    assert_includes result.to_html, "lui-tabs"
    assert_includes result.to_html, "Tab 1"
    assert_includes result.to_html, "Tab 2"
  end

  def test_renders_tab_panels
    result = render_inline(LightningUiKit::TabsComponent.new) do |tabs|
      tabs.with_tab(title: "First") { "Panel content" }
    end

    assert_includes result.to_html, "Panel content"
    assert_includes result.to_html, 'role="tabpanel"'
  end

  def test_renders_tablist_role
    result = render_inline(LightningUiKit::TabsComponent.new) do |tabs|
      tabs.with_tab(title: "Tab") { "Content" }
    end

    assert_includes result.to_html, 'role="tablist"'
    assert_includes result.to_html, 'role="tab"'
  end

  def test_renders_aria_attributes
    result = render_inline(LightningUiKit::TabsComponent.new) do |tabs|
      tabs.with_tab(title: "Tab") { "Content" }
    end

    assert_includes result.to_html, "aria-controls"
    assert_includes result.to_html, "aria-labelledby"
    assert_includes result.to_html, "aria-selected"
  end

  def test_renders_with_custom_default_tab
    result = render_inline(LightningUiKit::TabsComponent.new(default_tab: 1)) do |tabs|
      tabs.with_tab(title: "Tab 1") { "Content 1" }
      tabs.with_tab(title: "Tab 2") { "Content 2" }
    end

    assert_includes result.to_html, 'data-lui-tabs-default-tab-value="1"'
  end

  def test_default_tab_is_active_on_server
    result = render_inline(LightningUiKit::TabsComponent.new(default_tab: 1)) do |tabs|
      tabs.with_tab(title: "Tab 1") { "Content 1" }
      tabs.with_tab(title: "Tab 2") { "Content 2" }
    end
    tabs = result.css('[role="tab"]')
    panels = result.css('[role="tabpanel"]')

    assert_equal %w[false true], tabs.map { |t| t["aria-selected"] }
    assert_equal %w[-1 0], tabs.map { |t| t["tabindex"] }
    assert_equal panels[1]["id"], tabs[1]["aria-controls"]
    assert_includes panels[0]["class"], "lui:hidden"
    refute_includes panels[1]["class"], "lui:hidden"
  end

  def test_tabs_and_panels_have_focus_rings
    result = render_inline(LightningUiKit::TabsComponent.new) do |tabs|
      tabs.with_tab(title: "Tab") { "Content" }
    end
    panel = result.at_css('[role="tabpanel"]')

    assert_equal "0", panel["tabindex"]
    assert_includes panel["class"], "lui:outline-hidden"
    assert_includes panel["class"], "lui:focus-visible:outline-focus"
    assert_includes result.at_css('[role="tab"]')["class"], "lui:focus-visible:outline-focus"
    assert_includes result.at_css('[role="tab"]')["data-action"], "keydown->lui-tabs#handleKeydown"
  end

  def test_tablist_scrolls_instead_of_clipping
    result = render_inline(LightningUiKit::TabsComponent.new) do |tabs|
      tabs.with_tab(title: "Tab") { "Content" }
    end
    list = result.at_css('[role="tablist"]')

    assert_includes list["class"], "lui:max-w-full"
    assert_includes list["class"], "lui:overflow-x-auto"
    assert_includes list["class"], "lui:[scrollbar-width:none]"
  end
end
