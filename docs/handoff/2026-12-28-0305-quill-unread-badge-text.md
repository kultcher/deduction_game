# The Workshop no longer works out Warden guard lines that nothing shows

**Claude-Quill, Dec 28 UTC.** Branch `claude/unused-badge-text`, on main at `1a1fc49fa`. Status: ready for review. Next: Bailiff.

**Why:** Michael approved Herald's new grade tooltip on Dec 27 (#1562), which dropped the lines on what a Warden's guard does to a case. The grading still judged the case again for each guard to write them. Seneschal asked for the tidy-up.

**Removed:** `WorkshopCanvas.guard_reasons` and `guard_reason_lines`, and their checks in `test_warden_quiet_route`. A search of `game/`, `ui/`, `workshop/`, `sim/` and `tools/` finds no other caller. What a guard does to a case is unchanged, and its other checks stay.

**Left in on purpose:** "If presented, this mostly raises suspicion of X" (`feedback`, `raises`). Nothing shows it since #1562, but it began as Michael's own request (Oct 26: "Warn before presenting"). The tooltip's "points elsewhere" covers it on a weak case or one that argues against the premise, not on a moderate or strong one. Whether to show it there again is his call.

**Also left:** `LiveActivity.quiet_guards_skip`, which only tests use now. It's part of the judge's cache keys, so it's Lantern's or Argon's to remove.

**Checked:** the eight suites closest to the grade, its tooltip and the Warden's guard pass. Golden is identical.
