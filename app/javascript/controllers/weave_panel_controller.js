import { Controller } from "@hotwired/stimulus"

// Thread strand tree: delegated to sequencing thread-workspace manager (see thread_workspace_controller).
export default class extends Controller {
  static values = { selectedId: String }

  connect() {
    this.syncSelectionVisual()
    this.boundFrameLoad = this.onFabricPanelFrameLoad.bind(this)
    document.addEventListener("turbo:frame-load", this.boundFrameLoad)
    this.boundOpen = this.onThreadWorkspaceOpen.bind(this)
    window.addEventListener("thread-workspace:open", this.boundOpen)
  }

  disconnect() {
    document.removeEventListener("turbo:frame-load", this.boundFrameLoad)
    window.removeEventListener("thread-workspace:open", this.boundOpen)
  }

  /** @param {CustomEvent} event */
  onThreadWorkspaceOpen(event) {
    const id = event.detail?.threadId?.trim?.() || String(event.detail?.threadId ?? "").trim()
    if (!id) return
    this.selectedIdValue = id
  }

  select(event) {
    const id = event.currentTarget.dataset.threadId?.trim()
    if (!id) return

    this.selectedIdValue = id
    this.syncSelectionVisual()

    // Fabric hierarchy links target fabric_thread_panel via data-turbo-frame; let Turbo
    // navigate the frame (preventDefault would block that and duplicate visitFabricThread).
    const el = event.currentTarget
    if (el.tagName === "A" && el.getAttribute("data-turbo-frame") === "fabric_thread_panel") {
      return
    }

    event.preventDefault()
    event.stopPropagation()

    window.dispatchEvent(new CustomEvent("thread-workspace:open", { detail: { threadId: id } }))
  }

  onFabricPanelFrameLoad(event) {
    const frame = /** @type {HTMLElement | undefined} */ (event.target)
    if (frame?.id !== "fabric_thread_panel") return

    const fromPanel = frame
      .querySelector("[data-thread-panel-id]")
      ?.getAttribute("data-thread-panel-id")
      ?.trim()

    const fromUrl = new URL(window.location.href).searchParams.get("weave_thread")?.trim()
    const id = fromPanel || fromUrl
    if (!id) return

    this.selectedIdValue = id
  }

  selectedIdValueChanged() {
    this.syncSelectionVisual()
  }

  syncSelectionVisual() {
    const selected = this.selectedIdValue
    this.element.querySelectorAll("[data-thread-id]").forEach((el) => {
      const tid = el.dataset.threadId?.trim()
      const on = tid === selected
      el.classList.toggle("is-selected", on)
      el.setAttribute("aria-pressed", on ? "true" : "false")
      if (el.tagName === "A") {
        if (on) el.setAttribute("aria-current", "page")
        else el.removeAttribute("aria-current")
      }
    })
  }
}
