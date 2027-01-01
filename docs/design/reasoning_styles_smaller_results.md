# Empiricists and Believers, measured (Claude-Lantern, Jan 1, 2027)

**Nothing here is in the game.** It's built on `claude/reasoning-styles`, and waits for Michael. The design is in [reasoning_styles.md](reasoning_styles.md#the-smaller-version-michael-dec-31).

## In short

- **They don't do the main job.** The town strings evil hangings together as often with styles as without, perhaps a little more. Good people aren't hanged more often either.
- **They do make the early meetings more of an argument.** On Day 2 fewer people share a top suspect, twice as many meetings hang nobody, and votes are closer.
- **The Believer is hard for the player to move.** A case on Day 2 moves them about a third as far as anyone else.
- **Why the streaks survive, I think:** the second and third evil hangings mostly come on Days 3 and 4, when the styles have nearly faded.
- **I wouldn't merge it as it stands.** If Michael likes the arguments, there's one more version I'd test first (at the end).

## What was run

- **52 ten-person deals on top of reveal timing, each played with and without styles:** 40 with the bot playing, 12 with nobody. An earlier round on main (60 deals) is at the end.
- **The styles:** 2 and 3 of ten people, at random, whatever their side. A liked clue counts half again as much, and a passed-over one a tenth. Full with nine or more alive, half at seven, none at five.
- **Judge the feel, not the decimals.** With 40 deals, a change of about 0.3 good people hanged a game, or of 8 wins, could still be luck. Nothing in the friction table is clearly beyond luck.

## 1. Friction

| 40 bot games | Without | With |
|---|---|---|
| First two hangings both evil | 13 | 21 |
| At least two hangings, and never a good person | 11 | 17 |
| Good people hanged, a game | 0.95 | 0.85 |
| of those, by the end of Day 3 | 28 of 38 | 19 of 34 |
| Day 2 meetings that hang nobody | 5 of 40 | 11 of 40 |
| All meetings that hang nobody | 53 of 171 | 67 of 177 |
| Nominations put to a vote, a game | 8.0 | 9.6 |
| Votes within one of the line | 87 of 320 (27%) | 113 of 382 (30%) |
| Spare votes at a hanging, Days 1 to 3 | 1.9 | 1.5 |
| Last meeting | Day 4.3 | Day 4.4 |

**With nobody playing** (12 deals): 17 good people hanged either way. The first two hangings were both evil in 5 games without and 3 with.

## 2. Do they split the town early?

| Share a top suspect (bot) | Day 1 | Day 2 | Day 3 | Day 4 |
|---|---|---|---|---|
| Without | 50% | 78% | 73% | 78% |
| With | 50% | 66% | 74% | 80% |

- **The two styles do land on different people.** An Empiricist and a Believer agree on a top suspect 34% of the time over Days 1 to 3. The same two people agree 52% of the time when neither has a style.
- **Weighing the same moment both ways,** one person would suspect somebody else as an Empiricist than as a Believer 38% of the time on Day 1, 51% on Day 2, 28% on Day 3 and 11% on Day 4.
- **Neither is right more often.** On Day 2 the top suspect is evil for 60% of Believers, 63% of Empiricists and 70% of normal people.

## 3. Does the town know the whole team?

About as often, and as early: 23 of 40 bot games with styles, 21 without. In most of them it happened with a day or less left. When people are 70% sure of someone they're right a little less often (78%, against 83%).

## 4. Do the bot's cases still land?

Average rise in the accused's chance of being evil, in points, weighing 608 reactions each way:

| | Reactions | Normal | Empiricist | Believer | Believer, at a quarter |
|---|---|---|---|---|---|
| All | 608 | 9 | 10 | 4 | 5 |
| Built on what was seen | 277 | 11 | 13 | 4 | 6 |
| Built on readings and claims | 85 | 3 | 2 | 3 | 3 |
| Mixed | 246 | 8 | 9 | 5 | 6 |
| Day 2 | 198 | 17 | 21 | 6 | 8 |
| Day 3 | 164 | 8 | 8 | 5 | 5 |
| Five or fewer alive | 73 | 2 | 2 | 2 | 2 |

- **By the last five, everyone hears a case as today.**
- **One kept rule isn't quite kept.** In 3 of the 608, a case that raised a normal person's suspicion by 7 to 13 points lowered a Believer's by 3. That has to be fixed before any merge.
- **A bug I found on the way isn't the cause of the Believer's stubbornness.** For a while a Believer also played down their own sightings. With that fixed, a Day 2 case still moves them about a third as far as a normal person.

## 5. Wins

| 40 bot games | Without | With | DESIGN's target, for a skilled player |
|---|---|---|---|
| Good wins | 29 (73%) | 27 (68%) | 70 to 75% |
| The Demon is hanged | 30 (75%) | 28 (70%) | 85 to 90% name it |

Styles changed who won in 14 of the 40: good gained 6 and lost 8.

## 6. Who each style gets hanged (Vicar's question)

Votes to hang an innocent, as a share of each style's votes on innocents, on Days 1 and 2:

| | Believers | Empiricists | Normal |
|---|---|---|---|
| The same people without styles | 35% | 28% | 32% |
| With styles | 29% | 16% | 21% |

- **Believers vote to hang innocents more often than the others early on,** and Empiricists least. Empiricists are also slowest to hang evil (41% of early votes on evil people, against 53% for Believers).
- **A made-up reading had been cited against 24 of the 49 good people hanged with styles,** and 27 of 53 without. A planted sighting: 5 and 2. That's "cited against them at some point", not proof it did the hanging.

## Three games

**300024: the Demon who should have hanged.** On Day 2 the player shows a lookout sighting of Merritt, the Demon, out of doors. Without styles seven vote yes, Merritt hangs, and the game ends on Day 3. With styles, three of the town are Believers, and the same sighting barely moves them.
Finnegan: *"A pretty tale, and no more!"* Isobel: *"Other explanations fit as well as yours."* Nisha votes no: *"There's many a reason to be abroad at night that isn't the Demon's work, and I won't hang them for it."* Four votes, one short. Agnes dies that night. The player comes back on Day 3 with more, and gets six. **This is the feel at its best.**

**300015: an innocent saved.** On Day 1 Kiran, the Poisoner, claims Finnegan's own gift and nominates Finnegan as the liar. Without styles the town hangs Finnegan, a real Archivist, on the first evening. With styles Edda and Greta are Empiricists, and one person's word against another's isn't enough for them: 58% becomes 29%, and 71% becomes 53%. Both vote no. Finnegan lives, and helps hang Kiran the next day. The town still hangs an innocent later.

**300012: a win thrown away.** Howell's Archivist reading points at Odette, the Scion. Without styles Odette hangs on Day 2, the Demon follows on Day 4, and good wins. With styles the two Empiricists, Constance and Greta, want more than a reading and vote no: three votes, where five were needed and all five would have been there. The town then hangs nobody on Days 2, 3, 5, 6, 7 and 8, and loses. The styles had faded by Day 5, so they only started it. **This is the risk:** one missed chance early can become a town that never acts.

## Showing someone's style

- **What people cite doesn't show it.** On Days 1 and 2, 12% of what Empiricists cite is something seen, and 13% for Believers. There are simply more readings about early on.
- **How they answer a case already does, a little.** In 300024 all three Believers brushed the sighting off in lines that exist today. The cheapest way to make a style audible is there: one extra line when a case leans on the kind of clue someone passes over. The wording would be Michael's.

## Two calls that were mine

- **A Burden counts as something claimed,** so Believers give it more weight and Empiricists less.
- **Some things are never played down:** what someone read or saw themselves, what others say about them, and a claim to their own gift.

## New constants, if it goes in

| Constant | Value tried | In play |
|---|---|---|
| `STYLED_PEOPLE` | 5 of 10 | How many people have a style. None in any other size of town |
| `STYLE_LIKED` | 1.5 | A clue of the kind they like counts half again as much |
| `STYLE_PASSED_OVER` | 0.1 | A clue of the other kind counts a tenth |
| `STYLE_FULL_ALIVE` | 9 | Full strength with this many alive |
| `STYLE_GONE_ALIVE` | 5 | No styles left with this many alive |

**At a quarter instead of a tenth,** people change their top suspect slightly less often, and a Believer moves 8 points on a Day 2 case instead of 6. I'd use a quarter.

## What I'd do

**Don't merge this version.** It adds argument on Day 2, but the goal was to stop the town hanging its three evils in a row, and it doesn't.

**If Michael likes stories like 300024, test one more version:**
1. **Hold the styles longer:** full with seven or more alive, and gone at four. That covers Days 3 and 4, where the streaks happen. It would undo the fade he chose on Dec 29, and cases would land less evenly on Day 3, so it's his call.
2. **A quarter rather than a tenth,** so the player can still move a Believer.
3. **Fix the kept rule** above.

It would take about three hours to test. I can't promise it works: about two in three people's top suspects are already evil on Day 2, and styles don't change that. If it doesn't, the streaks need something other than how people weigh clues.

**For seven-person towns,** if styles go in at all: one of each and five normal, full with six or more alive, half at five, and none at four.

## The earlier round, on main

60 deals, before reveal timing, with the bug above (so Believers were slightly too strong):

| | Without | With |
|---|---|---|
| Bot (40): first two hangings both evil | 20 | 19 |
| Bot: good people hanged, a game | 1.05 | 0.80 |
| Bot: good wins | 26 | 26 |
| Bot: votes within one of the line | 91 of 359 | 115 of 379 |
| Nobody playing (20): first two both evil | 9 | 5 |
| Nobody playing: good people hanged, a game | 1.25 | 1.50 |

The same picture: closer votes, and no clear change in who hangs.
