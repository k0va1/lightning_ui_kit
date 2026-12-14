class CommandComponentPreview < Lookbook::Preview
  def default
    render LightningUiKit::CommandComponent.new(class: "lui:max-w-md") do |command|
      command.with_item(value: "calendar") { "📅 Calendar" }
      command.with_item(value: "search") { "🔍 Search Emoji" }
      command.with_item(value: "calculator") { "🧮 Calculator" }
      command.with_item(value: "profile") { "👤 Profile" }
      command.with_item(value: "settings") { "⚙️ Settings" }
    end
  end

  # @label Custom label and empty text
  # @note `label:` names the search input for screen readers (default "Search commands"); `empty_text:` defaults to "No results".
  def custom_label
    render LightningUiKit::CommandComponent.new(
      label: "Search actions",
      placeholder: "Search actions...",
      empty_text: "No matching actions",
      class: "lui:max-w-md"
    ) do |command|
      command.with_item(value: "new") { "New file" }
      command.with_item(value: "open") { "Open file" }
      command.with_item(value: "save") { "Save" }
    end
  end
end
