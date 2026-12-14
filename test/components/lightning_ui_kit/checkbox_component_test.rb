require "test_helper"

class LightningUiKit::CheckboxComponentTest < ViewComponent::TestCase
  def test_renders_with_name
    result = render_inline(LightningUiKit::CheckboxComponent.new(name: "terms"))

    assert_includes result.to_html, "terms"
  end

  def test_renders_with_label
    result = render_inline(LightningUiKit::CheckboxComponent.new(name: "agree", label: "I agree"))

    assert_includes result.to_html, "I agree"
  end

  def test_renders_with_description
    result = render_inline(LightningUiKit::CheckboxComponent.new(name: "newsletter", description: "Subscribe to updates"))

    assert_includes result.to_html, "Subscribe to updates"
  end

  def test_renders_checked_state
    result = render_inline(LightningUiKit::CheckboxComponent.new(name: "active", checked: true))

    assert_includes result.to_html, "checked"
  end

  def test_renders_default_label_from_name
    result = render_inline(LightningUiKit::CheckboxComponent.new(name: "accept_terms"))

    assert_includes result.to_html, "Accept terms"
  end

  def test_renders_custom_label_over_default
    result = render_inline(LightningUiKit::CheckboxComponent.new(name: "accept_terms", label: "I Accept"))

    assert_includes result.to_html, "I Accept"
    refute_includes result.to_html, "Accept terms"
  end

  def test_does_not_render_label_when_false
    result = render_inline(LightningUiKit::CheckboxComponent.new(name: "accept_terms", label: false))

    refute_includes result.to_html, "Accept terms"
  end

  def test_renders_native_checkbox_with_associated_label
    result = render_inline(LightningUiKit::CheckboxComponent.new(name: "agree", label: "I agree"))

    input = result.at_css('input[type="checkbox"]')
    assert input
    assert_equal "agree", input["name"]
    assert_equal "true", input["value"]
    assert_equal input["id"], result.at_css("label")["for"]
    assert_nil result.at_css("[role=checkbox]")
    refute_includes result.to_html, "aria_checked"
  end

  def test_submits_false_when_unchecked_via_preceding_hidden_field
    result = render_inline(LightningUiKit::CheckboxComponent.new(name: "agree"))

    hidden = result.at_css('input[type="hidden"][name="agree"]')
    assert_equal "false", hidden["value"]
    assert_nil hidden["id"]
    assert result.css("input").index(hidden) < result.css("input").index(result.at_css('input[type="checkbox"]'))
  end

  def test_checked_renders_native_checked_attribute
    result = render_inline(LightningUiKit::CheckboxComponent.new(name: "active", checked: true))

    assert result.at_css('input[type="checkbox"][checked]')
  end

  def test_custom_value_is_used_as_checked_value_and_in_id
    result = render_inline(LightningUiKit::CheckboxComponent.new(name: "tags[]", value: "ruby"))

    input = result.at_css('input[type="checkbox"]')
    assert_equal "ruby", input["value"]
    assert_equal "tags_ruby", input["id"]
  end

  def test_disabled
    result = render_inline(LightningUiKit::CheckboxComponent.new(name: "agree", disabled: true, description: "Desc"))

    assert result.at_css('input[type="checkbox"][disabled]')
    assert result.at_css("label[data-disabled]")
    assert result.at_css("p[data-disabled]")
  end

  def test_description_is_linked_via_aria_describedby
    result = render_inline(LightningUiKit::CheckboxComponent.new(name: "agree", description: "Desc"))

    assert_equal result.at_css("p")["id"], result.at_css('input[type="checkbox"]')["aria-describedby"]
  end

  def test_indeterminate_sets_controller_value
    result = render_inline(LightningUiKit::CheckboxComponent.new(name: "all", indeterminate: true))

    assert result.at_css('[data-lui-checkbox-indeterminate-value="true"]')
  end

  def test_focus_indicator_uses_focus_visible
    result = render_inline(LightningUiKit::CheckboxComponent.new(name: "agree"))

    assert_includes result.to_html, "lui:group-has-focus-visible:outline-2"
    assert_includes result.to_html, "lui:border-border-input"
    refute_includes result.to_html, "group-data-focus"
  end

  def test_passes_aria_and_id_options
    result = render_inline(LightningUiKit::CheckboxComponent.new(name: "agree", label: false, id: "custom", aria: {label: "Agree"}))

    input = result.at_css('input[type="checkbox"]')
    assert_equal "custom", input["id"]
    assert_equal "Agree", input["aria-label"]
  end

  def test_form_builder_names_and_ids
    form = ActionView::Helpers::FormBuilder.new(:user, nil, vc_test_controller.view_context, {})
    result = render_inline(LightningUiKit::CheckboxComponent.new(name: :admin, form: form, label: "Admin"))
    input = result.at_css('input[type="checkbox"]')

    assert_equal "user[admin]", input["name"]
    assert_equal "user_admin", input["id"]
    assert_equal "user_admin", result.at_css("label")["for"]
    assert result.at_css('input[type="hidden"][name="user[admin]"][value="false"]')
  end
end
