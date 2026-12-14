import { Controller } from "@hotwired/stimulus"

// Matches Tailwind's `lg` breakpoint, where the mobile drawer is not used.
const DESKTOP_QUERY = "(min-width: 64rem)"
const TRANSITION_MS = 300

export default class extends Controller {
  static targets = ["dialog", "openButton", "closeButton"]

  connect() {
    this.onCancel = this.onCancel.bind(this)
    this.onClose = this.onClose.bind(this)
    this.onBreakpointChange = this.onBreakpointChange.bind(this)

    if (this.hasDialogTarget) {
      this.dialogTarget.addEventListener("cancel", this.onCancel)
      this.dialogTarget.addEventListener("close", this.onClose)
    }

    this.desktopQuery = window.matchMedia(DESKTOP_QUERY)
    this.desktopQuery.addEventListener("change", this.onBreakpointChange)
  }

  disconnect() {
    this.clearCloseTimer()
    if (this.hasDialogTarget) {
      this.dialogTarget.removeEventListener("cancel", this.onCancel)
      this.dialogTarget.removeEventListener("close", this.onClose)
      if (this.dialogTarget.open) this.dialogTarget.close()
    }
    this.desktopQuery?.removeEventListener("change", this.onBreakpointChange)
    document.body.style.overflow = ""
  }

  openSidebar() {
    if (!this.hasDialogTarget) return

    this.clearCloseTimer()
    if (!this.dialogTarget.open) this.dialogTarget.showModal()
    document.body.style.overflow = "hidden"
    if (this.hasCloseButtonTarget) this.closeButtonTarget.focus()

    // Next frame, so the closed -> open slide transition runs.
    requestAnimationFrame(() => {
      this.dialogTarget.dataset.open = ""
    })
  }

  closeSidebar() {
    if (!this.hasDialogTarget || !this.dialogTarget.open) return

    delete this.dialogTarget.dataset.open
    this.clearCloseTimer()
    this.closeTimer = setTimeout(() => {
      this.closeTimer = null
      this.dialogTarget.close()
    }, this.prefersReducedMotion ? 0 : TRANSITION_MS)
  }

  // Escape: animate out instead of closing instantly.
  onCancel(event) {
    event.preventDefault()
    this.closeSidebar()
  }

  // Runs however the dialog ends up closed (animated, forced Escape, breakpoint).
  onClose() {
    this.clearCloseTimer()
    delete this.dialogTarget.dataset.open
    document.body.style.overflow = ""
    if (this.hasOpenButtonTarget && this.openButtonTarget.checkVisibility?.() !== false) {
      this.openButtonTarget.focus()
    }
  }

  // The drawer is mobile-only; drop it instantly if the viewport grows to desktop.
  onBreakpointChange(event) {
    if (event.matches && this.hasDialogTarget && this.dialogTarget.open) {
      this.dialogTarget.close()
    }
  }

  clearCloseTimer() {
    if (this.closeTimer) clearTimeout(this.closeTimer)
    this.closeTimer = null
  }

  get prefersReducedMotion() {
    return window.matchMedia("(prefers-reduced-motion: reduce)").matches
  }
}
