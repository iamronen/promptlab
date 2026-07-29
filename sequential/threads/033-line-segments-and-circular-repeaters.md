---
id: line-segments-and-circular-repeaters
kind: thread
title: Line Segments and Circular Repeaters
order: 33
legacy_public_id: lx_QHK3uyenyWGs0feNz9A
parent: circular-repeater
---
# Line Segments and Circular Repeaters

<!-- seq:line-segment-and-circular-repeater-scenarios -->
## Line-segment and Circular Repeater Scenarios

intent: Define one clear sentence for the sequence intent.
context: [vision, problem-statement]
legacy_public_id: ziYRPMN6_vTRjyWwtq98Ag

1. There are numerous relationship scenarios for adding lines that originate inside repeaters, each of which forms will yield different outcomes.
2. Scenario 1: Within one repeater & within one echo-group: line segments are repeated within a single echo-group.
   Example: equilateral polygons.
3. Scenario 2: Within one repeater & between two echo groups: line segments are repeated between two echo-groups
   Example: in a 12 axis circular repeater, two sets of places in alternating repetition can be connected to create a 6 pointed star.
4. Scenario 3: Between two echo groups in two different repeaters: it is possible to connect a line from a place in one repeater (and one echo group) to another repeater (and another echo group).
   Example: the same star described above can be created with two 6 axis circular repeaters anchored at the same parent place where one is rotated by 30 degrees and where the lines connect between the two repeaters to form the star.
5. Scenario4: From inside a repeater - to a place outside a repeater: a line segment from inside a repeater connects to a place outside the repeater - creating a group of converging lines.
   Example: the place to which the circular repeater is an example of a place outside the repeater itself and drawing line-segments from an echo-group within the repeater would create lines converging into its center. This could be used, for example, to draw visible lines along repeater axes.

<!-- seq:create-select-delete-line-segment-in-circular-repeater -->
## Create, Select & Delete Line Segment in Circular Repeater

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-02
context: [ux-ui]
legacy_public_id: HLSNJDBPEiLoNeuaJs6pbA

1. Use the existing add line transformation from placeA to placeB to create line-segments that originate within a repeater.
2. When a circular repeater is selected add the “Add line Segment” operation to its add-menu.
3. The transformation behavior should adapt when the originating place is inside a circular repeater.
4. When it is inside a circular repeater, lazy-add is disallowed, and the user needs to click on another existing destination place.
5. A new line-segment appears between the selected start and end places.
6. The repeater then examines the user interaction and determines if and what repetition is possible.
7. If repetition is not possible, then the outcome will be just the one line-segment explicitly created by the user.
8. If repetition is possible, then the outcome will transform the single line-segment into a line-segment echo-group.
9. When a line-segment is selected and it is a part of an echo-group, then all the line-segments in the echo group are selected.
10. When a line segment is deleted and it is part of an echo-group, then all the line-segments in the echo group are deleted.

<!-- seq:logic-lines-between-two-echo-groups -->
## Logic: lines between two echo-groups

bundle: logic-lines-between-two-echo-groups
intent: Define one clear sentence for the sequence intent.
context: [drawing-rendering]
legacy_public_id: qkQZWgfvDanMzTYI3S-sMQ

1. Scenarios 1, 2 and 3 can all be treated logically as line-segments between two echo-groups.
2. In scenario 2 - the source and the target are the same echo-group.
3. In scenario 3 - the source and the target are two echo-groups within the same repeater.
4. In scenario 4 - the source is an echo-group in one repeater and the target is an echo-group in another repeater.

<!-- seq:repetition-mapping-vocabulary -->
## Repetition Mapping Vocabulary

bundle: logic-lines-between-two-echo-groups
intent: Define one clear sentence for the sequence intent.
context: [drawing-rendering]
legacy_public_id: o29WTnO0GNzCKH3ng3U3uQ

1. The user interaction provides an interaction-source-place and an interaction-destination-place.
2. The interaction-source-place belongs to an interaction-source-echo-group.
3. The interaction-destination-place belongs to an interaction-destination-echo-group.
4. Repetition is possible if a repetition map can be created between the two echo groups.
5. A repetition map is a list of correlated-place-pairs: a place in one echo-group and a place in the other-echo-group.
6. The interaction-source-echo-group has a mapping-start position which is the position of the interaction-source-place within the echo-group.
7. The interaction-destination-echo-group has a mapping-start-position which is the position of the interaction-destination-place within the echo-group.
8. The source-place-echo-group and the destination-place-echo-group may have different sizes (number of echoes in each group).
9. We will refer to the smaller echo-group as the mapping-source group (with its correlated mapping-start-position).
10. We will refer to the larger echo-group as the mapping-target-group (with its correlating mapping-start-position).
11. If the two groups are the same size the interaction-source-echo-group will be the mapping-source-group and the interaction-destination-echo-group will be the mapping-target-group.
12. A line-segment will be created from every place in the mapping-source-group to a correlated place in the mapping-target-group.
13. Calculate a mapping-multipliier by dividing the number of places in the mapping-target-group by the mapping-source-group.
14. If the mapping-multiplier is a whole number, a mapping between the two echo-groups is possible.
15. If the mapping-multiplier is not a whole number, then a single line-segment is drawn connecting the interaction-source-place and interaction-destination-place.

<!-- seq:repetition-mapping-logic -->
## Repetition Mapping Logic

bundle: logic-lines-between-two-echo-groups
intent: Define one clear sentence for the sequence intent.
context: [drawing-rendering]
legacy_public_id: XVtET3sbRtBtHYbQIooG8w

1. For every place in the mapping-source-group, iterate through both the mapping-source-group (starting from its mapping-start-position) and the mapping-target-group (starting from its mapping-start-position).
2. Add to the repetition map an entry for the mapping-source-group place and the mapping-destination-place.
3. Advance one position in the mapping-source group.
4. Advance mapping-multiplier positions in the mapping-destination-group.
5. Repeat until all the place in the mapping-source-group have been added to the repetition map.
6. The repetition map is transformed into a line-segment-echo-group (using the repeater-axis address of each place) where each entry is a line-segment-echo.

<!-- seq:one-repeater-example -->
## One Repeater Example

bundle: logic-lines-between-two-echo-groups
intent: Define one clear sentence for the sequence intent.
context: [problem-statement]
legacy_public_id: BoewHpgOLYS8M2YXsjK88g

1. Setting: a single 12-axis circular repeater.
2. A first echo-group  is added starting with axis 1 with a pattern of show-1 skip-3.
3. A second echo-group is added starting with axis2 with a patter of show-3 skip-1.
4. A line is drawn from a place on axis-1 to a place on axis-2.
5. As a result en echo-group of three line-segments is created.
6. A 1st line-segment from the place on axis-1 to the place on axis-2.
7. A 2nd line-segment from the place on axis-5 to the place on axis-6.
8. A 3rd line-segment from the place on axis-9 to the place on axis-10.
9. The same visual outcome would have occurred if a line-segment was drawn from the place on axis-2 to the place on axis-1.
10. The same visual outcome would have occurred if a line-segment was drawn from the place on axis-5 to the place on axis-6.
11. The same visual outcome would have occurred if a line-segment was drawn from the place on axis-10 to the place on axis-9.

<!-- seq:two-repeater-example -->
## Two Repeater Example

bundle: logic-lines-between-two-echo-groups
intent: Define one clear sentence for the sequence intent.
context: [problem-statement]
legacy_public_id: O0yDprBlm-gpBLDAp2BiLA

1. Two circular repeaters are anchored to the same place in the same orientation.
2. CircularRepeater1 is a 12 axis repeater.
3. It has a single echo-group starting at axis 1 with a pattern of show-1 skip-3.
4. Circular Repeater2 is a 12 axis repeater.
5. It has a single echo-group starting at axis 2 with a pattern of show-3 skip-1.
6. A line segment is drawn from the place on CircularRepeater1 - Axis1 to the place on CircularRepeater2 - Axis2.
7. This should yield the same visual outcome described in example1

<!-- seq:propogate-line-bending-in-circular-repeaters -->
## Propogate Line Bending in Circular Repeaters

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-03
context: [information-architecture, ux-ui]
legacy_public_id: 1-cb696FhyLtrBybAWCO0g

1. Currently, when a line inside a repeater is selected, all the lines in the echo-group are selected, but bend helpers are shown only for the selected line.
2. This is a good outcome and should be kept. Adding handles to all 
   the lines in the echo group would create a lot of unhelpful visual 
   noise.
3. If for any reason a user wants to bend another line-segment, they can select it and the helpers would appear in relation to it.
4. When a bend is added, display bending circles on all the lines in the line-echo-group.
5. This should result in a bending-circle-echo-group.
6. The initial effect of the bending circle should be applied to all the lines in the line-echo-group.
7. Selecting a bending circle should select all the bending circles in the bending-circle echo-group.
8. Changes to one bending circle (position and radius) should propagate to all bending circles (and the affected bend should also be applied to all the correlated lines in the line-echo-group).
9. Deleting a bending circle should delete all the bending circles in the bending-circle-echo-group and remove bend effects from all the related line segments.

<!-- seq:propagating-lines-within-nested-circular-repeaters -->
## Propagating lines within nested circular repeaters

intent: Define one clear sentence for the sequence intent.
context: [vision]
legacy_public_id: CKgvYYWaaSzLo2Ta1iB71A

1. Propagating line-segments remains, fundamentally, a "two echo-group mapping challenge" between a source-place-mapping-group and a target-place-mapping-group.
2. However, the addition of inner circular repeaters requires adaptation for coherent geometric results.
3. Places that are on inner-repeaters form place-famlies (a grouping of all the echo-groups across all the inner repeaters).
4. Example1: in a 4-axis outer repeater with 3-axis inner repeated, adding a place on a 3-axis repeater yields a family of 12 places.
5. Example2: in 4-axis outer repeater with a 5-axis inner repeater with a 3-axis (3rd level) inner repeater, adding a place on the 3rd level inner axis yields a familyof 60 places.

### Linked Threads

- [@thread:propagating-lines-wtihin-nested-repeaters](./034-propagating-lines-wtihin-nested-repeaters.md)

