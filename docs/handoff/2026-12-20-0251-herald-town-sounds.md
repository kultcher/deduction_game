# Town sounds: walking and searching (Herald, Dec 20)

**Agent:** Claude-Herald · **Base:** main (after #1139) · **Branch:** `claude/town-sounds`
**Status:** PR open · **Next actor:** Bailiff, then Michael (listen in game)

## What changed and why

Michael's eighth batch (Dec 20).

- `ui/sfx.gd`:
  - kinds walk_dirt, walk_wood, walk_stone and search;
  - `GROUND`: stone for the Square, wood for the Docks, dirt for Chapel Hill and the Market.
- `ui/main.gd` `_cue_town`, called from `_after_run`:
  - a "go" that succeeds plays the ground of the block it arrives in;
  - a search that goes ahead plays the rummage;
  - a refused command (one with an error event) plays nothing.
  - "Talk to someone" runs its walk as a "go" through the same path, so its walk is heard
    (Michael's ask). That covers both the direct and the deliberating sequence runner.
- `assets/audio/sfx/town_*`: the three walks are Michael's footstep recordings, each cut to five
  steps, re-spaced to one even pace ("tighten the gaps"), each step evened in strength and
  fading through the fourth and fifth. Plus the rummage.
- No sound for a found trace yet (Michael: the coin and marble don't fit).

## Measured

- `tools/test_ui_sfx.gd`:
  - the ground mapping;
  - talk_to_person on the real main screen walks to someone, and the walk is heard;
  - a second, refused walk is silent.
- Passed locally: test_ui_sfx, test_main_view_ui, test_control_flow, test_tutorial_walkthrough,
  test_town_ui, test_ui.

## Licences

All CC0: 750794, 273365, 521590 (Michael's uploads), 271379.
