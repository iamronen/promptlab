export {
  BUNDLE_SENTINEL,
  CLIPBOARD_STORAGE_KEY,
  CLIPBOARD_VERSION,
  SEQUENCE_SENTINEL,
  buildBundleClipboardText,
  buildBundlePayload,
  buildSequenceClipboardText,
  buildSequencePayload,
  copyBundlePayloadToClipboard,
  copySequencePayloadToClipboard,
  parseClipboardPayload,
  readStoredClipboardEntry,
  resolveClipboardPayload,
  storeClipboardEntry,
  validateBundlePayload,
  validateSequencePayload
} from "sequence_clipboard_core"

import {
  SEQUENCE_DEFAULT_INTENT,
  SEQUENCE_DEFAULT_TITLE,
  htmlToPlainText,
  isSequenceEmptyForCopy,
  parseCopyTextDataset,
  syncSequenceEditorStepInputsFromDom
} from "sequence_copy_text"

import {
  buildBundlePayload,
  buildSequenceClipboardText,
  buildSequencePayload,
  copyBundlePayloadToClipboard,
  copySequencePayloadToClipboard,
  storeClipboardEntry,
  validateBundlePayload,
  validateSequencePayload
} from "sequence_clipboard_core"

const SEQUENCE_STEP_ROW_SELECTOR = '[data-editor-kind="sequence_step"]'

function readStepContentFromCard(card) {
  const contentInput = card.querySelector('[data-sequence-editor-target="contentInput"]')
  const editor = card.querySelector('[data-sequence-editor-target="editor"]')
  const fromInput = contentInput?.value
  if (fromInput != null && htmlToPlainText(fromInput).trim()) return fromInput

  return editor?.innerHTML ?? ""
}

function readStepsFromRoot(root) {
  const steps = []
  root.querySelectorAll(SEQUENCE_STEP_ROW_SELECTOR).forEach((card) => {
    const destroyed =
      card.querySelector('[data-sequence-editor-target="destroyInput"]')?.value === "true"
    if (destroyed) return

    steps.push(readStepContentFromCard(card))
  })
  return steps
}

function sequenceEditorDefaultsFromRoot(root) {
  const editorRoot = root?.closest("[data-controller~='sequence-editor']") ?? root
  return {
    defaultTitle:
      editorRoot?.getAttribute("data-sequence-editor-default-title-value") ||
      SEQUENCE_DEFAULT_TITLE,
    defaultIntent:
      editorRoot?.getAttribute("data-sequence-editor-default-intent-value") ||
      SEQUENCE_DEFAULT_INTENT
  }
}

/** Read live sequence editor form state as structured payload. */
export function buildSequenceClipboardPayloadFromEditorRoot(root) {
  if (!root) return null

  syncSequenceEditorStepInputsFromDom(root)

  const title = root.querySelector('[data-sequence-editor-target="titleInput"]')?.value ?? ""
  const intent = root.querySelector('[data-sequence-editor-target="intentInput"]')?.value ?? ""
  const steps = readStepsFromRoot(root)
  const { defaultTitle, defaultIntent } = sequenceEditorDefaultsFromRoot(root)

  if (isSequenceEmptyForCopy({ title, intent, steps, defaultTitle, defaultIntent })) return null

  return buildSequencePayload({ title, intent, steps })
}

function buildBundlePipelineChildPayloadFromRow(row) {
  if (!row) return null

  const title = row.querySelector(".bundle-pipeline-child-title-input")?.value ?? ""
  const intent = row.querySelector(".bundle-pipeline-child-intent-input")?.value ?? ""
  const steps = readStepsFromRoot(row)

  if (isSequenceEmptyForCopy({ title, intent, steps })) return null

  return buildSequencePayload({ title, intent, steps })
}

/** Read bundle title and pipeline children as structured payload. */
export function buildBundleClipboardPayloadFromEditorRoot(mainEl) {
  if (!mainEl) return null

  const title =
    mainEl.querySelector(".bundle-pipeline-bundle-title-input")?.value ??
    mainEl.querySelector('[data-sequence-editor-target="titleInput"]')?.value ??
    ""

  const sequences = []
  mainEl.querySelectorAll('[data-editor-kind="bundle_pipeline_slot"]').forEach((row) => {
    const destroyed =
      row.querySelector('[data-sequence-editor-target="destroyInput"]')?.value === "true"
    if (destroyed) return

    const child = buildBundlePipelineChildPayloadFromRow(row)
    if (child) {
      sequences.push({
        title: child.title,
        intent: child.intent,
        steps: child.steps
      })
    }
  })

  const titlePlain = htmlToPlainText(title).trim()
  if (!titlePlain && sequences.length === 0) return null

  return buildBundlePayload({ title, sequences })
}

/**
 * Prefer live editor; fall back to server-rendered data-clipboard-payload dataset.
 * @param {{ editorRoot?: Element | null, datasetRaw?: string }} opts
 */
/** @param {Element | null | undefined} el @param {"sequence" | "bundle"} kind */
export function readClipboardPayloadDataset(el, kind = "sequence") {
  if (!el) return null
  const raw = el.getAttribute("data-clipboard-payload") ?? el.dataset?.clipboardPayload ?? null
  const parsed = parseCopyTextDataset(raw)
  if (!parsed || typeof parsed !== "object") return null
  return kind === "bundle" ? validateBundlePayload(parsed) : validateSequencePayload(parsed)
}

function parseSequencePayloadDataset(datasetRaw) {
  if (datasetRaw && typeof datasetRaw === "object") {
    return validateSequencePayload(datasetRaw)
  }
  const fromDataset = parseCopyTextDataset(datasetRaw)
  if (fromDataset && typeof fromDataset === "object") {
    return validateSequencePayload(fromDataset)
  }
  return null
}

export function resolveSequenceClipboardPayload({ editorRoot = null, datasetRaw = null } = {}) {
  const fromEditor = editorRoot ? buildSequenceClipboardPayloadFromEditorRoot(editorRoot) : null
  if (fromEditor) return fromEditor

  return parseSequencePayloadDataset(datasetRaw)
}

/**
 * @param {{ editorRoot?: Element | null, datasetRaw?: string }} opts
 */
export function resolveBundleClipboardPayload({ editorRoot = null, datasetRaw = null } = {}) {
  const fromEditor = editorRoot ? buildBundleClipboardPayloadFromEditorRoot(editorRoot) : null
  if (fromEditor) return fromEditor

  if (datasetRaw && typeof datasetRaw === "object") {
    return validateBundlePayload(datasetRaw)
  }

  const fromDataset = parseCopyTextDataset(datasetRaw)
  if (fromDataset && typeof fromDataset === "object") {
    return validateBundlePayload(fromDataset)
  }

  return null
}
