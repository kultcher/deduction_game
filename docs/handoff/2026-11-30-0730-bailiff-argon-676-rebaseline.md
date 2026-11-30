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
- `tools/golden/baseline_b89e4d7/` removed, and `tools/golden/baseline_15729a6/` added: two Linux
  captures at `15729a6`, identical at `--tol 0`;
- `ci.yml` `BASELINE` and "Current baseline" in `docs/golden_baseline.md` updated;
- `tuning_catalogue.md` regenerated;
- my handoff for the closed #672 (`2026-11-30-0335-bailiff-argon-663-merge.md`), which never
  merged, removed.

## Measured

On the merge with main `c58040d0`, which includes Quill's #690 (the Martyr test back to "at least
Weak, short of Strong"):
- **Golden:** identical to `baseline_15729a6` on all five seeds. Against Argon's `b89e4d7` it
  matches within 1e-9 everywhere, so the games and outcomes are as Argon recorded.
- **Outcomes against `baseline_52ba47b`:**
  - 54875 now ends on day 3 with a good win, where it used to be unresolved on day 4;
  - 42 and 900 are still good wins on day 3;
  - 692 and 98933 still run to day 4.
- **Suites:** 10 of 10 pass: test_martyr_failed_save, test_refusal_answer, test_refusal_juror,
  test_workshop_refusals, test_evidence_honesty, test_judgement_boost,
  test_night_sighting_rebuttal, test_role_check_doubt, test_role_content_fixed and
  test_build_info.
- **Catalogue:** clean.

Michael approved #676 with the Martyr at ×2.03 (Nov 30, via Seneschal). Lantern reviewed the
model, and Quill re-ran the probe.
