import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "icon", "successIcon", "showIcon", "hideIcon", "toggle", "status"]
  static values = {
    duration: { type: Number, default: 2000 },
    copiedText: { type: String, default: "Copied" },
    copyFailedText: { type: String, default: "Couldn't copy. Select the text and copy it manually." },
    showLabel: { type: String, default: "Show value" },
    hideLabel: { type: String, default: "Hide value" }
  }

  connect() {
    if (this.hasInputTarget) {
      this.inputTarget.readOnly = true
      this.#restoreValue()
    }
  }

  copy(e) {
    e.preventDefault()
    if (!this.hasInputTarget) {
      return
    }

    const text = this.inputTarget.innerHTML || this.inputTarget.value
    // navigator.clipboard is undefined outside secure contexts; route that
    // through the same failure path as a rejected write.
    Promise.resolve()
      .then(() => navigator.clipboard.writeText(text))
      .then(() => this.#showSuccess())
      .catch((error) => {
        console.error("[lui-clipboard] Copy failed:", error)
        this.#announce(this.copyFailedTextValue)
      })
  }

  toggle(e) {
    e.preventDefault()
    if (!this.hasInputTarget) {
      return
    }

    const isPassword = this.inputTarget.type === "password"
    this.inputTarget.type = isPassword ? "text" : "password"

    if (this.hasShowIconTarget && this.hasHideIconTarget) {
      this.showIconTarget.classList.toggle("lui:hidden", isPassword)
      this.hideIconTarget.classList.toggle("lui:hidden", !isPassword)
    }

    if (this.hasToggleTarget) {
      this.toggleTarget.setAttribute("aria-label", isPassword ? this.hideLabelValue : this.showLabelValue)
    }
  }

  #restoreValue() {
    const value = this.inputTarget.getAttribute("value")

    if (value && this.inputTarget.value === "") {
      this.inputTarget.value = value
    }
  }

  #showSuccess() {
    this.#announce(this.copiedTextValue)

    if (!this.hasIconTarget || !this.hasSuccessIconTarget) {
      return
    }

    this.iconTarget.classList.add("lui:hidden")
    this.successIconTarget.classList.remove("lui:hidden")

    clearTimeout(this.resetTimeout)
    this.resetTimeout = setTimeout(() => {
      this.iconTarget.classList.remove("lui:hidden")
      this.successIconTarget.classList.add("lui:hidden")
    }, this.durationValue)
  }

  // Clear first so repeating the same message is announced again.
  #announce(message) {
    if (!this.hasStatusTarget) return

    this.statusTarget.textContent = ""
    clearTimeout(this.announceTimeout)
    this.announceTimeout = setTimeout(() => {
      this.statusTarget.textContent = message
    }, 50)
  }

  disconnect() {
    clearTimeout(this.resetTimeout)
    clearTimeout(this.announceTimeout)
  }
}
