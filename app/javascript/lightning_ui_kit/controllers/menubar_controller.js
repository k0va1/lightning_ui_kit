import { Controller } from "@hotwired/stimulus"
import { computePosition, autoUpdate, offset, flip, shift } from "@floating-ui/dom"

const ITEM_SELECTOR = '[role="menuitem"]:not([aria-disabled="true"])'
const ACTION_SELECTOR = "a[href], button, input, [role='button']"

// WAI-ARIA menubar: https://www.w3.org/WAI/ARIA/apg/patterns/menubar/
export default class extends Controller {
  static targets = ["menu", "trigger", "content"]

  connect() {
    this.openMenu = null
    this.cleanup = null
    // Roving tabindex: only one top-level trigger is in the tab order.
    this.setTabStop(this.triggerTargets[0])
  }

  disconnect() {
    this.stopAutoUpdate()
  }

  toggle(event) {
    event.stopPropagation()
    const menu = this.menuFor(event.currentTarget)
    if (this.isOpen(menu)) {
      this.closeAll()
    } else {
      this.open(menu, "first")
    }
  }

  // Desktop menubar behaviour: once a menu is open, hovering a sibling switches to it.
  onHover(event) {
    if (this.openMenu && this.openMenu !== event.currentTarget) {
      this.open(event.currentTarget, "trigger")
    }
  }

  // focus: "first" | "last" | "trigger" | null
  open(menu, focus = null) {
    if (this.openMenu !== menu) {
      this.closeAll()
      const trigger = this.triggerIn(menu)
      const content = this.contentIn(menu)
      content.classList.remove("lui:hidden")
      trigger.setAttribute("data-state", "open")
      trigger.setAttribute("aria-expanded", "true")
      this.setTabStop(trigger)
      this.openMenu = menu
      this.cleanup = autoUpdate(trigger, content, () => this.reposition(trigger, content))
    }

    if (focus === "first") this.focusItem(menu, 0)
    if (focus === "last") this.focusItem(menu, -1)
    if (focus === "trigger") this.triggerIn(menu).focus({ preventScroll: true })
  }

  closeAll() {
    this.stopAutoUpdate()
    this.contentTargets.forEach((content) => content.classList.add("lui:hidden"))
    this.triggerTargets.forEach((trigger) => {
      trigger.removeAttribute("data-state")
      trigger.setAttribute("aria-expanded", "false")
    })
    this.openMenu = null
  }

  // Item activated (mouse click or Enter/Space).
  select(event) {
    const menu = this.menuFor(event.currentTarget)
    this.closeAll()
    if (menu) this.triggerIn(menu).focus({ preventScroll: true })
  }

  closeOnOutside(event) {
    if (this.openMenu && !this.element.contains(event.target)) this.closeAll()
  }

  triggerKeydown(event) {
    const menu = this.menuFor(event.currentTarget)

    switch (event.key) {
      case "ArrowRight":
      case "ArrowLeft": {
        event.preventDefault()
        const next = this.siblingMenu(menu, event.key === "ArrowRight" ? 1 : -1)
        if (this.openMenu) {
          this.open(next, "first")
        } else {
          this.focusTrigger(next)
        }
        break
      }
      case "ArrowDown":
        event.preventDefault()
        this.open(menu, "first")
        break
      case "ArrowUp":
        event.preventDefault()
        this.open(menu, "last")
        break
      case "Home":
        event.preventDefault()
        this.focusTrigger(this.menuTargets[0])
        break
      case "End":
        event.preventDefault()
        this.focusTrigger(this.menuTargets[this.menuTargets.length - 1])
        break
    }
  }

  contentKeydown(event) {
    const menu = this.menuFor(event.currentTarget)
    const items = this.itemsIn(menu)
    const index = items.indexOf(event.target.closest(ITEM_SELECTOR))

    switch (event.key) {
      case "ArrowDown":
        event.preventDefault()
        this.focusItem(menu, index + 1)
        break
      case "ArrowUp":
        event.preventDefault()
        this.focusItem(menu, index < 0 ? -1 : index - 1)
        break
      case "Home":
        event.preventDefault()
        this.focusItem(menu, 0)
        break
      case "End":
        event.preventDefault()
        this.focusItem(menu, -1)
        break
      case "ArrowRight":
      case "ArrowLeft":
        event.preventDefault()
        this.open(this.siblingMenu(menu, event.key === "ArrowRight" ? 1 : -1), "first")
        break
      case "Escape":
        event.preventDefault()
        this.closeAll()
        this.triggerIn(menu).focus({ preventScroll: true })
        break
      case "Tab":
        // Park focus on the trigger so the default Tab leaves the menubar from there.
        this.triggerIn(menu).focus({ preventScroll: true })
        this.closeAll()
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

  focusItem(menu, index) {
    const items = this.itemsIn(menu)
    if (items.length === 0) return
    const wrapped = ((index % items.length) + items.length) % items.length
    items[wrapped].focus({ preventScroll: true })
  }

  focusTrigger(menu) {
    const trigger = this.triggerIn(menu)
    this.setTabStop(trigger)
    trigger.focus()
  }

  setTabStop(activeTrigger) {
    if (!activeTrigger) return
    this.triggerTargets.forEach((trigger) => {
      trigger.tabIndex = trigger === activeTrigger ? 0 : -1
    })
  }

  siblingMenu(menu, direction) {
    const menus = this.menuTargets
    const index = menus.indexOf(menu)
    return menus[(index + direction + menus.length) % menus.length]
  }

  reposition(trigger, content) {
    computePosition(trigger, content, {
      strategy: "absolute",
      placement: "bottom-start",
      middleware: [offset(4), flip(), shift({ padding: 8 })]
    }).then(({ x, y }) => {
      Object.assign(content.style, { left: `${x}px`, top: `${y}px` })
    })
  }

  stopAutoUpdate() {
    if (this.cleanup) {
      this.cleanup()
      this.cleanup = null
    }
  }

  isOpen(menu) {
    return !this.contentIn(menu).classList.contains("lui:hidden")
  }

  menuFor(element) {
    return element.closest('[data-lui-menubar-target="menu"]')
  }

  itemsIn(menu) {
    return Array.from(this.contentIn(menu).querySelectorAll(ITEM_SELECTOR))
  }

  contentIn(menu) {
    return menu.querySelector('[data-lui-menubar-target="content"]')
  }

  triggerIn(menu) {
    return menu.querySelector('[data-lui-menubar-target="trigger"]')
  }
}
