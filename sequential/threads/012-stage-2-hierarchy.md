---
id: stage-2-hierarchy
kind: thread
title: "Stage 2: Hierarchy"
order: 12
legacy_public_id: VPKlAQ1cClcJdHh34-OAqg
parent: genesis
---
# Stage 2: Hierarchy

<!-- seq:outcome-ogwrxo -->
## Outcome

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-13
context: [ux-ui]
legacy_public_id: oGwrxoSE-4LR0F-tFVImHw

1. add related places
2. show parent/child relationships
3. inspect a simple place list or tree

<!-- seq:add-9wb5x2 -->
## Add

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-13
context: [information-architecture]
legacy_public_id: 9Wb5X2YClh2QYGLGM_98Ig

1. `parentPlaceId`
2. `addRelatedPlace`
3. relationship highlighting
4. simple structure list

<!-- seq:enhance-connection-graph-infrastructure -->
## Enhance connection/graph infrastructure

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-28
context: [information-architecture]
legacy_public_id: xvw9UgMLA9AHqmGMAk0Kpw

1. Relationships are currently implied in multiple places (line-segments, rim-anchored circles, places on circles, etc.).
2. This deviates from the blueprint where "connections" were proposed.
3. Establish a systemic relationship vocabulary baed on hierarchy, connections & constraints.
4. Hierarchy - “this place belongs under that place” (parent/child).
5. Connection - “these two places are linked by a line you drew.”
6. Constraint - “this place is tied to this circle (or other structure) in a specific way, like rim or radius.”
7. Construct a unified relationship map (derived graph projection) to represent these relationships.
8. Test that existing relationships are correctly captured withi the unified map.

<!-- seq:implement-connections -->
## Implement Connections

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-28
legacy_public_id: FR3O7C61iFyB8niveUipkA

1. Implement connections to create a systemic and honest representation of linked places (that are not necessarily linked through a parent-child relationship.
2. Currently lines are implemented as a form of connection.
3. Currently circles are not implemented as a form of connection (even though sometimes they are).
4. A connection entity should differentiate between the two (indicate if it is bound to a line or a circle).
5. Enhance circles to discern between how they are defined.
6. Every circle needs to have a center place.
7. Every circle needs to have a derivation kind that indicates how the radius should be figured out (free drag, rim-anchored, radius-anchored, bend-at-line-end))
8. The result is that geometry is always derived (not stored).
9. Drawing gestures remained true to UX but generate relevant connections.
10. Transformation history should be updated to use the updated terms.
