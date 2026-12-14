require "test_helper"

class LightningUiKit::RadioGroupComponentTest < ViewComponent::TestCase
  def test_renders_radio_group
    result = render_inline(LightningUiKit::RadioGroupComponent.new(name: :plan, label: "Plan")) do |group|
      group.with_option(value: "free", label: "Free")
      group.with_option(value: "pro", label: "Pro")
    end

    assert_includes result.to_html, "lui-radio-group"
    assert_includes result.to_html, "Plan"
    assert_includes result.to_html, 'role="radiogroup"'
  end

  def test_renders_options
    result = render_inline(LightningUiKit::RadioGroupComponent.new(name: :plan)) do |group|
      group.with_option(value: "free", label: "Free")
      group.with_option(value: "pro", label: "Pro")
    end

    assert_includes result.to_html, "Free"
    assert_includes result.to_html, "Pro"
    assert_includes result.to_html, 'role="radio"'
  end

  def test_renders_selected_option
    result = render_inline(LightningUiKit::RadioGroupComponent.new(name: :plan, selected: "pro")) do |group|
      group.with_option(value: "free", label: "Free")
      group.with_option(value: "pro", label: "Pro")
    end

    assert_includes result.to_html, "data-checked"
    assert_includes result.to_html, 'aria-checked="true"'
  end

  def test_renders_option_description
    result = render_inline(LightningUiKit::RadioGroupComponent.new(name: :plan)) do |group|
      group.with_option(value: "pro", label: "Pro", description: "Best value")
    end

    assert_includes result.to_html, "Best value"
  end

  def test_renders_hidden_field
    result = render_inline(LightningUiKit::RadioGroupComponent.new(name: :plan, selected: "pro")) do |group|
      group.with_option(value: "pro", label: "Pro")
    end

    assert_includes result.to_html, 'type="hidden"'
    assert_includes result.to_html, 'value="pro"'
  end

  def test_renders_with_description
    result = render_inline(LightningUiKit::RadioGroupComponent.new(name: :plan, label: "Plan", description: "Choose your plan")) do |group|
      group.with_option(value: "free", label: "Free")
    end

    assert_includes result.to_html, "Choose your plan"
  end

  def test_focus_indicator_uses_focus_visible
    result = render_inline(LightningUiKit::RadioGroupComponent.new(name: :plan)) do |group|
      group.with_option(value: "free", label: "Free")
    end

    assert_includes result.to_html, "lui:group-focus-visible:outline-2"
    assert_includes result.to_html, "lui:border-border-input"
    refute_includes result.to_html, "group-data-focus"
  end

  def test_selected_option_is_the_tab_stop
    result = render_inline(LightningUiKit::RadioGroupComponent.new(name: :plan, selected: "pro")) do |group|
      group.with_option(value: "free", label: "Free")
      group.with_option(value: "pro", label: "Pro")
    end

    assert_equal "-1", result.at_css('[data-value="free"]')["tabindex"]
    assert_equal "0", result.at_css('[data-value="pro"]')["tabindex"]
  end

  def test_first_enabled_option_is_the_tab_stop_without_selection
    result = render_inline(LightningUiKit::RadioGroupComponent.new(name: :plan)) do |group|
      group.with_option(value: "free", label: "Free", disabled: true)
      group.with_option(value: "pro", label: "Pro")
    end

    assert_equal "-1", result.at_css('[data-value="free"]')["tabindex"]
    assert_equal "true", result.at_css('[data-value="free"]')["aria-disabled"]
    assert_equal "0", result.at_css('[data-value="pro"]')["tabindex"]
  end

  def test_group_and_options_are_labelled
    result = render_inline(LightningUiKit::RadioGroupComponent.new(name: :plan, label: "Plan", description: "Pick one")) do |group|
      group.with_option(value: "pro", label: "Pro", description: "Best value")
    end

    group = result.at_css("[role=radiogroup]")
    assert_equal "Plan", result.at_css("##{group["aria-labelledby"]}").text.strip
    assert_equal "Pick one", result.at_css("##{group["aria-describedby"]}").text.strip
    option = result.at_css("[role=radio]")
    assert_equal "Pro", result.at_css("##{option["aria-labelledby"]}").text.strip
    assert_equal "Best value", result.at_css("##{option["aria-describedby"]}").text.strip
  end
end
