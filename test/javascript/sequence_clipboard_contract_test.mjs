/**
 * Contract tests for structured sequence/bundle clipboard payloads.
 * MUST stay in sync with app/javascript/sequence_clipboard.js
 */

globalThis.document = {
  createElement() {
    return {
      innerHTML: "",
      get innerText() {
        return this.innerHTML.replace(/<[^>]+>/g, "").replace(/&nbsp;/g, " ")
      }
    }
  }
}

globalThis.localStorage = {
  _data: {},
  setItem(k, v) {
    this._data[k] = v
  },
  getItem(k) {
    return this._data[k] ?? null
  }
}

import {
  BUNDLE_SENTINEL,
  CLIPBOARD_STORAGE_KEY,
  SEQUENCE_SENTINEL,
  buildBundleClipboardText,
  buildBundlePayload,
  buildSequenceClipboardText,
  buildSequencePayload,
  parseClipboardPayload,
  readStoredClipboardEntry,
  storeClipboardEntry
} from "../../app/javascript/sequence_clipboard_core.js"

function assert(condition, label) {
  if (!condition) throw new Error(label)
}

function assertEq(actual, expected, label) {
  if (actual !== expected) throw new Error(`${label}: expected ${JSON.stringify(expected)}, got ${JSON.stringify(actual)}`)
}

{
  const payload = buildSequencePayload({
    title: "T",
    intent: "I",
    steps: ["<p>One</p>"]
  })
  const text = buildSequenceClipboardText(payload)
  assert(text.startsWith(SEQUENCE_SENTINEL), "sequence text has sentinel")
  const parsed = parseClipboardPayload(text)
  assert(parsed?.kind === "sequence", "parses sequence kind")
  assert(parsed?.payload?.title === "T", "parses title")
}

{
  const payload = buildBundlePayload({
    title: "Bundle",
    sequences: [{ title: "S", intent: "I", steps: ["A"] }]
  })
  const text = buildBundleClipboardText(payload)
  assert(text.startsWith(BUNDLE_SENTINEL), "bundle text has sentinel")
  const parsed = parseClipboardPayload(text)
  assert(parsed?.kind === "bundle", "parses bundle kind")
  assert(parsed?.payload?.sequences?.length === 1, "parses child sequences")
}

{
  assertEq(parseClipboardPayload("hello world"), null, "plain text is null")
}

{
  const payload = buildSequencePayload({ title: "X", intent: "Y", steps: ["Z"] })
  const text = buildSequenceClipboardText(payload)
  storeClipboardEntry({ kind: "sequence", payload, text })
  const stored = readStoredClipboardEntry()
  assert(stored?.kind === "sequence", "stored entry round-trips")
  assert(stored?.payload?.title === "X", "stored payload title")
  assertEq(localStorage.getItem(CLIPBOARD_STORAGE_KEY) != null, true, "writes storage key")
}

{
  localStorage._data = {}
  const originalSetItem = localStorage.setItem.bind(localStorage)
  localStorage.setItem = () => {
    throw new Error("blocked")
  }
  const payload = buildSequencePayload({ title: "Mem", intent: "I", steps: ["A"] })
  const text = buildSequenceClipboardText(payload)
  storeClipboardEntry({ kind: "sequence", payload, text })
  const stored = readStoredClipboardEntry()
  assert(stored?.kind === "sequence", "memory fallback round-trips when localStorage blocked")
  assert(stored?.payload?.title === "Mem", "memory fallback payload title")
  localStorage.setItem = originalSetItem
}

console.log("sequence_clipboard_contract_test.mjs: ok")
