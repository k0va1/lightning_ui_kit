import { Controller } from "@hotwired/stimulus"

const WEEKDAYS = ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]
const MONTHS = [
  "January", "February", "March", "April", "May", "June",
  "July", "August", "September", "October", "November", "December"
]

export default class extends Controller {
  static targets = ["label", "grid", "input"]
  static values = { selected: String, month: String }

  connect() {
    const monthStr = this.monthValue || (this.selectedValue ? this.selectedValue.slice(0, 7) : null)
    if (monthStr) {
      const [year, month] = monthStr.split("-").map(Number)
      this.viewYear = year
      this.viewMonth = month - 1
    } else {
      const now = new Date()
      this.viewYear = now.getFullYear()
      this.viewMonth = now.getMonth()
    }
    this.selected = this.selectedValue || null
    this.render()
  }

  prevMonth() {
    this.shiftMonth(-1)
  }

  nextMonth() {
    this.shiftMonth(1)
  }

  shiftMonth(delta) {
    this.viewMonth += delta
    if (this.viewMonth < 0) {
      this.viewMonth = 11
      this.viewYear -= 1
    } else if (this.viewMonth > 11) {
      this.viewMonth = 0
      this.viewYear += 1
    }
    this.render()
  }

  selectDate(iso) {
    this.selected = iso
    if (this.hasInputTarget) this.inputTarget.value = iso
    this.render()
    // render() rebuilds the day buttons; keep keyboard focus on the chosen day.
    this.gridTarget.querySelector(`[data-date="${iso}"]`)?.focus()
    this.dispatch("select", { detail: { date: iso } })
  }

  render() {
    // The label is a live region: only touch it when the month changes so
    // picking a day doesn't re-announce it.
    const label = `${MONTHS[this.viewMonth]} ${this.viewYear}`
    if (this.labelTarget.textContent !== label) this.labelTarget.textContent = label
    this.gridTarget.innerHTML = ""

    WEEKDAYS.forEach((weekday) => {
      const cell = document.createElement("div")
      cell.className = "lui:flex lui:h-8 lui:w-8 lui:items-center lui:justify-center lui:text-xs lui:font-normal lui:text-foreground-muted"
      // Day buttons carry the full date (weekday included) as their name.
      cell.setAttribute("aria-hidden", "true")
      cell.textContent = weekday
      this.gridTarget.appendChild(cell)
    })

    const firstDay = new Date(this.viewYear, this.viewMonth, 1).getDay()
    const daysInMonth = new Date(this.viewYear, this.viewMonth + 1, 0).getDate()
    const todayIso = this.toIso(new Date())

    for (let i = 0; i < firstDay; i++) {
      const blank = document.createElement("div")
      blank.className = "lui:h-8 lui:w-8"
      blank.setAttribute("aria-hidden", "true")
      this.gridTarget.appendChild(blank)
    }

    for (let day = 1; day <= daysInMonth; day++) {
      const iso = `${this.viewYear}-${String(this.viewMonth + 1).padStart(2, "0")}-${String(day).padStart(2, "0")}`
      const button = document.createElement("button")
      button.type = "button"
      button.dataset.date = iso
      button.textContent = day
      button.setAttribute("aria-label", this.dateFormatter.format(new Date(this.viewYear, this.viewMonth, day)))
      button.setAttribute("aria-pressed", iso === this.selected ? "true" : "false")
      if (iso === todayIso) button.setAttribute("aria-current", "date")
      button.className = this.dayClasses(iso, todayIso)
      button.addEventListener("click", () => this.selectDate(iso))
      this.gridTarget.appendChild(button)
    }
  }

  dayClasses(iso, todayIso) {
    let classes = "lui:flex lui:h-8 lui:w-8 lui:items-center lui:justify-center lui:rounded-md lui:text-sm lui:transition-colors lui:cursor-pointer lui:focus-visible:outline-2 lui:focus-visible:outline-offset-2 lui:focus-visible:outline-focus"
    if (iso === this.selected) {
      classes += " lui:bg-surface-invert lui:text-foreground-invert"
    } else if (iso === todayIso) {
      classes += " lui:text-foreground lui:hover:bg-surface-hover lui:border lui:border-border lui:font-medium"
    } else {
      classes += " lui:text-foreground lui:hover:bg-surface-hover"
    }
    return classes
  }

  // Accessible day names follow the page language, not the browser's.
  get dateFormatter() {
    if (!this._dateFormatter) {
      const locale = this.element.closest("[lang]")?.lang || undefined
      this._dateFormatter = new Intl.DateTimeFormat(locale, { weekday: "long", year: "numeric", month: "long", day: "numeric" })
    }
    return this._dateFormatter
  }

  toIso(date) {
    return `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, "0")}-${String(date.getDate()).padStart(2, "0")}`
  }
}
