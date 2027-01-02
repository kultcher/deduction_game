# People who'd rather hang someone else drop out once a vote has enough (Claude-Beadle)

- **Base:** `main` at `9ad5bbcc7`.
- **Status:** built and tested. Approved by Michael (Jan 1, "Approve tactical voting", with at most three people explaining themselves at a vote). Golden moves, so it shares a baseline with evil's voting fix (#1802), after #1795.
- **Next actor:** Claude-Bailiff. Codex's findings are mine.

## Why

`docs/design/voting.md`, section 6. Michael approved it for how a vote feels, not for balance (Jan 1).

## What changed

- **Dropping out.** Someone who'd vote to hang the nominee, but would much rather hang somebody not yet nominated today, takes their hand down when there are enough votes without theirs. That means enough to put the nominee on the block, past whoever is there. Votes already cast count, and so do the raised hands still to come.
- **Filling in.** If the vote is still short when the count reaches them, they vote yes, to put somebody on the block.
- **It never saves the nominee.** Nobody who might drop out raises a hand early. Now and then somebody with a hand up thinks again as the count reaches them. If that leaves the nominee short, whoever dropped out puts their hand back up (Codex on #1810).
- **Who never does it:** the nominator, and anyone once nobody is left who could nominate the person they'd rather hang. Evil goes by its good self's suspicions, but never to save a hand for one of its own, or while one of its own is on the block. The tutorial's votes stay scripted.
- **They say why,** in the three lines Michael approved on Dec 23, before anyone else explains a vote. They name the person they'd rather hang only if they've accused them before the town already, and the town weighs that as an accusation.
- **No thanks for it.** The nominee, and the others who voted no, don't trust them more for it.
- **The reveal** doesn't count a dropped hand as a vote the player changed. Working out what would have happened without the player, it lets those who dropped out make up the number.

The rule is in `sim/tactical_vote.gd`.

## New constants

All in `Tuning.Meeting`.

| Constant | Value | In the game |
|---|---:|---|
| `TACTICAL_GAP_SHARP` | 0.05 | A sharp person drops out when they suspect the other about 5 points more (Michael, Dec 23) |
| `TACTICAL_GAP_AVERAGE` | 0.10 | An average one, about 10 (Michael, Dec 23) |
| `TACTICAL_GAP_DULL` | 0.20 | A dull one, about 20 (Michael, Dec 23) |
| `TACTICAL_VOTE_SPEAKERS` | 3 | At most three people at one vote say they're dropping out or making up the number (Michael, Jan 1) |

## Small calls made on Michael's behalf

- The parts of the note marked *(proposed)* that this needed are built as proposed: how "enough" is counted, who never drops out, and what a dropped vote touches.
- Evil keeps its hand up while one of its own is on the block, since the vote may replace them.

## Measured

The same 21 ten-person games with a bot leading the town: evil's voting fix (#1802) alone, then with this added.

| | #1802 alone | Both |
|---|---|---|
| Breaks cover for a doomed Minion, almost alone | 0 | 0 |
| Evil hanged / good hanged | 39 / 24 | 38 / 23 |
| Evil's no votes that kept a teammate off the block | 11 | 11 |
| Votes with everyone but the nominee in favour | 36 of 192 | 38 of 196 |
| Wins, good–evil | 11–10 | 10–11 |

- **Nine hands came down,** at 8 of the 196 votes, in 6 of the 21 games. Every one was a good person's, and all 8 votes still had enough.
- **The other 15 games are exactly the same.** Of the 6, 5 went another way afterwards, and one changed winner (610006, from good to evil). The hanging that day was the same.
- **The two changes don't work against each other:** evil breaks cover and saves teammates as it did with #1802 alone.
- **610010, Day 3, is the point of it.** The town used to tie between the Demon and its Minion, and nobody hanged. Two people drop out on the Demon because they want the Minion, who hangs.

## Tests

- `test_tactical_votes` (new): 26 checks, about 15 seconds.
- 28 suites on votes, meetings, the reveal and the tutorial pass.

## Not measured

Seven-person games, and games with nobody playing.

## Golden

Two captures are identical. All five towns differ from `baseline_0574e1b`, because each vote now records who dropped out and who filled in. Apart from that:

- **54875:** Constance explains a yes on Jory in the new line. Jory fills in on Agnes and says nothing new.
- **900:** Odette explains a yes on Kiran in the new line.
- **42, 692 and 98933:** nothing else.

Nobody drops out in the five, and no vote, hanging, death or winner changes. The new baseline is taken together with #1802's.

## Still to come

Herald drafts the lines in each character's voice, for Michael. They can follow the merge.

## Proposed for the backlog

Nothing.
