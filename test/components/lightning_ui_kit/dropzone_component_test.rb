require "test_helper"

class LightningUiKit::DropzoneComponentTest < ViewComponent::TestCase
  def test_renders_with_name
    result = render_inline(LightningUiKit::DropzoneComponent.new(name: "files"))

    assert_includes result.to_html, "files"
  end

  def test_renders_with_label
    result = render_inline(LightningUiKit::DropzoneComponent.new(name: "upload", label: "Upload files"))

    assert_includes result.to_html, "Upload files"
  end

  def test_renders_dropzone_controller
    result = render_inline(LightningUiKit::DropzoneComponent.new(name: "docs"))

    assert_includes result.to_html, "lui-dropzone"
  end

  def test_renders_with_multiple
    result = render_inline(LightningUiKit::DropzoneComponent.new(name: "images", multiple: true))

    assert_includes result.to_html, "multiple"
  end

  def test_renders_default_label_from_name
    result = render_inline(LightningUiKit::DropzoneComponent.new(name: "attachment_files"))

    assert_includes result.to_html, "Attachment files"
  end

  def test_renders_custom_label_over_default
    result = render_inline(LightningUiKit::DropzoneComponent.new(name: "attachment_files", label: "Drop Files Here"))

    assert_includes result.to_html, "Drop Files Here"
    refute_includes result.to_html, "Attachment files"
  end

  def test_does_not_render_label_when_false
    result = render_inline(LightningUiKit::DropzoneComponent.new(name: "attachment_files", label: false))

    refute_includes result.to_html, "Attachment files"
  end

  def test_passes_localized_status_texts_to_controller
    result = render_inline(LightningUiKit::DropzoneComponent.new(name: "docs"))
    root = result.at_css('[data-controller="lui-dropzone"]')

    assert_equal "Uploading…", root["data-lui-dropzone-uploading-text-value"]
    assert_equal "Uploaded", root["data-lui-dropzone-uploaded-text-value"]
    assert_equal "Upload failed. Remove the file and try again.", root["data-lui-dropzone-upload-failed-text-value"]
  end

  def test_file_template_uses_accessible_markup
    result = render_inline(LightningUiKit::DropzoneComponent.new(name: "docs"))
    template = Nokogiri::HTML::DocumentFragment.parse(result.at_css("template").inner_html)

    remove = template.at_css('button[data-action="click->lui-dropzone#removeFile"]')
    assert remove
    assert_equal "button", remove["type"]
    assert_equal "Remove file", remove["aria-label"]
    assert_includes remove["class"], LightningUiKit::BaseComponent::FOCUS_RING

    assert_equal "p", template.at_css('[data-lui-dropzone-target="filename"]').name
    status = template.at_css('[data-lui-dropzone-target="status"]')
    assert_equal "p", status.name
    assert_equal "polite", status["aria-live"]
    assert_equal "0", template.at_css('[role="progressbar"]')["aria-valuenow"]
    refute template.at_css("h4, h5")
  end

  def test_icons_use_neutral_colors
    result = render_inline(LightningUiKit::DropzoneComponent.new(name: "docs"))

    refute_includes result.to_html, "lui:text-focus"
    refute_includes result.to_html, "lui:hover:text-focus"
    refute_includes result.to_html, "lui:bg-interactive"
  end

  def test_drop_area_is_keyboard_operable
    result = render_inline(LightningUiKit::DropzoneComponent.new(name: "files"))
    zone = result.at_css("[role=button][tabindex='0']")

    assert zone
    assert_includes zone["data-action"], "keydown.enter->lui-dropzone#selectFiles"
    assert_includes zone["data-action"], "keydown.space->lui-dropzone#selectFiles"
    assert_includes zone["class"], "lui:focus-visible:outline-2"
  end
end
