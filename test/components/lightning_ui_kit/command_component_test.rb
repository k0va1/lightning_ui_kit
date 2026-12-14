require "test_helper"

class LightningUiKit::CommandComponentTest < ViewComponent::TestCase
  def test_renders_input_and_items
    result = render_inline(LightningUiKit::CommandComponent.new) do |command|
      command.with_item(value: "a") { "Calendar" }
      command.with_item(value: "b") { "Settings" }
    end

    assert_includes result.to_html, 'data-controller="lui-command"'
    assert_includes result.to_html, "Calendar"
    assert_includes result.to_html, "Settings"
    assert_includes result.to_html, 'data-value="a"'
  end

  def test_custom_placeholder_and_empty_text
    result = render_inline(LightningUiKit::CommandComponent.new(placeholder: "Find...", empty_text: "Nothing here")) do |command|
      command.with_item(value: "a") { "One" }
    end

    assert_includes result.to_html, 'placeholder="Find..."'
    assert_includes result.to_html, "Nothing here"
  end

  def test_filter_action_wired
    result = render_inline(LightningUiKit::CommandComponent.new) do |command|
      command.with_item(value: "a") { "One" }
    end

    assert_includes data_actions(result), "input->lui-command#filter"
  end

  def test_default_empty_text
    result = render_inline(LightningUiKit::CommandComponent.new) do |command|
      command.with_item(value: "a") { "One" }
    end

    assert_equal "No results", result.at_css("[data-lui-command-target='empty']").text.strip
    assert result.at_css("[aria-live='polite'] [data-lui-command-target='empty']")
  end

  def test_input_has_accessible_name
    result = render_inline(LightningUiKit::CommandComponent.new)

    assert_equal "Search commands", result.at_css("input")["aria-label"]
  end

  def test_custom_label
    result = render_inline(LightningUiKit::CommandComponent.new(label: "Search actions"))

    assert_equal "Search actions", result.at_css("input")["aria-label"]
  end

  def test_combobox_wiring
    result = render_inline(LightningUiKit::CommandComponent.new) do |command|
      command.with_item(value: "a") { "One" }
      command.with_item(value: "b") { "Two" }
    end
    input = result.at_css("input")
    list = result.at_css("[role='listbox']")
    options = result.css("[role='option']")

    assert_equal "combobox", input["role"]
    assert_equal "list", input["aria-autocomplete"]
    assert_equal list["id"], input["aria-controls"]
    assert_equal "true", input["aria-expanded"]
    assert_equal ["#{list["id"]}-item-0", "#{list["id"]}-item-1"], options.map { |o| o["id"] }
    assert(options.all? { |o| o["aria-selected"] == "false" })
  end

  def test_aria_expanded_false_without_items
    result = render_inline(LightningUiKit::CommandComponent.new)

    assert_equal "false", result.at_css("input")["aria-expanded"]
  end

  def test_visible_focus_and_highlight_states
    result = render_inline(LightningUiKit::CommandComponent.new) do |command|
      command.with_item(value: "a") { "One" }
    end
    html = result.to_html

    assert_includes html, "lui:focus-within:ring-2"
    assert_includes html, "lui:focus-within:ring-focus"
    assert_includes html, "lui:text-base/6"
    assert_includes html, "lui:sm:text-sm/6"
    assert_includes result.at_css("[role='option']")["class"], "lui:aria-selected:bg-surface-hover"
  end
end
