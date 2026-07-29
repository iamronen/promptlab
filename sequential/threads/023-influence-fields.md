---
id: influence-fields
kind: thread
title: Influence Fields
order: 23
legacy_public_id: yByoQGcGVxda4i0xGarMVA
parent: stage-3-clean-canvas
---
# Influence Fields

<!-- seq:defining-fields -->
## Defining Fields

bundle: defining-influence-fields
intent: Every place in the drawing is a potential field.
context: [information-architecture]
legacy_public_id: 8scXWYHNP2kSLREiLoPyaA

1. Fields are currently related to places but in the future they will be related to other drawing constructs (which do not yet exist).
2. A field is an area in the drawing that is influenced by the place(or other drawing construct) to which it is related.
3. When a place (or other drawing construct) is selected the field becomes the selection visualization.
4. A field has a world-space position which is derived from the place (or in the case of other drawing constructs - the place to which they are related).
5. A field has a default circular shape.
6. The size of the field grows and the shape changes when descendants are added to the place (or other drawing constructs).

<!-- seq:initial-field-shape-size -->
## Initial Field Shape & Size

bundle: defining-influence-fields
intent: Define one clear sentence for the sequence intent.
context: [ux-ui]
legacy_public_id: FX6AyPUkCc3M14_sTg_eKA

1. By default the shape of a place field is circular.
2. It's defaut size is 18px or 3% of the smallest canvas dimension (the smaller of the two).

<!-- seq:extended-field-shape-size -->
## Extended Field Shape & Size

bundle: defining-influence-fields
intent: Define one clear sentence for the sequence intent.
context: [ux-ui]
legacy_public_id: jWQTUF4DhgD21gFG_XOzkw

1. A field extends and adapts when children (and descendants) drawing objects are added to its place (or other drawing construct).
2. The field shape should completely engulf all the descendant drawing objects and their fields (add 4 pixels of padding beyond all descendant fields).
3. An extended field emanates from the selected place and encompasses all children and descendants drawing objects.
4. When a field extends beyond it grows to encompass other all the descendant drawing objects.
5. Its shape also adapts to encompass all the descendant drawing objects and is always a convex shape.

<!-- seq:field-visibility -->
## Field Visibility

bundle: defining-influence-fields
intent: Define one clear sentence for the sequence intent.
legacy_public_id: Y2WDPH_dWfh1kAvYhwYPug

1. Fields become visible when a place (or other drawing construct) is selected.
2. The field highlights the area of the drawing that may be effected by the.
3. The field becomes visibility due to a different fill background color.
4. For whitescreen the fill background color is #e9e5de
5. For blueprint the fill background color is: #031434
6. The field has a border and its default color is the same as its background color.

<!-- seq:selected-place-visibility -->
## Selected Place Visibility

bundle: defining-influence-fields
intent: Define one clear sentence for the sequence intent.
legacy_public_id: JbKg7GTKlqeYDuMl8SQJEw

1. Within the field there can be one or more places (if there are descendants).
2. Therefore it is still necessary to indicate which place is the selected place.
3. The selected place will have a ring around it.
4. The ring will be a circle with its center at the place, a radius of 6 pixels and a stroke width of 2 pixels.
5. The ring will pulsate - fade in and out between the page fill color and the place selected-state color.

<!-- seq:field-interactivity -->
## Field Interactivity

bundle: defining-influence-fields
intent: Define one clear sentence for the sequence intent.
legacy_public_id: UxUbu5S8TWcj4OCepkrLzQ

1. Fields should be responive to user interactions.
2. A field is displayed when a place (or other drawing construct) is selected.
3. When descendants places (or other drawing objects) are added to the place (or other drawing object) the field should adapt to it.
4. If for example, a related Place2 is added to Place1, the field for Place1 should extend to encompass Place2 and its (not yet visible field).
5. Place rotation also effects the shape (or orientation) of the influence field

<!-- seq:consultation-questions -->
## Consultation Questions

bundle: defining-influence-fields
intent: Define one clear sentence for the sequence intent.
legacy_public_id: RQMNrc5qUtLSCQfsLzGQvA

1. How is the convex field shape defined and stored?
2. Is the field defined in world-space coordinates and added to the place model?
3. Should the fields be placed first in the drawing order (separately from the place selection highlights)?

<!-- seq:parent-influence-field -->
## Parent Influence Field

intent: When a draign object is selected show both its influence field and the influence field of the parent.
status: made
status_date: 2026-06-24
legacy_public_id: w0gwylpDDS4WWJuV39rWgQ

1. Currently, when a drawing object is selected, its influence field is drawn.
2. For places this is straightforward.
3. For other drawing objects, there is an algorithm that seeks a senior place.
4. For example, for lines, find the senior of the places to which line-segment-ends are anchored.
5. We will refer to the current selection as the primary place influence field.
6. Expand this functionality another step further to show two influence fields nested one inside the other.
7. The inner influence field is the primary place influence field.
8. Find the next parent in the hierarchy and draw another influence field for it - this will be parent influence field.
9. If the primary place influence field is a seed on the canvas then there is no parent place and no parent influence field.
10. The parent influence field should (due to the hierarchy) encompass the primary place influence field.
11. Make the color of the parent influence field a shade darker then the primary influence field.
