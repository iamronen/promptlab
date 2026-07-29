---
id: attach-radius-point-to-place
kind: thread
title: Attach Radius Point to Place
order: 26
legacy_public_id: ZjaAmfMvpnTZDr9YrXn4tw
parent: circles
---
# Attach Radius Point to Place

<!-- seq:enhanced-radius-attachment-interaction -->
## Enhanced radius attachment interaction

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-05
legacy_public_id: 43LSqEce8SdQYemYKWW5fA

1. Currently, the interaction involves clck and release to select the circle and a separate click on the place to attach. This is an unclear interaction that can lead to unexpected outcomes.
2. Change the interaction to be based on select (selecting the radius), drag (bringing it to the desired place) and drop (locking it to the point).
3. Add a context-sensitive helper to inform the user this can/is going to happen.
4. When dragging a free-radius point close to an existing place, show a helper anchored at the candidate target place saying ""Anchor radius here"
5. If the user continues dragging away from the candidate place, the helper disappears.
6. If the user drops the radius handle on the place, commit the attachment.
7. The circle should remain selected, sized to its new position.
8. A new helper should appear "Unlock radius".
9. If the unlock helper is clicked, unlock the radius by changing the radius back into free positioning and positioned at a safe distance from the (now formerly) locked place (preferrably towards the center of the circle).
