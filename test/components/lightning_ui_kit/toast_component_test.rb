require "test_helper"

class LightningUiKit::ToastComponentTest < ViewComponent::TestCase
  def test_renders_with_content
    result = render_inline(LightningUiKit::ToastComponent.new) { "Success!" }

    assert_includes result.to_html, "Success!"
  end

  def test_renders_fixed_position
    result = render_inline(LightningUiKit::ToastComponent.new) { "Toast" }

    assert_includes result.to_html, "lui:fixed"
    assert_includes result.to_html, "lui:bottom-5"
  end

  def test_renders_with_custom_classes
    result = render_inline(LightningUiKit::ToastComponent.new(class: "lui:top-5")) { "Top toast" }

    assert_includes result.to_html, "lui:top-5"
  end

  def test_announces_politely
    result = render_inline(LightningUiKit::ToastComponent.new) { "Saved" }
    toast = result.at_css('[role="status"]')

    assert toast
    assert_equal "polite", toast["aria-live"]
    assert_nil result.at_css('[role="alert"]')
  end

  def test_pauses_autodismiss_on_hover_and_focus
    result = render_inline(LightningUiKit::ToastComponent.new) { "Saved" }
    actions = result.at_css('[role="status"]')["data-action"]

    assert_includes actions, "mouseenter->lui-toast#pause"
    assert_includes actions, "mouseleave->lui-toast#resume"
    assert_includes actions, "focusin->lui-toast#pause"
    assert_includes actions, "focusout->lui-toast#resume"
  end

  def test_wrapper_does_not_block_clicks
    result = render_inline(LightningUiKit::ToastComponent.new) { "Saved" }

    assert_includes result.at_css('[data-controller="lui-toast"]')["class"], "lui:pointer-events-none"
    assert_includes result.at_css('[role="status"]')["class"], "lui:pointer-events-auto"
    assert_includes result.to_html, "lui:break-words"
  end

  def test_dismiss_button
    result = render_inline(LightningUiKit::ToastComponent.new) { "Saved" }
    button = result.at_css('button[data-action="click->lui-toast#close"]')

    assert_equal "Dismiss notification", button["aria-label"]
    assert_includes button["class"], "lui:focus-visible:outline-focus"
  end
end
