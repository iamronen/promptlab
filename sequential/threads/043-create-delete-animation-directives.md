---
id: create-delete-animation-directives
kind: thread
title: "Create & Delete Animation Directives"
order: 43
legacy_public_id: 1h7WDA4hGy_8B3l-GZsx8A
parent: playback
---
# Create & Delete Animation Directives

<!-- seq:guide-animation-directives -->
## Guide animation directives

bundle: initial-create-delete-animation-directives
intent: Define one clear sentence for the sequence intent.
context: [playback-rendering]
legacy_public_id: q0pY5EGnQCyTJf3fy-acaA

1. Places (always guides) fade in and then fade out both when they are created and deleted (their appearance and disappearance calls attention to places in the drawing where more things may happen).
2. Guide lines are animated as 1 world unit full (not dashed) lines.
3. Guide lines are drawn like visible artifact lines, but when they reach their full size (and maximum guide animation opacity) they fade back out to zero opacit and disappear.
4. The maximum guide animation opacity is 75%.

<!-- seq:visible-artifact-create-animation-directives -->
## Visible artifact create animation directives

bundle: initial-create-delete-animation-directives
intent: Define one clear sentence for the sequence intent.
context: [playback-rendering]
legacy_public_id: q4a1NuqQoIM5A5RolZxeGQ

1. Visible artifacts are animated as 2 world unit lines.
2. Create transformations for visible artifacts use a fade-in effect (from low opacity to full opacity) that reaches full visibility (full opacity) and stays in full opacity.
3. Start the animation at zero opacity (artifact is invisible).
4. As the artifact grows its opacity increases.
5. The artifact should reach full opacity at 75% of the way to its full size.
6. The artifact should grow the last 75% of the its size in full opacity.

<!-- seq:visible-artifact-delete-animation-directives -->
## Visible artifact delete animation directives

bundle: initial-create-delete-animation-directives
intent: Define one clear sentence for the sequence intent.
legacy_public_id: HmnCV5KBRite8pn_COrWow

1. Delete transformations for visible artifacts use a fade out effect (from
    full opacity to low opacity) that reaches invisibility (low opacity) 
   and stays invisible.
2. Start the animation at full opacity (artifact is fully visible).
3. As the articat shrinks its opacity decreases.
4. The artifact should remain in full opacity until it reaches 75% of its full size.
5. As the artifact shrinks beyond 75% of its full size its opacity decreases until it disappears (both in size and opacity).

<!-- seq:place-animation-directives -->
## Place animation directives

bundle: initial-create-delete-animation-directives
intent: Define one clear sentence for the sequence intent.
context: [playback-rendering]
legacy_public_id: FyuBBjq_bIxYYwZzG6j_Hw

1. Places are always guides, therefore apply "Guide animation directives".
2. They are represented using the same circles used during drawing.
3. They always (on delete, create, playforward, playbackward) fade in and then fade back out.

<!-- seq:line-animation-directives -->
## Line animation directives

bundle: initial-create-delete-animation-directives
intent: Define one clear sentence for the sequence intent.
context: [playback-rendering]
legacy_public_id: fsvfsYrxqYCLzmBkONeTwA

1. Identify the line animation start and end place.
2. If one line-segment-end-place is a parent of the other, then it is the animation start place.
3. Otherwise, find their nearest common ancestor and for each place find the distance in hierarchy (generations); the place closer in the hierarchy to the nearest common ancestor is the animation start place.
4. If the two places are equi-distant in the hierarchy to the nearest common ancestor, then the place that was first created is the animation start place.
5. Naturally: the animation end place is the other place.
6. Line create transformations are animated from animation start place to the animation end place.
7. Apply "Visible artifact create animation directives" for line create transformations.
8. Line delete transformations are animated from animation end place to animation start place.
9. Apply "Visible artifact delete animation directives" for line delete transformations.

<!-- seq:circle-animation-directives -->
## Circle animation directives

bundle: initial-create-delete-animation-directives
intent: Define one clear sentence for the sequence intent.
context: [playback-rendering]
legacy_public_id: 6fQuI2zRax7iKrkSyX0zvw

1. Circle creation starts in the middle as a circle the size of a place and grows outwards to the full size of the circle.
2. Apply "Visible artifact create animation directives" for circle create transformations.
3. Circle deletion always starts at full size and shrinks inwards.
4. Apply "Visible artifact delete animation directives" for circle delete transformations.

<!-- seq:axis-animation-directives -->
## Axis animation directives

bundle: initial-create-delete-animation-directives
intent: Define one clear sentence for the sequence intent.
legacy_public_id: F0eGzXpopeDmyfEGtjH3Ew

1. An axis is always a guide and should be drawn with "Guide animation directives".
2. Axis create transformations begin from its center and is drawn outwards in both directions.
3. Since each side of the axis can have a different length, the growth pace of each side should be adapted so that they begin and complete their growth together.
4. Axis delete transformation begin from its ends and converge on its creation place.

<!-- seq:circular-repeater-animation-directives -->
## Circular repeater animation directives

bundle: initial-create-delete-animation-directives
intent: Define one clear sentence for the sequence intent.
legacy_public_id: utUxXCoBuhHURy-qLRouvQ

1. A circular repeater is always a guide and should be drawn with "Guide animation directives".
2. Treat a circular repeater as an echo-group of axes.
3. Circular repeater create transformations begin from its center and all the axes are drawn outwards.
4. Circular repeater delete transformations begin from all the axes ends and converge on the center.

<!-- seq:echo-group-animation-directives -->
## Echo group animation directives

bundle: initial-create-delete-animation-directives
intent: Define one clear sentence for the sequence intent.
legacy_public_id: 9yOAWuB69iNSNBEJhshSWQ

1. For echo groups apply the relevant transformations based on the type of drawing object and create/delete.
2. Animate all the echoes simultaneously.

<!-- seq:mirror-pair-animation-directives -->
## Mirror pair animation directives

bundle: initial-create-delete-animation-directives
intent: Define one clear sentence for the sequence intent.
legacy_public_id: bmGhJ1oIvyJoQp_KhmddpA

1. In mirror pairs apply the relevant transformations based on the type of drawing object and create/delete directives.
2. Animate both pairs simultaneously.

<!-- seq:guide-line-animation -->
## Guide line animation

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-20
legacy_public_id: Di17wfuCombMMv5iSzAv5Q

1. Guide lines should grow as a dashed line (use same dash sizing as draw mode).
2. As the line grows: dash - space - dash - space.
3. Keep the opacity parameters (max 75%).
4. When it is complete pause for half the animation time.
5. Then fade it out - also half the animation time.

<!-- seq:rim-anchored-circle-animation -->
## Rim-anchored circle animation

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-20
legacy_public_id: 2K_3ko7-nzHku2-rwMWZ2w

1. Currently rim-anchored circles are drawn like center-anchored circles: from the center.
2. This is not a truthful representation of the drawing unfolding.
3. Change this so that the circle forms from the rim place.
4. The circle should grow and expand outwards, locked to the rim place until it reaches its full size.

<!-- seq:animate-relationship-between-places -->
## Animate relationship between places

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-20
legacy_public_id: iVtAJlmQ6MkYrWGHkancyQ

1. When a related place is created add a relationship animation before the place itself flashes in and out.
2. The animation should be a laser like effect where a single dashed line travels from the parent place to the child place.
3. The dash appears as it if grows out of the parent places and becomes the related place.
4. When the dash arrives at the target location, the fade in and the fade out of the place is activated.
5. It should look like the dash becomes the place.
6. The dash remains in a constant 35% opacity.
7. In the opposite play direction do not include a laser effect - the place just fades in and out.

<!-- seq:guide-circle-animation -->
## Guide circle animation

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-20
legacy_public_id: PMa0k2V6RfBGUbmWtAPtcw

1. As with the guide line animation, use dashes for animating circle creation (both center-anchored and rim-anchored).
2. Scale the size of the dashes from just dots when the circle begins (the size of a place) and have the dashes grow as the circle grows until they reach "full dash size" when the circle is in full size.
3. Keep the opacity parameters (max 75%).
4. When it is complete pause for half the animation time.
5. Then fade it out - also half the animation time.

<!-- seq:add-anotation-during-playback -->
## Add Anotation during playback.

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-20
legacy_public_id: 50_3Av4aZrl9G0dvpOqJlQ

1. Add annotation during playback.
2. The annotation can be turned on and off using the closed caption control in the playback toolbar.
3. Turn on annotation by default.
4. The annotation should be placed near the bottom of the canvas area (inside the canvas area - keep spacing from bottom) - aligned to center.
5. The annotation is based primarily on the transformation (eg: Add palce on canvas).
6. To drawing objects that can be guides/visible artifacts incorporate the role into the name (eg: Add visible line / Add guide line).
7. Use the terminology established in the secondary toolbar.
8. Apply timeline compression to the descriptions. Eg: a line that is added (default visible) and then changed to a guide should show in the annotation "Add guide line"
9. The annotation appears as an animation with three phases: fade in, stay, fade out.
10. The annotation animation should be timed to match the clip duration.
11. The fade in should be 15% of the clip duration.
12. The stay should be 70% of the clip duration.
13. The fade out should be 15 of the clip duration.
14. Add a slight delay (breathing space) between clips.

<!-- seq:animation-for-place-on-guide -->
## Animation for place on guide

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-20
legacy_public_id: Lr44mbkfZ95vKSGSPftYjQ

1. In the animation, guides are only visible when they are created.
2. When a place is added on a guide (line, circle, axis) in the animation, the relationship to the guide is not communicated.
3. In order to communicate the relationship, add the guide to the create place animation.
4. Fade in and out the guide drawing object together with the place fade in and fade out.
5. However, the guide animation duration should be half the place animation duration.
6. So the guide fades in and out while the place fades in.
7. Then the places fades out on its own.
8. This highlights both the relationship of the place to the guide and gives the place its own independent existence.
