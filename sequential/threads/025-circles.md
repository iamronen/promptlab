---
id: circles
kind: thread
title: Circles
order: 25
legacy_public_id: gHscrYOfPOpDBa22WMpFKA
parent: genesis
---
# Circles

<!-- seq:initiate-circles -->
## Initiate Circles

bundle: initiate-circles
intent: Define one clear sentence for the sequence intent.
context: [vision]
legacy_public_id: RTAFS9OVpr4HMKib8uKKTQ

1. A circle can be a guide or artifact.
2. It is created from a selected place and defined by its radius.
3. Multiple circles can be created at the same place.

<!-- seq:interaction-add-circle -->
## Interaction: Add Circle

bundle: initiate-circles
intent: Define one clear sentence for the sequence intent.
context: [ux-ui]
legacy_public_id: O3QQYB4XTv_fFltVrS8E3g

1. The interaction starts from the user selecting a place.
2. The general add-selection includes a transformation for "Add Circle icon (lucide icon: circle).
3. The secondary toolbar opens up with guidance "Set the circle size by dragging the radius handle".
4. A preview circle appear at place with a default circle size.
5. The user drags a handle to set the desired circle size.
6. The secondary toolbar has a radio-group for selecting between "Visible circle" or "Guide" - default value set to "Visible Circle".
7. Toggle guide / artifact is possible before commit.
8. Commit or reject.

<!-- seq:interaction-delete-circle -->
## Interaction: Delete Circle

bundle: initiate-circles
intent: Define one clear sentence for the sequence intent.
context: [ux-ui]
legacy_public_id: L_AqN1_lokrGGqLwsupDiw

1. Select a circle by clicking it.
2. Click on a the primary toolbar Delete button a circle (stage + commit).
3. Secondary toolbar appears for deleting a circle.
4. Commit or reject.

<!-- seq:interaction-modify-circle -->
## Interaction: Modify Circle

bundle: initiate-circles
intent: Define one clear sentence for the sequence intent.
context: [ux-ui]
legacy_public_id: g7EEoQAhY6HRaoj0PjSHcA

1. Select a circle by clicking on it.
2. Click on the primary tool modify button.
3. Show secondary toolbar with guide: "Drag the radius handle to change circle size"
4. Commit or reject

<!-- seq:persistence-and-lifecycle-1ytywo -->
## Persistence and lifecycle

bundle: initiate-circles
intent: Define one clear sentence for the sequence intent.
context: [information-architecture]
legacy_public_id: 1yTywOa3BAkVVCDY-nPeVA

1. Circles persist across reload (Evolu tables + transformation log).
2. resetDrawing clears circles along with places.
3. Cascade delete: when a place is deleted, any child circles referencing it are removed.

<!-- seq:influence-fields-z97x8v -->
## Influence Fields

bundle: initiate-circles
intent: Define one clear sentence for the sequence intent.
context: [ux-ui]
legacy_public_id: Z97X8VM8mNbxpV6GyOt7_w

1. An influence field for a place that has child circles expands to encompass the largest circle.
2. When just the circle is selected, its influence field is circular and encompasses the circle.

<!-- seq:success-criteria-34yvxi -->
## Success Criteria

bundle: initiate-circles
intent: Define one clear sentence for the sequence intent.
context: [testing]
legacy_public_id: 34yVxIDcbm9xDhBy1pkatQ

1. A circle drawn from a place; commit; survives reload.
2. Guide and artifact lines render differently.
3. Select and delete a circle.
4. Reject pending add → no orphan rows; prior selection restored.
5. Multiple circles at the same place are representable.

<!-- seq:add-place-on-circle -->
## Add Place on Circle

bundle: add-place-on-circle
intent: Enable adding places on circles
context: [ux-ui]
legacy_public_id: M47S7uG6E-nWnDlVfIpzJg

1. When the target selection is a circle provide an add to the general-add-tool panel an option to add a place on the circle.
2. When it is selected, reveal the secondary toolbar with a guide to click on the circle to add a place.
3. Allow dragging of the new place around the perimeter of the circle.
4. Commit or reject.
5. Delete circle applies to places on circle.
6. Move circle applies but is constrained to moving on the circle.

<!-- seq:success-criteria-kcyfa -->
## Success Criteria

bundle: add-place-on-circle
intent: Define one clear sentence for the sequence intent.
legacy_public_id: KcYF-arGFd--M-6aTN8MQQ

1. A place added to a circle persists and is re-rendered at the correct position.
2. When the circle is moved the place moves with it.
3. When the circle size is modified, the place remains in the same angle position but moves with the circle to a new world position.
4. Delete place applies to places on circle.
5. Deleting a circle cascade deletes places on the circle.
6. Line-segments with a line-segment-end at a place on circle update when the places is moved on the circle.
7. Line-segments with a line-segment-end at a place on circle update when the places is moved due to the circle changing.
8. Line-segments can be added between two places on a circle.
9. When a circle is resized a line-segment adapts to the changes in both line-segment ends.

<!-- seq:apply-orientation-rotation-to-circles -->
## Apply Orientation & Rotation to Circles

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-17
legacy_public_id: 4TagubMU7ILgArfrVXQscw

1. Add orientation to circles.
2. Apply the rotation function to circles.
3. When a circle is selected, make the rotation function available to it.
4. Apply place rotation to anchored circles (including rotation of related places).

<!-- seq:create-circle-from-place -->
## Create Circle from Place

intent: Create a circle that is anchored on its circumference to a selected place
status: made
status_date: 2026-06-21
legacy_public_id: z-zraETz4DI0NdFDnlNaPQ

1. The current implementation creates a circle in which the center is anchored to a selected place and the radius is dragged outward to set the circle radius.
2. Extend this by allowing a user to create a circle in which the circumference is anchored to the place and the circle center is dragged away from it.
3. In this scenario the circle center can be dragged and anchored to an existing place.
4. The circle center can also be dragged and anchored to a new place (lazy-add) - the user should be free to place the circle cener anywhere on the canvas.
5. If lazy-added, the new place (to which the circle center is added) is created as a child place of the place to which the circle circumference is anchored.

<!-- seq:separate-from-center-from-edge-circle-tools -->
## Separate from-center/from-edge circle tools

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-25
legacy_public_id: l04Yap7HyIPtpU3ZIVJHeA

1. Currently the choice between circle-from-center and circle-from-edge manifests as an option in side the circle tool.
2. Change this into two separate tools.
3. The existing tool should be transformed into "Add Circle from Center"
4. A new tool should be added "Add Circle from Edge"
5. Custom SVG icons have been placed in the project and need to be imported and utilized for them.
6. Remove the option selector from the existing circle secondary toolbar.

<!-- seq:attach-the-radius-of-a-center-anchored-circle-to-another-place -->
## Attach the radius of a center-anchored-circle to another place

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-05
legacy_public_id: xFl6upGWImG0wIQDGJf4aQ

1. Currently the radius of a center-anchored circle is not related to a place on a canvas.
2. Keep this option, but also enable attaching the radius to an existing place on the canvas.
3. This should be possible both when creating a center-anchored-circle and when modifying it.

### Linked Threads

- [@thread:attach-radius-point-to-place](./026-attach-radius-point-to-place.md)


<!-- seq:update-rim-anchored-circle-default-positioning -->
## Update Rim-Anchored Circle Default Positioning

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-19
legacy_public_id: BZxPJl07bogqUShf-wRNBg

1. The recent coordinate refactor makes it possible to provide a unified directive to the placement of new rim-anchored circles.
2. All rim-anchored circles should be placed to the local north of their parent place.
3. At a related place this will be to it's local north  related place.
4. At a place on circle (in its default orientation where north = outwards), this will be tangential to the circle on which the place is positioned.
5. In an echo group within a circular repeater (in its default orientation where north = outwards), each circle-echo will placed to the outside of the place-echo.
6. In a mirror Pair each circle will be placed to the local north of the mirrored place (which should yield a mirrored outcome).
7. Most of these scenarios are compatible with existing behavior.
8. However, the new coordinate system makes it possible to express it one directive.
9. Review and simplify the code where possible.
