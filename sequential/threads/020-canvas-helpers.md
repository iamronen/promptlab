---
id: canvas-helpers
kind: thread
title: Canvas Helpers
order: 20
legacy_public_id: V2_jfK2GvOKy4xWZubdQWg
parent: canvas-interactions
---
# Canvas Helpers

<!-- seq:enhance-handles -->
## Enhance Handles

bundle: enhance-handles
intent: Define one clear sentence for the sequence intent.
context: [ux-ui]
legacy_public_id: hhYxfWmmMy0ctw2YhEtLGQ

1. Handles are meant to clearly communicate "this is where you can do something on the canvas."
2. Currently this can be confusing since sometimes handles are places on the canvas and sometimes they are temporary visual handles that do not persist.
3. Temporary handles appear for example when setting the radius of a center-anchored circle or when rotating a selected place.
4. Places act as handles when they themselves can be moved.
5. This creates some inconsistency, for example: when moving a rim-anchored circle its center place switches colors between yellow when selected, green when being moved.
6. In order to make this more consistent we will make a few changes.
7. The handle role takes precedence over the place role. If at any given time a place is also  a handle, its primary role is being a handle.
8. Distinguish handles from places by color and shape.
9. Handles should always be green.
10. Their shape should be a square whose dimension it twice the size of diameter of a place circle.
11. 

<!-- seq:handle-enhance-outcomes -->
## Handle Enhance Outcomes

bundle: enhance-handles
intent: Define one clear sentence for the sequence intent.
legacy_public_id: rqgNnWU9YeqcmyRkCaNoIw

1. When a place is selected and the move tool is active the place looks like a handle (green square)
2. When a place is selected and the rotate tool is selected, the place looks like a selected place and the end of the rotate axis becomes the green handle.
3. When a rim-anchored circle is selected its center place looks like a handle.
4. When a center-anchored circle is selected, the place on the edge used for modifying the radius looks like a handle.

<!-- seq:complementary-handle-enhancemens -->
## Complementary Handle Enhancemens

bundle: enhance-handles
intent: Define one clear sentence for the sequence intent.
legacy_public_id: ZIOwZG6GyG8nf_Es3C8rpQ

1. Change the rotation axis to the same green color as handles.
2. When a handle modifies the radius of a circle drag a temporary guide-line from the handle to the center of the circle that is being modified.

<!-- seq:enhance-handle-design-and-add-text -->
## Enhance handle design and add text

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-03
legacy_public_id: ElqqLpT42iG8D_0xrSTIxQ

1. Keep the connector thickness regardless of zoom level.
2. Extend both the diagonal and horizontal parts of the connector (3 times longer then current length).
3. Replace bend icons with literal text "Add Bend"

<!-- seq:adjust-connector-lines-to-avoid-overlapping-lines -->
## Adjust connector lines to avoid overlapping lines

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-04
legacy_public_id: aouys6fXqTdPVlhQRAFwNw

1. As drawing complexity increases, so does the likelihood that the helper connector lines overlap or run closely parallel to other existing lines (be they guides or artifacts).
2. The horizontal line can overlap with other horizontal lines (guides, visible artifacts, axes, etc.)
3. The angular section (currently always at 45 degrees) of handle connections can also overlap with angled lines (guides, visible artifacts, axes, etc.).
4. When this happens, the helpers collide with the drawing and it can be difficult to trace the place to which the helper is pointing.
5. When rendering helpers, check to see if there are potential collissions and if there are, change the angled part of the connector to avoid them.

<!-- seq:improve-helper-layout -->
## Improve Helper Layout

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-05
legacy_public_id: PYoew-72YIHIJFILH8kofw

1. When a line-segment bent on both ends is selected, four helpers currently appear (2x modify bend + 2x delete bend).
2. Currently this creates a very crowded outcome where the helpers can overlap each other and block the view of the underlying line-segments and bending circles being modified.
3. The current layout feels as it all the helpers are, as if crowded into the influence fielf of the line-segment.
4. Consider the layout of helpers that appear together as a group.
5. Keep visual disruption to a minimum by giving preference to an arrangement that keeps them "outside" the influence field.
6. Avoid, where possible, helpers overlapping each other or crossing each other's paths.

<!-- seq:unify-multiple-helpers-at-one-place -->
## Unify Multiple Helpers at one Place

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-09
context: [ux-ui]
legacy_public_id: Y0ErD2I_eFREsb4NkucwoQ

1. There are situations in which a selected drawing object has multiple relevant helpers showing at the same time.
2. For example: a selected line-segment has at one (or both) of its ends a bending circle that is part of a bend-lock-group. That place will have a helper to “Modify Bend” and “Unlock Bend”.
3. Currently this results in two separate helpers.
4. When this happens, create a single helper (one connector and one body) that has two action items in it.

<!-- seq:helpers-on-lines-circles-repeaters -->
## Helpers on Lines, Circles & Repeaters

intent: Define one clear sentence for the sequence intent.
status: preparing
status_date: 2026-07-05
legacy_public_id: 6CZj4truAUMMASbdBkWJAQ

1. Currently helpers are associated with places.
2. Helpers need to be expanded to be able to reference non-place drawing objects such as line-segments, circles, repeaters etc.
3. Core scenario: the "delete bend" helper needs to be linked to the bending circle and not to the
