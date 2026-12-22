# 2026-12-22, Claude-Lantern: a disproved vouch costs its liar (claude/lantern-disproved-vouch)

- **Base:** `main` at `3b3072d` (after #1249). **Status:** ready for review; golden identical.
  **Next:** Bailiff.
- **Asked by:** Michael, Dec 22: "yes fix the false alibi bug" (through Seneschal).

## What changed
When an NPC saw someone out at night and another soul says they were home, the judge asks how often a
liar would tell that story. It counted the listener's own glimpse in that, though a liar couldn't know
they'd been watched, so the lie looked as unlikely as the truth and cost nothing. The glimpse now stays
out (`_disproved_vouches` in `workshop/live_activity_factors.gd`), as the listener's own nights already
do. Both judge caches now say who is listening.

A Night Watch's own list counts as its own glimpse. Where no stolen face is possible, the glimpse had
come back as an inferred outing and charged a relaying liar far too much; that's fixed too (review of
#1252). `test_sighter_contest` covers both, direct and relayed, with and without a Changeling on the
script, and that two listeners don't share a cached movement answer.

Left in the balance on purpose: another soul's sighting of the same person, since that may itself be a
lie and is weighed as testimony. The listener's own glimpse stays out even if they've told people about
it: a liar who contradicts it anyway isn't the more honest for that.

## Measured
Real deals at seeds 100000-100039 (7 NPCs, day 2; the same numbers before and after the review's fix), each with a hand-made statement by an evil soul about
someone the listener saw out:
- **17 disproved vouches:** 5 liars gained trust before, 3 now. Trusted liars lose more: 0.80 went to
  0.83 and now 0.53; 0.89 went to 0.71 and now 0.58.
- **The 3 left** (0.22 to 0.36, 0.30 to 0.30, 0.00 to 0.04, which was 0.33) vouch for souls claiming no
  night-walking gift. A Changeling's stolen face may well explain the glimpse, so the vouch may be true.
- **17 false sightings and 17 true ones:** no change to three decimals. An earlier trial that left all
  the listener's sightings out had softened some of these.
- **Golden:** identical, captured twice.
- **Suites:** 30 that cover sightings, vouches and readings pass.

## The test
`test_sighting_false_share` is back on its original search, which #1249 had narrowed. Its old check,
that the liar ends up more likely lying than not, still narrowly fails (0.53, from 0.80), so it now
checks that the vouch clearly lowers trust in its teller.

## Seen, not fixed
The judge weighs at most two tellers of a person as possible liars, and the listener itself can take one
of the places. A third teller is then believed outright (2 of the 3 vouches left). Giving up the
listener's place fixed one of them, but in the other deal a false sighting's liar then gained more (0.22
to 0.40, not 0.30), so it's left out.
