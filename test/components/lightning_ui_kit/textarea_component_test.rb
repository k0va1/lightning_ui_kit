require "test_helper"

class LightningUiKit::TextareaComponentTest < ViewComponent::TestCase
  def test_renders_with_name
    result = render_inline(LightningUiKit::TextareaComponent.new(name: "bio"))

    assert_includes result.to_html, "bio"
    assert_includes result.to_html, "<textarea"
  end

  def test_renders_with_label
    result = render_inline(LightningUiKit::TextareaComponent.new(name: "description", label: "Description"))

    assert_includes result.to_html, "Description"
  end

  def test_renders_with_value
    result = render_inline(LightningUiKit::TextareaComponent.new(name: "content", value: "Initial text"))

    assert_includes result.to_html, "Initial text"
  end

  def test_explicit_value_wins_over_the_form_builder_attribute
    post = build_post(["one", "two"])
    form = ActionView::Helpers::FormBuilder.new(:post, post, vc_test_controller.view_context, {})
    result = render_inline(LightningUiKit::TextareaComponent.new(name: :tags, form: form, value: post.tags.join("\n")))

    assert_equal "one\ntwo", result.at_css("textarea[name='post[tags]']").text
  end

  def test_falls_back_to_the_form_builder_attribute_without_a_value
    post = build_post("Attribute text")
    form = ActionView::Helpers::FormBuilder.new(:post, post, vc_test_controller.view_context, {})
    result = render_inline(LightningUiKit::TextareaComponent.new(name: :tags, form: form))

    assert_equal "Attribute text", result.at_css("textarea[name='post[tags]']").text
  end

  def test_renders_with_rows
    result = render_inline(LightningUiKit::TextareaComponent.new(name: "notes", rows: 5))

    assert_includes result.to_html, "rows=\"5\""
  end

  def test_renders_with_error
    result = render_inline(LightningUiKit::TextareaComponent.new(name: "comment", error: "Required"))

    assert_includes result.to_html, "Required"
  end

  def test_renders_with_description
    result = render_inline(LightningUiKit::TextareaComponent.new(name: "message", description: "Max 500 chars"))

    assert_includes result.to_html, "Max 500 chars"
  end

  def test_renders_default_label_from_name
    result = render_inline(LightningUiKit::TextareaComponent.new(name: "user_bio"))

    assert_includes result.to_html, "User bio"
  end

  def test_renders_custom_label_over_default
    result = render_inline(LightningUiKit::TextareaComponent.new(name: "user_bio", label: "Your Bio"))

    assert_includes result.to_html, "Your Bio"
    refute_includes result.to_html, "User bio"
  end

  def test_does_not_render_label_when_false
    result = render_inline(LightningUiKit::TextareaComponent.new(name: "user_bio", label: false))

    refute_includes result.to_html, "User bio"
  end

  private

  def build_post(tags)
    Struct.new(:tags) {
      include ActiveModel::Validations

      def self.name = "Post"
    }.new(tags)
  end
end
