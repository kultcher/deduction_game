# Phase bells and the ward (Herald, Dec 19)

**Agent:** Claude-Herald · **Base:** `claude/board-sounds` (#1127), then main once #1127 merges
**Branch:** `claude/phase-sounds` · **Status:** PR to open after #1127 merges
**Next actor:** Bailiff (after #1127), then Michael (listen in game)

## What changed and why

Michael's third batch (Dec 19): sfx catalog §5's three phase bells and the ward.

- `ui/sfx.gd`: kinds dawn, meeting, nightfall and ward. The bells play on a player of their own,
  so the four click voices never cut a ringing bell short, and they keep their pitch.
- `ui/headline_overlay.gd`: `bell_for(event)` rings the bell as its headline appears. Dawn and
  Nightfall go by headline kind. The meeting goes by the phase headline "Day N: the town
  meeting" (`game_meeting.gd`).
- `ui/main_pickers.gd`: confirming a ward plays the chalk in place of the commit sound.
- `assets/audio/sfx/`:
  - `phase_dawn.ogg`: the distant rooster, then one church stroke Michael cut.
  - `phase_meeting.ogg`: two strokes, fading.
  - `phase_nightfall.ogg`: one deep stroke.
  - `night_ward.wav`.
  The bells are Ogg Vorbis, about 150 KB each.
- `docs/audio/sfx_catalog.md`: the bells as built.

## Measured

- `tools/test_ui_sfx.gd`:
  - `bell_for` for each headline, and nothing for other phases or news;
  - showing Nightfall's headline rings it;
  - the bell's player still holds the bell after six clicks;
  - the ward cue.
- Passed locally: test_ui_sfx, test_ui, test_control_flow, test_tutorial_walkthrough,
  test_main_view_ui, test_town_ui, test_audit_ui, test_evidence_cards, test_ui_controls.
- A real launch plays nothing at start and logs no script errors. Headless runs stay silent.

## Licences

Two need a credit:
- the dawn's church stroke: 863045, freekit, CC-BY 4.0;
- the nightfall bell: 59535, juskiddink, CC-BY 4.0.

The rooster, the meeting bell and the chalk are CC0. Both credits go on the held credits branch.

## Not done

- The wind after the nightfall bell (ambience batch), the ward's hum, Keep a lookout, Sleep,
  and the morning and night beds.
- When a night's death plays its cutscene, the dawn headline, and so its bell, comes after the
  cutscene. That's existing presentation order; the catalog wanted the bell first.
