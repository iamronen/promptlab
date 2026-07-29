---
id: toolbar
kind: thread
title: Toolbar
order: 14
legacy_public_id: EkZsoq3tkESNaNA1e4cRiw
parent: stage-3-clean-canvas
---
# Toolbar

<!-- seq:toolbar-contents -->
## Toolbar Contents

intent: Change the layout into a canvas first application without sidebar.
status: made
status_date: 2026-06-13
context: [ux-ui]
legacy_public_id: Axxzt2soKfm9oDicd4e0Ag

1. The toolbar is divided into sections by vertical lines.
2. The left most section is a project tools section.
3. The middle section is the transformation menu.
4. The right section is the view-controls section.

<!-- seq:toolbar-visual-design -->
## Toolbar Visual Design

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-13
context: [ux-ui]
legacy_public_id: y_pal_LHSz2hHavplfLVqQ

1. Inspiration: figma toolbar.
2. Position: center bottom of the screen (with a bit of padding from the bottom of the screen).
3. Appearance: floating on top of the canvas.
4. Icons: lucide icons, size: 24px, stroke width: 1px.

<!-- seq:primary-secondary-toolbar -->
## Primary/Secondary Toolbar

intent: "Enhance and expand the toolbar to clearly address seletion on canvas, selection of transformation and transformation details"
status: made
status_date: 2026-06-13
context: [ux-ui]
legacy_public_id: FtNZC8MHvuHZqG1_MX9M4Q

1. The current toolbar houses project tools, transformation tools and view controls.
2. It needs to be split into a primary and a secondary toolbar.
3. The primary toolbar continues to house projects tools and view controls.
4. The "transformation tools" needs to be expanded to discern between two: tools for selecting a transformation and tools for the selected transformation.
5. The primary toolbar continues to house the tools for selecting a transformation.
6. A new secondary toolbar houses tools for the selected transformation.

### Linked Threads

- [@thread:primary-toolbar](./015-primary-toolbar.md)
- [@thread:secondary-toolbar](./016-secondary-toolbar.md)

