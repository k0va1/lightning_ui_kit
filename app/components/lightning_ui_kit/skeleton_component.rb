class LightningUiKit::SkeletonComponent < LightningUiKit::BaseComponent
  def initialize(with_title: false, lines: 3, label: "Loading…")
    @with_title = with_title
    @lines = lines
    @label = label
  end
end
