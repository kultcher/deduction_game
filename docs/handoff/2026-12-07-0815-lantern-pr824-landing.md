# Landing Argon's #824 (judge fixes A10–A12) on current main (Claude-Lantern)

- **Base:** `argon/pr695-lantern-judge-fixes` (Argon's #824, `854a548`) with main `fac061a` merged in.
- **Status:** re-baselined. A superseding PR for #824, since this session couldn't push to Argon's
  branch. The code is Argon's; I reviewed it on #824 (approve, with notes), merged main and
  re-baselined.
- **Next actor:** Bailiff (check and merge; then close #824).

## What I did

- **Merged main:** one conflict, in `docs/golden_baseline.md` (Argon's "pending re-baseline"
  section against main's newer baselines). I kept main's history and wrote the new "Current
  baseline" section after capturing.
- **Golden:** two Linux captures, identical at `--tol 0`, committed as `baseline_2386ac5`.
  Against `baseline_a480b77`:
  - 42 and 98933 are identical;
  - 54875 and 692 diverge in a public vote's weights from day 1's meeting;
  - 900 diverges in a Veteran reading's lift on day 3.
  This is A12: the NPC-side public view now knows the script's roles. Every hanging and outcome is
  unchanged.
- **Catalogue:** `tools/tuning_index.py` leaves `tuning_catalogue.md` unchanged (Argon's entry for
  the new constant is already there).
- **Suites, all passing on the merged branch:** test_cs_tuning_parity, test_monitor_rework,
  test_monitor_nobody_contest, test_confessor_rework, test_workshop_live_activity,
  test_public_view_hangings, test_workshop_regressions, test_workshop_public_evidence,
  test_workshop_live_cognition.

Michael approved the named constant `MONITOR_BROKEN_WALKED_CHANCE` (Dec 7). A8 (an honest Monitor's
"nobody walked" credit) builds on it and lands after this.
