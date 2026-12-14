require "test_helper"

class LightningUiKit::ToggleComponentTest < ViewComponent::TestCase
  def test_renders_content
    result = render_inline(LightningUiKit::ToggleComponent.new) { "Bold" }

    assert_includes result.to_html, "Bold"
    assert_includes result.to_html, 'data-controller="lui-toggle"'
  end

  def test_off_by_default
    result = render_inline(LightningUiKit::ToggleComponent.new) { "x" }

    assert_includes result.to_html, 'data-state="off"'
    assert_includes result.to_html, 'aria-pressed="false"'
  end

  def test_pressed
    result = render_inline(LightningUiKit::ToggleComponent.new(pressed: true)) { "x" }

    assert_includes result.to_html, 'data-state="on"'
    assert_includes result.to_html, 'aria-pressed="true"'
  end

  def test_disabled
    result = render_inline(LightningUiKit::ToggleComponent.new(disabled: true)) { "x" }

    assert_includes result.to_html, "disabled"
  end

  def test_outline_variant
    result = render_inline(LightningUiKit::ToggleComponent.new(variant: :outline)) { "x" }

    assert_includes result.to_html, "lui:border"
  end

  def test_on_state_uses_inverted_surface
    result = render_inline(LightningUiKit::ToggleComponent.new(pressed: true)) { "x" }
    classes = result.at_css("button")["class"]

    assert_includes classes, "lui:data-[state=on]:bg-surface-invert"
    assert_includes classes, "lui:data-[state=on]:text-foreground-invert"
    assert_includes classes, "lui:data-[state=on]:hover:bg-surface-invert/90"
    assert_includes classes, "lui:focus-visible:outline-2"
  end

  def test_passes_aria_and_title
    result = render_inline(LightningUiKit::ToggleComponent.new(aria: {label: "Bold"}, title: "Bold")) { "B" }
    button = result.at_css("button")

    assert_equal "Bold", button["aria-label"]
    assert_equal "Bold", button["title"]
    assert_equal "false", button["aria-pressed"]
  end
end
