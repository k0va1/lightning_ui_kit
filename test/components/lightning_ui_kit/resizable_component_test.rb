require "test_helper"

class LightningUiKit::ResizableComponentTest < ViewComponent::TestCase
  def test_renders_both_panels_and_handle
    result = render_inline(LightningUiKit::ResizableComponent.new) do |resizable|
      resizable.with_panel_one { "One" }
      resizable.with_panel_two { "Two" }
    end

    assert_includes result.to_html, "One"
    assert_includes result.to_html, "Two"
    assert_includes result.to_html, 'data-lui-resizable-target="handle"'
  end

  def test_wires_controller
    result = render_inline(LightningUiKit::ResizableComponent.new) do |resizable|
      resizable.with_panel_one { "a" }
      resizable.with_panel_two { "b" }
    end

    assert_includes result.to_html, 'data-controller="lui-resizable"'
    assert_includes data_actions(result), "pointerdown->lui-resizable#start"
  end

  def test_horizontal_by_default
    result = render_inline(LightningUiKit::ResizableComponent.new) do |resizable|
      resizable.with_panel_one { "a" }
      resizable.with_panel_two { "b" }
    end

    assert_includes result.to_html, 'data-lui-resizable-direction-value="horizontal"'
    assert_includes result.to_html, "lui:cursor-col-resize"
  end

  def test_vertical_direction
    result = render_inline(LightningUiKit::ResizableComponent.new(direction: :vertical)) do |resizable|
      resizable.with_panel_one { "a" }
      resizable.with_panel_two { "b" }
    end

    assert_includes result.to_html, 'data-lui-resizable-direction-value="vertical"'
    assert_includes result.to_html, "lui:cursor-row-resize"
  end

  def test_initial_basis
    result = render_inline(LightningUiKit::ResizableComponent.new(initial: 30)) do |resizable|
      resizable.with_panel_one { "a" }
      resizable.with_panel_two { "b" }
    end

    assert_includes result.to_html, "flex-basis: 30%;"
  end

  def test_handle_is_keyboard_operable_separator
    result = render_inline(LightningUiKit::ResizableComponent.new(initial: 30)) do |resizable|
      resizable.with_panel_one { "a" }
      resizable.with_panel_two { "b" }
    end

    handle = result.at_css('[data-lui-resizable-target="handle"]')
    assert_equal "separator", handle["role"]
    assert_equal "0", handle["tabindex"]
    assert_equal "vertical", handle["aria-orientation"]
    assert_equal "30", handle["aria-valuenow"]
    assert_equal "10", handle["aria-valuemin"]
    assert_equal "90", handle["aria-valuemax"]
    assert_equal "Resize panels", handle["aria-label"]
    assert_includes handle["data-action"], "keydown->lui-resizable#keydown"
    assert_includes handle["class"], LightningUiKit::BaseComponent::FOCUS_RING
    refute_includes handle["class"], "interactive"
  end

  def test_custom_handle_label_and_vertical_orientation
    result = render_inline(LightningUiKit::ResizableComponent.new(direction: :vertical, handle_label: "Resize editor")) do |resizable|
      resizable.with_panel_one { "a" }
      resizable.with_panel_two { "b" }
    end

    handle = result.at_css('[data-lui-resizable-target="handle"]')
    assert_equal "Resize editor", handle["aria-label"]
    assert_equal "horizontal", handle["aria-orientation"]
  end

  def test_aria_valuenow_clamped_to_range
    result = render_inline(LightningUiKit::ResizableComponent.new(initial: 95)) do |resizable|
      resizable.with_panel_one { "a" }
      resizable.with_panel_two { "b" }
    end

    assert_equal "90", result.at_css('[data-lui-resizable-target="handle"]')["aria-valuenow"]
  end
end
