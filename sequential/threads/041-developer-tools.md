---
id: developer-tools
kind: thread
title: Developer Tools
order: 41
legacy_public_id: MS7HShpRLDreLMQfPbFX1A
parent: genesis
---
# Developer Tools

<!-- seq:create-a-hidden-panel-for-developer-tools -->
## Create a hidden panel for developer tools

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-19
context: [ux-ui]
legacy_public_id: H2DEaW_tv0MZYJebiG7rqw

1. Create a panel (Ark-UI pattern)  for developer tools.
2. The panel opens with a shortcut key sequence: ctrl+shift+alt+u
3. Panel header has title "Developer Tools" and an "x" control for closing the panel.
4. Access to the panel is limited, and since there is no access & identity layer, implement an access code mechanism.
5. Create a constant in the codebase (choose a sensible place) for an access code.
6. When the developer panel is opened for the first time in a web browser session it requires an access code be entered.
7. If the code matches the constant in the codebase then provide access to the panel in that browser session.
8. The panel body includes a list of tools, when a tool is selected, the tool is opened in its own separate panel.
9. Add the Timeline tool (lucide icon: timeline).
10. Add the Debug tool (lucide icon: bug).

<!-- seq:save-raw-file -->
## Save raw file

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-19
context: [ux-ui]
legacy_public_id: 4pmlm2j9BIfQiYpS0pHQ2A

1. Make it possible to export and save the underlying data of a drawing.
2. Generate a file format that contains the drawing information in a way that can be saved and then reloaded into the application.
3. User a human readable format like JSONB.
4. Add a "Download .unfold file" tool to the developer tool panel (lucide icon: download)
5. When the tool is activated, prompt the user to enter a file name (with OK/Cancel)
6. Make the file type ".unfold"
7. Generate the file and initiate a download.

<!-- seq:security-hash -->
## Security Hash

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-19
legacy_public_id: sx7OgPqrbz_3NRv4q55mzA

1. Add to the exported .unfold a hash code that can be used to validate file integrity of the file.
2. It should be possible to validate the integrity of the file by generating a new hash and validating it against the stored hash.

<!-- seq:reduce-file-size -->
## Reduce file size

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-19
legacy_public_id: ljdraGjNSdCB5cI90hvDwQ

1. Reduce the export file size (Drop the null, 2 pretty-print - export-unfold.ts lines 202-203).
2. Omit default nulls.
3. Apply Columnar / “array of arrays” encoding
4. Use a binary container and store compressed JSON inside

<!-- seq:load-raw-file -->
## Load raw file

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-19
legacy_public_id: uqpRexDQgmRV_RCxyW7MQQ

1. Add an "Upload .unfold file" tool to the developer tool panel (lucide icon: upload).
2. When the tool is activated prompt the user to select a local file to upload with OK/Cancel.
3. Review the uploaded file to make sure it is valid using the security hash.
4. If the file is not valid, abort the operation.
5. If the file format is valid, reset the drawing and load the saved drawing.
