import { Controller } from "@hotwired/stimulus"

// The desktop dock opens on hover or keyboard focus through CSS alone. This adds a click on its bar, for wide
// touch screens that have no hover, and for anyone who wants it pinned open.
export default class extends Controller {
  static targets = [ "handle" ]

  toggle() { this.set(!this.element.classList.contains("is-open")) }
  close() { this.set(false) }

  outside(event) {
    if (!this.element.contains(event.target)) this.close()
  }

  set(open) {
    this.element.classList.toggle("is-open", open)
    this.handleTarget.setAttribute("aria-expanded", String(open))
  }
}
