# Balance sweep report

Records: 850 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `fde9333dbc`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, passive, The Usual Sinners | 850 | 36.9% (33.8%–40.2%) | 4.83 | 1.17 | 1.42 | 2.67 | 4.5% | 0.23 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, passive, The Usual Sinners | 10.77 | 9.7% | 35.6% | 4.94 | 22.3% | 21.1% | 18.1% |

### End reasons and solvability

**10 NPCs, passive, The Usual Sinners** (n=850)

- The Demon's host was executed.: 314 (36.9%)
- Only two townsfolk remain and the Demon still walks among them.: 289 (34.0%)
- No good soul remains.: 247 (29.1%)
- Demon evidence on the board: 84.7% of games; good win rate 38.3% of 720
- Demon evidence reachable: 99.8% of games; good win rate 36.8% of 848
- Neither: 0.2% of games; good win rate 100.0% of 2
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, passive, The Usual Sinners

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| dowser | 453 | 44.6% | 397 | 28.2% | +16.4 (+10.0 to +22.7) **\*** |
| nightwatch | 435 | 43.2% | 415 | 30.4% | +12.9 (+6.4 to +19.3) **\*** |
| veteran | 281 | 44.5% | 569 | 33.2% | +11.3 (+4.3 to +18.2) **\*** |
| gravedigger | 331 | 31.1% | 519 | 40.7% | -9.5 (-16.1 to -3.0) **\*** |
| seer | 472 | 33.3% | 378 | 41.5% | -8.3 (-14.8 to -1.7) **\*** |
| medium | 433 | 33.3% | 417 | 40.8% | -7.5 (-14.0 to -1.0) **\*** |
| lamplighter | 399 | 33.1% | 451 | 40.4% | -7.3 (-13.7 to -0.8) **\*** |
| psychologist | 371 | 33.2% | 479 | 39.9% | -6.7 (-13.2 to -0.2) **\*** |
| warden | 273 | 41.0% | 577 | 35.0% | +6.0 (-1.0 to +13.0) |
| martyr | 308 | 34.1% | 542 | 38.6% | -4.5 (-11.2 to +2.2) |
| archivist | 449 | 35.6% | 401 | 38.4% | -2.8 (-9.3 to +3.7) |
| sexton | 297 | 38.7% | 553 | 36.0% | +2.7 (-4.1 to +9.6) |
| clerk | 515 | 36.1% | 335 | 38.2% | -2.1 (-8.7 to +4.6) |
| surveyor | 457 | 37.2% | 393 | 36.6% | +0.6 (-5.9 to +7.1) |
| rumormonger | 476 | 37.0% | 374 | 36.9% | +0.1 (-6.5 to +6.6) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling | 417 | 40.8% | 433 | 33.3% | +7.5 (+1.0 to +14.0) **\*** |
| poisoner | 442 | 33.9% | 408 | 40.2% | -6.3 (-12.7 to +0.2) |
| scion | 422 | 34.4% | 428 | 39.5% | -5.1 (-11.6 to +1.4) |
| revenant | 419 | 38.9% | 431 | 35.0% | +3.9 (-2.6 to +10.4) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 203 | 25.6% | 647 | 40.5% | -14.9 (-22.0 to -7.8) **\*** |
| ill_omened | 207 | 46.9% | 643 | 33.7% | +13.1 (+5.4 to +20.8) **\*** |
| unrequited | 210 | 40.0% | 640 | 35.9% | +4.1 (-3.5 to +11.7) |
| marked | 230 | 35.2% | 620 | 37.6% | -2.4 (-9.6 to +4.9) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 5 night-walkers | 278 | 41.7% | 572 | 34.6% | +7.1 (+0.1 to +14.1) **\*** |
| 4 night-walkers | 353 | 34.0% | 497 | 39.0% | -5.0 (-11.6 to +1.5) |
| 3 night-walkers | 219 | 35.6% | 631 | 37.4% | -1.8 (-9.2 to +5.6) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 515 | 4.0 | 6.6% | 23.7% | 95.0% |
| rumormonger | 476 | 4.0 | 6.9% | 20.6% | 95.8% |
| seer | 472 | 2.6 | 40.5% | 14.0% | 80.1% |
| surveyor | 457 | 3.9 | 6.3% | 18.4% | 96.5% |
| dowser | 453 | 2.3 | 45.5% | 11.7% | 83.9% |
| archivist | 449 | 3.9 | 5.6% | 21.4% | 96.7% |
| nightwatch | 435 | 2.4 | 47.4% | 10.1% | 86.4% |
| medium | 433 | 2.8 | 30.5% | 13.9% | 83.8% |
| lamplighter | 399 | 2.7 | 35.8% | 14.3% | 80.7% |
| psychologist | 371 | 3.0 | 30.5% | 10.8% | 80.9% |
| gravedigger | 331 | 2.3 | 48.9% | 13.3% | 83.4% |
| martyr | 308 | 3.2 | 15.6% | 12.7% | 85.4% |
| sexton | 297 | 2.9 | 30.0% | 18.5% | 77.1% |
| veteran | 281 | 4.0 | 10.0% | 16.0% | 94.0% |
| warden | 273 | 2.7 | 36.3% | 12.1% | 82.4% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| medium | 292 | 163 | 0.3% | 50.0% |
| nightwatch | 262 | 131 | 0.8% | 46.6% |
| psychologist | 233 | 53 | 0.0% | 46.8% |
| dowser | 211 | 37 | 0.5% | 46.4% |
| warden | 204 | 150 | 0.0% | 49.5% |
| seer | 184 | 45 | 0.5% | 44.6% |
| surveyor | 184 | 45 | 3.3% | 34.8% |
| archivist | 179 | 42 | 3.4% | 44.7% |
| rumormonger | 178 | 41 | 5.1% | 53.9% |
| gravedigger | 174 | 35 | 1.7% | 52.9% |
| clerk | 162 | 42 | 6.8% | 44.4% |
| lamplighter | 128 | 58 | 0.8% | 60.9% |
| martyr | 56 | 3 | 1.8% | 28.6% |
| veteran | 33 | 2 | 0.0% | 33.3% |
| sexton | 32 | 2 | 0.0% | 53.1% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| dowser + nightwatch | 210 | 52.4% | 640 | 31.9% | +20.5 (+12.8 to +28.2) |
| demon + dowser | 453 | 44.6% | 397 | 28.2% | +16.4 (+10.0 to +22.7) |
| changeling + dowser | 233 | 47.2% | 617 | 33.1% | +14.1 (+6.7 to +21.6) |
| nightwatch + revenant | 225 | 47.1% | 625 | 33.3% | +13.8 (+6.3 to +21.3) |
| dowser + revenant | 220 | 46.8% | 630 | 33.5% | +13.3 (+5.8 to +20.9) |
| demon + nightwatch | 435 | 43.2% | 415 | 30.4% | +12.9 (+6.4 to +19.3) |
| medium + seer | 231 | 27.7% | 619 | 40.4% | -12.7 (-19.6 to -5.7) |
| dowser + rumormonger | 250 | 45.2% | 600 | 33.5% | +11.7 (+4.5 to +18.9) |
| dowser + surveyor | 231 | 45.5% | 619 | 33.8% | +11.7 (+4.3 to +19.1) |
| nightwatch + rumormonger | 243 | 45.3% | 607 | 33.6% | +11.7 (+4.4 to +19.0) |
| dowser + scion | 209 | 45.5% | 641 | 34.2% | +11.3 (+3.6 to +19.0) |
| demon + veteran | 281 | 44.5% | 569 | 33.2% | +11.3 (+4.3 to +18.2) |
| lamplighter + seer | 224 | 29.0% | 626 | 39.8% | -10.8 (-17.8 to -3.7) |
| poisoner + psychologist | 207 | 29.0% | 643 | 39.5% | -10.5 (-17.8 to -3.3) |

## Counters: evil's bluffs and Minions against the good roles dealt

Each size and player, with every Storyteller setting and build pooled. A deal played more than once counts once, as the average of its games. Pairs need 30 deals on each side. Listed: under a 1% chance of a gap this big if the pair did nothing, and for a bluff, as clearly apart from what the role does to evil's other bluffs. **\***: it holds up against the number of pairs compared (about 1 marked pair in 10 would be chance). An unmarked pair is a lead to check, not a finding. Every pair is in the summary JSON.

### 10 NPCs, passive, The Usual Sinners

850 games of 850 deals.

**Evil's public bluff against a good role dealt: the bluffer hanged**

167 pairs compared; 2 listed, where chance alone would list about 1.7 at most; 2 marked.

| Bluff | Good role | Hanged with it (deals) | Without it (deals) | Difference (95% CI) | The role's difference over other bluffs |
|---|---|---|---|---|---|
| seer | nightwatch | 56.0% (109) | 28.0% (75) | +28.0 (+13.8 to +42.1) **\*** | +5.8 |
| gravedigger | warden | 69.8% (53) | 45.5% (121) | +24.4 (+8.6 to +40.2) **\*** | +0.9 |

**Evil's public bluff against a good role dealt: good won**

167 pairs compared; 2 listed, where chance alone would list about 1.7 at most; 2 marked.

| Bluff | Good role | Good won with it (deals) | Without it (deals) | Difference (95% CI) | The role's difference over other bluffs |
|---|---|---|---|---|---|
| psychologist | medium | 29.7% (128) | 54.3% (105) | -24.6 (-36.9 to -12.3) **\*** | -5.6 |
| archivist | surveyor | 32.0% (128) | 56.0% (50) | -24.0 (-39.6 to -8.3) **\*** | +1.8 |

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
| One kill night survived | 534 | 37.6% | 36% |
| Two or more | 389 | 41.9% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 1635 | 729 | 44.6% | 65% |
| Mid claim (worth 3) | 981 | 429 | 43.7% | 41% |
| Low claim (worth 2) | 1437 | 517 | 36.0% | – |
| Claim worth nothing now (spent, Martyr, ...) | 6068 | 889 | 14.7% | – |
| The Warden | 320 | 141 | 44.1% | 22% |
| Never claimed | 4986 | 668 | 13.4% | 8% |

- Strong good claimants hanged: 163 of 1134 (14.4%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 1.17 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 367, Minion 352, both 0, neither 272 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.49 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.46 a game.
- Vouches caught (someone saw the subject out): 1, in 3 catches; lies about another rebutted at the meeting: 115.
- Readings about others doubted: 0.76 a game.
- Confronting a secret: 2.34 a game (1292 honest answers, 695 evil denials, 0 admissions of the Mark). Lies: 21.35 a game, of which confrontation denials 0.82 a game.
- Evil alibi lies: 0.08 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 363 of 536 (67.7%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 3589 kill choices (71 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 292 of 3518 (8.3%), and to spare its Demon frame in 718 of 3518 (20.4%).
- Evil reworking a made-up reading: 100 of 5716 (1.7%) of the checked readings (5723 made up, 7 never checked). Of the rest: kept 5208, slipped through unnoticed 246, held back 150, told true instead 12. Lies that did little against the frame but were kept to shield a teammate: 30.
- "I lost the thread": no presented cases heard in this cell.
- Spare the Delusional (smarter evil 3.1): evil took 77 kill candidates to be Delusional, 47 of 77 (61.0%) of them rightly; it saw through 47 of 509 (9.2%) of the real Delusional's candidacies. The spare changed the pick 24 times; 22 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 87 claimants poisoned (71 after a wrong poisoned reading, 16 after only true clears), declined 85, broke off 4. Kept poisoned 151 nights; of the 132 readings shared from them, 122 of 132 (92.4%) misled. Killed all the same while kept: 16.
- A failed kill's penalty lifted once its protector was gone: 28 candidacies; the Demon went back for them 16 times.
- Reading an unclaimed walker (smarter evil 3.5): 149 kill candidacies carried the walker bonus. Really a walking gift: 97 of 149 (65.1%); the Unrequited: 12; anything else: 40. The bonus changed the pick 55 times; 73 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 159 opportunities in 850 games (0.19 a game, 0.06 per evil soul); evil took 86 of 159 (54.1%). Told by gossip 45 times, at the meeting 78. Listeners noticed the swap 1 times (and an honest relay clashed 0 times).
- Contesting a relayed dead reading (Michael, Dec 21) in 850 games: evil answered a true relay 2 times (the town sided with the teller 8, the answer 2, neither 0). Evil had 2 chances to answer a true relay and took 1.
- Backing the Demon's walking claim (Michael, Dec 22) in 850 games: the Demon told the town a walking story in 113; a Minion had 74 nights it could back one and backed 25, telling the town of 12. Good souls caught it lying 0 times. In games with a backing the Demon was hanged in 5 and the backer in 6.
- A faked quiet night (Michael, Dec 22) in 850 games: evil held a Warden or Veteran bluff in 244, had 111 nights it could fake, and faked 52 (Warden 46, Veteran 6; 35 the Demon's own bluff). The bluffer claimed the gift in 52, was hanged within two days in 11, and evil won 40. The good's mean suspicion of the bluffer went 0.18 -> 0.14 from the fake to the end, and their trust 0.51 -> 0.12.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.184, good 0.125, evil/good 1.48× (target about 1.5×, #1106). Of all accusations: evil 2002 of 6677 (30.0%), good 2372 of 10126 (23.4%). Evil borrowed the town's reason: 1866; held its tongue: 2601.
- The Revenant as evil's frame (#1107): dealt in 419 game(s); evil switched to it in 418 of 419 (99.8%); hanged in 208, with its curse ready in 192; evil won 256 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 960 of 38603 (2.5%) of good votes (6238 carried the preference); in 437 of 850 (51.4%) games.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 614 | 2869 | 4.67 |
| damning | 60 | 192 | 3.20 |
| moderate | 1465 | 5287 | 3.61 |
| weak | 2245 | 5679 | 2.53 |
| contradicts | 302 | 568 | 1.88 |
| none | 4466 | 9102 | 2.04 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| nightwatch | 1162 | 10.5% | – |
| dowser | 775 | 35.1% | 28.0% |
| seer | 762 | 15.9% | 50.0% |
| lamplighter | 588 | 29.4% | 14.5% |
| gravedigger | 265 | 50.9% | – |
| surveyor | 186 | 22.0% | 50.0% |
| archivist | 182 | 0.0% | – |
| clerk | 165 | 2.4% | – |

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, passive, The Usual Sinners (n=850 games, 33931 good votes)

- Yes: 14534 (42.8%). Close: 3206 (9.4%). Pivotal: 5955 (17.6%); close and pivotal: 632 (1.9%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 14463 | 3367 |
| shared_execution_priority | 2539 | 395 |
| town_pressure | 1637 | 422 |
| prefers_block | 960 | 238 |
| player_votes_no | 714 | 176 |
| self_nomination | 541 | 18 |
| revenant_curse | 168 | 22 |
| gravedigger_wants_hanging | 122 | 12 |
| ill_omened_cost | 60 | 15 |
| trusts_nominee | 38 | 13 |
| resentment | 31 | 6 |
| distrusts_nominator | 5 | 2 |

## The belief model at the vote, and the killer's traces

For each good voter's ballot, the voter's chance that the nominee is evil as the judge weighs it and as the voter acts on it (after the acting squash, the badge lift and the player's words), from the refresh the vote read (tools/sweep_taps.gd). Killer traces: each searched kill scene's place-trace left by the killer, and whether the town could see that the killer fits it (their work, or a haunt the player had learned by the end; a passing walker's trace is left out).

### 10 NPCs, passive, The Usual Sinners (n=850 games, 32812 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.033, mean size 0.047. On opposite sides of even odds: 1979 (6.0%), the acting value the higher in 116.
- On evil nominees (18074 ballots): judge 0.686, acting 0.642.
- On good nominees (14738 ballots): judge 0.441, acting 0.421.

## Where rapport, credibility and NPC trust come from

Every change to the three values, by the event that made it (sim/value_tally.gd). Share of movement is the source's absolute change over the value's total; a source at 40% or more is flagged dominant, under 1% near zero. Bot and passive cells are separate: a passive player does almost nothing, so its rapport and credibility rows show the town's own drift, not "no effect". Credibility moves only at dawn, toward the track record's target; "track record: <kind>" is each kind of claim's exact share of that move, beside the pull toward the middle, the declaration offset and the clamp.

### 10 NPCs, passive, The Usual Sinners (n=850 games)

**Rapport (NPCs' trust in the player):** per game, net +0.431, total movement 0.431.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| the Demonologist voted to spare me | 100.0% | 10.77 | +0.0400 | +0.4307 | dominant |

**Credibility (the player's track record):** no changes recorded.

**NPCs' trust in each other:** per game, net -3.606, total movement 11.296.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| voted to hang me | 20.2% | 23.76 | -0.0961 | -2.2825 |  |
| nominated me | 19.1% | 9.74 | -0.2219 | -2.1612 |  |
| agreement | 16.4% | 92.51 | +0.0200 | +1.8494 |  |
| accused me | 13.6% | 15.81 | -0.0969 | -1.5317 |  |
| voted to spare me | 9.2% | 34.75 | +0.0300 | +1.0416 |  |
| accused me (sighting) | 5.4% | 1.83 | -0.3312 | -0.6060 |  |
| private share (gossip bond) | 3.2% | 18.12 | +0.0179 | +0.3250 |  |
| accused me (reading) | 2.9% | 1.17 | -0.2769 | -0.3228 |  |
| reading confirmed (known) | 2.1% | 1.62 | +0.1479 | +0.2397 |  |
| hid an unrequited love | 1.8% | 0.71 | -0.2869 | -0.2049 |  |
| reading about others clashed with mine | 1.8% | 0.74 | -0.2719 | -0.2019 |  |
| reading confirmed (small) | 1.4% | 4.03 | +0.0400 | +0.1611 |  |
| reading confirmed (moderate) | 1.1% | 1.49 | +0.0798 | +0.1189 |  |
| caught lying about another | 0.8% | 0.22 | -0.4333 | -0.0943 | near zero |
| confided in (listener) | 0.5% | 0.67 | +0.0798 | +0.0533 | near zero |
| grief: nominated a friend | 0.2% | 0.24 | -0.1114 | -0.0266 | near zero |
| confided in (teller) | 0.2% | 0.67 | +0.0399 | +0.0266 | near zero |
| warden save (warden) | 0.1% | 0.08 | +0.0888 | +0.0069 | near zero |
| warden save (saved) | 0.0% | 0.05 | +0.0768 | +0.0040 | near zero |
| passed on a dead soul's reading that clashed with what they told me | 0.0% | 0.00 | -0.4940 | -0.0006 | near zero |

## Marked watch

- Games with Marked dealt: 230; with an evil Marked claim: 72.
- (a) The real holder was never hanged: 61 of 72 games with an evil Marked claim; 185 of 230 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 1 | +0.370 | 0 | 1 | 1 |
| Minion | 7 | +0.008 | 1 | 6 | 7 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (850 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 22768 | 0.47 | 4.67 | +0.48 (3622) | +0.36 (4466) | −0.38 (2711) | 44.8% | 35.7% | 3735 |
| gravedigger | 12173 | 0.30 | 5.46 | +0.20 (931) | +0.16 (1346) | −0.21 (1203) | 40.9% | 39.8% | 5334 |
| archivist | 78294 | 0.28 | 5.86 | +0.63 (4009) | +0.55 (7364) | −0.18 (16692) | 35.3% | 37.0% | 19244 |
| veteran | 6501 | 0.26 | 2.04 | +0.37 (689) | +0.36 (372) | −0.20 (797) | 64.9% | 44.8% | 2351 |
| rumormonger | 82294 | 0.25 | 5.66 | +0.15 (17067) | +0.13 (24861) | −0.38 (4318) | 40.7% | 38.0% | 18391 |
| surveyor | 67667 | 0.23 | 5.62 | +0.24 (8551) | +0.23 (13272) | −0.20 (8971) | 39.2% | 36.4% | 15811 |
| martyr | 4185 | 0.23 | 4.67 | – | – | −0.15 (821) | – | – | 1573 |
| secret_claim | 27695 | 0.19 | 5.78 | – | +0.15 (2) | −0.11 (5620) | 0.0% | 50.0% | 9523 |
| alibi | 315 | 0.19 | 0.84 | +0.10 (9) | +0.10 (12) | −0.18 (93) | 42.9% | 34.8% | 7 |
| claim | 11714 | 0.18 | 5.83 | – | – | −0.17 (642) | – | – | 1429 |
| psychologist | 7708 | 0.17 | 2.87 | +0.40 (249) | +0.37 (425) | −0.12 (1053) | 36.9% | 40.7% | 2417 |
| sighting | 952 | 0.16 | 2.96 | +0.21 (57) | +0.13 (101) | −0.13 (138) | 36.1% | 33.5% | 30 |
| nightwatch | 1045 | 0.14 | 1.68 | +0.24 (84) | +0.15 (132) | −0.11 (201) | 38.9% | 33.7% | 10 |
| clerk | 43992 | 0.12 | 5.83 | +0.07 (7209) | +0.07 (11416) | −0.20 (2828) | 38.7% | 35.0% | 7622 |
| seer | 10197 | 0.11 | 3.52 | +0.13 (1138) | +0.11 (2279) | −0.09 (1414) | 33.3% | 36.4% | 1362 |
| sexton | 75 | 0.06 | 0.08 | – | – | – | – | – | 0 |
| lamplighter | 21 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 15162 | 0.48 | 4.19 | +0.49 (2362) | +0.37 (3151) | −0.39 (1790) | 42.8% | 34.6% | 2413 |
| gravedigger | 8557 | 0.30 | 5.46 | +0.21 (649) | +0.16 (944) | −0.21 (759) | 40.7% | 40.0% | 3944 |
| archivist | 32828 | 0.27 | 5.86 | +0.60 (1553) | +0.53 (2748) | −0.18 (6476) | 36.1% | 37.6% | 10036 |
| veteran | 3329 | 0.26 | 2.04 | +0.39 (299) | +0.36 (169) | −0.20 (379) | 63.9% | 49.0% | 1493 |
| rumormonger | 32904 | 0.25 | 4.78 | +0.15 (6090) | +0.14 (8610) | −0.37 (1733) | 41.4% | 39.1% | 9563 |
| surveyor | 27352 | 0.24 | 5.07 | +0.24 (3185) | +0.23 (4842) | −0.21 (3425) | 39.7% | 37.5% | 8033 |
| martyr | 2044 | 0.23 | 4.67 | – | – | −0.15 (363) | – | – | 889 |
| secret_claim | 13064 | 0.19 | 5.78 | – | +0.15 (2) | −0.11 (2376) | 0.0% | 50.0% | 5471 |
| alibi | 306 | 0.19 | 0.84 | +0.10 (9) | +0.10 (12) | −0.18 (90) | 42.9% | 34.8% | 7 |
| claim | 5009 | 0.19 | 5.83 | – | – | −0.16 (335) | – | – | 949 |
| psychologist | 4809 | 0.17 | 2.87 | +0.40 (165) | +0.36 (263) | −0.12 (608) | 38.6% | 40.1% | 1668 |
| sighting | 921 | 0.16 | 2.96 | +0.20 (56) | +0.13 (98) | −0.13 (131) | 36.4% | 33.7% | 27 |
| nightwatch | 1010 | 0.14 | 1.68 | +0.24 (84) | +0.15 (132) | −0.11 (194) | 38.9% | 33.7% | 7 |
| clerk | 17268 | 0.12 | 5.83 | +0.07 (2571) | +0.07 (4126) | −0.20 (1129) | 38.4% | 35.3% | 3701 |
| seer | 7527 | 0.11 | 2.64 | +0.13 (786) | +0.11 (1754) | −0.09 (1059) | 30.9% | 35.4% | 931 |
| sexton | 42 | 0.06 | 0.08 | – | – | – | – | – | 0 |
| lamplighter | 21 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 46.3% / 42.6% (11256) | – | 25.7% / 27.8% (3444) | – | 27.5% of 3480 | 34.8% of 2229 | 1613 (−0.65) / 400 (+0.38) | 551 (−0.26) / 368 (+1.33) |
| archivist | 50.5% / 42.1% (2989) | 0.0% / 38.3% (112) | 3.6% / 26.4% (1200) | – | 38.8% of 11813 | 34.6% of 4819 | 754 (−0.14) / 172 (+0.32) | 218 (−0.12) / 256 (+0.39) |
| surveyor | 50.1% / 41.7% (5359) | 25.3% / 40.8% (265) | 18.0% / 27.7% (2403) | – | 33.6% of 6470 | 37.3% of 2844 | 1025 (−0.06) / 31 (+0.24) | 468 (−0.07) / 46 (+0.70) |
| clerk | 46.4% / 38.2% (4477) | 32.8% / 39.4% (293) | 20.7% / 27.8% (1927) | – | 16.3% of 2572 | 49.7% of 1180 | 1691 (−0.06) / 285 (+0.21) | 703 (−0.07) / 160 (+0.57) |
| dowser | 49.5% / 36.6% (4055) | 25.9% / 38.7% (143) | 24.1% / 27.9% (1315) | – | 24.6% of 4826 | 31.2% of 1438 | 355 (−0.16) / 34 (+0.62) | 160 (−0.07) / 49 (+1.12) |
| secret_claim | – | – | 0.0% / 50.0% (2) | – | 47.7% of 1925 | 35.2% of 4144 | 0 / 527 (+0.55) | 0 / 995 (+0.93) |
| gravedigger | 60.2% / 58.3% (649) | 40.0% / 40.0% (30) | 26.9% / 27.1% (914) | – | 37.7% of 1293 | 28.2% of 817 | 274 (−0.10) / 85 (+2.16) | 347 (−0.09) / 99 (+0.95) |
| seer | 38.7% / 38.6% (1835) | 44.7% / 40.6% (114) | 4.1% / 24.7% (591) | – | 33.1% of 2776 | 29.8% of 292 | 484 (−0.16) / 160 (+0.24) | 56 (−0.16) / 124 (+0.11) |
| claim | – | – | – | – | 61.4% of 321 | 34.8% of 371 | 26 (−0.07) / 2183 (+0.16) | 88 (−0.07) / 1050 (+0.29) |
| psychologist | 59.2% / 51.0% (245) | 40.0% / 30.1% (15) | 8.3% / 25.2% (168) | – | 44.9% of 853 | 30.0% of 646 | 490 (−0.11) / 27 (+0.44) | 514 (−0.09) / 65 (+0.26) |
| veteran | 64.4% / 49.4% (449) | – | 52.6% / 38.2% (19) | – | 34.5% of 1026 | 30.1% of 83 | 36 (−0.13) / 198 (+0.28) | 4 (−0.13) / 21 (+0.65) |
| martyr | – | – | – | – | 37.9% of 767 | 43.1% of 130 | 13 (−0.07) / 161 (+0.68) | 0 / 32 (+0.54) |
| nightwatch | 40.2% / 34.5% (199) | – | 23.5% / 25.0% (17) | – | 31.3% of 517 | 19.2% of 167 | 46 (−0.18) / 17 (+0.50) | 19 (−0.10) / 21 (+0.06) |
| sighting | 40.0% / 35.7% (125) | – | 20.7% / 25.2% (29) | – | 25.7% of 417 | 23.5% of 102 | 10 (−0.79) / 142 (+0.19) | 2 (−1.25) / 52 (+0.34) |
| alibi | 42.9% / 34.8% (21) | – | – | – | 32.1% of 268 | – | 0 / 0 | – |
| sexton | – | – | – | – | – | – | 39 (−0.06) / 0 | 3 (−0.06) / 0 |
| lamplighter | – | – | – | – | – | – | 15 (−0.06) / 0 | 6 (−0.06) / 0 |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibix4+lamplighterx3+nightwatchx3+own_facex3+sightingx8 | 18 | 3.14 | 5.54 | – | – | – | – | – | 0 |
| item:alibix6+lamplighterx3+nightwatchx4+own_face+sightingx5 | 18 | 2.74 | 4.50 | – | – | – | – | – | 2 |
| item:alibix4+lamplighterx3+nightwatchx3+own_facex3+sightingx7 | 18 | 2.61 | 5.46 | – | – | −0.10 (1) | – | – | 0 |
| item:alibix3+lamplighterx2+nightwatchx3+warden | 14 | 2.31 | 4.50 | – | – | – | – | – | 2 |
| item:alibix5+lamplighterx3+nightwatchx3+sightingx9+warden | 18 | 2.30 | 5.72 | – | – | – | – | – | 1 |
| item:alibix3+lamplighterx3+nightwatchx4+own_face+sightingx2 | 18 | 2.29 | 4.80 | – | – | −1.22 (2) | – | – | 5 |
| item:alibix5+nightwatchx3+sightingx10 | 18 | 2.26 | 4.99 | +0.47 (1) | – | – | 100.0% | 100.0% | 4 |
| item:alibix6+lamplighter+nightwatchx3+sightingx9 | 18 | 2.26 | 4.52 | +4.32 (2) | – | – | 100.0% | 50.0% | 2 |
| item:alibix8+nightwatchx3+sightingx5+wardenx2 | 27 | 2.24 | 4.88 | – | – | – | – | – | 0 |
| core:archivist+dowserx2+gravediggerx2+rumormonger+seer | 26 | 2.15 | 4.66 | – | – | −4.07 (3) | – | – | 9 |
| item:alibix6+nightwatchx4+own_face+sightingx9 | 18 | 2.14 | 3.60 | – | – | −2.61 (2) | – | – | 2 |
| core:alibix5+dowserx3+lamplighterx3+nightwatchx3+psychologist+sightingx3+surveyor+veteran+warden | 18 | 2.08 | 4.34 | – | – | – | – | – | 0 |
| item:alibix5+nightwatchx3+own_face+sightingx9 | 35 | 2.07 | 4.68 | +0.38 (2) | – | −0.20 (1) | 100.0% | 50.0% | 4 |
| core:alibix2+archivist+clerk+dowserx3+nightwatchx4+psychologistx3+rumormonger+sightingx2 | 18 | 2.07 | 5.47 | – | +0.55 (1) | – | 0.0% | 0.0% | 7 |
| item:alibix3+lamplighterx3+nightwatchx3+own_facex3+sightingx7 | 27 | 2.03 | 4.46 | – | – | −0.87 (1) | – | – | 0 |
| item:alibix6+nightwatchx2+own_face+sightingx4+warden | 18 | 2.01 | 3.58 | – | – | – | – | – | 0 |
| item:alibix4+lamplighterx3+nightwatchx3+own_face+sightingx8+wardenx2 | 18 | 1.99 | 3.79 | +0.89 (2) | – | −0.63 (2) | 100.0% | 58.3% | 0 |
| item:alibix3+lamplighterx3+nightwatchx4+sightingx5 | 18 | 1.98 | 4.03 | – | – | −2.94 (1) | – | – | 6 |
| core:alibi+clerk+nightwatchx3+own_face+psychologistx2+rumormonger+seerx4+sightingx3 | 17 | 1.95 | 4.60 | +3.23 (2) | +1.65 (2) | – | 50.0% | 50.0% | 2 |
| core:alibix5+archivist+gravediggerx2+nightwatchx2+rumormonger+sightingx4+surveyor+warden | 18 | 1.92 | 4.28 | – | – | – | – | – | 2 |
| item:alibix5+lamplighterx3+nightwatchx3+sightingx6 | 18 | 1.91 | 5.00 | – | – | – | – | – | 2 |
| item:alibix4+lamplighterx2+nightwatchx2+own_face+sightingx8 | 18 | 1.91 | 5.69 | – | – | – | – | – | 2 |
| item:alibix5+lamplighterx3+nightwatchx3+own_face+sightingx2 | 17 | 1.88 | 4.69 | – | – | – | – | – | 4 |
| item:alibi+lamplighterx3+nightwatchx4+own_face+sighting | 18 | 1.88 | 4.93 | – | – | – | – | – | 7 |
| item:alibix2+lamplighterx4+nightwatchx4+sightingx7 | 17 | 1.87 | 3.93 | – | – | −2.46 (1) | – | – | 4 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:dowserx2+gravedigger+nightwatchx2 | 45 | 0.47 | 1.99 | – | +0.31 (9) | −1.25 (3) | 0.0% | 29.8% | 13 |
| npc:clerk+dowserx3+rumormonger+sighting+surveyor | 32 | 0.42 | 1.87 | +0.09 (1) | – | −0.34 (3) | 100.0% | 50.0% | 8 |
| npc:archivistx2+seer+sighting | 51 | 0.39 | 3.04 | +0.08 (1) | +0.05 (1) | −0.16 (10) | 50.0% | 50.0% | 10 |
| npc:archivist+clerk+dowserx3+gravediggerx2+nightwatch+surveyor | 22 | 0.38 | 1.32 | – | – | – | – | – | 7 |
| npc:claim+rumormonger | 33 | 0.38 | 2.30 | +0.06 (4) | +0.06 (12) | – | 25.0% | 27.6% | 4 |
| npc:dowserx4+psychologistx2 | 14 | 0.36 | 2.36 | +0.12 (1) | – | – | 100.0% | 25.0% | 7 |
| npc:claim+dowserx2+rumormonger | 35 | 0.34 | 1.46 | +0.05 (3) | +0.05 (2) | – | 60.0% | 33.3% | 2 |
| npc:clerk+rumormonger+surveyor | 38 | 0.34 | 2.17 | – | +0.22 (1) | −0.38 (6) | 0.0% | 25.0% | 17 |
| npc:archivist+gravedigger+rumormonger | 13 | 0.34 | 1.21 | – | +0.06 (1) | – | 0.0% | 66.7% | 3 |
| npc:archivist+clerk+dowserx2+psychologistx3+veteran | 20 | 0.32 | 1.54 | +0.29 (2) | +0.15 (1) | – | 66.7% | 66.7% | 4 |
| npc:dowser+rumormonger+seerx2 | 18 | 0.32 | 1.53 | – | – | −0.17 (3) | – | – | 6 |
| npc:dowser+rumormonger+seer | 30 | 0.31 | 1.54 | +0.24 (6) | +0.29 (2) | −0.17 (2) | 75.0% | 62.5% | 10 |
| npc:dowser+nightwatchx2+seerx2 | 25 | 0.31 | 1.14 | – | +0.44 (3) | −0.30 (5) | 0.0% | 41.1% | 6 |
| npc:dowserx2+nightwatch+seerx2 | 18 | 0.30 | 1.25 | +0.10 (2) | +0.07 (1) | – | 66.7% | 77.8% | 11 |
| npc:nightwatch+seerx2+surveyor | 29 | 0.30 | 2.34 | +0.24 (3) | +0.14 (9) | – | 25.0% | 43.1% | 2 |
| npc:dowser+lamplighterx3+nightwatchx3 | 24 | 0.30 | 1.99 | +0.20 (6) | +0.34 (1) | – | 85.7% | 69.0% | 9 |
| npc:dowser+nightwatchx3+psychologist+surveyor | 16 | 0.30 | 0.74 | – | – | −0.56 (3) | – | – | 5 |
| npc:dowser+lamplighterx3+surveyor | 26 | 0.30 | 1.37 | +0.06 (1) | +0.09 (3) | – | 25.0% | 18.8% | 7 |
| npc:dowser+lamplighterx4+nightwatchx3+rumormonger | 12 | 0.29 | 1.50 | +0.14 (2) | +0.14 (1) | – | 66.7% | 66.7% | 4 |
| npc:dowser+rumormonger+seerx2+warden | 47 | 0.29 | 1.72 | +0.06 (2) | – | −0.06 (1) | 100.0% | 45.0% | 5 |
| npc:archivist+dowserx2+seerx3+surveyor | 12 | 0.29 | 0.91 | – | +0.59 (2) | −0.17 (4) | 0.0% | 66.7% | 3 |
| npc:dowser+gravedigger+rumormonger | 59 | 0.29 | 1.64 | +0.09 (1) | +0.10 (5) | −0.07 (1) | 16.7% | 5.6% | 25 |
| npc:dowserx4+nightwatch+rumormonger+seer | 30 | 0.28 | 0.59 | +0.36 (4) | +0.33 (2) | −0.48 (4) | 66.7% | 72.2% | 8 |
| npc:dowser+nightwatch+psychologistx2+surveyor | 14 | 0.28 | 0.62 | – | – | −0.61 (2) | – | – | 7 |
| npc:claim+clerk | 80 | 0.27 | 2.03 | +0.09 (14) | +0.09 (27) | −0.15 (2) | 34.1% | 28.3% | 17 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, passive, The Usual Sinners | 113.9 | 227.9 | 639.3 |

Slowest seeds: 320110 (10 NPCs passive_sinners, 639 s), 320745 (10 NPCs passive_sinners, 560 s), 320168 (10 NPCs passive_sinners, 528 s), 320129 (10 NPCs passive_sinners, 484 s), 320665 (10 NPCs passive_sinners, 459 s), 320789 (10 NPCs passive_sinners, 449 s), 320515 (10 NPCs passive_sinners, 447 s), 320041 (10 NPCs passive_sinners, 440 s), 320711 (10 NPCs passive_sinners, 435 s), 320176 (10 NPCs passive_sinners, 415 s), 320208 (10 NPCs passive_sinners, 412 s), 320796 (10 NPCs passive_sinners, 407 s), 320570 (10 NPCs passive_sinners, 406 s), 320277 (10 NPCs passive_sinners, 405 s), 320673 (10 NPCs passive_sinners, 389 s), 320516 (10 NPCs passive_sinners, 376 s), 320719 (10 NPCs passive_sinners, 374 s), 320486 (10 NPCs passive_sinners, 365 s), 320598 (10 NPCs passive_sinners, 364 s), 320761 (10 NPCs passive_sinners, 361 s)

