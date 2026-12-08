# 2026-12-08-0733 — Argon — Role-naming good-info confirmation (`ReadingConfirm`)

**Base:** `aa46659b` (`origin/main`), branch `argon/reading-confirm-role-facts`  
**Status:** Ready for review (golden-moving belief PR; local golden captures run on Windows — Bailiff to capture Linux `--tol 0` baseline)  
**Next actor:** CI/Codex -> Lantern (belief model review) -> Bailiff (Linux golden re-baseline & merge)  
**Overlapping files:** Touches `tools/test_tutorial_walkthrough.gd` (line 195–196, Day 3 Dorian vote assertion), which does not overlap `argon/tutorial-meeting` (Day 1 meeting assertions at lines 136–142) or PR #870 / #876. Golden-moving PRs merge one at a time.

## What changed and why

- **Root cause:** `Solver.reading_holds_table` evaluates a `clerk` reading only as "at least one of the pair is Good" + `Roles.fits_table` ("some assignment could place the named role on one of them"), and a `registrar` `"yes"` reading on a target only as "target is Good" (or not Demon). In a 7-NPC town, `P(at least one of a random pair is Good) = 20/21` (`95.2%`), and in a 10-NPC town `42/45` (`93.3%`) — both above `Tuning.Trust.READING_CONFIRM_MODERATE` (`0.85`). In the Day 1 tutorial, Agnes (Archivist knowing `{Hollis, Nisha}` holds the only Minion) saw `{Dorian, Greta}` as guaranteed to contain a good player, so `ReadingConfirm.assess()` returned `tier = "known"` (`1.0`, `source = "fact"`, `+0.20` trust) on Hollis's bluffed Clerk reading — triggering both the `"I've known Hollis long enough"` defense line and `"Their readings bear out what I know"` on Day 1.
- **`workshop/reading_confirm.gd`:** Added `_role_claim_confirm(view, card, listener, own)` and `_own_confirms_role_in(view, own, targets, roles)` called right after assembling `own` in `assess()`.
  - `clerk`: returns `"known"` (`1.0`, `"fact"`) iff `self_id in pair and own_role == named_role`; returns `"moderate"` (`Tuning.Trust.READING_CONFIRM_MODERATE`, `"belief"`) iff `_own_confirms_role_in` finds an own `gravedigger` or unassigned-role `executor` report naming someone in `pair` as `named_role`; otherwise `"none"`.
  - `registrar` (`target` present and `yes == true`): returns `"known"` iff `target == self_id and own_role in roles`; returns `"moderate"` iff `_own_confirms_role_in` confirms `target` in `roles`; otherwise `"none"`.
- **`tools/test_reading_confirm.gd`:** Added 7 tests covering `clerk` (other pair, self role, Gravedigger-backed), `registrar` `"yes"` (other target, self hit, self miss), and the Day 1 tutorial regression verifying Agnes does not confirm Hollis's bluffed Clerk reading. Also fixed night phase constants (`3`) and third-NPC `pair` selection in `_assess` / `clerk_gd`.
- **`tools/test_tutorial_walkthrough.gd`:** Updated Day 3 Dorian vote assertion (`Constance, Greta, you` instead of `Agnes, Constance, Greta`). Removing Agnes's false Day 1 `+0.20` Clerk confirmation trust on Hollis shifts her Day 3 vote score on Dorian slightly (`0.36 vs 0.40`, `accept`), while Constance, Greta, and the player still execute Dorian 3–2 and good still wins the tutorial.
- **`docs/golden_baseline.md`:** Recorded the pending Windows capture findings above `baseline_edac8bf` without overwriting `tools/golden/baseline_edac8bf/`.

## Measured

- **Suites (`run_gd_tests.py`, Windows):** `7/7 suites passed; failures: none`
  - `test_reading_confirm` (`5.0s`), `test_readings_agree` (`5.1s`), `test_reading_trust` (`57.1s`), `test_tutorial_case` (`8.9s`), `test_tutorial_walkthrough` (`23.8s`), `test_beliefs` (`5.6s`), `test_codex_fixes` (`4.9s`).
- **Golden captures (`tools/golden_capture.gd`, Windows):** Two parallel captures (`golden_rc_a`, `golden_rc_b`) were identical at `--tol 0 --ignore engine` across all 5 seeds (`42`, `900`, `54875`, `692`, `98933`).
- **Golden diff vs `tools/golden/baseline_edac8bf` (`--tol 1e-12 --ignore engine`):**
  - **54875 (10 NPCs) & 692 (10 NPCs):** identical within `1e-12` (zero drift).
  - **42 (7 NPCs):** diverges Day 1 afternoon (`nisha` refresh `i=0`: `npc_trust/kiran` `0.86 -> 0.74`). Same Day 3 execution (`kiran`, `yes: [merrin, isolde, fenwick]`); still running on Day 4.
  - **900 (7 NPCs):** diverges Day 1 evening (`isolde` refresh `i=7`: `npc_trust/jory` `0.90 -> 0.78`). Outcome changes: no executions through Day 3 (was `kiran` on Day 3); still running on Day 4.
  - **98933 (10 NPCs):** diverges Day 1 evening (`bart` refresh `i=2`: `npc_trust/odette` `0.55 -> 0.49`). Same executions (`isolde` Day 2, `agnes` Day 3); still running on Day 4.
- **Note for Bailiff:** Windows float rounding vs Linux requires Bailiff to capture the Linux `--tol 0` baseline for `tools/golden/` before merging.
