---
id: data-flows
kind: thread
title: Data Flows
order: 6
legacy_public_id: -9l3sJM7rieV-GImCXeL0Q
parent: operations
---
# Data Flows

<!-- seq:read-flow -->
## Read Flow

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-13
context: [functional-architecture]
legacy_public_id: l2nUoStV_j4s2T8ySjbd7A

1. `drawing-state` exposes current persisted drawing.
2. `interaction-state` exposes current transient state.
3. `canvas` reads both.
4. `inspector` reads both.
5. UI is always a projection of these two sources.

<!-- seq:write-flow-initiate -->
## Write Flow Initiate

bundle: write-flow-initiate
intent: Define one clear sentence for the sequence intent.
context: [ux-ui]
legacy_public_id: Lxjil18EmRgraucPrlVinQ

1. A user action starts in `canvas` or `inspector`.
2. The action updates `interaction-state` first.
3. The user can choose to either commit or reject.

<!-- seq:write-commit -->
## Write Commit

bundle: write-flow-initiate
intent: Define one clear sentence for the sequence intent.
context: [functional-architecture]
legacy_public_id: S2oJ0rm7p6__Um-gdRyrqg

1. One concrete function in `drawing-ops` is called
2. `drawing-ops` mutates `drawing-state`
3. `drawing-ops` records a transformation
4. `interaction-state` clears the draft

<!-- seq:write-reject -->
## Write reject

bundle: write-flow-initiate
intent: Define one clear sentence for the sequence intent.
context: [functional-architecture]
legacy_public_id: Jd10dCmXjzkj4f9a-fX4hg

1. `interaction-state` clears the draft
2. `drawing-state` remains unchanged

<!-- seq:rendering-flow -->
## Rendering Flow

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-13
context: [drawing-rendering]
legacy_public_id: a0d4yWr162fgYVEDbE_sUQ

1. `drawing-state` + `interaction-state` -> `canvas`
2. `drawing-state` + `interaction-state` -> `inspector`

<!-- seq:guidance-flow -->
## Guidance Flow

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-13
context: [ux-ui]
legacy_public_id: 6xI2Dko8zd0ISSdVebO-lw

1. The user must always be able to answer what is currently selected and being transformed
2. The user must always be able to answer what actions are valid next
3. let `canvas` provide spatial affordances
4. let `inspector` or controls provide explicit next-step guidance
5. avoid adding a dedicated guide subsystem unless the simpler arrangement becomes unclear
