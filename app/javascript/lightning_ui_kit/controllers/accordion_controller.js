import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["content", "item"];
  static values = {
    // The first item is rendered open on the server; kept for compatibility.
    openFirst: { type: Boolean, default: true }
  };

  toggle(e) {
    e.preventDefault();

    this.itemTargets.forEach(item => {
      if (item.contains(e.target)) {
        if (this.isOpen(item)) {
          this.closeItem(item);
        } else {
          this.openItem(item);
        }
      } else {
        this.closeItem(item);
      }
    });
  }

  openItem(item) {
    const content = this.contentFor(item);
    content.classList.remove("lui:grid-rows-[0fr]", "lui:opacity-0");
    content.classList.add("lui:grid-rows-[1fr]", "lui:opacity-100");
    content.removeAttribute("inert");
    this.triggerFor(item)?.setAttribute("aria-expanded", "true");
    this.arrowFor(item)?.classList.add("lui:rotate-180");
  }

  closeItem(item) {
    const content = this.contentFor(item);
    content.classList.remove("lui:grid-rows-[1fr]", "lui:opacity-100");
    content.classList.add("lui:grid-rows-[0fr]", "lui:opacity-0");
    // Collapsed content stays in the DOM; `inert` keeps its links out of the tab order.
    content.setAttribute("inert", "");
    this.triggerFor(item)?.setAttribute("aria-expanded", "false");
    this.arrowFor(item)?.classList.remove("lui:rotate-180");
  }

  isOpen(item) {
    return this.contentFor(item).classList.contains("lui:grid-rows-[1fr]");
  }

  contentFor(item) {
    return item.querySelector("[data-lui-accordion-target=content]");
  }

  triggerFor(item) {
    return item.querySelector("[data-lui-accordion-target=trigger]");
  }

  arrowFor(item) {
    return item.querySelector("[data-lui-accordion-target=arrow]");
  }
}
