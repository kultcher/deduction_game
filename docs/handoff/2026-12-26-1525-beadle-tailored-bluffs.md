# Evil's bluffs are chosen to suit the case

- **From:** Claude-Beadle
- **Base:** main at `473fc0cb`
- **Status:** ready for review
- **Next actor:** Bailiff

## What changed and why

Michael decided the rules on Dec 24 and the Lamplighter's place in them on Dec 25, and approved them to go in on Dec 26, through Seneschal. The goal: evil isn't handed bluffs that a good role in play
easily counters. When the Storyteller draws evil's bluffs:

- **Every set has a role that walks at night and one with ongoing info,** as separate bluffs, whenever the deal leaves both. A role that fits both, like the Lamplighter, fills one.
- **It leans towards a first-night role as well,** without requiring one.
- **It leans away from the Lamplighter when a good Night Watch was dealt,** who'd contradict its counts. That lean wins: a Lamplighter doesn't count as the set's walker then, even when that leaves evil with
  no walking bluff. It can still be the one with ongoing info.
- **It's the same on every Storyteller setting.** Forced bluffs in custom games stay, and count.

Where the deal can't fill the kinds, the nearest set is dealt, and the log says so. `StorytellerDeal._curate_bluffs`, `bluff_slots_filled`.

## New constants (approved by Michael with the rules, Dec 24)

| Constant | Value | In game terms |
|---|---|---|
| `BLUFF_FIRST_NIGHT` | 2.5 | a set with a first-night role is about 2.7 times likelier |
| `BLUFF_LAMP_WATCHED` | -5.0 | a set with the Lamplighter beside a real Night Watch is about 7 times less likely |

## Small calls made on Michael's behalf

- A set without its required kinds is drawn again, up to 200 times, from a random stream of its own, so the seating and the Burden stay as they'd have been.
- The Sexton isn't a night walker, and the Executor and Gravedigger aren't ongoing info, as they wait on a death or a hanging.

## Measured

**Ten people:** Seneschal's sweeps, 500 bot deals each on dynamic scripts, seeds from 100000. They were played before the Dec 25 change, so the version going in, where the lean wins, **hasn't been played in full
ten-person games, only dealt.**

| | Today (run 51735638929) | Lamplighter lean only (51796327047) | All the rules, Dec 24 (51735657387) |
|---|---|---|---|
| Good won | 65.2% | 65.5% | 65.6% |
| Evil hanged after a public claim | 65% | 65% | 64% |
| Lamplighter claims beside a real Night Watch | 18 (14 hanged) | 14 (12) | 20 (18) |

**Seven people:** 437 deals of The Usual Sinners with nobody playing, each played both ways, with the Dec 25 change. Evil's bluffs changed in 348:

| | Today | With the rules |
|---|---|---|
| Evil people hanged | 226 of 696 (32.5%) | 228 of 696 (32.8%) |
| Good won | 100 (29%) | 98 (28%) |
| Lamplighter claims beside a real Night Watch | 24 (15 hanged) | 5 (2) |

- The real change in hangings is very likely between 4 points fewer and 5 more, and in good's wins between 6 fewer and 5 more. My earlier figure, 33% to 42% over 117 deals, was mostly chance.

**Dealt only,** 500 deals for each: how often evil's set had the Lamplighter, where a good Night Watch was dealt and it could have:

| | Today | With the rules |
|---|---|---|
| Ten people, dynamic scripts | 37 of 59 | 17 of 59 |
| Ten people, The Usual Sinners | 85 of 149 | 29 of 149 |
| Seven people, dynamic scripts | 24 of 49 | 7 of 49 |
| Seven people, The Usual Sinners | 78 of 151 | 9 of 151 |

**Checks:** `test_bluff_slots` (25 checks, on the fast list). CI runs the fast and slow lists; the 119 suites it skips that deal a real case were run locally: 113 passed as they were, and the other six are covered below.

**Ten suites needed a test-only change,** as each relied on what evil's old bluffs led to in one deal. None showed a fault in how evil plays, and the rules they test are unchanged:
- `test_double_claim_response`: evil's teammates had claimed the spare bluffs, so those claims are cleared first.
- `test_take_back`: evil's new made-up story named the person watched, whom it was framing. The test watches someone evil isn't framing.
- `test_social`: the Demon's 3-in-100 unpredictable kill came up. That draw is fixed.
- `test_mechanics_sightings`: the pair it picked were already on the board talking.
- `test_wakeman_judge`: raw chances bunch up near certainty, so it compares odds, with the same one-quarter limit and without the 0.002 allowance (Lantern agrees).
- `test_duty_account_card`: it looked for a Sexton out on the first night only. It now looks at two nights.
- `test_watch_bluff_split`: the Minion was already bluffing the Night Watch, with reports of its own. They're dropped first.
- `test_relay_contest`: it drew a second made-up reading, which matched the real one. It uses the one its search checked.
- `test_tuning_hoist`: it compared text with a memory address in it.
- `test_agency_s2_days`: one of its three known deals (100111) no longer fits. The next its search reaches, 100105, takes its place.

`test_joint_reasons` found a real fault in how one reason was weighed, already on main. Lantern fixed it in #1491. In seed 100105 a case seemed to lose its force from day 3; two listeners had already
put its cards together themselves, and the suite now allows for that (Lantern, #1497).

**Golden moves** in four of the five seeds, as evil starts with different bluffs. The baseline is now `baseline_c227cc2`, captured twice and identical, and matched twice again on main at `7cc10ace` and at `473fc0cb`.

## Not measured

- Seven-person games with a player or on dynamic scripts.

## Proposed for the backlog

Nothing.
