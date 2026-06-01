/**
 * Contract tests for sequence clipboard export (Node / CI).
 * MUST stay in sync with app/javascript/sequence_copy_text.js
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

import {
  buildSequenceCopyText,
  isCopyTextBlank,
  isSequenceEmptyForCopy,
  parseCopyTextDataset,
  resolveSequenceCopyText,
  SEQUENCE_DEFAULT_INTENT,
  SEQUENCE_DEFAULT_TITLE
} from "../../app/javascript/sequence_copy_text.js"

function assertEq(actual, expected, label) {
  if (actual !== expected) throw new Error(`${label}: expected ${JSON.stringify(expected)}, got ${JSON.stringify(actual)}`)
}

function assert(condition, label) {
  if (!condition) throw new Error(label)
}

{
  assertEq(buildSequenceCopyText({ title: "", intent: "", steps: [""] }), null, "empty sequence returns null")
  assert(isCopyTextBlank(null), "null is blank")
  assert(isCopyTextBlank("\n"), "newline-only is blank")
  assert(!isCopyTextBlank("1. step\n"), "numbered step is not blank")
}

{
  const text = buildSequenceCopyText({
    title: "My seq",
    intent: "Do the thing",
    steps: ["<p>First</p>", ""]
  })
  assert(text.includes("My seq"), "includes title")
  assert(text.includes("1. First"), "includes plain step")
}

{
  assert(
    isSequenceEmptyForCopy({
      title: SEQUENCE_DEFAULT_TITLE,
      intent: SEQUENCE_DEFAULT_INTENT,
      steps: [""]
    }),
    "defaults with empty step are empty for copy"
  )
}

{
  const serverText = "1. Saved step\n"
  const fromDataset = resolveSequenceCopyText({
    editorRoot: null,
    datasetRaw: JSON.stringify(serverText)
  })
  assertEq(fromDataset, serverText, "falls back to data-copy-text when editor missing")
}

{
  assertEq(parseCopyTextDataset(JSON.stringify("hello")), "hello", "parses JSON dataset")
  assertEq(parseCopyTextDataset(undefined), null, "missing dataset is null")
}

console.log("sequence_copy_text_contract_test.mjs: ok")
