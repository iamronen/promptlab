---
id: secondary-toolbar
kind: thread
title: Secondary Toolbar
order: 16
legacy_public_id: fBiDiaSZGFomp9ugWJKq8g
parent: toolbar
---
# Secondary Toolbar

<!-- seq:secondary-toolbar -->
## Secondary Toolbar

intent: A toolbar for the selected transformation
status: made
status_date: 2026-06-13
context: [ux-ui]
legacy_public_id: eldty20tk8Kl2sqFNh2Krw

1. The secondary toolbar sits on top of the primary toolbar.
2. It only appears when it is relevant - when a transformation has been selected in the primary toolbar.
3. It has a title and a body.
4. The title has a header section and a right section.
5. The header left section is a title assembled from <transformation name> and <target type> (eg: Move Place, Add Place, etc.)
6. The header right section houses the affordances for completing the transformation.
7. The affordances for completing a transformation only appear if changes have been made to the selected target.
8. It changes have been made then the complete-transformation-affordances are shown: commit and reject.
9. A commit change icon (lucide icon: check) colored green.
10. A reject change icon (lucide icon: x) colored red.
11. When a transformation is saved/committed - the secondary toolbar is closed.
12. The secondary toolbar body is reserved for tool-specific affordances.
13. If there are no tool specific affordances, the secondary toolbar is empty/invisible and the secondary toolbar only has the header section.

<!-- seq:refine-secondary-toolbar-utility -->
## Refine Secondary Toolbar Utility

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-26
context: [ux-ui]
legacy_public_id: OPoRwXjbcFvMIWzmCc5-MA

1. With the introduction of autocommit in drawing mode the secondary toolbar is not always necessary since the commit/discard buttons are no longer present.
2. The primary role of the secondary toolbar is therefore to change attributes of a selected drawing object that cannot be directly manipulated in the drawing itself.
3. Currently the secondary toolbar is activated by selecting a transformation.
4. That needs to change: it should instead be triggered by selecting a target drawing object. If there is no target selected, there is no secondary toolbar.
5. The secondary toolbar can also be triggered by staging of new drawing objects (eg: lines and circles).
6. However, the secondary toolbar should only appear if the drawing object has attributed that can be modified. This will be defined per drawing object.
7. The secondary toolbar should stay visible as long as the target drawing object is selected.
8. When another drawing object is selected, the secondary toolbar should either disappear (if the new target has no manageable attributes) or be updated to represent the newly selected target.
9. A place currently has no attributes and should therefore not trigger a secondary toolbar.
10. A line-segment has the role attribute and should trigger a secondary toolbar.
11. A circle also has the role attribute and should trigger a secondary toolbar.
12. The toolbar itself has a left section, a separator and a right section.
13. The left section displays the type of selected drawing object (eg: place, line, circle).
14. The right section contains the manageable attributes.

<!-- seq:label-data-fields-stacked-layout -->
## Label & Data Fields Stacked Layout

intent: Define a UX patterns for placing data fields that have an input/data display
status: made
status_date: 2026-07-04
context: [ux-ui]
legacy_public_id: 5fJJTMGfnsMMFpUXVpRv8g

1. Currently input fields wheret there is a label and an input (or readonly data) affordaces take up a lot of real-estate in the limited space in the secondary toolbar.
2. For example, in the place-on-repeater secondary toolbar there are two fields: repetition pattern and start axis which take up a lot of space.
3. Transform such fields into a vertically stacked pattern in which the label is on top and the field is on the bottom.
4. The label and the field should be horizontally left-aligned.
5. Assuming a toolbar default font-size.
6. Make the label font 80% in size and slightly darker than the field font color.
7. Make the field font size 90%.
8. Apply this to number of axis in repeater
9. Apply this to repetition pattern.
10. Apply this to start axis.
11. Apply this to visibility settings (guide/artifact) and add a label "Role".
12. Apply the stacked pattern also to the secondary toolbar title, add a label "Selected"

<!-- seq:universal-secondary-toolbar -->
## Universal Secondary Toolbar

intent: Transform the secondary toolbar into a universal - always-on toolbar
status: made
status_date: 2026-07-04
legacy_public_id: sykVWB334cZpDxSEACdJCg

1. Always show a secondary toolbar for every selected drawing object (including the canvas).
2. The secondary toolbar always has a title showing the selected drawing object.
3. If the secondary toolbar does not have any unique affordances then it only has its title area (for now).
4. Discern between Place on Canvas, Place on Repeater, Place on Circle and Place (all other related places).

### Linked Threads

- [@thread:universal-secondary-toolbar](./017-universal-secondary-toolbar.md)

