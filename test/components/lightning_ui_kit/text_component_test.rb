require "test_helper"

class LightningUiKit::TextComponentTest < ViewComponent::TestCase
  def test_renders_with_content
    result = render_inline(LightningUiKit::TextComponent.new) { "Hello world" }

    assert_includes result.to_html, "Hello world"
  end

  def test_default_size_renders_body_text_size
    result = render_inline(LightningUiKit::TextComponent.new) { "Text" }
    classes = result.at_css("p")["class"].split

    assert_includes classes, "lui:text-base"
    refute_includes classes, "lui:text-md"
  end

  def test_each_size_renders_its_class
    {xs: "lui:text-xs", sm: "lui:text-sm", md: "lui:text-base", lg: "lui:text-lg", xl: "lui:text-xl"}.each do |size, css_class|
      result = render_inline(LightningUiKit::TextComponent.new(size: size)) { "Text" }

      assert_includes result.at_css("p")["class"].split, css_class, "size: #{size.inspect}"
    end
  end

  def test_accepts_string_size
    result = render_inline(LightningUiKit::TextComponent.new(size: "lg")) { "Text" }

    assert_includes result.at_css("p")["class"].split, "lui:text-lg"
  end

  def test_unknown_size_falls_back_to_default
    result = render_inline(LightningUiKit::TextComponent.new(size: :huge)) { "Text" }
    classes = result.at_css("p")["class"].split

    assert_includes classes, "lui:text-base"
    refute_includes classes, "lui:text-huge"
  end

  def test_custom_class_overrides_size
    result = render_inline(LightningUiKit::TextComponent.new(size: :sm, class: "lui:text-2xl")) { "Text" }
    classes = result.at_css("p")["class"].split

    assert_includes classes, "lui:text-2xl"
    refute_includes classes, "lui:text-sm"
  end

  def test_every_size_class_exists_in_the_built_css
    css = File.read(File.expand_path("../../../app/assets/vendor/lightning_ui_kit.css", __dir__))

    LightningUiKit::TextComponent::SIZES.each_value do |css_class|
      selector = "." + css_class.sub(":", "\\:")
      assert_includes css, selector, "#{css_class} is missing from the built CSS"
    end
  end

  def test_renders_text_color
    result = render_inline(LightningUiKit::TextComponent.new) { "Styled" }

    assert_includes result.to_html, "lui:text-foreground-secondary"
  end
end
