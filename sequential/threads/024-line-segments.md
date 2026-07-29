---
id: line-segments
kind: thread
title: Line Segments
order: 24
legacy_public_id: LkQ3ELMxfYLHwUb1JxZ9eg
parent: genesis
---
# Line Segments

<!-- seq:initiate-line-segments -->
## Initiate Line Segments

bundle: initiate-line-segments
intent: Line segments connect two places and are a foundational drawing artifact
context: [information-architecture]
legacy_public_id: 3x1fI6QOIzkHe9cjYY3ccw

1. Introduce LineSegment as the connective drawing object
2. A line segment always has two line-segment-ends (in the future they will be used to implement line bending).
3. Each line-segment-end is related to a different place.
4. Consequently, when multiple line-segments are connected to the same place, one line-segment-end from each line-segment is related to the place.
5. Initially all line-segments are straight (and in the future they can be arcs).

<!-- seq:guides-artifacts -->
## Guides & Artifacts

bundle: initiate-line-segments
intent: "Drawing objects can fill two roles: they can be drawing guides and they can be actual drawing artifacts."
context: [information-architecture]
legacy_public_id: hHM74VndVo8pTCmEXuvlYg

1. Until now, places have been the only drawing object.
2. Their implicit role has been as guides that mark positions in the drawing.
3. This role is now going to be made explicit.
4. A guide drawing object is created in order to assist in placing other drawing objects and is not visible in the drawing itself.
5. An artifact drawing object is a visible part of the drawing.
6. Line-segments can be created as either drawing guides or drawing artifacts.
7. Add a toggle switch to hide/show guides in the view-tools are of the primary toolbar (lucide icon: eye-dashed)

<!-- seq:rendering -->
## Rendering

bundle: initiate-line-segments
intent: How do guides and artifacts appear in the drawing and when selected.
context: [drawing-rendering]
legacy_public_id: QjhVOTFXGWLGd6lvvSmIqw

1. Define a style for drawing guide line-segments (dashes, stroke width 1, blueprint-color: light gray, whitescreen-color: mid gray).
2. Define a style for drawing artifact line-segments (full, stroke witdh 2, blueprint-color: white, whitescreen-color: black).
3. Define a style for selected line-segments (guides & artifacts).

<!-- seq:interactions-add-line -->
## Interactions: Add Line

bundle: initiate-line-segments
intent: Define one clear sentence for the sequence intent.
context: [ux-ui]
legacy_public_id: f4mZ3Ie7hHUBt04mttns0g

1. The interaction starts from the user selecting a place.
2. The transformation tool then shows an "Add Line" icon (lucide icon: line-dot-right-horizontal).
3. The secondary toolbar opens up with guidance "Select end place".
4. A preview line appear from start to cursor.
5. The user clicks on a target end-place for the new line-segment (must be a different place then the originating place).
6. The secondary toolbar has a radio-group for selecting between "Visible line" or "Guide" - default value set to "Visible Line".
7. Toggle guide / artifact before commit.
8. Commit or reject (same staging model as places).

<!-- seq:interaction-delete-line -->
## Interaction: Delete Line

bundle: initiate-line-segments
intent: Define one clear sentence for the sequence intent.
context: [ux-ui]
legacy_public_id: P2WjwIOGBTcIgOJaJ9bLJA

1. Select a line segment by tapping it.
2. Delete a selected line segment (stage + commit).
3. Hit priority at endpoints: place wins within place hit radius; line selected elsewhere on the stroke.

<!-- seq:persistence-and-lifecycle -->
## Persistence and lifecycle

bundle: initiate-line-segments
intent: Define one clear sentence for the sequence intent.
context: [information-architecture]
legacy_public_id: _4eZF7xehhGyLnXbTOPzng

1. Lines persist across reload (Evolu tables + transformation log).
2. resetDrawing clears line segments and ends along with places.
3. Cascade delete: when a place is deleted, any LineSegmentEnd referencing it and any LineSegment using those ends are removed.

<!-- seq:influence-fields-5x6kcc -->
## Influence Fields

bundle: initiate-line-segments
intent: Define one clear sentence for the sequence intent.
context: [ux-ui]
legacy_public_id: 5x6kCc72q3fyOUwloT_Hzg

1. The shape of an influence is determined by the places that the line connects and is therefore not affected by the addition of a line.
2. When a line is selected identify if one of its line-segment-end places is a descendant of the other.
3. If there is an ancestor-descendant relationship between the two places, then the ancestor is marked as the selected place in the influence field.
4. If there isn't an ancestor-descendant relationship between the two places, then continue up the place hierarchy and see if the two places have a common ancestor (not the canvas itself).
5. If there is a common ancestor then generate the influence field for it and marked as the selected place.

<!-- seq:success-criteria-6gknrl -->
## Success Criteria

bundle: initiate-line-segments
intent: Define one clear sentence for the sequence intent.
context: [testing]
legacy_public_id: 6GKnrLYC0dfeaKQTAE3duQ

1. Draw a line between two places; commit; survives reload.
2. Guide and artifact lines render differently.
3. Select and delete a line segment.
4. Delete a place → attached segments and ends are removed.
5. Reject pending add → no orphan rows; prior selection restored.
6. Multiple segments at the same junction are representable (distinct end rows, same placeId).

<!-- seq:lazy-add-line-segment -->
## Lazy-Add Line Segment

intent: Creating a line-segment to a new place
status: made
status_date: 2026-06-20
context: [ux-ui]
legacy_public_id: -cbdlo_8laOdbZXZJMY7pg

1. Currently a user had to create two places in order to create a line-segment.
2. Make it possible to also add a line-segment to a new place.
3. Enhance the guide to indicate that the user can "Select end place or click to create a new place and connect a line-segment to it"
4. If a user clicks on an existing place, connect the line-segment to it,.
5. If a user clicks somewhere else on the canvas, add a new place there and add the line-segment to it.
6. If a new place is created, it should be a child place of the originating place.
7. Allow repositioning of the new place before committing the transformation.

<!-- seq:edit-line-segment -->
## Edit Line Segment

intent: Edit line enables changing it between guide / artifact
status: made
status_date: 2026-06-20
legacy_public_id: zPO2QBwmH7-b2ipK91_Akw

1. When a line is selected enable an edit transformation.
2. Add to the primary toolbar an edit button: lucide icon: pencil
3. placed to the right of the add-line-segment.

<!-- seq:add-place-on-line -->
## Add Place on Line

intent: Introduce a new capability to add a place on a line-segment that splits it into two line-segments.
status: made
status_date: 2026-07-06
legacy_public_id: PkyOA8_F-OuOC7dfHdkqrA

1. When a line-segment is selected, add a new cability "Add Place on Line"
2. Introduce a new placement constraint "onLineSegment" and use percentage based positioning (eg: 50% = middle of the line).
3. Immediately stage a place in the middle of the line-segment.
4. The user can drag the place anywhere along the line.
5. The new place should be made a child of the more senior (in the place hierarchy) of the two line-segment-end-places.
6. If the two line-segment-end-places are not related find the nearest ancestor; determine if one of the two line-segment-end-places are more senion in relationship to the nearest ancestor; if one is, make it the parent place of the new place; if not, make the new place a child of the nearest ancestor.
7. Initially do NOT split the line into two line segments.
8. When the place-on-line is selected (including after it was created) show a helper that says "Split Line".
9. When that helper is selected split the line-segment into two line-segments.

<!-- seq:maintain-line-bends-when-splitting-a-line-segment -->
## Maintain line bends when splitting a line-segment

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-07
legacy_public_id: vmM1BU976uI9RRHavVz8Dg

1. Splitting a line-segment segment involves a line from PlaceA to PlaceB and a new PlaceC in the middle.
2. The line-segment A-B becomes two line-segments A-C C-B.
3. When performing the split check if there are bending-circles at places A & B.
4. If there are, preserve them.
5. If the bending-circles belong to bend-lock-groups, keep their membership in those groups.

<!-- seq:remove-a-junction-place-between-two-line-segments -->
## Remove a junction place between two line-segments

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-10
context: [ux-ui]
legacy_public_id: mo7BwDfy0ZnbPlHYaiuXlQ

1. When a selected place is a junction for two line-segments it can be removed and the two line-segments can be transformed into a single line-segment.
2. This is possible regardless of bending circles that may exist at the junction (no bending circles, one bending circles, two different bending circles or two locked bending circles).
3. If the helper is clicked, initiate a process to remove the junction place.
4. Note the two other end-places of the existing line-segments as these will need to connected to each other.
5. Also note if there are bends on either of these two end-places (which may be independent bending circles or locked together with other bending circles).
6. Remove any bending circles anchored at the junction place.
7. If the bending circles are locked, remove them fromthe bend-lock-group (and if empty, remove the bend-lock-group itself).
8. Delete the two existing line-segments.
9. Create a new line segment from the two remaining line-segment-end places (previously noted)
10. If there were bending circles in the remaining line-segment-end places, associate the new unified line to the bending circles and apply their bends to it.

<!-- seq:creating-continuous-bend -->
## Creating Continuous Bend

bundle: creating-continuous-bend
intent: Create a continuous bend between two lines in one click
context: [ux-ui]
legacy_public_id: 9JjjwuOtXLATyROkPrPq7w

1. When the selected place is a junction for two line-segments there is potential for creating a continuous bend.
2. A continuous bend is a situation in which both line-segment ends have bending circles at their junction, which are locked together (and form a bend-lock group).
3. Determine if a continuous bend is possible (see: Determining if a continuous bend is possible)
4. If a continuous bend is possible, the option is presented to the user as a helper anchored to the junction place, labeled “Create Continuous Bend”.
5. The helper is shown when the junction place is selected.
6. Determine the size of the continuous bending circles (see: Determining the size of the continuous bending circles)
7. Based on the size of the continuous bending circles, determine the position of the continuous bending circle (see: Determining the position of the continuous bending circles)
8. Create the two bending circles.
9. Lock them together in a new lock-bend-group.
10. Apply the bends to both line-segments.
11. The outcome of the operation is that both line-segment-ends are bent with locked bending circles.
12. Select the bend-lock-group.
13. Show the green handle at the center place so that a user can continue to manipulate the center position.

<!-- seq:determining-if-a-continuous-bend-is-possible -->
## Determining if a continuous bend is possible

bundle: creating-continuous-bend
intent: Define one clear sentence for the sequence intent.
context: [ux-ui]
legacy_public_id: SBiq4qn9MTvZTemoNgO3UA

1. If a continuous bend already exists, it is not possible to create one.
2. If both line segments are bent but with different bending circles (not locked), a one clck continuous bend is not possible. A selection would need to be made about which bending circle is in the shared position - the user can do this by selecting one bending circle and linking it to another.
3. A continuous bend is also not posible if the two line-segments form a continuous straight line.
4. This can be assessed by looking at the two angles that exist between the two line-segments.
5. If both angles are 180 degrees, then they are a continuous line and a bend is not possible.
6. If one of the angles is smaller than the other, then a continuous bend is possible.
7. If the two line segments do not form a straight line (have a "small angle") and neither line segment end is bent, a continuous bend is possible.
8. If one line-segment-end has a bending circle, and the circle is in the smaller angle, then a a continuous bend is possible.

<!-- seq:determining-the-size-of-the-shared-bending-circles -->
## Determining the size of the shared bending circles

bundle: creating-continuous-bend
intent: Define one clear sentence for the sequence intent.
context: [drawing-rendering]
legacy_public_id: ACJslpYOK60EBAPbpeH5pQ

1. If one of the lines already has a bending circle (and it is inside the smaller angle between the two lines), then the radius of the existing bending circle will be used for both bending circles.
2. Otherwise generate a default radius size for the new bending circles.
3. Calculate the length of the primary path (straight line) of each line-segment.
4. Calcaulte an average of the two lenghts.
5. Divide that by the [golden ratio to the power of two] and that is the default radius of the bending circles.

<!-- seq:determining-the-position-of-the-continuous-bending-circles -->
## Determining the position of the continuous bending circles

bundle: creating-continuous-bend
intent: Define one clear sentence for the sequence intent.
context: [drawing-rendering]
legacy_public_id: _jWmiBjnmPRFiLWQ47kEHw

1. The locked bending circles need to be placed “inside” the smaller of the two angles between the two lines (see: Determining if a continuous bend is possible).
2. If one of the lines already has a bending circle at the junction place, then its position will be used as the position for the other bending circle and the bend-lock-group (meaning that the existing bending circle wil remain unchanged).
3. If there are no bending circles at the junction place, then imagine an axis that divides the smaller angle between the two lines into two equal parts.
4. The locked bending circles will be placed on that axis.
5. The position on the axis is determined by the designated size of the bending circle.
