# Balance sweep report

Records: 499 games, 1 failed, 0 stuck (left out of the rates). Commit(s): `e41016a09e`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 499 | 65.5% (61.3%–69.6%) | 4.37 | 0.76 | 1.93 | 2.51 | 4.8% | 0.13 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 8.65 | 10.2% | 24.8% | 3.43 | 10.3% | 9.9% | 8.1% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=499)

- The Demon's host was executed.: 327 (65.5%)
- Only two townsfolk remain and the Demon still walks among them.: 123 (24.6%)
- No good soul remains.: 49 (9.8%)
- Demon evidence on the board: 99.6% of games; good win rate 65.4% of 497
- Demon evidence reachable: 75.8% of games; good win rate 63.5% of 378
- Neither: 0.4% of games; good win rate 100.0% of 2
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, bot insight 1.0

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| augur | 112 | 55.4% | 387 | 68.5% | -13.1 (-23.4 to -2.8) **\*** |
| clerk | 296 | 70.3% | 203 | 58.6% | +11.6 (+3.1 to +20.2) **\*** |
| chronicler | 100 | 57.0% | 399 | 67.7% | -10.7 (-21.4 to +0.1) |
| dowser | 190 | 72.1% | 309 | 61.5% | +10.6 (+2.2 to +19.0) **\*** |
| nightwatch | 167 | 72.5% | 332 | 62.0% | +10.4 (+1.9 to +19.0) **\*** |
| surveyor | 263 | 60.8% | 236 | 70.8% | -9.9 (-18.2 to -1.7) **\*** |
| martyr | 111 | 58.6% | 388 | 67.5% | -9.0 (-19.2 to +1.3) |
| confessor | 129 | 58.9% | 370 | 67.8% | -8.9 (-18.7 to +0.8) |
| rumormonger | 291 | 62.2% | 208 | 70.2% | -8.0 (-16.3 to +0.4) |
| registrar | 241 | 69.3% | 258 | 62.0% | +7.3 (-1.0 to +15.6) |
| warden | 137 | 70.8% | 362 | 63.5% | +7.3 (-1.8 to +16.4) |
| monitor | 122 | 70.5% | 377 | 63.9% | +6.6 (-2.9 to +16.0) |
| magistrate | 99 | 69.7% | 400 | 64.5% | +5.2 (-5.0 to +15.4) |
| executor | 83 | 61.4% | 416 | 66.3% | -4.9 (-16.3 to +6.5) |
| veteran | 114 | 68.4% | 385 | 64.7% | +3.7 (-6.0 to +13.5) |
| psychologist | 81 | 67.9% | 418 | 65.1% | +2.8 (-8.3 to +14.0) |
| archivist | 264 | 64.4% | 235 | 66.8% | -2.4 (-10.8 to +5.9) |
| medium | 159 | 64.2% | 340 | 66.2% | -2.0 (-11.0 to +7.0) |
| gravedigger | 182 | 64.3% | 317 | 66.2% | -2.0 (-10.7 to +6.7) |
| seer | 109 | 64.2% | 390 | 65.9% | -1.7 (-11.8 to +8.5) |
| lamplighter | 143 | 66.4% | 356 | 65.2% | +1.3 (-7.9 to +10.5) |
| sexton | 100 | 65.0% | 399 | 65.7% | -0.7 (-11.1 to +9.8) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| poisoner | 240 | 59.6% | 259 | 71.0% | -11.5 (-19.8 to -3.1) **\*** |
| changeling | 261 | 70.9% | 238 | 59.7% | +11.2 (+2.9 to +19.5) **\*** |
| revenant | 257 | 66.1% | 242 | 64.9% | +1.3 (-7.1 to +9.6) |
| scion | 240 | 65.0% | 259 | 66.0% | -1.0 (-9.4 to +7.3) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| ill_omened | 127 | 74.8% | 372 | 62.4% | +12.4 (+3.4 to +21.5) **\*** |
| delusional | 135 | 59.3% | 364 | 67.9% | -8.6 (-18.2 to +1.0) |
| unrequited | 111 | 61.3% | 388 | 66.8% | -5.5 (-15.7 to +4.7) |
| marked | 126 | 66.7% | 373 | 65.1% | +1.5 (-8.0 to +11.1) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 5 night-walkers | 85 | 69.4% | 414 | 64.7% | +4.7 (-6.1 to +15.5) |
| 4 night-walkers | 179 | 64.2% | 320 | 66.2% | -2.0 (-10.7 to +6.7) |
| 3 night-walkers | 235 | 65.1% | 264 | 65.9% | -0.8 (-9.2 to +7.6) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 296 | 3.7 | 7.1% | 9.1% | 94.6% |
| rumormonger | 291 | 3.5 | 7.9% | 11.3% | 94.2% |
| archivist | 264 | 3.3 | 9.5% | 11.0% | 93.9% |
| surveyor | 263 | 3.6 | 6.5% | 14.8% | 92.8% |
| registrar | 241 | 2.5 | 36.1% | 8.3% | 75.9% |
| dowser | 190 | 2.4 | 39.5% | 15.8% | 90.0% |
| gravedigger | 182 | 1.9 | 49.5% | 10.4% | 79.1% |
| nightwatch | 167 | 2.2 | 50.9% | 3.6% | 82.6% |
| medium | 159 | 2.5 | 30.8% | 10.1% | 80.5% |
| lamplighter | 143 | 2.4 | 28.7% | 9.8% | 78.3% |
| warden | 137 | 2.7 | 32.1% | 8.8% | 88.3% |
| confessor | 129 | 2.7 | 32.6% | 11.6% | 91.5% |
| monitor | 122 | 2.6 | 27.9% | 10.7% | 82.8% |
| veteran | 114 | 3.9 | 3.5% | 7.9% | 97.4% |
| augur | 112 | 2.5 | 40.2% | 8.9% | 76.8% |
| martyr | 111 | 2.8 | 12.6% | 10.8% | 87.4% |
| seer | 109 | 2.5 | 35.8% | 9.2% | 80.7% |
| sexton | 100 | 2.5 | 29.0% | 12.0% | 75.0% |
| chronicler | 100 | 3.0 | 18.0% | 16.0% | 77.0% |
| magistrate | 99 | 2.4 | 36.4% | 4.0% | 77.8% |
| executor | 83 | 2.3 | 33.7% | 10.8% | 80.7% |
| psychologist | 81 | 2.4 | 38.3% | 3.7% | 80.2% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 124 | 72 | 0.0% | 78.2% |
| surveyor | 110 | 19 | 2.7% | 64.5% |
| archivist | 95 | 23 | 3.2% | 61.1% |
| gravedigger | 89 | 22 | 2.2% | 61.8% |
| clerk | 87 | 21 | 3.4% | 66.7% |
| rumormonger | 87 | 16 | 9.2% | 70.1% |
| dowser | 84 | 26 | 0.0% | 73.8% |
| registrar | 75 | 16 | 1.3% | 74.7% |
| medium | 73 | 45 | 0.0% | 60.3% |
| nightwatch | 70 | 37 | 0.0% | 57.1% |
| magistrate | 67 | 14 | 0.0% | 59.7% |
| psychologist | 67 | 14 | 0.0% | 59.7% |
| executor | 66 | 17 | 0.0% | 54.5% |
| lamplighter | 65 | 43 | 0.0% | 56.9% |
| seer | 63 | 21 | 1.6% | 58.7% |
| warden | 61 | 52 | 1.6% | 67.2% |
| augur | 57 | 13 | 0.0% | 45.6% |
| chronicler | 52 | 17 | 0.0% | 67.3% |
| monitor | 38 | 10 | 0.0% | 63.2% |
| martyr | 20 | 0 | 0.0% | 75.0% |
| veteran | 10 | 0 | 0.0% | 70.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| clerk + demon | 296 | 70.3% | 203 | 58.6% | +11.6 (+3.1 to +20.2) |
| demon + poisoner | 240 | 59.6% | 259 | 71.0% | -11.5 (-19.8 to -3.1) |
| changeling + demon | 261 | 70.9% | 238 | 59.7% | +11.2 (+2.9 to +19.5) |

## Counters: evil's bluffs and Minions against the good roles dealt

Each size and player, with every Storyteller setting and build pooled. A deal played more than once counts once, as the average of its games. Pairs need 30 deals on each side. Listed: under a 1% chance of a gap this big if the pair did nothing, and for a bluff, as clearly apart from what the role does to evil's other bluffs. **\***: it holds up against the number of pairs compared (about 1 marked pair in 10 would be chance). An unmarked pair is a lead to check, not a finding. Every pair is in the summary JSON.

### 10 NPCs, bot insight 1.0

499 games of 499 deals.

**Evil's public bluff against a good role dealt: the bluffer hanged**

78 pairs compared; 0 listed, where chance alone would list about 0.8 at most; 0 marked.

**Evil's public bluff against a good role dealt: good won**

78 pairs compared; 0 listed, where chance alone would list about 0.8 at most; 0 marked.

**Minion against a good role dealt: good won**

88 pairs compared; 2 listed, where chance alone would list about 0.9 at most; 2 marked.

| Minion | Good role | Both dealt (deals) | Expected from each apart | Difference (95% CI) | Role alone (deals) | Minion alone (deals) |
|---|---|---|---|---|---|---|
| poisoner | nightwatch | 80.0% (70) | 44.7% | +35.3 (+17.8 to +52.7) **\*** | 67.0% (97) | 51.2% (170) |
| changeling | nightwatch | 68.2% (88) | 98.5% | -30.3 (-47.7 to -13.0) **\*** | 77.2% (79) | 72.3% (173) |

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|

## Watch list (Michael, Dec 13)

The items under "Watch in the next sweeps" in docs/balance_sweep.md, with the reference figure where there is one. Claim worth is the public record's (Evil.public_claim_value), the Warden kept apart. Records from before the watch are skipped.

### 10 NPCs, bot insight 1.0 (n=499)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 43 | 16.3% | – |
| One kill night survived | 306 | 37.6% | 36% |
| Two or more | 169 | 43.8% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 811 | 357 | 44.0% | 65% |
| Mid claim (worth 3) | 923 | 375 | 40.6% | 41% |
| Low claim (worth 2) | 357 | 122 | 34.2% | – |
| Claim worth nothing now (spent, Martyr, ...) | 2950 | 333 | 11.3% | – |
| The Warden | 173 | 67 | 38.7% | 22% |
| Never claimed | 3006 | 409 | 13.6% | 8% |

- Strong good claimants hanged: 71 of 601 (11.8%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.76 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 150, Minion 112, both 0, neither 119 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 380 (0.17 a day across the town; reference about 0.4). Good askers naming evil: 265 of 309 (85.8%) (reference 81%).
- Lookouts kept by the player (bot cells only): 1368; saw someone 939; saw the Demon 469.
- Vouches for a claim: 0.38 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.38 a game.
- Vouches caught (someone saw the subject out): 2, in 3 catches; lies about another rebutted at the meeting: 35.
- Readings about others doubted: 0.61 a game.
- Confronting a secret: 1.56 a game (576 honest answers, 201 evil denials, 0 admissions of the Mark). Lies: 29.73 a game, of which confrontation denials 0.40 a game.
- Evil alibi lies: 0.07 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 216 of 342 (63.2%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 1803 kill choices (44 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 136 of 1759 (7.7%), and to spare its Demon frame in 360 of 1759 (20.5%).
- Evil reworking a made-up reading: 54 of 3086 (1.7%) of the checked readings (3137 made up, 51 never checked). Of the rest: kept 2608, slipped through unnoticed 195, held back 223, told true instead 6. Lies that did little against the frame but were kept to shield a teammate: 7.
- "I lost the thread" in answer to a presented case: 34 of 15348 (0.2%) of fresh hearings ("that doesn't square with what I know": 75, apart).
- Spare the Delusional (smarter evil 3.1): evil took 36 kill candidates to be Delusional, 21 of 36 (58.3%) of them rightly; it saw through 21 of 345 (6.1%) of the real Delusional's candidacies. The spare changed the pick 11 times; 14 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 23 claimants poisoned (21 after a wrong poisoned reading, 2 after only true clears), declined 26, broke off 0. Kept poisoned 31 nights; of the 25 readings shared from them, 22 of 25 (88.0%) misled. Killed all the same while kept: 2.
- A failed kill's penalty lifted once its protector was gone: 7 candidacies; the Demon went back for them 3 times.
- Reading an unclaimed walker (smarter evil 3.5): 52 kill candidacies carried the walker bonus. Really a walking gift: 43 of 52 (82.7%); the Unrequited: 3; anything else: 6. The bonus changed the pick 12 times; 19 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 83 opportunities in 499 games (0.17 a game, 0.06 per evil soul); evil took 35 of 83 (42.2%). Told by gossip 21 times, at the meeting 33. Listeners noticed the swap 1 times (and an honest relay clashed 0 times).
- Contesting a relayed dead reading (Michael, Dec 21) in 499 games: evil answered a true relay 1 times (the town sided with the teller 2, the answer 2, neither 0). Evil had 1 chances to answer a true relay and took 1.
- Backing the Demon's walking claim (Michael, Dec 22) in 499 games: the Demon told the town a walking story in 66; a Minion had 25 nights it could back one and backed 5, telling the town of 2. Good souls caught it lying 0 times. In games with a backing the Demon was hanged in 2 and the backer in 3.
- A faked quiet night (Michael, Dec 22) in 499 games: evil held a Warden or Veteran bluff in 75, had 44 nights it could fake, and faked 18 (Warden 17, Veteran 1; 12 the Demon's own bluff). The bluffer claimed the gift in 18, was hanged within two days in 7, and evil won 8. The good's mean suspicion of the bluffer went 0.18 -> 0.24 from the fake to the end, and their trust 0.46 -> 0.29.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.180, good 0.135, evil/good 1.34× (target about 1.5×, #1106). Of all accusations: evil 1011 of 3079 (32.8%), good 1446 of 5316 (27.2%). Evil borrowed the town's reason: 1165; held its tongue: 1437.
- The Revenant as evil's frame (#1107): dealt in 257 game(s); evil switched to it in 257 of 257 (100.0%); hanged in 106, with its curse ready in 99; evil won 87 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 639 of 19090 (3.3%) of good votes (4050 carried the preference); in 276 of 499 (55.3%) games.

**Case reach by badge** (each listener's first hearing of a presented case)

| Badge | Hearings | Accept / partial / reject | Mean move toward the claim | Moved against | Cards push against | Voted on the target that day | Voted yes | Of those votes, near the line |
|---|---|---|---|---|---|---|---|---|
| strong | 1016 | 841 / 116 / 59 | +0.196 | 0.7% | 16.6% | 965 | 93.8% | 2.7% |
| damning | 27 | 16 / 10 / 1 | +0.150 | 0.0% | 14.8% | 26 | 100.0% | 0.0% |
| moderate | 1871 | 1148 / 446 / 277 | +0.122 | 1.7% | 9.0% | 1661 | 80.3% | 7.3% |
| weak | 3459 | 549 / 1381 / 1529 | +0.032 | 2.7% | 3.9% | 1968 | 56.2% | 13.4% |
| contradicts | 63 | 6 / 18 / 39 | +0.013 | 11.1% | 3.2% | 53 | 62.3% | 5.7% |
| ungraded | 2453 | 1113 / 164 / 1176 | +0.043 | 13.7% | 0.0% | 2427 | 81.1% | 5.6% |
| none | 1914 | 181 / 606 / 1127 | +0.021 | 4.9% | 2.0% | 1548 | 74.9% | 7.4% |

Near-the-line carry is a stand-in (no dry votes): of the listeners who voted on the case's target the same day, how many voted yes and how many sat within 0.05 of the line. It shows who was carried, not a before and after.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 117 | 523 | 4.47 |
| damning | 6 | 26 | 4.33 |
| moderate | 326 | 1295 | 3.97 |
| weak | 726 | 1924 | 2.65 |
| contradicts | 196 | 370 | 1.89 |
| none | 1878 | 3615 | 1.92 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| nightwatch | 292 | 12.3% | – |
| lamplighter | 290 | 33.8% | 14.9% |
| dowser | 261 | 37.9% | 27.4% |
| seer | 234 | 17.9% | 50.0% |
| gravedigger | 123 | 29.3% | – |
| surveyor | 111 | 25.2% | 50.0% |
| archivist | 96 | 0.0% | – |
| clerk | 89 | 3.4% | – |

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=499 games, 17021 good votes)

- Yes: 8030 (47.2%). Close: 1434 (8.4%). Pivotal: 2839 (16.7%); close and pivotal: 313 (1.8%).
- After a case about the nominee that day: 7273 votes, 5176 (71.2%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 7532 | 1382 |
| shared_execution_priority | 992 | 179 |
| prefers_block | 639 | 227 |
| town_pressure | 626 | 143 |
| player_votes_yes | 440 | 105 |
| self_nomination | 207 | 7 |
| revenant_curse | 106 | 25 |
| player_votes_no | 105 | 26 |
| ill_omened_cost | 38 | 12 |
| gravedigger_wants_hanging | 31 | 4 |
| trusts_nominee | 27 | 10 |
| resentment | 12 | 2 |
| distrusts_nominator | 10 | 9 |

## The belief model at the vote, and the killer's traces

For each good voter's ballot, the voter's chance that the nominee is evil as the judge weighs it and as the voter acts on it (after the acting squash, the badge lift and the player's words), from the refresh the vote read (tools/sweep_taps.gd). Killer traces: each searched kill scene's place-trace left by the killer, and whether the town could see that the killer fits it (their work, or a haunt the player had learned by the end; a passing walker's trace is left out).

### 10 NPCs, bot insight 1.0 (n=499 games, 16715 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.032, mean size 0.045. On opposite sides of even odds: 973 (5.8%), the acting value the higher in 66.
- On evil nominees (9663 ballots): judge 0.691, acting 0.651.
- On good nominees (7052 ballots): judge 0.446, acting 0.423.
- Searched killer place-traces: 1466. The killer's match visible to the town: 929 (63.4%); only through a haunt no card shows: 537 (36.6%); no match at all: 0 (0.0%).

## Where rapport, credibility and NPC trust come from

Every change to the three values, by the event that made it (sim/value_tally.gd). Share of movement is the source's absolute change over the value's total; a source at 40% or more is flagged dominant, under 1% near zero. Bot and passive cells are separate: a passive player does almost nothing, so its rapport and credibility rows show the town's own drift, not "no effect". Credibility moves only at dawn, toward the track record's target; "track record: <kind>" is each kind of claim's exact share of that move, beside the pull toward the middle, the declaration offset and the clamp.

### 10 NPCs, bot insight 1.0 (n=499 games)

**Rapport (NPCs' trust in the player):** per game, net +0.512, total movement 1.947.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| the Demonologist nominated me | 20.8% | 2.70 | -0.1500 | -0.4051 |  |
| a civil conversation with the Demonologist | 17.5% | 8.52 | +0.0400 | +0.3405 |  |
| the Demonologist voted to hang me | 8.3% | 2.02 | -0.0800 | -0.1618 |  |
| the Demonologist voted to spare me | 8.0% | 3.91 | +0.0399 | +0.1559 |  |
| time softens past slights | 5.8% | 5.11 | +0.0220 | +0.1124 |  |
| the Demonologist spared <someone>, whom I trust | 5.1% | 1.66 | +0.0599 | +0.0991 |  |
| the Demonologist spared me | 4.3% | 0.56 | +0.1496 | +0.0833 |  |
| the presented reports support the argument | 4.2% | 4.05 | +0.0200 | +0.0809 |  |
| the Demonologist was proven right about <someone> | 3.8% | 0.64 | +0.1144 | +0.0733 |  |
| the Demonologist kept their word | 2.8% | 1.20 | +0.0446 | +0.0536 |  |
| the Demonologist overruled my nomination | 2.3% | 0.56 | -0.0811 | -0.0455 |  |
| shared their gift with the Demonologist | 2.2% | 1.41 | +0.0300 | +0.0423 |  |
| the Demonologist warded their door | 2.0% | 0.77 | +0.0499 | +0.0386 |  |
| the Demonologist agreed with me | 1.4% | 1.33 | +0.0200 | +0.0265 |  |
| the Demonologist offered to watch over me tonight | 1.3% | 0.81 | +0.0300 | +0.0243 |  |
| the Demonologist offered to keep watch for me tonight | 1.1% | 0.75 | +0.0300 | +0.0224 |  |
| pressed with # questions today | 1.1% | 0.51 | -0.0404 | -0.0207 |  |
| the Demonologist disagreed with me | 1.1% | 0.68 | -0.0300 | -0.0205 |  |
| the Demonologist's ward stopped the Demon at my door | 1.0% | 0.10 | +0.2000 | +0.0196 |  |
| the Demonologist took stock of <someone> as I do | 0.8% | 0.82 | +0.0200 | +0.0164 | near zero |
| grief: the Demonologist nominated <someone> | 0.8% | 0.09 | -0.1764 | -0.0152 | near zero |
| apology: the Demonologist voted to hang me | 0.7% | 0.36 | +0.0388 | +0.0138 | near zero |
| the Demonologist took stock of <someone> otherwise | 0.6% | 0.40 | -0.0300 | -0.0121 | near zero |
| the Demonologist padded a case with thin circumstantial smears | 0.6% | 1.45 | -0.0076 | -0.0110 | near zero |
| grief: the Demonologist voted to hang <someone> | 0.5% | 0.09 | -0.1178 | -0.0104 | near zero |
| apology: the Demonologist nominated me | 0.4% | 0.20 | +0.0375 | +0.0076 | near zero |
| apology: the Demonologist disagreed with me | 0.3% | 0.42 | +0.0150 | +0.0063 | near zero |
| pressed again before the town about night #, when they were home | 0.2% | 0.11 | -0.0370 | -0.0040 | near zero |
| apology: the Demonologist overruled my nomination | 0.2% | 0.10 | +0.0390 | +0.0040 | near zero |
| apology: pressed with # questions today | 0.2% | 0.15 | +0.0203 | +0.0031 | near zero |
| the Demonologist broke my confidence at the meeting | 0.2% | 0.02 | -0.1683 | -0.0030 | near zero |
| the Demonologist backed hanging <someone>, an innocent friend | 0.1% | 0.05 | -0.0600 | -0.0028 | near zero |
| the Demonologist broke their word | 0.1% | 0.02 | -0.0800 | -0.0019 | near zero |
| apology: grief: the Demonologist voted to hang <someone> | 0.1% | 0.03 | +0.0429 | +0.0015 | near zero |
| the presented reports argue against the claim | 0.1% | 0.07 | -0.0200 | -0.0014 | near zero |
| the Demonologist spared <someone>, whom I suspect | 0.1% | 0.01 | -0.1000 | -0.0012 | near zero |
| apology: grief: the Demonologist nominated <someone> | 0.0% | 0.02 | +0.0490 | +0.0009 | near zero |
| apology: the Demonologist took stock of <someone> otherwise | 0.0% | 0.05 | +0.0150 | +0.0008 | near zero |
| the Demonologist pressed me before the town without cause | 0.0% | 0.02 | -0.0300 | -0.0006 | near zero |
| the Demonologist kept my secret today | 0.0% | 0.02 | +0.0290 | +0.0006 | near zero |
| the Demonologist pressed me with evidence | 0.0% | 0.01 | -0.0574 | -0.0006 | near zero |
| apology: the Demonologist broke their word | 0.0% | 0.01 | +0.0400 | +0.0003 | near zero |
| apology: the Demonologist backed hanging <someone>, an innocent friend | 0.0% | 0.01 | +0.0300 | +0.0002 | near zero |
| apology: pressed again before the town about night #, when they were home | 0.0% | 0.01 | +0.0208 | +0.0002 | near zero |
| apology: the Demonologist broke my confidence at the meeting | 0.0% | 0.00 | +0.0518 | +0.0002 | near zero |
| apology: the Demonologist spared <someone>, whom I suspect | 0.0% | 0.00 | +0.0500 | +0.0002 | near zero |
| apology: the Demonologist pressed me with evidence | 0.0% | 0.01 | +0.0179 | +0.0002 | near zero |
| apology: the Demonologist pressed me before the town without cause | 0.0% | 0.00 | +0.0150 | +0.0000 | near zero |

**Credibility (the player's track record):** per game, net +0.212, total movement 0.795.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| track record: nomination | 22.6% | 6.83 | +0.0191 | +0.1303 |  |
| track record: voted to hang | 20.2% | 9.51 | +0.0081 | +0.0768 |  |
| pull toward the middle | 19.6% | 9.60 | -0.0089 | -0.0851 |  |
| track record: presented case | 18.9% | 6.97 | -0.0026 | -0.0182 |  |
| track record: direct claim (accuse or defend) | 7.5% | 2.92 | +0.0135 | +0.0392 |  |
| track record: scorched sigil | 4.2% | 0.79 | +0.0429 | +0.0337 |  |
| track record: bare nomination | 4.2% | 1.58 | +0.0139 | +0.0220 |  |
| track record: took stock at the meeting | 1.1% | 0.61 | +0.0113 | +0.0068 |  |
| track record: answered a question | 0.9% | 0.58 | +0.0048 | +0.0028 | near zero |
| track record: said in conversation | 0.7% | 0.28 | +0.0140 | +0.0040 | near zero |

**NPCs' trust in each other:** per game, net -2.130, total movement 10.179.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| voted to hang me | 20.6% | 21.63 | -0.0971 | -2.0995 |  |
| agreement | 17.4% | 88.54 | +0.0200 | +1.7699 |  |
| nominated me | 13.5% | 6.12 | -0.2246 | -1.3752 |  |
| accused me | 12.9% | 13.54 | -0.0973 | -1.3167 |  |
| voted to spare me | 8.1% | 27.44 | +0.0300 | +0.8223 |  |
| accused me (sighting) | 5.8% | 1.79 | -0.3295 | -0.5897 |  |
| reading confirmed (moderate) | 4.5% | 5.78 | +0.0792 | +0.4579 |  |
| reading confirmed (known) | 3.5% | 2.38 | +0.1476 | +0.3521 |  |
| private share (gossip bond) | 3.4% | 17.50 | +0.0183 | +0.3211 |  |
| accused me (reading) | 3.0% | 0.98 | -0.3131 | -0.3062 |  |
| reading confirmed (small) | 1.9% | 4.87 | +0.0399 | +0.1947 |  |
| reading about others clashed with mine | 1.8% | 0.59 | -0.3127 | -0.1855 |  |
| hid an unrequited love | 1.8% | 0.64 | -0.2818 | -0.1796 |  |
| caught lying about another | 0.7% | 0.16 | -0.4295 | -0.0706 | near zero |
| confided in (listener) | 0.5% | 0.66 | +0.0797 | +0.0522 | near zero |
| confided in (teller) | 0.3% | 0.66 | +0.0400 | +0.0262 | near zero |
| grief: nominated a friend | 0.1% | 0.12 | -0.1146 | -0.0138 | near zero |
| warden save (warden) | 0.1% | 0.09 | +0.0906 | +0.0085 | near zero |
| warden save (saved) | 0.1% | 0.07 | +0.0780 | +0.0055 | near zero |
| warden save (withdrawn) | 0.0% | 0.02 | -0.1000 | -0.0016 | near zero |
| warden save (doubted) | 0.0% | 0.02 | -0.0472 | -0.0011 | near zero |
| passed on a dead soul's reading that clashed with what they told me | 0.0% | 0.00 | -0.5320 | -0.0011 | near zero |

## Marked watch

- Games with Marked dealt: 126; with an evil Marked claim: 36.
- (a) The real holder was never hanged: 30 of 36 games with an evil Marked claim; 105 of 126 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 1 | — | 0 | 1 | 1 |
| Minion | 1 | -0.201 | 1 | 0 | 0 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (499 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 9141 | 0.47 | 3.97 | +0.50 (1343) | +0.35 (1829) | −0.41 (1081) | 42.3% | 32.8% | 1386 |
| gravedigger | 7079 | 0.30 | 4.44 | +0.18 (371) | +0.16 (697) | −0.19 (794) | 34.7% | 33.8% | 3035 |
| monitor | 4379 | 0.29 | 4.65 | +0.27 (408) | +0.22 (812) | −0.17 (502) | 33.4% | 32.4% | 1027 |
| archivist | 47012 | 0.28 | 8.65 | +0.61 (2157) | +0.56 (4295) | −0.18 (9448) | 33.4% | 34.9% | 12228 |
| chronicler | 6577 | 0.27 | 3.28 | +0.31 (562) | +0.25 (793) | −0.21 (463) | 41.5% | 36.6% | 3016 |
| veteran | 1850 | 0.25 | 2.46 | +0.39 (182) | +0.35 (97) | −0.19 (200) | 65.2% | 45.8% | 761 |
| rumormonger | 49743 | 0.24 | 5.64 | +0.14 (9568) | +0.13 (15398) | −0.38 (2124) | 38.3% | 35.6% | 12304 |
| martyr | 2546 | 0.23 | 2.56 | – | – | −0.16 (453) | – | – | 1013 |
| augur | 937 | 0.22 | 1.99 | +0.15 (77) | +0.29 (113) | −0.15 (60) | 40.5% | 36.3% | 434 |
| surveyor | 40082 | 0.22 | 5.20 | +0.23 (4850) | +0.21 (8010) | −0.18 (4797) | 37.7% | 34.0% | 9992 |
| magistrate | 3626 | 0.21 | 2.45 | +0.22 (316) | +0.14 (721) | −0.23 (356) | 30.5% | 30.8% | 1353 |
| secret_claim | 17507 | 0.21 | 5.85 | – | – | −0.12 (3451) | – | – | 5872 |
| alibi | 237 | 0.19 | 0.82 | +0.08 (4) | +0.08 (8) | −0.20 (64) | 33.3% | 35.7% | 5 |
| confessor | 52 | 0.19 | 1.03 | +0.12 (8) | +0.12 (28) | −0.63 (4) | 22.2% | 28.6% | 6 |
| claim | 6405 | 0.16 | 5.67 | +0.17 (1) | – | −0.23 (154) | 100.0% | 100.0% | 305 |
| nightwatch | 315 | 0.16 | 1.34 | +0.33 (31) | +0.23 (39) | −0.11 (53) | 44.3% | 34.2% | 0 |
| gift_hint | 4464 | 0.14 | 0.41 | +0.06 (852) | +0.06 (1682) | – | 33.6% | 32.7% | 663 |
| psychologist | 1591 | 0.13 | 0.93 | +0.31 (76) | +0.34 (77) | −0.11 (123) | 49.7% | 36.9% | 488 |
| sighting | 327 | 0.13 | 0.86 | +0.16 (25) | +0.14 (21) | −0.08 (61) | 54.3% | 34.5% | 2 |
| clerk | 26652 | 0.12 | 4.96 | +0.07 (4014) | +0.07 (6957) | −0.21 (1683) | 36.6% | 33.8% | 5008 |
| seer | 2229 | 0.11 | 3.75 | +0.09 (215) | +0.10 (591) | −0.09 (372) | 26.7% | 34.0% | 239 |
| refusal | 18 | 0.10 | 0.15 | – | – | – | – | – | 0 |
| registrar | 735 | 0.08 | 0.90 | +0.17 (9) | +0.10 (38) | −0.53 (12) | 19.1% | 33.1% | 50 |
| trace | 33 | 0.08 | 0.24 | +0.12 (4) | +0.08 (9) | −0.06 (4) | 30.8% | 37.1% | 5 |
| executor | 980 | 0.07 | 1.08 | – | – | – | – | – | 24 |
| sexton | 23 | 0.06 | 0.08 | – | – | – | – | – | 0 |
| lamplighter | 12 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 6249 | 0.47 | 3.97 | +0.50 (904) | +0.36 (1344) | −0.41 (709) | 40.2% | 31.9% | 946 |
| gravedigger | 4559 | 0.30 | 4.42 | +0.18 (220) | +0.16 (447) | −0.19 (443) | 33.0% | 32.4% | 2131 |
| chronicler | 3780 | 0.28 | 3.28 | +0.31 (289) | +0.25 (404) | −0.22 (218) | 41.7% | 35.5% | 1889 |
| monitor | 3326 | 0.28 | 4.65 | +0.26 (318) | +0.20 (660) | −0.17 (363) | 32.5% | 30.9% | 790 |
| archivist | 18242 | 0.27 | 8.65 | +0.61 (634) | +0.52 (1421) | −0.17 (3106) | 30.9% | 33.5% | 6453 |
| veteran | 1018 | 0.25 | 2.46 | +0.42 (76) | +0.34 (47) | −0.20 (99) | 61.8% | 49.0% | 504 |
| rumormonger | 18705 | 0.25 | 5.64 | +0.15 (2950) | +0.14 (4876) | −0.36 (700) | 37.7% | 35.3% | 6396 |
| martyr | 1258 | 0.23 | 2.52 | – | – | −0.16 (183) | – | – | 589 |
| augur | 487 | 0.22 | 1.84 | +0.18 (33) | +0.26 (47) | −0.14 (24) | 41.2% | 35.0% | 257 |
| surveyor | 15057 | 0.21 | 4.76 | +0.22 (1482) | +0.20 (2634) | −0.18 (1530) | 36.0% | 33.1% | 5257 |
| magistrate | 2791 | 0.20 | 2.35 | +0.23 (241) | +0.15 (547) | −0.21 (254) | 30.6% | 29.8% | 1059 |
| secret_claim | 8406 | 0.20 | 5.67 | – | – | −0.12 (1400) | – | – | 3466 |
| alibi | 234 | 0.19 | 0.82 | +0.08 (4) | +0.08 (8) | −0.20 (64) | 33.3% | 35.7% | 5 |
| confessor | 52 | 0.19 | 1.03 | +0.12 (8) | +0.12 (28) | −0.63 (4) | 22.2% | 28.6% | 6 |
| claim | 2749 | 0.16 | 5.64 | +0.17 (1) | – | −0.20 (81) | 100.0% | 100.0% | 223 |
| nightwatch | 315 | 0.16 | 1.34 | +0.33 (31) | +0.23 (39) | −0.11 (53) | 44.3% | 34.2% | 0 |
| psychologist | 975 | 0.14 | 0.93 | +0.37 (37) | +0.34 (55) | −0.11 (74) | 40.2% | 31.7% | 351 |
| gift_hint | 1694 | 0.13 | 0.41 | +0.06 (285) | +0.06 (557) | – | 33.8% | 33.5% | 384 |
| sighting | 327 | 0.13 | 0.86 | +0.16 (25) | +0.14 (21) | −0.08 (61) | 54.3% | 34.5% | 2 |
| clerk | 8730 | 0.12 | 4.37 | +0.08 (1052) | +0.08 (1934) | −0.21 (518) | 35.2% | 33.6% | 2319 |
| seer | 1762 | 0.11 | 3.75 | +0.09 (175) | +0.11 (489) | −0.09 (289) | 26.4% | 33.4% | 139 |
| refusal | 18 | 0.10 | 0.15 | – | – | – | – | – | 0 |
| trace | 33 | 0.08 | 0.24 | +0.12 (4) | +0.08 (9) | −0.06 (4) | 30.8% | 37.1% | 5 |
| registrar | 482 | 0.08 | 0.90 | +0.21 (5) | +0.10 (17) | −0.52 (5) | 22.7% | 31.3% | 26 |
| executor | 432 | 0.07 | 0.94 | – | – | – | – | – | 13 |
| sexton | 14 | 0.06 | 0.08 | – | – | – | – | – | 0 |
| lamplighter | 12 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 41.4% / 38.1% (6233) | – | 23.2% / 24.3% (1593) | – | 23.9% of 1834 | 27.2% of 959 | 995 (−0.66) / 225 (+0.30) | 274 (−0.29) / 195 (+1.12) |
| archivist | 43.6% / 37.3% (1401) | 0.0% / 38.5% (89) | 4.1% / 23.3% (565) | – | 35.2% of 6042 | 30.8% of 2367 | 433 (−0.14) / 121 (+0.38) | 127 (−0.12) / 137 (+0.42) |
| surveyor | 45.6% / 37.7% (2747) | 30.3% / 33.8% (66) | 16.0% / 23.5% (1303) | – | 30.3% of 3342 | 31.9% of 1338 | 497 (−0.06) / 12 (+0.38) | 226 (−0.06) / 27 (+0.71) |
| clerk | 44.8% / 37.5% (1848) | 23.3% / 34.6% (202) | 18.9% / 25.8% (936) | – | 16.6% of 1100 | 46.5% of 544 | 996 (−0.06) / 138 (+0.22) | 360 (−0.07) / 88 (+0.36) |
| secret_claim | – | – | – | – | 43.3% of 1331 | 31.4% of 2625 | 0 / 368 (+0.62) | 0 / 616 (+0.96) |
| dowser | 48.0% / 33.8% (1605) | 18.8% / 36.4% (101) | 21.0% / 25.1% (542) | – | 22.5% of 2269 | 29.8% of 447 | 141 (−0.20) / 12 (+0.16) | 28 (−0.07) / 13 (+0.93) |
| gravedigger | 49.0% / 47.4% (306) | 33.9% / 33.9% (56) | 16.7% / 17.0% (305) | – | 32.6% of 838 | 30.9% of 498 | 158 (−0.10) / 29 (+1.81) | 146 (−0.10) / 46 (+1.47) |
| chronicler | 47.4% / 39.5% (439) | – | 31.9% / 28.6% (254) | – | 30.1% of 478 | 21.8% of 339 | 187 (−0.44) / 30 (+0.23) | 109 (−0.37) / 55 (+0.58) |
| monitor | 40.7% / 36.2% (616) | 8.3% / 34.6% (24) | 19.2% / 21.0% (338) | – | 36.3% of 813 | 21.9% of 270 | 171 (−0.86) / 135 (+0.49) | 62 (−0.63) / 71 (+1.16) |
| magistrate | 43.4% / 36.0% (362) | 33.3% / 40.9% (12) | 19.3% / 24.0% (414) | – | 29.1% of 477 | 37.8% of 267 | 80 (−0.11) / 7 (+0.17) | 62 (−0.07) / 19 (+0.28) |
| claim | – | – | 100.0% / 100.0% (1) | – | 52.9% of 70 | 29.9% of 147 | 38 (−0.07) / 1472 (+0.13) | 74 (−0.07) / 724 (+0.22) |
| seer | 35.0% / 35.4% (452) | 23.3% / 36.6% (73) | 0.0% / 24.9% (139) | – | 36.9% of 639 | 32.4% of 74 | 124 (−0.17) / 15 (+0.16) | 2 (−0.06) / 26 (+0.25) |
| gift_hint | 43.7% / 43.6% (341) | – | 27.1% / 26.6% (501) | – | – | – | 236 (−0.32) / 0 | 226 (−0.32) / 0 |
| martyr | – | – | – | – | 33.6% of 470 | 42.9% of 14 | 6 (−0.07) / 102 (+0.62) | 0 / 4 (+0.66) |
| veteran | 61.8% / 49.0% (123) | – | – | – | 31.5% of 314 | – | 14 (−0.12) / 63 (+0.32) | – |
| psychologist | 65.5% / 42.8% (55) | 100.0% / 40.0% (1) | 0.0% / 14.5% (36) | – | 33.9% of 165 | 20.2% of 84 | 95 (−0.11) / 7 (+0.09) | 157 (−0.08) / 13 (+0.24) |
| augur | 61.8% / 50.3% (34) | 100.0% / 50.0% (1) | 24.4% / 23.0% (45) | – | 36.4% of 44 | 17.1% of 35 | 19 (−0.55) / 6 (+0.28) | 26 (−0.40) / 14 (+0.43) |
| registrar | 22.7% / 31.3% (22) | – | – | – | 80.0% of 5 | 25.0% of 4 | 309 (−0.07) / 0 | 98 (−0.07) / 0 |
| executor | – | – | – | – | – | – | 235 (−0.06) / 0 | 173 (−0.06) / 0 |
| sighting | 53.3% / 34.5% (45) | 100.0% / 33.3% (1) | – | – | 31.1% of 161 | 22.2% of 36 | 0 / 48 (+0.16) | 0 / 27 (+0.27) |
| nightwatch | 45.3% / 35.0% (64) | – | 33.3% / 25.0% (6) | – | 28.9% of 166 | 11.6% of 43 | 21 (−0.24) / 6 (+0.36) | 6 (−0.25) / 3 (+0.06) |
| alibi | 33.3% / 35.7% (12) | – | – | – | 29.5% of 207 | – | 0 / 0 | – |
| confessor | – | – | 22.2% / 28.6% (36) | – | – | 66.7% of 6 | – | 4 (−0.15) / 0 |
| trace | – | – | – | 30.8% / 37.1% (13) | – | – | – | – |
| refusal | – | – | – | – | – | – | 0 / 1 (+0.15) | 0 / 17 (+0.10) |
| sexton | – | – | – | – | – | – | 12 (−0.06) / 0 | 2 (−0.06) / 0 |
| lamplighter | – | – | – | – | – | – | 7 (−0.06) / 0 | 5 (−0.06) / 0 |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibix3+lamplighterx3+nightwatchx3+sightingx8+tracex2 | 18 | 2.92 | 5.85 | – | – | −3.88 (2) | – | – | 5 |
| core:alibix4+archivist+chronicler+confessorx2+lamplighterx3+nightwatchx4+own_face+registrarx4+rumormonger+sightingx5+surveyor+trace | 17 | 2.62 | 6.70 | – | – | – | – | – | 2 |
| item:alibix2+lamplighterx3+nightwatchx3+refusal+sightingx5+trace | 18 | 2.39 | 5.15 | – | – | – | – | – | 3 |
| item:alibix4+nightwatchx3+sightingx6+tracex2 | 18 | 2.28 | 4.67 | – | – | – | – | – | 4 |
| item:alibix7+nightwatchx2+refusal+sightingx9 | 27 | 2.27 | 4.21 | – | – | – | – | – | 6 |
| item:alibi+confessor+lamplighterx2+nightwatchx2+own_face+sighting | 18 | 2.14 | 3.53 | – | – | – | – | – | 2 |
| item:alibix5+confessor+nightwatchx3+own_facex2+sightingx8+trace | 18 | 2.14 | 5.45 | – | – | – | – | – | 2 |
| item:alibix6+nightwatchx2+sightingx6 | 18 | 2.12 | 3.81 | – | – | – | – | – | 2 |
| item:alibi+confessorx2+nightwatchx3+own_face+refusalx2+sightingx7+trace | 25 | 2.11 | 4.38 | – | – | – | – | – | 5 |
| item:alibix4+nightwatchx2+sightingx5+warden | 16 | 2.09 | 3.96 | +0.45 (1) | – | −0.44 (2) | 100.0% | 66.7% | 0 |
| item:alibix4+confessorx2+lamplighterx3+nightwatchx4+own_face+sightingx5+trace | 17 | 2.09 | 5.50 | – | – | −1.56 (2) | – | – | 2 |
| item:alibix3+lamplighterx4+nightwatchx3+own_face+refusalx2+sightingx7+trace | 18 | 2.04 | 4.15 | – | – | – | – | – | 2 |
| item:alibix4+confessorx3+lamplighterx3+own_face+sightingx6 | 18 | 2.00 | 4.85 | – | – | −2.74 (2) | – | – | 4 |
| item:alibi+nightwatchx2+own_face+refusal+sightingx5 | 18 | 1.99 | 5.02 | +1.78 (2) | – | −1.62 (1) | 100.0% | 37.5% | 2 |
| item:alibix3+nightwatchx3+own_face+sightingx5 | 18 | 1.94 | 4.41 | – | – | −1.58 (2) | – | – | 0 |
| item:alibix7+nightwatchx3+sightingx9+trace | 18 | 1.92 | 4.60 | – | – | – | – | – | 3 |
| item:alibix5+confessorx2+refusalx2+sightingx7+trace+warden | 17 | 1.86 | 5.28 | – | – | – | – | – | 2 |
| item:alibix3+lamplighterx3+nightwatchx2+sightingx4 | 18 | 1.85 | 3.58 | – | – | −1.88 (2) | – | – | 2 |
| item:alibix2+lamplighterx3+nightwatchx3+refusal+sightingx2 | 18 | 1.84 | 3.32 | – | – | −2.10 (4) | – | – | 5 |
| item:alibix3+lamplighterx3+nightwatchx3+sightingx6+trace | 27 | 1.83 | 4.99 | – | – | −0.23 (1) | – | – | 3 |
| item:alibix4+lamplighterx2+nightwatchx2+own_facex2+sightingx2+trace | 16 | 1.80 | 5.57 | – | +1.03 (2) | −2.28 (4) | 0.0% | 50.0% | 2 |
| item:alibix5+nightwatchx3+sightingx6+trace | 18 | 1.79 | 4.81 | – | – | −1.95 (1) | – | – | 3 |
| item:alibix3+confessorx2+nightwatchx3+refusalx2+sightingx10+trace | 18 | 1.78 | 4.50 | – | – | −1.57 (2) | – | – | 2 |
| item:alibi+nightwatchx2+own_face+refusal+sightingx12+trace | 18 | 1.76 | 5.06 | – | – | – | – | – | 4 |
| item:alibix3+confessor+nightwatchx3+own_facex2+sightingx8+trace | 17 | 1.74 | 4.85 | – | – | – | – | – | 2 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:alibi+archivist+dowser+executorx2+rumormonger+seer+sighting+trace | 15 | 0.68 | 2.18 | – | +0.20 (2) | −1.26 (4) | 0.0% | 58.3% | 0 |
| player:claim+contextx3+seer+sighting+trace | 10 | 0.53 | 1.43 | +0.06 (1) | +0.06 (1) | – | 50.0% | 30.9% | 0 |
| npc:gravediggerx2+rumormonger | 18 | 0.50 | 2.14 | +1.27 (3) | +0.06 (1) | – | 75.0% | 87.5% | 9 |
| npc:archivist+augurx3+registrar | 19 | 0.43 | 1.33 | – | +0.08 (1) | – | 0.0% | 0.0% | 10 |
| player:alibi+claim+nightwatch+refusalx2+sighting | 13 | 0.43 | 0.53 | – | – | – | – | – | 0 |
| npc:psychologistx4+registrarx5+rumormonger+surveyor | 11 | 0.43 | 1.93 | – | – | −0.28 (1) | – | – | 5 |
| npc:lamplighterx2+nightwatchx2+rumormonger | 41 | 0.39 | 2.86 | +0.22 (3) | +0.20 (4) | −0.09 (1) | 42.9% | 29.8% | 4 |
| npc:clerk+confessorx3+magistratex2+registrarx2 | 11 | 0.36 | 0.81 | – | – | −0.62 (2) | – | – | 5 |
| player:alibi+contextx6+nightwatch+registrar+tracex2 | 12 | 0.34 | 0.63 | – | +0.07 (1) | – | 0.0% | 25.0% | 0 |
| npc:confessor+dowser+evening+locationx2+seerx2+surveyor | 14 | 0.32 | 1.55 | – | – | – | – | – | 8 |
| player:archivist+refusalx2 | 12 | 0.32 | 0.61 | – | – | −0.10 (1) | – | – | 2 |
| player:claim+contextx3+refusal+sighting+trace | 13 | 0.29 | 0.36 | – | – | – | – | – | 0 |
| npc:archivist+dowserx2+rumormonger+seer | 28 | 0.29 | 1.03 | +0.83 (2) | +0.07 (2) | – | 50.0% | 16.7% | 8 |
| player:contextx3+dowser+registrar+trace | 20 | 0.28 | 1.11 | +0.18 (3) | +0.28 (1) | – | 75.0% | 31.2% | 7 |
| npc:clerk+dowser+rumormonger+seer | 31 | 0.27 | 1.68 | – | +0.09 (4) | – | 0.0% | 0.0% | 13 |
| npc:dowserx2+executor+surveyor | 15 | 0.26 | 0.48 | – | – | −0.34 (2) | – | – | 6 |
| npc:dowser+rumormonger+sighting+trace | 22 | 0.26 | 1.28 | +0.09 (1) | +0.06 (2) | −0.06 (1) | 33.3% | 20.0% | 5 |
| npc:archivist+magistrate | 33 | 0.26 | 2.04 | – | +0.71 (4) | −0.07 (2) | 0.0% | 0.0% | 11 |
| npc:dowser+location+rumormonger+sighting | 13 | 0.25 | 0.49 | +0.24 (2) | +0.06 (1) | – | 66.7% | 25.0% | 2 |
| npc:archivist+nightwatchx2+rumormonger+surveyor | 39 | 0.25 | 1.36 | +0.42 (7) | +0.12 (4) | −0.30 (1) | 63.6% | 45.2% | 4 |
| npc:archivist+chronicler+confessor+lamplighterx4+refusalx3+rumormonger+seer | 15 | 0.24 | 1.00 | – | – | – | – | – | 4 |
| npc:dowserx3+rumormonger+seer | 22 | 0.24 | 1.31 | +0.24 (3) | +0.13 (1) | – | 75.0% | 29.2% | 3 |
| npc:confessorx2+dowser+nightwatch | 45 | 0.24 | 1.14 | – | +0.10 (4) | −0.67 (6) | 0.0% | 22.5% | 12 |
| npc:nightwatch+psychologist+sighting | 55 | 0.24 | 1.07 | +0.11 (1) | – | −0.05 (1) | 100.0% | 25.0% | 19 |
| npc:archivist+gravedigger+locationx2+registrar+rumormonger+seerx2+surveyor+trace | 12 | 0.24 | 1.21 | – | – | −0.14 (1) | – | – | 3 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 1 — seeds 100343 (timeout)
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 336.1 | 662.2 | 1552.0 |

Slowest seeds: 100465 (10 NPCs bot, 1552 s), 100210 (10 NPCs bot, 1295 s), 100189 (10 NPCs bot, 1245 s), 100146 (10 NPCs bot, 1131 s), 100315 (10 NPCs bot, 1112 s), 100463 (10 NPCs bot, 1093 s), 100011 (10 NPCs bot, 1066 s), 100323 (10 NPCs bot, 1054 s), 100157 (10 NPCs bot, 1028 s), 100316 (10 NPCs bot, 991 s), 100497 (10 NPCs bot, 988 s), 100213 (10 NPCs bot, 987 s), 100117 (10 NPCs bot, 942 s), 100314 (10 NPCs bot, 928 s), 100201 (10 NPCs bot, 924 s), 100319 (10 NPCs bot, 912 s), 100225 (10 NPCs bot, 890 s), 100139 (10 NPCs bot, 883 s), 100128 (10 NPCs bot, 877 s), 100344 (10 NPCs bot, 874 s)

