/**
 * Contract tests for Fabric weave_thread URL sync (Node / CI).
 * MUST stay in sync with app/javascript/thread_workspace_fabric_sync.js
 */

import { buildFabricWeaveThreadSyncUrl } from "../../app/javascript/thread_workspace_fabric_sync.js"

function assertEq(actual, expected, label) {
  if (actual !== expected) throw new Error(`${label}: expected ${expected}, got ${actual}`)
}

function assert(condition, label) {
  if (!condition) throw new Error(label)
}

{
  const cur = "/projects/1/sequences/2/edit?weave_thread=123&workspace_mode=fabric"
  const { next, changed } = buildFabricWeaveThreadSyncUrl(cur, 123)
  assertEq(next, cur, "same weave_thread is no-op url")
  assert(!changed, "same weave_thread should not change")
}

{
  const cur = "/projects/1/sequences/2/edit?weave_thread=123&workspace_mode=fabric"
  const { next, changed } = buildFabricWeaveThreadSyncUrl(cur, 456)
  assert(changed, "different weave_thread should change")
  assert(!next.includes("open_threads"), "fabric sync must not add open_threads")
  assert(next.includes("weave_thread=456"), "fabric sync sets weave_thread")
  assert(next.includes("workspace_mode=fabric"), "fabric sync preserves other params")
}

{
  const cur = "/projects/1/sequences/2/edit?weave_thread=123&open_threads=123&workspace_mode=fabric"
  const { next, changed } = buildFabricWeaveThreadSyncUrl(cur, 123)
  assert(changed, "removing open_threads should count as changed")
  assert(!next.includes("open_threads"), "fabric sync strips open_threads")
}

console.log("thread_workspace_fabric_sync_contract_test.mjs: ok")
