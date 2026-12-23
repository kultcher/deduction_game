# "You were there!", and naming people you'd already seen

**Agent:** Claude-Herald
**Base:** `main` at 94a80ee9.
**Status:** built and tested; needs a review.
**Next actor:** Bailiff to merge, then Beadle for `defence_framed`.

From playtest 38229: asked about the evening before, Jory said "Yesterday evening I was at the Drowned
Lamb tavern. Nobody except who's literally right here!" The player hadn't been there. One line was
doing two jobs. Michael's decisions are from Dec 22.

## What changed

- **People you'd already seen are named like anyone else**, within the usual memory and discretion. The
  speaker can't know whom you've seen. It makes no new card and still backs yours. Before, they were
  left out, or replaced by the line above when there was nobody else to name.
- **"You were there!"** (`day_you_were_there`, all 15 voices): asked where they were at a time you spent
  there with them, they say where, then this. It's said only when you ask about one time of day.
  Being at someone's home while they were in counts. `World.player_visits` now records where you went
  each phase; nothing else reads it.
- **"I'm being framed"** (`defence_framed`, all 15 voices): the lines are in, but nobody says them yet.
  Beadle decides when: someone who thinks their nominator is evil, or the main evidence against them is
  made up, leaning towards confident and composed people. It names nobody.
- **`test_decision_inspector`** now deals a fixed seed. It failed once in main's CI because it took a
  random deal, and a rare one makes no rolls during setup. Seed 224 fails the same check.

## Measured

- Golden: identical to `baseline_7ea42ee` at `--tol 0`.
- New suite `test_you_were_there` (11 checks, 8 s, on the fast list). `test_evidence_cards` checks that a
  pair you saw talking is named with no new card; it caught one in the first version.
- 13 dialogue, evidence and conversation suites pass, and the tutorial walkthrough.
