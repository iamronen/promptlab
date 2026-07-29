---
id: guidance
kind: thread
title: Guidance
order: 27
legacy_public_id: S-UGQTehpfgUEgC3CBV3CQ
parent: genesis
---
# Guidance

<!-- seq:the-need-for-guidance -->
## The Need for Guidance

bundle: the-need-for-guidance
intent: Define one clear sentence for the sequence intent.
context: [problem-statement]
legacy_public_id: YIEGWI3bJ5t4KfCCkfrtew

1. "Unfolding wholeness" can be very counter-intuitive for people (most of us?) who are used to drawing by assembly.
2. There are two fundamental frictions: ready-made parts and the desire to place them and group them (both of which are replaced in the application by creating related places and organizers to generate in place geometries).
3. To illustrate this consider that the only obvious geometry that can be added in the application is a circle.
4. This is primarily because circles are helpful geometric tools.
5. But many (most?) people wanting to draw are going to look for squares, triangles and what not.
6. People encountering the application are going to encounter a learning curve.
7. This will require a guidance experience.
8. Guidance has already insinuated into the application with contextual tips that appear in the primary and secondary toolbars.
9. We will start by seeding a dedicated guidance user experience for tips.
10. This may grow over time into additional experiencing such as onboarding and help.

<!-- seq:enable-disable-guidance -->
## Enable/Disable Guidance

bundle: the-need-for-guidance
intent: Define one clear sentence for the sequence intent.
context: [ux-ui]
legacy_public_id: SfZEnyYZG4tr-FIljVgESw

1. Add to the settings panel an option to switch guidance on or off.
2. Pattern: switch.
3. Label: "Show Guidance"
4. On = guidance on (guidance panel is shown)
5. Off = guidance off (guidance panel is hidden).

<!-- seq:introducing-a-guidance-panel -->
## Introducing a Guidance Panel

bundle: the-need-for-guidance
intent: Define one clear sentence for the sequence intent.
context: [ux-ui]
legacy_public_id: XPARgmq6Tj74PCYJfN0GyQ

1. The guidance panel floats above the drawing area.
2. It should always appear as if it is "inside" the drawing area in order to draw attention to it WITHIN the context of the drawing itself.
3. In the zoomed out mode it is positioned just inside of the drawing area , anchored in the top-left corner (same distance from top and left edge of the drawing).
4. When the drawing area is zoomed in, it remains in the same position in the view pane (and is uneffeced by the zoom).
5. It has three modes: nothing to say, something to say collapsed, something to say expanded.
6. In all three modes it has an icon in the top-left corner (lucide icon: signpost).

<!-- seq:guidance-panel-nothing-to-say -->
## Guidance Panel: Nothing to Say

bundle: the-need-for-guidance
intent: There is no guidance available for the current context
context: [ux-ui]
legacy_public_id: 9GDJNiyYWDe6OlFs8JtNCA

1. When there is nothing to say, the panel continues to be present to indicate that guidance is still on and will be provided when possible.
2. The panel is square shaped and has just the icon.
3. The panel background-color is the same as the canvas.
4. The icon color is the same as the default place color.
5. Hover tooltip says "No guidance available."

<!-- seq:guidance-panel-something-to-say-collapsed -->
## Guidance Panel: Something to Say - Collapsed

bundle: the-need-for-guidance
intent: Define one clear sentence for the sequence intent.
context: [ux-ui]
legacy_public_id: dDzinaol1Mz_lM-OOchrYA

1. In the collapsed mode it is the same shape as the "Nothing to Say."
2. The panel background color is a light pastel green.
3. The icon color is green.
4. Hover tooltip says "Click to show guidance"
5. Clicking on the tooltip expands the panel using an animation to show the panel growing down and to the right.

<!-- seq:guidance-panel-something-to-say-expanded -->
## Guidance Panel: Something to Say - Expanded

bundle: the-need-for-guidance
intent: Define one clear sentence for the sequence intent.
context: [ux-ui]
legacy_public_id: FKgoFfUk_ovEKOx3H7eSGQ

1. In the expanded state the panel it grows to accommodate the guidance message.
2. The full width is determined when the drawing is fully zoomed out. The top-right corner of the guidance panel should be the same distance from the top and right edges as the top-left corner is from the top and left edges.
3. That width should be fixed regardless of zoom.
4. The background, icon colors should be the same as collapsed.
5. The text color should be the same as the icon color.
6. At the bottom-right of the panel there should be two buttons.
7. One button "Got it!" collapses the panel.
8. The other button "Turn off guidance" closes the guidance panel completely.

<!-- seq:guidance-authoring -->
## Guidance Authoring

bundle: the-need-for-guidance
intent: A centralized place for authoring guidance messages
context: [information-architecture]
legacy_public_id: eHH9nFGyGXVLvy5VNYwqtg

1. Currently guidance messages are distributed throughout the code.
2. Consolidate the guidance messages into a centralized file that can be easily edited (and in the future translated into other languages).
3. The file should include transformation names (appear as tooltips and secondary bar titles).
4. The file should include a guide text for each transformation.
5. The file should include a text for empty canvas (canvas selected).
6. Remove existing guidance from the secondary toolbar.

<!-- seq:enhance-guidance -->
## Enhance Guidance

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-20
legacy_public_id: q1q_WvG5myR49hcQ2YSA-g

1. Enhance the structure of the guidance panel.
2. Divide it into a header and a body.
3. The header contains the guide icon, a title and control buttons on the right.
4. Expand the guidance texts to allow for separate titles and body texts.
5. The first control button is minimize (lucide icon: minimize) - replaces the "got it button".
6. The next control button is power-off (lucide icon: power-off) - replaces the "turn off guidance"
7. Place hover texts for both buttons.

<!-- seq:integrate-the-guidance-indicator-into-the-primary-toolbar -->
## Integrate the guidance indicator into the primary toolbar

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-04
legacy_public_id: KXSb9NX7ZtUxw1d_lBwPtw

1. Remove the guidance icons from the canvas space.
2. Place the guidance icon as the right-most toolbar in the primary toolbar.
3. Make it t toggle button.
4. When toggled on, show the guidance panel.
5. When toggled off. hide the guidance panel.
6. Use the light pastel green color as the highlight color when toggled on (instead of the default lavender toggle color).
7. Remove the option to turn guidance on/off from the settings panel.
8. Remove the option to turn off guidance from the guidance panel itself (the power button icon).
9. Change the "minimize" icon in the guidance panel to an "x" icon (lucide: x).
10. Make it possible to drag the guidance panel to another position in the viewpane.
11. Make it possible to resize the guidance panel.
