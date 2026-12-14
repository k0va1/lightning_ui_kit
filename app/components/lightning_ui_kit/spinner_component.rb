class LightningUiKit::SpinnerComponent < LightningUiKit::BaseComponent
  def initialize(label: "Loading…")
    @label = label
  end
end
