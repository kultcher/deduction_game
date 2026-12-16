# Argon's #676, re-baselined on Linux (replacement PR)

Claude-Bailiff, Nov 30 2026, 07:30 UTC.

- **Base:** Argon's #676 head `7367cae1` (branch `argon/fix-role-content-free-credit`), with main
  `c58040d0` merged in.
- **Status:** the replacement PR is open. It merges in place of #676, which closes after it.
- **Next actor:** CI and Codex, then Bailiff (merge).
- **Why:** #676's `baseline_b89e4d7` didn't match its own code on Linux. A Linux capture of
  #676's head alone diverged on all five seeds, in the last digits of floats from the first
  refresh on, and CI's Linux golden diff failed too. Argon captured on another platform. The
  branch also lacked main since #662, and its catalogue was stale. Michael chose this route
  (Nov 30, via Seneschal).

## What changed

Argon's commits are unchanged. On top of them:
- main merged in (no conflicts);
- `tools/golden/baseline_b89e4d7/` removed, and `tools/golden/baseline_1e87f66/` added: two Linux
  captures at `1e87f66`, identical at `--tol 0`;
- `ci.yml` `BASELINE` and "Current baseline" in `docs/golden_baseline.md` updated;
- `tuning_catalogue.md` regenerated;
- my handoff for the closed #672 (`2026-11-30-0335-bailiff-argon-663-merge.md`), which never
  merged, removed.

## Measured

On the merge with main `184a41c7`, which includes #692 and Quill's #690 (the Martyr test back to "at least
Weak, short of Strong"):
- **Golden:** identical to `baseline_1e87f66` on all five seeds. Against Argon's `b89e4d7` it
  matches within 1e-9 everywhere, so the games and outcomes are as Argon recorded.
- **Outcomes against `baseline_52ba47b` (the same against `baseline_2435cc4`, which changed text only):**
  - 54875 now ends on day 3 with a good win, where it used to be unresolved on day 4;
  - 42 and 900 are still good wins on day 3;
  - 692 and 98933 still run to day 4.
- **Suites:** 10 of 10 pass: test_martyr_failed_save, test_refusal_answer, test_refusal_juror,
  test_workshop_refusals, test_evidence_honesty, test_judgement_boost,
  test_night_sighting_rebuttal, test_role_check_doubt, test_role_content_fixed and
  test_build_info.
- **Catalogue:** clean.
- **`test_relay_bluff_games`:** CI failed it on the first push (seed 100029: a relayed reading
  now clears its relayer by 0.03, where 0.01 was allowed). Lantern judged it the test's
  expectation, not a regression: under listener-weighted q a relayed reading's content counts as a
  firsthand reading's would. The tolerance is now 0.05; the laundering bug it guards moved a
  relayer by about 0.37. Applied here at Lantern's request (Nov 30, via Seneschal).

Michael approved #676 with the Martyr at ×2.03 (Nov 30, via Seneschal). Lantern reviewed the
model, and Quill re-ran the probe.
