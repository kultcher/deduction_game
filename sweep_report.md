# Balance sweep report

Records: 850 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `202333c9d0`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, passive, The Usual Sinners | 850 | 44.0% (40.7%–47.4%) | 4.70 | 1.05 | 1.50 | 2.65 | 4.7% | 0.20 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, passive, The Usual Sinners | 10.37 | 9.9% | 36.4% | 4.74 | 21.1% | 19.7% | 17.0% |

### End reasons and solvability

**10 NPCs, passive, The Usual Sinners** (n=850)

- The Demon's host was executed.: 374 (44.0%)
- Only two townsfolk remain and the Demon still walks among them.: 262 (30.8%)
- No good soul remains.: 214 (25.2%)
- Demon evidence on the board: 85.4% of games; good win rate 45.7% of 726
- Demon evidence reachable: 99.6% of games; good win rate 43.8% of 847
- Neither: 0.4% of games; good win rate 100.0% of 3
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, passive, The Usual Sinners

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 435 | 55.6% | 415 | 31.8% | +23.8 (+17.4 to +30.3) **\*** |
| seer | 472 | 40.3% | 378 | 48.7% | -8.4 (-15.1 to -1.7) **\*** |
| lamplighter | 399 | 39.6% | 451 | 47.9% | -8.3 (-14.9 to -1.6) **\*** |
| dowser | 453 | 47.7% | 397 | 39.8% | +7.9 (+1.2 to +14.5) **\*** |
| surveyor | 457 | 47.3% | 393 | 40.2% | +7.1 (+0.4 to +13.7) **\*** |
| archivist | 449 | 40.8% | 401 | 47.6% | -6.9 (-13.5 to -0.2) **\*** |
| medium | 433 | 40.9% | 417 | 47.2% | -6.4 (-13.0 to +0.3) |
| veteran | 281 | 48.0% | 569 | 42.0% | +6.0 (-1.1 to +13.2) |
| psychologist | 371 | 41.2% | 479 | 46.1% | -4.9 (-11.6 to +1.8) |
| rumormonger | 476 | 42.6% | 374 | 45.7% | -3.1 (-9.8 to +3.7) |
| clerk | 515 | 42.9% | 335 | 45.7% | -2.8 (-9.6 to +4.1) |
| gravedigger | 331 | 42.6% | 519 | 44.9% | -2.3 (-9.1 to +4.5) |
| martyr | 308 | 42.9% | 542 | 44.6% | -1.8 (-8.7 to +5.1) |
| warden | 273 | 44.3% | 577 | 43.8% | +0.5 (-6.7 to +7.6) |
| sexton | 297 | 43.8% | 553 | 44.1% | -0.4 (-7.3 to +6.6) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling | 417 | 48.2% | 433 | 40.0% | +8.2 (+1.6 to +14.9) **\*** |
| poisoner | 442 | 41.2% | 408 | 47.1% | -5.9 (-12.6 to +0.8) |
| scion | 422 | 41.2% | 428 | 46.7% | -5.5 (-12.2 to +1.2) |
| revenant | 419 | 45.6% | 431 | 42.5% | +3.1 (-3.5 to +9.8) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| ill_omened | 207 | 47.8% | 643 | 42.8% | +5.1 (-2.7 to +12.9) |
| unrequited | 210 | 40.5% | 640 | 45.2% | -4.7 (-12.4 to +3.0) |
| delusional | 203 | 42.4% | 647 | 44.5% | -2.1 (-10.0 to +5.7) |
| marked | 230 | 45.2% | 620 | 43.5% | +1.7 (-5.9 to +9.2) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 5 night-walkers | 278 | 47.5% | 572 | 42.3% | +5.2 (-2.0 to +12.3) |
| 3 night-walkers | 219 | 40.2% | 631 | 45.3% | -5.1 (-12.7 to +2.4) |
| 4 night-walkers | 353 | 43.6% | 497 | 44.3% | -0.6 (-7.4 to +6.1) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 515 | 3.9 | 8.2% | 19.4% | 94.0% |
| rumormonger | 476 | 3.9 | 5.9% | 18.7% | 96.4% |
| seer | 472 | 2.7 | 37.3% | 12.3% | 83.7% |
| surveyor | 457 | 3.9 | 5.9% | 17.1% | 95.6% |
| dowser | 453 | 2.3 | 46.8% | 13.2% | 81.5% |
| archivist | 449 | 3.8 | 8.0% | 20.3% | 95.1% |
| nightwatch | 435 | 2.4 | 46.0% | 8.0% | 87.6% |
| medium | 433 | 2.8 | 30.5% | 13.9% | 82.2% |
| lamplighter | 399 | 2.7 | 33.6% | 11.3% | 83.2% |
| psychologist | 371 | 2.9 | 28.6% | 12.1% | 81.7% |
| gravedigger | 331 | 2.3 | 46.8% | 12.4% | 84.6% |
| martyr | 308 | 3.0 | 18.2% | 10.4% | 80.8% |
| sexton | 297 | 2.8 | 32.3% | 15.8% | 74.7% |
| veteran | 281 | 3.9 | 11.4% | 13.5% | 95.0% |
| warden | 273 | 2.7 | 37.0% | 10.3% | 84.2% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| medium | 257 | 146 | 0.8% | 51.8% |
| gravedigger | 248 | 58 | 0.0% | 48.8% |
| nightwatch | 235 | 130 | 0.4% | 49.4% |
| psychologist | 207 | 60 | 0.0% | 48.8% |
| lamplighter | 192 | 93 | 1.0% | 70.3% |
| surveyor | 188 | 47 | 3.2% | 43.6% |
| dowser | 182 | 43 | 0.5% | 45.1% |
| archivist | 176 | 43 | 4.5% | 48.9% |
| rumormonger | 166 | 45 | 3.0% | 56.0% |
| seer | 155 | 41 | 0.0% | 47.1% |
| clerk | 143 | 34 | 8.4% | 48.3% |
| warden | 127 | 82 | 0.0% | 44.9% |
| martyr | 102 | 10 | 1.0% | 40.2% |
| sexton | 66 | 9 | 4.5% | 63.6% |
| veteran | 62 | 7 | 0.0% | 43.5% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| demon + nightwatch | 435 | 55.6% | 415 | 31.8% | +23.8 (+17.4 to +30.3) |
| nightwatch + revenant | 225 | 60.4% | 625 | 38.1% | +22.4 (+14.9 to +29.8) |
| dowser + nightwatch | 210 | 60.5% | 640 | 38.6% | +21.9 (+14.3 to +29.5) |
| nightwatch + surveyor | 230 | 59.1% | 620 | 38.4% | +20.7 (+13.3 to +28.2) |
| nightwatch + rumormonger | 243 | 55.1% | 607 | 39.5% | +15.6 (+8.2 to +23.0) |
| clerk + nightwatch | 260 | 54.6% | 590 | 39.3% | +15.3 (+8.1 to +22.5) |
| dowser + surveyor | 231 | 54.5% | 619 | 40.1% | +14.5 (+7.0 to +22.0) |
| medium + seer | 231 | 34.2% | 619 | 47.7% | -13.5 (-20.7 to -6.2) |
| nightwatch + seer | 233 | 53.6% | 617 | 40.4% | +13.3 (+5.8 to +20.8) |
| nightwatch + poisoner | 219 | 53.4% | 631 | 40.7% | +12.7 (+5.1 to +20.3) |
| archivist + medium | 236 | 35.2% | 614 | 47.4% | -12.2 (-19.5 to -5.0) |
| archivist + seer | 241 | 35.3% | 609 | 47.5% | -12.2 (-19.4 to -5.0) |
| changeling + dowser | 233 | 52.8% | 617 | 40.7% | +12.1 (+4.6 to +19.6) |
| lamplighter + seer | 224 | 35.3% | 626 | 47.1% | -11.9 (-19.2 to -4.5) |
| poisoner + seer | 256 | 35.9% | 594 | 47.5% | -11.5 (-18.7 to -4.4) |
| archivist + nightwatch | 224 | 52.2% | 626 | 41.1% | +11.2 (+3.6 to +18.8) |
| poisoner + psychologist | 207 | 35.7% | 643 | 46.7% | -10.9 (-18.5 to -3.3) |

## Counters: evil's bluffs and Minions against the good roles dealt

Each size and player, with every Storyteller setting and build pooled. A deal played more than once counts once, as the average of its games. Pairs need 30 deals on each side. Listed: under a 1% chance of a gap this big if the pair did nothing, and for a bluff, as clearly apart from what the role does to evil's other bluffs. **\***: it holds up against the number of pairs compared (about 1 marked pair in 10 would be chance). An unmarked pair is a lead to check, not a finding. Every pair is in the summary JSON.

### 10 NPCs, passive, The Usual Sinners

850 games of 850 deals.

**Evil's public bluff against a good role dealt: the bluffer hanged**

187 pairs compared; 2 listed, where chance alone would list about 1.9 at most; 1 marked.

| Bluff | Good role | Hanged with it (deals) | Without it (deals) | Difference (95% CI) | The role's difference over other bluffs |
|---|---|---|---|---|---|
| rumormonger | martyr | 73.2% (56) | 47.3% (110) | +25.9 (+10.4 to +41.5) **\*** | -2.1 |
| rumormonger | archivist | 63.6% (107) | 42.4% (59) | +21.2 (+5.6 to +36.7) | -0.9 |

**Evil's public bluff against a good role dealt: good won**

187 pairs compared; 0 listed, where chance alone would list about 1.9 at most; 0 marked.

**Minion against a good role dealt: good won**

60 pairs compared; 1 listed, where chance alone would list about 0.6 at most; 0 marked.

| Minion | Good role | Both dealt (deals) | Expected from each apart | Difference (95% CI) | Role alone (deals) | Minion alone (deals) |
|---|---|---|---|---|---|---|
| poisoner | medium | 42.9% (203) | 21.6% | +21.3 (+7.9 to +34.6) | 39.1% (230) | 39.7% (239) |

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
| No kill night survived since the claim | 61 | 13.1% | – |
| One kill night survived | 545 | 34.7% | 36% |
| Two or more | 400 | 42.0% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 1643 | 711 | 43.3% | 65% |
| Mid claim (worth 3) | 920 | 398 | 43.3% | 41% |
| Low claim (worth 2) | 1368 | 506 | 37.0% | – |
| Claim worth nothing now (spent, Martyr, ...) | 5830 | 824 | 14.1% | – |
| The Warden | 326 | 146 | 44.8% | 22% |
| Never claimed | 5041 | 649 | 12.9% | 8% |

- Strong good claimants hanged: 153 of 1145 (13.4%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 1.05 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 324, Minion 324, both 0, neither 244 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.42 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.41 a game.
- Vouches caught (someone saw the subject out): 2, in 4 catches; lies about another rebutted at the meeting: 107.
- Readings about others doubted: 0.71 a game.
- Confronting a secret: 2.25 a game (1184 honest answers, 732 evil denials, 0 admissions of the Mark). Lies: 20.90 a game, of which confrontation denials 0.86 a game.
- Evil alibi lies: 0.07 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 352 of 531 (66.3%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 3440 kill choices (86 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 297 of 3354 (8.9%), and to spare its Demon frame in 700 of 3354 (20.9%).
- Evil reworking a made-up reading: 96 of 5446 (1.8%) of the checked readings (5461 made up, 15 never checked). Of the rest: kept 4957, slipped through unnoticed 232, held back 150, told true instead 11. Lies that did little against the frame but were kept to shield a teammate: 22.
- "I lost the thread": no presented cases heard in this cell.
- Spare the Delusional (smarter evil 3.1): evil took 71 kill candidates to be Delusional, 52 of 71 (73.2%) of them rightly; it saw through 52 of 511 (10.2%) of the real Delusional's candidacies. The spare changed the pick 29 times; 23 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 96 claimants poisoned (77 after a wrong poisoned reading, 19 after only true clears), declined 74, broke off 5. Kept poisoned 151 nights; of the 134 readings shared from them, 116 of 134 (86.6%) misled. Killed all the same while kept: 14.
- A failed kill's penalty lifted once its protector was gone: 31 candidacies; the Demon went back for them 16 times.
- Reading an unclaimed walker (smarter evil 3.5): 146 kill candidacies carried the walker bonus. Really a walking gift: 99 of 146 (67.8%); the Unrequited: 14; anything else: 33. The bonus changed the pick 52 times; 68 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 150 opportunities in 850 games (0.18 a game, 0.06 per evil soul); evil took 86 of 150 (57.3%). Told by gossip 49 times, at the meeting 81. Listeners noticed the swap 2 times (and an honest relay clashed 0 times).
- Contesting a relayed dead reading (Michael, Dec 21) in 850 games: evil answered a true relay 2 times (the town sided with the teller 5, the answer 4, neither 0). Evil had 2 chances to answer a true relay and took 2.
- Backing the Demon's walking claim (Michael, Dec 22) in 850 games: the Demon told the town a walking story in 106; a Minion had 80 nights it could back one and backed 26, telling the town of 9. Good souls caught it lying 0 times. In games with a backing the Demon was hanged in 4 and the backer in 7.
- A faked quiet night (Michael, Dec 22) in 850 games: evil held a Warden or Veteran bluff in 206, had 83 nights it could fake, and faked 37 (Warden 30, Veteran 7; 20 the Demon's own bluff). The bluffer claimed the gift in 37, was hanged within two days in 9, and evil won 29. The good's mean suspicion of the bluffer went 0.18 -> 0.12 from the fake to the end, and their trust 0.54 -> 0.16.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.187, good 0.124, evil/good 1.50× (target about 1.5×, #1106). Of all accusations: evil 1962 of 6301 (31.1%), good 2335 of 9944 (23.5%). Evil borrowed the town's reason: 1877; held its tongue: 2654.
- The Revenant as evil's frame (#1107): dealt in 419 game(s); evil switched to it in 419 of 419 (100.0%); hanged in 194, with its curse ready in 181; evil won 228 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 992 of 37981 (2.6%) of good votes (6230 carried the preference); in 427 of 850 (50.2%) games.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 661 | 3146 | 4.76 |
| damning | 67 | 222 | 3.31 |
| moderate | 1383 | 5022 | 3.63 |
| weak | 2108 | 5258 | 2.49 |
| contradicts | 278 | 511 | 1.84 |
| none | 4320 | 8718 | 2.02 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| nightwatch | 1029 | 11.7% | – |
| lamplighter | 843 | 29.9% | 13.7% |
| dowser | 685 | 39.1% | 28.0% |
| seer | 634 | 14.2% | 50.0% |
| gravedigger | 352 | 52.8% | – |
| surveyor | 191 | 26.2% | 50.0% |
| archivist | 178 | 0.0% | – |
| clerk | 146 | 3.4% | – |

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, passive, The Usual Sinners (n=850 games, 33499 good votes)

- Yes: 14256 (42.6%). Close: 2978 (8.9%). Pivotal: 5692 (17.0%); close and pivotal: 556 (1.7%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 14177 | 3318 |
| shared_execution_priority | 2384 | 383 |
| town_pressure | 1514 | 371 |
| prefers_block | 992 | 234 |
| player_votes_no | 685 | 162 |
| self_nomination | 522 | 15 |
| revenant_curse | 127 | 6 |
| gravedigger_wants_hanging | 124 | 11 |
| ill_omened_cost | 59 | 13 |
| trusts_nominee | 33 | 12 |
| resentment | 19 | 5 |
| distrusts_nominator | 6 | 3 |

## The belief model at the vote, and the killer's traces

For each good voter's ballot, the voter's chance that the nominee is evil as the judge weighs it and as the voter acts on it (after the acting squash, the badge lift and the player's words), from the refresh the vote read (tools/sweep_taps.gd). Killer traces: each searched kill scene's place-trace left by the killer, and whether the town could see that the killer fits it (their work, or a haunt the player had learned by the end; a passing walker's trace is left out).

### 10 NPCs, passive, The Usual Sinners (n=850 games, 32446 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.033, mean size 0.046. On opposite sides of even odds: 1896 (5.8%), the acting value the higher in 102.
- On evil nominees (17970 ballots): judge 0.690, acting 0.646.
- On good nominees (14476 ballots): judge 0.439, acting 0.419.

## Where rapport, credibility and NPC trust come from

Every change to the three values, by the event that made it (sim/value_tally.gd). Share of movement is the source's absolute change over the value's total; a source at 40% or more is flagged dominant, under 1% near zero. Bot and passive cells are separate: a passive player does almost nothing, so its rapport and credibility rows show the town's own drift, not "no effect". Credibility moves only at dawn, toward the track record's target; "track record: <kind>" is each kind of claim's exact share of that move, beside the pull toward the middle, the declaration offset and the clamp.

### 10 NPCs, passive, The Usual Sinners (n=850 games)

**Rapport (NPCs' trust in the player):** per game, net +0.415, total movement 0.415.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| the Demonologist voted to spare me | 100.0% | 10.37 | +0.0400 | +0.4149 | dominant |

**Credibility (the player's track record):** no changes recorded.

**NPCs' trust in each other:** per game, net -3.320, total movement 11.038.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| voted to hang me | 20.1% | 23.06 | -0.0964 | -2.2223 |  |
| nominated me | 19.0% | 9.45 | -0.2220 | -2.0977 |  |
| agreement | 17.1% | 94.22 | +0.0200 | +1.8838 |  |
| accused me | 13.4% | 15.26 | -0.0971 | -1.4811 |  |
| voted to spare me | 9.3% | 34.26 | +0.0300 | +1.0271 |  |
| accused me (sighting) | 5.2% | 1.75 | -0.3267 | -0.5711 |  |
| private share (gossip bond) | 3.3% | 18.28 | +0.0181 | +0.3305 |  |
| accused me (reading) | 2.6% | 1.03 | -0.2750 | -0.2837 |  |
| reading confirmed (known) | 2.1% | 1.57 | +0.1482 | +0.2324 |  |
| hid an unrequited love | 1.8% | 0.71 | -0.2766 | -0.1969 |  |
| reading about others clashed with mine | 1.7% | 0.70 | -0.2747 | -0.1913 |  |
| reading confirmed (small) | 1.4% | 3.91 | +0.0400 | +0.1563 |  |
| reading confirmed (moderate) | 1.1% | 1.52 | +0.0798 | +0.1215 |  |
| caught lying about another | 0.8% | 0.21 | -0.4361 | -0.0934 | near zero |
| confided in (listener) | 0.5% | 0.64 | +0.0796 | +0.0510 | near zero |
| confided in (teller) | 0.2% | 0.64 | +0.0399 | +0.0255 | near zero |
| grief: nominated a friend | 0.2% | 0.22 | -0.1099 | -0.0237 | near zero |
| warden save (warden) | 0.1% | 0.09 | +0.0907 | +0.0080 | near zero |
| warden save (saved) | 0.0% | 0.07 | +0.0825 | +0.0054 | near zero |
| passed on a dead soul's reading that clashed with what they told me | 0.0% | 0.00 | -0.3040 | -0.0007 | near zero |

## Marked watch

- Games with Marked dealt: 230; with an evil Marked claim: 70.
- (a) The real holder was never hanged: 55 of 70 games with an evil Marked claim; 190 of 230 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 0 | — | 0 | 0 | 0 |
| Minion | 11 | +0.204 | 3 | 8 | 10 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (850 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 22102 | 0.50 | 5.51 | +0.52 (3430) | +0.37 (4084) | −0.39 (2588) | 45.6% | 35.0% | 3562 |
| gravedigger | 13916 | 0.29 | 4.53 | +0.19 (924) | +0.15 (1822) | −0.21 (1261) | 33.6% | 33.1% | 6091 |
| archivist | 78982 | 0.28 | 5.87 | +0.62 (4042) | +0.55 (7546) | −0.18 (16715) | 34.9% | 36.3% | 18941 |
| veteran | 6749 | 0.26 | 2.61 | +0.37 (721) | +0.34 (377) | −0.21 (802) | 65.7% | 43.8% | 2461 |
| rumormonger | 81325 | 0.24 | 5.66 | +0.14 (16533) | +0.13 (24860) | −0.38 (4282) | 39.9% | 37.6% | 18430 |
| martyr | 4559 | 0.23 | 2.48 | – | – | −0.15 (897) | – | – | 1722 |
| surveyor | 67723 | 0.22 | 5.93 | +0.23 (8557) | +0.21 (13789) | −0.19 (8816) | 38.3% | 35.7% | 15573 |
| secret_claim | 27337 | 0.20 | 5.78 | – | – | −0.12 (5386) | – | – | 9534 |
| alibi | 357 | 0.19 | 0.86 | +0.08 (13) | +0.09 (21) | −0.20 (90) | 38.2% | 38.4% | 8 |
| claim | 11957 | 0.18 | 5.93 | – | – | −0.16 (727) | – | – | 1551 |
| psychologist | 8294 | 0.17 | 2.32 | +0.38 (274) | +0.40 (409) | −0.12 (1114) | 40.1% | 41.3% | 2686 |
| sighting | 855 | 0.15 | 3.00 | +0.17 (50) | +0.13 (72) | −0.12 (121) | 41.0% | 35.5% | 17 |
| nightwatch | 836 | 0.13 | 1.88 | +0.25 (80) | +0.17 (124) | −0.10 (151) | 39.2% | 34.3% | 1 |
| clerk | 44220 | 0.11 | 5.83 | +0.07 (7251) | +0.07 (11518) | −0.19 (2844) | 38.6% | 34.9% | 7736 |
| seer | 10060 | 0.11 | 4.45 | +0.12 (1070) | +0.11 (2246) | −0.09 (1486) | 32.3% | 36.6% | 1178 |
| warden | 1 | 0.10 | 0.10 | – | – | – | – | – | 0 |
| sexton | 61 | 0.06 | 0.08 | – | – | – | – | – | 0 |
| lamplighter | 34 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 14247 | 0.50 | 5.51 | +0.51 (2201) | +0.37 (2891) | −0.39 (1629) | 43.2% | 34.3% | 2291 |
| gravedigger | 10218 | 0.28 | 4.53 | +0.19 (683) | +0.15 (1374) | −0.21 (803) | 33.2% | 32.8% | 4653 |
| archivist | 32563 | 0.27 | 5.87 | +0.61 (1518) | +0.53 (2736) | −0.18 (6249) | 35.7% | 36.6% | 10041 |
| veteran | 3423 | 0.26 | 2.61 | +0.37 (287) | +0.34 (188) | −0.21 (406) | 60.4% | 48.1% | 1534 |
| rumormonger | 32799 | 0.24 | 4.78 | +0.14 (5833) | +0.13 (8685) | −0.37 (1734) | 40.2% | 38.3% | 9730 |
| surveyor | 27442 | 0.22 | 5.07 | +0.23 (3132) | +0.21 (5110) | −0.21 (3285) | 38.0% | 36.2% | 8214 |
| martyr | 2268 | 0.22 | 2.48 | – | – | −0.15 (399) | – | – | 976 |
| secret_claim | 13379 | 0.20 | 5.78 | – | – | −0.12 (2359) | – | – | 5605 |
| claim | 5256 | 0.19 | 5.45 | – | – | −0.15 (389) | – | – | 1015 |
| alibi | 345 | 0.19 | 0.86 | +0.08 (13) | +0.09 (21) | −0.20 (87) | 38.2% | 38.4% | 8 |
| psychologist | 5133 | 0.17 | 2.32 | +0.41 (168) | +0.39 (244) | −0.12 (646) | 40.8% | 40.1% | 1820 |
| sighting | 837 | 0.15 | 3.00 | +0.17 (48) | +0.14 (66) | −0.12 (118) | 42.1% | 36.2% | 17 |
| nightwatch | 827 | 0.13 | 1.88 | +0.25 (80) | +0.17 (124) | −0.10 (148) | 39.2% | 34.3% | 1 |
| clerk | 16393 | 0.12 | 5.45 | +0.07 (2350) | +0.07 (3875) | −0.19 (1063) | 37.8% | 34.9% | 3678 |
| seer | 7417 | 0.11 | 4.45 | +0.12 (736) | +0.12 (1731) | −0.09 (1112) | 29.8% | 35.8% | 809 |
| warden | 1 | 0.10 | 0.10 | – | – | – | – | – | 0 |
| sexton | 31 | 0.06 | 0.08 | – | – | – | – | – | 0 |
| lamplighter | 34 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 44.9% / 41.6% (11317) | – | 23.6% / 26.8% (3201) | – | 29.0% of 3623 | 34.0% of 2011 | 1637 (−0.61) / 418 (+0.42) | 515 (−0.27) / 347 (+1.34) |
| archivist | 51.2% / 41.2% (2884) | 0.0% / 39.5% (91) | 3.1% / 26.1% (1279) | – | 37.7% of 11513 | 34.1% of 4918 | 757 (−0.14) / 170 (+0.32) | 216 (−0.10) / 228 (+0.43) |
| surveyor | 47.3% / 40.3% (5353) | 27.9% / 38.9% (247) | 20.0% / 27.6% (2642) | – | 34.1% of 6231 | 35.4% of 2764 | 1022 (−0.06) / 28 (+0.25) | 472 (−0.06) / 45 (+0.78) |
| clerk | 45.8% / 37.7% (4173) | 32.0% / 40.2% (269) | 19.8% / 27.4% (1783) | – | 16.3% of 2398 | 50.3% of 1097 | 1676 (−0.06) / 262 (+0.21) | 621 (−0.07) / 145 (+0.57) |
| dowser | 48.4% / 35.7% (3822) | 31.0% / 38.0% (300) | 26.8% / 27.5% (970) | – | 23.3% of 4677 | 28.1% of 1068 | 334 (−0.19) / 32 (+0.64) | 133 (−0.07) / 22 (+1.12) |
| secret_claim | – | – | – | – | 48.2% of 1859 | 33.5% of 4366 | 0 / 502 (+0.63) | 0 / 1047 (+0.93) |
| gravedigger | 53.3% / 52.3% (700) | 33.3% / 33.3% (57) | 22.4% / 22.3% (1300) | – | 34.8% of 1350 | 27.3% of 1130 | 284 (−0.10) / 59 (+1.95) | 514 (−0.10) / 102 (+1.06) |
| seer | 37.7% / 38.6% (1843) | 21.5% / 36.1% (130) | 2.6% / 25.2% (494) | – | 33.5% of 2901 | 32.2% of 245 | 508 (−0.16) / 178 (+0.26) | 38 (−0.16) / 99 (+0.11) |
| claim | – | – | – | – | 57.9% of 401 | 34.5% of 452 | 32 (−0.07) / 2262 (+0.17) | 68 (−0.07) / 1022 (+0.30) |
| psychologist | 54.8% / 46.7% (270) | 46.2% / 31.0% (26) | 6.9% / 27.0% (116) | – | 40.4% of 1052 | 31.8% of 548 | 512 (−0.12) / 36 (+0.29) | 500 (−0.08) / 69 (+0.31) |
| veteran | 61.3% / 48.2% (463) | – | 25.0% / 43.6% (12) | – | 34.2% of 1092 | 51.6% of 64 | 32 (−0.14) / 205 (+0.30) | 4 (−0.18) / 17 (+0.45) |
| martyr | – | – | – | – | 37.1% of 770 | 44.5% of 209 | 20 (−0.07) / 159 (+0.68) | 4 (−0.06) / 54 (+0.43) |
| sighting | 43.3% / 36.1% (104) | – | 30.0% / 37.0% (10) | – | 24.6% of 382 | 22.1% of 104 | 6 (−1.09) / 142 (+0.16) | 1 (−1.88) / 56 (+0.33) |
| nightwatch | 39.6% / 34.6% (197) | – | 28.6% / 25.0% (7) | – | 31.5% of 397 | 16.7% of 138 | 44 (−0.19) / 9 (+0.30) | 17 (−0.11) / 17 (+0.06) |
| alibi | 38.2% / 38.4% (34) | – | – | – | 28.8% of 292 | – | 0 / 0 | – |
| lamplighter | – | – | – | – | – | – | 16 (−0.06) / 0 | 17 (−0.06) / 0 |
| sexton | – | – | – | – | – | – | 21 (−0.06) / 0 | 10 (−0.06) / 0 |
| warden | – | – | – | – | – | – | – | 0 / 1 (+0.10) |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibix3+lamplighter+nightwatchx4+own_face+sightingx3 | 14 | 4.03 | 7.90 | – | – | – | – | – | 2 |
| item:alibix4+lamplighter+nightwatchx4+own_face+sightingx3 | 14 | 4.02 | 7.90 | – | – | – | – | – | 2 |
| item:alibix5+lamplighterx2+nightwatchx3+sightingx7 | 18 | 3.44 | 4.79 | – | – | – | – | – | 0 |
| item:alibix9+lamplighterx4+nightwatchx3+sightingx10 | 18 | 3.42 | 5.04 | – | – | – | – | – | 0 |
| item:alibix5+lamplighterx4+nightwatchx4+sightingx5 | 18 | 3.28 | 4.68 | – | – | −4.38 (2) | – | – | 4 |
| item:alibix4+lamplighterx2+nightwatchx3+sightingx7 | 18 | 2.47 | 4.79 | +1.04 (1) | – | – | 100.0% | 33.3% | 1 |
| item:alibix9+lamplighterx4+nightwatchx4+sightingx10+warden | 18 | 2.45 | 4.86 | – | – | – | – | – | 0 |
| core:alibix4+archivist+gravedigger+lamplighterx5+nightwatchx5+rumormonger+seerx5+sightingx4+veteran | 18 | 2.33 | 5.46 | – | – | – | – | – | 4 |
| item:alibix3+lamplighterx2+nightwatchx3+warden | 14 | 2.31 | 4.50 | – | – | – | – | – | 2 |
| item:alibix5+lamplighterx3+nightwatchx3+sightingx9+warden | 18 | 2.30 | 5.72 | – | – | – | – | – | 1 |
| item:alibix5+lamplighterx3+nightwatchx3+sightingx7 | 35 | 2.26 | 4.66 | – | – | −1.58 (1) | – | – | 8 |
| item:alibix6+nightwatchx5+own_face+sightingx5 | 18 | 2.18 | 4.10 | – | – | – | – | – | 2 |
| item:alibix3+lamplighterx3+nightwatchx3+own_facex3+sightingx7 | 18 | 2.12 | 3.40 | – | – | – | – | – | 0 |
| item:alibix4+nightwatchx3+sightingx6+warden | 18 | 2.04 | 5.13 | – | +0.15 (1) | −1.30 (1) | 0.0% | 0.0% | 1 |
| item:alibix6+lamplighterx3+nightwatchx2+sightingx4 | 36 | 2.03 | 4.84 | – | – | −1.59 (3) | – | – | 2 |
| item:alibix2+lamplighterx2+nightwatchx2+own_facex2+sightingx4 | 27 | 2.03 | 4.50 | +2.52 (3) | – | −0.31 (1) | 100.0% | 41.7% | 2 |
| item:alibix5+lamplighterx3+nightwatchx3+sightingx6+warden | 18 | 2.02 | 5.02 | +0.42 (1) | – | −1.42 (2) | 100.0% | 50.0% | 1 |
| item:alibi+lamplighterx2+nightwatchx3+sightingx9 | 27 | 2.02 | 4.99 | – | – | −2.85 (1) | – | – | 8 |
| item:alibix5+lamplighterx3+nightwatchx2+sightingx4 | 25 | 2.00 | 4.70 | – | – | −0.13 (1) | – | – | 2 |
| item:alibix4+lamplighterx3+nightwatchx3+own_face+sightingx8+wardenx2 | 18 | 1.99 | 3.79 | +0.89 (2) | – | −0.63 (2) | 100.0% | 58.3% | 0 |
| item:alibix4+nightwatchx3+own_facex2+sightingx8 | 18 | 1.99 | 5.25 | – | – | – | – | – | 2 |
| item:alibix4+lamplighter+nightwatchx4+own_face+sightingx7+wardenx2 | 18 | 1.97 | 4.30 | – | – | – | – | – | 0 |
| item:alibix5+lamplighterx2+nightwatchx2+sightingx7+warden | 14 | 1.97 | 5.00 | – | – | – | – | – | 0 |
| item:alibix8+nightwatchx4+own_face+sightingx7 | 18 | 1.97 | 3.67 | – | – | −2.00 (2) | – | – | 3 |
| item:alibix6+nightwatchx2+sightingx8 | 18 | 1.96 | 4.89 | – | – | −1.96 (1) | – | – | 0 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:dowserx2+lamplighter+nightwatchx3+seerx2 | 18 | 0.51 | 2.16 | – | +0.05 (1) | – | 0.0% | 0.0% | 6 |
| npc:dowser+gravedigger+nightwatch | 14 | 0.45 | 2.40 | – | – | – | – | – | 3 |
| npc:clerk+dowserx3+rumormonger+sighting+surveyor | 32 | 0.42 | 1.87 | +0.09 (1) | – | −0.34 (3) | 100.0% | 50.0% | 8 |
| npc:archivist+claim+lamplighterx4+nightwatchx2+rumormonger+seerx4+surveyor | 26 | 0.41 | 1.00 | – | – | – | – | – | 9 |
| npc:dowserx3+nightwatchx2+rumormonger | 21 | 0.40 | 2.13 | +0.25 (4) | – | −0.75 (1) | 100.0% | 79.2% | 7 |
| npc:archivistx2+seer | 27 | 0.38 | 2.25 | +0.09 (3) | – | −0.20 (4) | 100.0% | 55.6% | 5 |
| npc:clerk+nightwatch+rumormonger | 40 | 0.33 | 2.08 | +0.06 (2) | +0.09 (6) | – | 25.0% | 26.0% | 10 |
| npc:clerk+gravediggerx2 | 17 | 0.31 | 1.73 | – | +0.09 (1) | −0.09 (1) | 0.0% | 0.0% | 7 |
| npc:clerk+dowserx2+lamplighterx3+surveyor | 27 | 0.30 | 1.87 | +0.05 (1) | +0.93 (4) | −0.22 (1) | 20.0% | 30.0% | 6 |
| npc:archivist+dowser+lamplighterx4+psychologistx2+rumormonger+seerx3+warden | 11 | 0.29 | 1.62 | +1.62 (1) | – | – | 100.0% | 50.0% | 0 |
| npc:dowser+lamplighterx4+nightwatchx3+rumormonger | 12 | 0.29 | 1.50 | +0.14 (2) | +0.14 (1) | – | 66.7% | 66.7% | 4 |
| npc:dowser+rumormonger+seerx2+warden | 47 | 0.29 | 1.72 | +0.06 (2) | – | −0.06 (1) | 100.0% | 45.0% | 5 |
| npc:dowserx2+gravedigger+psychologist+rumormonger | 11 | 0.29 | 1.46 | – | – | – | – | – | 2 |
| npc:gravedigger+nightwatchx4 | 11 | 0.28 | 1.27 | +0.11 (2) | +0.18 (1) | – | 66.7% | 33.3% | 2 |
| npc:clerk+nightwatch+psychologist+rumormonger | 42 | 0.28 | 1.00 | +0.12 (1) | – | – | 100.0% | 100.0% | 17 |
| npc:archivist+clerk+dowserx3+rumormonger+surveyor | 47 | 0.27 | 0.98 | – | +0.25 (6) | – | 0.0% | 0.0% | 14 |
| npc:dowserx3+nightwatch+psychologist | 34 | 0.27 | 1.12 | +0.38 (1) | +0.34 (5) | −0.28 (3) | 16.7% | 44.4% | 12 |
| npc:dowserx3+nightwatchx2 | 15 | 0.27 | 1.48 | – | +0.21 (1) | – | 0.0% | 0.0% | 9 |
| npc:dowser+psychologistx2+seerx3 | 16 | 0.27 | 0.97 | +0.19 (2) | – | −0.26 (2) | 100.0% | 66.7% | 5 |
| npc:gravedigger+nightwatchx3 | 40 | 0.26 | 1.14 | +0.05 (1) | +0.07 (6) | −0.08 (1) | 14.3% | 20.0% | 16 |
| npc:gravedigger+surveyor | 22 | 0.26 | 1.43 | +0.08 (1) | – | −0.16 (4) | 100.0% | 50.0% | 7 |
| npc:clerk+dowser+surveyor | 59 | 0.26 | 1.60 | +0.23 (5) | +0.18 (2) | −0.17 (2) | 71.4% | 42.9% | 17 |
| npc:dowserx3+gravedigger+nightwatch+rumormonger | 17 | 0.26 | 0.85 | – | +0.07 (1) | – | 0.0% | 0.0% | 8 |
| npc:dowser+lamplighter+nightwatchx3+seerx2 | 22 | 0.26 | 0.85 | – | +0.13 (1) | – | 0.0% | 0.0% | 7 |
| npc:clerk+nightwatch+rumormonger+surveyor | 13 | 0.25 | 0.70 | +0.32 (2) | – | −0.06 (1) | 100.0% | 66.7% | 3 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 1 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, passive, The Usual Sinners | 109.0 | 252.8 | 606.7 |

Slowest seeds: 320745 (10 NPCs passive_sinners, 607 s), 320465 (10 NPCs passive_sinners, 587 s), 320831 (10 NPCs passive_sinners, 567 s), 320796 (10 NPCs passive_sinners, 566 s), 320507 (10 NPCs passive_sinners, 545 s), 320208 (10 NPCs passive_sinners, 535 s), 320277 (10 NPCs passive_sinners, 535 s), 320486 (10 NPCs passive_sinners, 534 s), 320719 (10 NPCs passive_sinners, 518 s), 320761 (10 NPCs passive_sinners, 516 s), 320379 (10 NPCs passive_sinners, 483 s), 320734 (10 NPCs passive_sinners, 474 s), 320422 (10 NPCs passive_sinners, 462 s), 320238 (10 NPCs passive_sinners, 458 s), 320781 (10 NPCs passive_sinners, 448 s), 320716 (10 NPCs passive_sinners, 428 s), 320490 (10 NPCs passive_sinners, 411 s), 320335 (10 NPCs passive_sinners, 407 s), 320841 (10 NPCs passive_sinners, 406 s), 320301 (10 NPCs passive_sinners, 405 s)

