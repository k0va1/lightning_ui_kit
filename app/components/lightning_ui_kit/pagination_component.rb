class LightningUiKit::PaginationComponent < LightningUiKit::BaseComponent
  def initialize(current_page:, total_pages:, path:, page_param: "page", params: {}, with_arrows: false, label: "Pagination", previous_label: "Previous page", next_label: "Next page", **options)
    @current_page = current_page
    @total_pages = total_pages
    @with_arrows = with_arrows
    @path = path
    @page_param = page_param
    @params = params
    @label = label
    @previous_label = previous_label
    @next_label = next_label
    @options = options
  end

  def classes
    merge_classes(["lui:flex lui:flex-wrap lui:items-center lui:gap-2", @options[:class]].compact.join(" "))
  end

  def current_page?(page)
    @current_page == page
  end

  def first_page?
    @current_page <= 1
  end

  def last_page?
    @current_page >= @total_pages
  end

  def page_label(page)
    "Page #{page}"
  end

  def link_classes
    "lui:min-w-10 lui:h-10 lui:sm:min-w-9 lui:sm:h-9 lui:flex lui:items-center lui:justify-center lui:rounded-lg lui:border lui:text-base/6 lui:font-semibold lui:sm:text-sm/6 \
     lui:focus:outline-hidden #{FOCUS_RING} lui:border-transparent lui:text-foreground lui:hover:bg-surface-hover \
     lui:aria-[current=page]:bg-surface-invert lui:aria-[current=page]:text-foreground-invert lui:aria-[current=page]:hover:bg-surface-invert"
  end

  def arrow_link_classes
    "lui:min-w-[2.25rem] lui:aspect-square lui:flex lui:items-center lui:justify-center lui:rounded-lg lui:border \
     lui:focus:outline-hidden #{FOCUS_RING} lui:border-transparent lui:text-foreground lui:hover:bg-surface-hover \
     lui:aria-disabled:opacity-50 lui:aria-disabled:cursor-not-allowed lui:aria-disabled:hover:bg-transparent"
  end

  def pages_with_gaps
    return (1..@total_pages).to_a if @total_pages <= 7

    (1..@total_pages).to_a.each_with_object([]) do |page, pages|
      if page == 1 || page == @total_pages || page == @current_page || (page - @current_page).abs <= 2
        pages << page
      elsif pages.last != :gap
        pages << :gap
      end
    end
  end

  def url(page)
    query = @params.merge(@page_param => page).to_query
    "#{@path}?#{query}"
  end
end
