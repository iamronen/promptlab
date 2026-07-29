---
id: universal-secondary-toolbar
kind: thread
title: Universal Secondary Toolbar
order: 17
legacy_public_id: O8Ru50bhwDTzueJBOsOnAw
parent: secondary-toolbar
---
# Universal Secondary Toolbar

<!-- seq:move-primary-controls-into-secondary-toolbar -->
## Move primary controls into secondary toolbar

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-04
legacy_public_id: A5bczZ_MBWJB0vg9JUxmdw

1. Currently the secondary toolbar has a title and a body.
2. Transform it into three parts: title (exists), tools (new) & options (currently the body).
3. Move the add, move, rotate & delete controls from the primary toolbar to the new tools section in the secondary toolbar.
4. Place them in the order: add, move, rotate, delete.
5. The tool icons in the secondary toolbar should always be vertically centered within the secondary toolbar.
6. Remove the directive that collapses the add panel, when it has only one add tool, into a single add action.
7. This should result in the general "add" icon (seedling) always appearing in the secondary toolbar and the add panel always appearing, even if it only has one tool in it.
8. Remove the "resize circle" icon from the primary toolbar.

<!-- seq:primary-toolbar-on-top-secondary-on-the-bottom -->
## Primary toolbar on top, secondary on the bottom

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-04
legacy_public_id: I6c8yNDpiuNVwspXWmGXig

1. Move the primary toolbar to the top of the viewpane (still centered).
2. Leave the secondary toolbar at the bottom of the viewpane (where the primary toolbar was).
3. When fully zoomed out, maintain spacing between the two toolbars and the drawing canvas.

<!-- seq:discern-between-circle-types -->
## Discern between circle types

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-05
legacy_public_id: LDwlafEUU8ZC2mgVDNNjFQ

1. In the secondary toolbar title discern between circle types.
2. For center-anchored circles: "Circle (from center)"
3. For rim-anchored circles: "Circle (from edge)"
4. For bending circles: "Bending Circle"

<!-- seq:enhancement-to-general-add-panel -->
## Enhancement to General Add Panel

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-13
legacy_public_id: rIdWROgFQOONS-6M2V-Clg

1. In the add panel remove the header with the title and the close control.
2. When the panel is open, clicking outside of it should close it.
3. The panel should be placed above the secondary toolbar (with a bit of vertical spacing between the two).
4. The panel width should be the same width as the secondary toolbar.
5. The panel should be horizontally aligned with the secondary toolbar (they should look like two stacked containers).
