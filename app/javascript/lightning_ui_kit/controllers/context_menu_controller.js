import { Controller } from "@hotwired/stimulus"
import { computePosition, flip, shift, offset } from "@floating-ui/dom"

const ITEM_SELECTOR = '[role="menuitem"]:not([aria-disabled="true"])'
const ACTION_SELECTOR = "a[href], button, input, [role='button']"

export default class extends Controller {
  static targets = ["trigger", "content"]

  connect() {
    this.onDocPointer = this.onDocPointer.bind(this)
    this.onKeydown = this.onKeydown.bind(this)
  }

  disconnect() {
    this.close()
  }

  // Right-click: open at the pointer.
  open(event) {
    event.preventDefault()

    const virtual = {
      getBoundingClientRect: () => ({
        width: 0,
        height: 0,
        x: event.clientX,
        y: event.clientY,
        top: event.clientY,
        left: event.clientX,
        right: event.clientX,
        bottom: event.clientY
      })
    }

    this.show(virtual, "right-start")
  }

  // Keyboard: Shift+F10 or the ContextMenu key opens at the trigger region.
  triggerKeydown(event) {
    if (event.key === "ContextMenu" || (event.shiftKey && event.key === "F10")) {
      event.preventDefault()
      this.show(this.triggerTarget, "bottom-start")
    }
  }

  show(reference, placement) {
    this.contentTarget.classList.remove("lui:hidden")

    computePosition(reference, this.contentTarget, {
      strategy: "fixed",
      placement,
      middleware: [offset(2), flip(), shift({ padding: 8 })]
    }).then(({ x, y }) => {
      Object.assign(this.contentTarget.style, { position: "fixed", left: `${x}px`, top: `${y}px` })
    })

    this.focusItem(0)

    document.addEventListener("pointerdown", this.onDocPointer, true)
    document.addEventListener("keydown", this.onKeydown)
  }

  close({ focusTrigger = false } = {}) {
    document.removeEventListener("pointerdown", this.onDocPointer, true)
    document.removeEventListener("keydown", this.onKeydown)
    if (!this.isOpen) return

    this.contentTarget.classList.add("lui:hidden")
    if (focusTrigger && this.hasTriggerTarget) this.triggerTarget.focus({ preventScroll: true })
  }

  // Item activated (mouse click or Enter/Space).
  select() {
    this.close({ focusTrigger: true })
  }

  // Don't show the native context menu on top of ours (incl. keyboard-generated contextmenu events).
  suppress(event) {
    event.preventDefault()
  }

  onDocPointer(event) {
    if (!this.contentTarget.contains(event.target)) this.close()
  }

  onKeydown(event) {
    if (event.key === "Escape") {
      event.preventDefault()
      this.close({ focusTrigger: true })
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
      case "Tab":
        // Park focus on the trigger so the default Tab continues from there.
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

  get items() {
    return Array.from(this.contentTarget.querySelectorAll(ITEM_SELECTOR))
  }

  get isOpen() {
    return this.hasContentTarget && !this.contentTarget.classList.contains("lui:hidden")
  }
}
