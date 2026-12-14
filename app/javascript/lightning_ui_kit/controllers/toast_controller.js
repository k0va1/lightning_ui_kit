import { Controller } from '@hotwired/stimulus'
import { useTransition } from "stimulus-use"

export default class extends Controller {
  static targets = ['toast']
  static values = {
    autodismiss: Boolean,
    dismissAfter: Number
  }

  connect () {
    useTransition(this, {
      element: this.toastTarget,
      enterActive: 'lui:transition lui:ease-in-out lui:duration-150',
      enterFrom: 'lui:transform lui:opacity-0 lui:scale-95',
      enterTo: 'lui:transform lui:opacity-100 lui:scale-100',
      leaveActive: 'lui:transition lui:ease-in-out lui:duration-150',
      leaveFrom: 'lui:transform lui:opacity-100 lui:scale-100',
      leaveTo: 'lui:transform lui:opacity-0 lui:scale-95',
      hiddenClass: "lui:hidden",
      transitioned: true,
    });

    this.scheduleDismiss()
  }

  disconnect () {
    this.cancelDismiss()
  }

  // Hover / focus holds the toast open; leaving restarts the full timer.
  pause () {
    this.cancelDismiss()
  }

  resume (event) {
    const toast = event?.currentTarget
    if (toast) {
      // Stay paused while the toast is still hovered or still holds focus.
      if (event.type === "focusout" && (toast.contains(event.relatedTarget) || toast.matches(":hover"))) return
      if (event.type === "mouseleave" && toast.contains(document.activeElement)) return
    }
    this.scheduleDismiss()
  }

  scheduleDismiss () {
    if (!this.autodismissValue || this.closed) return
    this.cancelDismiss()
    this.timeout = setTimeout(() => this.close(), this.dismissAfterValue)
  }

  cancelDismiss () {
    if (this.timeout) clearTimeout(this.timeout)
    this.timeout = null
  }

  close () {
    this.cancelDismiss()
    this.closed = true
    this.leave();
  }
}
