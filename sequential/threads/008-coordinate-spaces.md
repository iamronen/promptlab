---
id: coordinate-spaces
kind: thread
title: Coordinate Spaces
order: 8
legacy_public_id: qF0jDH_jIgjLTH96YMsReA
parent: canvas
---
# Coordinate Spaces

<!-- seq:systemic-review-of-coordinate-spaces-positioning -->
## Systemic Review of Coordinate Spaces & Positioning

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-18
context: [drawing-rendering]
legacy_public_id: UAioPJhlntcPTSEkIE9bdw

1. As more drawing objects and organizers have been introduced, the notion of coordinate space has expanded within the world space.
2. It seems that currently the codebase is somewhat convulted and struggling to translate relationships across hierarchies into valid positions.
3. Every place lives within a coordinate system and acts as a coordinate system for its dependency tree.
4. There are currently two types of coordinate systems.
5. There are X-Y coordinate systems where position is based on delta-x and delta-y.
6. The canvas is an XY coordinate system.
7. Every place is an XY coordinate system.
8. There are Circular coordinate systems where position is based on angle and distance from a center postiion.
9. Circles are circular coordinate systems for places on circles.
10. Crcular repeater are circular coordinate systems for places inside the repeaters.

<!-- seq:systemic-review-of-coordinate-spaces-orientation -->
## Systemic Review of Coordinate Spaces & Orientation

bundle: systemic-review-of-coordinate-spaces-orientation
intent: Define one clear sentence for the sequence intent.
context: [drawing-rendering]
legacy_public_id: 7auGJ3pkscyXUedQQ1OElA

1. Every place has an orientation within to the coordinate system in which it lives.
2. Every place also generates a local north for the coordinate system that it creates (in which its descendants live).
3. The local north is derived from the relationship between the place and its parent place (and its coordinate system).
4. The local north is placed on an imaginary axis connecting the parent place to the related place away from the parent place.
5. The local north is stated as an angle within the parent place coordinate system.
6. Organizers can affect default orientation.

<!-- seq:orientation-example-1-place-on-canvas -->
## Orientation Example 1: Place on canvas

bundle: systemic-review-of-coordinate-spaces-orientation
intent: Define one clear sentence for the sequence intent.
context: [drawing-rendering]
legacy_public_id: 2AIe3IjSI826mnu5I3wYxg

1. PlaceA on canvas lives within the world XY coordinate system
2. Its local north is world north.
3. PlaceA is rotated to North-East
4. Its North-East orientation becomes the local north for its own coordinate system.
5. Anything added to that coordinate system (decendant tree of PlaceA) is oriented relative to its orientation

<!-- seq:orientation-example-2-related-place -->
## Orientation Example 2: Related Place

bundle: systemic-review-of-coordinate-spaces-orientation
intent: Define one clear sentence for the sequence intent.
context: [drawing-rendering]
legacy_public_id: KFrw8rDtdSuzoCBZkbsWOA

1. PlaceB is added related to PlaceA (on canvas in its default orientation) at a north east position.
2. PlaceB loca north becomes north-east.
3. Rotate PlaceA from North to east.
4. The local north for PlaceB within the coordinate system has not changed, it remains north-east within the PlaceB coordinate system.
5. The world north for PlaceB is derived from the orientation of PlaceA (now east) and its orientation within PlaceB (north east) which becomes world south-east.

<!-- seq:orientation-example3-place-on-circle -->
## Orientation Example3: Place on Circle

bundle: systemic-review-of-coordinate-spaces-orientation
intent: Define one clear sentence for the sequence intent.
context: [drawing-rendering]
legacy_public_id: 4ojKarMg0HKWFORx-VBQnQ

1. The default orientation for a circle is north within the coordinate system of its parent place.
2. If the circle is rotated, its position changes within the coordinate system of its parent place.
3. The circle itself becomes a coordinate system for places on the circle.
4. Place on circle is positioned within the circle coordinate system (angle only, the distance is derived from the radius of the circle).

<!-- seq:orientation-example-4-places-and-axis -->
## Orientation Example 4: Places and axis

bundle: systemic-review-of-coordinate-spaces-orientation
intent: Define one clear sentence for the sequence intent.
context: [drawing-rendering]
legacy_public_id: -hysyQnzMeA-91Bc2nH49g

1. The axis itself is just an organizing constraint and does not have its own coordinate system.
2. An axis does have orientation within its parent place coordinate system.
3. A place on an axis does create its own XY coordinate system.
4. The x-axis is the axis itself.
5. The y-axis is an imaginary axis perpendicular to the x-axis that passes through the place,
6. Places on the axis do create their own local north: draw an imaginary line through the place perpendicular to the axis; the side of that line that is closer to the "axis owner place north" is the "place-on-axis north."
7. Places related to places on axis  create a local north based on their relationship to the place-on-axis within its XY coordinate system.

<!-- seq:orientation-example-5-circular-repeater -->
## Orientation Example 5: Circular Repeater

bundle: systemic-review-of-coordinate-spaces-orientation
intent: Define one clear sentence for the sequence intent.
context: [drawing-rendering]
legacy_public_id: nJu01u3SfYcUh1d3b_1y_g

1. The local north for places within a circular repeater sits facing outwards on an imaginary line that originates at the center of the repeater and passes through the place.
2. A place on a circular repeater becomes its own XY coordinate system.
