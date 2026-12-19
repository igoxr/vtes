import { Controller } from "@hotwired/stimulus"

// Reloads the enclosing turbo-frame from `url` after the interval. The server renders this
// element only while something is still running, so the polling stops once a reload comes back
// without it. The frame is rendered without `src`: a response whose frame carries a `src` equal
// to the requested URL is rejected by Turbo ("references itself") and leaves the frame empty.
export default class extends Controller {
  static values = { interval: Number, url: String }

  connect() {
    this.timeout = setTimeout(() => this.reload(), this.intervalValue)
  }

  disconnect() {
    clearTimeout(this.timeout)
  }

  reload() {
    const frame = this.element.closest("turbo-frame")
    if (!frame) return

    if (frame.getAttribute("src")) {
      frame.reload()
    } else {
      frame.src = this.urlValue
    }
  }
}
