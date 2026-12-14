import { Controller } from "@hotwired/stimulus"
import { computePosition, autoUpdate, offset, flip, shift, arrow, size } from "@floating-ui/dom"

const FOCUSABLE_SELECTOR = [
  "a[href]",
  "button:not([disabled])",
  "input:not([disabled]):not([type='hidden'])",
  "select:not([disabled])",
  "textarea:not([disabled])",
  "summary",
  "[contenteditable='true']",
  "[tabindex]:not([tabindex='-1'])"
].join(",")

export default class extends Controller {
  static targets = ["template"]
  static values = {
    active: Boolean,
    position: String,
    delay: { type: Number, default: 0 },
    offset: { type: Number, default: 8 }
  }

  connect() {
    this.showTimeout = null
    this.hideTimeout = null
    this.cleanup = null

    // Handle ESC key to close tooltip
    this.handleKeydown = this.handleKeydown.bind(this)

    // Handle touch devices - click to toggle
    this.boundToggle = this.toggle.bind(this)
    if ('ontouchstart' in window) {
      this.element.addEventListener('click', this.boundToggle)
    }

    this.describeTrigger()
  }

  disconnect() {
    this.hide()
    this.clearTimeouts()
    this.undescribeTrigger()

    if ('ontouchstart' in window) {
      this.element.removeEventListener('click', this.boundToggle)
    }
  }

  // Point the focusable trigger at the (always-present, hidden) tooltip text so
  // screen readers announce it as the trigger's description.
  describeTrigger() {
    const id = this.tooltipId
    if (!id) return

    this.describedElement = this.findTrigger()
    const ids = (this.describedElement.getAttribute("aria-describedby") || "").split(/\s+/).filter(Boolean)
    if (!ids.includes(id)) ids.push(id)
    this.describedElement.setAttribute("aria-describedby", ids.join(" "))
  }

  undescribeTrigger() {
    const id = this.tooltipId
    if (!this.describedElement || !id) return

    const ids = (this.describedElement.getAttribute("aria-describedby") || "").split(/\s+/).filter((t) => t && t !== id)
    if (ids.length) {
      this.describedElement.setAttribute("aria-describedby", ids.join(" "))
    } else {
      this.describedElement.removeAttribute("aria-describedby")
    }
    this.describedElement = null
  }

  findTrigger() {
    const focusable = Array.from(this.element.querySelectorAll(FOCUSABLE_SELECTOR))
      .find((el) => !(this.hasTemplateTarget && this.templateTarget.contains(el)))
    return focusable || this.element
  }

  get tooltipId() {
    return this.hasTemplateTarget ? this.templateTarget.firstElementChild?.id : null
  }

  show(event) {
    if (!this.activeValue) return

    // Prevent multiple tooltips
    this.hideOtherTooltips()

    // Clear any pending hide
    this.clearTimeouts()

    if (this.delayValue > 0) {
      this.showTimeout = setTimeout(() => this.createTooltip(event), this.delayValue)
    } else {
      this.createTooltip(event)
    }
  }

  // Hiding is immediate: the delay only applies to opening.
  hide() {
    this.clearTimeouts()
    this.destroyTooltip()
  }

  toggle(event) {
    if (this.tooltip) {
      this.hide()
    } else {
      this.show(event)
    }
  }

  createTooltip(event) {
    if (this.tooltip) return

    const triggerElement = event?.currentTarget || this.element

    try {
      // Create tooltip element
      const tooltip = document.createElement("div")
      tooltip.innerHTML = this.templateTarget.innerHTML
      // The template copy keeps the id (it backs aria-describedby); avoid a duplicate.
      tooltip.firstElementChild?.removeAttribute('id')
      tooltip.style.position = "absolute"
      tooltip.style.zIndex = "9999"
      tooltip.setAttribute('data-lui-tooltip-instance', 'true')
      document.body.appendChild(tooltip)
      this.tooltip = tooltip

      // Find the actual tooltip content (first child)
      const tooltipContent = tooltip.firstElementChild
      const arrowElement = tooltipContent?.querySelector("[data-tooltip-arrow]")

      if (tooltipContent) {
        // Set up auto-updating position
        this.cleanup = autoUpdate(
          triggerElement,
          tooltipContent,
          () => this.updatePosition(triggerElement, tooltipContent, arrowElement)
        )

        // Trigger fade-in animation
        requestAnimationFrame(() => {
          tooltipContent.style.opacity = '1'
        })

        // Add keyboard listener
        document.addEventListener('keydown', this.handleKeydown)
      }
    } catch (error) {
      console.warn('Tooltip positioning failed:', error)
      this.destroyTooltip()
    }
  }

  destroyTooltip() {
    if (this.cleanup) {
      this.cleanup()
      this.cleanup = null
    }

    const tooltip = this.tooltip
    // Detach immediately so a quick re-show creates a fresh tooltip instead of
    // being swallowed by the pending removal below.
    this.tooltip = null

    if (tooltip) {
      const tooltipContent = tooltip.firstElementChild

      if (tooltipContent) {
        // Fade out animation, then remove after the transition completes
        tooltipContent.style.opacity = '0'
        setTimeout(() => tooltip.remove(), 200)
      } else {
        tooltip.remove()
      }
    }

    document.removeEventListener('keydown', this.handleKeydown)
  }

  updatePosition(triggerElement, tooltipContent, arrowElement) {
    if (!tooltipContent) return

    computePosition(triggerElement, tooltipContent, {
      placement: this.positionValue || "bottom",
      middleware: [
        offset(this.offsetValue),
        size(),
        flip(),
        shift({ padding: 5 }),
        ...(arrowElement ? [arrow({ element: arrowElement })] : [])
      ],
    }).then(({ x, y, placement, middlewareData }) => {
      Object.assign(tooltipContent.style, {
        left: `${x}px`,
        top: `${y}px`,
      })

      if (arrowElement && middlewareData.arrow) {
        this.positionArrow(arrowElement, placement, middlewareData.arrow)
      }
    }).catch(error => {
      console.warn('Tooltip positioning update failed:', error)
    })
  }

  positionArrow(arrowElement, placement, arrowData) {
    const { x: arrowX, y: arrowY } = arrowData
    const primaryPlacement = placement.split('-')[0]

    // Reset arrow styles
    Object.assign(arrowElement.style, {
      left: '',
      top: '',
      right: '',
      bottom: '',
    })

    const arrowOffset = '-4px'

    switch (primaryPlacement) {
      case 'top':
        Object.assign(arrowElement.style, {
          left: arrowX != null ? `${arrowX}px` : '',
          bottom: arrowOffset,
        })
        break
      case 'bottom':
        Object.assign(arrowElement.style, {
          left: arrowX != null ? `${arrowX}px` : '',
          top: arrowOffset,
        })
        break
      case 'left':
        Object.assign(arrowElement.style, {
          top: arrowY != null ? `${arrowY}px` : '',
          right: arrowOffset,
        })
        break
      case 'right':
        Object.assign(arrowElement.style, {
          top: arrowY != null ? `${arrowY}px` : '',
          left: arrowOffset,
        })
        break
    }
  }

  handleKeydown(event) {
    if (event.key === 'Escape' && this.tooltip) {
      this.hide()
    }
  }

  hideOtherTooltips() {
    // Hide any other active tooltips
    document.querySelectorAll('[data-lui-tooltip-instance="true"]').forEach(tooltip => {
      if (tooltip !== this.tooltip) {
        tooltip.remove()
      }
    })
  }

  clearTimeouts() {
    if (this.showTimeout) {
      clearTimeout(this.showTimeout)
      this.showTimeout = null
    }

    if (this.hideTimeout) {
      clearTimeout(this.hideTimeout)
      this.hideTimeout = null
    }
  }
}
