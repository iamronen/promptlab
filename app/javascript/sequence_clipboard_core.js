export const SEQUENCE_SENTINEL = "---PROMPTLAB_SEQUENCE_V1---"
export const BUNDLE_SENTINEL = "---PROMPTLAB_BUNDLE_V1---"
export const CLIPBOARD_STORAGE_KEY = "promptlab:clipboard"
export const CLIPBOARD_STORED_EVENT = "promptlab:clipboard-stored"
export const CLIPBOARD_VERSION = 1

/** @type {{ kind: string, payload: object, text: string } | null} */
let memoryClipboardEntry = null

function normalizeSteps(steps) {
  return steps.map((content) => ({ content: String(content ?? "") }))
}

/** @param {Record<string, unknown>} payload */
export function buildSequenceClipboardText(payload) {
  return `${SEQUENCE_SENTINEL}\n${JSON.stringify(payload)}`
}

/** @param {Record<string, unknown>} payload */
export function buildBundleClipboardText(payload) {
  return `${BUNDLE_SENTINEL}\n${JSON.stringify(payload)}`
}

/** @param {{ title: string, intent: string, steps: { content: string }[] }} body */
export function buildSequencePayload({ title, intent, steps }) {
  return {
    v: CLIPBOARD_VERSION,
    kind: "sequence",
    title: String(title ?? ""),
    intent: String(intent ?? ""),
    steps: normalizeSteps(steps.map((s) => (typeof s === "string" ? s : s?.content ?? "")))
  }
}

/** @param {{ title: string, sequences: { title: string, intent: string, steps: { content: string }[] | string[] }[] }} body */
export function buildBundlePayload({ title, sequences }) {
  return {
    v: CLIPBOARD_VERSION,
    kind: "bundle",
    title: String(title ?? ""),
    sequences: sequences.map((seq) =>
      buildSequencePayload({
        title: seq.title,
        intent: seq.intent,
        steps: Array.isArray(seq.steps)
          ? seq.steps.map((s) => (typeof s === "string" ? s : s?.content ?? ""))
          : []
      })
    ).map(({ title: t, intent, steps }) => ({ title: t, intent, steps }))
  }
}

export function validateSequencePayload(payload) {
  if (!payload || payload.v !== CLIPBOARD_VERSION || payload.kind !== "sequence") return null
  if (typeof payload.title !== "string" || typeof payload.intent !== "string") return null
  if (!Array.isArray(payload.steps)) return null
  if (!payload.steps.every((s) => s && typeof s.content === "string")) return null
  return payload
}

export function validateBundlePayload(payload) {
  if (!payload || payload.v !== CLIPBOARD_VERSION || payload.kind !== "bundle") return null
  if (typeof payload.title !== "string") return null
  if (!Array.isArray(payload.sequences)) return null
  const sequences = payload.sequences
    .map((seq) =>
      validateSequencePayload({
        v: CLIPBOARD_VERSION,
        kind: "sequence",
        title: seq?.title,
        intent: seq?.intent,
        steps: seq?.steps
      })
    )
    .filter(Boolean)
  if (sequences.length !== payload.sequences.length) return null
  return { ...payload, sequences }
}

function extractJsonAfterSentinel(text, sentinel) {
  const idx = text.lastIndexOf(sentinel)
  if (idx === -1) return null
  return text.slice(idx + sentinel.length).trim()
}

/**
 * Parse clipboard text into { kind, payload } or null.
 * @param {string | null | undefined} text
 */
export function parseClipboardPayload(text) {
  if (text == null || String(text).trim() === "") return null

  const str = String(text)
  if (str.includes(SEQUENCE_SENTINEL)) {
    const json = extractJsonAfterSentinel(str, SEQUENCE_SENTINEL)
    if (!json) return null
    try {
      const payload = validateSequencePayload(JSON.parse(json))
      return payload ? { kind: "sequence", payload } : null
    } catch (_err) {
      return null
    }
  }

  if (str.includes(BUNDLE_SENTINEL)) {
    const json = extractJsonAfterSentinel(str, BUNDLE_SENTINEL)
    if (!json) return null
    try {
      const payload = validateBundlePayload(JSON.parse(json))
      return payload ? { kind: "bundle", payload } : null
    } catch (_err) {
      return null
    }
  }

  return null
}

/** @param {{ kind: string, payload: object, text: string }} entry */
export function storeClipboardEntry(entry) {
  memoryClipboardEntry = entry
  try {
    localStorage.setItem(CLIPBOARD_STORAGE_KEY, JSON.stringify(entry))
  } catch (_err) {
    /* localStorage may be blocked; memory fallback keeps paste menus working in-tab */
  }
}

function normalizeStoredClipboardEntry(entry) {
  if (!entry?.kind || !entry?.payload) return null

  const payload =
    entry.kind === "sequence"
      ? validateSequencePayload(entry.payload)
      : entry.kind === "bundle"
        ? validateBundlePayload(entry.payload)
        : null
  if (!payload) return null

  const text =
    typeof entry.text === "string" && entry.text.trim() !== ""
      ? entry.text
      : entry.kind === "sequence"
        ? buildSequenceClipboardText(payload)
        : buildBundleClipboardText(payload)

  return { kind: entry.kind, payload, text }
}

/** @returns {{ kind: string, payload: object, text: string } | null} */
export function readStoredClipboardEntry() {
  try {
    const raw = localStorage.getItem(CLIPBOARD_STORAGE_KEY)
    if (raw) {
      const fromStorage = normalizeStoredClipboardEntry(JSON.parse(raw))
      if (fromStorage) {
        memoryClipboardEntry = fromStorage
        return fromStorage
      }
    }
  } catch (_err) {
    /* fall through to memory */
  }

  return normalizeStoredClipboardEntry(memoryClipboardEntry)
}

export async function resolveClipboardPayload() {
  const stored = readStoredClipboardEntry()
  if (stored) return stored

  try {
    const text = await navigator.clipboard.readText()
    const parsed = parseClipboardPayload(text)
    if (!parsed) return null
    return { kind: parsed.kind, payload: parsed.payload, text }
  } catch (_err) {
    return null
  }
}

function notifyClipboardStored(kind) {
  document.dispatchEvent(new CustomEvent(CLIPBOARD_STORED_EVENT, { detail: { kind } }))
}

/** Write structured sequence clipboard and persist for menu gating. */
export async function copySequencePayloadToClipboard(payload) {
  const text = buildSequenceClipboardText(payload)
  storeClipboardEntry({ kind: "sequence", payload, text })
  notifyClipboardStored("sequence")
  try {
    await navigator.clipboard.writeText(text)
  } catch (_err) {
    /* localStorage is enough for paste menus in this tab */
  }
}

/** Write structured bundle clipboard and persist for menu gating. */
export async function copyBundlePayloadToClipboard(payload) {
  const text = buildBundleClipboardText(payload)
  storeClipboardEntry({ kind: "bundle", payload, text })
  notifyClipboardStored("bundle")
  try {
    await navigator.clipboard.writeText(text)
  } catch (_err) {
    /* localStorage is enough for paste menus in this tab */
  }
}
