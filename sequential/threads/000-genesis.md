---
id: genesis
kind: thread
title: Genesis
order: 0
legacy_public_id: qlhPM46LaVy_9mbPjZVdKg
---
# Genesis

<!-- seq:unfolding-drawing-experience -->
## Unfolding Drawing Experience

intent: A intuitive drawing applications that leads users into an experience of unfolding.
context: [vision]
legacy_public_id: EC9YwARkGGUmuSBJi_xV7w

1. An unfolding drawing comes into existence through a sequence of transformations.
2. A drawing begins with a seed and every transformation grows that seed.
3. The drawing is composed of drawing objects.
4. The experience of unfolding the drawing manifests through relationships between objects. The system encourages users to create drawing objects that are related to each other.
5. Relationships between drawing objects mean that changes that are made to one drawing object effect other drawing objects to which it is related.
6. The system keeps a record of the transformations that a user performs as they are unfolding the drawing.
7. The system provides the user with continuous guidance on what they can do next based on where they are (unlike many drawing tools the user is not presented with many tools and options within options).
8. The system can be used in a single user drawing mode.
9. The system can also be used in a multi-user playing mode.

<!-- seq:core-domain-concepts -->
## Core Domain Concepts

intent: The conceptual building blocks of a drawing
context: [vision]
legacy_public_id: cfcMcCczcBNgE3lvllT_kA

1. Places are persistent focal points in the drawing.
2. Connections are explicit relationships between places and other drawing objects.
3. Organizers are structures that arrange places and connections.
4. Selection is the act of a user grasping a drawing object in order to place attention on it and make changes to it.
5. Transformations are committed changes to a drawing.
6. At any given time there is a current persistent state of the drawing.
7. In addition, there is a persistent record of a timeline of transformation that capture how the drawing was created.

### Linked Threads

- [@thread:persistent-data-models](./001-persistent-data-models.md)
- [@thread:workflows](./003-workflows.md)
- [@thread:operations](./004-operations.md)
- [@thread:transient-data-models](./002-transient-data-models.md)
- [@thread:canvas](./007-canvas.md)


<!-- seq:implementation-milestones -->
## Implementation Milestones

intent: Define one clear sentence for the sequence intent.
context: [vision]
legacy_public_id: Hit1Hz4umBVJWMa-BuLCXw

1. Milestone 0: renderer and stack validation spike
2. Stage 0: Runnable shell
3. Stage 1: Minimal working core
4. Stage 2: Hierarchy
5. Stage 3: Clean Canvas
6. Line Segments
7. Circular Fields & Circles
8. Guidance
9. Bending Lines
10. Circular Repeaters
11. Circular Repeaters & Lines
12. Axis
13. Mirroring
14. Save & Export
15. Disambiguating Selection

### Linked Threads

- [@thread:milestone-0-validation](./009-milestone-0-validation.md)
- [@thread:stage-0-runnable-shell](./010-stage-0-runnable-shell.md)
- [@thread:stage-1-minimal-working-core](./011-stage-1-minimal-working-core.md)
- [@thread:stage-2-hierarchy](./012-stage-2-hierarchy.md)
- [@thread:stage-3-clean-canvas](./013-stage-3-clean-canvas.md)
- [@thread:line-segments](./024-line-segments.md)
- [@thread:circles](./025-circles.md)
- [@thread:guidance](./027-guidance.md)
- [@thread:bending-line-segments](./028-bending-line-segments.md)
- [@thread:repeaters](./030-repeaters.md)
- [@thread:linear-axis](./036-linear-axis.md)
- [@thread:mirroring](./037-mirroring.md)
- [@thread:save-export](./040-save-export.md)


<!-- seq:layers -->
## Layers

bundle: layers
intent: Define one clear sentence for the sequence intent.
context: [technology-stack]
legacy_public_id: iYDE-vx0NiZcJDgUxepZIw

1. Application framework: SolidJS
2. Build system: Vite
3. Persistence: Evolu
4. Main Drawing Rendered: CanvasKit
5. UI behavior layer: ZagJS

<!-- seq:solidjs -->
## SolidJS

bundle: layers
intent: Define one clear sentence for the sequence intent.
context: [technology-stack]
legacy_public_id: CmvekNCNbJ7JWIPkeLqG0Q

1. small reactive model
2. direct state ownership fits the blueprint architecture
3. good fit for explicit canvas plus inspector composition

<!-- seq:vite -->
## Vite

bundle: layers
intent: Define one clear sentence for the sequence intent.
context: [technology-stack]
legacy_public_id: 68pOSjRhRt9VAp7DjJhKxA

1. good fit for a client-heavy Solid application
2. lower configuration overhead than heavier alternatives
3. good fit for CanvasKit and WASM asset loading
4. keeps the build layer simpler while the renderer and interaction model carry the main complexity
5. Vite guide: https://vite.dev/guide/
6. Rsbuild getting started: https://rsbuild.rs/guide/start/
7. OpenPencil tech stack: https://openpencil.dev/guide/tech-stack

<!-- seq:evolu -->
## Evolu

bundle: layers
intent: Define one clear sentence for the sequence intent.
context: [technology-stack]
legacy_public_id: YGLkwcZTZ2vh2CkpWn2Amw

1. Use Evolu for persistence and local-first drawing state.
2. the blueprint requires persisted drawing state and transformation memory
3. Evolu matches the local-first direction already chosen for the project
4. it keeps persistence as part of the application model rather than a remote-first service dependency
5. drawing state is persisted through Evolu
6. transformation history is persisted through Evolu
7. persistence remains part of `drawing-state`, not a separate application layer

<!-- seq:canvaskit -->
## CanvasKit

bundle: layers
intent: Use CanvasKit as the primary renderer for the drawing surface.
context: [technology-stack]
legacy_public_id: f7Mcwqun0RGbphC9c1uR1A

1. better fit than SVG for dense relation-heavy scenes
2. better long-term headroom for many visible connections, overlays, and redraws
3. matches the blueprint assumption that hit testing and canvas interaction are explicit application responsibilities
4. the drawing surface is not DOM-per-shape
5. hit testing is implemented in the app
6. scene traversal and redraw strategy are implemented in the app
7. canvas rendering is a first-class subsystem, not a thin view layer
8. Skia CanvasKit overview: https://docs.skia.org/docs/user/modules/canvaskit/
9. Skia CanvasKit quickstart: https://docs.skia.org/docs/user/modules/quickstart/

<!-- seq:openpencil-scene-graph-reference -->
## OpenPencil scene graph reference

bundle: layers
intent: "Why the OpenPencil scene graph reference matters:"
context: [technology-stack]
legacy_public_id: 29NLkxuWzQ8h0LZtVxI1ng

1. it shows the kind of renderer boundary that tends to emerge once the canvas is no longer DOM-per-shape
2. it makes hit testing, z-order traversal, and rectangle selection explicit
3. it is a useful reference for the `canvas` and `drawing-state` split in the blueprint, even though the new project does not need to copy OpenPencil's full model
4. OpenPencil tech stack:https://openpencil.dev/guide/tech-stack
5. OpenPencil architecture: https://openpencil.dev/guide/architecture
6. OpenPencil scene graph: https://openpencil.dev/reference/scene-graph

<!-- seq:zagjs -->
## ZagJS

bundle: layers
intent: Use ZagJS for structured UI behavior where state machines materially improve clarity.
context: [technology-stack]
legacy_public_id: g8cvAnJGwj39bZiXIQxHGQ

1. it keeps complex UI behavior explicit
2. it is a good fit for inspector controls, menus, popovers, and multi-step UI interactions
3. it separates interaction logic from presentational components
4. do not introduce ZagJS where plain Solid state is clearer
5. use it for real UI behavior complexity, not by default for every interaction

<!-- seq:inspector-and-application-ui -->
## Inspector and application UI

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-13
context: [functional-architecture]
legacy_public_id: uJv2nhEu2soHu-l4tkDnjA

1. HTML/CSS UI
2. Solid components
3. Ark UI components where appropriate
4. Tailwind CSS for styling
5. Keep forms, controls, text inputs, and inspector panels simple
6. Avoid forcing all interface concerns into the canvas renderer
7. Preserve the already-chosen UI stack for application chrome and inspector surfaces

### Linked Threads

- [@thread:developer-tools](./041-developer-tools.md)


<!-- seq:playback-how-a-drawing-comes-into-being -->
## Playback: how a drawing comes into being

intent: Define one clear sentence for the sequence intent.
context: [vision]
legacy_public_id: EZRH0ZxLeiuzbgwCcmboeQ

1. The drawing is built of a sequence of transformations.
2. Replaying that sequence reveals the generative aspect of the drawing: how it came into being.
3. Replaying existing drawings is also a way to understand how unfold actually works - seeing how someone else thought about unfolding a drawing by retracing their steps.
4. Playback reveals that drawings in an unfold have a unique time dimension. This can be lost when someone is creating the drawing. Playback allows them to step back and witness how their own drawing comes to life.

### Linked Threads

- [@thread:playback](./042-playback.md)

