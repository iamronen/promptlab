---
id: mirroring
kind: thread
title: Mirroring
order: 37
legacy_public_id: h1EZ_Ut6T4_2pRzBCT974g
parent: genesis
---
# Mirroring

<!-- seq:defining-mirroring -->
## Defining Mirroring

bundle: defining-mirroring
intent: Define one clear sentence for the sequence intent.
context: [information-architecture]
legacy_public_id: waN9BHKxJGJBOmXTXYqZew

1. Mirroring, as implied by the name is a relationship between two places that mirror each other.
2. Mirroring requires an axis which acts as the mirror surface.
3. Mirroring requires a place on an axis which acts as the reference point on the mirror.
4. When a related place is created from a reference point on an axis, the related place can be set to function as a mirror.
5. When a place is set to function as a mirror, a second copy of it is created on the opposite side of the mirror.
6. The two places form a mirror-echo-group.
7. There will only ever be two places in a mirror echo-group.
8. However, in the context of a repeater, when a place in an echo group is mirrored, every place in the echo-group is also mirrored.

<!-- seq:mirroring-ux -->
## Mirroring UX

bundle: defining-mirroring
intent: Define one clear sentence for the sequence intent.
context: [ux-ui]
legacy_public_id: ToCQl-SXaOH7lXsT7YoXOw

1. Only eligible places are can be mirrored.
2. A place is eligible for mirroring when a) it has a parent place that is on an axis; and b) it doesn’t already have any descendant drawing objects.
3. We will call the place being mirrored the mirror-place.
4. We will call the mirror copy of the place the reflection-place.
5. If the selected place is eligible for mirroring then the secondary toolbar displays a new option called “Mirroring” and the option is set with a command button group with two buttons: On/Off (off by default).
6. When mirroring is activated, a reflection-place (or places in a repeater) is created on the other side of the axis.
7. When mirroring is disabled, then the reflection place (or places in a repeater) is deleted.
8. Mirroring can be disabled as long as a mirrored place does not have descendant drawing objects (related places, lines, circles, repeaters, etc.).
9. Once a mirrored place does have descendant drawing objects the mirroring state can be modified (and the secondary toolbar merely communicates that mirroring is enabled).

<!-- seq:mirrored-place-positioning -->
## Mirrored Place Positioning

bundle: defining-mirroring
intent: Define one clear sentence for the sequence intent.
context: [drawing-rendering]
legacy_public_id: NMj2CDSX8_TGbZRxNoJiQQ

1. As has already been established with linear axes, a place on an axis establishes a coordinate system in which the axis itself is the x-axis and an imagined perpendicular-to-the-axis line that passes through the place forms the y-axis.
2. When a place is positioned on one side of the axis (which is also the x-axis), its reflection appears on the other side of the axis (inverted y-axis value).
3. The reflection is however kept on the same side of the imaginary y-axis (same x-axis positioning).

<!-- seq:moving-mirrored-places -->
## Moving Mirrored Places

bundle: defining-mirroring
intent: Define one clear sentence for the sequence intent.
context: [ux-ui, drawing-rendering]
legacy_public_id: HF0fQJRa7vxe1Y2rX43VPw

1. When a mirrored place is moved its reflection moves with it.
2. The reflection moves to the same x-axis (the mirror axis) position. For example: when a mirrored place is moved parallel to an axis, the reflections moves in the same direction on the opposite side of the mirror.
3. The reflections moves in the opposite direciton along the y-axis. For example: when a mirrored place is moved closer to the mirror axis, the reflection moves closer to the mirror axis (opposite direction of movement) on the other side; when a mirrored place is moved further away from the mirror axis, the reflection moves further away from the mirror axis (opposite direction of movements) on the other side.

<!-- seq:cascade-deleting -->
## Cascade Deleting

bundle: defining-mirroring
intent: Define one clear sentence for the sequence intent.
context: [drawing-rendering]
legacy_public_id: L25hov456wI1d1blWXcG4w

1. When a mirrored-place is deleted, its reflection is also deleted.
2. The entire tree-dependency for both the mirrored-place and the reflection is also deleted.

<!-- seq:mirroring-related-places -->
## Mirroring Related Places

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-17
context: [ux-ui, drawing-rendering]
legacy_public_id: mpZfhCnk3w1Qm27N8cMtGA

1. The mirroring function propagates to the descendant-tree of any place that is mirrored.
2. This means that anything that happenes within the dependency tree of a mirrored place is also mirrored.
3. It does NOT mean that mirroring can be separately enabled/disabled for descendants of the mirrored place.
4. When a related place is added to a mirrored place, a reflected related place is also created (and the related places form a new mirror-pair).
5. As with the mirrored place, the reflected related place is created on the other side of the mirror axis (opposite y-axis movement) and on the same side of the y-axis (same x-axis positioning).
6. The same behavior applies to related places created through lazy-adding lines.

<!-- seq:lines-from-mirrored-places -->
## Lines from Mirrored Places

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-17
legacy_public_id: qfaoxKoZlu1Q7h8SMZdNGQ

1. When lines are created from or to a mirrored place there is potential for line-repetition.
2. This should be treated similary to line repetition within circular repeaters.
3. When drawing a line with mirroring, the source (or target) place in a mirror pair creates a situation like a source (or target) echo-group with only two places.
4. If a line is drawn between two places in a mirror-pair, only one line should be created.
5. If a line is drawn between a mirrored place to another mirrored place then two lines should be created.
6. If a line is drawn between a mirrored place and another place that is not mirrored, two converging lines should be created.
7. If a line is drawing between a mirrored place and a place on a repeater, then the line-repetition mapping should be used between one echo group that is the mirror-pair and the other echo-group in the circular repeater.

<!-- seq:mirroring-circles -->
## Mirroring Circles

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-22
legacy_public_id: 8_FaKxKBIFKRVMk8dMLpyA

1. When a circle (center-anchored or rim-anchored) is added within the context of mirroring, create two paired circles.
2. As with places, the default orientation of circles should be facing outwards.
3. The default placement for drag handles should be aligned with default orientation (so that they start opposing and move in sync in opposite directions).
4. For center-anchored circles, the radius drag handles should be in the default orientation.
5. For rim-anchored circles, the default placement of the center should be aligned with the default orientation and placed away from the orientation axis.

### Linked Threads

- [@thread:mirroring-circles](./038-mirroring-circles.md)


<!-- seq:mirroring-repeaters -->
## Mirroring repeaters

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-22
legacy_public_id: sB0aQyuHpL9299SVgqwwTA

1. When a repeater is added within the context of mirroring, create two repeaters.
2. Like with places and circles, the default orientation of repeaters should be facing outwards.
3. Like with nested repeaters, axis1 of each repeater should be aligned with its default orientation.

### Linked Threads

- [@thread:mirroring-repeaters](./039-mirroring-repeaters.md)


<!-- seq:mirroring-radial-coordinate-systems -->
## Mirroring & Radial Coordinate Systems

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-22
legacy_public_id: T0WqB4Z75TT6MRNu6tF4zg

1. We first need to remember that when drawing objects with circular coordinate systems are mirrored their default orientations are opposing each other.
2. However, to achieve complete mirroring their radial coordinate systems also need to be mirrored.
3. Example1: a place added on a mirrored circle in its north-east quadrant, needs be placed in its mirrored pair in the north-west quadrant.
4. Example2: in circular repeaters it is not enough that the two axis1's are facing in opposite directions. Axis addressing itself needs to run in opposite directions. If axis2 is to the right of axis1 of a mirrored place, the corresponding axis2 on the mirrored-pair placed needs to be to the left of axis1.
5. Establishing this systemic radial reversal in mirroring simplifies the mirroring of all drawing objects placed in those coordinate systems. Simply put: if the radial coordinates are reversed, mirrored objects need to be placed in the same position and the result will be mirroring.
6. In order to manifest this, circular (polar) organizers need to have angulat direction (clockwise-default & counter-clockwise.

<!-- seq:mirroring-and-rotation -->
## Mirroring and Rotation

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-18
context: [ux-ui, drawing-rendering]
legacy_public_id: m8KZGYP0NCkEPSvzS0kigw

1. Apply rotation to mirrored places.
2. The default orientation for mirrored place should align with the directive for default orientation for a place related to an axis.
3. Two mirrored places should result in opposing default orientation (each pointing away from the axis).
4. When rotation is selected, the mirrored places should rotate in opposite directions.
5. The opposite rotation should be applied while dragging.
6. The opposite rotation should propagate to the descendant tree of each mirrored-place (also in opposite directions).

<!-- seq:disable-rotation-for-places-on-axis-that-have-mirrored-children -->
## Disable Rotation for places-on-axis that have mirrored children

intent: Define one clear sentence for the sequence intent.
status: making
status_date: 2026-07-29
legacy_public_id: KWuHCuQTI4v7gYl8nqis8A

1. Currently, a place-on-axis (be it on a single axis or in a circular repeater) that has mirrored children can be rotated.
2. This is problematic since the rotation drective can conflict with the mirroring directives.
3. Mirroring demands a symmetric spatial relationship on both sides of teh axis.
4. Rotation can break that spatial relationship.
5. To avoid this problem altogether, when a place on-an-axis has one or more mirrored children, it should not be rotatable.
6. The rotate tool should be disabled for it (cannot be selected).
