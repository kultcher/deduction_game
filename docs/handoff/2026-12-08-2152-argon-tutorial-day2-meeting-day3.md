# 2026-12-08-2152 — Argon — Tutorial Day 2 meeting & Day 3 fixes (`argon/tutorial-day2-meeting-day3`)

**Base:** `566df62c` (`origin/argon/tutorial-day2-morning`, PR `#888`), branch `argon/tutorial-day2-meeting-day3`  
**Status:** Ready for review (belief CI lane; zero golden drift vs `baseline_1861169`; stacked on `#888` — merge `#888` first)  
**Next actor:** CI/Codex -> Beadle (`sim/mind_support.gd`, `sim/mind_meeting.gd`, `sim/mind_answers.gd`) & Herald (`ui/tutorial.gd`, `ui/tutorial_steps.gd`, `ui/tutorial_text.gd`, `docs/tutorial_steps.md`) -> Bailiff (merge after `#888`)  
**Overlapping files:** Stacks on `#888` (`ui/tutorial.gd`, `ui/tutorial_steps.gd`, `ui/tutorial_text.gd`, `docs/tutorial_steps.md`, `tools/test_tutorial_case.gd`, `tools/test_tutorial_walkthrough.gd`); merge `#888` first.

## What changed and why

- **Enforce Constance's Day 2 reading/claim hold (`sim/mind_support.gd`, `sim/mind_meeting.gd`, `sim/mind_answers.gd`):**
  - `MindSupport.clearing_readings()` now checks `ScriptedCase.holds_readings(w, s)` and returns `[]`, stopping Constance from exonerating/claiming Seer publicly during Hollis's Day 2 counter-nomination of Nisha.
  - `MindMeeting._accuse_tier_impl()` returns `"hint"` instead of `"reveal"` when `ScriptedCase.holds_readings(w, n)` is true so an accusation doesn't reveal her role/readings early.
  - `MindAnswers._answer_gift_impl()` keeps Constance's private `"withhold_readings_privacy"` answer when `holds_readings` is true without offering tier-4 protection/confidence requests; `_night_gift_result()` also respects `holds_readings`.
  - Zero drift on non-scripted cases (`holds_readings` returns `false` unless `w.scripted` has `hold_readings`).
- **Require filed case to nominate Hollis on Day 2 (`ui/tutorial.gd`, `ui/tutorial_steps.gd`):**
  - Added `require_case` support in `tutorial.gd:refuse()` (blocking `nominate <target> raw` and bare `nominate <target>` when no filed case is on deck).
  - Updated `d2_meeting` with `"forbid": ["nominate hollis raw"]`, `"require_case": "hollis"`, and `"popup_buttons"` covering Hollis and case-backed nomination/filing options so `"Nominate without a case"` is greyed out with `REASON["d2_meeting"]`.
- **Counter-nomination explanation beat (`ui/tutorial.gd`, `ui/tutorial_steps.gd`, `ui/tutorial_text.gd`, `docs/tutorial_steps.md`):**
  - Added `until.nominee` matching `w.meeting.pending.nominee` in `tutorial.gd`.
  - Set `d2_vote` to end when Nisha's counter-nomination opens (`{"state": "nomination", "nominee": "nisha"}`) and added `d2_counter_nom` explaining that Night Watch walks by duty while Clerk does not (so nothing else on the script explains Hollis walking out).
- **Enforce Day 3 Greta approach & hold (`ui/tutorial.gd`, `ui/tutorial_steps.gd`, `ui/tutorial_text.gd`):**
  - Explicit `grey` on a step now overrides `ALWAYS_BUTTONS` in `decorate()` (matching how `forbid` already overrides `ALWAYS_COMMANDS` in `refuse()`).
  - Added `d3_greta` forcing acceptance (`"allow": ["accept", "yes", "y", "talk"]`, `"forbid": ["decline", "no", "n"]`, `"buttons": ["Hear them out"]`, `"grey": ["Wave them off"]`, `"until": {"talk_with": "greta"}`) so `d3` and its checkpoint wait until Greta shares her Gravedigger info.
  - Updated `tutorial.gd:reset_to_checkpoint()` to re-sync `conversation_view` if replay lands inside Greta's morning talk.
- **"End tutorial" button on Day 3 (`ui/tutorial.gd`, `ui/tutorial_steps.gd`, `ui/tutorial_text.gd`, `docs/tutorial_steps.md`):**
  - Added `"dismiss": true` support (`_panel_dismissed`, `End tutorial` label) on `d3` so clicking it hides the tutorial window without cancelling the Day 3 checkpoint/reset or `end` beat.
- **Unlock crime-scene searching on Day 3 (`ui/tutorial.gd`, `ui/tutorial_steps.gd`, `docs/tutorial_steps.md`):**
  - `"search"` and `"Search here"` were disabled globally in `OFF_COMMANDS`/`OFF_BUTTONS` and never re-enabled for `d3` (despite `COACH["d3"]` mentioning searching crime scenes).
  - Added per-step `unlock_commands` / `unlock_buttons` and enabled `"search"` / `"Search here"` on `d3` while keeping `ward` and `clemency` off.
- **Tests (`tools/test_tutorial_case.gd`, `tools/test_tutorial_walkthrough.gd`, `tools/test_tutorial_controller.gd`):** Covered Constance's Day 2 hold (including bystander support on Nisha's counter-nomination and private `answer_gift`), `Nominate without a case` greyed out + `raw` refused, `d2_counter_nom`, forced `d3_greta`, `"End tutorial"` dismissal keeping checkpoint intact, Day 3 search unlocked on Nisha's crime scene, and explicit `grey` overriding `ALWAYS_BUTTONS`.

## Measured

- **C# build (`wt-tutorial-d2m-d3`):** `dotnet build Demonologist.csproj -c Debug --nologo -v q` — `0 Error(s)`.
- **Suites (`run_gd_tests.py`, Windows):**
  - `6/6` core suites passed: `test_tutorial_case` (`7.9s`), `test_tutorial_walkthrough` (`22.7s`, 71 checks), `test_tutorial_controller` (`9.7s`, 29 checks), `test_tutorial_kit` (`8.0s`), `test_meeting_flow` (`26.9s`), `test_beliefs` (`4.9s`).
  - `test_social` (`8.4s`) and `test_dialogue_voices` (`13.3s`) passed.
  - `7/7` meeting/withheld/podium suites passed: `test_meeting_m2a` (`12.6s`), `test_meeting_m2b` (`36.2s`), `test_meeting_m2c` (`27.0s`), `test_meeting_reasons` (`16.2s`), `test_withheld_asks` (`172.3s`), `test_withheld_cost` (`4.6s`), `test_pressed_again_podium` (`40.1s`).
- **Golden captures (`tools/golden_capture.gd`, Windows):** Two parallel captures matched identically at `--tol 0 --ignore engine` across all 5 seeds (`42`, `900`, `54875`, `692`, `98933`).
- **Golden diff vs `tools/golden/baseline_1861169` (`--tol 1e-12 --ignore engine`):** All 5 seeds matched within `1e-12` (zero drift; `BASELINE` untouched).

## Proposed for the backlog

- **Podium `Press with card` Night Watch routing & card filtering (`sim/mind_podium.gd`, `Quill`/`Beadle`):**
  - `MindPodium.press_card` (`sim/mind_podium.gd:407-438`) only routes `kind in ["sighting", "alibi", "secret", "vigil", "trace"]` to `press_night()`. Night Watch sightings have `kind == "info"`, `role == "nightwatch"`, so pressing Hollis on Nisha's Night Watch report falls through to `press_readings()` (`podium_nothing_new`: *"I've told the town everything my gift has shown me."*).
  - Separately, `Pickers.reacts_to()` (`ui/main_pickers.gd:375-408`) filters private 1-on-1 presentations, while podium `"Press them with a card…"` still uses `MindPodium.card_fits()` (`sim/mind_podium.gd:381-394`), which admits `alibi`, same-role `claim`, and `info` cards even when a nominee is out publicly with nothing left to tell.

Signed: Argon
