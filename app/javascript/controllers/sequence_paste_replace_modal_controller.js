import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["dialog"]

  connect() {
    this.pendingPaste = null
  }

  /** @param {() => Promise<void>} submitFn */
  open(submitFn) {
    this.pendingPaste = submitFn
    if (!this.hasDialogTarget) return
    this.dialogTarget.showModal()
  }

  async confirm(event) {
    event.preventDefault()
    const fn = this.pendingPaste
    this.pendingPaste = null
    this.close(event)
    if (typeof fn === "function") {
      await fn()
    }
  }

  close(event) {
    event?.preventDefault()
    this.pendingPaste = null
    if (!this.hasDialogTarget) return
    this.dialogTarget.close()
  }

  backdropClick(event) {
    if (event.target === this.dialogTarget) this.close(event)
  }
}
