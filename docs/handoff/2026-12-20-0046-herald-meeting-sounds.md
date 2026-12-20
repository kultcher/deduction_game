# Town meeting sounds (Herald, Dec 20)

**Agent:** Claude-Herald · **Base:** `claude/phase-ambience` (#1130), then main once it merges
**Branch:** `claude/meeting-sounds` · **Status:** PR to open after #1130 merges
**Next actor:** Bailiff, then Michael (listen in game)

## What changed and why

Michael's meeting batch (Dec 20): a staff on boards in place of a gavel, no gasps.

- `ui/sfx.gd`:
  - kinds staff, nominate, block, vote, clemency and crowd;
  - a loop player with `set_loop(node, kind, on)`, fading in and out over 1.5 s, idempotent so
    a refresh can call it every time;
  - muting stops the loop.
- `ui/headline_overlay.gd`: `bell_for` maps nomination to one strike and block to two quick ones.
- `ui/meeting_view.gd`: each vote to execute plays a coin as the count goes round.
- `ui/main.gd`:
  - the staff strikes three times 1.2 s after the meeting opens (once the town has gathered,
    after the bell's ring) and again when it ends;
  - the crowd loops while the meeting is on screen, and stops at the title screen.
- `ui/main_actions.gd`: Invoke Clemency plays the bell.
- `ui/main_pickers.gd`: the Nominate buttons play nothing themselves, so the nomination's
  strike carries it.
- `assets/audio/sfx/meet_*`: five WAVs and the crowd loop as Ogg.

## Measured

- `tools/test_ui_sfx.gd`:
  - the headline mapping;
  - the six sounds exist;
  - the crowd is low, starts once however often it's asked, loops, fades out on leaving, and
    stops on mute.
- Passed locally: test_ui_sfx, test_ui, test_tutorial_walkthrough, test_control_flow,
  test_main_view_ui, test_ui_controls, and all ten test_meeting_* suites.
- A real launch plays nothing at start and logs no script errors.

## Licences

All CC0: Thumps 536789 (egomassive), Coin sounds 458399 (Breviceps), bell 851614 (Sadiquecat),
Small Crowd Walla 653920 (IENBA).

## Not done

The crowd doesn't dip while someone speaks yet. The hanging's sequence is still to come.
