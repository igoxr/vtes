import { Controller } from "@hotwired/stimulus"

// Reloads the enclosing turbo-frame after the interval. The server renders this element only
// while something is still running, so the polling stops once a reload comes back without it.
export default class extends Controller {
  static values = { interval: Number }

  connect() {
    this.timeout = setTimeout(() => this.element.closest("turbo-frame").reload(), this.intervalValue)
  }

  disconnect() {
    clearTimeout(this.timeout)
  }
}
