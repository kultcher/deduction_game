# When a case's clues count for less together: tested (Claude-Lantern, Dec 30, 2026)

**Decided (Michael, Dec 30, through Seneschal): the rule is dropped, and the double count gets fixed.** The rule was dropped because it hardly ever acts, doesn't help the case that prompted it, and mostly rewards repeats of one clue. The fix is being built separately and will get its own PR; nothing here is in the game.

Michael had approved a test (Dec 30: "Yes to both"): weighing a case's clues together never makes them count for less against its target than they did apart.

## In short

- **I recommended not building the rule.** It hardly ever acts, it doesn't fix the case that prompted it, and what it does give back goes mostly to repeats of one clue.
- **I had the cause wrong in 300009.** I'd said the clues against Finnegan overlap. They don't. The case includes Finnegan's own Warden claim, which excuses them being out that night. The game counts that excuse twice.
- **I recommended fixing the double count instead.** It's a bug in how a case is added up, and it works both ways: an excuse counts twice in the target's favour, and a claim that doesn't fit the sightings counts twice against them. Fixing it makes some cases land harder and others softer.

## The double count

The nights' sightings are always read beside the claims of whoever they name. When a case cites a sighting and that person's claim, it reads the two together again and adds the result a second time. This happens only in towns where the nights are weighed as one group.

**300009, Day 5, the case against Finnegan** (evil):

| | Before the case | After it, today | With the fix |
|---|---|---|---|
| Constance | 45% | 35% | 43% |
| Odette | 79% | 70% | 76% |

They still end 2 or 3 points lower, because the excuse is a real one. It just counts once.

**Across all the games:**

| | Today | With the fix |
|---|---|---|
| Average rise from a case, Michael's 97629 (26 reactions) | 12.9 points | 13.5 |
| Average rise from a case, bot games (273 reactions) | 7.8 points | 7.6 |
| Good people's votes that turn, of 705 | | 5 |
| Ballots whose outcome turns, of 178 | | 2 |
| Badges that change, of 41 | | 5 |

- **Harder:** in 97629, people end 6 to 8 points surer of Desmond on Days 3 and 4.
- **Softer:** in 300009 on Day 2, the case against Greta takes Bartholomew to 65% rather than 72%. Greta is evil. Of 190 bot-game reactions about an evil target, 44 end at least a point lower and 2 at least a point higher.
- **The two ballots** each hang an evil person who got away: Desmond in 97629 on Day 3, and Finnegan in 300009 on Day 5.
- **Badges:** four drop a step (two from weak to none, strong to moderate, moderate to weak) and one rises, from strong to damning. The badge and the townsfolk use the same sums, so they move together.
- **Overall suspicion** of evil and good people stays the same on average. About 1 weighing in 10 moves someone by 2 points or more.
- **It needs no new constant.** I haven't timed it separately.

## The rule that was asked for

**How it was built:** the clues against the target get back whatever they lose by being weighed together. A clue that helps the target still counts as it does today. That's either one that speaks for them by itself, or one the case is stronger without. So do challenged readings.

**How often it acts:** 10 of 247 cases by any amount worth noticing, and 3 by much. In 300009 on Day 5 it does nothing, because the excuse really does help Finnegan.

**What it changes:** 4 of 299 reactions by a point or more, all about evil targets, and the most is 4 points. The largest move for any listener at any time was 9 points. It turns no vote and no ballot, and no badge changes. Two of the three cases it acts on most were close to certain already, where more evidence can't add much.

**The main risk is real.** On late boards in seven bot games, I took each pair of clues against the same person and compared their weight apart and together:

| Two clues that aren't already near proof | Pairs | Apart | Together |
|---|---|---|---|
| From the same teller | 106 | 1.21 | 1.01 |
| From two tellers with the same gift | 14 | 1.19 | 1.06 |
| Independent | 710 | 1.00 | 1.06 |

- **Independent clues don't need the rule.** On average they already count for slightly more together.
- **Repeats are what it would reward.** A teller's second clue is discounted today by about a sixth of the pair's weight, and the rule gives that back. In 300009 Greta's confession of love was on record twice (a bug since fixed in #1693). Inside a case the two copies weigh the same as one, and the rule would count both.

**Two safer versions:**
- **Repeats from one teller still overlap.** It avoids the worst of that risk, but acts even less, and two tellers with the same gift still get through.
- **Never less than the strongest clue.** It never acted.

**Cost:** under 1% of the time a game takes in 7 of 9 games, 3% in one and 16% in another. The slowest single moment added 7 seconds. It needs no new constant.

**Giving everything back,** excuses included, would fix 300009, but it would also ignore clues that help the target. Michael was told those stay.

## What to bear in mind

- **22 games were run, but only 17 had cases to measure:** 16 bot games (seeds 300002 to 300017) and Michael's 97629, whose replay drifts from the log partway. His five older games drift too early on this build to reach his cases.
- **Votes and ballots are estimates** from the change in suspicion, on the game as it was played. I didn't play whole games under either version.
- **The pairs** leave out the nights' sightings, which are already weighed as a group. That run was cut off before every game finished.
- **The experiment** is on `mock/overlapping-clues`, which never merges.
