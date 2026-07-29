---
id: repetition-patterns-in-circular-repeaters
kind: thread
title: Repetition Patterns in Circular Repeaters
order: 32
legacy_public_id: MrLIqftiTUXijOp30TwMZw
parent: circular-repeater
---
# Repetition Patterns in Circular Repeaters

<!-- seq:change-the-sort-order-of-possible-repetition-patterns -->
## Change the sort order of possible repetition patterns

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-04
legacy_public_id: vEspHSRaxt6dgk8VfpXO-A

1. Sort the list of possible repetition pattern to feel more like a generative sequence to the user.
2. Sort first by the number of places to show - from lowest to highest.
3. Then sort by the number of places to skip - also from lowest to highest.

<!-- seq:lock-echo-groups-once-a-place-on-a-canvas-has-dependents -->
## Lock echo-groups once a place on a canvas has dependents

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-04
legacy_public_id: Z_oUFTDC9XW8UwbAnwzTyw

1. Repetition pattern govern how many echoes of places are added within a circular repeater.
2. This is safe to do as long as the places-on-the-repeater do not have dependents (related places, circles, line segments, etc.)
3. Once places-on-repeaters do have dependents it should not be possible to change the repetition pattern.
4. The repetition pattern should be displayed as a readonly value that cannot be changed.
5. If all dependents are removed from a place-on-a-repeater then it should be once again possible to modify its repetition pattern.

<!-- seq:show-axis-numbers-when-selecting-repetition-pattern -->
## Show axis numbers when selecting repetition pattern

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-04
context: [ux-ui]
legacy_public_id: 6-xo79t7REVzmpyNex01aA

1. Setting a repetition pattern includes selecting a start axis
2. Currently, this can be difficult to do because axis-numbers are not displayed when a place on a repeater is selected (they are only displayed when the repeater itself is selected).
3. Fix this by showing axis-number when a place on a repeater is selected and it is possible to change repetition pattern.
4. However, the background color for the axis boxes should not be the selected yellow since the circular repeater is not selected.
5. Instead the background color should be the same as the color use to render guides - so that the numbers look like extension of the repeater axes.
6. When a place on a repeater is selected and it is not possible to change 
   the repetition pattern show axis numbers (same style as above) but only 
   for axes that participate in the selected-place echo-group
