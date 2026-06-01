/**
 * Fabric workspace URL sync: weave_thread only, never open_threads.
 * Used by thread-workspace#syncWeaveThreadParam in fabric mode.
 * Node contract mirror: test/javascript/thread_workspace_fabric_sync_contract_test.mjs
 * @param {string} curHref full current location (pathname + search)
 * @param {string | number} threadId
 * @returns {{ next: string, changed: boolean }}
 */
export function buildFabricWeaveThreadSyncUrl(curHref, threadId) {
  const base = curHref.startsWith("http") ? curHref : `http://local${curHref}`
  const url = new URL(base)
  url.searchParams.delete("open_threads")
  url.searchParams.set("weave_thread", String(threadId))
  url.searchParams.delete("thread_partner")

  const next = `${url.pathname}${url.search}`
  const cur = curHref.startsWith("http")
    ? `${new URL(curHref).pathname}${new URL(curHref).search}`
    : curHref

  return { next, changed: next !== cur }
}
