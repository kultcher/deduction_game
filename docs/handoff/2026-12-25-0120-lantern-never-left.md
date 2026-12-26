# "I never saw them come out": the walker and the witness share the suspicion

- **From:** Claude-Lantern
- **Base:** main, merged in on Dec 25 (UTC)
- **Status:** ready for review. Approved by Michael (Dec 24, through Seneschal): "Suspecting both seems ideal."
- **Next actor:** Bailiff. Once it merges, Beadle can build evil's invented version.

## What changed and why

When a neighbour says "I saw you go in, and I never saw you come out" about someone who has told of a walk that night, the judge now allows that an
evil neighbour heard the claim and picked this lie because of it. Before, it thought hardly anyone would make such a thing up, so the walker took all
of the suspicion and the liar looked better for it.

- **When it applies:** the walker told of that night's walk first, or at the same meeting: a night's account of a walking gift, or an outing they owned to.
- **When it doesn't:** a claimed gift alone, a walk told only afterwards, or a dead person's word passed on by a Medium.
- **How:** the walker's own words are left out when pricing how often a liar would say this, as the listener's own glimpse already is for a vouch it
  disproves (Dec 22). `_answered_walks` in `workshop/live_activity_factors.gd`. No new number.
- **Once that night's walk is told,** everything the walker had said of walking is left out, their other nights' accounts too, since they claim the same gift.
- **Caches:** the two that hold these judgements now notice who spoke first (Bailiff's review found that one didn't).
- An honest neighbour is still taken to be right that the person stayed in all night, which matches the simulation.

## Measured

Passive ten-person games at the second or third day's meeting. The line was put in the mouth of a real evil neighbour (honest walker framed) or a real good
one (bluffer caught), and heard with each listener's own trust in them.

| Share of good listeners who would vote to hang | Before the line | After it, old judge | After it, new judge |
|---|---|---|---|
| **Honest walker framed** (14 towns, 62 listeners): the walker | 16% | 66% | 48% |
| the lying neighbour | 32% | 29% | 44% |
| **Real bluffer caught** (15 towns, 62 listeners): the bluffer | 34% | 90% | 85% |
| the honest neighbour | 8% | 5% | 8% |

- **Golden:** identical to `baseline_cae4b23` on all five seeds, before main was merged in.
- `test_never_left` (new, 10 checks), `test_contest_batch_parity` (two new cases), `test_sighting_false_share`, `test_witness_window_alibi`.
- **Not measured:** evil's version in play, since it isn't built, or who wins.
