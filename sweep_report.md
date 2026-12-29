# Balance sweep report

Records: 850 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `48c34636ef`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, passive, The Usual Sinners | 850 | 35.2% (32.0%–38.4%) | 4.86 | 1.23 | 1.38 | 2.78 | 3.3% | 0.24 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, passive, The Usual Sinners | 10.88 | 10.4% | 35.8% | 5.04 | 23.3% | 22.1% | 19.1% |

### End reasons and solvability

**10 NPCs, passive, The Usual Sinners** (n=850)

- The Demon's host was executed.: 299 (35.2%)
- Only two townsfolk remain and the Demon still walks among them.: 290 (34.1%)
- No good soul remains.: 260 (30.6%)
- Time ran out: the Demon survived 8 days.: 1 (0.1%)
- Demon evidence on the board: 85.2% of games; good win rate 37.7% of 724
- Demon evidence reachable: 100.0% of games; good win rate 35.2% of 850
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, passive, The Usual Sinners

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 430 | 43.7% | 420 | 26.4% | +17.3 (+11.0 to +23.6) **\*** |
| psychologist | 368 | 30.4% | 482 | 38.8% | -8.4 (-14.8 to -2.0) **\*** |
| medium | 407 | 31.2% | 443 | 38.8% | -7.6 (-14.0 to -1.2) **\*** |
| martyr | 263 | 30.8% | 587 | 37.1% | -6.3 (-13.2 to +0.5) |
| dowser | 468 | 37.8% | 382 | 31.9% | +5.9 (-0.5 to +12.3) |
| sexton | 300 | 37.3% | 550 | 34.0% | +3.3 (-3.4 to +10.1) |
| gravedigger | 340 | 33.2% | 510 | 36.5% | -3.2 (-9.8 to +3.3) |
| clerk | 515 | 34.0% | 335 | 37.0% | -3.0 (-9.6 to +3.6) |
| lamplighter | 410 | 33.7% | 440 | 36.6% | -2.9 (-9.3 to +3.5) |
| surveyor | 453 | 36.2% | 397 | 34.0% | +2.2 (-4.2 to +8.6) |
| archivist | 441 | 36.1% | 409 | 34.2% | +1.8 (-4.6 to +8.2) |
| veteran | 279 | 35.8% | 571 | 34.9% | +1.0 (-5.9 to +7.8) |
| warden | 282 | 34.8% | 568 | 35.4% | -0.6 (-7.4 to +6.2) |
| rumormonger | 503 | 35.0% | 347 | 35.4% | -0.5 (-7.0 to +6.1) |
| seer | 491 | 35.2% | 359 | 35.1% | +0.1 (-6.4 to +6.6) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling | 431 | 37.6% | 419 | 32.7% | +4.9 (-1.5 to +11.3) |
| poisoner | 417 | 32.9% | 433 | 37.4% | -4.6 (-11.0 to +1.9) |
| revenant | 441 | 34.9% | 409 | 35.5% | -0.5 (-7.0 to +5.9) |
| scion | 411 | 35.3% | 439 | 35.1% | +0.2 (-6.2 to +6.6) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 213 | 27.7% | 637 | 37.7% | -10.0 (-17.1 to -2.9) **\*** |
| ill_omened | 204 | 40.2% | 646 | 33.6% | +6.6 (-1.0 to +14.3) |
| unrequited | 215 | 38.6% | 635 | 34.0% | +4.6 (-2.9 to +12.1) |
| marked | 218 | 34.4% | 632 | 35.4% | -1.0 (-8.4 to +6.3) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 5 night-walkers | 262 | 42.7% | 588 | 31.8% | +10.9 (+3.9 to +18.0) **\*** |
| 4 night-walkers | 368 | 30.2% | 482 | 39.0% | -8.8 (-15.2 to -2.4) **\*** |
| 3 night-walkers | 220 | 34.5% | 630 | 35.4% | -0.9 (-8.2 to +6.5) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 515 | 4.1 | 5.2% | 22.9% | 96.5% |
| rumormonger | 503 | 4.1 | 6.6% | 21.7% | 96.4% |
| seer | 491 | 2.6 | 39.3% | 12.2% | 81.7% |
| dowser | 468 | 2.3 | 49.1% | 17.1% | 84.8% |
| surveyor | 453 | 4.1 | 6.2% | 21.9% | 96.0% |
| archivist | 441 | 3.9 | 8.6% | 25.4% | 93.4% |
| nightwatch | 430 | 2.5 | 45.3% | 9.5% | 86.0% |
| lamplighter | 410 | 2.6 | 37.3% | 10.5% | 81.2% |
| medium | 407 | 2.9 | 29.0% | 18.2% | 86.0% |
| psychologist | 368 | 2.9 | 30.4% | 12.5% | 80.2% |
| gravedigger | 340 | 2.3 | 45.6% | 13.2% | 85.0% |
| sexton | 300 | 2.9 | 30.3% | 14.3% | 74.0% |
| warden | 282 | 2.6 | 36.5% | 16.7% | 84.0% |
| veteran | 279 | 4.0 | 8.2% | 18.3% | 93.2% |
| martyr | 263 | 3.1 | 17.9% | 12.9% | 86.7% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| medium | 303 | 163 | 0.3% | 43.2% |
| nightwatch | 264 | 137 | 0.4% | 45.8% |
| psychologist | 243 | 56 | 0.8% | 48.6% |
| warden | 201 | 136 | 1.0% | 46.8% |
| archivist | 193 | 55 | 1.0% | 34.7% |
| dowser | 190 | 41 | 1.6% | 46.8% |
| seer | 188 | 37 | 2.1% | 47.3% |
| surveyor | 176 | 52 | 2.8% | 43.8% |
| rumormonger | 171 | 36 | 6.4% | 43.3% |
| clerk | 169 | 39 | 7.1% | 45.6% |
| gravedigger | 147 | 37 | 2.7% | 49.7% |
| lamplighter | 135 | 57 | 0.7% | 58.5% |
| martyr | 70 | 2 | 0.0% | 47.1% |
| veteran | 43 | 1 | 2.3% | 39.5% |
| sexton | 34 | 1 | 0.0% | 50.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| demon + nightwatch | 430 | 43.7% | 420 | 26.4% | +17.3 (+11.0 to +23.6) |
| dowser + nightwatch | 215 | 47.9% | 635 | 30.9% | +17.0 (+9.5 to +24.6) |
| archivist + nightwatch | 224 | 46.0% | 626 | 31.3% | +14.7 (+7.2 to +22.1) |
| nightwatch + revenant | 233 | 45.5% | 617 | 31.3% | +14.2 (+6.8 to +21.6) |
| nightwatch + surveyor | 244 | 44.3% | 606 | 31.5% | +12.7 (+5.5 to +20.0) |
| clerk + psychologist | 228 | 26.8% | 622 | 38.3% | -11.5 (-18.4 to -4.6) |
| nightwatch + seer | 230 | 43.5% | 620 | 32.1% | +11.4 (+4.0 to +18.8) |
| nightwatch + rumormonger | 248 | 43.1% | 602 | 31.9% | +11.3 (+4.1 to +18.5) |
| nightwatch + scion | 233 | 42.9% | 617 | 32.3% | +10.7 (+3.3 to +18.0) |
| clerk + nightwatch | 251 | 42.6% | 599 | 32.1% | +10.6 (+3.4 to +17.7) |

## Counters: evil's bluffs and Minions against the good roles dealt

Each size and player, with every Storyteller setting and build pooled. A deal played more than once counts once, as the average of its games. Pairs need 30 deals on each side. Listed: under a 1% chance of a gap this big if the pair did nothing, and for a bluff, as clearly apart from what the role does to evil's other bluffs. **\***: it holds up against the number of pairs compared (about 1 marked pair in 10 would be chance). An unmarked pair is a lead to check, not a finding. Every pair is in the summary JSON.

### 10 NPCs, passive, The Usual Sinners

850 games of 850 deals.

**Evil's public bluff against a good role dealt: the bluffer hanged**

174 pairs compared; 3 listed, where chance alone would list about 1.7 at most; 1 marked.

| Bluff | Good role | Hanged with it (deals) | Without it (deals) | Difference (95% CI) | The role's difference over other bluffs |
|---|---|---|---|---|---|
| clerk | dowser | 58.6% (99) | 27.1% (70) | +31.4 (+16.9 to +46.0) **\*** | +6.8 |
| psychologist | rumormonger | 56.5% (138) | 38.1% (105) | +18.4 (+5.9 to +31.0) | -1.0 |
| seer | veteran | 33.8% (68) | 55.0% (120) | -21.2 (-35.8 to -6.6) | -0.5 |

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
| No kill night survived since the claim | 58 | 29.3% | – |
| One kill night survived | 574 | 36.8% | 36% |
| Two or more | 399 | 43.9% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 1713 | 761 | 44.4% | 65% |
| Mid claim (worth 3) | 951 | 401 | 42.2% | 41% |
| Low claim (worth 2) | 1437 | 524 | 36.5% | – |
| Claim worth nothing now (spent, Martyr, ...) | 6068 | 904 | 14.9% | – |
| The Warden | 323 | 147 | 45.5% | 22% |
| Never claimed | 5007 | 672 | 13.4% | 8% |

- Strong good claimants hanged: 181 of 1168 (15.5%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 1.23 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 368, Minion 381, both 0, neither 298 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.51 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.39 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 131.
- Readings about others doubted: 0.73 a game.
- Confronting a secret: 2.34 a game (1324 honest answers, 664 evil denials, 0 admissions of the Mark). Lies: 21.76 a game, of which confrontation denials 0.78 a game.
- Evil alibi lies: 0.09 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 344 of 524 (65.6%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 3634 kill choices (74 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 287 of 3560 (8.1%), and to spare its Demon frame in 701 of 3560 (19.7%).
- Evil reworking a made-up reading: 103 of 5788 (1.8%) of the checked readings (5797 made up, 9 never checked). Of the rest: kept 5332, slipped through unnoticed 205, held back 131, told true instead 17. Lies that did little against the frame but were kept to shield a teammate: 37.
- "I lost the thread": no presented cases heard in this cell.
- Spare the Delusional (smarter evil 3.1): evil took 63 kill candidates to be Delusional, 34 of 63 (54.0%) of them rightly; it saw through 34 of 539 (6.3%) of the real Delusional's candidacies. The spare changed the pick 17 times; 29 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 89 claimants poisoned (77 after a wrong poisoned reading, 12 after only true clears), declined 105, broke off 7. Kept poisoned 141 nights; of the 123 readings shared from them, 105 of 123 (85.4%) misled. Killed all the same while kept: 9.
- A failed kill's penalty lifted once its protector was gone: 30 candidacies; the Demon went back for them 18 times.
- Reading an unclaimed walker (smarter evil 3.5): 151 kill candidacies carried the walker bonus. Really a walking gift: 106 of 151 (70.2%); the Unrequited: 11; anything else: 34. The bonus changed the pick 69 times; 91 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 147 opportunities in 850 games (0.17 a game, 0.06 per evil soul); evil took 56 of 147 (38.1%). Told by gossip 25 times, at the meeting 52. Listeners noticed the swap 1 times (and an honest relay clashed 0 times).
- Contesting a relayed dead reading (Michael, Dec 21) in 850 games: evil answered a true relay 3 times (the town sided with the teller 8, the answer 7, neither 1). Evil had 1 chances to answer a true relay and took 1.
- Backing the Demon's walking claim (Michael, Dec 22) in 850 games: the Demon told the town a walking story in 122; a Minion had 92 nights it could back one and backed 31, telling the town of 16. Good souls caught it lying 1 times. In games with a backing the Demon was hanged in 3 and the backer in 6.
- A faked quiet night (Michael, Dec 22) in 850 games: evil held a Warden or Veteran bluff in 246, had 116 nights it could fake, and faked 54 (Warden 47, Veteran 7; 31 the Demon's own bluff). The bluffer claimed the gift in 53, was hanged within two days in 8, and evil won 47. The good's mean suspicion of the bluffer went 0.15 -> 0.11 from the fake to the end, and their trust 0.51 -> 0.11.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.166, good 0.116, evil/good 1.42× (target about 1.5×, #1106). Of all accusations: evil 1828 of 6385 (28.6%), good 2220 of 10145 (21.9%). Evil borrowed the town's reason: 1890; held its tongue: 2657.
- The Revenant as evil's frame (#1107): dealt in 441 game(s); evil switched to it in 440 of 441 (99.8%); hanged in 229, with its curse ready in 214; evil won 287 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 944 of 39066 (2.4%) of good votes (6110 carried the preference); in 429 of 850 (50.5%) games.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 611 | 2798 | 4.58 |
| damning | 84 | 325 | 3.87 |
| moderate | 1406 | 5232 | 3.72 |
| weak | 2447 | 6041 | 2.47 |
| contradicts | 292 | 604 | 2.07 |
| none | 4407 | 9016 | 2.05 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| nightwatch | 1226 | 10.3% | – |
| seer | 774 | 16.1% | 50.0% |
| dowser | 713 | 33.8% | 27.7% |
| lamplighter | 607 | 28.8% | 14.6% |
| gravedigger | 206 | 57.3% | – |
| archivist | 198 | 0.0% | – |
| surveyor | 179 | 21.2% | 50.0% |
| clerk | 170 | 2.9% | – |

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, passive, The Usual Sinners (n=850 games, 34309 good votes)

- Yes: 14588 (42.5%). Close: 3175 (9.3%). Pivotal: 5787 (16.9%); close and pivotal: 566 (1.6%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 14526 | 3265 |
| shared_execution_priority | 2520 | 368 |
| town_pressure | 1575 | 347 |
| prefers_block | 944 | 222 |
| player_votes_no | 743 | 188 |
| self_nomination | 550 | 12 |
| revenant_curse | 152 | 15 |
| gravedigger_wants_hanging | 129 | 10 |
| ill_omened_cost | 56 | 17 |
| trusts_nominee | 35 | 15 |
| resentment | 15 | 0 |
| distrusts_nominator | 9 | 1 |

## The belief model at the vote, and the killer's traces

For each good voter's ballot, the voter's chance that the nominee is evil as the judge weighs it and as the voter acts on it (after the acting squash, the badge lift and the player's words), from the refresh the vote read (tools/sweep_taps.gd). Killer traces: each searched kill scene's place-trace left by the killer, and whether the town could see that the killer fits it (their work, or a haunt the player had learned by the end; a passing walker's trace is left out).

### 10 NPCs, passive, The Usual Sinners (n=850 games, 33426 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.034, mean size 0.047. On opposite sides of even odds: 2002 (6.0%), the acting value the higher in 117.
- On evil nominees (18265 ballots): judge 0.688, acting 0.642.
- On good nominees (15161 ballots): judge 0.448, acting 0.428.

## Where rapport, credibility and NPC trust come from

Every change to the three values, by the event that made it (sim/value_tally.gd). Share of movement is the source's absolute change over the value's total; a source at 40% or more is flagged dominant, under 1% near zero. Bot and passive cells are separate: a passive player does almost nothing, so its rapport and credibility rows show the town's own drift, not "no effect". Credibility moves only at dawn, toward the track record's target; "track record: <kind>" is each kind of claim's exact share of that move, beside the pull toward the middle, the declaration offset and the clamp.

### 10 NPCs, passive, The Usual Sinners (n=850 games)

**Rapport (NPCs' trust in the player):** per game, net +0.435, total movement 0.435.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| the Demonologist voted to spare me | 100.0% | 10.88 | +0.0400 | +0.4352 | dominant |

**Credibility (the player's track record):** no changes recorded.

**NPCs' trust in each other:** per game, net -3.533, total movement 11.460.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| voted to hang me | 20.2% | 24.12 | -0.0958 | -2.3104 |  |
| nominated me | 19.0% | 9.77 | -0.2225 | -2.1730 |  |
| agreement | 16.8% | 96.17 | +0.0200 | +1.9225 |  |
| accused me | 13.5% | 15.93 | -0.0968 | -1.5416 |  |
| voted to spare me | 9.3% | 35.53 | +0.0300 | +1.0649 |  |
| accused me (sighting) | 5.7% | 2.00 | -0.3261 | -0.6517 |  |
| private share (gossip bond) | 3.2% | 18.50 | +0.0180 | +0.3329 |  |
| accused me (reading) | 2.7% | 1.16 | -0.2631 | -0.3061 |  |
| reading confirmed (known) | 2.3% | 1.76 | +0.1471 | +0.2595 |  |
| reading about others clashed with mine | 1.7% | 0.72 | -0.2653 | -0.1904 |  |
| hid an unrequited love | 1.5% | 0.69 | -0.2500 | -0.1730 |  |
| reading confirmed (small) | 1.3% | 3.83 | +0.0400 | +0.1531 |  |
| reading confirmed (moderate) | 1.1% | 1.53 | +0.0796 | +0.1215 |  |
| caught lying about another | 0.9% | 0.24 | -0.4317 | -0.1051 | near zero |
| confided in (listener) | 0.5% | 0.65 | +0.0799 | +0.0519 | near zero |
| grief: nominated a friend | 0.2% | 0.25 | -0.1068 | -0.0263 | near zero |
| confided in (teller) | 0.2% | 0.65 | +0.0400 | +0.0259 | near zero |
| warden save (warden) | 0.1% | 0.08 | +0.0954 | +0.0079 | near zero |
| warden save (saved) | 0.0% | 0.06 | +0.0848 | +0.0052 | near zero |
| passed on a dead soul's reading that clashed with what they told me | 0.0% | 0.00 | -0.5320 | -0.0006 | near zero |

## Marked watch

- Games with Marked dealt: 218; with an evil Marked claim: 64.
- (a) The real holder was never hanged: 55 of 64 games with an evil Marked claim; 176 of 218 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 2 | -0.160 | 0 | 2 | 2 |
| Minion | 3 | -0.020 | 0 | 3 | 3 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (850 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 24231 | 0.49 | 4.59 | +0.50 (4055) | +0.40 (4584) | −0.40 (2933) | 46.9% | 35.9% | 3761 |
| gravedigger | 10273 | 0.29 | 4.52 | +0.17 (853) | +0.15 (1143) | −0.20 (1010) | 42.7% | 42.7% | 4525 |
| archivist | 78069 | 0.28 | 7.82 | +0.63 (4330) | +0.54 (7369) | −0.18 (16365) | 37.0% | 36.9% | 18703 |
| veteran | 5767 | 0.27 | 2.22 | +0.41 (675) | +0.38 (321) | −0.22 (790) | 67.8% | 48.5% | 2054 |
| rumormonger | 84978 | 0.25 | 5.40 | +0.14 (17892) | +0.13 (25550) | −0.37 (4218) | 41.2% | 38.2% | 19154 |
| martyr | 3242 | 0.23 | 2.13 | – | – | −0.15 (648) | – | – | 1189 |
| surveyor | 65577 | 0.23 | 5.52 | +0.23 (8680) | +0.21 (13245) | −0.20 (8628) | 39.6% | 37.2% | 15197 |
| warden | 32 | 0.20 | 1.03 | +0.10 (11) | +0.10 (14) | – | 44.0% | 36.1% | 1 |
| secret_claim | 30000 | 0.20 | 5.96 | +0.09 (2) | – | −0.11 (6309) | 100.0% | 75.0% | 10088 |
| alibi | 428 | 0.19 | 0.99 | +0.09 (33) | +0.09 (47) | −0.19 (95) | 41.2% | 35.9% | 18 |
| claim | 11537 | 0.18 | 5.61 | – | – | −0.17 (593) | – | – | 1306 |
| psychologist | 8418 | 0.16 | 4.52 | +0.37 (236) | +0.34 (528) | −0.12 (1119) | 30.9% | 38.1% | 2797 |
| sighting | 962 | 0.15 | 2.81 | +0.24 (49) | +0.16 (68) | −0.11 (152) | 41.9% | 34.6% | 30 |
| nightwatch | 991 | 0.14 | 1.66 | +0.21 (73) | +0.20 (146) | −0.11 (205) | 33.3% | 33.3% | 15 |
| clerk | 45895 | 0.12 | 5.59 | +0.07 (7665) | +0.07 (11857) | −0.20 (2840) | 39.3% | 35.3% | 7933 |
| seer | 10451 | 0.11 | 3.15 | +0.12 (1114) | +0.12 (2216) | −0.09 (1558) | 33.5% | 35.6% | 1343 |
| sexton | 77 | 0.06 | 0.08 | – | – | – | – | – | 0 |
| lamplighter | 29 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 16075 | 0.49 | 4.26 | +0.51 (2565) | +0.41 (3186) | −0.41 (1961) | 44.6% | 34.9% | 2396 |
| gravedigger | 6970 | 0.30 | 4.52 | +0.18 (601) | +0.16 (757) | −0.20 (595) | 44.3% | 44.2% | 3228 |
| veteran | 3168 | 0.28 | 2.22 | +0.44 (339) | +0.40 (158) | −0.22 (421) | 68.2% | 51.8% | 1317 |
| archivist | 32511 | 0.27 | 7.82 | +0.61 (1630) | +0.52 (2740) | −0.18 (6356) | 37.3% | 38.0% | 9815 |
| rumormonger | 33496 | 0.25 | 5.30 | +0.14 (6352) | +0.13 (8608) | −0.35 (1648) | 42.5% | 39.7% | 9938 |
| surveyor | 26657 | 0.23 | 5.22 | +0.23 (3263) | +0.21 (4895) | −0.21 (3248) | 40.0% | 38.2% | 7942 |
| martyr | 1641 | 0.22 | 2.13 | – | – | −0.14 (288) | – | – | 704 |
| warden | 32 | 0.20 | 1.03 | +0.10 (11) | +0.10 (14) | – | 44.0% | 36.1% | 1 |
| secret_claim | 13895 | 0.20 | 5.70 | +0.09 (2) | – | −0.12 (2650) | 100.0% | 75.0% | 5742 |
| alibi | 415 | 0.19 | 0.99 | +0.09 (33) | +0.09 (47) | −0.19 (90) | 41.2% | 35.9% | 18 |
| claim | 5092 | 0.18 | 5.38 | – | – | −0.15 (335) | – | – | 917 |
| psychologist | 5060 | 0.16 | 4.52 | +0.37 (155) | +0.32 (299) | −0.12 (600) | 34.1% | 38.5% | 1869 |
| sighting | 927 | 0.15 | 2.81 | +0.24 (49) | +0.16 (65) | −0.11 (146) | 43.0% | 34.5% | 30 |
| nightwatch | 965 | 0.14 | 1.66 | +0.21 (73) | +0.20 (143) | −0.11 (196) | 33.8% | 33.2% | 15 |
| clerk | 16856 | 0.12 | 4.88 | +0.07 (2498) | +0.07 (3983) | −0.20 (1006) | 38.5% | 35.2% | 3662 |
| seer | 7520 | 0.11 | 3.15 | +0.12 (747) | +0.12 (1670) | −0.08 (1172) | 30.9% | 34.5% | 874 |
| sexton | 40 | 0.06 | 0.08 | – | – | – | – | – | 0 |
| lamplighter | 29 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 47.1% / 42.7% (11717) | – | 25.7% / 28.7% (3243) | – | 25.7% of 3557 | 36.4% of 2018 | 1700 (−0.66) / 399 (+0.38) | 592 (−0.26) / 332 (+1.42) |
| archivist | 53.2% / 42.6% (2983) | 1.4% / 38.9% (139) | 3.4% / 26.7% (1248) | – | 37.8% of 11176 | 35.6% of 5154 | 702 (−0.15) / 180 (+0.40) | 254 (−0.09) / 242 (+0.35) |
| surveyor | 49.2% / 42.3% (5457) | 21.8% / 38.6% (174) | 21.4% / 29.3% (2527) | – | 34.5% of 5974 | 37.5% of 2668 | 984 (−0.06) / 31 (+0.25) | 450 (−0.07) / 33 (+0.63) |
| clerk | 46.8% / 38.6% (4286) | 35.4% / 40.0% (370) | 19.8% / 26.5% (1825) | – | 13.7% of 2397 | 48.4% of 1168 | 1700 (−0.06) / 257 (+0.21) | 719 (−0.07) / 162 (+0.54) |
| dowser | 49.8% / 37.4% (4406) | 41.8% / 36.2% (182) | 25.4% / 25.0% (1163) | – | 26.1% of 5413 | 25.8% of 1576 | 322 (−0.12) / 53 (+0.62) | 114 (−0.15) / 33 (+1.37) |
| secret_claim | – | – | 100.0% / 75.0% (2) | – | 47.4% of 2177 | 37.4% of 4327 | 0 / 602 (+0.56) | 0 / 1045 (+0.94) |
| seer | 40.7% / 37.8% (1682) | 28.8% / 35.9% (118) | 4.5% / 25.3% (617) | – | 34.2% of 2963 | 32.3% of 291 | 474 (−0.15) / 136 (+0.24) | 50 (−0.15) / 127 (+0.12) |
| gravedigger | 54.8% / 54.9% (690) | 32.7% / 32.7% (49) | 33.4% / 33.2% (619) | – | 34.9% of 1093 | 33.7% of 632 | 298 (−0.11) / 18 (+1.25) | 267 (−0.09) / 69 (+2.07) |
| claim | – | – | – | – | 56.6% of 316 | 35.9% of 407 | 28 (−0.06) / 2285 (+0.15) | 71 (−0.07) / 1037 (+0.31) |
| psychologist | 56.1% / 51.8% (228) | 0.0% / 42.2% (6) | 12.3% / 24.7% (220) | – | 43.6% of 897 | 33.0% of 557 | 501 (−0.10) / 17 (+0.22) | 631 (−0.10) / 62 (+0.34) |
| veteran | 69.5% / 51.9% (482) | – | 26.7% / 47.8% (15) | – | 37.2% of 1099 | 54.5% of 22 | 22 (−0.12) / 197 (+0.33) | 6 (−0.07) / 8 (+0.33) |
| martyr | – | – | – | – | 37.0% of 595 | 43.9% of 155 | 22 (−0.07) / 127 (+0.61) | 1 (−0.08) / 37 (+0.55) |
| nightwatch | 35.8% / 34.8% (176) | 0.0% / 34.7% (3) | 27.0% / 25.3% (37) | – | 36.6% of 476 | 14.9% of 148 | 42 (−0.15) / 14 (+0.40) | 35 (−0.19) / 12 (+0.06) |
| sighting | 46.9% / 36.0% (96) | 100.0% / 33.3% (1) | 17.6% / 26.1% (17) | – | 25.4% of 421 | 23.3% of 116 | 5 (−1.09) / 130 (+0.19) | 5 (−0.35) / 64 (+0.23) |
| alibi | 41.2% / 35.9% (80) | – | – | – | 28.8% of 309 | – | 0 / 0 | – |
| sexton | – | – | – | – | – | – | 38 (−0.06) / 0 | 2 (−0.05) / 0 |
| warden | 44.0% / 36.1% (25) | – | – | – | 0.0% of 4 | – | 1 (−0.21) / 1 (+0.16) | – |
| lamplighter | – | – | – | – | – | – | 22 (−0.06) / 0 | 5 (−0.06) / 0 |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| core:alibix4+archivist+dowserx2+gravedigger+lamplighterx4+nightwatch+own_face+rumormonger+seerx2+sightingx20+surveyor | 18 | 4.25 | 13.99 | – | +1.49 (1) | – | 0.0% | 0.0% | 1 |
| item:alibix5+lamplighterx5+nightwatchx3+own_face+sightingx2 | 16 | 3.07 | 7.10 | – | – | −5.44 (2) | – | – | 3 |
| item:alibix3+lamplighterx4+nightwatch+own_face+sightingx19 | 17 | 2.94 | 5.17 | – | – | – | – | – | 1 |
| item:alibix3+lamplighter+nightwatchx3+own_facex2+sightingx4 | 18 | 2.60 | 7.99 | – | – | – | – | – | 6 |
| item:alibix3+lamplighterx3+nightwatchx3+sighting+warden | 18 | 2.50 | 4.83 | – | – | – | – | – | 2 |
| item:alibix3+nightwatchx3+own_face+sightingx11 | 35 | 2.39 | 5.41 | – | +1.12 (1) | −1.56 (2) | 0.0% | 50.0% | 7 |
| item:alibix3+lamplighterx2+nightwatchx2+own_face+sightingx4+warden | 18 | 2.36 | 4.72 | – | – | – | – | – | 4 |
| item:alibix5+nightwatchx3+own_face+sightingx8 | 24 | 2.33 | 5.23 | – | – | −2.48 (2) | – | – | 1 |
| item:alibix10+nightwatchx4+sightingx9 | 18 | 2.27 | 4.41 | – | – | – | – | – | 0 |
| item:dowserx7 | 27 | 2.22 | 5.21 | – | +0.98 (2) | −3.57 (3) | 0.0% | 33.3% | 15 |
| item:alibix4+nightwatchx4+own_facex2+sightingx7 | 27 | 2.20 | 4.69 | – | – | −3.27 (1) | – | – | 8 |
| item:alibix5+lamplighterx2+nightwatchx4+sightingx3 | 18 | 2.16 | 4.74 | – | – | – | – | – | 4 |
| item:alibix5+nightwatchx5+own_facex2+sightingx7 | 18 | 2.15 | 3.99 | – | – | – | – | – | 6 |
| item:alibix3+lamplighterx4+nightwatchx3+own_face+sightingx2 | 18 | 2.11 | 6.04 | – | – | −2.74 (2) | – | – | 2 |
| item:alibix5+lamplighterx3+nightwatchx3+sightingx6 | 18 | 2.11 | 4.92 | – | – | −3.45 (1) | – | – | 3 |
| item:alibix7+nightwatchx3+sightingx12 | 18 | 2.07 | 4.46 | – | – | – | – | – | 2 |
| item:alibix6+lamplighterx3+nightwatchx3+sightingx4 | 17 | 2.06 | 5.21 | – | – | −0.09 (1) | – | – | 1 |
| item:alibix2+lamplighterx3+nightwatchx3+sighting+warden | 18 | 2.01 | 4.93 | – | – | – | – | – | 3 |
| item:alibix3+lamplighterx2+nightwatchx3+own_facex2+sightingx6 | 18 | 2.01 | 4.97 | – | – | – | – | – | 3 |
| item:alibix5+lamplighterx3+nightwatchx3+sightingx2 | 27 | 2.01 | 4.66 | – | – | −2.27 (2) | – | – | 6 |
| item:alibix6+nightwatchx4+own_face+sightingx8 | 17 | 1.99 | 4.77 | – | – | – | – | – | 3 |
| item:alibix4+lamplighterx3+nightwatchx4+sightingx4+warden | 16 | 1.99 | 3.88 | – | – | – | – | – | 3 |
| item:alibix6+lamplighter+nightwatchx3+own_face+sightingx6 | 18 | 1.98 | 3.53 | – | – | −1.88 (4) | – | – | 0 |
| core:alibi+clerk+dowserx2+gravediggerx2+nightwatchx3+own_face+psychologistx4+rumormonger+secret_claimx2+sightingx14+surveyor+warden | 18 | 1.97 | 4.77 | – | – | −3.41 (2) | – | – | 0 |
| item:alibix2+lamplighterx4+nightwatchx3+own_face+sightingx6 | 15 | 1.97 | 4.43 | – | – | −2.08 (1) | – | – | 5 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:archivist+dowserx2+gravedigger+martyr+rumormonger+surveyor | 17 | 0.58 | 3.73 | – | – | −1.75 (3) | – | – | 6 |
| npc:archivist+dowser+rumormonger+secret_claim | 19 | 0.52 | 1.52 | +0.17 (1) | – | – | 100.0% | 25.0% | 1 |
| npc:claim+seer+sighting | 23 | 0.45 | 2.35 | – | – | – | – | – | 2 |
| npc:nightwatchx2+rumormonger+surveyor | 27 | 0.39 | 1.97 | +0.09 (2) | – | – | 100.0% | 36.7% | 7 |
| npc:archivist+clerk+dowser+rumormonger+secret_claim | 18 | 0.38 | 1.72 | +0.06 (1) | – | – | 100.0% | 33.3% | 2 |
| npc:archivist+claim+dowser+surveyor | 10 | 0.34 | 2.72 | +0.08 (1) | +0.09 (1) | −0.05 (1) | 50.0% | 40.0% | 2 |
| npc:clerk+dowser+lamplighterx4+rumormonger | 16 | 0.34 | 1.31 | +0.40 (1) | – | −0.10 (1) | 100.0% | 33.3% | 4 |
| npc:dowserx4+nightwatchx2 | 15 | 0.34 | 1.72 | +0.42 (1) | +0.16 (1) | −0.29 (1) | 50.0% | 50.0% | 7 |
| npc:dowser+gravedigger+nightwatchx3 | 25 | 0.34 | 1.36 | +0.28 (5) | +0.25 (1) | – | 83.3% | 50.0% | 10 |
| npc:archivist+clerk+dowserx2+psychologistx2+rumormonger+seerx4+surveyor | 29 | 0.33 | 1.28 | +0.75 (6) | – | – | 100.0% | 75.0% | 2 |
| npc:claim+rumormonger | 64 | 0.32 | 3.78 | +0.10 (17) | +0.12 (18) | −0.18 (2) | 48.6% | 37.6% | 9 |
| npc:dowserx3+gravedigger+nightwatchx4 | 17 | 0.31 | 1.12 | – | – | – | – | – | 10 |
| npc:claim+dowser+surveyor | 14 | 0.29 | 1.21 | – | +0.14 (1) | −0.15 (3) | 0.0% | 28.6% | 2 |
| npc:dowser+gravedigger+seer+surveyor | 16 | 0.29 | 1.32 | +0.13 (1) | +0.15 (1) | −0.05 (1) | 50.0% | 29.2% | 3 |
| npc:dowserx2+nightwatchx3+surveyor | 37 | 0.29 | 1.22 | +0.13 (2) | +0.06 (1) | −0.14 (1) | 66.7% | 50.0% | 20 |
| npc:archivist+clerk+dowserx2+nightwatch+psychologist+surveyor | 20 | 0.28 | 1.58 | +0.45 (6) | – | – | 100.0% | 75.0% | 1 |
| npc:archivist+dowser+nightwatch+seer | 30 | 0.28 | 1.57 | +0.17 (1) | +0.44 (5) | −0.18 (3) | 16.7% | 41.7% | 6 |
| npc:claim+clerk | 30 | 0.27 | 1.60 | +0.07 (9) | +0.06 (8) | – | 52.9% | 42.9% | 6 |
| npc:archivist+dowserx3+gravedigger+rumormonger | 17 | 0.27 | 1.30 | – | – | −0.38 (3) | – | – | 5 |
| npc:dowserx2+psychologistx3+seer | 19 | 0.26 | 0.63 | +0.16 (1) | +0.42 (1) | −0.14 (4) | 50.0% | 66.7% | 4 |
| npc:nightwatchx2+seer | 66 | 0.26 | 2.08 | +0.21 (3) | +0.08 (3) | −0.14 (4) | 50.0% | 30.6% | 12 |
| npc:archivist+dowser+psychologist+rumormongerx2+seerx2 | 12 | 0.26 | 0.87 | +0.25 (2) | +0.14 (1) | – | 66.7% | 38.9% | 3 |
| npc:archivist+dowserx2+rumormonger+surveyor | 94 | 0.25 | 1.26 | +0.36 (8) | +0.15 (4) | −0.14 (3) | 66.7% | 41.5% | 23 |
| npc:seerx4 | 36 | 0.25 | 0.83 | +0.07 (2) | +0.07 (4) | – | 33.3% | 25.0% | 8 |
| npc:archivist+clerk+dowserx3+psychologist+seer+surveyor | 32 | 0.25 | 0.91 | – | +0.49 (3) | – | 0.0% | 0.0% | 5 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, passive, The Usual Sinners | 138.5 | 281.0 | 890.0 |

Slowest seeds: 100194 (10 NPCs passive_sinners, 890 s), 100739 (10 NPCs passive_sinners, 862 s), 100732 (10 NPCs passive_sinners, 764 s), 100272 (10 NPCs passive_sinners, 752 s), 100271 (10 NPCs passive_sinners, 749 s), 100830 (10 NPCs passive_sinners, 738 s), 100142 (10 NPCs passive_sinners, 667 s), 100288 (10 NPCs passive_sinners, 627 s), 100115 (10 NPCs passive_sinners, 597 s), 100279 (10 NPCs passive_sinners, 593 s), 100779 (10 NPCs passive_sinners, 584 s), 100786 (10 NPCs passive_sinners, 584 s), 100724 (10 NPCs passive_sinners, 580 s), 100080 (10 NPCs passive_sinners, 564 s), 100112 (10 NPCs passive_sinners, 544 s), 100716 (10 NPCs passive_sinners, 531 s), 100210 (10 NPCs passive_sinners, 519 s), 100227 (10 NPCs passive_sinners, 516 s), 100347 (10 NPCs passive_sinners, 506 s), 100821 (10 NPCs passive_sinners, 500 s)

