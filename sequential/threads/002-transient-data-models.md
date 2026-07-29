---
id: transient-data-models
kind: thread
title: Transient Data Models
order: 2
legacy_public_id: -ij66b7ijVgCDun7Yn4oCQ
parent: genesis
---
# Transient Data Models

<!-- seq:selection-state -->
## Selection State

intent: The primary elements of the transient information architecture
context: [vision]
legacy_public_id: IfOKujULHHmTTP4F1sGgQg

1. Holds the selected target
2. Holds the current transform choice

<!-- seq:pending-transformation-state -->
## Pending Transformation State

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-13
context: [functional-architecture]
legacy_public_id: GC7n89MsxQ8V106H2Yhsyg

1. draft mutation before commit or reject

<!-- seq:viewport-state -->
## Viewport State

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-13
context: [functional-architecture]
legacy_public_id: utot4Spn3RPZBzkBFbmYTg

1. scale (zoom level) - how many screen pixels correspond to one world unit
2. translation - pan offset: which part of world space appears at the top-left of the canvas.
3. interaction mode - what kind of canvas gesture is active right now?” — e.g. pan vs select vs zoom.

<!-- seq:pointer-and-gesture-state -->
## Pointer and gesture state

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-13
context: [functional-architecture]
legacy_public_id: 1BNfncf2YK-y485-OpUvMA

1. hover target
2. drag state
3. pinch state
4. marquee selection state
