import { Controller } from "@hotwired/stimulus"

// The account dropdown of the top bar (TAI-19; Bootstrap dropdown markup, no Bootstrap JS, BSD-10).
// The toggle opens and closes the panel, announcing aria-expanded; opening moves focus to the first
// item. Esc closes it and returns focus to the toggle without reaching the body's
// keydown.esc->sidebar#close; a click outside or focus moving out closes it without taking focus.
export default class extends Controller {
  static targets = ["toggle", "menu"]

  connect() {
    // Turbo snapshots the page before leaving it: never cache an open menu.
    this.beforeCache = () => this.close({ restoreFocus: false })
    document.addEventListener("turbo:before-cache", this.beforeCache)
  }

  disconnect() {
    document.removeEventListener("turbo:before-cache", this.beforeCache)
  }

  toggle() {
    this.isOpen ? this.close() : this.open()
  }

  open() {
    this.menuTarget.hidden = false
    this.menuTarget.classList.add("show")
    this.toggleTarget.setAttribute("aria-expanded", "true")
    this.menuTarget.querySelector("a[href], button")?.focus()
  }

  close({ restoreFocus = true } = {}) {
    if (!this.isOpen) return
    const focusInside = this.element.contains(document.activeElement)
    this.menuTarget.hidden = true
    this.menuTarget.classList.remove("show")
    this.toggleTarget.setAttribute("aria-expanded", "false")
    if (restoreFocus && focusInside) this.toggleTarget.focus()
  }

  // Listened on window in the capture phase: Bootstrap's data API (loaded for the rest of the app)
  // catches Esc, ArrowUp and ArrowDown on any .dropdown-menu while capturing at document and,
  // finding no data-bs-toggle, throws; stopping them first also keeps Esc from the body's
  // sidebar#close.
  keydown(event) {
    if (!this.isOpen || !this.element.contains(event.target)) return
    if (event.key === "Escape") {
      event.stopPropagation()
      this.close()
    } else if (event.key === "ArrowUp" || event.key === "ArrowDown") {
      event.stopPropagation()
    }
  }

  outside(event) {
    if (!this.element.contains(event.target)) this.close({ restoreFocus: false })
  }

  // Only a move to another focusable outside closes; a click on the panel's plain text (no
  // relatedTarget) leaves it to outside().
  focusout(event) {
    if (event.relatedTarget && !this.element.contains(event.relatedTarget)) this.close({ restoreFocus: false })
  }

  get isOpen() {
    return !this.menuTarget.hidden
  }
}
