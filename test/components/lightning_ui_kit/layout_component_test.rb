require "test_helper"

class LightningUiKit::LayoutComponentTest < ViewComponent::TestCase
  def test_renders_content_in_main
    result = render_inline(LightningUiKit::LayoutComponent.new) { "Page body" }

    assert_includes result.at_css("main").text, "Page body"
  end

  def test_mobile_sidebar_is_a_native_dialog
    result = render_inline(LightningUiKit::LayoutComponent.new) { "Body" }
    dialog = result.at_css('dialog[data-lui-layout-target="dialog"]')

    assert dialog
    assert_equal "Navigation", dialog["aria-label"]
    assert result.at_css('dialog [data-action="click->lui-layout#closeSidebar"]'), "backdrop closes the drawer"
    assert_includes result.to_html, "lui:w-[min(20rem,85vw)]"
  end

  def test_open_and_close_buttons_are_wired_for_focus_management
    result = render_inline(LightningUiKit::LayoutComponent.new) { "Body" }
    open_button = result.at_css('button[data-lui-layout-target="openButton"]')
    close_button = result.at_css('dialog button[data-lui-layout-target="closeButton"]')

    assert_equal "Open navigation", open_button["aria-label"]
    assert_equal "dialog", open_button["aria-haspopup"]
    assert_equal "Close navigation", close_button["aria-label"]
    assert_includes close_button["class"], "lui:focus-visible:outline-focus"
  end

  def test_default_sidebar_width_and_matching_main_padding
    result = render_inline(LightningUiKit::LayoutComponent.new) { "Body" }

    assert_includes result.to_html, "lui:lg:w-64"
    assert_includes result.at_css("main")["class"], "lui:lg:ps-64"
  end

  def test_main_padding_follows_sidebar_width
    result = render_inline(LightningUiKit::LayoutComponent.new(sidebar_width: "w-72")) { "Body" }

    assert_includes result.to_html, "lui:lg:w-72"
    assert_includes result.at_css("main")["class"], "lui:lg:ps-72"
    refute_includes result.at_css("main")["class"], "lui:lg:ps-64"
  end

  def test_unknown_sidebar_width_falls_back_to_default
    result = render_inline(LightningUiKit::LayoutComponent.new(sidebar_width: "w-[13rem]")) { "Body" }

    assert_includes result.to_html, "lui:lg:w-64"
    assert_includes result.at_css("main")["class"], "lui:lg:ps-64"
  end
end
