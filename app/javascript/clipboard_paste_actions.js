import { fetchAutosavePost } from "workspace_autosave"
import {
  insertStrandStepDom,
  threadPanelRootFrom,
  editorChildForStrandStep,
  editorFrameForStrandStep,
  dispatchRevealThreadFrame,
  sequenceInnerIdForEditorFrame
} from "thread_panel_index_drag"
import { syncThreadBranchStrandBridgeAlignment } from "thread_branch_indicator_alignment"
import {
  CLIPBOARD_STORED_EVENT,
  readStoredClipboardEntry,
  resolveClipboardPayload
} from "sequence_clipboard_core"
import { isSequenceEmptyForCopy } from "sequence_copy_text"

function scopeParamsFromButton(btn) {
  try {
    return JSON.parse(btn.getAttribute("data-paste-scope") || "{}")
  } catch (_err) {
    return {}
  }
}

function buildPasteFormData(btn, { confirmed = false } = {}) {
  const fd = new FormData()
  fd.append("autosave", "1")
  fd.append("insert", btn.getAttribute("data-paste-insert") || "")
  fd.append("relative_kind", btn.getAttribute("data-paste-anchor-kind") || "")
  fd.append("relative_to_id", btn.getAttribute("data-paste-anchor-id") || "")
  const replaceId = btn.getAttribute("data-paste-replace-id")
  if (replaceId) fd.append("target_sequence_id", replaceId)
  if (confirmed) fd.append("confirmed", "1")
  fd.append("redirect_to", btn.getAttribute("data-paste-redirect-to") || "")
  const scope = scopeParamsFromButton(btn)
  for (const [key, value] of Object.entries(scope)) {
    if (value == null || value === "") continue
    fd.append(key, String(value))
  }
  return fd
}

async function readPayloadText() {
  const resolved = await resolveClipboardPayload()
  return resolved?.text ?? null
}

/** @param {HTMLElement} panelRoot */
export function applyInsertedSequencePayload(panelRoot, payload) {
  const seqPublicId = String(payload.sequence_public_id || "")
  if (!seqPublicId) return

  const indexList = panelRoot.querySelector("[data-thread-strand-panel-target='indexList']")
  const editorStack = panelRoot.querySelector("[data-thread-strand-panel-target='editorStack']")
  const strandWorkspace = panelRoot.querySelector("[data-thread-strand-panel-target='strandWorkspace']")

  if (payload.strand_shell_html && strandWorkspace) {
    strandWorkspace.innerHTML = String(payload.strand_shell_html)
    syncThreadBranchStrandBridgeAlignment(panelRoot)
  } else if (payload.index_row_html && payload.editor_child_html && indexList && editorStack) {
    const idxTemplate = document.createElement("template")
    idxTemplate.innerHTML = String(payload.index_row_html).trim()
    const idxRow = idxTemplate.content.firstElementChild
    const edTemplate = document.createElement("template")
    edTemplate.innerHTML = String(payload.editor_child_html).trim()
    const edChild = edTemplate.content.firstElementChild
    if (idxRow instanceof HTMLElement && edChild instanceof HTMLElement) {
      insertStrandStepDom(indexList, idxRow, edChild, {
        insertPosition: String(payload.insert_position || "end"),
        anchorStepKey: payload.anchor_step_key ? String(payload.anchor_step_key) : null
      })
      syncThreadBranchStrandBridgeAlignment(panelRoot)
    }
  }

  requestAnimationFrame(() => {
    const root = threadPanelRootFrom(panelRoot)
    const stepKey = payload.step_key ? String(payload.step_key) : `s:${seqPublicId}`
    const frame = editorFrameForStrandStep(root, stepKey)
    const frameId = frame?.id
    if (!frameId) return
    const scrollWithinFrameId =
      stepKey.startsWith("s:") ? sequenceInnerIdForEditorFrame(frame) : null
    dispatchRevealThreadFrame(root, frameId, scrollWithinFrameId)
  })
}

/** @param {HTMLElement} panelRoot */
export function applyInsertedBundlePayload(panelRoot, payload) {
  const bundlePublicId = String(payload.bundle_public_id || "")
  if (!bundlePublicId) return

  const indexList = panelRoot.querySelector("[data-thread-strand-panel-target='indexList']")
  const editorStack = panelRoot.querySelector("[data-thread-strand-panel-target='editorStack']")
  const strandWorkspace = panelRoot.querySelector("[data-thread-strand-panel-target='strandWorkspace']")

  if (payload.strand_shell_html && strandWorkspace) {
    strandWorkspace.innerHTML = String(payload.strand_shell_html)
    syncThreadBranchStrandBridgeAlignment(panelRoot)
  } else if (payload.index_row_html && payload.editor_child_html && indexList && editorStack) {
    const idxTemplate = document.createElement("template")
    idxTemplate.innerHTML = String(payload.index_row_html).trim()
    const idxRow = idxTemplate.content.firstElementChild
    const edTemplate = document.createElement("template")
    edTemplate.innerHTML = String(payload.editor_child_html).trim()
    const edChild = edTemplate.content.firstElementChild
    if (idxRow instanceof HTMLElement && edChild instanceof HTMLElement) {
      insertStrandStepDom(indexList, idxRow, edChild, {
        insertPosition: String(payload.insert_position || "end"),
        anchorStepKey: payload.anchor_step_key ? String(payload.anchor_step_key) : null
      })
      syncThreadBranchStrandBridgeAlignment(panelRoot)
    }
  }

  requestAnimationFrame(() => {
    const root = threadPanelRootFrom(panelRoot)
    const stepKey = payload.step_key ? String(payload.step_key) : `b:${bundlePublicId}`
    const frame = editorFrameForStrandStep(root, stepKey)
    const frameId = frame?.id
    if (!frameId) return
    dispatchRevealThreadFrame(root, frameId, null)
  })
}

/** @param {HTMLElement} panelRoot */
export function applyReplacedSequencePayload(panelRoot, payload) {
  const seqPublicId = String(payload.sequence_public_id || "")
  if (!seqPublicId || !payload.editor_child_html) return

  const stepKey = payload.step_key ? String(payload.step_key) : `s:${seqPublicId}`
  const root = threadPanelRootFrom(panelRoot)
  const existingChild = editorChildForStrandStep(root, stepKey)
  if (!existingChild) return

  const edTemplate = document.createElement("template")
  edTemplate.innerHTML = String(payload.editor_child_html).trim()
  const edChild = edTemplate.content.firstElementChild
  if (!(edChild instanceof HTMLElement)) return

  existingChild.replaceWith(edChild)
  syncThreadBranchStrandBridgeAlignment(root)

  requestAnimationFrame(() => {
    const frame = editorFrameForStrandStep(root, stepKey)
    const frameId = frame?.id
    if (!frameId) return
    const scrollWithinFrameId = sequenceInnerIdForEditorFrame(frame)
    dispatchRevealThreadFrame(root, frameId, scrollWithinFrameId)
  })
}

function targetSequenceEmpty(btn, panelRoot) {
  const replaceId = btn.getAttribute("data-paste-replace-id")
  if (!replaceId) return false

  const root = threadPanelRootFrom(panelRoot)
  const frame = editorFrameForStrandStep(root, `s:${replaceId}`)
  const innerId = sequenceInnerIdForEditorFrame(frame)
  const editorInner =
    (innerId ? document.getElementById(innerId) : null) ??
    frame?.querySelector("[id^='thread_editor_sequence_inner_']")

  if (editorInner) {
    const title = editorInner.querySelector('[data-sequence-editor-target="titleInput"]')?.value ?? ""
    const intent = editorInner.querySelector('[data-sequence-editor-target="intentInput"]')?.value ?? ""
    const steps = []
    editorInner.querySelectorAll('[data-editor-kind="sequence_step"]').forEach((card) => {
      const destroyed =
        card.querySelector('[data-sequence-editor-target="destroyInput"]')?.value === "true"
      if (destroyed) return
      const contentInput = card.querySelector('[data-sequence-editor-target="contentInput"]')
      const editor = card.querySelector('[data-sequence-editor-target="editor"]')
      steps.push(contentInput?.value ?? editor?.innerHTML ?? "")
    })
    return isSequenceEmptyForCopy({ title, intent, steps })
  }

  const emptyAttr = btn.getAttribute("data-paste-target-empty")
  return emptyAttr === "true"
}

/**
 * @param {{ btn: HTMLElement, panelRoot: HTMLElement, pasteReplaceModal?: { open: (fn: () => Promise<void>) => void } | null, kind: "sequence" | "bundle" }} opts
 */
export async function submitClipboardPaste({ btn, panelRoot, pasteReplaceModal = null, kind }) {
  const url = btn.getAttribute("data-paste-url")
  if (!url) return

  const insert = btn.getAttribute("data-paste-insert") || ""
  const payloadText = await readPayloadText()
  if (!payloadText) {
    window.alert("Nothing to paste. Copy a sequence or bundle first.")
    return
  }

  const runPaste = async (confirmed = false) => {
    const fd = buildPasteFormData(btn, { confirmed })
    fd.append("payload", payloadText)

    const res = await fetchAutosavePost(url, fd)
    if (res.status === 422) {
      const body = await res.json().catch(() => ({}))
      if (body.confirmation_required && pasteReplaceModal) {
        return new Promise((resolve) => {
          pasteReplaceModal.open(async () => {
            await runPaste(true)
            resolve()
          })
        })
      }
      window.alert(body.error || "Could not paste.")
      return
    }
    if (!res.ok) {
      const body = await res.json().catch(() => ({}))
      window.alert(body.error || "Could not paste.")
      return
    }

    const body = await res.json()
    if (kind === "sequence") {
      if (body.replace) {
        applyReplacedSequencePayload(panelRoot, body)
      } else {
        applyInsertedSequencePayload(panelRoot, body)
      }
    } else {
      applyInsertedBundlePayload(panelRoot, body)
    }
  }

  if (insert === "replace" && !targetSequenceEmpty(btn, panelRoot) && pasteReplaceModal) {
    pasteReplaceModal.open(() => runPaste(true))
    return
  }

  await runPaste(insert === "replace")
}

/** @param {HTMLElement} menu @param {{ kind: string } | null} resolved */
export function updatePasteMenuVisibility(menu, resolved) {
  if (!menu) return

  const seqGroup = menu.querySelector('[data-clipboard-paste-group="sequence"]')
  const bunGroup = menu.querySelector('[data-clipboard-paste-group="bundle"]')

  if (seqGroup) {
    seqGroup.hidden = !resolved || resolved.kind !== "sequence"
  }
  if (bunGroup) {
    bunGroup.hidden = !resolved || resolved.kind !== "bundle"
  }
}

/** @param {HTMLElement} menu */
export function refreshClipboardPasteMenusSync(menu) {
  updatePasteMenuVisibility(menu, readStoredClipboardEntry())
}

/** @param {HTMLElement} menu */
export async function refreshClipboardPasteMenus(menu) {
  if (!menu) return

  const syncResolved = readStoredClipboardEntry()
  updatePasteMenuVisibility(menu, syncResolved)
  if (syncResolved) return

  const resolved = await resolveClipboardPayload()
  updatePasteMenuVisibility(menu, resolved)
}

/** @param {ParentNode} root */
export function refreshAllClipboardPasteMenus(root = document) {
  root.querySelectorAll(".workspace-thread-tf-order-menu, .step-menu--thread-handle").forEach((menu) => {
    refreshClipboardPasteMenusSync(menu)
  })
}

export { CLIPBOARD_STORED_EVENT }
