import { Controller } from "@hotwired/stimulus"

// main scrolls instead of the window (LY3-05), and Turbo restores only the window: keep each
// history entry's position and put it back on a restore visit (back/forward) only.
const positions = new Map()
const entry = () => history.state?.turbo?.restorationIdentifier

let restoring = false
addEventListener("turbo:visit", (event) => { restoring = event.detail.action === "restore" })
addEventListener("turbo:load", () => { restoring = false })

export default class extends Controller {
  connect() {
    // Turbo updates history before swapping the body, so a late scroll of the leaving
    // main must not be saved under the new entry: each main keeps its own key.
    // The id keeps two scrolling boxes of one page apart (main, the assistant's thread).
    this.key = entry() && `${entry()}#${this.element.id}`
    if (restoring && positions.has(this.key)) this.element.scrollTop = positions.get(this.key)
  }

  save() {
    if (this.key) positions.set(this.key, this.element.scrollTop)
  }
}
