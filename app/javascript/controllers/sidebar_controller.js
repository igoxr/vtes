import { Controller } from "@hotwired/stimulus"

// Main sidebar (DSV-05, BSD-21, BSD-22; Bootstrap offcanvas-start markup, no Bootstrap JS). From 48rem the trigger collapses the sidebar (offcanvas) and the
// choice is kept in localStorage and on <html> (Turbo visits keep it; the layout head
// restores it before the first paint). Below 48rem the same sidebar is a sheet: the
// trigger opens it, the rest of the page goes inert and Tab wraps inside it, and Esc,
// the close button or a click outside closes it, returning focus.
const NARROW = "(width < 48rem)"
const STORAGE_KEY = "sidebar"

export default class extends Controller {
  static targets = ["panel", "trigger"]

  connect() {
    // Below 48rem (Bootstrap md) offcanvas-md makes the panel a sheet; added here so that
    // without JS the sidebar stays in the page flow.
    this.panelTarget.classList.add("offcanvas-md")
    this.narrow = window.matchMedia(NARROW)
    this.onMediaChange = () => this.close({ restoreFocus: false })
    this.narrow.addEventListener("change", this.onMediaChange)
    // Turbo snapshots the page before leaving it: never cache an open sheet and an inert page.
    this.beforeCache = () => this.close({ restoreFocus: false })
    document.addEventListener("turbo:before-cache", this.beforeCache)
    this.sync()
  }

  disconnect() {
    this.narrow.removeEventListener("change", this.onMediaChange)
    document.removeEventListener("turbo:before-cache", this.beforeCache)
    this.setInert(false)
    this.panelTarget.classList.remove("offcanvas-md", "show")
  }

  toggle() {
    if (this.narrow.matches) {
      this.isOpen ? this.close() : this.open()
    } else {
      const collapsed = document.documentElement.dataset.sidebar !== "collapsed"
      if (collapsed) document.documentElement.dataset.sidebar = "collapsed"
      else delete document.documentElement.dataset.sidebar
      localStorage.setItem(STORAGE_KEY, collapsed ? "collapsed" : "expanded")
      this.sync()
    }
  }

  open() {
    this.element.dataset.sidebarOpen = ""
    this.panelTarget.classList.add("show")
    this.setInert(true)
    this.sync()
    const current = this.panelTarget.querySelector("a[aria-current]") || this.panelTarget.querySelector("a")
    current?.focus()
  }

  close({ restoreFocus = true } = {}) {
    if (!this.isOpen) return this.sync()
    delete this.element.dataset.sidebarOpen
    this.panelTarget.classList.remove("show")
    this.setInert(false)
    this.sync()
    if (restoreFocus) this.triggerTarget.focus()
  }

  // Tab wraps inside the open sheet, so focus never reaches the browser chrome either.
  trap(event) {
    if (!this.isOpen || event.key !== "Tab") return
    const focusable = [...this.panelTarget.querySelectorAll("a[href], button")].filter((el) => el.checkVisibility())
    const [first, last] = [focusable[0], focusable.at(-1)]
    const edge = event.shiftKey ? first : last
    if (document.activeElement === edge || !this.panelTarget.contains(document.activeElement)) {
      event.preventDefault()
      ;(event.shiftKey ? last : first).focus()
    }
  }

  // A click that lands outside the open sheet (the inert page resolves to body) closes it;
  // the click that opened it bubbles here too, from the trigger, and is ignored.
  outside(event) {
    if (!this.isOpen || this.panelTarget.contains(event.target) || this.triggerTarget.contains(event.target)) return
    this.close()
  }

  get isOpen() {
    return "sidebarOpen" in this.element.dataset
  }

  sync() {
    const expanded = this.narrow.matches ? this.isOpen : document.documentElement.dataset.sidebar !== "collapsed"
    this.triggerTarget.setAttribute("aria-expanded", String(expanded))
  }

  setInert(inert) {
    for (const child of this.element.children) {
      if (child !== this.panelTarget) child.inert = inert
    }
  }
}
