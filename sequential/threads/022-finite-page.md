---
id: finite-page
kind: thread
title: Finite Page
order: 22
legacy_public_id: zZWOAakEmGJaLVAlrNs1Aw
parent: stage-3-clean-canvas
---
# Finite Page

<!-- seq:architecture -->
## Architecture

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-13
context: [drawing-rendering]
legacy_public_id: Vho_cuALOY4QMujiU6PpFQ

1. Page as a layer on existing stack - Not a new CanvasKit surface model; same viewport, same world coordinates for places.
2. World space stays open - Coordinates are not hard-capped in the type system; finiteness is behavioral (clamp + block interaction).
3. Page drawn in world space - White rect inside (translate & scale); desk around it on the full-screen surface.
4. Logic enforces limits - Pure functions (clampViewport, isPointinPage, etc.) at gesture/staging sites, not changes to CanvasKit or screenToWorld

<!-- seq:geometry -->
## Geometry

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-13
context: [drawing-rendering]
legacy_public_id: aVVRcrAdt3tSVNfLZGftOg

1. Top-left origin - (0, 0) is the upper-left corner; page extends in +x, +y.
2. Hard boundary outside page - No placing or interacting off the page (desk is non-drawing).

<!-- seq:zoom-pan -->
## Zoom & Pan

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-13
context: [ux-ui]
legacy_public_id: FH_KeQ41IzEOPzAgufRyUA

1. 100% = full page visible - Minimum zoom is fit-to-page; cannot zoom out further.
2. Pan only when zoomed in - At 100%, pan is disabled.
3. Pan clamped to page - When zoomed, cannot pan to reveal area beyond page edges.
4. Option A — Camera zoom (locked) - viewport.scale changes; page grows/shrinks on screen when zooming. Rejected fixed-frame / interior-window zoom where page pixel size stays constant.

<!-- seq:layout-chrome -->
## Layout & Chrome

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-13
context: [ux-ui]
legacy_public_id: FqSrRcu0SWLScaJxc4qdww

1. Page centered in viewpane at 100% - Horizontally centered in the content area above the toolbar (not vertically centered in the full window).
2. Toolbar stays screen-fixed - Keep today’s fixed bottom-4 left-1/2; do not anchor toolbar to the page rect.
3. At 100%: page above toolbar - Fit math reserves bottom chrome (ViewChrome) so the toolbar never covers the page at fit scale.
4. When zoomed in: toolbar may overlap page - Toolbar stays in the same screen position; page can grow/slide underneath; floating toolbar styling is acceptable.
5. Desk around the page - Off-page area is visible (distinct background), non-interactive, reinforces “paper on a desk” (~48px padding suggested on desktop).
