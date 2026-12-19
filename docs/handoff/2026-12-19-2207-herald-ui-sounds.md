# Interface sounds: the five kinds wired (Herald, Dec 19)

**Agent:** Claude-Herald · **Base:** main at afb4eee · **Branch:** `claude/ui-sounds`
**Status:** PR open · **Next actor:** Bailiff (review and merge), then Michael (listen in game)

## What changed and why

Michael chose a clip for each interface sound from his Drive shortlist ("NSaS Sounds"), a
handful at a time (Dec 19). This wires them:

- `ui/sfx.gd`, autoload `UISounds`: plays tap, choose, commit, refuse, open and close through a
  new "UI" bus. It hooks every button, tab, dropdown item and window as they enter the tree,
  so call sites only mark what isn't a tap. Pitch varies ±4%, a 40 ms cooldown stops double
  plays, toggles pitch up for on and down for off, hover is silent (sfx catalog §2).
- Marks: the action pane's picker chooses; Vote to execute / spare, Invoke Clemency, the two
  Nominate buttons, the ward and take-back confirmations' OK, the New Case screen's Start and
  the Workshop's File / update case commit. The picker's ✕ Close is silent, so its page plays.
- `assets/audio/sfx/`: six trimmed WAVs (16-bit, 48 kHz, peak -3 dB). The two pages and the
  swish were cut from longer recordings; the close page is set quieter, as Michael asked.
- Settings: "Sound effects volume" and "Mute sound effects" under the music's controls, saved
  in user://settings.cfg [audio] (sfx_enabled, sfx_volume_db). The wording is a draft for Michael.
- `docs/audio/sfx_catalog.md`: what's built, which clip is which.

## Measured

- New `tools/test_ui_sfx.gd` (fast list, about 5 s): kinds, cooldown, refuse, open replacing
  the opener's tick, a choice closing its menu heard once, close alone, mute, settings controls.
- Passed locally: test_playtest_release, test_main_view_ui, test_ui, test_ui_controls,
  test_control_flow, test_town_ui, test_audit_ui, test_tutorial_walkthrough, test_field_manual,
  test_text_ui.
- A real (non-headless) launch arms the player with no script errors and plays nothing at launch.
- Headless runs never arm it, so the simulation and golden are untouched.

## Licences

All five Freesound recordings are CC0 (checked on freesound.org, Dec 19, after Michael allowed
the host): Anthousai (406275), el_boss (571574), Breviceps (449955), Mrthenoronha (369198),
IENBA (656546). No credit is required; the credits screen can thank them as a courtesy.

## Not done

- Michael hasn't heard them in game yet; the relative loudness (`GAIN_DB`) is a first guess.
- Proposed (not built): a heavier click for nominating and voting, using the thumps Michael
  set aside. That's a sixth kind beyond the catalog's five.
