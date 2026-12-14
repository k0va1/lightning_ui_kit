require "test_helper"

class LightningUiKit::CarouselComponentTest < ViewComponent::TestCase
  def test_renders_slides
    result = render_inline(LightningUiKit::CarouselComponent.new) do |carousel|
      carousel.with_slide { "Slide 1" }
      carousel.with_slide { "Slide 2" }
    end

    assert_includes result.to_html, "Slide 1"
    assert_includes result.to_html, "Slide 2"
    assert_equal 2, result.css('[data-lui-carousel-target="slide"]').size
  end

  def test_wires_controller_and_arrows
    result = render_inline(LightningUiKit::CarouselComponent.new) do |carousel|
      carousel.with_slide { "x" }
    end

    assert_includes result.to_html, 'data-controller="lui-carousel"'
    assert_includes data_actions(result), "click->lui-carousel#prev"
    assert_includes data_actions(result), "click->lui-carousel#next"
  end

  def test_loop_value
    result = render_inline(LightningUiKit::CarouselComponent.new(loop: true)) do |carousel|
      carousel.with_slide { "x" }
    end

    assert_includes result.to_html, 'data-lui-carousel-loop-value="true"'
  end

  def test_arrows_and_dots_can_be_hidden
    result = render_inline(LightningUiKit::CarouselComponent.new(show_arrows: false, show_dots: false)) do |carousel|
      carousel.with_slide { "x" }
    end

    refute_includes data_actions(result), "click->lui-carousel#next"
    refute_includes result.to_html, 'data-lui-carousel-target="dots"'
  end

  def test_slides_are_labelled_groups
    result = render_inline(LightningUiKit::CarouselComponent.new) do |carousel|
      carousel.with_slide { "a" }
      carousel.with_slide { "b" }
    end

    slides = result.css('[data-lui-carousel-target="slide"]')
    assert_equal %w[group group], slides.map { |slide| slide["role"] }
    assert_equal ["1 of 2", "2 of 2"], slides.map { |slide| slide["aria-label"] }
  end

  def test_arrows_are_named_and_focusable
    result = render_inline(LightningUiKit::CarouselComponent.new) do |carousel|
      carousel.with_slide { "x" }
    end

    prev_button = result.at_css('[data-lui-carousel-target="prev"]')
    next_button = result.at_css('[data-lui-carousel-target="next"]')
    assert_equal "Previous slide", prev_button["aria-label"]
    assert_equal "Next slide", next_button["aria-label"]
    [prev_button, next_button].each do |button|
      assert_includes button["class"], LightningUiKit::BaseComponent::FOCUS_RING
      assert_includes button["class"], "lui:disabled:opacity-50"
      refute_includes button["class"], "lui:disabled:opacity-40"
    end
  end
end
