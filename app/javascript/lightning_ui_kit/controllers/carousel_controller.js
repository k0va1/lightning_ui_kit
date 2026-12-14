import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["track", "slide", "dots", "prev", "next"]
  static values = {
    loop: Boolean,
    index: { type: Number, default: 0 }
  }

  connect() {
    this.buildDots()
    this.update()
  }

  prev() {
    this.go(this.indexValue - 1)
  }

  next() {
    this.go(this.indexValue + 1)
  }

  go(index) {
    const count = this.slideTargets.length
    if (count === 0) return

    if (this.loopValue) {
      index = (index + count) % count
    } else {
      index = Math.max(0, Math.min(index, count - 1))
    }
    this.indexValue = index
  }

  indexValueChanged() {
    this.update()
  }

  update() {
    this.trackTarget.style.transform = `translateX(-${this.indexValue * 100}%)`

    this.slideTargets.forEach((slide, i) => {
      // Off-screen slides must not be reachable by Tab or screen readers.
      slide.inert = i !== this.indexValue
    })

    if (this.hasDotsTarget) {
      Array.from(this.dotsTarget.children).forEach((dot, i) => {
        const active = i === this.indexValue
        const inner = dot.firstElementChild
        inner.classList.toggle("lui:bg-surface-invert", active)
        inner.classList.toggle("lui:bg-foreground-faint", !active)
        if (active) {
          dot.setAttribute("aria-current", "true")
        } else {
          dot.removeAttribute("aria-current")
        }
      })
    }

    if (!this.loopValue) {
      if (this.hasPrevTarget) this.prevTarget.disabled = this.indexValue === 0
      if (this.hasNextTarget) this.nextTarget.disabled = this.indexValue === this.slideTargets.length - 1
    }
  }

  buildDots() {
    if (!this.hasDotsTarget) return
    this.dotsTarget.innerHTML = ""

    this.slideTargets.forEach((_, i) => {
      const dot = document.createElement("button")
      dot.type = "button"
      dot.setAttribute("aria-label", `Go to slide ${i + 1}`)
      // 24px hit target around an 8px visible dot.
      dot.className = "lui:grid lui:size-6 lui:place-items-center lui:rounded-full lui:cursor-pointer lui:focus-visible:outline-2 lui:focus-visible:outline-offset-2 lui:focus-visible:outline-focus"
      const inner = document.createElement("span")
      inner.className = "lui:size-2 lui:rounded-full lui:bg-foreground-faint lui:transition-colors"
      dot.appendChild(inner)
      dot.addEventListener("click", () => this.go(i))
      this.dotsTarget.appendChild(dot)
    })
  }
}
