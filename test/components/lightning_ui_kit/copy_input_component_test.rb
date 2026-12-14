require "test_helper"

class LightningUiKit::CopyInputComponentTest < ViewComponent::TestCase
  def test_renders_readonly_input_with_value
    result = render_inline(LightningUiKit::CopyInputComponent.new(value: "sk_live_123"))

    input = result.at_css('input[data-lui-clipboard-target="input"]')
    assert_equal "sk_live_123", input["value"]
    assert input.key?("readonly")
    assert_equal "text", input["type"]
  end

  def test_label_is_associated_with_input
    result = render_inline(LightningUiKit::CopyInputComponent.new(value: "abc", label: "API Key"))

    input = result.at_css("input")
    label = result.at_css("label")
    assert input["id"].present?
    assert_equal input["id"], label["for"]
  end

  def test_copy_button_is_named_and_focusable
    result = render_inline(LightningUiKit::CopyInputComponent.new(value: "abc", copy_label: "Copy key"))

    button = result.at_css('button[data-action="click->lui-clipboard#copy"]')
    assert_equal "Copy key", button["aria-label"]
    assert_includes button["class"], "lui:focus-visible:outline-2"
    assert_includes button["class"], "lui:focus-visible:outline-focus"
    refute_includes button["class"], "outline-hidden"
  end

  def test_renders_polite_live_region_and_feedback_texts
    result = render_inline(LightningUiKit::CopyInputComponent.new(value: "abc"))

    status = result.at_css('[data-lui-clipboard-target="status"]')
    assert_equal "polite", status["aria-live"]
    assert_includes status["class"], "lui:sr-only"

    root = result.at_css('[data-controller="lui-clipboard"]')
    assert_equal "Copied", root["data-lui-clipboard-copied-text-value"]
    assert_equal "Couldn't copy. Select the text and copy it manually.", root["data-lui-clipboard-copy-failed-text-value"]
  end

  def test_custom_feedback_texts
    result = render_inline(LightningUiKit::CopyInputComponent.new(value: "abc", copied_text: "Copié", copy_failed_text: "Échec"))
    root = result.at_css('[data-controller="lui-clipboard"]')

    assert_equal "Copié", root["data-lui-clipboard-copied-text-value"]
    assert_equal "Échec", root["data-lui-clipboard-copy-failed-text-value"]
  end

  def test_secret_renders_visibility_toggle_with_show_label
    result = render_inline(LightningUiKit::CopyInputComponent.new(value: "abc", secret: true))

    assert_equal "password", result.at_css("input")["type"]
    toggle = result.at_css('button[data-lui-clipboard-target="toggle"]')
    assert_equal "Show value", toggle["aria-label"]
    assert_includes toggle["class"], "lui:focus-visible:outline-focus"

    root = result.at_css('[data-controller="lui-clipboard"]')
    assert_equal "Show value", root["data-lui-clipboard-show-label-value"]
    assert_equal "Hide value", root["data-lui-clipboard-hide-label-value"]
  end

  def test_no_toggle_without_secret
    result = render_inline(LightningUiKit::CopyInputComponent.new(value: "abc"))

    refute result.at_css('[data-lui-clipboard-target="toggle"]')
  end
end
