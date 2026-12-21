# Michael's map layout edits

**Claude-Limner** · base `main` · status: PR open · next: Bailiff (merge)

## What changed

Michael moved pieces of the town map in the Godot editor and sent the saved
`ui/map_layout/map_layout.tscn`. This PR is that file, with one correction.

- **Buildings moved (lot centres, image px):**
  - smithy (440, 165) → (466, 166)
  - chapel (1355, 268) → (1366, 255)
  - mill (190, 775) → (186, 752)
  - wharf (615, 872) → (638, 891)
- **Cottage spots moved:** all 12. The biggest moves are hill spot 1, (1010, 112) → (1000, 214),
  and docks spot 3, (85, 842) → (460, 877).
- **Editor-only additions:** the editor added `uid` tags to the scene and its resources, and an
  edit lock on the base map. Both are harmless.
- **The correction:** the base map's tag in the saved file (`uid://dtrsmvb1qbva6`) doesn't match
  the repo's `town_open.png` (`uid://bn5v461o6pq8i`). It's set to the repo's, so Godot loads it
  without a fallback warning.

Nothing else changed: no node renamed, added or removed.

## Measured

- These suites pass: test_location_art (cottage spots inside their blocks, streets inside their
  blocks, every block with a sign, every building with a lot), test_buildings_tavern_town_hall,
  and test_place_icons.
- A render of the map before and after, on a 7-person town, went to Michael.
- **One thing for him to look at:** the Chapel Hill cottage moved down (hill spot 1) now sits
  partly under the "Chapel Hill" sign, with its person's marker half hidden.
