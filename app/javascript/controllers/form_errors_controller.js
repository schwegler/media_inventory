import { Controller } from "@hotwired/stimulus"

// A replacement Turbo Frame connects its own summary, just like a full page.
export default class extends Controller {
  connect() {
    const form = this.element.closest("form")
    form?.querySelectorAll(".field_with_errors :is(input, select, textarea)").forEach(input => {
      input.setAttribute("aria-invalid", "true")
      const descriptions = new Set((input.getAttribute("aria-describedby") || "").split(/\s+/).filter(Boolean))
      descriptions.add(this.element.id)
      input.setAttribute("aria-describedby", [...descriptions].join(" "))
    })
    this.element.focus()
  }
}
