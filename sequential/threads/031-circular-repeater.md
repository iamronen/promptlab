---
id: circular-repeater
kind: thread
title: Circular Repeater
order: 31
legacy_public_id: mtNEzNW0QYQPuAl_8Y-4sQ
parent: repeaters
---
# Circular Repeater

<!-- seq:defining-a-circular-repeater -->
## Defining a Circular Repeater

bundle: defining-a-circular-repeater
intent: Define one clear sentence for the sequence intent.
legacy_public_id: N2MVwYW4xh9N-j77RwvctA

1. A circular repeater is a guide drawing object for creating repetition in a circular pattern.
2. A circular repeater can be added at any place.
3. A circular repeater is a repeater defined by several axes that emanate from the place to which the repeater is anchored.
4. The axes are equally spaced (by angle division) throughout the circular repeater.
5. Each axis has an effective field of influence shaped like a slice of the circle that extends to both sides of the axis until the halfway point between it and its neighboring axes.
6. Axes are numbered, starting with axis number 1 placed by default at the north position and then the numbering increases clockwise.

<!-- seq:adding-deleting-a-circular-repeater -->
## Adding & Deleting a Circular Repeater

bundle: defining-a-circular-repeater
intent: Define one clear sentence for the sequence intent.
legacy_public_id: C44l_Am-cPgkP1SLU_SEmg

1. Implement new transformations for creating and deleting a circular repeater.
2. Add the create circular repeater transformation to the list of available add transformations for selected places.
3. Create an icon (compatible with lucide icons) for creating a circular repeater.
4. The icon has a small circle in the middle (representing a place) from which 8 dotted radii (equally spaced every 45 degrees) spreading outwards from the center.
5. A new circular repeater should be created by default with 5 axes (if possible, add this number as a directive to visual-form.ts so that it can be easily modified in the future).
6. A circular repeater has a secondary toolbar.
7. When the circular repeater is created (waiting), the secondary toolbar should have affordances for selecting the number of axes (label: "Select the number of axes:" with the Ark-UI number input).
8. The circular repeater rendering should be updated when the number of axes is modified.
9. When an existing circular repeater is selected the secondary toolbar should load in display mode: a label "Number of axes: " followed by the number of axes.
10. If the selected circular repeater does not already have places added to it, then add an edit icon (lucide icon: pencil) after the number of axes.
11. When the edit icon is clicked, hide the icon and change the displayed number of axes into the editable form (same as when a repeater is is created)
12. When a circular repeated is selected its delete transformation should be bound to the delete icon in the primary toolbar.

<!-- seq:rendering-a-circular-repeater -->
## Rendering  a Circular Repeater

bundle: defining-a-circular-repeater
intent: Define one clear sentence for the sequence intent.
legacy_public_id: gNPgiKJIiqtSt2gpkjpIuw

1. We will refer to the place where the repeater is places as the circular-repeater-place.
2. A circular repeater is rendered as a set of axes emanating from the circular-repeater-place.
3. The circular repeater is a guide and its axes shouldbe rendered as guides (dashed lines).
4. If a circular field is added to a place that has no other related places the influence field should have a default field size.
5. A circular field is geometrically more complicated then just a position on the canvas and needs better visibility.
6. In order to give it a default clear visibility, make the default radius of the circular repeater 30 pixels (if possible, add this number as a directive to visual-form.ts so that it can be easily modified in the future).
7. The axes should be stretch to the size of the circular-repeater-place influence field.
8. If the circular-field-place influence field is assymetrical (due to other existing related places and other drawing objects), each axes may stretch to a different length.

<!-- seq:rendering-a-selected-circular-repeater -->
## Rendering a Selected Circular Repeater

bundle: defining-a-circular-repeater
intent: Define one clear sentence for the sequence intent.
legacy_public_id: 77NSF9fU3QXSgzPPJX5P-A

1. When a circular repeater is selected all of its axes should be drawn with the color set for selected drawing objects.
2. In addition, show for each axes its address within the repeater.
3. The address should appear at the far (from the circular-repeater-place) end of each axis.
4. The axes address is in a rectangular box with the background color the same as the color used for selected drawing objects.
5. Each address box is rotated to sit perpendicular to its related axes.
6. Inside the box is the axis number also rotated to sit perpendiculat to its related axis within the box (add a directive for setting the font color).

<!-- seq:change-initial-circular-repeater-sizing -->
## Change Initial Circular Repeater Sizing

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-28
legacy_public_id: AT0WxkR6lyg9lmN37NlSYg

1. The circular repeater needs to have a default size that is accessible in the canvas.
2. Though it is a guide, the default size should be in world units - so that zooming in actually increases its size.
3. The minimal size should be 40 world units.
4. However, as the number of axes increases so should the initial size.
5. Add a directive in visual-forms to add 5 world units for each axis added to the default number of axes.
6. The circular repeater should have a default influence field size (similar to a circle) that responds to its actual size (initially the default size and later as drawing objects are added to it).
7. The previously given directive to stretch axes to the full size of the parent place influence field is incorrect. Cancel this.
8. The axes should only stretch to the size of the repeater.

<!-- seq:add-place-on-circular-repeater -->
## Add place on Circular Repeater

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-29
context: [information-architecture, ux-ui]
legacy_public_id: waEXhZ7TIfUboTATr9w2WA

1. Enable adding a place on a repeater axis.
2. Create "Add Place on Repeater" transformation (assimilate and use the lucide-compatible icon place-on-repeater.svg).
3. Add it to the "add tools" panel when a circular repeater is selected.
4. The interaction should be similar to addPlaceOnCircle, but the position is limited to an axis in the repeater (instead of on the circumference of the circle).
5. When a seed place is added on one axis, echoes materialize on each axis (stage echoes are optimistically rendered during drag for preview before persisting).
6. Do not treat the seed as a separate entity. All the places are echoes. Once a seed is added, any one of the echoes can be manipulated.
7. The initial orientation for each place added to the repeater should be set for the angle of the axis it is on (instead of all places oriented north, all places are oriented in a vector pointing out from the center of the repeater).
8. In the hierarcy, all the places are children of the place to which the repeater is anchored.
9. The transformattion should be recorded as one gesture with one transformation that indicates how many echoes were created. One undo operation should remove all echoes.
10. Not included in this scope: free placement anywhere in the repeater (not just on axis).
11. Not included in this scope: repetition patterns.

<!-- seq:select-place-on-circular-repeater -->
## Select place on Circular Repeater

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-29
context: [ux-ui]
legacy_public_id: -VtOk3vUDmmWw7VbNydCCQ

1. When a place is selected on a circular repeater, all the echoes in its echo group should also be visually selected.
2. After selecting a place on the repeater, it should be possible to unselect them by selecing either the canvas or another drawing object.

<!-- seq:moving-places-on-a-circular-repeater -->
## Moving places on a circular repeater

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-29
context: [ux-ui]
legacy_public_id: WpAGxR-JjlmpzwSHrLv8Vw

1. Allow moving a selected place-echo on the circular repeater axis.
2. If a place echo is dragged beyond the current size of the repeater, the repeater should grow to accommodate it.
3. The repeater should grow to accommodate the new positioning.
4. The repeater should also shrink to accommodate repositioning.
5. The repeater can shrink to a smaller size then it's default size.
6. It is possible to place multiple places on the same repeater.
7. The repeater size should always accommodate the places that are furthest out on the repeater (meaning that it should never shrink beyond the size needed to accommodate those furthest outo places).

<!-- seq:reposition-circular-repeater-axis-labels -->
## Reposition Circular Repeater Axis Labels

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-30
context: [ux-ui]
legacy_public_id: PYR53u-c81J1KpLY7dNjkw

1. Current repeater axis labels are "inside" the repeater and overlap with places inside the repeater that are at the edge of the repeater circumference.
2. Place repeater axis number labels just past the edges of the repeater’s axis length.
3. All number labels should be horizontally oriented for convenient reading.
4. All label containers should be square and the same size.
5. Make sure there is always a bit of padding around the numbers so that they are fully encompassed by the label container.
6. The label container background should be the same “yellow-ish” color used for selected drawing objects.

<!-- seq:off-axis-places-inside-a-circular-repeater -->
## Off-axis places inside a circular repeater

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-30
context: [information-architecture, ux-ui]
legacy_public_id: OV-S9F8WwVBfYMJvmxrlLw

1. Currently places added to the repeater can only be placed on axes.
2. Extend the capability and allow places to be added anywhere inside the repeater.
3. When a place is added to a repeater off-axis find the axis closest to it (if equidistant choose the axis that comes after in a clockwise direction).
4. An existing  place on an axis can be dragged off axis.
5. When a place is dragged close to an axis, make the axis “magnetic” to attract the place to the axis and keep it on it if dragged along the axis.

<!-- seq:repetition-patterns-in-circular-repeaters -->
## Repetition Patterns in Circular Repeaters

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-30
context: [information-architecture, ux-ui]
legacy_public_id: X6iq7oDDn03j2QrXvswxpw

1. Introduce repetition patterns inside circular repeaters.
2. A repetition pattern is defined using two values: show & skip (eg: show 1, skip 1 is equivalent to alternating repetition).
3. Add a secondary toolbar for "place on repeater".
4. In this toolbar add an option labeled “Repetition pattern:”
5. The setting itself should be a drop down selector.
6. The default value for the selector is “All axes.”
7. The default value should be followed by a list of possible repetition patterns.
8. The list should be calculated based on the number of axes in the circular repeater.
9. A repetition pattern in the list should be described using the pattern: “Show x, Skip y (repeats n times)”.
10. The list should only show patterns that can be repeated more than once.
11. The list should be sorted from most repeats to least repeats.
12. Symmetrical (but opposing) patterns (such as [Show 1 - Skip 2] or [Show 2 - Skip 1]) should be adjacent to each other in the list.
13. In addition, add a setting labeled “Start at axis:” followed by a drop down selection of axis numbers.
14. The default start-at-axis number should be the axis that was clicked when the place was added to the repeater.
15. The places on the repeater should be rendered according to the selected repetition pattern.

### Linked Threads

- [@thread:repetition-patterns-in-circular-repeaters](./032-repetition-patterns-in-circular-repeaters.md)


<!-- seq:delete-place-in-repeater -->
## Delete place in repeater

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-30
legacy_public_id: Mkm7uqZDngXG-x2c2m0ovA

1. When deleting a place in a circular repeater, delete the entire echo-group.

<!-- seq:related-places-inside-circular-repeaters -->
## Related Places inside circular repeaters

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-01
legacy_public_id: dbx-rQ7GCaGYpSQjbcjk9Q

1. Make it possible to add related places to places in a repeater.
2. The initial interaction should be identical to adding a related place outside a repeater.
3. However inside the repeater a single related-place needs to be translated into an echo group.
4. The relative positioning inside the circular repeater should be radial - in relation to the center of the circular repeater itself (and not based on linear world positions).
5. Circular positioning is based on angle different and distance from the center of the circular repeater.
6. The hierarchy should be maintained - the added place is related to the place-on-the-circle (Circular Repeater → placeA_echoN → relatedPlaceB_echoN) but the positioning is informed by the circular repeater.
7. When a place on a repeater moves, its related places should move with it within the circular geometry.
8. There is no limit on the depth of hierarchy, related places can be added to related places indefinitely inside the circular repeater (the same way they can be added outside the repeater).

<!-- seq:line-segments-and-circular-repeaters -->
## Line Segments and Circular Repeaters

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-02
legacy_public_id: 77rdPGjNVmdYX_nirA8cgw

1. When a line-segment is created in the context of repeaters the user interaction (creating one line-segment) is translated into a repeating pattern based on the line-segment source and target.
2. The initial implementation will not allow lazy-added lines in a repeater (the ambiguity is potentially problematic in a repeater and we may consider it at a later time).
3. This means that for now, line segments that originate within a circular repeater can only terminate within another preexisting place.
4. The relationship between the two places informs if and what repetition is possible.

### Linked Threads

- [@thread:line-segments-and-circular-repeaters](./033-line-segments-and-circular-repeaters.md)


<!-- seq:apply-propagate-rotation-to-places-in-circular-repeaters -->
## Apply & Propagate Rotation to Places in Circular Repeaters

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-09
legacy_public_id: GMMdK5nJZybrC90azyROtA

1. Currently rotation of places within the circular repeaters does not work.
2. When the rotate tool is selected, the rotate axis appears but the handle cannot be moved.
3. Enable rotation of a place-echo within a circular repeater.
4. When a place in a repeater is selected, and rotation is selected, show orientation axes for all the places in the place-echo-group.
5. When an orientation handle is moved the rotation should be propagated to the entire place-echo-group.
6. The rotation of each place should be adapted to its orientation within the repeater.
7. Reminder: the initial orientation (the “North”) of places on a repeater is derived from their angle-placement within the repeater (all place orientations initially point outwards).
8. As with places that are not on repeaters, the rotation should propagate to any child (and descendant) places.

<!-- seq:influence-fields-in-circular-repeaters -->
## Influence Fields in Circular Repeaters

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-10
context: [ux-ui]
legacy_public_id: 5OsMnix57NQJFpdL4xDmrQ

1. Currently, when a drawing object (eg: place) is selected inside a circular repeater an influence field is shown for the selected echo.
2. Change this so that infuence fields are shown for all the drawing objects in the echo-group.
3. Depending on their shape, these fields may overlap with each other and create a large connected shape. This is OK.

<!-- seq:enable-lazy-add-line-segments-in-circular-repeaters -->
## Enable Lazy-add line-segments in circular repeaters

bundle: enable-lazy-add-line-segments-in-circular-repeaters
intent: Define one clear sentence for the sequence intent.
legacy_public_id: EjqmkxJdGCjeXxExXIhMnw

1. Currently line-segments that originate inside circular repeaters can only be terminated at existing places.
2. Enable lazy-added line-segments inside circular repeater.
3. The interaction begins the same as when adding a line-segment starting from a place inside a circular repeater.
4. However, now the user can drag the mouse and click to create a new place (and echoes).
5. While dragging, the repeater should behave as if both a new related place (and a place-echo-group)  a line-segment (and a line-echo-group) are being added.
6. While dragging, both echo-groups should update simultaneously.
7. The target place-echoes are being added as children of the originating-place-echoes.
8. It the target place-echo is dragged beyond the current repeater size, the axes (and field of influence) need to grow accordingly.

<!-- seq:validation-tests-for-lazy-added-line-segments-in-circular-repeaters -->
## Validation Tests for lazy-added line-segments in circular repeaters

bundle: enable-lazy-add-line-segments-in-circular-repeaters
intent: Define one clear sentence for the sequence intent.
legacy_public_id: COhWZfBwu1qCqmAylThHlA

1. The number of child places creates equals the number of originating places.
2. Each originating place has a new related child place.
3. The number of line-segments created, equals the number of originating places.
4. When one newly created line-segment is deleted, all line-segments are deleted.
5. When one newly created child place is deleted, all the child-places and the line-segments are all deleted.

<!-- seq:circles-inside-circular-repeaters -->
## Circles inside circular repeaters

intent: Define one clear sentence for the sequence intent.
context: [vision]
legacy_public_id: hK6zmvuX4exvFly0o39x8A

1. Introduce circles to repeaters.
2. Start with the simplest: center-anchored circles with a free radius.
3. Then enable anchoring the radius to other places (this establishes connection so can rely on the mapping algorithm for line-segments.
4. Then move on to rim-anchored circles - initially with new center-places (similar to lazy-added line segments).
5. Finally, enable attaching of the centers of rim-anchored circles to other existing places.

### Linked Threads

- [@thread:circles-in-circular-repeaters](./035-circles-in-circular-repeaters.md)


<!-- seq:circular-repeaters-inside-circular-repeaters -->
## Circular Repeaters Inside Circular Repeaters

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-11
legacy_public_id: Eeq_AmKyfzyYopdoj-7V2Q

1. A inner circular repeater can be added to a place on an outer circular repeater.
2. This creates an echo-group of inner-circular-repeaters.
3. The inner circular repeater is a distinctly separate repeater from the outer circular repeater.
4. The inner circular repeater has its own number of axes.
5. The owner place of the inner circular repeater becomes its radial center (and each echo has its own radial center).
6. The positioning adn orientation of drawing objects within each inner circular repeater is around its own radial center.
7. The default orientation of each inner-repeater within the outer repeater is the same as other drawing objects in the outer repeater: it's "north" is facing outwards along the a radial axis that emanates from the center of the outer repeater and passes through each inner-repeater owner place.
8. Places and other drawing objects added to the inner repeater form their own echo-groups within the inner repeater.
9. Each inner-circular-repeater-echo has its own echo groups.
10. For examle: in an outer 4 axis circular repeater; that has an inner 5 axis circular repeater on every axis; when a single place is added on an inner axis (for example on all 5 internal axes) 4 separate echo groups with 5 palce-echoes in each one will be created
11. The inner circular repeater has its own influence field sized to encompass it descendant drawing objects.
12. The outer circular repeater maintains its own influence field sized to encompass its descendant drawing objects (including inner circular repeaters).
13. Changes made to drawing objects inside an inner repeater fan-out both inside the inner repeater itself and to the inner repeater echo group.

<!-- seq:propagate-locking-bending-circles-in-circular-repeater -->
## Propagate locking bending circles in circular repeater

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-11
legacy_public_id: cpTNRpARQzJ-H-GZEu6QFQ

1. When a bending circle is anchored to another bending circle inside a circular repeater, propagate the anchoring transformation to its peers.
2. The locking interaction involves two bending circles at two line-segment-ends that belong to two-line-segments.
3. We will refer to the bending circle that was modified and locked as the dynamic bending circle.
4. We will refer to the bending circle that was not modified as the static bending circle.
5. we will refer to the line related to the dynamic bending circle as the dynamic line.
6. We will refer to the line related to the static bending circle as the static line.
7. Identify if the anchoring transformation adds a bending circle to an existing bend-lock-group or creates a new bend-lock-group.
8. If the static bending circle already belongs to a bend-lock-group, then the dynamic bending circle is being added to that lock-group. In this case, the transformation is add-to-bend-lock-group.
9. If the static bending circle does not already belong to a bend-lock-group, then a new bend-lock-group is being created and both circles are being added to it. In this case the transformation is created-bend-lock-group.
10. For each of the peers identify the dynamic bending circle and the static bending circle.
11. At each of the peers perform apply the correct transformation (add or create).

<!-- seq:propagate-resizing-of-locked-bending-circles-in-circular-repeater -->
## Propagate resizing of locked bending circles in circular repeater

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-11
legacy_public_id: qLC5fLakRTxDW1EitZDMWw

1. When a bend-lock-group is selected (either by the circles themselves or their centers) and resized, the resize transformation should propagate throughout the repeater.
2. The seleced bend-lock group correlates to a place in the repeater and that place belong to an echo-group.
3. The selected bending circles should move as one.
4. Simultaneously, all the other bend-lock-groups should also move together.
5. These directives should take precedence over existing propagation directives.
6. Existing propagation directives treat each bending-circle as part of a group and will therefore try to move each bending circle group (within the bend-lock-group) separately.

<!-- seq:moving-related-on-axis-places -->
## Moving related on-axis places

bundle: moving-related-on-axis-places
intent: Define one clear sentence for the sequence intent.
status: ready
status_date: 2026-07-23
legacy_public_id: WPvYlKcXqB8dza0_f72-9w

1. To illustrate the situation consider a circular repeater with PlaceA echoes.
2. When adding a related placeB to PlaceA, it is now possible to snap placeB to an axis.
3. Currently, when PlaceA is moved, PlaceB will move with it and that move, in turn, can pull PlaceB off the axis.
4. Staying on the axis should be a priority and movement should behave accordingly.
5. When a related PlaceB is on an axis, is remains on axis and only radial distance change is applied,
6. If PlaceA is moved outward on the repeater, PlaceB should also outwards.
7. If PlaceA is moved inward on the repeater, PlaceB should also move inward.
8. The distance should be relative to their distance from the center of the repeater.
9. If PlaceA is at a distance dA from the repeater center, and PlaceB is a distance dB, when A is moved, dB should move such that the ratio (when moved together by moving PlaceA) dA/dB should remain constant.
10. This does not apply if PlaceB is moved on its own (it is a child of PlaceA and does not cause it to move).

<!-- seq:test-moving-related-on-axis-places -->
## Test moving related on-axis places

bundle: moving-related-on-axis-places
intent: Define one clear sentence for the sequence intent.
legacy_public_id: szFp-wgpWYiASAEWp_CW6w

1. Create a 12-axis circular repeater.
2. Add PlaceA on axis1 with repetition show1 skip1.
3. Add PlaceB related to Place on axis2 and enable mirroring.
4. Draw a line from PlaceA to PlaceB - a star should form.
5. Select and move PlaceB - only it moves and the star changes accordingly.
6. Select and move PlaceA - both PlaceB and PlaceA move together, remain in the same relative distance from the repeater and the star changes accordingly.

<!-- seq:tighten-snap-to-axis-on-circular-repeater -->
## Tighten Snap to Axis on Circular Repeater

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-29
legacy_public_id: xuVWMAbCItfU1B-GNodLjQ

1. Currently snap-to-axis seems to be working when adding places on repeater.
2. It does not seem to work when adding related place within the repeater.
3. Snap-to-axis should always work inside a circular repeater.
4. Whenever a place is positioned within a repeater within the snap distance from an axius, snapping should engage.
5. Currently once snapped on axis the movement on axis feels weak - it is easy to drif off canvas.
6. Once a place is on an axis tighten its grip on the axis (proposal: to snap off axis it has to be pulled away from it to a distance that is twice the snap distance.
