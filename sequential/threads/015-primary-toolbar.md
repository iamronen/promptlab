---
id: primary-toolbar
kind: thread
title: Primary Toolbar
order: 15
legacy_public_id: 4OHKVfqq4TLZDXMhi89ErQ
parent: toolbar
---
# Primary Toolbar

<!-- seq:toolbar-section-project-tools -->
## Toolbar Section: Project Tools

intent: Contains tools for operating on the entire drawing
status: made
status_date: 2026-06-13
context: [ux-ui]
legacy_public_id: M1Ts212faDNDQs-BV0nAgg

1. An icon for reseting the drawing (lucide icon: square-power)
2. A toggle icon for opening a large panel with project contents information - structure & transformations (lucide icon: timeline)
3. A toggle icon for opening a large panel for debugging (lucide icon: bug)

<!-- seq:toolbar-section-transformations -->
## Toolbar Section: Transformations

intent: Shows the list of possible transformation and commit/reject controls
status: made
status_date: 2026-06-13
context: [ux-ui]
legacy_public_id: PXJn5cQKxXwY8VGYIOj9RQ

1. Contains the relevant transformations for the selected drawing object.
2. Move place icon (lucide icon: move)
3. Add place icon for adding a place to the canvas or to the selected drawing object  (lucide icon: map-pin-plus-inside)
4. Delete icon functionality is applied to whatever is active in the drawing-state (lucide icon: trash).
5. Rotate icon functionality is applied to whatever is selected in the drawing-state (lucide icon: rotate-cw).
6. The existing "Pending change" panel is represented as two icons on the right hand side of the transformations menu with commit and reject buttons.
7. A commit change icon (lucide icon: check, color: green)
8. A reject change icon (lucide icon: x, color: red)

<!-- seq:toolbar-section-view-controls -->
## Toolbar Section: View Controls

intent: Shows tools for navigating the canvas
status: made
status_date: 2026-06-13
context: [ux-ui]
legacy_public_id: Zz401pgG29ZNUfv9te2Agg

1. A reset view icon (lucide icon: crosshair)
2. A zoom in icon (lucide icon: zoom-in)
3. A zoom out icon (lucide icon: zoom-out)
4. A pan icon (lucide icon: hand).

<!-- seq:single-toolbar-to-primary-toolbar -->
## Single Toolbar to Primary Toolbar

intent: "Enhance and expand the toolbar to clearly address seletion on canvas, selection of transformation and transformation details"
status: made
status_date: 2026-06-13
context: [ux-ui]
legacy_public_id: 888fYoAcuU1c28HYellWog

1. The primary toolbar continues to house projects tools and view controls.
2. The primary toolbar continues to house the tools for selecting a transformation.
3. The primary toolbar transformations section always has an "Add place to canvas" (lucide icon: map-pinned)
4. The rest of the affordances in the primary toolbar depend on the selected target.
5. If no target is selected, then the target-tool has no tools (irrelevant tools should be hidden, not disabled) and instead shows a guidance message "Select something on the canvas".
6. If there is a selection target, then the guidance message is replaced by target-specific transformation tools.
7. If "move" is in the target-tool-set then it is the first (ftom the left) tool in the target-tools.
8. If "rotate" is in the target-tool-set then it comes after the "move" icon.
9. Move & Rotate are followed by additional target-specific tools.
10. If "delete" is in the target-tool-set then it is the last tool (to the right).
11. When a transformation tool is selected in the primary toolbar, a secondary toolbar is opened for that transformation.
12. When a transformation tool is selected in the primary toolbar and the secondary toolbar is opened, the selected transformation remains highlighed and the other transformation are disabled.
13. When the secondary toolbar is closed the transformation tools are re-enabled.

<!-- seq:tool-selection-panel -->
## Tool Selection Panel

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-15
legacy_public_id: G8v3LxtfmL0KOrd6ORcXhw

1. Prepare the primary toolbar to accept more add-tools without having to grow as morem tools are added.
2. Add a general "Add" button, after the "add place to canvas" button.  (lucide icon: plus).
3. Next to the general "Add" button add an up arrow to indicate that it opens a panel for selecting a tool.
4. Clicking the general "add" button opens a new floating panel above the primary toolbar.
5. The floating panel title is adaptive:  the title is add to <selected drawing object type> (place/line/repeater/ etc.).
6. The floating panel has a close control in the right corner (closes with keyboard "esc).
7. The floating panel body has a list of available additions based on the the selection target.
8. Each addition option has an icon and a name.
9. When an add tool it selected from the panel (by clicking on the icon/name), the add tool selection panel closes and the relevant secondary toolbar appears.
10. Initially the available add tools are for places: add line and add related place.
11. For add related place use lucide icon: map-pin
12. For add line-segment use lucide icon: minus
13. There are currently no add tools for lines.
14. When there are no add tools., the generall add button should be disabled.

<!-- seq:introduce-settings-panel -->
## Introduce Settings Panel

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-19
legacy_public_id: TVR29J-e4O-WbNOgrhvxeQ

1. Add a settings icon (first on the left) to the primary toolbar (lucide icon: settings)
2. Add to it an upward pointing chevron to indicate that opens a floating panel above the primary toolbar (same pattern as the panel that displays add capabilities).
3. The title of the panel is "Settings"
4. Add to the panel it an affordance for displaying relationships for the selected object (use a switch pattern: off = hide relationships, on = show relationships, default on, label: Show place relationships.).
5. Add to the panel an affordance for selecting color mode (whitescreen / blueprint). Use a select drop down with the label Canvas color and the options are Blue & White (default blue).
6. Remove the show/hide relationships button (and the unique logic created for it) from the primary toolbar.

<!-- seq:introduce-drawing-panl -->
## Introduce Drawing Panl

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-20
legacy_public_id: vUn8ibglrjYb_GS8BrqHyA

1. Add a document icon to the primary toolbar (to the right of the settings icons)  - lucide icon: file-image.
2. Add to it an upward pointing chevron to indicate that opens a floating 
   panel above the primary toolbar (same pattern as the settings panel).
3. Add to the panel a "Reset Canvas" button.
4. Remove the reset button from the primary panel.
5. Add to the panel a "Show Timeline" button which opens the transformations panel.
6. Remove the dedicated  "transformations & timeline" icon from the primary toolbar.
7. Add to the panel a "Debug" button which opens the debug panel.
8. Remove ethe dedicated "debug" icon from the primary toolbar.

<!-- seq:stabilize-the-transformations-section -->
## Stabilize the Transformations section

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-20
legacy_public_id: W3r3gMTBQIjqdFwM1tTdng

1. Currently the tools section feels unstable (icons disappear, guide text is displayed if no drawing object it selected).
2. Instead of hiding and revealing buttons, always show all the buttons but only enable the relevant ones.
3. Move the "Add place on Canvas" tool into the general "Add" tool (but only show it when the canvas is the selected target).
4. Conslidate the transformations into 3 visible icons: edit, rotate, delete.
5. Edit = movePlace, modifyLineSegment, modifyCircularField,
6. Rotate = rotatePlace, rotateCircularField
7. Delete = deletePlace, deleteLineSegment, deleteCircularField

<!-- seq:introduce-undo-redo -->
## Introduce Undo & Redo

bundle: introduce-undo-redo
intent: Define one clear sentence for the sequence intent.
context: [vision]
legacy_public_id: u-I9FJt2x-53W-QTmvwpAQ

1. The transformation log is the infrastructure for undo and redo. Each committed transformation is an append-only log entry; undo/redo navigates that log while also inverting or re-applying drawing state (places, lines, circles, page).
2. The applied branch is the set of transformation log entries that are not soft-deleted, ordered by sequence. This is the current committed history the drawing reflects.
3. Undo is a step movement back in time on the transformation log that soft-deletes log entries.
4. The redo stack is the contiguous suffix of transformation log entries that are soft-deleted by undo, immediately above the applied branch. These entries are reverted in history but still available for redo until branch-cut or hard reset.
5. Redo is a step forward in time on the transformation log.
6. Branch-cutting occurs if the user commits a new transformation after one or more undos.
7. Add undo adn redo icons to the project-section of the primary toolbar, to the left of the drawing settings icon.
8. The undo button is first and should be disabled if there are no transformation to undo (lucide icon: undo-2).
9. The redo button is to the right of the undo button and should be disable if there are no reverted transformations (lucide icon: redo-2).

<!-- seq:maintaining-gesture-wholeness -->
## Maintaining Gesture Wholeness

bundle: introduce-undo-redo
intent: Define one clear sentence for the sequence intent.
context: [ux-ui]
legacy_public_id: _ua_SBqWbfI8KUy85SpgBQ

1. Movement backward and forward on the transformation log must preserve gesture wholeness. Entries sharing a gestureId behave as a single logical step.
2. If the last applied transformation (the head of the applied branch) belongs to a gesture, undo must invert and soft-delete the entire gesture — all entries with that gestureId, in reverse step order.
3. If the first entry in the redo stack belongs to a gesture, redo must restore and re-apply the entire gesture — all entries with that gestureId, in forward step order.

<!-- seq:branch-cutting -->
## Branch Cutting

bundle: introduce-undo-redo
intent: Define one clear sentence for the sequence intent.
context: [information-architecture]
legacy_public_id: 0TOVEPUvJn8NK15NauZ5wQ

1. Hard-delete all transformation log entries in the redo stack (soft-deleted suffix).
2. Hard-delete drawing objects that are redo artifacts: entities that are 
   currently soft-deleted, were created by transforms in the purged redo 
   stack (addPlace, addRelatedPlace, addPlaceOnCircularField, 
   addLineSegment, addCircularField, and lazy-add gestures), and are not 
   soft-deleted as part of the current applied drawing.
3. Then record and apply the new transformation.
4. Branching is not user-facing for now; hard-delete is intentional. Revisit if branching becomes part of the UX.
5. Do not hard-delete soft-deleted drawing objects that belong to the applied branch — e.g. places/lines/circles deleted by an applied deletePlace, deleteLineSegment, or deleteCircularField transform. Those remain soft-deleted as part of current drawing truth.

<!-- seq:drawing-state -->
## Drawing State

bundle: introduce-undo-redo
intent: Define one clear sentence for the sequence intent.
context: [information-architecture]
legacy_public_id: 8mkIj3KUkaE1yignmPsTJQ

1. Undo and redo must invert/re-apply drawing entities, not only mark the log. The log records intent; places, lines, circles, and page dimensions are mutated separately.
2. Use the existing soft-delete mechanism for drawing objects when inversion requires it (e.g. undo of an add soft-deletes the created entity, with cascade where commit already cascades). Undo of a delete restores (un-soft-deletes) entities. Undo/redo of move, rotate, and modify operations update properties without necessarily soft-deleting entities.
3. Delete payloads at commit time must record enough information to restore on undo and to identify applied deletes on branch cut (e.g. cascade-deleted place, line, and circle ids). Payload completeness is load-bearing for both undo and purge logic.

<!-- seq:integrate-drawing-tool-settings -->
## Integrate Drawing tool & Settings

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-26
legacy_public_id: iCJNrlygNVU2D1yAhA58gA

1. Currently the primary toolbar has two separate settings tools: drawing & settings.
2. Each one opens a separate panel.
3. Integrate them into one icon and one panel.
4. Use the settings icon and place it on the far left (where the drawing icon is currently).
5. It should have an up chevron and open a unified panel.
6. The panel should be positioned above the settings icon (the left edge of the panel should align with the left edge of the primary toolbar).
7. The panel should contain the items in the following order.
8. The first item should be "Reset Drawing"
9. Then "show guidance".
10. Then "show place relationships".
11. Then "Canvas Color."
12. Then a horizontal separator.
13. Then "Show timeline"
14. Then "Debug"

<!-- seq:transform-hide-guides-into-preview-drawing -->
## Transform "Hide Guides" into "Preview Drawing"

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-26
legacy_public_id: 6hPyXMiIWN8W3DVa7HHXmA

1. Currently the primary toolbar has toggle button for showing/hiding guides.
2. Change the functionality into preview the drawing (=hiding the guides).
3. Change the icon to lucide icon: image.
4. Move to the icon to the right of the settings icon.
5. Make its default state off = guides are showm.
6. When toggled on hte icon should be highlighted and the guides in the drawing should be hidden.

<!-- seq:just-one-add -->
## Just One Add

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-28
legacy_public_id: agh4pqECTgY-6ekJ-JfNaw

1. Currently, when the canvas is selected, there is only one relevant drawing operation: add place to canvas.
2. This makes the "General Add" interaction (the button and the panel) redundant: it obscures the available operations and requires two clicks to do what could be achieved with one.
3. Employ a new rule that when there is only one add interaction, that interaction should replace the general add button in the primary toolbar.
4. The general add icon should be removed.
5. In its place should appear the icon for the one add operation.
6. For example, when the canvas is selected the general add icon is replaced by the add place to canvas icon.

<!-- seq:always-show-global-add-icon-and-panel -->
## Always show global add-icon and panel

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-04
legacy_public_id: 0tGpXNAQhO1JNto49dzL_g

1. Undo the"just one add" directive.
2. The global add icon constantly lets users know "here you can find things to add".
3. Whenever adding is possible, that icon should be visible.
4. That message is undermined when the icon disappears and is replaced by other icons which are not clearly associated with the "add" narrative.

<!-- seq:remove-settings-from-primary-toolbar -->
## Remove Settings from Primary Toolbar

intent: Simplify and clean up in preparation for release.
status: made
status_date: 2026-07-10
legacy_public_id: CC6kkLrj5JQIXyVjeNpkUw

1. Create a keyboard shortcut ctrl+shift+t to open the timeline.
2. Create a keyboard shortcut ctrl+shift+u to open the debug window.
3. Hide the settings button in the primary toolbar (we may bring it back in the future).
4. For now this means the settings panel is inaccessible.
5. Keep the default color scheme: blueprint.
6. Add to the primary toolbar (in the left most position) the button for resetting the canvas.

<!-- seq:introduce-document-panel -->
## Introduce Document Panel

intent: Update the primary toolbar to include a panel of drawing related tools
status: made
status_date: 2026-07-19
legacy_public_id: djzQ5ard9tPx9LGG-5xOeA

1. Change the preview icon to lucide icon: eye
2. Add a new drawing tools icon, first on the left of the primary toolbar, use lucide icon: image.
3. Add to the drawing tools icon a down-facing chevron.
4. When the drawing tools icon is clicked, open a panel underneath the primary toolbar.
5. The panel is aligned to the left of the primary toolbar.
6. The panel does not have a title or a close control. When the panel is open the mouse is clicked somewhere else, close the panel.
7. The panel body has a list of tools, each of which has an icon and a title.
8. The firs item is titled "Save as SVG" using lucide icon: image-down (not yet wired to any activity).
9. The second item is titled "Save as JPG" using lucide icon: image-down (not yet wired to any activity).
10. The third item is the reset drawing tool titled "Clear canvas" using lucide icon: power.

<!-- seq:zoom-in-to-selected-drawing-object -->
## Zoom in to selected drawing object

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-23
context: [ux-ui]
legacy_public_id: 6iVkaMzHg7_OZBvVnTjr9A

1. In the primary toolbar, to the right of the "zoom to fit" icon
2. Add an icon that zooms into the selected drawing object (lucide icon: locate-fixed)
3. The icon is only enabled when something other then the canvas is selected.
4. The zoom in frame should contain the influence field of the parent of the selected drawing object (unless the selected drawing object is a place on a canvas).
5. If zoom to selection has already happened and the icon is clicked again, zoom in to just the selected target influence field (within the parent influence feld).
6. If zoomed in to just the selected influence field, and the button is clicked zoom out to include the parent influence field.
7. The outcome: when used, the zoom to selected drawing object toggles between selected only influence field & parent influence field.
