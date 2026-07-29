---
id: stage-3-clean-canvas
kind: thread
title: "Stage 3: Clean Canvas"
order: 13
legacy_public_id: XbEpkmgvxy_tgpO0zpAbqA
parent: genesis
---
# Stage 3: Clean Canvas

<!-- seq:initiate-clean-zen-canvas-layout -->
## Initiate Clean "Zen" Canvas Layout

intent: Change the layout into a canvas first application without sidebar.
context: [vision]
legacy_public_id: aOYuDKqJc0ZR0J4QcxDbJQ

1. Remove the placeholder "Drawing DNA" panel.
2. Remove the drawing guide panel (it's contents will be moved into separate affordances)
3. Transform the application layout into a full screen (edge-to-edge of the view pane) application.
4. At the bottom center of the screen create a toolbar.
5. Some toolbar actions open large panels on top of the canvas.

### Linked Threads

- [@thread:large-panels](./018-large-panels.md)
- [@thread:toolbar](./014-toolbar.md)
- [@thread:canvas-interactions](./019-canvas-interactions.md)


<!-- seq:drawing-on-paper-experience -->
## Drawing on Paper Experience

intent: Create a finite canvas experience as if drawing on paper
context: [vision]
legacy_public_id: 1LRT4ZhyKrs9r694dIreiA

1. The drawing should feel bounded like a physical sheet, not an infinite plane.
2. The page size (eg: A4 proportions) should be persisted.
3. If a drawing grows big and a user feels cramped, they can increase the page size (analogous to zooming out on the infinite canvas.

### Linked Threads

- [@thread:finite-page](./022-finite-page.md)


<!-- seq:canvas-visual-styling -->
## Canvas Visual Styling

intent: "Create a single source of truth, directly editable place for canvas styling in the code base."
status: made
status_date: 2026-06-13
context: [information-architecture]
legacy_public_id: w7gb8u03fuOaIlu0ESbsqA

1. Establish a single source of truth - Create one centralized, directly editable place for all canvas visual parameters — colors, sizes, stroke weights, dash patterns, opacities, animation rates — so nothing has to be hunted across the codebase.
2. Explicitly model drawing object appearance - Eg: define visual representations for places (shape, size, stroke, color per state), independent of interaction or persistence logic.
3. Model selection appearance explicitly - define how selected states look - selected place, related/parent-linked places, and canvas-level selection - as named visual rules, not inline draw code.
4. Explicitly model transformation model appearance - Eg: define how rotation is visualized - orientation line, arrow, handle, sizes that stay screen-stable across zoom - as a distinct, tweakable group of parameters.
5. Support two (or more) color modes - Provide whitescreen and blueprint as parallel, comparable style definitions so either mode can be applied to the full canvas scene as a unit.
6. Separate style from renderer - Keep PlaceCanvas (and related modules) responsible for when to draw; the style module defines what it looks like. No color literals, magic numbers, or dash patterns in the renderer.
7. Unify geometry that must stay consistent - Bind visually related measurements - cross span, marker radius, selection ring radius, hit radius, page clamp margin — to the same named tokens so visual and interaction bounds do not drift.
8. Enable direct experimentation - Changing a value in the style file should predictably change the canvas on reload (or on mode switch), without touching draw logic.
9. Exclude non-visual concerns - Leave document data (page dimensions) and layout chrome (toolbar padding) outside this system; only canvas scene appearance belongs here.

<!-- seq:separate-visual-styling-into-form-and-color -->
## Separate Visual Styling into Form and Color

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-27
context: [information-architecture]
legacy_public_id: X810RNoVW0FtGE8gSo80fw

1. Currently the styling architecture duplicates everything for the two color modes.
2. This means that changing the shape of or animation setting of, for example, a place requires making changes in all color modes.
3. In practice the form is consistent across color modes and only the colors are different.
4. Separate the styling into form and color.
5. Everything should have one form definition.
6. Then each color modes adds just color information that is unique to it.

<!-- seq:enhance-add-place-interactions -->
## Enhance add place Interactions

intent: Enable moving a new place
status: made
status_date: 2026-06-14
context: [ux-ui]
legacy_public_id: WgPF1byWI2qet22_2Mc0mA

1. When adding a place to the canvas change the secondary toolbar to "Add Place to Canvas".
2. When adding a place to the canvas or a related place to an existing place, add to the secondary toolbar body a guidance message "Click anywhere on the page to add a place."
3. When adding a place to the canvas or a related place to an existing place, after the canvas has been clicked and the place has been added change the guidance message to "Drag the place to change its position on the page"
4. When adding a place to the canvas or a related place to an existing place enable the user to move it to the desired position before committing the transformation.

<!-- seq:influence-fields -->
## Influence Fields

intent: Define one clear sentence for the sequence intent.
context: [vision]
legacy_public_id: Ey7Ux05uBQq-rbO0Mb7BKA

1. Every place has a "field effect" that effects the drawing as a whole.
2. When selecting a place it is the field associated with that place that becomes selected for change.
3. Manipulating a place means manipulating its entire field.
4. Fields need to be defined and added to the experience of selecting and manipulating the drawing.

### Linked Threads

- [@thread:influence-fields](./023-influence-fields.md)


<!-- seq:gestures-and-transformation-logs-inconsistency -->
## Gestures and Transformation Logs Inconsistency

bundle: inconsistency-in-gestures-and-transformation-logs
intent: A gap has formed between complex gestures and transformation logs
context: [problem-statement]
legacy_public_id: QPX9yrAtlrWSFMHCu3BkPw

1. When you draw a line and create a new place at the end in one move, the history only shows “line added” - not that a new place was also created.
2. The new place does exist on the canvas and can get its own children, but the timeline story doesn’t explain where it came from.
3. If you later delete that line, the place is still there - which can feel like something appeared from nowhere and never got a proper “birth certificate” in the log.
4. The timeline today only shows short labels (like “addLineSegment”) instead of telling you what actually happened in plain language.
5. “Modify circle” currently only lets you change size; you can’t switch guide vs visible circle the way you can when adding a circle or when modifying a line.

<!-- seq:enhanced-requirements-for-gestures-transformation-logs -->
## Enhanced Requirements for Gestures & Transformation Logs

bundle: inconsistency-in-gestures-and-transformation-logs
intent: Define one clear sentence for the sequence intent.
context: [information-architecture, ux-ui]
legacy_public_id: ZfoD7xsFiwxmCGorYATUbQ

1. Honest history for places: Creating a place at the end of a line should show up as its own history step — not hidden inside the line step.
2. One gesture, multiple steps: When one user action produces more than one history entry, those entries should be clearly linked as parts of the same gesture.
3. Richer modify circle: One “modify circle” flow should allow both resizing and choosing guide vs visible, then a single commit.
4. Only log what changed: On modify, if you only change size, only size is logged; if you only change visibility, only that is logged; if both, both — but still as one user commit when applicable.
5. Room to grow for lines: “Modify line” can become a general editing flow in the UI, while the log can stay specific (e.g. visibility-only for now) until lines gain more editable properties.
6. Clearer timeline over time: History should eventually read in human terms, not just internal operation names (even before full timeline redesign).

<!-- seq:changes-to-gestures-transformation-logs -->
## Changes to Gestures Transformation Logs

bundle: inconsistency-in-gestures-and-transformation-logs
intent: Define one clear sentence for the sequence intent.
context: [information-architecture, ux-ui]
legacy_public_id: gWPEVesAIPKDQl5DlgP8Zw

1. Split lazy-add into two history steps - When you finish a line that created a new end place, record two steps: first “added related place,” then “added line” — in that order.
2. Link steps from the same gesture - Give shared gesture metadata (same gesture id, step number, total steps) to entries that came from one commit, so the timeline can show them as one act with two parts.
3. Improve how history is read - Use that metadata (and step types) so grouped entries can be summarized in plain language — e.g. “Add line with new end place.”
4. Unify “modify circle” in the toolbar - Replace the radius-only modify flow with a general modify-circle mode: drag the radius handle and pick guide or visible circle before commit.
5. Log circle changes separately when needed - On commit, write separate history entries for radius change and visibility change, but only for what actually changed; if both changed, two entries under the same gesture link.
6. Keep “modify line” flexible in the UI, specific in the log - Treat modify line as a general editing operation in the interface; keep logging visibility changes under their own operation type until lines support more kinds of edits.

<!-- seq:zenmode-frictions -->
## Zenmode Frictions

bundle: zenmode-frictions
intent: Define one clear sentence for the sequence intent.
context: [problem-statement]
legacy_public_id: VoH_HaPPTFni_vu5dS5rlA

1. The requirement to explicitly commit (approve/reject) every transformation greatly hinders the drawing experience.
2. Target selection can change when a transformation is staged but not committed. This leads to an ambivalent state where the secondary toolbar is open for one target selection when another target is selected (and nothing can be done with the new target, since the commit is waiting for whatever has already been staged).
3. Add place to canvas is incorrectly framed as an “add menu” when in reality it only has one option in it.
4. The secondary toolbar can feel excessive when, for example, it only has the visibility option in it.
5. Moving a place is a common operation it is abstracted (hidden) behind “modifyPlace” instead of being explicitly “movePlace.”

<!-- seq:zenmode-improvement-objectives -->
## Zenmode improvement objectives

bundle: zenmode-frictions
intent: Define one clear sentence for the sequence intent.
context: [vision]
legacy_public_id: B4CEMsFVMJtF5C8fXs0D8g

1. Make drawing more fluent (and unhindered by explicit commits) - assume the user wants to make the changes they made, auto-save it for them and make it easy for them to undo.
2. Make it easy to change selection even after a tool and transformation has been selected.
3. Dedicate the secondary toolbar to the selected drawing object: everything a user needs to know about and do for the selected drawing object should be found in the secondary toolbar (currently, the secondary toolbar is transformation-specific and feels vacant).
4. Make moving the default transformation when it is relevant (eg: when a place is selected and there modify = move).

<!-- seq:enhanced-drawing-interaction-state-machne -->
## Enhanced Drawing Interaction State Machne

bundle: zenmode-frictions
intent: Define one clear sentence for the sequence intent.
context: [functional-architecture]
legacy_public_id: RMSrYAVy-smwGTiPaYdlWg

1. Idle - You’re browsing the drawing or have something selected; no active edit (
   Technically: nothing in progress; maybe something selected).
2. Tool ready - You’ve said what you want to do; the canvas is waiting for your first touch (or already shows a default for some tools).
   Technically: awaitingTransformationTarget (eg: you picked “add line,” etc.)
3. Aiming - Finger/stylus/mouse is down; you’re choosing where; ghosts follow you (preview only — nothing “real” yet).
   Technically: Preview channel (future) - “where would this go?”
4. Working - The change exists as a draft you can still nudge (drag place, radius handle, line end).
   Technically: pendingTransformation — draft exists in memory, not saved yet
5. Saved — Change is in the drawing and in history; undo can walk it back.
   Technically: commitPending ran — row in DB + entry in transformation history
6. Review (applies to taking turns in play mode only) - Draft is frozen until someone approves or discards.
   Technically: user must explicitly commit or discaard

<!-- seq:establish-drawing-mode -->
## Establish Drawing Mode

bundle: zenmode-frictions
intent: Define one clear sentence for the sequence intent.
context: [information-architecture]
legacy_public_id: -Sn7ffqTBWH-ZAg0aqQ42Q

1. Add a persistent document mode setting to indicate if the document is in drawing mode or game mode.
2. The document mode is set when the document is created (and cannot be changed).
3. Make the default document mode: drawing.
4. Currently we are focusing on just drawing mode.
5. In drawing mode transformations should automatically be committed (bypassing the explicit: accept/reject user interface).
6. In a future game mode we will use and expand the staging infrastructure to implement “taking turns” where an explicit commit (I completed my turn) will be required.

<!-- seq:drawing-mode-autocommit -->
## Drawing Mode Autocommit

bundle: zenmode-frictions
intent: Define one clear sentence for the sequence intent.
context: [ux-ui]
legacy_public_id: m3a0OYZaGyy7aS_Mv-bXFw

1. Assume that every change the user makes is a desired change that should be committed.
2. Remove the explicit commit/reject buttons.
3. Implement auto-commit according to the gesture and commit specification.

<!-- seq:default-transformation-for-selected-target-drawing-objects -->
## Default Transformation for Selected Target Drawing Objects

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-26
legacy_public_id: cW4kH5WCTvWjcgaLpx4t4A

1. Currently, after selecting a drawing object, the user has to explicitly select a transformation tool.
2. This is cumbersome and also inhibits the flow of drawing.
3. Improve this by assigning (when it is possible/relevant) a selected drawing object a default transformation.
4. For a place, the default transformation is move.
5. For a line-segment there is no default transformation.
6. For a center-anchored circle the default transformation is modify (resize).
7. For a rim-anchored circle there is no default transformation.
8. The default transformation should be reflected in the primary toolbar by highlighting the icon correlated to the default transformation.

<!-- seq:remove-modify-and-add-move-to-the-primary-toolbar -->
## Remove "Modify" and add "Move" to the primary toolbar.

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-26
legacy_public_id: OASfqXCxfm08-Nh7RA-Zcg

1. The "Modify" primary toolbar button is no longer relevant since it primarily gave access to the secondary toolbar which is now opened by default for the selected drawing object.
2. The "Modify" primary toolbar button is also misleading when it functions as "movePlace."
3. Remove the "Modify" primary toolbar button.
4. Replace it with a move button (currently only relevant for places) with lucide icon: move.

<!-- seq:circle-resize-transformation -->
## Circle Resize Transformation

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-28
legacy_public_id: konptFG8Xvhd1iL4W1lx2w

1. Removing the "modify" primary toolbar button orphaned the center-anchored cirlcle resize transformation (a potentially very common transformation when circles are used to assembly geometry).
2. Add to the primary toolbar a resize circle icon (lucide icon: radius).
3. Place it between the move and rotate icons.
4. Associate it to the modify circle radius transformation (the default operation for center-anchored circle).

<!-- seq:untitled-sequence -->
## Untitled sequence

intent: Define one clear sentence for the sequence intent.
legacy_public_id: 42yF6uPdku7hLJJFmYZeTw

1. 

<!-- seq:initial-state-for-new-canvas -->
## Initial State for New Canvas

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-28
legacy_public_id: dgrlDbSw5Famw4qPP3Y61A

1. Currently a new canvas (on first load and after reset) is blank.
2. Initiate new canvases with a place-on-canvas already created in the middle of the canvas.
3. The place creation should appear in the list of transformations.
4. Undo should already be available and delete the place.
5. The place should be selected and the primary toolbar armed accordingly.
