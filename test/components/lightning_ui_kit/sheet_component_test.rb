require "test_helper"

class LightningUiKit::SheetComponentTest < ViewComponent::TestCase
  def test_renders_trigger_body_and_title
    result = render_inline(LightningUiKit::SheetComponent.new(title: "Edit", description: "Desc")) do |sheet|
      sheet.with_trigger { "Open" }
      sheet.with_body { "Body content" }
    end

    assert_includes result.to_html, "Open"
    assert_includes result.to_html, "Body content"
    assert_includes result.to_html, "Edit"
    assert_includes result.to_html, "Desc"
  end

  def test_wires_stimulus_controller
    result = render_inline(LightningUiKit::SheetComponent.new) do |sheet|
      sheet.with_trigger { "Open" }
      sheet.with_body { "b" }
    end

    assert_includes result.to_html, 'data-controller="lui-sheet"'
    assert_includes data_actions(result), "click->lui-sheet#open"
  end

  def test_right_side_by_default
    result = render_inline(LightningUiKit::SheetComponent.new) do |sheet|
      sheet.with_trigger { "Open" }
      sheet.with_body { "b" }
    end

    assert_includes result.to_html, "lui:right-0"
    assert_includes result.to_html, 'data-lui-sheet-panel-closed-class="lui:translate-x-full"'
  end

  def test_left_side
    result = render_inline(LightningUiKit::SheetComponent.new(side: :left)) do |sheet|
      sheet.with_trigger { "Open" }
      sheet.with_body { "b" }
    end

    assert_includes result.to_html, "lui:left-0"
    assert_includes result.to_html, 'data-lui-sheet-panel-closed-class="lui:-translate-x-full"'
  end

  def test_renders_actions
    result = render_inline(LightningUiKit::SheetComponent.new) do |sheet|
      sheet.with_trigger { "Open" }
      sheet.with_body { "b" }
      sheet.with_action { "Save" }
    end

    assert_includes result.to_html, "Save"
  end

  def test_top_and_bottom_sides_cap_height
    %i[top bottom].each do |side|
      result = render_inline(LightningUiKit::SheetComponent.new(side: side)) { |sheet| sheet.with_body { "b" } }

      assert_includes result.at_css('[data-lui-sheet-target="panel"]')["class"], "lui:max-h-[85dvh]"
    end
  end

  def test_close_button_is_labelled_and_has_focus_ring
    result = render_inline(LightningUiKit::SheetComponent.new) { |sheet| sheet.with_body { "b" } }
    button = result.at_css('button[data-action="click->lui-sheet#close"]')

    assert_equal "Close panel", button["aria-label"]
    assert_includes button["class"], "lui:size-8"
    assert_includes button["class"], "lui:end-3"
    assert_includes button["class"], "lui:focus-visible:outline-focus"
  end

  def test_dialog_is_labelled_by_title
    result = render_inline(LightningUiKit::SheetComponent.new(id: "edit-sheet", title: "Edit profile")) { |sheet| sheet.with_body { "b" } }
    dialog = result.at_css("dialog")

    assert_equal "edit-sheet-title", dialog["aria-labelledby"]
    assert_equal "Edit profile", result.at_css("h2#edit-sheet-title").text
    assert_includes result.at_css("h2").parent["class"], "lui:pe-8"
  end

  def test_no_aria_labelledby_without_title
    result = render_inline(LightningUiKit::SheetComponent.new) { |sheet| sheet.with_body { "b" } }

    assert_nil result.at_css("dialog")["aria-labelledby"]
  end
end
