import { Controller } from "@hotwired/stimulus"

// Cycles a discipline chip (LRF-04): unselected, then each level its checkboxes offer, in
// data-index order, then unselected again. Only the current level's box is checked and shown,
// right before the label, so the chip keeps the btn-check look, focus and submitted value.
export default class extends Controller {
  static targets = ["input", "label", "icon", "state"]
  static values = { none: String }

  advance(event) {
    const levels = this.levels
    // The click already toggled the shown box: unchecked now means it was the current level.
    const previous = event.target.checked ? -1 : levels.indexOf(event.target)
    this.show(levels[previous + 1] || null)
  }

  show(current) {
    const levels = this.levels
    const shown = current || levels[0]
    const hadFocus = levels.includes(document.activeElement)

    levels.forEach((box) => {
      box.checked = box === current
      box.hidden = box !== shown
    })
    this.labelTarget.before(shown)
    this.labelTarget.htmlFor = shown.id
    this.iconTargets.forEach((icon) => icon.hidden = icon.dataset.level !== shown.value)
    this.stateTarget.textContent = current ? current.dataset.levelLabel : this.noneValue
    if (hadFocus) shown.focus()
  }

  get levels() {
    return [...this.inputTargets].sort((a, b) => a.dataset.index - b.dataset.index)
  }
}
