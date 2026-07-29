---
id: repeaters
kind: thread
title: Repeaters
order: 30
legacy_public_id: C1bN8LfdBjBuc0BDY8Md7w
parent: genesis
---
# Repeaters

<!-- seq:defining-a-repeater -->
## Defining a Repeater

bundle: defining-a-repeater
intent: Define one clear sentence for the sequence intent.
context: [vision, information-architecture]
legacy_public_id: 4-GSrgek-oEtnqH96gJu4A

1. A repeater is a guide drawing object — an organizer — for creating repetition within a drawing.
2. A repeater is persisted as a member of the repeater organizer family; it is not a separate entity type per geometry variant (circular, linear, arc, mirror, and others share the same organizer kind).
3. A repeater is owned by a place (and may later extend to other hosts, such as line segments, when evidence supports it).
4. A repeater is guide-only scaffolding: it arranges and repeats other drawing objects; it is not itself an artifact of the finished drawing.
5. A repeater has two separable aspects: an organizing geometry and a repetition pattern.
6. Organizing geometry — defines where repetition slots exist.
7. Repetition pattern — defines which slots receive a copy of a given seed (applied per seed, not globally per repeater).
8. Organizing geometry and repetition pattern must be modeled independently so that, for example, a circular layout can carry many different patterns across different seeds within the same repeater.

<!-- seq:organizing-geometry -->
## Organizing Geometry

bundle: defining-a-repeater
intent: Define one clear sentence for the sequence intent.
context: [vision, information-architecture]
legacy_public_id: 9fIE0BFn0YmXaoJMfQJ3Ug

1. Organizing geometry defines the set of slots (also called nodes or axes in variant-specific language) available for placement and repetition.
2. Each geometry variant describes a different way of distributing slots in space.
3. Each geometry variant carries only the parameters needed for its layout (for example, slot count for circular; slot count plus path reference for linear or arc).
4. Slots within a repeater are numbered, starting at slot 1, using variant-specific default orientation (for circular: slot 1 at north, numbering increases clockwise).
5. Slot numbering is the foundation for addressing positions within the repeater (for example, a place on slot 3 of an 8-slot repeater is known as place3 within its echo group, and sibling echoes are addressed by their correlating slot numbers).
6. Each slot has a field of influence shaped by the geometry variant (for circular: a slice extending to the halfway point between neighboring slots).
7. Repeater guide rendering should stretch to the anchor place’s sphere of influence; when that influence is asymmetric, slots may reach different lengths.

<!-- seq:types-of-geometry-variants -->
## Types of Geometry Variants

bundle: defining-a-repeater
intent: Define one clear sentence for the sequence intent.
context: [vision, information-architecture]
legacy_public_id: b294z4xfgZfGRqFNCAoaWQ

1. Circular — unidirectional radial slots emanating from the repeater anchor.
2. Linear — equispaced slots along a straight path (for example, along a straight line segment).
3. Arc — equispaced slots along a curved path (for example, along a circular field circumference or arc).
4. Mirror — repetition across a mirror plane rather than along a counted sequence of slots.
5. Other variants may be added when use patterns justify them.

### Linked Threads

- [@thread:circular-repeater](./031-circular-repeater.md)


<!-- seq:adding-objects-to-a-repeater -->
## Adding Objects to a Repeater

bundle: defining-a-repeater
intent: Define one clear sentence for the sequence intent.
context: [information-architecture, ux-ui, drawing-rendering]
legacy_public_id: HCkSUyteUqRy8mIAWdOuDQ

1. Drawing objects are added to a repeater relative to a specific slot, using repeater-relative placement (not free world coordinates).
2. The first object added to a slot for a given repetition act is the seed.
3. Adding a seed to a repeater generates copies called echoes — one per active slot in that seed’s repetition pattern.
4. A seed and all its echoes form an echo group — the unit of related copies within a repeater.
5. Echoes are persisted drawing object rows, not virtual render-time instances.
6. Adding a seed eagerly materializes all echo rows in draft before commit, so the full pattern is visible while staging.
7. When an echo is modified, related echoes in the same echo group are modified in the same way (subject to propagation rules).
8. When a seed echoes, any child organizers it owns echo with it (deep copy of the organizer subtree, remapped IDs) — organizers are carried by their owner, not enrolled directly in echo groups.
9. An entity must not belong to two echo groups at once; combined effects (for example, circular slot × mirror) are achieved through nested repeaters, not flat cross-product membership.

<!-- seq:repetition-patterns -->
## Repetition Patterns

bundle: defining-a-repeater
intent: Define one clear sentence for the sequence intent.
context: [vision, information-architecture, ux-ui]
legacy_public_id: Y9lAYFGcNrQfMK-owGUtUw

1. A repetition pattern governs which slots in a repeater’s organizing geometry receive an echo for a given seed.
2. A repetition pattern belongs to an echo group (per seed), not to the repeater as a whole — different seeds in the same repeater may carry different patterns.
3. A null or default pattern means the seed appears on every slot (full repetition).
4. An alternating repetition pattern is specified using Show (number of continuous slots on which the object appears), Skip (number of continuous slots on which it does not appear) and Start (which slot index the pattern begins on).
5. Alternating patterns repeat cyclically across the repeater’s slot count (for example, show 1 / skip 1 on a 16-slot circular repeater yields 8 instances on every other slot).
6. Different seeds with different patterns and start indices can produce interleaved or complementary repetitions within the same repeater (for example, odd-slot vs even-slot populations).
7. Future pattern shapes may extend beyond alternating show/skip, but must remain attached to echo groups and expressible independently of organizing geometry.

<!-- seq:placement-on-repeater -->
## Placement on Repeater

bundle: defining-a-repeater
intent: Define one clear sentence for the sequence intent.
legacy_public_id: -7OuVFAiWc7bo7tKX_OqSA

1. Entities placed on a repeater use a dedicated placement mode referencing the repeater organizer and a slot index.
2. Placement stores repeater-local parameters (distance along the slot, distance from the slot, and related geometry-local coordinates), not independent world position as the source of truth.
3. World position and orientation are derived from repeater geometry plus placement parameters.
4. When the repeater anchor moves, all derived echo positions translate with it.
5. When organizing geometry changes (slot count, path, spacing), slot positions recompute; repeater-placed entities update from local placement, not from stale world coordinates.
6. Orientation of repeater-placed entities is derived from the slot (for example, radial outward for circular geometry), not from an independent world angle.

<!-- seq:creating-modifying-and-deleting-a-repeater -->
## Creating, Modifying, and Deleting a Repeater

bundle: defining-a-repeater
intent: Define one clear sentence for the sequence intent.
context: [ux-ui]
legacy_public_id: YPRe9L3MN5jN7NpIbAJYNg

1. Implement transformations for creating, modifying organizing geometry, and deleting a repeater.
2. Creating a repeater requires choosing a geometry variant and its parameters (for the first variant, circular: slot count).
3. Modifying organizing geometry (for example, slot count) recomputes slot layout; echo positions update from preserved local placement.
4. Deleting a repeater cascades to its echo groups, echo members, and child organizers carried by those echoes.
5. When a repeater has no placed content, its organizing geometry may be edited freely; once content exists, editing constraints may apply (geometry changes must not orphan or silently break placement — exact rules per step).
6. Variant-specific add affordances may exist in the UI (for example, “Circular repeater” as the first add tool), while persistence and transforms remain at the repeater organizer level.

<!-- seq:rendering-a-repeater -->
## Rendering a Repeater

bundle: defining-a-repeater
intent: Define one clear sentence for the sequence intent.
context: [drawing-rendering]
legacy_public_id: L92OTsPTNuWSVzr6m79eqA

1. A repeater is rendered as guide scaffolding derived from its organizing geometry (for circular: dashed radial slots from the anchor place).
2. Repeater guides respect the global guides-visible toggle.
3. When a repeater is selected, its slots are drawn in the selected drawing-object color.
4. When selected, each slot displays its address (slot number) at the far end of the slot, in variant-appropriate orientation (for circular: label perpendicular to the radial axis).
5. Repeater rendering may be scoped to the anchor place’s influence field to limit visual overload when many guides exist.

<!-- seq:echo-groups-orphans -->
## Echo Groups & Orphans

bundle: defining-a-repeater
intent: Define one clear sentence for the sequence intent.
context: [vision, information-architecture]
legacy_public_id: QIwZ178tJ8TsLnj9YfcaMQ

1. An echo group indexes membership: repeater reference, seed identity, repetition pattern, and slot assignment per member row.
2. Member entities carry echo group reference and slot index.
3. An echo may later be extracted from its echo group and continue as an independent drawing object — an orphan — that no longer updates when former siblings change (deferred until repeater editing requires it).
