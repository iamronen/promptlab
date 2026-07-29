---
id: milestone-0-validation
kind: thread
title: "Milestone 0: Validation"
order: 9
legacy_public_id: _3cIYFrZ_i9iVDKYZ5QijA
parent: genesis
---
# Milestone 0: Validation

<!-- seq:aim -->
## Aim

intent: Validate that the chosen stack can support the planned drawing surface
context: [vision]
legacy_public_id: 9-KNu12cJz07VZhG4SsDGg

1. Vite
2. SolidJS
3. CanvasKit

<!-- seq:questions-this-milestone-must-answer -->
## Questions this milestone must answer

intent: Define one clear sentence for the sequence intent.
context: [vision]
legacy_public_id: kX_OlJmd6B6oPX4s21zgXg

1. Does CanvasKit initialize cleanly in the chosen build setup?
2. Is the local development loop acceptable?
3. Can the renderer handle the expected scene density well enough to justify the choice?
4. Is custom hit testing manageable?
5. Does the renderer model still fit the blueprint architecture?

<!-- seq:in-scope -->
## In Scope

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-06-13
context: [technology-stack]
legacy_public_id: WdweaMUOZpIS2I_130mKQA

1. Vite application shell
2. SolidJS application shell
3. CanvasKit initialization
4. one canvas surface
5. generated test scene data
6. pan
7. zoom
8. basic hit testing
9. simple selection and highlight
10. rough performance observations

<!-- seq:out-of-scope -->
## Out of Scope

intent: Define one clear sentence for the sequence intent.
context: [boundary]
legacy_public_id: aAIuRjnLXRtAGTAQ5hYB0g

1. Evolu integration
2. real persistence
3. full domain schema
4. inspector UI
5. commit/reject workflow
6. transformation history
7. production-quality module boundaries
8. final scene graph design

<!-- seq:suggested-test-scene -->
## Suggested test scene

bundle: suggested-test-scene
intent: Define one clear sentence for the sequence intent.
context: [testing]
legacy_public_id: rgTzZFT--Fq553-Ob9IkyQ

1. The spike should be able to generate and render 2,000 places and 20,000 - 50,000 visible connections.
2. Support pan and zoom
3. Support hover or click hit testing
4. Support selection highlight
5. Support representative labels on a subset of places

<!-- seq:success-criteria -->
## Success Criteria

bundle: suggested-test-scene
intent: Conditions for successful milestons
context: [testing]
legacy_public_id: 3TKy8zpyE2tRG1V10tlNFQ

1. CanvasKit loads reliably in the Vite setup
2. the app remains usable under the target synthetic scene
3. pan and zoom feel acceptable
4. selection and hit testing are implementable without architectural confusion
5. no major stack blocker appears

<!-- seq:failure-signals -->
## Failure Signals

bundle: suggested-test-scene
intent: Conditions for failed or inconclusive milestone
legacy_public_id: Cidwk5JydDsLj6xtSCsz7w

1. CanvasKit setup is unstable or awkward in the chosen build setup
2. the dev loop becomes unreasonably slow or fragile
3. hit testing becomes much more complex than expected
4. text or overlay handling reveals a major mismatch
5. performance is poor even in a stripped-down synthetic scene
