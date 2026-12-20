# Night choice sounds, and what's left (Herald, Dec 20)

**Agent:** Claude-Herald · **Base:** main (after #1142) · **Branch:** `claude/night-action-sounds`
**Status:** PR open · **Next actor:** Bailiff, then Michael (listen in game)

## What changed and why

Michael's ninth batch (Dec 20), and his ask for a doc and a backlog item covering what's left.

- **Lookout:** the lantern's shutter, then only the exhale (Michael: no inhale).
- **Sleep:** the candle blown out. Michael found it "peaky", then heard a pop: its low end (the
  breath hitting the mic) is filtered out, and the front of the blow is rounded.
- **A ward holds:** `pacing_plans.gd` marks the no-kill wheel beat `warded` when it lands on the
  warded door. `cutscene_sounds.gd` then plays "rebuff" at the strike: the wooden bump with Kenney's
  glass_004 over it. A quiet night keeps the plain bump. The headline below says the ward held at
  once, so the sound tells nothing the screen doesn't.
- `ui/main.gd` `_cue_town` plays lookout and sleep for those commands when accepted.
- **`docs/audio/remaining_sounds.md`:** everything left, by priority, with the ambience tabled,
  the engine work, and the credits owed.
- **BACKLOG:** "Basic UI sound effects" closes and moves to BACKLOG_COMPLETED.md. "Remaining sound
  effects" replaces it, pointing at the new doc (Michael's ask). "Character voice sounds" stays
  its own item.

## Measured

- `tools/test_ui_sfx.gd`:
  - a real no-kill wheel with `warded` rings the rebuff;
  - without it, the plain bump;
  - accepted lookout and sleep commands play their sounds.
- Passed locally: test_ui_sfx, test_pacing, test_kill_wheel, test_main_view_ui,
  test_control_flow, test_tutorial_walkthrough.

## Licences

- **The exhale:** Metris, CC-BY 4.0, now credited on the held credits branch.
- **The rest:** CC0.

## Small calls made on Michael's behalf

- "Remaining sound effects" is tagged `[decided: direction]` and owned by Herald, like the item it
  replaces.
