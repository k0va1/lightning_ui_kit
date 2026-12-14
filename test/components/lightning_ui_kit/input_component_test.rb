require "test_helper"

class LightningUiKit::InputComponentTest < ViewComponent::TestCase
  def test_renders_with_name
    result = render_inline(LightningUiKit::InputComponent.new(name: "email"))

    assert_includes result.to_html, "email"
  end

  def test_renders_with_label
    result = render_inline(LightningUiKit::InputComponent.new(name: "username", label: "Username"))

    assert_includes result.to_html, "Username"
  end

  def test_renders_with_placeholder
    result = render_inline(LightningUiKit::InputComponent.new(name: "search", placeholder: "Search..."))

    assert_includes result.to_html, "Search..."
  end

  def test_renders_with_value
    result = render_inline(LightningUiKit::InputComponent.new(name: "name", value: "John"))

    assert_includes result.to_html, "John"
  end

  def test_renders_with_description
    result = render_inline(LightningUiKit::InputComponent.new(name: "password", description: "Must be 8 characters"))

    assert_includes result.to_html, "Must be 8 characters"
  end

  def test_renders_with_error
    result = render_inline(LightningUiKit::InputComponent.new(name: "email", error: "Invalid email"))

    assert_includes result.to_html, "Invalid email"
  end

  def test_renders_different_types
    result = render_inline(LightningUiKit::InputComponent.new(name: "pass", type: :password))

    assert_includes result.to_html, "password"
  end

  def test_renders_datetime_type
    result = render_inline(LightningUiKit::InputComponent.new(name: "scheduled_at", type: :datetime))

    assert_includes result.to_html, "datetime-local"
  end

  def test_renders_default_label_from_name
    result = render_inline(LightningUiKit::InputComponent.new(name: "first_name"))

    assert_includes result.to_html, "First name"
  end

  def test_renders_custom_label_over_default
    result = render_inline(LightningUiKit::InputComponent.new(name: "first_name", label: "Your Name"))

    assert_includes result.to_html, "Your Name"
    refute_includes result.to_html, "First name"
  end

  def test_does_not_render_label_when_false
    result = render_inline(LightningUiKit::InputComponent.new(name: "first_name", label: false))

    refute_includes result.to_html, "First name"
    refute_includes result.to_html, "<label"
  end

  def test_email_type_renders_native_email_when_text_replacement_is_disabled
    result = render_inline(LightningUiKit::InputComponent.new(name: "email", type: :email, allow_text_replacement: false))
    input = result.at_css("input[name=email]")

    assert_equal "email", input["type"]
    assert_nil input["inputmode"]
    assert_nil input["pattern"]
  end

  def test_email_renders_text_input_with_email_hints_by_default
    result = render_inline(LightningUiKit::InputComponent.new(name: "email", type: :email))
    input = result.at_css("input[name=email]")

    assert_equal "text", input["type"]
    assert_equal "email", input["inputmode"]
    assert_equal "email", input["autocomplete"]
    assert_equal "none", input["autocapitalize"]
    assert_equal "false", input["spellcheck"]
    assert_equal "Enter an email address, like name@example.com", input["title"]
  end

  def test_email_text_replacement_pattern_accepts_addresses_and_rejects_malformed
    result = render_inline(LightningUiKit::InputComponent.new(name: "email", type: :email))
    pattern = Regexp.new("\\A(?:#{result.at_css("input[name=email]")["pattern"]})\\z")

    assert_match pattern, "name@example.com"
    assert_match pattern, "first.last+tag@sub.example.co.uk"
    refute_match pattern, "foo@"
    refute_match pattern, "foo@example"
    refute_match pattern, "foo bar@example.com"
    refute_match pattern, "foo@@example.com"
  end

  def test_email_text_replacement_with_form_builder
    user = Struct.new(:email) {
      include ActiveModel::Validations

      def self.name = "User"
    }.new("name@example.com")
    form = ActionView::Helpers::FormBuilder.new(:user, user, vc_test_controller.view_context, {})
    result = render_inline(LightningUiKit::InputComponent.new(name: :email, type: :email, form: form))
    input = result.at_css("input[name='user[email]']")

    assert_equal "text", input["type"]
    assert_equal "email", input["inputmode"]
    assert_equal "name@example.com", input["value"]
    assert input["pattern"].present?
  end

  def test_email_text_replacement_attributes_can_be_overridden
    result = render_inline(LightningUiKit::InputComponent.new(
      name: "email", type: :email,
      input_options: {autocomplete: "username", title: "Work email"}
    ))
    input = result.at_css("input[name=email]")

    assert_equal "username", input["autocomplete"]
    assert_equal "Work email", input["title"]
  end

  def test_allow_text_replacement_is_ignored_for_other_types
    result = render_inline(LightningUiKit::InputComponent.new(name: "pass", type: :password))
    input = result.at_css("input[name=pass]")

    assert_equal "password", input["type"]
    assert_nil input["inputmode"]
  end
end
