import { Controller } from "@hotwired/stimulus"

// The assistant's screen (LY3-17, LY3-18): shortcuts fill the field, Enter sends, a source number
// opens the folded list and a page that arrives shows its latest answer.
let restoring = false
addEventListener("turbo:visit", (event) => { restoring = event.detail.action === "restore" })
addEventListener("turbo:load", () => { restoring = false })

export default class extends Controller {
  static targets = ["thread"]

  connect() {
    // Back and forward keep the reading position (scroll_controller.js).
    if (!restoring && this.hasThreadTarget) {
      this.threadTarget.querySelector(".assistant-thread > li:last-child")?.scrollIntoView({ block: "start" })
    }
    // After the thread: a marked card stays in the address while an answer arrives.
    this.element.querySelector(".deck-line--highlighted")?.scrollIntoView({ block: "nearest" })
  }

  fill({ params: { text } }) {
    const field = document.getElementById("question_content")
    field.value = text
    field.focus()
  }

  keydown(event) {
    if (event.key !== "Enter" || event.shiftKey || event.isComposing) return

    event.preventDefault()
    event.target.form.requestSubmit()
  }

  // The field outlives the page (turbo-permanent): clear it only once the question was taken.
  sent(event) {
    if (event.detail.success) document.getElementById("question_content").value = ""
  }

  reveal({ currentTarget }) {
    const source = document.getElementById(currentTarget.hash.slice(1))
    source?.closest("details")?.setAttribute("open", "")
  }
}
