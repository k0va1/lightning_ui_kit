require "test_helper"

class LightningUiKit::ButtonComponentTest < ViewComponent::TestCase
  def test_renders_with_content
    result = render_inline(LightningUiKit::ButtonComponent.new) { "Click me" }

    assert_includes result.to_html, "Click me"
    assert_includes result.to_html, "<button"
  end

  def test_renders_as_link_when_url_provided
    result = render_inline(LightningUiKit::ButtonComponent.new(url: "/path")) { "Go" }

    assert_includes result.to_html, "<a"
    assert_includes result.to_html, "/path"
  end

  def test_renders_outline_style
    result = render_inline(LightningUiKit::ButtonComponent.new(style: :outline)) { "Outline" }

    assert_includes result.to_html, "lui:border-border"
  end

  def test_renders_destructive_style
    result = render_inline(LightningUiKit::ButtonComponent.new(style: :destructive)) { "Delete" }

    assert_includes result.to_html, "lui:border-destructive-border"
  end

  def test_renders_small_size
    result = render_inline(LightningUiKit::ButtonComponent.new(size: :small)) { "Small" }

    assert_includes result.to_html, "lui:text-xs"
  end

  def test_renders_disabled
    result = render_inline(LightningUiKit::ButtonComponent.new(disabled: true)) { "Disabled" }

    assert_includes result.to_html, "disabled"
  end

  def test_default_and_destructive_have_focus_visible_ring
    [:default, :destructive, :outline].each do |style|
      result = render_inline(LightningUiKit::ButtonComponent.new(style: style)) { "x" }
      classes = result.at_css("button")["class"]

      assert_includes classes, "lui:focus-visible:outline-2", "missing focus ring for #{style}"
      assert_includes classes, "lui:focus-visible:outline-focus"
    end
  end

  def test_outline_does_not_show_ring_on_mouse_focus
    result = render_inline(LightningUiKit::ButtonComponent.new(style: :outline)) { "x" }

    refute_includes result.at_css("button")["class"], "lui:focus:outline-2"
  end

  def test_disabled_cursor
    result = render_inline(LightningUiKit::ButtonComponent.new) { "x" }

    assert_includes result.at_css("button")["class"], "lui:disabled:cursor-not-allowed"
  end

  def test_passes_html_options_to_button
    result = render_inline(LightningUiKit::ButtonComponent.new(icon: "plus", aria: {label: "Add item"}, title: "Add", id: "add-btn"))
    button = result.at_css("button")

    assert_equal "Add item", button["aria-label"]
    assert_equal "Add", button["title"]
    assert_equal "add-btn", button["id"]
  end

  def test_passes_html_options_to_link
    result = render_inline(LightningUiKit::ButtonComponent.new(url: "/new", icon: "plus", aria: {label: "Add item"})) { "" }

    assert_equal "Add item", result.at_css("a")["aria-label"]
  end
end
