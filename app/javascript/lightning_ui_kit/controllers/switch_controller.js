import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["field"];

  toggle(event) {
    event.preventDefault();

    const button = event.currentTarget;
    if (button.disabled || button.dataset.disabled !== undefined) return;

    const checked = button.dataset.checked === undefined;
    if (checked) {
      button.dataset.checked = "true";
    } else {
      delete button.dataset.checked;
    }
    button.setAttribute("aria-checked", checked ? "true" : "false");
    this.fieldTarget.value = checked;
    this.dispatch("change", { detail: { checked } });
  }
}
