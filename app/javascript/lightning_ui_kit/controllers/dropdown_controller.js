import { Controller } from "@hotwired/stimulus"
import { computePosition, autoUpdate, offset, flip, shift } from "@floating-ui/dom"

const ITEM_SELECTOR = '[role="menuitem"]:not([aria-disabled="true"])'
const ACTION_SELECTOR = "a[href], button, input, [role='button']"

// WAI-ARIA menu button: https://www.w3.org/WAI/ARIA/apg/patterns/menu-button/
export default class Dropdown extends Controller {
  static targets = ["trigger", "menu"]
  static values = {
    placement: { type: String, default: "bottom-start" },
    offset: { type: Number, default: 8 }
  }

  connect() {
    this.cleanup = null
  }

  disconnect() {
    this.stopAutoUpdate()
  }

  toggle() {
    this.isOpen ? this.close() : this.open()
  }

  open(focus = "first") {
    if (!this.isOpen) {
      this.menuTarget.classList.remove("lui:hidden")
      this.triggerTarget.setAttribute("aria-expanded", "true")
      this.cleanup = autoUpdate(this.triggerTarget, this.menuTarget, () => this.reposition())
    }
    this.focusItem(focus === "last" ? -1 : 0)
  }

  close({ focusTrigger = false } = {}) {
    if (!this.isOpen) return

    this.menuTarget.classList.add("lui:hidden")
    this.triggerTarget.setAttribute("aria-expanded", "false")
    this.stopAutoUpdate()
    if (focusTrigger) this.triggerTarget.focus({ preventScroll: true })
  }

  // click@window: close when clicking outside.
  hide(event) {
    if (this.isOpen && !this.element.contains(event.target)) this.close()
  }

  // Item activated (mouse click or Enter/Space).
  select() {
    this.close({ focusTrigger: true })
  }

  triggerKeydown(event) {
    switch (event.key) {
      case "ArrowDown":
        event.preventDefault()
        this.open("first")
        break
      case "ArrowUp":
        event.preventDefault()
        this.open("last")
        break
      case "Escape":
        this.close()
        break
    }
  }

  menuKeydown(event) {
    const items = this.items
    const index = items.indexOf(event.target.closest(ITEM_SELECTOR))

    switch (event.key) {
      case "ArrowDown":
        event.preventDefault()
        this.focusItem(index + 1)
        break
      case "ArrowUp":
        event.preventDefault()
        this.focusItem(index < 0 ? -1 : index - 1)
        break
      case "Home":
        event.preventDefault()
        this.focusItem(0)
        break
      case "End":
        event.preventDefault()
        this.focusItem(-1)
        break
      case "Escape":
        event.preventDefault()
        this.close({ focusTrigger: true })
        break
      case "Tab":
        // Move focus back to the trigger first so the browser's default Tab
        // continues from there once the menu is hidden.
        this.triggerTarget.focus({ preventScroll: true })
        this.close()
        break
      case "Enter":
      case " ":
        this.activate(event)
        break
    }
  }

  activate(event) {
    const item = event.target.closest(ITEM_SELECTOR)
    // Let native controls inside an item handle their own keys.
    if (!item || event.target !== item) return

    event.preventDefault()
    const action = item.querySelector(ACTION_SELECTOR)
    ;(action || item).click()
  }

  focusItem(index) {
    const items = this.items
    if (items.length === 0) return
    const wrapped = ((index % items.length) + items.length) % items.length
    items[wrapped].focus({ preventScroll: true })
  }

  reposition() {
    computePosition(this.triggerTarget, this.menuTarget, {
      strategy: "absolute",
      placement: this.placementValue,
      middleware: [offset(this.offsetValue), flip(), shift({ padding: 8 })]
    }).then(({ x, y }) => {
      Object.assign(this.menuTarget.style, { left: `${x}px`, top: `${y}px` })
    })
  }

  stopAutoUpdate() {
    if (this.cleanup) {
      this.cleanup()
      this.cleanup = null
    }
  }

  get items() {
    return Array.from(this.menuTarget.querySelectorAll(ITEM_SELECTOR))
  }

  get isOpen() {
    return this.hasMenuTarget && !this.menuTarget.classList.contains("lui:hidden")
  }
}
