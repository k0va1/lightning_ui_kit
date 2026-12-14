import { Controller } from "@hotwired/stimulus"

// The checkbox is a native <input type="checkbox">, so toggling, keyboard
// (Space) and form submission work without JavaScript. This controller only
// applies the `indeterminate` state, which has no HTML attribute.
export default class extends Controller {
  static targets = ["input"]
  static values = { indeterminate: Boolean }

  // Runs on connect and whenever data-lui-checkbox-indeterminate-value changes.
  indeterminateValueChanged() {
    if (this.hasInputTarget) this.inputTarget.indeterminate = this.indeterminateValue
  }
}
