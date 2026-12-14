require "test_helper"

class LightningUiKit::CollapsibleComponentTest < ViewComponent::TestCase
  def test_renders_trigger_and_body
    result = render_inline(LightningUiKit::CollapsibleComponent.new) do |collapsible|
      collapsible.with_trigger { "Toggle me" }
      collapsible.with_body { "Hidden content" }
    end

    assert_includes result.to_html, "Toggle me"
    assert_includes result.to_html, "Hidden content"
  end

  def test_wires_stimulus_controller
    result = render_inline(LightningUiKit::CollapsibleComponent.new) do |collapsible|
      collapsible.with_trigger { "t" }
      collapsible.with_body { "b" }
    end

    assert_includes result.to_html, 'data-controller="lui-collapsible"'
    assert_includes data_actions(result), "click->lui-collapsible#toggle"
  end

  def test_closed_by_default
    result = render_inline(LightningUiKit::CollapsibleComponent.new) do |collapsible|
      collapsible.with_trigger { "t" }
      collapsible.with_body { "b" }
    end

    assert_includes result.to_html, "lui:grid-rows-[0fr]"
    assert_includes result.to_html, 'data-lui-collapsible-open-value="false"'
  end

  def test_open_when_specified
    result = render_inline(LightningUiKit::CollapsibleComponent.new(open: true)) do |collapsible|
      collapsible.with_trigger { "t" }
      collapsible.with_body { "b" }
    end

    assert_includes result.to_html, "lui:grid-rows-[1fr]"
    assert_includes result.to_html, 'data-lui-collapsible-open-value="true"'
  end

  def test_trigger_is_a_button_with_aria
    result = render_inline(LightningUiKit::CollapsibleComponent.new) do |collapsible|
      collapsible.with_trigger { "t" }
      collapsible.with_body { "b" }
    end
    button = result.at_css('button[data-action="click->lui-collapsible#toggle"]')
    content = result.at_css('[data-lui-collapsible-target="content"]')

    assert_equal "button", button["type"]
    assert_equal "false", button["aria-expanded"]
    assert_equal content["id"], button["aria-controls"]
    assert_includes button["class"], "lui:focus-visible:outline-focus"
    assert content.key?("inert")
  end

  def test_open_content_is_not_inert
    result = render_inline(LightningUiKit::CollapsibleComponent.new(open: true)) do |collapsible|
      collapsible.with_trigger { "t" }
      collapsible.with_body { "b" }
    end

    assert_equal "true", result.at_css("button")["aria-expanded"]
    assert_nil result.at_css('[data-lui-collapsible-target="content"]')["inert"]
  end
end
