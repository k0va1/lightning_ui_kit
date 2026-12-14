class CheckboxComponentPreview < Lookbook::Preview
  def default
    render LightningUiKit::CheckboxComponent.new(name: :enabled, value: true) do
    end
  end

  def with_label
    render LightningUiKit::CheckboxComponent.new(
      name: :enabled,
      label: "Send messages",
      value: true
    )
  end

  def with_description
    render LightningUiKit::CheckboxComponent.new(
      name: :enabled,
      label: "Send messages",
      value: true,
      description: "Check this box to enable the feature"
    )
  end

  def checked
    render LightningUiKit::CheckboxComponent.new(name: :enabled, label: "Send messages", checked: true)
  end

  def indeterminate
    render LightningUiKit::CheckboxComponent.new(name: :select_all, label: "Select all", indeterminate: true)
  end

  def disabled
    render LightningUiKit::CheckboxComponent.new(name: :enabled, label: "Send messages", checked: true, disabled: true)
  end
end
