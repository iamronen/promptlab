---
id: persistent-data-models
kind: thread
title: Persistent Data Models
order: 1
legacy_public_id: Ix1LF0VzFFrVGLWEBDe4eQ
parent: genesis
---
# Persistent Data Models

<!-- seq:design-rules -->
## Design Rules

intent: Define one clear sentence for the sequence intent.
context: [vision]
legacy_public_id: knHEFL3-WnMz9LM-JAwh8Q

1. Persist only document state and committed history.
2. Keep transient interaction state out of persistence.
3. Use plain objects and arrays.
4. Use stable IDs for all persisted entities.
5. Prefer explicit ownership over inferred relationships.

<!-- seq:ids -->
## IDs

intent: The implementation may choose any concrete ID format that meets the following requirements
context: [vision]
legacy_public_id: OqcHuIdWlYaSfx9sFrxoKQ

1. stable once created
2. unique within the document
3. serializable as strings
4. opaque string IDs

<!-- seq:avoid -->
## Avoid

intent: Define one clear sentence for the sequence intent.
context: [vision]
legacy_public_id: S0b1Zkp5S-yAgovE_GiA2w

1. array index identity
2. renderer-local IDs
3. position-derived IDs

<!-- seq:persistent-models -->
## Persistent Models

intent: The primary elements of the persistent information architecture
context: [vision]
legacy_public_id: Q-LQJwYyzkr4hhJNNNnNBg

1. Place
2. Transformation
3. Connection
4. Organizer

<!-- seq:place -->
## Place

bundle: place-model
intent: Define one clear sentence for the sequence intent.
context: [information-architecture]
legacy_public_id: idxITtLjoARHtInsuvI5GA

1. `id: PlaceId`
2. `name: string | null`
3. `x: number`
4. `y: number`
5. `angle: number | null`
6. `parentPlaceId: PlaceId | null` - must be `null` or refer to another existing place
7. `placementMode: 'free' | 'relativeToParent' | 'onAxis' | 'onCircularField' | 'onRepeater'`

<!-- seq:place-rules -->
## Place Rules

bundle: place-model
intent: Define one clear sentence for the sequence intent.
context: [information-architecture]
legacy_public_id: F5L7pNdC93E2ZOIccxKWpg

1. PlaceId is globally unique within the document
2. parentPlaceId must be `null` or refer to another existing place
3. `x` and `y` always exist even when placement is organizer-relative; they represent resolved world coordinates.
4. Resolved coordinates are stored because organizer-relative placement still needs a fast render-time position

<!-- seq:transformation-required-fields -->
## Transformation Required Fields

bundle: transformation-model
intent: A committed change to document state.
context: [information-architecture]
legacy_public_id: r07lmmbWS2X2wZKqObtS0Q

1. `id: TransformationId`
2. `kind: TransformationKind`
3. `timestamp: number`
4. `sequence: number`
5. `payload: object`

<!-- seq:minimum-transformation-kind-values -->
## Minimum Transformation Kind Values

bundle: transformation-model
intent: Define one clear sentence for the sequence intent.
context: [vision]
legacy_public_id: xXPHSkrrAxVHVOoPJ_G8eg

1. `addPlace`
2. `movePlace`
3. `deletePlace`
4. `addRelatedPlace`

<!-- seq:transformation-rules -->
## Transformation Rules

bundle: transformation-model
intent: Define one clear sentence for the sequence intent.
context: [information-architecture]
legacy_public_id: ZWK_K6Z5_qw0m_h_21VzFQ

1. transformations are append-only records
2. `sequence` is monotonic within a document
3. payload must contain enough information to describe the committed action
