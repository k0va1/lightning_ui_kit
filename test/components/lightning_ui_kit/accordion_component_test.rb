require "test_helper"

class LightningUiKit::AccordionComponentTest < ViewComponent::TestCase
  def test_renders_accordion
    result = render_inline(LightningUiKit::AccordionComponent.new) do |accordion|
      accordion.with_item(title: "Section 1") { "Content 1" }
      accordion.with_item(title: "Section 2") { "Content 2" }
    end

    assert_includes result.to_html, "lui-accordion"
    assert_includes result.to_html, "Section 1"
    assert_includes result.to_html, "Section 2"
  end

  def test_renders_item_content
    result = render_inline(LightningUiKit::AccordionComponent.new) do |accordion|
      accordion.with_item(title: "Title") { "Item content" }
    end

    assert_includes result.to_html, "Item content"
  end

  def test_renders_with_open_first_value
    result = render_inline(LightningUiKit::AccordionComponent.new(open_first: false)) do |accordion|
      accordion.with_item(title: "Section") { "Content" }
    end

    assert_includes result.to_html, 'data-lui-accordion-open-first-value="false"'
  end

  def test_renders_accordion_targets
    result = render_inline(LightningUiKit::AccordionComponent.new) do |accordion|
      accordion.with_item(title: "Section") { "Content" }
    end

    assert_includes result.to_html, 'data-lui-accordion-target="item"'
    assert_includes result.to_html, 'data-lui-accordion-target="content"'
    assert_includes result.to_html, 'data-lui-accordion-target="arrow"'
  end

  def test_first_item_rendered_open_on_server
    result = render_inline(LightningUiKit::AccordionComponent.new) do |accordion|
      accordion.with_item(title: "One") { "Content 1" }
      accordion.with_item(title: "Two") { "Content 2" }
    end
    triggers = result.css('[data-lui-accordion-target="trigger"]')
    contents = result.css('[data-lui-accordion-target="content"]')

    assert_equal %w[true false], triggers.map { |t| t["aria-expanded"] }
    assert_nil contents[0]["inert"]
    assert contents[1].key?("inert")
    assert_includes contents[0]["class"], "lui:grid-rows-[1fr]"
    assert_includes contents[1]["class"], "lui:grid-rows-[0fr]"
  end

  def test_all_closed_when_open_first_is_false
    result = render_inline(LightningUiKit::AccordionComponent.new(open_first: false)) do |accordion|
      accordion.with_item(title: "One") { "Content 1" }
    end

    assert_equal "false", result.at_css("button")["aria-expanded"]
    assert result.at_css('[data-lui-accordion-target="content"]').key?("inert")
  end

  def test_trigger_controls_content
    result = render_inline(LightningUiKit::AccordionComponent.new) do |accordion|
      accordion.with_item(title: "One") { "Content 1" }
    end
    button = result.at_css("button")
    content = result.at_css('[data-lui-accordion-target="content"]')

    assert_equal content["id"], button["aria-controls"]
    assert_equal button["id"], content["aria-labelledby"]
    assert_includes button["class"], "lui:focus-visible:outline-focus"
  end
end
