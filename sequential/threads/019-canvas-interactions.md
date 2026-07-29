---
id: canvas-interactions
kind: thread
title: Canvas Interactions
order: 19
legacy_public_id: ebZZ2FSJ4oZiE6xE5SnAQQ
parent: stage-3-clean-canvas
---
# Canvas Interactions

<!-- seq:change-place-relationships-animation -->
## Change Place Relationships animation

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-17
legacy_public_id: ha_v9EdMk3liNfV0bxlSjg

1. Currently the place relationship animation is a dashed line that seems to be flowing from children places to parent place.
2. This assists in visualizing the relationships that exists when a target is selected.
3. However, since lines (guides and artifacts) have been added the animation overlaps them and creates visual confusion.
4. The relationship animation needs to be visually isolated from the lines.
5. For this, convert the animation into a cluster of three traveling chevrons that point from the child place to the parent place.
6. During move place operations (from click to drag until release to drop) suspend the chevron animation and place the chevrons in the middle between the parent and child places.
7. Keep the opacity of chevrons at 0.8 (like the current lines).

<!-- seq:change-place-relationships-animation-to-static-visuals -->
## Change place relationships animation to static visuals

intent: "A static visualization of rings, and short arrows visualizes relationships and can be toggled on and off."
status: made
status_date: 2026-06-17
legacy_public_id: IseAAU6blcIeybnDZXssTQ

1. The place relationship animations (numerous revisions attempted) are too noisy and distracting.
2. Remove the place relationship animations completely.
3. Instead of animations create a static visualization.
4. Add to the view-tools a toggle button for hiding and showing the visualization (lucide icon: waypoints). Place it to the right of the scaffolding toggle button.
5. Use one color for all the elements of the visualization (add a directive to the visual colors files) - make it orange.
6. Show a static selection ring (no animation) around all the involved places.
7. From each relevant child place ring, extend a line (also orange) that is by default 30 pixels long in the direction of the parent place.
8. The line should never be longer than 20% of the distance between the child and parent place.
9. If that distance is less then 30 pixles then shorten the line.
10. The shortest length should be 20 pixels.
11. If 20% is less then 10 pixels, do not show the line (but leave the circle around the place).
12. If there is a visible line, at the end of it, place a small triangle (base 6 pixels, length 12 pixels) that points towards the parent place.
13. If the line is not shown, do not show the triangle.
14. If the combined length of the line and the triangle exceed 50% of the distance between the child and the parent hide them both.
15. If the target selection is a place, it should have the flashing ring and should remain in the color set for selected mode. The visualization orange should not apply to it and it should not be hidden if the visualization is toggled off.

<!-- seq:selected-lines-and-circles-that-are-guides -->
## Selected lines and circles that are guides

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-19
legacy_public_id: _0xoKlD44QS6y1XZ_pSQ_A

1. Currently, when a line or circle is selected, the selected visual is always a full line both when the line or circle are drawing artifacts and guides.
2. When selected lines or circles are guides, continue to use the selection color, but their style should be the dashed-guide style and not a full (artifact) line.

<!-- seq:selected-and-staged-sample-scenario -->
## Selected and staged: sample scenario

bundle: selected-and-staged-sample-scenario
intent: Define one clear sentence for the sequence intent.
context: [problem-statement]
legacy_public_id: quzVWxQ8f0waPWLbzaNfLg

1. Add PlaceA
2. Add PlaceB related to PlaceA.
3. Select PlaceA and witness its influence field encompassing both Places.
4. Click on add related place.
5. Click on canvas to add new place.
6. The influence field for PlaceA disappears and the influence field for placeB is displayed.
7. However, the user is still “Adding a related place to PlaceA”.
8. The influence field shifting to PlaceB is an incorrect signal.

<!-- seq:functional-discernment-between-selected-and-staged -->
## Functional discernment between Selected and Staged

bundle: selected-and-staged-sample-scenario
intent: Define one clear sentence for the sequence intent.
context: [ux-ui]
legacy_public_id: 0aT5W5sUel9TctshJFciPA

1. In the above scenario, the mental model is “Adding a related place to PlaceA”.
2. The desired UX behavior to match that mental model is that while PlaceB is placed and moved around the user can see how the influence field for PlaceA changes.
3. For this there needs to better discernment between the selected target place and the staged place.
4. The selected target is unchanged during the interaction.
5. PlaceA needs to remain selected and the displayed influence field is the one associated with it.
6. PlaceB, that which is being manipulated needs to be clearly demarcated as a separate thing.
7. The related place scenario is just an example.
8. This should be a consistent pattern.
9. Currently, when a related drawing object is added, the staged object becomes the new default selected target. This needs to change.
10. When a transformation is committed, the target selection remains the same, even when something is added.

<!-- seq:ux-flow-for-selected-staged -->
## UX Flow for Selected & Staged

bundle: selected-and-staged-sample-scenario
intent: Define one clear sentence for the sequence intent.
context: [ux-ui]
legacy_public_id: EGuIDGdnzsbH3nWb1XNZuw

1. When something is selected, it becomes the target and its influence field is revealed.
2. If the transformation is a modification of the target itself then the same drawing object is both the selected target and the staged object.
3. If the transformation is an addition of something to the target, then the target remains selected and whatever is added is staged.
4. When the staged change is committed, the selection target does not change.
5. There needs to be a way to discern between selected drawing objects and staged drawing objects.
6. Since staged drawing objects are the ones being manipulated they will be discerned by a new visual pattern: Handles

<!-- seq:introducing-handles -->
## Introducing Handles

bundle: selected-and-staged-sample-scenario
intent: Define one clear sentence for the sequence intent.
legacy_public_id: 5ClxZ4f0s3yqKtfgo65_ZA

1. Staged things have one or more handles.
2. Visually, a handle has the same geometry of a place but with a different color (green).
3. The green handle communicates “use me to make the change you want.”
4. If, for example, a place is selected and is being moved, the place itself becomes a handle. The ring that indicates target-selection remains but the place itself becomes green to indicate it is a handle.
5. If a related place is being added, the added place is the handle.
6. If a line-segment is being added, the end point of the line that needs to be placed is a handle.
7. If a center-anchored circle is being added, the place on the rim is the handle.
8. If a rim-anchored circle is being added, the center is the handle.
9. Currently modifying a line has no anchors - it is just the line that is being selected. In the future, line-bending and line splitting can lead to line-related handles.

<!-- seq:canvas-helpers -->
## Canvas Helpers

intent: Canvas helpers extend handles and contain affordances for user interactions that are initiated directly on the canvas.
status: made
status_date: 2026-06-21
legacy_public_id: Ttq4TMM5HX6NJpD3fVmOdQ

1. A canvas helper is a visual artifact that enables a user to interact with the drawing directly on the drawing.
2. Helpers are not a part of the drawing.
3. Helpers are extensions of the selection visual artifact layer.
4. A helper is shaped like a call-out that extends from a handle.
5. The call-out layout places affordances at a slight distance from the handle itself so that the interaction affordances don't block the view of the drawing where the user's attention is placed.
6. When multiple helpers are present at the same time, they should be placed far enough apart to be clearly differentiated from one another while remaining clearly associated with their handles.
7. A helper has a connector and a body.
8. The connector begins with a diagonal line away from the handle.
9. The connector then transitions into a horizontal line.
10. The horizontal connects to the middle of the body.
11. The body is a horizontal container which contains the interactive affordances.
12. The connector lines are straight and use the same color as the handle color.
13. The connector body background color has the same color as the handle color.

### Linked Threads

- [@thread:canvas-helpers](./020-canvas-helpers.md)


<!-- seq:free-moving-center-anchored-circle-handles -->
## Free Moving Center-Anchored Circle Handles

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-27
legacy_public_id: CkFqW_Xy6PxvwaDsy0bhmw

1. Currently the handles for changing the radius of a center-anchored circle are locked in a position on the circumference.
2. When changing the radius of a center-anchored circle, allow the drag handle to move along the circle perimeter and to be dragged in any direction.
3. Remember the position (angle on the circumference) of the drag handle and restore it when the circle is selected again and can be modified.
4. Apply this to both circle creation and circle modification.

<!-- seq:identify-when-selection-is-ambiguous -->
## Identify when selection is ambiguous

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-23
legacy_public_id: _gZV5ciFyglpxIgirLzeGw

1. As the complexity of a drawing increases, selection can become challenging since a click can potentially target numerous place.
2. Create tne minimal infrastructure to identify when there is selection ambiguity.
3. Add outcomes to the debug panel
4. show that there is ambiguity - and it is potential or certain
5. Show a list of candidate drawing objects that could be selected.
6. When a drawing object is clicked, select it in the drawing.

### Linked Threads

- [@thread:ambiguous-selection](./021-ambiguous-selection.md)

