---
id: operation-architecture-elements
kind: thread
title: Operation Architecture Elements
order: 5
legacy_public_id: l-j4oV1rCUt4KfrFoSbZQQ
parent: operations
---
# Operation Architecture Elements

<!-- seq:drawing-state-contents -->
## Drawing State Contents

bundle: drawing-state
intent: Define one clear sentence for the sequence intent.
context: [information-architecture]
legacy_public_id: pcZv25mHoZuaW4M1wy7ZvQ

1. Places
2. Connections
3. Organizers
4. Transformation Historu

<!-- seq:drawing-state-responsibilities -->
## Drawing State Responsibilities

bundle: drawing-state
intent: Define one clear sentence for the sequence intent.
context: [functional-architecture]
legacy_public_id: RBEfDFs6zO_jzu7OX1RX0g

1. Load and save drawing state
2. Expose direct reads and direct writes on concrete data

<!-- seq:drawing-state-excludes -->
## Drawing State Excludes

bundle: drawing-state
intent: Things the drawing state must not contain
context: [functional-architecture]
legacy_public_id: oP6SWT50YJo3ipy_lPR3_w

1. UI logic
2. Geometry logic
3. Interaction gesture handling

<!-- seq:drawing-operation-examples -->
## Drawing Operation Examples

bundle: drawing-operations
intent: Define one clear sentence for the sequence intent.
context: [vision]
legacy_public_id: pXOM-GJjPOIdDCeOOo48yA

1. addPlace
2. movePlace
3. rotatePlace
4. deletePlace
5. addConnection
6. splitConnection
7. addOrganizer
8. modifyOrganizer
9. deleteOrganizer

<!-- seq:drawing-operation-responsibilities -->
## Drawing Operation Responsibilities

bundle: drawing-operations
intent: Define one clear sentence for the sequence intent.
context: [functional-architecture]
legacy_public_id: 1vkP8nO8UqrGvZb4X9jyFA

1. Validate inputs
2. Mutate `drawing-state`
3. Append transformation history on commit

<!-- seq:drawing-operation-excludes -->
## Drawing Operation Excludes

bundle: drawing-operations
intent: Define one clear sentence for the sequence intent.
context: [functional-architecture]
legacy_public_id: cX1rCHLwiO0CGk0vOjACFg

1. Speculative command frameworks
2. Plugin registries
3. Generalized operation dispatch beyond current needs

<!-- seq:operation-state-includes -->
## Operation State Includes

bundle: operation-state
intent: Define one clear sentence for the sequence intent.
context: [information-architecture]
legacy_public_id: XQ9Luvs15kRpB2lxcm1i1g

1. Current selection
2. Current transform choice
3. Pending transformation change
4. Viewport state
5. Interaction mode flags

<!-- seq:operation-state-responsibilities -->
## Operation State Responsibilities

bundle: operation-state
intent: Define one clear sentence for the sequence intent.
context: [functional-architecture]
legacy_public_id: ioXZh1q8UpgVom8MPc910Q

1. Track what the user is doing right now
2. Keep draft state separate from persisted drawing state

<!-- seq:canvas-responsibilities -->
## Canvas Responsibilities

intent: Render the drawing and collect direct interaction
status: made
status_date: 2026-06-13
context: [information-architecture]
legacy_public_id: GyhUzZjMvUVU_5rwJB9i4A

1. Render persisted state
2. Render pending previews
3. Perform hit testing
4. Surface direct contextual affordances such as selection highlights and transformation handles when needed
5. Translate pointer and keyboard input into updates to `interaction-state` and calls to `drawing-ops`
6. Local geometry helpers can live next to the canvas

<!-- seq:inspector-contains -->
## Inspector Contains

bundle: inspector
intent: provide the non-canvas view of the same drawing
context: [ux-ui]
legacy_public_id: 3mXcuHR0HntAmnrqajRyiw

1. Object tree
2. History list
3. Controls

<!-- seq:inspector-responsibilities -->
## Inspector Responsibilities

bundle: inspector
intent: Define one clear sentence for the sequence intent.
context: [ux-ui]
legacy_public_id: lKPcKRAZ94hJlZ-98tX-0g

1. Display structure
2. Display history
3. Show the current action context and valid next steps
4. Expose selection, commit, reject, zoom, reset, and transform controls
