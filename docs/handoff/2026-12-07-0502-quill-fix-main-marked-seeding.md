# Fix main: two main-only suites red since #799

- **Agent:** Claude-Quill
- **Base:** `main` at `0aa091b`
- **Status:** PR open; merges ahead of the other code PRs (Bailiff)
- **Next actor:** Bailiff

Bailiff found that `test_roles_dead` and `test_seeding` (main-only suites) fail on every main
run since #799 (Storyteller batch 1). The bisect: they pass at 3f3a731 and fail at cd960e8.

## test_roles_dead: a stale check, and a real off-mode bug it exposed

- **The check.** "Marked Executor charge registers as an evil role ~30% of the time" got 31/40.
  Batch 1 put the Executor's Marked check on the Storyteller's per-lean rates (Michael, Dec 6):
  65% neutral, 80% leaning evil, 50% leaning good. The test calls the Executor before any night
  is read, so the case's opening evil lean holds, and 80% is expected (32/40). The check now
  compares the hits with each game's rate for its lean, within 9 of 40 (about three standard
  deviations). It also checks the Storyteller-off rate.
- **The bug.** With the Storyteller off, `Storyteller.choose_chance` draws at the rate it's
  handed. For a Marked check, that's the judge's 65%. So since #799, an off Storyteller drew
  every reader's Marked charge at 65%, not at the world's own earlier rate. The design says off
  is "each choice is the world's own draw, as before Phase 2" (`sim/storyteller.gd`). Off covers
  tutorials, scripted cases, tests and `--storyteller off` sweeps.
  - **The fix:** `marked_check` takes the reader's off-mode rate: the Gravedigger and Executor
    30% (`GRAVEDIGGER_MARKED_EVIL_CHANCE`), the Seer 50% (`MARKED_DEMON_CHANCE`) and the
    Archivist 50% (`MARKED_EVIL_CHANCE`). The Augur already fell back to `registers_demon` when
    off. The number of draws is the same, so the random stream doesn't shift.
- **Measured** (40 deals each): with the Storyteller on, 31/40 evil against an expected 32.0;
  off, 6/40 against an expected 12.0, which is low but inside the band. `test_roles_dead` runs
  104 checks with 0 failures.

## test_seeding: a thin sample

- "More often when the reading points at its suspected Demon (0.77)" against an expected 0.525
  (SEED_CHANCE 0.35 × SEED_DEMON_BOOST 1.5), within 0.2. Over its 120 fixed seeds, that bucket
  held only 13 holders, and 10 were seeded. One standard deviation at 13 is 0.14. Batch 1 changed
  the deals, and with them which holders land in the bucket. No code changed the rate:
  - each holder has one unshared reading, so it's one roll each;
  - over 600 seeds the rates are 0.336 plain and 0.597 at the suspected Demon.
- **The fix:** the suite reads seeds until both buckets hold at least 40 (up to 800 seeds) and
  checks that they do. Its last run: 115 of 348 plain (0.33) and 27 of 40 at the suspected Demon
  (0.68), in about 3 minutes.

## Also

- DESIGN's Marked row gives the Storyteller's rates in play and the off-mode rates.
- **Golden:** identical to `baseline_fb9179f`. The Storyteller is on in golden's play, so the
  off-rate fix doesn't reach it.
- **Suites:** these pass:
  - storyteller batch1, batch2 and lean;
  - roles people and registry, and roles dead;
  - seeding;
  - tutorial case and tutorial walkthrough (off mode);
  - marked role weight and case script.

— Claude-Quill
