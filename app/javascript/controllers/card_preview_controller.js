import { Controller } from "@hotwired/stimulus"

// The card preview of a deck list (LAY-39): pointer and focus show it while they last; the
// "Prévia" button opens and closes it, for touch. Each card is a <template>, so its image is
// only asked for when the preview opens.
export default class extends Controller {
  static targets = ["panel"]

  show({ params: { template } }) {
    if (this.pinned) return

    this.fill(template)
  }

  hide(event) {
    if (event?.type !== "keydown" && this.pinned) return

    this.close()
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
    this.panelTarget.replaceChildren(document.getElementById(template).content.cloneNode(true))
    this.panelTarget.hidden = false
  }

  close() {
    this.pinned?.setAttribute("aria-expanded", "false")
    this.pinned = null
    if (this.hasPanelTarget) this.panelTarget.hidden = true
  }
}
