import { Controller } from "@hotwired/stimulus"
import { normalizeThreadPublicId } from "thread_workspace_storage"

/** Eye on branched-thread pill: open/focus workspace strip panel via thread_workspace_controller. */
export default class extends Controller {
  static values = {
    threadId: String,
    insertAfterPanelThreadId: String
  }

  /** @param {MouseEvent} event */
  openPanel(event) {
    event.preventDefault()
    event.stopPropagation()

    const id = normalizeThreadPublicId(this.threadIdValue)
    if (!id) return

    /** @type {{ threadId: string; insertAfterPanelThreadId?: string }} */
    const detail = { threadId: id }

    const anchor = normalizeThreadPublicId(this.insertAfterPanelThreadIdValue)
    if (anchor) detail.insertAfterPanelThreadId = anchor

    window.dispatchEvent(new CustomEvent("thread-workspace:open", { detail }))
  }
}
