require "test_helper"

class LightningUiKit::SwitchComponentTest < ViewComponent::TestCase
  def test_renders_with_name
    result = render_inline(LightningUiKit::SwitchComponent.new(name: "notifications"))

    assert_includes result.to_html, "notifications"
  end

  def test_renders_with_label
    result = render_inline(LightningUiKit::SwitchComponent.new(name: "dark_mode", label: "Dark mode"))

    assert_includes result.to_html, "Dark mode"
  end

  def test_renders_enabled_state
    result = render_inline(LightningUiKit::SwitchComponent.new(name: "active", enabled: true))

    assert_includes result.to_html, "checked"
  end

  def test_renders_disabled_state
    result = render_inline(LightningUiKit::SwitchComponent.new(name: "feature", disabled: true))

    assert_includes result.to_html, "disabled"
  end

  def test_renders_switch_controller
    result = render_inline(LightningUiKit::SwitchComponent.new(name: "toggle"))

    assert_includes result.to_html, "lui-switch"
  end

  def test_renders_default_label_from_name
    result = render_inline(LightningUiKit::SwitchComponent.new(name: "email_notifications"))

    assert_includes result.to_html, "Email notifications"
  end

  def test_renders_custom_label_over_default
    result = render_inline(LightningUiKit::SwitchComponent.new(name: "email_notifications", label: "Notify me"))

    assert_includes result.to_html, "Notify me"
    refute_includes result.to_html, "Email notifications"
  end

  def test_does_not_render_label_when_false
    result = render_inline(LightningUiKit::SwitchComponent.new(name: "email_notifications", label: false))

    refute_includes result.to_html, "Email notifications"
  end

  def test_renders_aria_checked_and_switch_role
    result = render_inline(LightningUiKit::SwitchComponent.new(name: "active", enabled: true))

    button = result.at_css("button[role=switch]")
    assert_equal "true", button["aria-checked"]
  end

  def test_unchecked_aria_checked_is_false
    result = render_inline(LightningUiKit::SwitchComponent.new(name: "active"))

    assert_equal "false", result.at_css("button[role=switch]")["aria-checked"]
  end

  def test_disabled_renders_native_disabled_attribute
    result = render_inline(LightningUiKit::SwitchComponent.new(name: "feature", disabled: true))

    assert result.at_css("button[role=switch][disabled]")
  end

  def test_focus_visible_styles_and_track_token
    result = render_inline(LightningUiKit::SwitchComponent.new(name: "feature"))
    classes = result.at_css("button[role=switch]")["class"]

    assert_includes classes, "lui:focus-visible:outline-2"
    assert_includes classes, "lui:bg-switch-track"
    refute_includes classes, "data-focus"
    refute_includes result.to_html, "--lui-color-black"
  end

  def test_renders_touch_target_expander
    result = render_inline(LightningUiKit::SwitchComponent.new(name: "feature"))

    assert result.at_css("button[role=switch] span.lui\\:pointer-fine\\:hidden[aria-hidden=true]")
  end

  def test_description_is_linked_via_aria_describedby
    result = render_inline(LightningUiKit::SwitchComponent.new(name: "feature", description: "Desc"))

    assert_equal "feature_description", result.at_css("button[role=switch]")["aria-describedby"]
    assert result.at_css("p#feature_description")
  end
end
