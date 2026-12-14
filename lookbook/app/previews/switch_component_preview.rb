class SwitchComponentPreview < Lookbook::Preview
  def default
    render LightningUiKit::SwitchComponent.new(
      name: "enable_notifications",
      value: "true",
      enabled: false,
      label: "Enable notifications",
      description: "Enable notifications for this user"
    )
  end

  def enabled
    render LightningUiKit::SwitchComponent.new(name: "dark_mode", enabled: true, label: "Dark mode")
  end

  def disabled
    render LightningUiKit::SwitchComponent.new(name: "beta_features", enabled: true, disabled: true, label: "Beta features")
  end
end
