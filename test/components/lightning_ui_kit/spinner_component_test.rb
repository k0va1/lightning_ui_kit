require "test_helper"

class LightningUiKit::SpinnerComponentTest < ViewComponent::TestCase
  def test_renders_spinner
    result = render_inline(LightningUiKit::SpinnerComponent.new)

    assert_includes result.to_html, "lui:animate-spin"
  end

  def test_renders_svg
    result = render_inline(LightningUiKit::SpinnerComponent.new)

    assert_includes result.to_html, "<svg"
  end

  def test_announces_loading_to_assistive_tech
    result = render_inline(LightningUiKit::SpinnerComponent.new)

    assert_equal "Loading…", result.at_css("[role=status]").text.strip
    assert result.at_css("svg[aria-hidden=true][data-lui-motion=essential]")
  end

  def test_accepts_custom_label
    result = render_inline(LightningUiKit::SpinnerComponent.new(label: "Saving…"))

    assert_equal "Saving…", result.at_css("[role=status]").text.strip
  end
end
