---
id: bending-line-segments
kind: thread
title: Bending Line Segments
order: 28
legacy_public_id: RLa9Y2aYIv0pBClnP1QIyA
parent: genesis
---
# Bending Line Segments

<!-- seq:defining-line-bending -->
## Defining Line Bending

bundle: defining-line-bending
intent: Define one clear sentence for the sequence intent.
context: [vision]
legacy_public_id: 1bh5q5FlFshage0Ll9qn2w

1. A line-segments can be bent at one or both line-segment-ends.
2. Line bending is expressed and controlled using a rim-anchored circular guide that is anchored to a line-segment-end-place.
3. The shape of the bend is decided by the radius of the circular guide and its placements relative to the line-segment-end-place.
4. Compound bends are possible when bends are applied to both line-segment-end-places.
5. Long complex lines are made up of multiple line-segments with compound bends,

<!-- seq:line-segment-end-bend-geometry -->
## Line-Segment-End Bend Geometry

bundle: defining-line-bending
intent: Define one clear sentence for the sequence intent.
context: [drawing-rendering]
legacy_public_id: KCQn6xVvsURweyI7s4RuEg

1. We will refer to rim-anchored circular guides anchored to line-segment-end-places as bending circles.
2. We will refer to an imaginary straight line connecting two places as the direct path.
3. Bending occurs when a bending circle crosses the direct path.
4. It is possible for a bending-circle to be positioned in a way that does not cross the direct path. In such cases, no bending occurs.
5. When a bend does occur the line wraps around the part of the bending circle that crosses its path.
6. The direction of the bend is determined by the position of the bending circle relative to the direct path.
7. The line bends on the side of the direct path that is opposite to the side in which the bending circle is positioned. Eg: if the bending circle is positioned to the right of the direct path, the line will bend to the left of the direct path.
8. If the bending circle is placed exactly on the direct path, toss a coin to decide which way the bend should go and remember the result for the duration of the bend-transformation.
9. The line-bending experience should feel as if the bending circle is pushing against the line.

<!-- seq:ux-for-bending-a-line-segment -->
## UX for Bending a Line-Segment

bundle: defining-line-bending
intent: Define one clear sentence for the sequence intent.
context: [ux-ui]
legacy_public_id: 5ePXwQ7lL9z_m1717pKrYg

1. Bending is made available to the user when a straight (not arced) line-segment is selected.
2. A helper is shown on each line-segment end that is not already bent.
3. Each helper has a "Bend here" button.
4. When a "Bend here" button is pressed the helper disappears and a default bending circle is staged at that line-segment-end.
5. The bending circle default radius is 25% of the length of the direct path.
6. The bending circle default place is at a distance of half the radius from the directh path.
7. A coin toss decides on which side of the direct path the bending circle is placed.
8. These bending defaults should lead to a softly bent line-segment-end.
9. This can be repeated on both of the line-segment-ends.
10. If it is repeated on both line-segment-ends, the other bending circle should be placed on the opposite (relative to the first coin toss) side the direct path.

<!-- seq:ux-for-deleting-a-bend -->
## UX for deleting a bend

bundle: defining-line-bending
intent: Define one clear sentence for the sequence intent.
context: [ux-ui]
legacy_public_id: NaekouVsUmRUEHnP67KgRg

1. Select the bending circle
2. Delete the bending circle.

<!-- seq:bending-circles-and-influence-fields -->
## Bending Circles and Influence Fields

bundle: defining-line-bending
intent: Define one clear sentence for the sequence intent.
context: [drawing-rendering]
legacy_public_id: DcxHP17UFzIdaKf2383snA

1. Each bending circle it is own field.
2. However bending fields also have a special relationship with line-segments.
3. So, when one or more bending fields are applied to a line-segment they should be included in the influence field of the line-segment and in the influence fields of parent places.

<!-- seq:a-bending-circle-is-a-circle -->
## A Bending Circle is a Circle

bundle: defining-line-bending
intent: Define one clear sentence for the sequence intent.
context: [vision, ux-ui]
legacy_public_id: mp5jQUkoYwGG8xOTWd1ovw

1. Bezier-curves is a popuplar approach to line (and path) bending in many graphic software tools.
2. Most users do not understand how Bezier curves work, they merely manipulate their handles in ordet to get a desired curves.
3. The handle location of Bezier curves make no sense and are not considered a part of the overall drawing. They are only visible when performing line-bending, then they dispappear.
4. This is a typical example of the mentality of creating through assembly in which fragments are brought together to create the impression of a whole.
5. This drawing application aspires to a deeper sense of wholeness and assumes that all elements are fields that effect each other (hence places and circles have field, hence influence fields, etc.).
6. In that spirit it is important to remember that circles are first and foremost active fields in the drawing.
7. When they are placed in relation to line-segment-ends they also function is bending circles.
8. But they are still first-class citizens in the drawing.
9. By default they are created as guides, but they can be transformed into visible lines.
10. Places can be placed on them and other things can be placed in relations to those places.
11. When arcs will be introduced it will be possible to draw arcs on them (for example to add a twist at the end of a bend).

<!-- seq:retroactively-added-directives-needed-for-correct-bending-specification -->
## Retroactively added directives needed for correct bending specification

bundle: retroactively-added-directives-needed-for-correct-bending-specification
intent: These directives were collected from the LLM retroactively after six rounds of corrections
context: [vision]
legacy_public_id: 8NEHPNCGcbM13EeIS7UgXw

1. Rim-Anchored Bending Circles - correctly integrating bending circles.
2. When Bending Activates - when bending should and should not be performed.
3. Single-End Bend Path Shape - how to correctly bend one line-segment-end
4. Compound Bends at Both Ends - how to correctly bend both line-segment-ends.
5. Bend Direction and the “Push” Metaphor - how bending should feel
6. Default Bending Circle Placement (Staging) - initial placing of bending circles to illustrate bending potential
7. Rendering Bent Strokes - generating smooth bending lines
8. Bending Circles in the Field Ecology - protecting the primary role of circles (even when they are bending circles).
9. Transformation and History
10. Summary Invariants (Contact Tests)

<!-- seq:rim-anchored-bending-circles -->
## Rim-Anchored Bending Circles

bundle: retroactively-added-directives-needed-for-correct-bending-specification
intent: Define one clear sentence for the sequence intent.
legacy_public_id: uI9Y3hge178A51D8B5CbBg

1. A bending circle is rim-anchored to its line-segment-end place: that place lies on the circle’s circumference, not merely near it.
2. The rim-anchored place remains the segment endpoint throughout staging and after commit.
3. The bending circle’s center is a separate place — staged as a draft center place and shown with a center handle, following the same rim-anchored staging pattern used for place-to-center circular fields.
4. On commit, the persisted field records both: the center place as ownerPlaceId, and the rim-anchored endpoint place as rimAnchorPlaceId, with segment binding via ownerKind: 'segmentEnd'.
5. The default radius is chosen so the rim anchor lies on the circle: distance from center to rim anchor equals the field radius.
6. Dragging the center handle moves the center place; the radius updates from center-to-rim distance so the rim anchor stays on the circle.

<!-- seq:when-bending-activates-crossing-the-direct-path -->
## When Bending Activates (Crossing the Direct Path)

bundle: retroactively-added-directives-needed-for-correct-bending-specification
intent: Define one clear sentence for the sequence intent.
legacy_public_id: ImOIkeIg7qtPdeCdiCIaAg

1. We distinguish contact with the direct path from crossing the direct path.
2. A bending circle contacts the direct path when the closed segment between the two endpoint places intersects the circle — including contact at an endpoint only.
3. Bending activates only when the circle intersects the interior of the direct path — the open segment between endpoints, excluding endpoint-only tangency.
4. If a bending circle is positioned so that only the rim-anchored endpoint touches the circle boundary and the chord does not pass through the circle’s interior, no bending occurs; the segment remains straight along the direct path.
5. This rule applies equally to committed bends and to live preview while staging or dragging.

<!-- seq:single-end-bend-path-shape -->
## Single-End Bend Path Shape

bundle: retroactively-added-directives-needed-for-correct-bending-specification
intent: Define one clear sentence for the sequence intent.
legacy_public_id: 5VnhOvMIyomCH7YxawCGAg

1. When bending activates at one end only, the visible path is composed of a minor circular arc and a straight segment.
2. The minor circular arc on the bending circle from the rim anchor to a contact point, then
3. The straight segment from that contact point to the other endpoint place.
4. The contact point is the external tangent point from the remote endpoint to the bending circle — the point where a straight approach from the far end touches the circle without entering it.
5. The arc is always the minor arc (angular span not greater than a semicircle) from rim anchor to contact point.
6. When two tangent candidates exist, choose the one that yields the shorter minor arc to the rim anchor, so the line does not travel the long way around the circle.
7. The straight leg from contact point to the remote endpoint must remain external to the bending circle; the stroke may touch the circle only on the arc portion.

<!-- seq:compound-bends-at-both-ends -->
## Compound Bends at Both Ends

bundle: retroactively-added-directives-needed-for-correct-bending-specification
intent: Define one clear sentence for the sequence intent.
legacy_public_id: v-1UaaHeEXZmlWrtzsYitw

1. When bends are active at both line-segment ends, the path is not built by applying each end’s bend independently and connecting through the far endpoint.
2. Instead, the path is composed of two minor arcs and a straight bridge.
3. A minor arc on the start bending circle (start rim anchor → start contact point),
4. A straight bridge between the two contact points,
5. A minor arc on the end bending circle (end contact point → end rim anchor).
6. The two contact points are chosen jointly so the bridge is a common tangent to both bending circles.
7. When the two circle centers lie on opposite sides of the direct path (S-curve intent), use an external common tangent pair.
8. When the two circle centers lie on the same side of the direct path (C-curve intent), use an internal common tangent pair when geometry permits.
9. The open bridge segment must not intersect the interior of either bending circle. The stroke must not cut through either field; it may touch each circle only at the contact points and along the boundary arcs.
10. If no valid common-tangent pair satisfies arc and clearance constraints, fall back gracefully (do not silently draw a chord through both fields).

<!-- seq:bend-direction-and-the-push-metaphor -->
## Bend Direction and the “Push” Metaphor

bundle: retroactively-added-directives-needed-for-correct-bending-specification
intent: Define one clear sentence for the sequence intent.
legacy_public_id: Dx5y7Cm5ZmvhyGfXCb_kGg

1. The line bulges on the side of the direct path opposite the bending circle center, as originally stated.
2. The bending circle should feel as though it is pushing the stroke away from its center side.
3. For compound bends, opposite-side placement of the two circles produces an S-curve: the stroke bulges to both sides of the direct chord.
4. When a second bend is staged or committed, its default placement must put the center on the opposite side of the direct path relative to the first bending circle (whether that first bend is committed or still pending).

<!-- seq:default-bending-circle-placement-staging -->
## Default Bending Circle Placement (Staging)

bundle: retroactively-added-directives-needed-for-correct-bending-specification
intent: Define one clear sentence for the sequence intent.
legacy_public_id: KVOhXz5flMeLbdGx-qxrNQ

1. The neutral geometric reference is placement where the rim radius at the anchor is perpendicular to the direct path (90° between chord direction and center-to-rim direction). That placement contacts the direct path at the endpoint only and does not activate bending.
2. The default staged placement is intentionally non-neutral: the center is tilted from perpendicular toward the segment interior so the circle crosses the direct path interior and a soft bend is visible immediately on “Bend here”.
3. The default acute angle between the direct path and the rim radius at the anchor is approximately 60° (equivalently, a 30° tilt from the neutral perpendicular placement toward the other endpoint).
4. The center offset from the rim anchor preserves rim-on-circle constraint: offset length equals radius; direction combines perpendicular and chord-direction components.
5. Default radius remains 25% of direct path length (subject to minimum circular field radius).
6. Which perpendicular side receives the default tilt is still decided by coin toss when no other bend exists on the segment; when a bend already exists at the other end, the side is chosen to place the center on the opposite side of the direct path from the existing bend.
7. Staging a bend should show a soft bent preview at the affected end without requiring the user to drag the circle into an effective position first.

<!-- seq:rendering-bent-strokes -->
## Rendering Bent Strokes

bundle: retroactively-added-directives-needed-for-correct-bending-specification
intent: Define one clear sentence for the sequence intent.
legacy_public_id: W3LsKfkC8Mu95n26PnI5yg

1. Bent segments are rendered as polylines in world space; circular portions are sampled arcs, not Bézier handles.
2. Arc sampling must be dense enough that bends read as smooth curves at normal zoom and do not reveal coarse straight fragments when zoomed in.
3. Sample count scales with arc length, circle radius, and a maximum angular step per segment so large bending circles do not appear faceted.

<!-- seq:bending-circles-in-the-field-ecology -->
## Bending Circles in the Field Ecology

bundle: retroactively-added-directives-needed-for-correct-bending-specification
intent: Define one clear sentence for the sequence intent.
legacy_public_id: p44xGTweO2ZaRrsarETAww

1. A bending circle remains a first-class circular field while performing bend duty; segment binding is an additional role, not alternate ownership without a place.
2. Each segment end may have its own independent bend field at a shared junction place; fields are distinguished by segment binding, not by endpoint place alone.
3. While a bend is pending at one end, helpers hide at that end; the opposite end’s helper remains available and respects the pending bend when choosing opposite-side default placement.
4. Bend fields participate in influence-field geometry via center position and subtree membership like other circular fields anchored through places.
5. Deleting a bend field restores a straight segment at that end; deleting a segment removes bend fields bound to that segment only.

<!-- seq:transformation-and-history -->
## Transformation and History

bundle: retroactively-added-directives-needed-for-correct-bending-specification
intent: Define one clear sentence for the sequence intent.
legacy_public_id: phyEpO-BYFAFf7jQg65agg

1. Staging a bend preserves line-segment selection so the user stays oriented on the segment being shaped.
2. Committing a rim-anchored bend creates or updates the center place, the circular field row, and segment binding in one transformation entry suitable for undo/redo.
3. Rejecting or replacing a pending bend clears draft center place and staged field without affecting committed geometry elsewhere.

<!-- seq:summary-invariants-contact-tests -->
## Summary Invariants (Contact Tests)

bundle: retroactively-added-directives-needed-for-correct-bending-specification
intent: These are falsifiable checks that the implementation should satisfy.
legacy_public_id: c6V3B-ZCUcXJ22mvPSxl9g

1. Fail-safe straight: Circle off-chord with endpoint-only rim contact → straight direct path.
2. Immediate soft bend: Default “Bend here” → interior crossing → visible bend at that end without drag.
3. Short arc: Single-end bend → minor arc, no long-way-around wrap.
4. S-curve bridge: Dual-end opposite-side bends → bridge is external tangent; no stroke through either field interior.
5. Opposite second end: Second default placement pushes the opposite way from the first.
6. Smooth arc: Zoomed view does not reveal unacceptably coarse arc faceting.

<!-- seq:extended-bending-helpers-select-and-delete -->
## Extended bending helpers: select and delete

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-04
context: [ux-ui]
legacy_public_id: xCNHACQ9e4aLEntPg0KRXA

1. Currently helpers are shown for creating bends at line-segment ends.
2. When a line is selected show helpers for existing bends.
3. A helper for an existing bend has two options stacked vertically.
4. The first option is modify bend - this selects the bending circle center place (which default to move)
5. The second option is delete bend - this deletes the bending circle.

<!-- seq:bend-junctions -->
## Bend Junctions

bundle: bend-junctions
intent: Enable bend junctions to create smooth joins between line segments
context: [information-architecture]
legacy_public_id: 2TZhMYsQzOfbWATpYBnl4A

1. When two line-segments connect at a place, they each have a line-segment-end at that place. Each line-segment end can have a bending circle.
2. When the two bending circles are created they will create some kind of pointed join.
3. In order to achieve a smooth join, the two bending circles need to be locked together (positioned in the same place and with the same radius).
4. In order to facilitate this there needs to be a way to lock together bending circles.
5. It is important that this not be a unification of two bending circles into one since the two bending circles can still be separated and operate on each line-segment separately
6. This may also apply to more than 2 line-segments (though it will result in varying degrees of smoothness) that all bend around the same bendign circle to the same point.
7. Establish bend locking groups as a mechanism for locking together two or more bending circles.

### Linked Threads

- [@thread:bend-circle-locking](./029-bend-circle-locking.md)


<!-- seq:rendering-bend-locking-groups -->
## Rendering Bend Locking Groups

bundle: bend-junctions
intent: Define one clear sentence for the sequence intent.
context: [drawing-rendering]
legacy_public_id: oO28XxhH6JEBSiYeMAbogA

1. When locking together two (or more) bending circles there can be a conflict in rendering directives.
2. Currently, the direction of the bend (the push into the line), is decided for each line-segment separately.
3. The bend is decided by the position of the bending circle center relative to the direct path between the two line-segment-ends.
4. When locking two bending circles the bend-by-direct-path directive can get in the way of achieving a smooth bend.
5. Another geometric directive is therefore required for lock bending circles.
6. The bend direction will be decided based on an imaginary axis that passes through the junction point itself (where all the line segments connect) and the center of the bending circle. We will call this the bend-lock-axis.
7. The bending circle push direction will be determined for each line-segment based on the position of the other (non-joined) line-segment-end relative to the bend-lock-axis.
8. If, for example, the other line-segment-end is to the right of this bend-lock-axis, then the line will bend (bulge) to the right.
9. In this way each line will bend based on its placement relative to the ibend-lock-axis.
10. All the lines will bend around the same bendign circle and converge at the junction point.
