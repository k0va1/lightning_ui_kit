import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["trigger", "content"]
  static values = { open: Boolean }

  toggle() {
    this.openValue = !this.openValue
  }

  openValueChanged() {
    if (!this.hasContentTarget) return

    if (this.openValue) {
      this.contentTarget.classList.remove("lui:grid-rows-[0fr]")
      this.contentTarget.classList.add("lui:grid-rows-[1fr]")
      this.contentTarget.removeAttribute("inert")
    } else {
      this.contentTarget.classList.remove("lui:grid-rows-[1fr]")
      this.contentTarget.classList.add("lui:grid-rows-[0fr]")
      // Collapsed content stays in the DOM; `inert` keeps it out of the tab order.
      this.contentTarget.setAttribute("inert", "")
    }

    if (this.hasTriggerTarget) {
      this.triggerTarget.setAttribute("aria-expanded", String(this.openValue))
    }
    this.element.setAttribute("data-state", this.openValue ? "open" : "closed")
  }
}
