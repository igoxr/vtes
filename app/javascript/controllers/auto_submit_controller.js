import { Controller } from "@hotwired/stimulus"

// Submits the form as soon as a control changes: the control's own form (which may be outside
// its place in the page, by the `form` attribute), else the element.
export default class extends Controller {
  submit(event) {
    (event?.target.form || this.element).requestSubmit()
  }
}
