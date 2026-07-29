---
id: linear-axis
kind: thread
title: Linear Axis
order: 36
legacy_public_id: llIpRMuF3swZqbqzhQXw_g
parent: genesis
---
# Linear Axis

<!-- seq:defining-an-axis -->
## Defining an Axis

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-13
context: [ux-ui]
legacy_public_id: zIcuWUiesW2qm6v4oVVpQw

1. An axis is an organizer that has the form of a straight line (it is never a  visual artifcat) .
2. An axis is anchored to a place and has an orientation in the drawing.
3. Places can be positioned on an axis and serve as anchors for other drawing objects.
4. An axis can be rotated and the places on it will move with it.
5. Off-axis places that are releated to places on an axis move in relation to the axis itself.

<!-- seq:axis-user-interactions -->
## Axis User Interactions

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-14
context: [ux-ui]
legacy_public_id: tLWEigQKRJhoHGEfW37VwQ

1. When a place is selected a transformation “Add axis” is added to the add menu.
2. Import and use the lucide-compatible add-axis icon (added to raw icons for ingestion).
3. When the transformation is selected stage a new axis anchored to the place.
4. The default orientation for an axis is east-west.
5. If there is already a north-south axis at the selected place, orient the new axis north-south.
6. If there are both a north-south and east-west axes at the selected place, find for the new axis an angle that is not yet utlized.  Prefer “useful” angles, lke multiples of 30 or 45 degress.
7. When an axis is selected it is highlighted with the standard “selected” color.
8. When an axis is selected it can be deleted.
9. When an axis is selected it can be rotated into a different orientation.

<!-- seq:axis-rendering -->
## Axis Rendering

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-14
context: [drawing-rendering]
legacy_public_id: NmLoCa5_qDpC3jzS-ONZbQ

1. An axis is drawn with the dashed pattern (same as the one used for other guides).
2. An axis is rendered to the edges of its parent-place influence field.
3. As a result the axes may not be symmetrical around its parent place (one side may stretch longer than the other).
4. When an axis is rotated its length adapts as it rotates to the  influence field.

<!-- seq:add-place-on-axis -->
## Add Place on Axis

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-14
legacy_public_id: dQrkV_VPQPI4nMigvoXDXw

1. When an axis is selected make available a transformation called “Add Place on Axis”.
2. The tool remains armed and nothing is staged.
3. When the user clicks on (or close to the axis) stage a place on the axis.
4. The added place can be moved along the axis.
5. The axis itself lengthens when places are dragged to beyond its current size and if necessary shortens when the are pulled back.
6. Axis lengthening is similar to add-place-on-circular repeater with one difference: an axis doesn't need to be symmetrical and can lengthen in just one direction (the direction where a place is being added and causing it to extend).
7. When an axis length changes, its place-owner influence field (and its parent influence field) adapt with it.

<!-- seq:place-movement-in-relation-to-axis -->
## Place movement in relation to axis

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-14
context: [drawing-rendering]
legacy_public_id: rVGYFQ8HB4ZSucEzj28z8w

1. Scenario: PlaceA is on an axis and PlaceB is related to PlaceA.
2. When PlaceA moves (due to canvas rotation), PlaceB needs to move with it from PlaceA’s local coordinate system.
3. PlaceA is the center of the coordinate system.
4. The x-axis of the coordinate system is the axis on which Place is positioned.
5. The y-axis of the coordinate system is an imaginary axis perpendicular to the x-axis.
6. When the axis rotates, PlaceA moves, but its coordinate system move with it and PlaceB remains fixed within that coordinate system.
7. This is a recursive relationship.
8. If PlaceC is related to PlaceB, PlaceC also exists in the PlaceA coordinate system.

<!-- seq:rotation-of-places-related-to-an-axis -->
## Rotation of places related to an axis

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-18
legacy_public_id: -aANifhD1muPKKvhIvplYw

1. Rotation applies to places related to an axis the same as it applies to places not related to an axis.
2. The default orientation for a place related to an axis is pointing away in a perpendicular direction away from the axis.
3. As with off-axis places, rotation should effect the place and all its descendant tree.

<!-- seq:circles-on-places-related-to-an-axis -->
## Circles on places related to an axis

intent: Define one clear sentence for the sequence intent.
legacy_public_id: 4IS0NCQZsbhN755lQKV9bA

1. The default orientation for a place related to an axis is pointing away in a perpendicular direction away from the axis.
2. Rotation applies to circles related to circle related to a place on an axis the same as it applies to off-axis circles.
3. Rim-anchored circles should be positioned as if on an imaginary line that runs perpendicular to the axis - and on the side further away from the axis.
