require "test_helper"

class LightningUiKit::PaginationComponentTest < ViewComponent::TestCase
  def test_renders_pagination
    result = render_inline(LightningUiKit::PaginationComponent.new(current_page: 1, total_pages: 5, path: "/items"))

    assert result.at_css('nav[aria-label="Pagination"]')
  end

  def test_renders_page_links
    result = render_inline(LightningUiKit::PaginationComponent.new(current_page: 3, total_pages: 5, path: "/items"))

    assert_includes result.to_html, "/items?page=1"
    assert_includes result.to_html, "/items?page=5"
  end

  def test_renders_current_page_as_active
    result = render_inline(LightningUiKit::PaginationComponent.new(current_page: 2, total_pages: 5, path: "/items"))

    current = result.at_css('a[aria-current="page"]')
    assert_equal "2", current.text.strip
    assert_equal 1, result.css("[aria-current]").size
    assert_includes current["class"], "lui:aria-[current=page]:bg-surface-invert"
  end

  def test_renders_with_custom_page_param
    result = render_inline(LightningUiKit::PaginationComponent.new(current_page: 1, total_pages: 3, path: "/list", page_param: "p"))

    assert_includes result.to_html, "?p="
  end

  def test_pages_with_gaps_for_many_pages
    component = LightningUiKit::PaginationComponent.new(current_page: 5, total_pages: 10, path: "/items")
    pages = component.pages_with_gaps

    assert_includes pages, :gap
    assert_includes pages, 1
    assert_includes pages, 10
    assert_includes pages, 5
  end

  def test_custom_nav_label
    result = render_inline(LightningUiKit::PaginationComponent.new(current_page: 1, total_pages: 3, path: "/items", label: "Results pages"))

    assert result.at_css('nav[aria-label="Results pages"]')
  end

  def test_page_links_have_aria_labels_and_focus_ring
    result = render_inline(LightningUiKit::PaginationComponent.new(current_page: 1, total_pages: 3, path: "/items"))
    link = result.at_css('a[href="/items?page=3"]')

    assert_equal "Page 3", link["aria-label"]
    assert_includes link["class"], "lui:focus-visible:outline-2"
  end

  def test_arrow_links_have_labels
    result = render_inline(LightningUiKit::PaginationComponent.new(current_page: 2, total_pages: 3, path: "/items", with_arrows: true))

    assert_equal "/items?page=1", result.at_css('a[aria-label="Previous page"]')["href"]
    assert_equal "/items?page=3", result.at_css('a[aria-label="Next page"]')["href"]
  end

  def test_custom_arrow_labels
    result = render_inline(LightningUiKit::PaginationComponent.new(current_page: 2, total_pages: 3, path: "/items", with_arrows: true, previous_label: "Précédent", next_label: "Suivant"))

    assert result.at_css('a[aria-label="Précédent"]')
    assert result.at_css('a[aria-label="Suivant"]')
  end

  def test_disabled_arrows_are_not_links
    result = render_inline(LightningUiKit::PaginationComponent.new(current_page: 1, total_pages: 1, path: "/items", with_arrows: true))

    refute_includes result.to_html, "page=0"
    refute_includes result.to_html, "page=2"
    assert result.at_css('span[aria-disabled="true"][aria-label="Previous page"]')
    assert result.at_css('span[aria-disabled="true"][aria-label="Next page"]')
    assert_nil result.at_css('a[aria-label="Previous page"]')
  end
end
