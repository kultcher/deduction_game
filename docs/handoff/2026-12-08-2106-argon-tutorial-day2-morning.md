# 2026-12-08-2106 — Argon — Tutorial Night 1 to Day 2 Hollis talk (`argon/tutorial-day2-morning`)

**Base:** `fab62b4a` (`origin/main`), branch `argon/tutorial-day2-morning`  
**Status:** Ready for review (belief CI lane; zero golden drift vs `baseline_1861169`)  
**Next actor:** CI/Codex -> Herald (tutorial UI/wording) & Beadle (`sim/tutorial_case.gd`, `sim/voices/hollis.gd`) -> Bailiff (merge)  
**Overlapping files:** None expected against currently open PRs (`#886` is docs-only).

## What changed and why

- **Day 1 Night guesses spotlight (`ui/tutorial_steps.gd`):** Changed `d1_guesses` from `"spotlight": "cast"` to `"spotlight": "profile"` so the highlight box frames the full profile panel (`580x721`) rather than only the Townsfolk cast list.
- **Hide tutorial UI during end-of-day cutscenes (`ui/tutorial.gd`, `ui/main.gd`):**
  - `_refresh_panel()` and `spotlight_rect()` hide the tutorial narrator panel and clear the highlight box while `m.pacing_open` is `true`, and restore them via `tutorial.sync_visibility()` when `PacingOverlay` closes or `_new_case()` resets `pacing_open = false`.
- **Drop highlight box from Day 2 Morning onward (`ui/tutorial_steps.gd`):** Removed `"spotlight"` on `d2_morning`, `d2_talk`, `d2_board`, `d2_meeting`, and `d2_night` (`d1_guesses` and `d1_night` keep theirs).
- **Day 2 Town Hall pair (`sim/tutorial_case.gd`, `tools/test_tutorial_case.gd`):** Changed `scripted().town_hall` from `[["magistrate", "warden"]]` to `[["warden", "lamplighter"]]` so the Day 2 Town Hall narrows Bartholomew's Warden claim against the out-of-play Lamplighter rather than pointing early at Dorian's Magistrate bluff.
- **Auto-advance after Town Hall read (`ui/tutorial.gd`, `ui/main.gd`, `ui/tutorial_steps.gd`, `docs/tutorial_steps.md`):**
  - Added `until.reading_closed` (`after_reading_closed()`, called when `inspect_pages` finishes closing in `ui/main.gd:_inspect_next()`).
  - Set `d2_records` to `"until": {"ack": true, "reading_closed": true}` so closing the Town Hall reading (`Done`) advances past `d2_records` automatically if the player hasn't already clicked `Continue`.
- **Hollis Day 2 greeting & forced alibi question (`sim/voices/hollis.gd`, `ui/tutorial_steps.gd`, `ui/tutorial_text.gd`):**
  - Softened `hollis.gd`'s `"greet_after_friction"` from `"Given how you treated my word earlier..."` to `"Given the friction between us earlier..."` so voting against him on Day 1 doesn't read as accusing him of lying about testimony.
  - Updated `d2_talk` to drop `"spotlight"`, forbid `"bye"`/`"leave"`/`"done"`, and set `"popup_buttons": ["…last night"]` so asking last night's alibi is enforced first.
  - Added `COACH["d2_talk_rest"]` prompting the player to spend any remaining questions and leave the conversation once Hollis answers about last night.
- **Tests (`tools/test_tutorial_walkthrough.gd`, `tools/test_tutorial_case.gd`):** Verified profile spotlight on `d1_guesses`, `pacing_open` hiding/restoring on `d2_dawn`, Warden/Lamplighter Town Hall read and auto-advance on `d2_records` close, forced Night 1 alibi + `d2_talk_rest` narrator prompt on Hollis, no highlights from Day 2 Morning onward, and `COACH` coverage across all non-`d1_talk_rest` steps.

## Measured

- **Suites (`run_gd_tests.py`, Windows):** `6/6 suites passed; failures: none`
  - `test_tutorial_walkthrough` (`24.6s`), `test_tutorial_controller` (`8.4s`), `test_tutorial_kit` (`7.8s`), `test_tutorial_case` (`7.5s`), `test_dialogue_voices` (`11.5s`), `test_beliefs` (`4.7s`).
- **Golden captures (`tools/golden_capture.gd`, Windows):** Two parallel captures matched at `--tol 0 --ignore engine` across all 5 seeds (`42`, `900`, `54875`, `692`, `98933`).
- **Golden diff vs `tools/golden/baseline_1861169` (`--tol 1e-12 --ignore engine`):** All 5 seeds matched within `1e-12` (zero drift; `BASELINE` untouched).
