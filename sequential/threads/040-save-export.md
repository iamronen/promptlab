---
id: save-export
kind: thread
title: "Save & Export"
order: 40
legacy_public_id: P0XVAQj-wrsEzbu0PlxoHg
parent: genesis
---
# Save & Export

<!-- seq:export-svg-file -->
## Export SVG File

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-19
legacy_public_id: g51wDz4PEzWcQcqm7IFjEg

1. Create a service for generating an SVG file.
2. The file should only include the visible artifacts.
3. Wire the service to the "Save as SVG" tool in the document tool panel.
4. When the tool is activated open a save file panel in the center of the screen.
5. The panel header has a title "Save as SVG" and an "x" close panel control.
6. The panel body should have a prompt "How would you like to name the file?"
7. It should be followed by a text entry field allowing only characters safe for file names.
8. Then there should be save and cancel buttons.
9. The cancel button closes the save panel.
10. The save button generates an SVG file and initiates a download.

<!-- seq:add-jpg-png-as-export-file-formats -->
## Add JPG & PNG as export file formats

intent: Define one clear sentence for the sequence intent.
status: made
status_date: 2026-07-19
legacy_public_id: Vapd6XqrBNozxnQURBycuA

1. Expand the export dialog to enable multiple file formats.
2. Change the panel title to "Save Drawing"
3. After the file name add file type selector.
4. The selector is titled "What file format would you like to use?"
5. The selector itself is a command button group with 3 options: JPG, PNG, SVG (JPG is the default value).
6. Under the commant button selector add a small tooltip that explains each file type.
7. JPG tooltip: "standard image format, compressed & good for sharing online."
8. PNG tooltip: "black lines on a transparent background."
9. SVG: "vector graphic file"
10. For non SVG file formats export visual artifacts as 2 pixel thick black lines.
11. For PNG transparent background.
12. For JPG white background.
13. In the drawing toolbar rename the tool "Save as SVG" to "Download File"
14. In the drawing toolbar remove the placeholder tool "Save as JPG".
