import { Controller } from "@hotwired/stimulus"

// main scrolls instead of the window (LY3-05), and Turbo restores only the window: keep each
// history entry's position and put it back when its page is rendered again.
const positions = new Map()
const entry = () => history.state?.turbo?.restorationIdentifier

export default class extends Controller {
  connect() {
    if (positions.has(entry())) this.element.scrollTop = positions.get(entry())
  }

  save() {
    if (entry()) positions.set(entry(), this.element.scrollTop)
  }
}
