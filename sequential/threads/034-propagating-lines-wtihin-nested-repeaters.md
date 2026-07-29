---
id: propagating-lines-wtihin-nested-repeaters
kind: thread
title: Propagating Lines Wtihin Nested Repeaters
order: 34
legacy_public_id: J6kwBIqmQJ4rCPaFQLt4iA
parent: line-segments-and-circular-repeaters
---
# Propagating Lines Wtihin Nested Repeaters

<!-- seq:example-1-line-propagation-within-nested-circular-repeaters -->
## Example 1:  line propagation within nested circular repeaters

intent: Define one clear sentence for the sequence intent.
context: [vision]
legacy_public_id: DHRhhsMkllsuJA7dzxLgxg

1. Scenario: a 4-axis outer repeater with four 3-axis inner repeaters.
2. Add PlaceA on inner-repeater → a family of 12 places is created across 4 inner-repeaters.
3. Select PlaceA-echo on inner-repeater1 (on axis1 of the outer repeater) on axis 1 (the northmost place in teh drawing).
4. Select add line.
5. The selected end-point is also on inner-repeater1 but on axis2
6. The source-place-mapping group is the echo-group within repeater1.
7. The target-place-mapping group is also the echo group within repeater1.
8. The source-address is axis1 and the target-address is axis2.
9. A triangle should therefore form within inner-repeater1.
10. And that should propagate to the other 3 inner repeaters - resulting in four triangles.
11. In the diagram, the green line is the one line that was drawn and the yellow lines are the echoes.

<!-- seq:example-2-line-propagation-across-nested-circuler-repeaters -->
## Example 2: line propagation across nested circuler repeaters

intent: Define one clear sentence for the sequence intent.
context: [vision]
legacy_public_id: xs_wfdhJxH1wqDD3IdQ4pw

1. Scenario: a 4-axis outer repeater with four 3-axis inner repeaters.
2. Add PlaceA on inner-repeater → a family of 12 places is created across 4 inner-repeaters.
3. Select PlaceA-echo on inner-repeater1 (on axis1 of the outer repeater) on axis 1 (the northmost place).
4. Select add line.
5. This time the selected endpoint is on inner-repeater3 (on axis3 of the outer repeater) on axis3.
6. In this case the source-place and target-place are in different inner-repeaters.
7. There is no apparent visual coherence to mapping across repeaters. So we look for a shared context.
8. The shared context for the two places is now the outer-repeater.
9. In the context of the outer repeater the entire family is treated as one echo group of 12 places.
10. The family of 12 is both the source-mapping-group and the target-mapping group (just like in a 12 axis repeater, just with a different geometry).
11. Within that group the source-address is 1.
12. Within that group the target-address is 6.
13. A repetition map should yield something like the illustrared geometry.
14. In the diagram, the green line is the one line that was drawn and the yellow lines are the echoes.

<!-- seq:algorithm-for-mapping-line-propagation-within-nested-circular-repeaters -->
## Algorithm for mapping line propagation within nested circular repeaters

bundle: algorithm-for-mapping-line-propagation-within-nested-circular-repeaters
intent: Define one clear sentence for the sequence intent.
context: [drawing-rendering]
legacy_public_id: nG75hfwoVw1OwCbEiN8qUw

1. This algorithm is armed when a source place belongs to a family (which indicates nested repeaters) and the target place belongs to the same family.
2. For the source and target places, find the nearest-shared parent repeater (if they are in the same repeater they will also be in the same echo-group.
3. A seed repetition-maping takes place within the nearest-shared parent-repeater.
4. The members of the family that are associated with the shared parent repeater are the shared mapping family.
5. Generate consecutive mapping addresses within the shared mapping family  (see: Assigning place addresses across inner repeaters).
6. The shared family becomes both the source and target for the seed mapping group.
7. The source place now has a shared family address.
8. The target place now has a shared family address.
9. Create a line mapping between the source and target mapping groups based on their shared family addresses.
10. The lines are created as an echo-group within the shared-parent repeater (note: though they have a shared definition, their geometries may be different).
11. Check if the nearest shared parent repeater is a child of another outer parent repeater.
12. If there is another outer parent repeater, then the seed line-mapping should be propagated to the peer-repeaters of the nearest shared parent.
13. Each peer is related to a different subset of places within the family.
14. For each peer create and apply peer line-mapping.
15. Repeat this recursively until there are no more parent repeaters.

<!-- seq:assigning-place-address-across-inner-repeaters -->
## Assigning place address across inner repeaters

bundle: algorithm-for-mapping-line-propagation-within-nested-circular-repeaters
intent: Define one clear sentence for the sequence intent.
context: [drawing-rendering]
legacy_public_id: IgLCPqWwaXMCXRMZx7ualQ

1. The input shared-mapping-family lives within a shared parent repeater.
2. Find the center of the shared parent repeater.
3. Scan the parent repeater starting from the world-east (angle = 0).
4. Assign every place in the shared mapping family an angle value based on its position relative to the parent repeater center.
5. Assign every place in the shared mapping family a distance value relative to the parent repeater center.
6. Sort the places in the shared mapping family first by angle, then by distance.
7. Assign each place an mapping-family address based on its position in the sorted list.
8. These addresses are used to generating the mapping within the parent repeater.
