import { Controller } from "@hotwired/stimulus"

// A suggestion chip fills the deck name with its own text and never submits the form (LAY-29).
export default class extends Controller {
  static targets = ["input"]

  fill(event) {
    this.inputTarget.value = event.currentTarget.textContent.trim()
    this.inputTarget.focus()
  }
}
