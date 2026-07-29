---
id: playback
kind: thread
title: Playback
order: 42
legacy_public_id: _CYP9ekhdUgIOoHG9h1Ftw
parent: genesis
---
# Playback

<!-- seq:playback-ux -->
## Playback UX

bundle: initiating-the-playback-ux
intent: Define one clear sentence for the sequence intent.
context: [ux-ui]
legacy_public_id: DT46hZYyYXoF3-bv9iNRIA

1. In the primary toolbar add an icon for playback (lucide icon: video).
2. Place it between the document icon and the preview icon.
3. When the icon is clicked switch to playback mode.
4. In playback mode, both the primary and secondary toolbars are hidden.
5. In place of the secondary toolbar, a playback toolbar appears.
6. The playback toolbar has three sections: left, middle, right.
7. There are vertical dividing lines between the three section.
8. The left section has playback controls.
9. The middle section has playback settings: playback direction & playback speed and subtitles.
10. The right section has a control for exiting playback mode.
11. Some of the controls have labels above them (for design reference see secondary toolbar controls with labels).

<!-- seq:playback-direction-setting -->
## Playback Direction Setting

bundle: initiating-the-playback-ux
intent: Controls for configuring the way playback behaves
context: [ux-ui]
legacy_public_id: e0oOvOipUYk3rpijL2lm1A

1. A direction control enables selecting playback direction (forward in time, backward in time).
2. The direction control is a command button group with two command buttons.
3. The direction control has a label "Direction".
4. The command button on the left is for playback backwards in time - lucide icon: chevron-left.
5. The command button the right is for playback forward in time - lucide icon: chevron-right.
6. The default selection is forward in time (right pointing icon).
7. The selected option is highlighted using the toolbar lavender highlight.

<!-- seq:playback-speed-setting -->
## Playback Speed Setting

bundle: initiating-the-playback-ux
intent: Define one clear sentence for the sequence intent.
context: [ux-ui]
legacy_public_id: yzAierHh4ohPuCViUYwdqw

1. Playback speed settings is a container with three elements.
2. It container has a label "Speed".
3. On the left hand side is an icon for reducing speed - lucide icon: chevron-down
4. On the right hand side is an icon for increasing speed - lucide icon: chevron-up.
5. In the middle is a number that ranges from 1 to 9 with a default value of 5.
6. Pressing the down chevron increases the number (and playback speed).
7. Pressing the up chevron decreases the number (and playback speed).

<!-- seq:playback-subtitle-setting -->
## Playback Subtitle Setting

bundle: initiating-the-playback-ux
intent: Define one clear sentence for the sequence intent.
context: [ux-ui]
legacy_public_id: 69_qD5XuWcvZJSU-gBxcGw

1. Subtitles are annotation that describe what transformation is taking place.
2. It is an icon (lucide icon: closed-caption).
3. It can be toggled on and off.
4. When toggled in it is highlighted with the toolbar lavender highlight color.

<!-- seq:playback-controls -->
## Playback Controls

bundle: initiating-the-playback-ux
intent: Define one clear sentence for the sequence intent.
context: [ux-ui]
legacy_public_id: nR5Y1L7x5-VsJz-m-ctDiQ

1. There are three playback controls: play/pause, step forward, step back.
2. Above them is a label "Playback"
3. The left button is step back - lucide icon: step-back
4. The right button is step forward - lucide icon: step-forward
5. The middle button toggles between play (lucide icon: play) and pause (lucide icon: pause).
6. When playback is playing, the middle button becomes pause.
7. When playback is paused, the middle button becomes play.
8. The step-forward and step-backward buttons are disabled when playback is playing and enabled when playback is paused.

<!-- seq:exit-playback -->
## Exit Playback

bundle: initiating-the-playback-ux
intent: Define one clear sentence for the sequence intent.
context: [ux-ui]
legacy_public_id: C9RSjklDJRISKWQmc9borg

1. A single icon to exit playback mode and resume editing mode (lucide icon: square-pen).
2. Stop the playback.
3. Hide the playback toolbar.
4. Restore the primary and secondary toolbars.

<!-- seq:global-playback-animation-directives -->
## Global playback animation directives

intent: Define one clear sentence for the sequence intent.
context: [playback-rendering]
legacy_public_id: OT6YXCWnnfd-cSMj70bQiA

1. For every drawing object (place, circle, bending circle, line, circular repeater) there are animation directives.
2. There are separate animation directives for artifact and guide drawing objects.
3. For create transformation there are "create animation directives".
4. For delete transformations there are "delete animation directives".
5. There are separate animation directives for resizing.
6. When playback mode is forward in time (default): add transformations are animated with "create animation directives", and delete transformations are animated with "delete animation directives".
7. When playback mode is backwards in time: add transformations are animated with "delete animation directives", and delete transformations are animated with "create animation directives".
8. Animation directives have timing aspects.
9. Timing should be implemented as parameters that can be modified by the playback speed setting.
10. Therefore, animation directives should not have specific timing values.
11. See create & delete animation directives.
12. See move animation directives.
13. See rotation animation directives.

### Linked Threads

- [@thread:create-delete-animation-directives](./043-create-delete-animation-directives.md)


<!-- seq:move-animation-directives -->
## Move animation directives

intent: Define one clear sentence for the sequence intent.
legacy_public_id: fGjZfcWpogIUoMOHI1uHpg

1. There are direct moves and indirect moves.
2. Direct moves occur when a place is selected and moved.
3. Indirect moves occur when other things occur that cause places to move (eg: resize of a circle may cause places on the circle to move which may cause ripples on and on).
4. Direct moves begin by highlighting the place being moved using the same animation for create place (fade in and fade out) - this calls attention to the place.
5. Then movement and indirect movement is animated the same as it is while drawing.
6. The movement animation should have a pace parameter (eg: world units per time unit).
7. The duration of the animation therefore depends on the size of the movement.
8. Movement is applied to echo-groups simultaneously.
9. Movement is applied to mirror pairs simultaneously.
10. Treat movement of an unachored radius point of a center-anchored circle as if a place was moved (and as if the radius point was a place).
11. Do not re-animate axis resizing (it is implied by the addition of places).
12. Do not re-animate circular repeater resizing (it is implied by the addition of places)

<!-- seq:rotation-animation-directives -->
## Rotation animation directives

intent: Define one clear sentence for the sequence intent.
legacy_public_id: TJBNes2fIDvsqLvnHBSosg

1. Rotation animation should be the same as in drawing mode but without a visible rotation axis.
2. Rotation should have a pace parameter (eg: angle per time unit).
3. The duration of the rotation animation therefore depends on the size of the rotation.

<!-- seq:enhance-playback-controls-to-include-direction-and-jumpt-to-start-end -->
## Enhance playback controls to include direction and jumpt to start/end

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-19
context: [ux-ui]
legacy_public_id: HWt8CNdBEjkdcoHdCAZBUQ

1. Currently the separation between playback controls and the playback direction setting is confusing.
2. Integrate the playback direction setting into the playback controls.
3. Expand the playback controls to include the following sequence of buttons (from left to right).
4. Jump to start - active (unless already at start), if playback is ongoing, stop it and go to empty canvas (lucide icon: chevron-first).
5. Step back - active only when playback is paused ( lucide icon: step-back).
6. Play backwards - lavender highlight when engaged, generate lucide compatible icon based on lucide icon: play - pointing in opposite direction and named "play-reverse".
7. Pause - highlighted if engaged (playback paused) - lucide icon: pause.
8. Plage forward (existing play) - lavender highlight when engaged lucide icon: play.
9. Step forward - active only when playback is paused (lucide icon: step-forward).
10. Jump to end - active (unless already at end), if playbackis ongoing, stop it and go to full drawings (lucide icon: chevron-last)
11. Finally remove the separate playback direction controls from the playback settings area of the playback toolbar.

<!-- seq:remove-labels-and-use-verbose-speed-controls -->
## Remove labels and use verbose speed controls

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-20
legacy_public_id: d6U6e7fqhFLwsItmMO-yjQ

1. Remove labels (playback controls, speed) - this should reduce the height of the playback toolbar.
2. Change the speed arrows into verbose buttons (slower & faster).

<!-- seq:untitled-sequence-aldmiy -->
## Untitled sequence

intent: Define one clear sentence for the sequence intent.
legacy_public_id: ALdmiyx_az60kXMzLJXkaw

1.
