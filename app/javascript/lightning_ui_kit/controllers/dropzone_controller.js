import { Controller } from "@hotwired/stimulus"
import { DirectUpload } from "@rails/activestorage"

class Upload {
  constructor(file, controller) {
    this.controller = controller
    this.file = file;
    this.directUpload = new DirectUpload(file, this.controller.inputTarget.dataset.directUploadUrl, this);
  }

  process() {
    this.insertUpload();

    this.directUpload.create((error, blob) => {
      if (error) {
        console.error(`[lui-dropzone] Upload of "${this.file.name}" failed:`, error)
        const fileContainer = this.controller.filesTarget.querySelector(`#upload_${this.directUpload.id}`)
        if (!fileContainer) return
        this.setStatus(fileContainer, this.controller.uploadFailedTextValue)
        fileContainer.querySelector("[data-lui-dropzone-target='status']").classList.add("lui:text-destructive-text")
      } else {
        const hiddenField = document.createElement('input')
        hiddenField.setAttribute("type", "hidden");
        hiddenField.setAttribute("value", blob.signed_id);
        hiddenField.name = this.controller.inputTarget.name;
        this.controller.filesTarget
          .querySelector(`#upload_${this.directUpload.id}`)
          .appendChild(hiddenField);
        this.controller.inputTarget.value = "";
      }
    });
  }

  insertUpload() {
    const template = this.controller.templateTarget.content.cloneNode(true)
    template.querySelector('#\\#NEW_FILE').id = `upload_${this.directUpload.id}`
    template.querySelector("[data-lui-dropzone-target='filename']").textContent = this.file.name
    template.querySelector("[data-lui-dropzone-target='progressbar']").setAttribute("aria-label", this.file.name)

    this.controller.filesTarget.appendChild(template)
    // Set the status after insertion so the live region announces it.
    const fileContainer = this.controller.filesTarget.querySelector(`#upload_${this.directUpload.id}`)
    this.setStatus(fileContainer, this.controller.uploadingTextValue)
  }

  // Only write changed text: re-writing the same string makes some screen
  // readers repeat it on every progress event.
  setStatus(fileContainer, text) {
    const status = fileContainer.querySelector("[data-lui-dropzone-target='status']")
    if (status.textContent !== text) status.textContent = text
  }

  directUploadWillStoreFileWithXHR(request) {
    request.upload.addEventListener("progress", (event) => this.updateProgress(event));
  }

  updateProgress(event) {
    const progress = ((event.loaded / event.total) * 100).toFixed(0)
    const status = progress == 100 ? this.controller.uploadedTextValue : this.controller.uploadingTextValue

    const fileContainer = this.controller.filesTarget.querySelector(`#upload_${this.directUpload.id}`)
    if (!fileContainer) return
    this.setStatus(fileContainer, status)
    const progressbar = fileContainer.querySelector("[data-lui-dropzone-target='progressbar']")
    progressbar.style.width = `${progress}%`
    progressbar.setAttribute("aria-valuenow", progress)
    fileContainer.querySelector("[data-lui-dropzone-target='percentage-progress']").textContent = `${progress}%`
  }
}

export default class extends Controller {
  static targets = ["input", "template", "files"]
  static values = {
    uploadingText: { type: String, default: "Uploading…" },
    uploadedText: { type: String, default: "Uploaded" },
    uploadFailedText: { type: String, default: "Upload failed. Remove the file and try again." }
  }

  selectFiles(event) {
    // Keyboard activation (Enter/Space) must not scroll the page
    if (event?.type === "keydown") event.preventDefault()
    this.inputTarget.click()
  }

  uploadFiles(event) {
    event.preventDefault();
    const files = event.dataTransfer ? event.dataTransfer.files : event.target.files;
    [...files].forEach(f => new Upload(f, this).process())
  }

  activate(event) {
    event.preventDefault()
  }

  removeFile(event) {
    event.preventDefault()
    const container = event.currentTarget.closest("[data-lui-dropzone-target='file']")
    container?.remove()
  }
}
