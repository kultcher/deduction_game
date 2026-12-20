# Afternoon and evening ambience (Herald, Dec 20)

**Agent:** Claude-Herald · **Base:** main at debf0ec (after #1129) · **Branch:** `claude/phase-ambience`
**Status:** PR open · **Next actor:** Bailiff (review and merge), then Michael (listen in game)

## What changed and why

Michael asked for ambience to mark the day's other phase changes (Dec 19): birdsong for
Afternoon, and crickets with a crow for Evening. Each plays once, like the bells, as its
headline appears.

- `ui/sfx.gd`: kinds afternoon and evening, played on the long player (the bells') so clicks
  don't cut them off. The birdsong is played 10 dB down, about as loud as the nightfall bell,
  after Michael found it "a lot louder than some of the other sounds".
- `ui/headline_overlay.gd`: `bell_for` maps "Day N, Afternoon" and "Day N, Evening"
  (`game_conversation.gd`'s phase headings).
- `assets/audio/sfx/`:
  - `phase_afternoon.ogg`: 5.6 s, swelling in over 2.5 s from where the birds begin. The
    upload's first 4.4 s are silent.
  - `phase_evening.ogg`: 6.5 s, crickets about 20 dB under the crow's call, which comes 2 s in.
- `docs/audio/sfx_catalog.md`: two rows added to the phase table.

## Measured

- `tools/test_ui_sfx.gd`: both headings map to their sound, the birdsong sits under the bells,
  and both play on the long player.
- Passed locally: test_ui_sfx, test_main_view_ui, test_ui, test_tutorial_walkthrough,
  test_control_flow.

## Licences

Both recordings are CC0: 683331 (Juno24) and 320145 (OwlStorm), with the crow 536732
(egomassive). I'm taking Michael's uploads to be clips from those two Freesound recordings in
his folder.
