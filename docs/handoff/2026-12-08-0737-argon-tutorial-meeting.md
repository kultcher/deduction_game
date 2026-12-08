# 2026-12-08-0737 — Argon — Tutorial Day 1 meeting steps (`argon/tutorial-meeting`)

**Base:** `aa46659b` (`origin/main`), branch `argon/tutorial-meeting`  
**Status:** Ready for review (presentation-only CI lane; zero sim/golden impact)  
**Next actor:** CI/Codex -> Herald (UI/tutorial review) -> Bailiff (merge)  
**Overlapping files & merge order:** Overlaps PR #870 and PR #876 on `ui/tutorial.gd`, `ui/tutorial_steps.gd`, `ui/tutorial_text.gd`, `docs/tutorial_steps.md`, and `tools/test_tutorial_walkthrough.gd` (and touches a different Day 1 section of `tools/test_tutorial_walkthrough.gd` than PR #877's Day 3 assertion). **Merge order: PR #870 -> PR #876 -> this PR** (note: once merged on top of PR #870's narrator history, auto-advancing into `d1_meeting_end` also jumps `coach_cursor` to the latest note if the player had scrolled back).

## What changed and why

- **`ui/tutorial.gd`:** Added `votes` condition support to `_done(step)` (`g.w.meeting.get("results", []).size() < int(u["votes"])`) and documented it in the header comment.
- **`ui/tutorial_steps.gd`:** Removed `"spotlight": "meeting"` from Day 1's meeting sequence and split `d1_meeting` into three non-`Continue`-gated steps:
  - `d1_meeting` (`until: {"state": "nomination"}`) — runs until the first nomination opens.
  - `d1_nomination` (`until: {"state": "meeting", "votes": 2}`) — stays active across the first vote and second nomination, then automatically fast-forwards once both votes complete (`results.size() >= 2`) even if the player never clicked past the previous note.
  - `d1_meeting_end` (`until: {"state": "night"}`) — stays active until the meeting closes.
- **`ui/tutorial_text.gd`:** Added `"d1_nomination": "NOMINATION PLACEHOLDER"` and `"d1_meeting_end": "END MEETING PLACEHOLDER"` in `COACH`, plus `REASON` entries for both.
- **`docs/tutorial_steps.md`:** Documented `votes` in the `until` condition table.
- **`tools/test_tutorial_walkthrough.gd`:** Verified that `d1_meeting`, `d1_nomination`, and `d1_meeting_end` have no spotlight and no `Continue` gating, hold `d1_nomination` through both nominations, and auto-advance to `d1_meeting_end` (`"END MEETING PLACEHOLDER"`) immediately after the second vote completes.

## Measured

- **Suites (`run_gd_tests.py`, Windows):** `4/4 suites passed; failures: none`
  - `test_tutorial_walkthrough` (`24.5s`), `test_tutorial_controller` (`9.4s`), `test_tutorial_kit` (`8.6s`), `test_tutorial_case` (`9.0s`).
- **Golden impact:** None (presentation-only CI lane; no `sim/`, `workshop/`, or `game/` files touched).
