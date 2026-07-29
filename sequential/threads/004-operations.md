---
id: operations
kind: thread
title: Operations
order: 4
legacy_public_id: j3gfmS2z2SZ7csthj7jmdw
parent: genesis
---
# Operations

<!-- seq:minimal-operation-architecture -->
## Minimal Operation Architecture

intent: The simplest architecture that can support the minimal core
status: made
status_date: 2026-06-13
context: [functional-architecture]
legacy_public_id: cGknVKQaz27hBvASumRXoA

1. Drawing State: owns persistent drawing data.
2. Drawing Operations: owns concrete domain mutations.
3. Interaction State: owns transient UI.
4. Canvas: renders the drawing and collects direct interactions.
5. Inspector: provide the non-canvas view of the same drawing.

### Linked Threads

- [@thread:operation-architecture-elements](./005-operation-architecture-elements.md)


<!-- seq:explicit-data-flows -->
## Explicit Data Flows

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-13
context: [functional-architecture]
legacy_public_id: xpAeUWRQ5u5S1ws8ywR3rQ

1. Read flow projects the user experience.
2. Write flow governs how user interactions become transformations.
3. Rendering flow governs how write flows lead to changes in read flows.
4. Guidance flow assists the user in understanding where they are and what they can do.

### Linked Threads

- [@thread:data-flows](./006-data-flows.md)

