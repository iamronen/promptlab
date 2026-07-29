---
id: bend-circle-locking
kind: thread
title: Bend Circle Locking
order: 29
legacy_public_id: na8tjp3_7AyuDfQXX4tOgA
parent: bending-line-segments
---
# Bend Circle Locking

<!-- seq:drag-to-lock-bending-circles -->
## Drag to lock bending circles

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-06
context: [ux-ui]
legacy_public_id: 2slmqoaupZ0oLCmlrVruDQ

1. This is an interaction pattern similar to locking the radius of a center-anchored circle to a place.
2. This operation is possible between two bending circles whose line-segment-ends are anchored to the same place.
3. We will refer to the bending circle that is being moved as the moving bending circle.
4. We will refer to the circle that is being approach as the static bending circle.
5. When the center of the moving bending circle comes within snapping distance of the center of the static bending circle, show a helper anchored at the center of the static bending circle with the label "Join Bending Circles".
6. When the center of the moving bending circle moves out of the snapping distance of the center of the static bending circle, hide the helper.
7. When the center of the moving bending circle is dropped within the snapping distance of the center of the static bending circle, lock the two bending circles together.
8. If the static bending circle is already part of a bend-lock-group, then add the moving bending circle to that bend-lock-group.
9. If the static bending circle is not already part of a bend-lock group, then form a bend-lock group between the two bending circles at the position of the static bending circle.

<!-- seq:drag-to-unlock-bending-circles -->
## Drag to unlock bending circles

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-06
context: [ux-ui]
legacy_public_id: S76JbyHSr8dVZwo-XX5j1w

1. This is an interaction pattern similar to unlocking the radius of a center-anchored circle from a place.
2. When a line-segment is selected and it has a bending circle, and the bending circle is part of a bend-lock-group, show a helper at the center of the bending circle with a label "Detach Bending Circle".
3. We will refer to the bending circle that is being detached as the moving bending circle.
4. We will refer to the circle that is being left behind as the static bending circle.
5. If the helper is clicked remove the moving bending circle from the bend-lock-group.
6. If the static-bending circle is the only bending circle left in the bend-lock-group then delete the bend-lock-group itself.
7. Reposition the moving bending circle center outside the snap-zone of the static moving center.
8. The new position should remain along the bend-lock-axis moved away from both the junction point and the static-bending circle center.

<!-- seq:transforming-a-bend-lock-group -->
## Transforming a bend-lock-group

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-06
legacy_public_id: nEeW7xlp6QsKo1-SQjxenA

1. Identify when selecting a bending circle that is a member of a bend-lock-group.
2. In the secondary toolbar the title should say "Bending Circles (n)" (notice the addition of a plural "s" and the number of bending circles in the bend-lock-group.
3. Apply transformations made to the one selected bending circle, to all the bending circles together and at the same time (almost like an echo-group).
4. The delete transformation should delete all of the bending circles in the bend-lock-group.
5. The move transformation (dragging the center to a new position) should move centers for all the bending circles in the bend-lock-group.
6. Rotation should also be applied to all the bending circles in the bend-lock-group.
