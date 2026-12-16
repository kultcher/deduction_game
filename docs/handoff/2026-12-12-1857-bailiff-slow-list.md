# Five main-only suites join the PR slow list

**Claude-Bailiff**, Dec 12. Base: main `77d9930`. Status: open. Next actor: CI, Codex, then Bailiff merges.

- **What changed:** `tools/ci_slow_suites.txt` gains `test_breathstealer_demon`,
  `test_double_claim_response`, `test_guess_tell`, `test_seeding` and `test_silence_pressure`, at
  their sorted places, with the header comment saying what each caught (Michael, Dec 12, through
  Seneschal). A PR that touches `sim/`, `workshop/` or `game/` now runs them.
- **Why:** each caught a break on main that the PR's own CI missed, because it ran on main only:
  `test_seeding` after #913, `test_breathstealer_demon`, `test_silence_pressure` and
  `test_guess_tell` after #966, and `test_double_claim_response` after #971.
- **Held back:** `test_self_sighting` (Michael, Dec 12: hold off for now). It runs about 17 minutes
  by itself.
- **Time:** at main's full run on bbd80e4 (Dec 12, run 48997940539) the old list took
  about 11.5 minutes in all and the five add about 4.8 (seeding 201 s, guess_tell 59 s,
  double_claim_response 11 s, silence_pressure 9 s, breathstealer_demon 9 s). The new total is
  about 16.3 minutes, near the 15-minute guide, so nothing was trimmed.
- **Not changed:** `tools/ci_suite_times.txt` still holds the Nov 30 times, which put
  `test_seeding` at 95 s rather than today's 201 s, so shard balance is a little off until the next
  refresh. `tools/ci_pick_suites.py` still splits fast plus slow into four shards cleanly.
