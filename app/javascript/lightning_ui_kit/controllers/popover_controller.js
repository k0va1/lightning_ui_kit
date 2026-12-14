import { Controller } from "@hotwired/stimulus"
import { computePosition, autoUpdate, offset, flip, shift, size } from "@floating-ui/dom"

const FOCUSABLE_SELECTOR = "a[href], button:not([disabled]), input:not([disabled]):not([type='hidden']), select:not([disabled]), textarea:not([disabled]), [tabindex]:not([tabindex='-1'])"

export default class extends Controller {
  static targets = ["trigger", "content"]
  static values = {
    position: { type: String, default: "bottom" },
    offset: { type: Number, default: 8 }
  }

  connect() {
    this.cleanup = null

    // ARIA lives on the focusable control inside the trigger slot (e.g. a <button>).
    this.triggerElement = this.triggerTarget.querySelector(FOCUSABLE_SELECTOR) || this.triggerTarget
    this.triggerElement.setAttribute("aria-haspopup", "dialog")
    this.triggerElement.setAttribute("aria-expanded", "false")
    if (this.contentTarget.id) this.triggerElement.setAttribute("aria-controls", this.contentTarget.id)
  }

  disconnect() {
    this.stopAutoUpdate()
  }

  toggle(event) {
    event.stopPropagation()
    this.isOpen ? this.close() : this.open()
  }

  open() {
    if (this.isOpen) return

    this.contentTarget.classList.remove("lui:hidden")
    this.element.setAttribute("data-state", "open")
    this.triggerElement?.setAttribute("aria-expanded", "true")

    this.cleanup = autoUpdate(this.triggerTarget, this.contentTarget, () => this.reposition())
  }

  close() {
    if (!this.hasContentTarget) return

    this.contentTarget.classList.add("lui:hidden")
    this.element.setAttribute("data-state", "closed")
    this.triggerElement?.setAttribute("aria-expanded", "false")
    this.stopAutoUpdate()
  }

  hide() {
    this.close()
  }

  closeOnEscape() {
    if (!this.isOpen) return
    this.close()
    this.triggerElement?.focus()
  }

  hideOnClickOutside(event) {
    if (this.isOpen && !this.element.contains(event.target)) {
      this.close()
    }
  }

  reposition() {
    computePosition(this.triggerTarget, this.contentTarget, {
      strategy: "absolute",
      placement: this.positionValue,
      middleware: [
        offset(this.offsetValue),
        flip(),
        shift({ padding: 8 }),
        // Cap the panel to the viewport so tall/wide content scrolls instead of running off-screen.
        size({
          padding: 8,
          apply({ availableWidth, availableHeight, elements }) {
            Object.assign(elements.floating.style, {
              maxWidth: `${Math.max(0, availableWidth)}px`,
              maxHeight: `${Math.max(0, availableHeight)}px`
            })
          }
        })
      ]
    }).then(({ x, y }) => {
      Object.assign(this.contentTarget.style, {
        position: "absolute",
        left: `${x}px`,
        top: `${y}px`
      })
    })
  }

  stopAutoUpdate() {
    if (this.cleanup) {
      this.cleanup()
      this.cleanup = null
    }
  }

  get isOpen() {
    return this.hasContentTarget && !this.contentTarget.classList.contains("lui:hidden")
  }
}
