---
id: mirroring-repeaters
kind: thread
title: "Mirroring & Repeaters"
order: 39
legacy_public_id: SpNn8LTPAEPz_UScu_kQzw
parent: mirroring
---
# Mirroring & Repeaters

<!-- seq:update-number-of-axes-mirrored-circular-repeaters -->
## Update number of axes mirrored circular repeaters

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-23
legacy_public_id: 1MO7NEvwJ3HXxyKvd5EgfA

1. When the number of axes is changed in a mirrored circular repeater, change the number of axes also in the mirrored repeater.

<!-- seq:mirror-places-in-mirrored-repeater -->
## Mirror places in mirrored repeater

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-23
legacy_public_id: UcbsX69AlivdlRN4xi3AVA

1. Mirror the creation of places in a repeater across mirrored repeaters.
2. Positioning of places in the mirror should be identical to the selected and modified repeater - reversal is achieved through the mirrored radial coordinate system.
3. Mirror and update repetition patterns.
4. As with nested repeaters, treat the two echo-groups as a family.

<!-- seq:mirroring-on-repeater-axes -->
## Mirroring on repeater axes

bundle: mirroring-in-repeaters
intent: Define one clear sentence for the sequence intent.
legacy_public_id: ARWCV9ag0XNLnJykvfRh4Q

1. A repeater is an organized group of axes.
2. This presents the potential to apply mirroring in the context of repeater axes.
3. As with an individual axis, mirroring is eligible for places that are related to a place on an axis.
4. When mirroring is applied within a repeater the effects need to express both the repeition and the mirroring.
5. Repetition is defined by the repeater and repetition pattern.
6. Mirroring is defined per eligible place.
7. In an 8 axis repeater that has an echo-group of 8 on-axis places, when a related place is added to the on-axis place and mirror is enabled, 16 places will be created.
8. In this example, all 16 places will belong to the same echo group.
9. However each mirrored-pair will also belong to a mirror pair - in the example 8 mirror-pairs
10. Repeater echo-rules come first, then mirror rules.
11. Within a repeater, a place can belong to more than one mirror pair: see One Stroke Star example for details

<!-- seq:mirroring-and-a-one-stroke-star -->
## Mirroring and a one-stroke star.

bundle: mirroring-in-repeaters
intent: Define one clear sentence for the sequence intent.
status: ready
status_date: 2026-07-23
legacy_public_id: gFvsUx0lJQmooun43rXgCg

1. Currently drawing (for example) an 8 tip star can be achieved with a 16 axis repeater.
2. Add a place on repeater axis1 with a repetition pattern of show1, skip1.
3. Add another place on repeater axis2 (closer to the repeater center than the place on axis1) with the same repetition pattern: show1, skip1.
4. A star will emerge if a line is drawn from the place on axis1 to the place on axis2 and from the place on axis1 to the place on axis 16.
5. Mirroring makes it possible to more elegantly define generate the star.
6. Start with a 16 axis repeater.
7. Add a place on repeater axis1 with a repetition pattern show1 and skip1.
8. Add another place on repeater axis2 (closer to the repeater center than 
   the place on axis1) with the same repetition pattern: show1, skip1 - however, now mirroring can be enabled.
9. Each place in the second echo-group is projecting two mirrored places; however because the mirrored places are on interweaing axes they overlap each other.
10. Staging identifies when this happens and the second echo-group becomes a consolidated group of 8 places (instead of 16) but each places belongs to two mirror-pairs.
11. Now, when a line is drawing from the place on axis1 to the place on axis2, the repeater translates it into 8 lines and the mirrors into 16 lines (all from one user line transformation).
12. A star forms in one stroke.

<!-- seq:lock-place-to-axis-in-circular-repeater-when-it-has-mirrored-children -->
## Lock Place to Axis in Circular Repeater when it has mirrored children

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-29
legacy_public_id: -4OQtMSitkhmFt_r_Rmxdw

1. Currently it is possible to create placeA on a circular repeater axis, create PlaceB related to PlaceA, enable mirroring for PlaceB and then drag PlaceA off the circular repeater axis.
2. This can be geomtrically valid since every place in a circular repeater can have an imaginary axis that runs from the center of the repeater through the place.
3. That means that when PlaceB is dragged off the circular repeater axis, geomtrically it still lives on a theoretical axis that can carry mirroring.
4. However, this can lead to a confusing user experience since the imaginary axis is not visible to the user and as a result there is no “mirror surface” on the canvas to which the user can relate.
5. To avoid this problem altogether, when a place-on-axis in a circular repeater has one or more mirrored children, it should remain constrained to the axis.
6. If all mirrored children are removed from the parent place on axis, it can once again be free to move off-axis.

<!-- seq:mirroring-lines-in-mirrored-repeaters -->
## Mirroring lines in mirrored repeaters

intent: Define one clear sentence for the sequence intent.
legacy_public_id: ynpZP0sJfB5dCQd28XZHKg

1. Mirror line creation within a repeater across mirrored repeaters.
2. Use the same algorithm applied for nester repeaters.
3. Lets assume that the source line mapping echo-group is one of the mirrored repeaters.
4. If the target line mapping echo-group is in the same repeater, perform the same mapping in both of the mirrored repeaters.
5. If the target mapping echo group is in the mirror repeater, then perform a one-to-one mapping between the two echo groups.
6.
