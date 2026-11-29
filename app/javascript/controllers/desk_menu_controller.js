import { Controller } from "@hotwired/stimulus"

// The dock's account button. It shows the rest of the menu (the account sheet's remaining links) as a popover
// by flagging <body>; desktop.css does the positioning.
export default class extends Controller {
  disconnect() { this.set(false) }

  toggle() { this.set(!this.open) }
  close() { this.set(false) }

  outside(event) {
    if (!this.element.contains(event.target)) this.close()
  }

  get open() { return document.body.classList.contains("is-menu-open") }

  set(open) {
    document.body.classList.toggle("is-menu-open", open)
    this.element.setAttribute("aria-expanded", String(open))
  }
}
