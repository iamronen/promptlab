---
id: ambiguous-selection
kind: thread
title: Ambiguous Selection
order: 21
legacy_public_id: RwqkNqs4muIbRsgu4O3X6Q
parent: canvas-interactions
---
# Ambiguous Selection

<!-- seq:selection-disambiguation-panel -->
## Selection disambiguation panel

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-23
legacy_public_id: DfNvV-rFgk8CxPC2YlD0xQ

1. When there is a certain disambiguation situation show a disambiguation panel.
2. The panel appears above the secondary toolbar.
3. It has no header (no title and no close button).
4. Clicking anywhere outside the panel closes it.
5. Inside the panel is a list of potential selection targets.
6. Each potential selection target has three elements: An eye icon,  a text descriptor of the drawing object and a select button.
7. Clicking on the eye (lucide icon: eye) icon selects the correlating drawing object in the drawing but leaves the disambiguation panel open.
8. The text descriptor described the type of drawing object (same as appears in the secondary toolbar when a drawing object is selected).
9. The select button is a verbose button "Select" that, when pressed, select the correlated drawing object and closes the disambiguation panel.
10. The layout should feel like (bue doesn't have to be) a table.
11. The preview eye icons create a vertical column on the left.
12. The descriptors create a vertical column in the middle (sized to the largest descriptor).
13. The select buttons create a vertical column on the right.

<!-- seq:enhance-disambiguation-panel-ux -->
## Enhance disambiguation panel UX

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-23
context: [ux-ui]
legacy_public_id: D4DKza9JAdok4hiESituPg

1. Highlight the currently selected place (whether it was the default priority or after explicit clicking on the eye) with a lavender background.
2. Create a hover visual container (similar to the add panel) that isolates the single drawing object container.
3. Increase the space between the longest descriptor and the select button.
4. In the case of the star, thanks to mirroring, one line-echo-group is enough to generate the star. However the disambiguation panel shows two lines (the two echoes that connect at the place). These need to be collapsed into one: Proposal: lines that are from the same echo-group are represented with just one entry in the disambiguation panel .

<!-- seq:avoid-multiplicity-in-disambiguation-panel -->
## Avoid multiplicity in disambiguation panel

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-26
legacy_public_id: GhX5eCJx8gyD8KjX2i6_uw

1. There are some "multiplicities" that do not qualify as ambiguos selection.
2. Bend lock groups should be treated, in the context 
   of selection, as one thing and not present as a certain ambiguity.
3. Bending circles locked together in a bend lock group should also be treated as one thing and not as a certain ambiguity.
4. Bend lock groups should be treated, in the context 
   of selection, as one thing and not present as a certain ambiguity.
5. When they do participate in other certain ambiguity scenarios, they should be presented as one object to select in the disambiguation panel.
6. Both bend lock groups and bending circles should appear as "Locked bending circles".
7. Locked place groups should appear as a single "Place".
8. Echo-groups should appear as one place.

<!-- seq:disambiguation-panel-ux-tweaks -->
## Disambiguation panel UX tweaks

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-26
context: [ux-ui]
legacy_public_id: 0QY4QZdXxp6NH2oIImyPmA

1. Currently the disambiguation panel is disruptive because it shows up too often and takes too much attention.
2. To improve this, the disambiguation panel should have a collapsed and expanded mode.
3. By default it should open in the collapsed mode just to let the user know that selection assistance is available.
4. Add a header with a title bar and a collapse/expand control.
5. The title should be "Select Assistant".
6. In collapsed mode the control should be an up chevron (lucide icon: chevron-up)
7. In expanded mode the control should be a down chevron (lucide icon: chevron-down).
8. The panel should slide in to view as it if came out of the secondary toolbar.
9. The panel should always be centered (its center aligned with the center of the secondary toolbar).
10. Reduce the eye icon size to 18px.
11. Reduce the spacing between each selection candidate to make the list tigher (it takes up too much screen real-estate right now).
12. Reduce the font size to 0.9em.
