# Balance sweep report

Records: 850 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `833ee7633e`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, passive, The Usual Sinners | 850 | 38.9% (35.7%–42.3%) | 4.71 | 1.33 | 1.43 | 2.76 | 3.3% | 0.26 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, passive, The Usual Sinners | 10.78 | 11.9% | 32.8% | 4.88 | 25.6% | 24.8% | 20.9% |

### End reasons and solvability

**10 NPCs, passive, The Usual Sinners** (n=850)

- The Demon's host was executed.: 331 (38.9%)
- Only two townsfolk remain and the Demon still walks among them.: 278 (32.7%)
- No good soul remains.: 241 (28.4%)
- Demon evidence on the board: 86.2% of games; good win rate 40.7% of 733
- Demon evidence reachable: 100.0% of games; good win rate 38.9% of 850
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, passive, The Usual Sinners

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 430 | 45.3% | 420 | 32.4% | +13.0 (+6.5 to +19.5) **\*** |
| psychologist | 368 | 34.5% | 482 | 42.3% | -7.8 (-14.4 to -1.3) **\*** |
| martyr | 263 | 34.2% | 587 | 41.1% | -6.8 (-13.8 to +0.1) |
| sexton | 300 | 43.0% | 550 | 36.7% | +6.3 (-0.6 to +13.2) |
| gravedigger | 340 | 35.3% | 510 | 41.4% | -6.1 (-12.7 to +0.6) |
| dowser | 468 | 41.7% | 382 | 35.6% | +6.1 (-0.5 to +12.6) |
| medium | 407 | 36.4% | 443 | 41.3% | -4.9 (-11.5 to +1.6) |
| veteran | 279 | 40.5% | 571 | 38.2% | +2.3 (-4.7 to +9.3) |
| clerk | 515 | 38.1% | 335 | 40.3% | -2.2 (-9.0 to +4.5) |
| warden | 282 | 40.1% | 568 | 38.4% | +1.7 (-5.3 to +8.7) |
| archivist | 441 | 38.5% | 409 | 39.4% | -0.8 (-7.4 to +5.7) |
| lamplighter | 410 | 38.5% | 440 | 39.3% | -0.8 (-7.3 to +5.8) |
| surveyor | 453 | 39.3% | 397 | 38.5% | +0.8 (-5.8 to +7.3) |
| seer | 491 | 38.7% | 359 | 39.3% | -0.6 (-7.2 to +6.1) |
| rumormonger | 503 | 38.8% | 347 | 39.2% | -0.4 (-7.1 to +6.2) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling | 431 | 42.0% | 419 | 35.8% | +6.2 (-0.3 to +12.7) |
| poisoner | 417 | 36.7% | 433 | 41.1% | -4.4 (-11.0 to +2.1) |
| scion | 411 | 37.2% | 439 | 40.5% | -3.3 (-9.9 to +3.2) |
| revenant | 441 | 39.7% | 409 | 38.1% | +1.5 (-5.0 to +8.1) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| ill_omened | 204 | 47.5% | 646 | 36.2% | +11.3 (+3.5 to +19.1) **\*** |
| delusional | 213 | 32.4% | 637 | 41.1% | -8.7 (-16.1 to -1.4) **\*** |
| marked | 218 | 36.2% | 632 | 39.9% | -3.6 (-11.1 to +3.8) |
| unrequited | 215 | 40.0% | 635 | 38.6% | +1.4 (-6.1 to +9.0) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 5 night-walkers | 262 | 46.6% | 588 | 35.5% | +11.0 (+3.8 to +18.2) **\*** |
| 4 night-walkers | 368 | 34.8% | 482 | 42.1% | -7.3 (-13.9 to -0.8) **\*** |
| 3 night-walkers | 220 | 36.8% | 630 | 39.7% | -2.9 (-10.3 to +4.6) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 515 | 4.0 | 5.4% | 26.8% | 96.7% |
| rumormonger | 503 | 3.9 | 7.0% | 23.3% | 96.4% |
| seer | 491 | 2.6 | 39.9% | 15.3% | 81.3% |
| dowser | 468 | 2.3 | 47.9% | 17.1% | 84.0% |
| surveyor | 453 | 3.9 | 6.4% | 22.1% | 95.8% |
| archivist | 441 | 3.7 | 9.1% | 26.5% | 93.4% |
| nightwatch | 430 | 2.4 | 46.5% | 10.7% | 86.7% |
| lamplighter | 410 | 2.5 | 37.1% | 11.2% | 80.7% |
| medium | 407 | 2.9 | 28.0% | 18.7% | 85.5% |
| psychologist | 368 | 2.9 | 30.4% | 14.4% | 81.5% |
| gravedigger | 340 | 2.3 | 44.4% | 13.5% | 85.6% |
| sexton | 300 | 2.8 | 30.7% | 13.3% | 71.0% |
| warden | 282 | 2.6 | 36.5% | 18.4% | 83.7% |
| veteran | 279 | 4.0 | 7.5% | 19.7% | 92.8% |
| martyr | 263 | 3.1 | 18.3% | 16.0% | 86.3% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| medium | 302 | 163 | 0.3% | 44.0% |
| nightwatch | 264 | 137 | 0.4% | 47.7% |
| psychologist | 244 | 57 | 0.8% | 45.1% |
| warden | 193 | 131 | 1.0% | 50.8% |
| archivist | 192 | 55 | 1.0% | 38.5% |
| dowser | 189 | 42 | 1.6% | 54.5% |
| seer | 188 | 38 | 2.1% | 52.7% |
| surveyor | 177 | 53 | 2.8% | 44.6% |
| rumormonger | 171 | 36 | 6.4% | 46.2% |
| clerk | 169 | 39 | 7.1% | 49.1% |
| gravedigger | 147 | 37 | 2.7% | 54.4% |
| lamplighter | 132 | 57 | 0.8% | 55.3% |
| martyr | 72 | 2 | 0.0% | 38.9% |
| veteran | 44 | 1 | 2.3% | 31.8% |
| sexton | 36 | 1 | 0.0% | 52.8% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| dowser + nightwatch | 215 | 49.3% | 635 | 35.4% | +13.9 (+6.2 to +21.5) |
| demon + nightwatch | 430 | 45.3% | 420 | 32.4% | +13.0 (+6.5 to +19.5) |
| nightwatch + revenant | 233 | 47.2% | 617 | 35.8% | +11.4 (+3.9 to +18.8) |
| clerk + psychologist | 228 | 31.6% | 622 | 41.6% | -10.1 (-17.2 to -2.9) |

## Counters: evil's bluffs and Minions against the good roles dealt

Each size and player, with every Storyteller setting and build pooled. A deal played more than once counts once, as the average of its games. Pairs need 30 deals on each side. Listed: under a 1% chance of a gap this big if the pair did nothing, and for a bluff, as clearly apart from what the role does to evil's other bluffs. **\***: it holds up against the number of pairs compared (about 1 marked pair in 10 would be chance). An unmarked pair is a lead to check, not a finding. Every pair is in the summary JSON.

### 10 NPCs, passive, The Usual Sinners

850 games of 850 deals.

**Evil's public bluff against a good role dealt: the bluffer hanged**

174 pairs compared; 2 listed, where chance alone would list about 1.7 at most; 2 marked.

| Bluff | Good role | Hanged with it (deals) | Without it (deals) | Difference (95% CI) | The role's difference over other bluffs |
|---|---|---|---|---|---|
| clerk | dowser | 62.6% (99) | 30.0% (70) | +32.6 (+18.1 to +47.2) **\*** | +5.9 |
| clerk | psychologist | 33.3% (72) | 60.8% (97) | -27.5 (-42.2 to -12.7) **\*** | -2.9 |

**Evil's public bluff against a good role dealt: good won**

174 pairs compared; 0 listed, where chance alone would list about 1.7 at most; 0 marked.

**Minion against a good role dealt: good won**

60 pairs compared; 0 listed, where chance alone would list about 0.6 at most; 0 marked.

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|

## Watch list (Michael, Dec 13)

The items under "Watch in the next sweeps" in docs/balance_sweep.md, with the reference figure where there is one. Claim worth is the public record's (Evil.public_claim_value), the Warden kept apart. Records from before the watch are skipped.

### 10 NPCs, passive, The Usual Sinners (n=850)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 64 | 21.9% | – |
| One kill night survived | 572 | 37.4% | 36% |
| Two or more | 384 | 36.2% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 1665 | 733 | 44.0% | 65% |
| Mid claim (worth 3) | 922 | 385 | 41.8% | 41% |
| Low claim (worth 2) | 1367 | 494 | 36.1% | – |
| Claim worth nothing now (spent, Martyr, ...) | 5739 | 784 | 13.7% | – |
| The Warden | 296 | 139 | 47.0% | 22% |
| Never claimed | 5001 | 682 | 13.6% | 8% |

- Strong good claimants hanged: 201 of 1165 (17.3%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 1.33 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 376, Minion 438, both 0, neither 318 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.44 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.41 a game.
- Vouches caught (someone saw the subject out): 1, in 1 catches; lies about another rebutted at the meeting: 124.
- Readings about others doubted: 0.74 a game.
- Confronting a secret: 2.29 a game (1273 honest answers, 674 evil denials, 0 admissions of the Mark). Lies: 21.58 a game, of which confrontation denials 0.79 a game.
- Evil alibi lies: 0.09 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 344 of 524 (65.6%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 3437 kill choices (70 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 363 of 3367 (10.8%), and to spare its Demon frame in 684 of 3367 (20.3%).
- Evil reworking a made-up reading: 96 of 5620 (1.7%) of the checked readings (5632 made up, 12 never checked). Of the rest: kept 5199, slipped through unnoticed 194, held back 121, told true instead 10. Lies that did little against the frame but were kept to shield a teammate: 27.
- "I lost the thread": no presented cases heard in this cell.
- Spare the Delusional (smarter evil 3.1): evil took 63 kill candidates to be Delusional, 35 of 63 (55.6%) of them rightly; it saw through 35 of 509 (6.9%) of the real Delusional's candidacies. The spare changed the pick 18 times; 31 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 95 claimants poisoned (80 after a wrong poisoned reading, 15 after only true clears), declined 98, broke off 7. Kept poisoned 166 nights; of the 153 readings shared from them, 137 of 153 (89.5%) misled. Killed all the same while kept: 11.
- A failed kill's penalty lifted once its protector was gone: 22 candidacies; the Demon went back for them 14 times.
- Reading an unclaimed walker (smarter evil 3.5): 154 kill candidacies carried the walker bonus. Really a walking gift: 110 of 154 (71.4%); the Unrequited: 11; anything else: 33. The bonus changed the pick 76 times; 97 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 158 opportunities in 850 games (0.19 a game, 0.06 per evil soul); evil took 69 of 158 (43.7%). Told by gossip 31 times, at the meeting 64. Listeners noticed the swap 1 times (and an honest relay clashed 0 times).
- Contesting a relayed dead reading (Michael, Dec 21) in 850 games: evil answered a true relay 2 times (the town sided with the teller 6, the answer 5, neither 1). Evil had 2 chances to answer a true relay and took 1.
- Backing the Demon's walking claim (Michael, Dec 22) in 850 games: the Demon told the town a walking story in 122; a Minion had 78 nights it could back one and backed 22, telling the town of 12. Good souls caught it lying 0 times. In games with a backing the Demon was hanged in 3 and the backer in 4.
- A faked quiet night (Michael, Dec 22) in 850 games: evil held a Warden or Veteran bluff in 243, had 109 nights it could fake, and faked 56 (Warden 51, Veteran 5; 32 the Demon's own bluff). The bluffer claimed the gift in 56, was hanged within two days in 14, and evil won 43. The good's mean suspicion of the bluffer went 0.17 -> 0.12 from the fake to the end, and their trust 0.51 -> 0.13.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.165, good 0.121, evil/good 1.36× (target about 1.5×, #1106). Of all accusations: evil 1768 of 6351 (27.8%), good 2266 of 10575 (21.4%). Evil borrowed the town's reason: 2134; held its tongue: 2422.
- The Revenant as evil's frame (#1107): dealt in 441 game(s); evil switched to it in 440 of 441 (99.8%); hanged in 219, with its curse ready in 205; evil won 266 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 1128 of 39043 (2.9%) of good votes (6643 carried the preference); in 501 of 850 (58.9%) games.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 651 | 3003 | 4.61 |
| damning | 116 | 401 | 3.46 |
| moderate | 1472 | 5411 | 3.68 |
| weak | 2455 | 6183 | 2.52 |
| contradicts | 330 | 680 | 2.06 |
| none | 4137 | 8744 | 2.11 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| nightwatch | 1159 | 9.9% | – |
| seer | 743 | 14.3% | 50.0% |
| dowser | 696 | 33.9% | 27.8% |
| lamplighter | 595 | 26.6% | 14.5% |
| gravedigger | 212 | 52.8% | – |
| archivist | 198 | 0.0% | – |
| surveyor | 179 | 21.2% | 50.0% |
| clerk | 170 | 2.9% | – |

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, passive, The Usual Sinners (n=850 games, 34321 good votes)

- Yes: 14902 (43.4%). Close: 3061 (8.9%). Pivotal: 6007 (17.5%); close and pivotal: 551 (1.6%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 14832 | 3461 |
| shared_execution_priority | 2350 | 320 |
| town_pressure | 1511 | 343 |
| prefers_block | 1128 | 284 |
| player_votes_no | 782 | 190 |
| self_nomination | 494 | 17 |
| revenant_curse | 139 | 23 |
| gravedigger_wants_hanging | 120 | 12 |
| ill_omened_cost | 66 | 23 |
| trusts_nominee | 37 | 10 |
| resentment | 17 | 5 |
| distrusts_nominator | 6 | 1 |

## The belief model at the vote, and the killer's traces

For each good voter's ballot, the voter's chance that the nominee is evil as the judge weighs it and as the voter acts on it (after the acting squash, the badge lift and the player's words), from the refresh the vote read (tools/sweep_taps.gd). Killer traces: each searched kill scene's place-trace left by the killer, and whether the town could see that the killer fits it (their work, or a haunt the player had learned by the end; a passing walker's trace is left out).

### 10 NPCs, passive, The Usual Sinners (n=850 games, 33439 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.027, mean size 0.043. On opposite sides of even odds: 1714 (5.1%), the acting value the higher in 172.
- On evil nominees (18152 ballots): judge 0.696, acting 0.658.
- On good nominees (15287 ballots): judge 0.455, acting 0.442.

## Where rapport, credibility and NPC trust come from

Every change to the three values, by the event that made it (sim/value_tally.gd). Share of movement is the source's absolute change over the value's total; a source at 40% or more is flagged dominant, under 1% near zero. Bot and passive cells are separate: a passive player does almost nothing, so its rapport and credibility rows show the town's own drift, not "no effect". Credibility moves only at dawn, toward the track record's target; "track record: <kind>" is each kind of claim's exact share of that move, beside the pull toward the middle, the declaration offset and the clamp.

### 10 NPCs, passive, The Usual Sinners (n=850 games)

**Rapport (NPCs' trust in the player):** per game, net +0.431, total movement 0.431.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| the Demonologist voted to spare me | 100.0% | 10.78 | +0.0400 | +0.4311 | dominant |

**Credibility (the player's track record):** no changes recorded.

**NPCs' trust in each other:** per game, net -3.739, total movement 11.409.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| voted to hang me | 20.8% | 24.76 | -0.0959 | -2.3730 |  |
| nominated me | 19.2% | 9.79 | -0.2235 | -2.1878 |  |
| agreement | 16.8% | 95.74 | +0.0200 | +1.9141 |  |
| accused me | 13.8% | 16.20 | -0.0970 | -1.5714 |  |
| voted to spare me | 9.1% | 34.83 | +0.0300 | +1.0439 |  |
| accused me (sighting) | 5.5% | 1.90 | -0.3278 | -0.6224 |  |
| private share (gossip bond) | 3.2% | 18.16 | +0.0180 | +0.3265 |  |
| accused me (reading) | 2.7% | 1.10 | -0.2817 | -0.3109 |  |
| reading about others clashed with mine | 1.7% | 0.74 | -0.2579 | -0.1905 |  |
| reading confirmed (known) | 1.6% | 1.25 | +0.1483 | +0.1856 |  |
| hid an unrequited love | 1.5% | 0.69 | -0.2474 | -0.1717 |  |
| reading confirmed (small) | 1.3% | 3.76 | +0.0400 | +0.1502 |  |
| reading confirmed (moderate) | 0.9% | 1.33 | +0.0797 | +0.1057 | near zero |
| caught lying about another | 0.9% | 0.24 | -0.4270 | -0.1005 | near zero |
| confided in (listener) | 0.5% | 0.65 | +0.0799 | +0.0519 | near zero |
| grief: nominated a friend | 0.2% | 0.24 | -0.1092 | -0.0266 | near zero |
| confided in (teller) | 0.2% | 0.65 | +0.0400 | +0.0259 | near zero |
| warden save (warden) | 0.1% | 0.09 | +0.0932 | +0.0080 | near zero |
| warden save (saved) | 0.0% | 0.06 | +0.0811 | +0.0051 | near zero |
| passed on a dead soul's reading that clashed with what they told me | 0.0% | 0.00 | -0.5320 | -0.0006 | near zero |

## Marked watch

- Games with Marked dealt: 218; with an evil Marked claim: 69.
- (a) The real holder was never hanged: 59 of 69 games with an evil Marked claim; 172 of 218 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 1 | -0.238 | 0 | 1 | 1 |
| Minion | 5 | -0.081 | 0 | 5 | 5 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (850 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 23559 | 0.50 | 4.59 | +0.50 (3916) | +0.41 (4557) | −0.42 (2905) | 46.2% | 35.6% | 3416 |
| gravedigger | 9490 | 0.33 | 4.76 | +0.16 (645) | +0.13 (952) | −0.23 (1052) | 40.4% | 40.2% | 4203 |
| veteran | 4389 | 0.30 | 2.79 | +0.48 (545) | +0.37 (333) | −0.25 (757) | 62.1% | 45.3% | 885 |
| archivist | 75760 | 0.30 | 6.82 | +0.63 (4300) | +0.53 (7323) | −0.18 (15897) | 37.0% | 36.9% | 17594 |
| martyr | 3540 | 0.26 | 2.50 | – | – | −0.17 (753) | – | – | 1306 |
| rumormonger | 82589 | 0.25 | 5.40 | +0.15 (17446) | +0.14 (25073) | −0.37 (4117) | 41.0% | 38.0% | 18049 |
| surveyor | 63439 | 0.23 | 5.52 | +0.24 (8434) | +0.21 (12995) | −0.20 (8306) | 39.4% | 36.8% | 14236 |
| secret_claim | 28437 | 0.20 | 5.96 | – | – | −0.12 (5913) | – | – | 9463 |
| warden | 32 | 0.20 | 1.03 | +0.10 (11) | +0.10 (14) | – | 44.0% | 36.1% | 1 |
| alibi | 440 | 0.19 | 0.99 | +0.09 (37) | +0.09 (54) | −0.20 (95) | 40.7% | 36.7% | 18 |
| claim | 11059 | 0.18 | 5.61 | +0.08 (1) | – | −0.17 (532) | 100.0% | 100.0% | 1137 |
| psychologist | 8289 | 0.16 | 4.51 | +0.34 (252) | +0.33 (537) | −0.11 (1053) | 31.9% | 39.4% | 2705 |
| sighting | 975 | 0.15 | 2.81 | +0.21 (51) | +0.17 (71) | −0.11 (156) | 41.8% | 34.7% | 31 |
| nightwatch | 981 | 0.14 | 1.66 | +0.21 (73) | +0.20 (144) | −0.11 (205) | 33.6% | 33.3% | 11 |
| clerk | 45788 | 0.12 | 5.59 | +0.07 (7698) | +0.07 (11885) | −0.20 (2745) | 39.3% | 35.1% | 7999 |
| seer | 10802 | 0.11 | 4.78 | +0.12 (1234) | +0.12 (2369) | −0.09 (1688) | 34.2% | 36.1% | 1247 |
| sexton | 54 | 0.06 | 0.08 | – | – | – | – | – | 0 |
| lamplighter | 29 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 15828 | 0.50 | 4.59 | +0.51 (2505) | +0.42 (3186) | −0.43 (1967) | 44.0% | 34.5% | 2245 |
| gravedigger | 6935 | 0.33 | 4.76 | +0.15 (489) | +0.13 (696) | −0.24 (688) | 41.3% | 41.1% | 3216 |
| veteran | 2435 | 0.31 | 2.79 | +0.54 (287) | +0.37 (162) | −0.27 (413) | 63.9% | 48.4% | 595 |
| archivist | 32581 | 0.29 | 5.73 | +0.60 (1670) | +0.52 (2820) | −0.18 (6320) | 37.2% | 38.2% | 9712 |
| rumormonger | 33446 | 0.26 | 4.98 | +0.15 (6314) | +0.14 (8671) | −0.35 (1635) | 42.1% | 39.3% | 9762 |
| martyr | 1864 | 0.25 | 2.00 | – | – | −0.16 (365) | – | – | 789 |
| surveyor | 26592 | 0.23 | 5.22 | +0.24 (3165) | +0.22 (4970) | −0.21 (3232) | 38.9% | 37.3% | 7759 |
| secret_claim | 14129 | 0.20 | 5.70 | – | – | −0.12 (2624) | – | – | 5858 |
| warden | 32 | 0.20 | 1.03 | +0.10 (11) | +0.10 (14) | – | 44.0% | 36.1% | 1 |
| alibi | 427 | 0.19 | 0.99 | +0.09 (37) | +0.09 (54) | −0.20 (91) | 40.7% | 36.7% | 18 |
| claim | 4994 | 0.18 | 5.38 | +0.08 (1) | – | −0.15 (309) | 100.0% | 100.0% | 837 |
| psychologist | 5038 | 0.16 | 4.51 | +0.34 (167) | +0.32 (305) | −0.12 (552) | 35.4% | 40.3% | 1846 |
| sighting | 939 | 0.15 | 2.81 | +0.21 (50) | +0.17 (68) | −0.11 (153) | 42.4% | 34.7% | 30 |
| nightwatch | 966 | 0.14 | 1.66 | +0.21 (73) | +0.20 (144) | −0.11 (199) | 33.6% | 33.3% | 11 |
| clerk | 17093 | 0.12 | 4.96 | +0.07 (2492) | +0.07 (4034) | −0.21 (982) | 38.2% | 34.9% | 3866 |
| seer | 7820 | 0.11 | 4.78 | +0.13 (837) | +0.12 (1771) | −0.09 (1255) | 32.1% | 35.2% | 855 |
| sexton | 35 | 0.06 | 0.08 | – | – | – | – | – | 0 |
| lamplighter | 29 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 46.7% / 42.3% (11732) | – | 25.5% / 28.7% (3253) | – | 24.6% of 3536 | 36.5% of 2101 | 1716 (−0.67) / 426 (+0.37) | 568 (−0.26) / 352 (+1.41) |
| archivist | 53.0% / 43.0% (3074) | 0.0% / 38.1% (138) | 3.3% / 26.7% (1278) | – | 37.5% of 11280 | 35.2% of 5112 | 708 (−0.15) / 180 (+0.38) | 259 (−0.10) / 231 (+0.36) |
| surveyor | 47.8% / 41.4% (5404) | 19.9% / 38.9% (171) | 21.4% / 28.8% (2560) | – | 34.4% of 6035 | 35.5% of 2684 | 986 (−0.07) / 27 (+0.28) | 476 (−0.07) / 43 (+0.52) |
| clerk | 46.7% / 38.6% (4275) | 36.2% / 39.7% (378) | 19.2% / 25.5% (1873) | – | 13.9% of 2388 | 47.1% of 1148 | 1738 (−0.06) / 262 (+0.22) | 696 (−0.07) / 161 (+0.58) |
| dowser | 49.4% / 37.1% (4320) | 40.1% / 34.7% (177) | 25.0% / 25.1% (1194) | – | 26.3% of 5376 | 25.8% of 1543 | 310 (−0.12) / 53 (+0.56) | 123 (−0.15) / 34 (+1.21) |
| secret_claim | – | – | – | – | 47.1% of 2249 | 35.8% of 4374 | 0 / 582 (+0.61) | 0 / 1066 (+0.95) |
| seer | 41.5% / 38.5% (1816) | 27.3% / 35.7% (132) | 7.3% / 26.2% (660) | – | 35.0% of 3064 | 31.9% of 351 | 438 (−0.15) / 156 (+0.26) | 43 (−0.18) / 114 (+0.13) |
| gravedigger | 55.3% / 55.2% (600) | 30.8% / 30.8% (65) | 26.3% / 26.2% (520) | – | 37.2% of 1249 | 35.2% of 634 | 297 (−0.11) / 29 (+1.33) | 243 (−0.08) / 74 (+1.91) |
| psychologist | 56.9% / 52.3% (248) | 0.0% / 35.9% (9) | 12.1% / 26.7% (215) | – | 41.3% of 853 | 32.2% of 540 | 507 (−0.11) / 25 (+0.16) | 658 (−0.09) / 58 (+0.38) |
| claim | 100.0% / 100.0% (1) | – | – | – | 48.0% of 323 | 37.4% of 406 | 30 (−0.07) / 2266 (+0.15) | 76 (−0.07) / 1044 (+0.31) |
| veteran | 68.5% / 51.2% (409) | – | 17.5% / 19.7% (40) | – | 36.2% of 1100 | 29.4% of 51 | 46 (−0.18) / 173 (+0.42) | 5 (−0.20) / 16 (+0.37) |
| martyr | – | – | – | – | 41.1% of 679 | 43.4% of 182 | 19 (−0.07) / 138 (+0.70) | 0 / 46 (+0.61) |
| nightwatch | 35.6% / 35.0% (177) | 0.0% / 34.7% (3) | 27.0% / 25.3% (37) | – | 37.0% of 479 | 14.9% of 148 | 43 (−0.15) / 14 (+0.40) | 35 (−0.19) / 12 (+0.06) |
| sighting | 46.0% / 36.1% (100) | 100.0% / 33.3% (1) | 17.6% / 26.1% (17) | – | 26.3% of 434 | 23.1% of 117 | 4 (−1.32) / 125 (+0.20) | 5 (−0.35) / 64 (+0.23) |
| alibi | 40.7% / 36.7% (91) | – | – | – | 29.0% of 310 | – | 0 / 0 | – |
| sexton | – | – | – | – | – | – | 33 (−0.06) / 0 | 2 (−0.06) / 0 |
| warden | 44.0% / 36.1% (25) | – | – | – | 0.0% of 4 | – | 1 (−0.21) / 1 (+0.16) | – |
| lamplighter | – | – | – | – | – | – | 22 (−0.06) / 0 | 5 (−0.06) / 0 |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibix5+lamplighterx3+nightwatchx3+sightingx2 | 18 | 3.20 | 5.84 | – | – | −4.22 (2) | – | – | 4 |
| item:alibix2+lamplighterx4+nightwatchx4+sightingx14 | 17 | 3.05 | 6.38 | – | – | – | – | – | 6 |
| item:alibi+lamplighterx3+nightwatchx3+sightingx10 | 17 | 2.78 | 6.26 | – | – | – | – | – | 4 |
| item:alibix5+lamplighterx2+nightwatchx4+own_facex2+sightingx6 | 18 | 2.63 | 4.61 | – | – | – | – | – | 6 |
| item:alibix9+nightwatchx3+own_face+sightingx5 | 18 | 2.53 | 5.59 | – | – | – | – | – | 2 |
| item:alibix4+lamplighterx2+nightwatchx3+own_face+sightingx8 | 18 | 2.47 | 9.11 | – | – | – | – | – | 1 |
| item:alibix3+nightwatchx4+own_facex2+sightingx18 | 18 | 2.40 | 5.19 | – | – | – | – | – | 4 |
| item:alibix2+lamplighterx4+nightwatchx4+sightingx8 | 15 | 2.36 | 5.54 | – | – | – | – | – | 4 |
| item:alibix7+nightwatchx3+own_face+sightingx4 | 61 | 2.33 | 5.65 | +1.98 (2) | – | – | 100.0% | 41.7% | 6 |
| item:alibix3+nightwatchx4+own_face+sightingx6+warden | 17 | 2.21 | 4.95 | +0.29 (1) | +0.27 (1) | – | 50.0% | 50.0% | 2 |
| item:alibix7+nightwatchx3+sightingx12 | 18 | 2.18 | 4.45 | – | – | – | – | – | 2 |
| core:archivist+dowserx2+rumormonger+secret_claimx2+seerx4+surveyor | 18 | 2.16 | 5.29 | – | – | −1.77 (2) | – | – | 5 |
| item:alibix4+nightwatchx4+own_facex2+sightingx15 | 18 | 2.13 | 4.37 | – | – | – | – | – | 4 |
| item:alibix4+lamplighter+nightwatchx2+own_face+sightingx12 | 12 | 2.11 | 4.29 | – | – | −3.16 (1) | – | – | 2 |
| core:alibix10+clerk+dowserx3+nightwatchx4+rumormonger+sightingx7+surveyor | 18 | 2.11 | 5.89 | – | – | – | – | – | 0 |
| item:alibix3+lamplighterx3+nightwatchx3+sightingx2+warden | 18 | 2.10 | 4.85 | – | – | – | – | – | 3 |
| item:alibix3+lamplighterx2+nightwatchx2+own_face+sightingx4+warden | 18 | 2.09 | 4.36 | – | – | – | – | – | 4 |
| item:alibix7+lamplighterx2+nightwatchx3+own_face+sightingx7 | 36 | 2.08 | 7.48 | +0.10 (1) | – | −2.84 (2) | 100.0% | 100.0% | 2 |
| item:alibix10+nightwatchx4+sightingx7 | 27 | 2.03 | 5.38 | – | – | – | – | – | 3 |
| item:alibix4+lamplighterx3+nightwatchx4+sightingx7+warden | 35 | 2.01 | 5.01 | – | – | −1.20 (1) | – | – | 1 |
| item:alibix3+lamplighterx4+nightwatchx4+own_face+sightingx11 | 17 | 1.99 | 4.74 | – | – | −0.48 (1) | – | – | 5 |
| item:alibix4+lamplighterx2+nightwatchx4+own_face+sightingx6 | 27 | 1.96 | 4.37 | – | – | – | – | – | 6 |
| item:alibi+lamplighterx2+nightwatchx3+sightingx3 | 18 | 1.96 | 6.84 | – | – | −1.01 (4) | – | – | 4 |
| item:alibix5+nightwatchx2+sightingx5 | 44 | 1.93 | 5.73 | – | – | −1.62 (1) | – | – | 3 |
| item:alibix7+nightwatchx3+own_face+sightingx3 | 51 | 1.93 | 5.54 | – | – | – | – | – | 8 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:seerx2+sightingx2 | 11 | 0.65 | 2.19 | +0.62 (2) | – | – | 100.0% | 50.0% | 7 |
| npc:archivist+dowser+rumormonger+secret_claim | 19 | 0.53 | 1.53 | +0.18 (1) | – | – | 100.0% | 25.0% | 1 |
| npc:dowser+gravediggerx2+rumormonger | 11 | 0.47 | 2.12 | +0.29 (1) | – | – | 100.0% | 33.3% | 3 |
| npc:archivistx2+dowserx2+gravedigger+martyr+rumormonger+surveyor | 34 | 0.45 | 2.81 | +0.05 (1) | +0.06 (1) | −1.54 (5) | 50.0% | 75.0% | 5 |
| npc:claim+seer | 19 | 0.44 | 2.69 | – | – | −0.07 (1) | – | – | 4 |
| npc:archivist+dowser+nightwatch+rumormonger+seerx2 | 14 | 0.38 | 2.04 | +0.39 (2) | +0.24 (1) | −0.16 (2) | 66.7% | 88.9% | 2 |
| npc:dowser+nightwatchx2+rumormonger | 63 | 0.35 | 2.81 | – | +0.12 (13) | −1.19 (10) | 0.0% | 22.8% | 7 |
| npc:dowserx2+gravedigger+nightwatchx3 | 15 | 0.34 | 1.20 | +0.18 (2) | +0.10 (2) | – | 50.0% | 33.3% | 4 |
| npc:dowserx2+nightwatchx3 | 21 | 0.34 | 1.76 | +0.15 (2) | +0.29 (1) | −0.36 (2) | 66.7% | 41.7% | 7 |
| npc:clerk+dowserx4+psychologist+seerx2+surveyor | 28 | 0.31 | 1.36 | +0.44 (3) | +0.16 (2) | – | 60.0% | 50.0% | 4 |
| npc:dowserx4+rumormonger | 20 | 0.31 | 2.11 | +0.15 (5) | – | – | 100.0% | 60.0% | 8 |
| npc:claim+rumormonger | 69 | 0.31 | 3.78 | +0.09 (18) | +0.11 (20) | −0.18 (2) | 47.4% | 37.9% | 9 |
| npc:dowserx3+nightwatch | 29 | 0.31 | 3.22 | – | +0.06 (4) | – | 0.0% | 12.5% | 14 |
| npc:clerk+dowserx3+psychologistx2+seer | 16 | 0.31 | 1.71 | – | +0.37 (4) | – | 0.0% | 0.0% | 0 |
| npc:dowserx3+gravedigger+rumormonger+surveyor | 22 | 0.31 | 0.85 | +0.23 (4) | +0.15 (3) | – | 57.1% | 40.5% | 6 |
| npc:nightwatchx2+rumormonger+surveyor | 48 | 0.30 | 1.97 | +0.09 (2) | – | – | 100.0% | 36.7% | 14 |
| npc:dowserx2+nightwatch+seer | 18 | 0.30 | 1.47 | +0.37 (1) | +0.14 (2) | −0.49 (1) | 33.3% | 44.4% | 8 |
| npc:claimx2+nightwatchx2 | 12 | 0.30 | 1.20 | – | +0.16 (1) | – | 0.0% | 0.0% | 5 |
| npc:dowser+lamplighter+rumormonger | 17 | 0.29 | 1.16 | +0.19 (3) | – | – | 100.0% | 77.8% | 8 |
| npc:archivist+dowserx2+rumormonger+surveyor | 40 | 0.29 | 1.24 | +0.12 (1) | +0.16 (5) | −0.16 (3) | 16.7% | 38.9% | 10 |
| npc:archivist+nightwatchx3+rumormonger+seerx2 | 11 | 0.28 | 0.95 | +0.22 (1) | +0.45 (3) | – | 25.0% | 25.0% | 1 |
| npc:clerk+dowser+lamplighterx4+rumormonger | 17 | 0.28 | 1.02 | +0.33 (2) | – | −0.10 (1) | 100.0% | 33.3% | 3 |
| npc:dowserx3+rumormonger+seer+surveyor | 16 | 0.28 | 0.49 | – | – | – | – | – | 3 |
| npc:claim+clerk | 35 | 0.28 | 1.79 | +0.07 (10) | +0.06 (8) | – | 55.6% | 42.9% | 9 |
| npc:dowserx2+nightwatchx2 | 48 | 0.28 | 1.50 | – | +0.09 (2) | −0.08 (2) | 0.0% | 33.3% | 15 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, passive, The Usual Sinners | 86.8 | 176.3 | 459.3 |

Slowest seeds: 100830 (10 NPCs passive_sinners, 459 s), 100350 (10 NPCs passive_sinners, 435 s), 100347 (10 NPCs passive_sinners, 399 s), 100194 (10 NPCs passive_sinners, 393 s), 100048 (10 NPCs passive_sinners, 370 s), 100716 (10 NPCs passive_sinners, 325 s), 100288 (10 NPCs passive_sinners, 311 s), 100715 (10 NPCs passive_sinners, 309 s), 100822 (10 NPCs passive_sinners, 306 s), 100279 (10 NPCs passive_sinners, 301 s), 100469 (10 NPCs passive_sinners, 292 s), 100758 (10 NPCs passive_sinners, 282 s), 100732 (10 NPCs passive_sinners, 277 s), 100828 (10 NPCs passive_sinners, 275 s), 100467 (10 NPCs passive_sinners, 272 s), 100786 (10 NPCs passive_sinners, 271 s), 100499 (10 NPCs passive_sinners, 269 s), 100445 (10 NPCs passive_sinners, 264 s), 100474 (10 NPCs passive_sinners, 257 s), 100227 (10 NPCs passive_sinners, 253 s)

