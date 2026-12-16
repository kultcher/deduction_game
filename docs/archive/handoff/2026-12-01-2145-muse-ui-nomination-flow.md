# 2026-12-01, Muse: nomination flow rework — Present / Press / Proceed from the start, vote after Proceed (`muse/ui-nomination-flow-2026-12-01`)

- **Base:** main `0251fe98` (merge PR #710). Code commits `e44b1e32` and `98ae8442`.
  **Status:** ready for CI/Codex review. **Next actor:** CI/Codex, reviewing leads Beadle
  (nominations/votes) and Herald (UI), then Bailiff.
- **Merge order:** this PR merges **SECOND** of the three UI-changes PRs (main-view →
  nomination → workshop). There is **no rebase dependency with the workshop PR**: this PR
  does not touch `ui/live_case_workshop.gd` (its line 534 already disables Present at a
  nomination exactly when `statement_used`).

## What changed and why

Michael's settled spec (Dec 1, 15:15): the nomination is two separate budgets, matching
today's code. The floor keeps its one Present per meeting/day (`presented_today`); the
nomination keeps its one case per nomination (`statement_used`, qualifier = the case must
name the nominee, accuse or defend). The budgets are separate: the same case may be
re-presented on a nomination. Michael's stated reason the two budgets stay separate: he
allows re-presenting a floor case on a nomination because responses to the nomination may
create new information that changes the player's mind. So the Present button must NOT block
a floor case's re-presentation — only `statement_used` disables it. "Already presented" is
`statement_used` for this nomination only; no floor-today check anywhere, no new flag.

- `ui/main_actions.gd` (nomination branch): phase 1 shows Present (always visible; disabled
  with a tooltip once a case is on this nomination), Press (only when press is open, hidden
  for a silenced nominee), Proceed (a button-label-only rename of "Hear the town", runs
  `hear`), plus Clemency from the start. After Proceed — or Present, or auto-Proceed — only
  Vote to execute / Vote to spare (+ Clemency). The vote buttons are hidden until Proceed.
- `game/game_meeting.gd`: a new per-nomination flag `proceeded` (on `w.meeting["pending"]`)
  gates the vote. It is set by `hear` (Proceed), by the `case` command (Present), and by a
  press / `press skip` while a case is already on the nomination (auto-Proceed, new
  `_auto_proceed()` helper). Defence cases count for both the Present grey-out and the
  auto-Proceed trigger. `hear` after supporters already spoke no longer errors; a second
  Proceed errors "You've already proceeded to the vote". `_show_nomination` and
  `_player_turn_prompt` are state-aware (vote offered only once proceeded; case offered only
  while not `statement_used` and no `case_card`). Nominating ON a case still sets
  `statement_used`, so Present starts greyed out and Press auto-flows to Proceed there.
- Typed commands follow the UI (text follows the UI, Dec 1): typed `vote` is NEWLY gated
  until Proceed, with an error naming what opens it ("put a case about them ('case
  <case#>')" / "press them" / "'hear' the town"). Typed `case` still gates on
  `statement_used`, unchanged.
- Also fixed while here: `look` at a nomination re-called `_show_nomination`, which
  unconditionally reset `statement_used = false` — typing `look` after putting a case
  re-offered it. The reset now runs only the first time the nomination is shown (`proceeded`
  marks it shown).
- The vote gate's blast radius: every game driver and test drive loop had to Proceed before
  voting or it stalls. Applied mechanically (`vote no` if proceeded else `hear`) to
  `tools/autoplay.gd`, `tools/golden_capture.gd`, `tools/fixture_seeds.gd`,
  `tools/profile_c0.gd`, `tools/measure_evidence.gd`, `tools/measure_gossip_tiers.gd`,
  `tools/measure_npc_trust.gd`, `game/release_smoke.gd`, `tools/replay_54875.gd`, and ~30
  test files. Direct `w.vote_pending(...)` callers bypass the command gate by design and
  are untouched. Known consequence: old recorded logs will diverge on replay at the first
  nomination vote (`tools/log_replay.gd`, `tools/replay_54875.gd` are not CI suites).

## A bug the new gate exposed (fixed in this PR)

`MindVote.would_vote` / `dry_margin` snapshot `w.meeting` with `.duplicate(true)` and
restore it (`sim/mind_vote.gd:186,218`). Any code holding a `pending` reference across a
belief flush that runs a dry vote writes to a dead dict and the write is silently lost.
Before this PR that only lost the `supporters` list (unread); the new `proceeded` flag
made it visible — `hear` on a fresh nomination (supporters not yet spoken) ran supporters,
lost `proceeded` on the restore, and the vote stayed gated (`test_symmetric_vote`,
`test_meeting_stage` caught it). The hear / case / press paths and `_run_supporters` now
rebind `nm = g.w.meeting["pending"]` before writing after any supporters run, podium call,
or presentation gate. Verified with a probe: after the fix, `hear` then `vote yes` on a
synthetic nomination records the vote and the weak evil claim (weight 0.35) on every
listener's record.

## Measured

Suites run on this VM with the Godot .NET 4.7.2 binary, via `tools/run_gd_tests.py`
(all 0 failures):

- Required: `test_meeting_m2a` 38 checks, `test_meeting_m2b` 36, `test_meeting_m2c` 18,
  `test_nomination_case` 29 (incl. new `_test_vote_waits_for_proceed` and
  `_test_floor_case_leaves_statement_free`: a floor case spends Present, not the
  nomination's statement; re-presenting it on the nomination is allowed; the nomination
  case doesn't spend Present), `test_connections_pairings` 64.
- Fast-list edited suites: `test_bot_m4` 9, `test_buildings_tavern_town_hall` 33,
  `test_connections_cases` 115, `test_control_flow` 54, `test_conversation_nights` 233,
  `test_dialogue_decisions` 0 failures, `test_meeting_m2d` 16, `test_meeting_stage` 32,
  `test_outcomes` 0 failures, `test_prior_mapping` 7, `test_playtest_ui_nov22` 14,
  `test_public_view_hangings` 6, `test_selection_highlights` 20, `test_symmetric_vote` 12,
  `test_ui_nov30` 17 (incl. the new phase-1 labels, vote-hidden, Present-disabled, floor
  case, nominate-on-a-case greyed + auto-Proceed checks).
- Other edited suites: `test_attention_0b` 67, `test_case_memory` 12,
  `test_claim_only_reveal` 7, `test_decision_inspector` 68, `test_defence_grounds` 77,
  `test_demon_declaration` 24, `test_grim_reveal` 48, `test_held_signals` 4,
  `test_joint_reasons` 20, `test_meeting_reasons` 15, `test_meeting_stream` 8 PASS / 0
  failures, `test_nov28_ui` 15, `test_reading_trust` 7, `test_recency` 26, `test_shadow` 0
  failures, `test_tuning_hoist` 11.
- Slow list (belief lane): `test_connections` 54 checks, `test_connections_core` 119,
  `test_connections_cache` 55, `test_shared_model` 31, `test_meeting_flow` 199, all 0
  failures; `test_ui` 147 PASS lines, "UI OK". The cache suite first failed in the runner
  only on trailing script errors (its 5 checks passed): its `_play` drive loop builds the
  per-state command dict eagerly every step, so the nomination entry evaluated
  `w.meeting.pending` before the first meeting opened, when `w.meeting` has no `pending`
  key — the error skipped the command each step and the game stalled on day 1. Fixed in
  `98ae8442` with the safe `.get("pending", {})` access; the full 55 checks then pass.
  (The other drive loops use `match` arms, which evaluate lazily, and are unaffected.)
- Screenshots (read, not just captured; seed 692, real scene under xvfb):
  `~/workspace/demonologist-screenshots/ui-nomination-options.png` — "Vote on Constance"
  with Present a case about them… / Press them before the town… / Proceed, vote buttons
  hidden; `ui-nomination-after-proceed.png` — same nomination after Proceed, Vote to
  execute / Vote to spare only; `ui-nomination-after-proceed-clemency.png` — an NPC
  nomination (Constance nominates Nisha) after Proceed, vote buttons plus Invoke Clemency
  (once per case).
- Golden: local capture of all 5 default seeds to Day 4 (`tools/golden_capture.gd`, single
  run, in `/tmp/golden_nomination/seed900`) vs `baseline_ac353cb` at `--tol 0`: every seed
  DIVERGES, and in every seed the first divergence is exactly the new
  `meeting/pending/proceeded` key at the first nomination (baseline `<missing>`,
  candidate `false`), with identical reply text — so RNG state up to the first nomination
  is unchanged. Outcomes are identical in all 5: same winner (good for 900, 42, 54875;
  game not over by Day 4 for 692 and 98933 in both), same executions (same victims,
  nominators, yes/no voters), same fallbacks. The only other difference is the step count
  (+7, +3, +9, +5, +7 — one extra `hear` per nomination). This PR therefore moves golden
  mechanically and needs a re-baseline; it merges one at a time in the golden queue.
  (Single capture, not the usual double-run determinism check — CI re-captures on Linux.)

## Environment notes (for the next agent on this VM)

- The worktree's `.godot/` import cache was stale: `test_ui_nov30`, `test_playtest_ui_nov22`
  and `test_control_flow` first "failed" on trailing `SCRIPT ERROR`s for missing imports
  (`assets/art/map/town_open.png` had no `.import` file; the VN portrait preloads in
  `ui/vn_portraits.gd` failed the same way) even though every check passed — and
  `test_control_flow`'s "Continue brings the next speaker on" failed because the stage's
  `_next()` aborts at `_set_portrait` when the portrait texture can't load. Running
  `godot --headless --path . --import` fixed the cache and all three suites pass. The
  branch's `stash@{0}` ("WIP nomination flow, definition (ii)") is a dead record from a
  stopped earlier attempt; leave it alone.

## Proposed for the backlog

- `would_vote` / `dry_margin` restore `w.meeting` wholesale (`sim/mind_vote.gd`), so any
  code holding a meeting/pending reference across a belief flush can silently lose writes.
  This PR rebinds at the four sites it touches; a targeted restore (only the keys the dry
  run changed) would remove the hazard for everyone else. Suggested owner: Beadle (votes)
  or Lantern (belief model).
