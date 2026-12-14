require "test_helper"

class LightningUiKit::TooltipComponentTest < ViewComponent::TestCase
  def test_renders_with_text
    result = render_inline(LightningUiKit::TooltipComponent.new(text: "Helpful tip")) { "Hover me" }

    assert_includes result.to_html, "Helpful tip"
    assert_includes result.to_html, "Hover me"
  end

  def test_renders_tooltip_controller
    result = render_inline(LightningUiKit::TooltipComponent.new(text: "Info")) { "?" }

    assert_includes result.to_html, "lui-tooltip"
  end

  def test_renders_with_content
    result = render_inline(LightningUiKit::TooltipComponent.new(text: "Tooltip text")) { "Trigger element" }

    assert_includes result.to_html, "Trigger element"
  end

  def test_uses_bubbling_focus_events
    result = render_inline(LightningUiKit::TooltipComponent.new(text: "Info")) { "?" }
    action = result.at_css('[data-controller="lui-tooltip"]')["data-action"]

    assert_includes action, "focusin->lui-tooltip#show"
    assert_includes action, "focusout->lui-tooltip#hide"
    refute_includes action, "focus->lui-tooltip#show"
    refute_includes action, "blur->lui-tooltip#hide"
  end

  def test_tooltip_element_has_id_and_role
    result = render_inline(LightningUiKit::TooltipComponent.new(text: "Info")) { "?" }
    tooltip = result.at_css('[data-lui-tooltip-target="template"] > [role="tooltip"]')

    assert tooltip
    assert_match(/\Alui-tooltip-\d+\z/, tooltip["id"])
    assert_includes tooltip.text, "Info"
  end
end
