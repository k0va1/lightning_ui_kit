class LightningUiKit::NavigationMenu::ItemComponent < LightningUiKit::BaseComponent
  attr_reader :title, :href

  def initialize(title:, href: nil, **options)
    @title = title
    @href = href
    @options = options
  end

  def content_id
    @content_id ||= "lui-navigation-menu-content-#{object_id}"
  end

  def link?
    @href.present?
  end
end
