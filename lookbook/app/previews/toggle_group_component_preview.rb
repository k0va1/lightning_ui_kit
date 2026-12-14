class ToggleGroupComponentPreview < Lookbook::Preview
  def default
    render LightningUiKit::ToggleGroupComponent.new(value: "center") do |group|
      group.with_item(value: "left") { "Left" }
      group.with_item(value: "center") { "Center" }
      group.with_item(value: "right") { "Right" }
    end
  end

  def multiple
    render LightningUiKit::ToggleGroupComponent.new(type: :multiple, variant: :outline, value: ["bold", "italic"], aria: {label: "Text formatting"}) do |group|
      group.with_item(value: "bold", aria: {label: "Bold"}, title: "Bold") { "B" }
      group.with_item(value: "italic", aria: {label: "Italic"}, title: "Italic") { "I" }
      group.with_item(value: "underline", aria: {label: "Underline"}, title: "Underline") { "U" }
    end
  end
end
