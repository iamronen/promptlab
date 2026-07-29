---
id: canvas
kind: thread
title: Canvas
order: 7
legacy_public_id: uwik1m4mY-QTsIvlCXHNiw
parent: genesis
---
# Canvas

<!-- seq:core-idea -->
## Core Idea

intent: The canvas is a surface renderer over explicit scene data.
context: [vision]
legacy_public_id: H73gW3A-qQH2OVI0V28LRQ

1. The canvas is a display layer on top of data the app already owns.
2. The app decides what exists on the canvas
3. The app decides what you clicked on
4. The app decides what order things are drawn in
5. The app decides when to redraw
6. The browser/DOM is not treated as the source of truth for shapes.

<!-- seq:coordinate-spaces -->
## Coordinate Spaces

intent: "Avoid a situation in which different parts of the app make up their own rules for coordinates, clicking, layering, and redrawing."
status: made
status_date: 2026-06-13
context: [drawing-rendering]
legacy_public_id: 5Mvo8UYB2uTLtILp4VAirg

1. World space - the real, saved positions of things (places, connections, organizers). Zoom does not change these.
2. Viewport space - world space after pan and zoom. This is what you actually see.
3. Screen space - raw mouse/touch positions on the screen.
4. Rule of thumb: convert mouse clicks from screen → world before deciding what was clicked.

### Linked Threads

- [@thread:coordinate-spaces](./008-coordinate-spaces.md)


<!-- seq:world-space -->
## World Space

intent: This is the canonical spatial model for the document - used for persisted document geometry
context: [vision]
legacy_public_id: 8bQKUYN83xFHgIf_IUzeVQ

1. place positions
2. connection geometry
3. organizer geometry

<!-- seq:viewport-space -->
## Viewport space

intent: World space after pan and zoom are applied.
legacy_public_id: FLjSY5bgky1JqVq-Wt5S2A

1. rendering transforms
2. view-dependent visibility

<!-- seq:screen-space -->
## Screen space

intent: Pointer and DOM event coordinates.
legacy_public_id: 66WlxlrUXXZTW9VG4FJArw

1. pointer events
2. DOM overlays
3. text/input overlays if needed later

<!-- seq:view-transform -->
## View transform

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-13
context: [drawing-rendering]
legacy_public_id: M_PxnwcdCE7vH9yoC0M_VQ

1. pointer coordinates are converted from screen space to world space before hit testing
2. rendering occurs in viewport space derived from world space plus the current viewport transform
3. world coordinates remain independent of current zoom level

<!-- seq:scene-model -->
## Scene model

bundle: scene-model
intent: The renderer should consume an explicit scene list derived from persisted document state.
context: [drawing-rendering]
legacy_public_id: lpQ0K9lOGv0PGLHeEG6kzA

1. Scene items do not have to be stored persistently. It is a runtime render model.
2. Initially this includes just places.

<!-- seq:deriving-scene-items -->
## Deriving Scene Items

bundle: scene-model
intent: What gets drawn.
context: [drawing-rendering]
legacy_public_id: wc-WDxHKhzYmAEq8u0k61w

1. The renderer gets a scene list — a temporary snapshot built from persisted document state and transient interaction state.
2. Persisted document state - has all the transformations that have been committed.
3. Transient interaction state - has information about temporary UI state (selection, transformation, etc.).
4. Each item has a type (place, connection, organizer, overlay), an ID, bounds, and a z-order (front/back).
5. Derived scene data must not become a hidden second source of truth.

<!-- seq:drawing-process -->
## Drawing Process

bundle: canvas-drawing
intent: Define one clear sentence for the sequence intent.
context: [drawing-rendering]
legacy_public_id: 03qAvlWH5U_CAGpAl6Kjkw

1. Initial redraw model: full-surface redraw on state change
2. It is simpler to reason about in early phases.
3. Avoids premature caching complexity
4. Later optimization may introduce additional capabilites (visibility culling, dirty-region redraw, cached layers).

<!-- seq:drawing-order -->
## Drawing Order

bundle: canvas-drawing
intent: "Start simple: redraw the whole canvas whenever something changes. No fancy partial updates or caching yet - only add those later if performance actually becomes a problem."
context: [drawing-rendering]
legacy_public_id: 2YhpPaGZkMdmnBExYdi2_Q

1. Organizers (background structure)
2. Connections
3. Places
4. Labels
5. Selection/hover highlights
6. Drag/transform previews
7. Marquee and other temporary overlays

<!-- seq:clicking-and-selecting -->
## Clicking and selecting

intent: Hit testing is explicit and app-owned
status: made
status_date: 2026-06-13
context: [drawing-rendering]
legacy_public_id: eRelP5-cwX_Bm2mTcYh3Wg

1. Use world coordinates
2. Use scene order and a fixed priority list, not “whatever the DOM happened to catch”

<!-- seq:selection-priorities -->
## Selection priorities

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-13
context: [ux-ui]
legacy_public_id: Ij9Qkv-3SsQy7hjnvYQFtQ

1. place (because they are the main interactive objects).
2. organizer (or its handle)
3. connection
4. empty canvas

<!-- seq:future-scene-index -->
## Future scene index

bundle: future-scene-index
intent: Define one clear sentence for the sequence intent.
context: [vision]
legacy_public_id: L_5R8kMSXERBqS-diJE9wQ

1. As the canvas grows the app may need to repeatedly need to address questions.
2. What did the user click?
3. What sits inside this drag-selection box?
4. Visibility queries: what is visible on screen right now?
5. What is drawn on top of what? (z-order traversal)

<!-- seq:scene-index -->
## Scene Index

bundle: future-scene-index
intent: A lookup table for the current canvas snapshot (like an index) used to find things quickly.
context: [vision]
legacy_public_id: HcA_6HhydHJyaCFnWLUhPA

1. “Give me the item with this ID”
2. “What’s visible in the current view?”
3. “What’s under the cursor?”
4. “What’s inside this rectangle?”

<!-- seq:scende-index-dos -->
## Scende Index Dos

bundle: future-scene-index
intent: Define one clear sentence for the sequence intent.
context: [vision]
legacy_public_id: NHUGftuX7H8lnaeC3BeWsw

1. Built from saved document data (derived, not authoritative on its own)
2. Read-only for rendering and interaction code
3. Separate from “who is allowed to change the document”

<!-- seq:scene-index-donts -->
## Scene Index Donts

bundle: future-scene-index
intent: Define one clear sentence for the sequence intent.
context: [vision]
legacy_public_id: IfTPQHU_Fj6JACBRmp40OA

1. The place where edits happen (“move this place” should not live here)
2. A general object system that secretly changes data
3. A replacement for drawing operations (the module that actually performs document changes)

<!-- seq:interaction-ownership-canvas -->
## Interaction Ownership: Canvas

bundle: interaction-ownership
intent: Define one clear sentence for the sequence intent.
context: [ux-ui]
legacy_public_id: 8hIPVSceIcnBtbdweBDd4A

1. pointer-to-world conversion
2. hit testing
3. drag handling
4. hover tracking
5. viewport gestures
6. rendering of transient previews

<!-- seq:interaction-ownership-inspector -->
## Interaction Ownership: Inspector

bundle: interaction-ownership
intent: Define one clear sentence for the sequence intent.
context: [ux-ui]
legacy_public_id: 87myNoDNl6sxcHssNBbXVw

1. forms
2. history list
3. selection controls
4. transform choice controls
