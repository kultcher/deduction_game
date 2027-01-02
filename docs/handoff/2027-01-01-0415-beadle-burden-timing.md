# The Gainsayer's Burden fact and the Rumormonger's reading: about Day 3, or when relevant (Claude-Beadle)

**Base:** main after #1751 and #1769. **Status:** built and measured; moves golden, so it needs a slot. **Next actor:** Bailiff (Codex's findings are Beadle's).

## Why

Michael, Dec 31, through Seneschal: "It should be Day 3 *OR* when relevant, where by relevant I mean when it would contradict or support something. Same should be true of rumormonger." He then set how many Gainsayers keep it back ("Make it ~2 in 3"), agreed that a different Burden being claimed counts as
support, approved the Rumormonger's list ("Rumormonger list looks good"), and on the figures below said to leave the quiet Day 1 push on the Rumormonger ("Leave it").

## What changed

- **The Gainsayer's Burden fact.** About 2 in 3 keep it back, where 1 in 3 did. They tell it at about Day 3 (Day 2 with seven people), or as soon as someone claims that Burden or another, or a Rumormonger names one. Up for hanging, asked outright, in last words, or with four or fewer alive, as before.
- **The Rumormonger's reading.** Its usual day is 3, where it was 2. It comes out at once when:
  - someone claims any Burden before the town;
  - a Gainsayer says nobody has the one it heard of;
  - or that Burden would explain something about one of its two people: a reading against them (Marked), a nomination (Ill-Omened), word they were out at night, near home or not, a watch's report included (Unrequited), or a reading of theirs that another's goes against (Delusional).
- **Someone who has already spoken speaks up again** when it comes up later in the same meeting, once a meeting.
- **Evil bluffing either gift goes by the same.** Only what the town has heard counts, never what was told in private. A dead person's reading counts once the town has been told it, by the Medium or by someone they had told.

All of it is in `sim/burden_relevance.gd`, which draws nothing.

## Values

| Constant | Value | |
|---|---|---|
| `Roles.GAINSAYER.hold_back_chance` | 0.67 (was 0.35) | Michael, "~2 in 3" |
| `Roles.GAINSAYER.kept_until_day` (new) | 3 | Michael's Day 3 |
| `Reveal.USUAL_DAY.rumormonger` | 3 (was 2) | Michael's Day 3 |

## Small calls made on Michael's behalf

- "When relevant" makes a Rumormonger come out for certain, as a Clerk whose pair has settled does, unless it has promised to tell the player first.
- A kept fact told because it's Day 3, or because it bears out another Burden, uses the lines already there for telling it late. No new wording.
- A reading is "disputed" when another's reading goes the other way on the same person, or proof does.

## Measured

Nobody playing, one of the two gifts in every town, 40 games for each gift at each size, watched to Day 4. No comparison with the old rules.

| Good Rumormongers | Ten people | Seven people |
|---|---|---|
| Out on Day 1, with something relevant to answer | 11 | 10 |
| Out on Day 1, without | 6 | 9 |
| Day 2 | 10 | 13 |
| Day 3 or 4 | 9 | 4 |
| Died first | 4 | 3 |
| Still quiet after Day 4 | 0 | 1 |

| Good Gainsayers | Ten people | Seven people |
|---|---|---|
| Kept the Burden fact back | 28 | 24 |
| Told it on Day 1 / 2 / 3 | 5 / 7 / 10 | 9 / 8 / - |
| Died with it untold | 6 | 7 |

Michael has seen these figures, as they stood at 154 of the 160 games.

## Not measured

Hangings and who wins, or games with the player in them.

## Tests

- `test_burden_relevance` (new, on the fast list): 73 checks.
- `test_reveal_timing`, `test_gainsayer_town` and `test_gainsayer_voiced` follow the new timing.
- `test_relay_contest` compared the cards of two different gifts, and a gift that reads by day carries the phase on its card. It now compares that field for the gift evil named. Not a tell, and not a game fault.
- `test_fake_quiet`'s Poisoner part landed on a town with nobody suitable on a third block. It now sets where two people live, as it already did for one.
- `test_fake_quiet`'s Warden part landed on a town whose Minion is the Poisoner. That night it poisons somebody on the only block where the Demon could fake its quiet night, and there the game rightly gives the fake up, which the Poisoner part covers. The Warden part now looks for another Minion. It still tests the same thing: that the Demon fakes a quiet night behind a teammate's Warden bluff. That a Poisoner may have to give it up is still tested, in the Poisoner part.
- `test_sighting_false_share` landed on somebody who had publicly claimed a gift that walks past both places, which explains the sighting away, and on a liar the listener was already sure was evil, with no trust left to lose. It now looks for a town with neither. It still tests the same thing: that a sighting or a vouch the listener knows is wrong is scored as false, and costs its teller trust. That a claimed walk explains it away is still tested too, by adding such a claim by hand. In both suites the checks are unchanged, and so is the game's code.
- **`test_agency_s4_add_cards` fails on this PR alone, and is left as it is.** In a town that now fits it (100015), with the acting layer off, a four-card case moves listeners slightly less than a two-card one (+5.85 against +6.57 points). Lantern traced it to a real fault in the judge that this PR only brings to light. #1795 fixes it: there the four cards move them +7.02.

## Golden

Games 54875, 692, 900 and 98933 move; 42 doesn't. Two captures were identical: `baseline_e0f9a04`. Good wins three of the five by the end of day 3, where it won none; what happens in each is in `docs/golden_baseline.md`. Five games are too few to say how often good wins now.

## Proposed for the backlog

Nothing.
