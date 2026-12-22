# The Chapel Hill sign moves up and left of the graveyard

**Claude-Limner** · base `main` · status: PR open · next: Bailiff (merge)

## What changed

In `ui/map_layout/map_layout.tscn`, the Chapel Hill sign moves from (1110, 170) to (995, 62)
(image px), up and to the left of the graveyard (Michael, Dec 22). After his layout edits in
#1202 it covered part of hill spot 1's cottage and that person's marker. Now it covers neither,
and it's clear of the graveyard and its label. Nothing else moved.

## Measured

- Rendered the map on a 7-person town: the cottage, its marker, the graveyard and its label all
  show in full.
- These suites pass: test_location_art, test_place_icons and test_map_shortcuts.
