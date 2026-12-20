# The credits screen (Herald, Dec 20)

**Agent:** Claude-Herald · **Base:** main (after #1144) · **Branch:** `claude/credits-screen`
**Status:** PR open · **Next actor:** Bailiff, then Michael (his owed lines)

## What changed and why

Release readiness, audit P1 item 9. Held since Dec 19 until the sounds settled; unheld by Michael
on Dec 20, via Seneschal.

- `ui/credits_panel.gd`:
  - the credits proper: the title, "A game by Michael Smith" (Michael, Dec 20), the CC-BY sounds,
    the fonts and the engine;
  - then every licence in full: Godot's, its components', and the three fonts' OFL (read from
    the files the export ships).
- **Where it opens:** a Credits button on the title screen, and More ▸ Credits. Main is merged
  in, so the entry sits in Limner's reworked More menu (#1138) after Settings.
- **Placeholders, not inventions:** the art sources, the music sources, whether to credit AI tools,
  and the inspiration line. Each reads "PLACEHOLDER: … to come from Michael".
- **Sounds:** pfranzen (the tack), freekit (the dawn bell), juskiddink (the nightfall bell and
  toll) and Metris (the lookout's exhale). Every other sound is CC0 or public domain
  (`docs/audio/remaining_sounds.md`).
- **BACKLOG:** the Credits item's status is updated.

## Measured

- `tools/test_credits_panel.gd`:
  - the screen opens;
  - every licence is there in full;
  - the export carries the font licence files;
  - the title button and the More entry open it;
  - Michael is credited by name, and no draft lines remain;
  - each owed line is marked PLACEHOLDER;
  - each CC-BY sound's author is credited.
- Passed locally: test_credits_panel, test_playtest_release, test_main_view_ui, test_ui_controls,
  test_plaque_menus, test_ui_sfx.

## Waiting on Michael

The four owed lines. Each is a one-line change in `LINES` when he gives it.
