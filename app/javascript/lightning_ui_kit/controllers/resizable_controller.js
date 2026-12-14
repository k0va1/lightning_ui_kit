import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["panelOne", "handle"]
  static values = {
    direction: { type: String, default: "horizontal" },
    min: { type: Number, default: 10 },
    max: { type: Number, default: 90 },
    step: { type: Number, default: 5 }
  }

  connect() {
    this.onMove = this.move.bind(this)
    this.onUp = this.stop.bind(this)
    this.dragging = false
  }

  disconnect() {
    this.stop()
  }

  start(event) {
    event.preventDefault()
    this.dragging = true
    document.addEventListener("pointermove", this.onMove)
    document.addEventListener("pointerup", this.onUp)
    document.body.style.userSelect = "none"
  }

  move(event) {
    if (!this.dragging) return

    const rect = this.element.getBoundingClientRect()
    let percent
    if (this.directionValue === "vertical") {
      percent = ((event.clientY - rect.top) / rect.height) * 100
    } else {
      percent = ((event.clientX - rect.left) / rect.width) * 100
    }

    this.resize(percent)
  }

  keydown(event) {
    const vertical = this.directionValue === "vertical"
    const decrease = vertical ? "ArrowUp" : "ArrowLeft"
    const increase = vertical ? "ArrowDown" : "ArrowRight"

    switch (event.key) {
      case decrease:
        this.resize(this.percent - this.stepValue)
        break
      case increase:
        this.resize(this.percent + this.stepValue)
        break
      case "Home":
        this.resize(this.minValue)
        break
      case "End":
        this.resize(this.maxValue)
        break
      default:
        return
    }
    event.preventDefault()
  }

  resize(percent) {
    percent = Math.max(this.minValue, Math.min(this.maxValue, percent))
    this.panelOneTarget.style.flexBasis = `${percent}%`
    this.handleTarget.setAttribute("aria-valuenow", Math.round(percent))
  }

  get percent() {
    const basis = parseFloat(this.panelOneTarget.style.flexBasis)
    return Number.isNaN(basis) ? 50 : basis
  }

  stop() {
    if (!this.dragging) return
    this.dragging = false
    document.removeEventListener("pointermove", this.onMove)
    document.removeEventListener("pointerup", this.onUp)
    document.body.style.userSelect = ""
  }
}
