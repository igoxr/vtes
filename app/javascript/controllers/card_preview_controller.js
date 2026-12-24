import { Controller } from "@hotwired/stimulus"

// The card preview of a deck list (LAY-39): pointer and focus show it while they last; the
// "Prévia" button opens and closes it, for touch, and so does the panel's own close button, since
// on a phone the panel covers the button that opened it. Each card is a <template>, so its image is
// only asked for when the preview opens. Leaving the link or the panel only schedules the closing
// (LAY-89): the pointer or the focus that goes from the card to the panel finds it still open, and
// Esc closes it at once. A preview opens on the card's image; the flip button swaps it for the text
// and back (LAY-85, LAY-86). Each opening clones the template anew, so the mode is never kept (LAY-87).
export default class extends Controller {
  static targets = ["panel", "content", "image", "text"]
  static delay = 250

  disconnect() {
    this.cancel()
  }

  show({ params: { template } }) {
    this.cancel()
    if (this.pinned) return

    this.fill(template)
  }

  hide(event) {
    if (event?.type === "keydown") return this.close()
    if (this.pinned) return

    this.cancel()
    this.timer = setTimeout(() => this.close(), this.constructor.delay)
  }

  keep() {
    this.cancel()
  }

  flip(event) {
    const toText = this.textTarget.hidden

    this.textTarget.hidden = !toText
    this.imageTarget.hidden = toText
    event.currentTarget.setAttribute("aria-pressed", String(toText))
  }

  toggle(event) {
    const open = this.pinned === event.currentTarget
    this.close()
    if (open) return

    this.pinned = event.currentTarget
    this.pinned.setAttribute("aria-expanded", "true")
    this.fill(event.params.template)
  }

  fill(template) {
    this.contentTarget.replaceChildren(document.getElementById(template).content.cloneNode(true))
    this.panelTarget.hidden = false
  }

  cancel() {
    clearTimeout(this.timer)
    this.timer = null
  }

  close() {
    this.cancel()
    this.pinned?.setAttribute("aria-expanded", "false")
    this.pinned = null
    if (this.hasPanelTarget) this.panelTarget.hidden = true
  }
}
