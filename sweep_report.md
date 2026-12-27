# Balance sweep report

Records: 850 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `cf50c05411`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, passive, demon forced, maniac forced | 850 | 43.2% (39.9%–46.5%) | 4.83 | 1.04 | 1.50 | 2.77 | 3.3% | 0.16 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, passive, demon forced, maniac forced | 10.89 | 9.8% | 36.3% | 5.25 | 19.9% | 19.4% | 16.7% |

### End reasons and solvability

**10 NPCs, passive, demon forced, maniac forced** (n=850)

- The Demon's host was executed.: 367 (43.2%)
- Only two townsfolk remain and the Demon still walks among them.: 277 (32.6%)
- No good soul remains.: 206 (24.2%)
- Demon evidence on the board: 66.9% of games; good win rate 49.7% of 569
- Demon evidence reachable: 99.9% of games; good win rate 43.1% of 849
- Neither: 0.1% of games; good win rate 100.0% of 1
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, passive, demon forced, maniac forced

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 256 | 54.3% | 594 | 38.4% | +15.9 (+8.7 to +23.2) **\*** |
| dowser | 347 | 52.2% | 503 | 37.0% | +15.2 (+8.4 to +21.9) **\*** |
| registrar | 434 | 36.6% | 416 | 50.0% | -13.4 (-20.0 to -6.8) **\*** |
| medium | 271 | 35.8% | 579 | 46.6% | -10.8 (-17.8 to -3.8) **\*** |
| lamplighter | 266 | 38.3% | 584 | 45.4% | -7.0 (-14.1 to +0.1) |
| psychologist | 187 | 38.0% | 663 | 44.6% | -6.7 (-14.6 to +1.2) |
| veteran | 207 | 47.8% | 643 | 41.7% | +6.1 (-1.7 to +13.9) |
| sexton | 195 | 47.2% | 655 | 42.0% | +5.2 (-2.8 to +13.2) |
| clerk | 507 | 41.2% | 343 | 46.1% | -4.8 (-11.6 to +2.0) |
| seer | 396 | 45.2% | 454 | 41.4% | +3.8 (-2.9 to +10.5) |
| monitor | 253 | 45.5% | 597 | 42.2% | +3.2 (-4.1 to +10.5) |
| martyr | 201 | 40.8% | 649 | 43.9% | -3.1 (-10.9 to +4.7) |
| surveyor | 472 | 42.4% | 378 | 44.2% | -1.8 (-8.5 to +4.9) |
| gravedigger | 342 | 42.1% | 508 | 43.9% | -1.8 (-8.6 to +5.0) |
| magistrate | 205 | 44.4% | 645 | 42.8% | +1.6 (-6.2 to +9.4) |
| archivist | 458 | 43.7% | 392 | 42.6% | +1.1 (-5.6 to +7.7) |
| rumormonger | 507 | 42.8% | 343 | 43.7% | -0.9 (-7.7 to +5.9) |
| warden | 235 | 42.6% | 615 | 43.4% | -0.9 (-8.3 to +6.6) |
| chronicler | 211 | 43.6% | 639 | 43.0% | +0.6 (-7.1 to +8.3) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling | 292 | 54.1% | 558 | 37.5% | +16.7 (+9.7 to +23.6) **\*** |
| revenant | 262 | 34.0% | 588 | 47.3% | -13.3 (-20.3 to -6.3) **\*** |
| poisoner | 296 | 40.5% | 554 | 44.6% | -4.0 (-11.0 to +2.9) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| unrequited | 230 | 46.1% | 620 | 42.1% | +4.0 (-3.5 to +11.5) |
| delusional | 224 | 41.5% | 626 | 43.8% | -2.3 (-9.8 to +5.3) |
| marked | 207 | 42.0% | 643 | 43.5% | -1.5 (-9.3 to +6.2) |
| ill_omened | 189 | 42.9% | 661 | 43.3% | -0.4 (-8.4 to +7.6) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 5 night-walkers | 332 | 48.5% | 518 | 39.8% | +8.7 (+1.9 to +15.6) **\*** |
| 4 night-walkers | 332 | 40.1% | 518 | 45.2% | -5.1 (-11.9 to +1.7) |
| 3 night-walkers | 186 | 39.2% | 664 | 44.3% | -5.0 (-13.0 to +2.9) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 507 | 3.6 | 13.4% | 19.1% | 92.9% |
| clerk | 507 | 3.8 | 11.6% | 18.5% | 94.9% |
| surveyor | 472 | 3.9 | 11.7% | 18.2% | 93.2% |
| archivist | 458 | 3.6 | 12.2% | 15.9% | 93.7% |
| registrar | 434 | 2.6 | 39.6% | 12.2% | 76.3% |
| seer | 396 | 2.6 | 41.4% | 8.6% | 80.8% |
| dowser | 347 | 2.5 | 40.6% | 12.4% | 85.9% |
| gravedigger | 342 | 2.5 | 41.5% | 10.8% | 83.9% |
| medium | 271 | 2.9 | 28.0% | 19.6% | 83.4% |
| lamplighter | 266 | 2.8 | 30.5% | 14.3% | 82.3% |
| nightwatch | 256 | 2.4 | 45.3% | 6.6% | 82.4% |
| monitor | 253 | 2.8 | 33.6% | 9.5% | 79.4% |
| warden | 235 | 2.7 | 35.3% | 11.9% | 83.4% |
| chronicler | 211 | 3.1 | 23.2% | 14.7% | 71.6% |
| veteran | 207 | 4.5 | 4.3% | 19.3% | 92.8% |
| magistrate | 205 | 2.8 | 30.2% | 13.2% | 82.4% |
| martyr | 201 | 3.3 | 16.9% | 11.9% | 85.6% |
| sexton | 195 | 2.8 | 29.7% | 17.9% | 73.8% |
| psychologist | 187 | 2.9 | 32.6% | 10.2% | 79.1% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| nightwatch | 254 | 133 | 0.8% | 41.7% |
| medium | 223 | 127 | 0.9% | 52.0% |
| archivist | 183 | 36 | 5.5% | 45.4% |
| surveyor | 168 | 38 | 7.1% | 47.0% |
| rumormonger | 165 | 42 | 7.9% | 54.5% |
| clerk | 163 | 24 | 8.6% | 54.6% |
| lamplighter | 163 | 95 | 0.0% | 59.5% |
| seer | 152 | 32 | 2.0% | 38.8% |
| dowser | 149 | 33 | 2.0% | 51.7% |
| warden | 144 | 126 | 0.0% | 50.7% |
| registrar | 143 | 32 | 2.1% | 69.9% |
| gravedigger | 132 | 39 | 4.5% | 47.0% |
| magistrate | 114 | 24 | 0.0% | 44.7% |
| psychologist | 108 | 20 | 1.9% | 42.6% |
| chronicler | 96 | 26 | 0.0% | 58.3% |
| monitor | 86 | 16 | 1.2% | 45.3% |
| martyr | 39 | 3 | 10.3% | 53.8% |
| veteran | 18 | 2 | 5.6% | 44.4% |
| sexton | 11 | 0 | 0.0% | 81.8% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling + demon | 292 | 54.1% | 558 | 37.5% | +16.7 (+9.7 to +23.6) |
| changeling + maniac | 292 | 54.1% | 558 | 37.5% | +16.7 (+9.7 to +23.6) |
| demon + nightwatch | 256 | 54.3% | 594 | 38.4% | +15.9 (+8.7 to +23.2) |
| maniac + nightwatch | 256 | 54.3% | 594 | 38.4% | +15.9 (+8.7 to +23.2) |
| demon + dowser | 347 | 52.2% | 503 | 37.0% | +15.2 (+8.4 to +21.9) |
| dowser + maniac | 347 | 52.2% | 503 | 37.0% | +15.2 (+8.4 to +21.9) |
| registrar + surveyor | 232 | 33.2% | 618 | 46.9% | -13.7 (-21.0 to -6.5) |
| demon + registrar | 434 | 36.6% | 416 | 50.0% | -13.4 (-20.0 to -6.8) |
| maniac + registrar | 434 | 36.6% | 416 | 50.0% | -13.4 (-20.0 to -6.8) |
| demon + revenant | 262 | 34.0% | 588 | 47.3% | -13.3 (-20.3 to -6.3) |
| maniac + revenant | 262 | 34.0% | 588 | 47.3% | -13.3 (-20.3 to -6.3) |
| clerk + registrar | 266 | 35.0% | 584 | 46.9% | -12.0 (-19.0 to -4.9) |
| dowser + rumormonger | 213 | 51.6% | 637 | 40.3% | +11.3 (+3.6 to +19.0) |
| demon + medium | 271 | 35.8% | 579 | 46.6% | -10.8 (-17.8 to -3.8) |
| maniac + medium | 271 | 35.8% | 579 | 46.6% | -10.8 (-17.8 to -3.8) |

## Counters: evil's bluffs and Minions against the good roles dealt

Each size and player, with every Storyteller setting and build pooled. A deal played more than once counts once, as the average of its games. Pairs need 30 deals on each side. Listed: under a 1% chance of a gap this big if the pair did nothing, and for a bluff, as clearly apart from what the role does to evil's other bluffs. **\***: it holds up against the number of pairs compared (about 1 marked pair in 10 would be chance). An unmarked pair is a lead to check, not a finding. Every pair is in the summary JSON.

### 10 NPCs, passive, demon forced, maniac forced

850 games of 850 deals.

**Evil's public bluff against a good role dealt: the bluffer hanged**

256 pairs compared; 2 listed, where chance alone would list about 2.6 at most; 2 marked.

| Bluff | Good role | Hanged with it (deals) | Without it (deals) | Difference (95% CI) | The role's difference over other bluffs |
|---|---|---|---|---|---|
| nightwatch | lamplighter | 55.8% (95) | 32.9% (158) | +22.9 (+10.6 to +35.1) **\*** | -7.5 |
| medium | veteran | 72.0% (50) | 46.2% (173) | +25.8 (+10.3 to +41.2) **\*** | +0.7 |

**Evil's public bluff against a good role dealt: good won**

256 pairs compared; 0 listed, where chance alone would list about 2.6 at most; 0 marked.

**Minion against a good role dealt: good won**

57 pairs compared; 0 listed, where chance alone would list about 0.6 at most; 0 marked.

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|

## Watch list (Michael, Dec 13)

The items under "Watch in the next sweeps" in docs/balance_sweep.md, with the reference figure where there is one. Claim worth is the public record's (Evil.public_claim_value), the Warden kept apart. Records from before the watch are skipped.

### 10 NPCs, passive, demon forced, maniac forced (n=850)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 43 | 16.3% | – |
| One kill night survived | 428 | 32.5% | 36% |
| Two or more | 291 | 50.9% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 1238 | 538 | 43.5% | 65% |
| Mid claim (worth 3) | 1341 | 529 | 39.4% | 41% |
| Low claim (worth 2) | 1519 | 521 | 34.3% | – |
| Claim worth nothing now (spent, Martyr, ...) | 6043 | 899 | 14.9% | – |
| The Warden | 267 | 123 | 46.1% | 22% |
| Never claimed | 5409 | 771 | 14.3% | 8% |

- Strong good claimants hanged: 94 of 829 (11.3%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 1.04 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 315, Minion 412, both 0, neither 156 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.60 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.36 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 74.
- Readings about others doubted: 0.80 a game.
- Confronting a secret: 2.08 a game (1166 honest answers, 599 evil denials, 0 admissions of the Mark). Lies: 21.52 a game, of which confrontation denials 0.70 a game.
- Evil alibi lies: 0.01 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 384 of 599 (64.1%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 3543 kill choices (79 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 251 of 3464 (7.2%), and to spare its Demon frame in 612 of 3464 (17.7%).
- Evil reworking a made-up reading: 133 of 6171 (2.2%) of the checked readings (6176 made up, 5 never checked). Of the rest: kept 5346, slipped through unnoticed 389, held back 286, told true instead 17. Lies that did little against the frame but were kept to shield a teammate: 28.
- "I lost the thread": no presented cases heard in this cell.
- Spare the Delusional (smarter evil 3.1): evil took 71 kill candidates to be Delusional, 50 of 71 (70.4%) of them rightly; it saw through 50 of 600 (8.3%) of the real Delusional's candidacies. The spare changed the pick 24 times; 22 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 54 claimants poisoned (43 after a wrong poisoned reading, 11 after only true clears), declined 44, broke off 3. Kept poisoned 84 nights; of the 70 readings shared from them, 63 of 70 (90.0%) misled. Killed all the same while kept: 11.
- A failed kill's penalty lifted once its protector was gone: 18 candidacies; the Demon went back for them 8 times.
- Reading an unclaimed walker (smarter evil 3.5): 81 kill candidacies carried the walker bonus. Really a walking gift: 57 of 81 (70.4%); the Unrequited: 11; anything else: 13. The bonus changed the pick 16 times; 31 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 154 opportunities in 850 games (0.18 a game, 0.06 per evil soul); evil took 81 of 154 (52.6%). Told by gossip 45 times, at the meeting 76. Listeners noticed the swap 1 times (and an honest relay clashed 0 times).
- Contesting a relayed dead reading (Michael, Dec 21) in 850 games: evil answered a true relay 1 times (the town sided with the teller 2, the answer 4, neither 0). Evil had 1 chances to answer a true relay and took 1.
- Backing the Demon's walking claim (Michael, Dec 22) in 850 games: the Demon told the town a walking story in 132; a Minion had 5 nights it could back one and backed 4, telling the town of 2. Good souls caught it lying 0 times. In games with a backing the Demon was hanged in 0 and the backer in 1.
- A faked quiet night (Michael, Dec 22) in 850 games: evil held a Warden or Veteran bluff in 165, had 15 nights it could fake, and faked 6 (Warden 5, Veteran 1; 5 the Demon's own bluff). The bluffer claimed the gift in 6, was hanged within two days in 2, and evil won 2. The good's mean suspicion of the bluffer went 0.06 -> 0.30 from the fake to the end, and their trust 0.53 -> 0.22.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.188, good 0.126, evil/good 1.49× (target about 1.5×, #1106). Of all accusations: evil 2033 of 6432 (31.6%), good 2407 of 9778 (24.6%). Evil borrowed the town's reason: 1693; held its tongue: 2463.
- The Revenant as evil's frame (#1107): dealt in 262 game(s); evil switched to it in 262 of 262 (100.0%); hanged in 151, with its curse ready in 145; evil won 173 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 861 of 38975 (2.2%) of good votes (6147 carried the preference); in 425 of 850 (50.0%) games.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 491 | 2236 | 4.55 |
| damning | 46 | 178 | 3.87 |
| moderate | 1232 | 4571 | 3.71 |
| weak | 2315 | 5859 | 2.53 |
| contradicts | 342 | 655 | 1.92 |
| none | 4828 | 9834 | 2.04 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| nightwatch | 1165 | 13.5% | – |
| lamplighter | 695 | 31.1% | 14.5% |
| seer | 656 | 16.6% | 50.0% |
| dowser | 550 | 34.0% | 27.9% |
| archivist | 190 | 0.0% | – |
| gravedigger | 180 | 48.9% | – |
| surveyor | 174 | 24.7% | 50.0% |
| clerk | 164 | 1.8% | – |

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, passive, demon forced, maniac forced (n=850 games, 34229 good votes)

- Yes: 14223 (41.6%). Close: 3248 (9.5%). Pivotal: 5861 (17.1%); close and pivotal: 601 (1.8%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 14112 | 3380 |
| shared_execution_priority | 2380 | 381 |
| town_pressure | 1612 | 380 |
| prefers_block | 861 | 195 |
| player_votes_no | 775 | 183 |
| self_nomination | 517 | 13 |
| gravedigger_wants_hanging | 152 | 13 |
| revenant_curse | 139 | 13 |
| ill_omened_cost | 66 | 16 |
| trusts_nominee | 39 | 16 |
| resentment | 13 | 5 |
| distrusts_nominator | 4 | 2 |

## The belief model at the vote, and the killer's traces

For each good voter's ballot, the voter's chance that the nominee is evil as the judge weighs it and as the voter acts on it (after the acting squash, the badge lift and the player's words), from the refresh the vote read (tools/sweep_taps.gd). Killer traces: each searched kill scene's place-trace left by the killer, and whether the town could see that the killer fits it (their work, or a haunt the player had learned by the end; a passing walker's trace is left out).

### 10 NPCs, passive, demon forced, maniac forced (n=850 games, 33519 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.035, mean size 0.048. On opposite sides of even odds: 2197 (6.6%), the acting value the higher in 73.
- On evil nominees (18355 ballots): judge 0.696, acting 0.647.
- On good nominees (15164 ballots): judge 0.422, acting 0.403.

## Where rapport, credibility and NPC trust come from

Every change to the three values, by the event that made it (sim/value_tally.gd). Share of movement is the source's absolute change over the value's total; a source at 40% or more is flagged dominant, under 1% near zero. Bot and passive cells are separate: a passive player does almost nothing, so its rapport and credibility rows show the town's own drift, not "no effect". Credibility moves only at dawn, toward the track record's target; "track record: <kind>" is each kind of claim's exact share of that move, beside the pull toward the middle, the declaration offset and the clamp.

### 10 NPCs, passive, demon forced, maniac forced (n=850 games)

**Rapport (NPCs' trust in the player):** per game, net +0.435, total movement 0.435.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| the Demonologist voted to spare me | 100.0% | 10.89 | +0.0400 | +0.4355 | dominant |

**Credibility (the player's track record):** no changes recorded.

**NPCs' trust in each other:** per game, net -3.352, total movement 11.360.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| voted to hang me | 19.7% | 23.32 | -0.0961 | -2.2401 |  |
| nominated me | 19.3% | 9.92 | -0.2207 | -2.1888 |  |
| agreement | 16.4% | 93.47 | +0.0200 | +1.8686 |  |
| accused me | 13.0% | 15.33 | -0.0966 | -1.4814 |  |
| voted to spare me | 9.4% | 35.76 | +0.0300 | +1.0716 |  |
| accused me (sighting) | 4.7% | 1.57 | -0.3381 | -0.5311 |  |
| accused me (reading) | 3.6% | 1.30 | -0.3149 | -0.4102 |  |
| private share (gossip bond) | 3.3% | 18.62 | +0.0184 | +0.3421 |  |
| reading confirmed (known) | 2.1% | 1.64 | +0.1480 | +0.2425 |  |
| reading about others clashed with mine | 2.0% | 0.78 | -0.2848 | -0.2228 |  |
| reading confirmed (moderate) | 1.9% | 2.67 | +0.0798 | +0.2127 |  |
| hid an unrequited love | 1.6% | 0.69 | -0.2708 | -0.1870 |  |
| reading confirmed (small) | 1.4% | 4.07 | +0.0400 | +0.1624 |  |
| caught lying about another | 0.5% | 0.13 | -0.3999 | -0.0513 | near zero |
| confided in (listener) | 0.4% | 0.63 | +0.0799 | +0.0504 | near zero |
| grief: nominated a friend | 0.2% | 0.25 | -0.1136 | -0.0281 | near zero |
| confided in (teller) | 0.2% | 0.63 | +0.0400 | +0.0252 | near zero |
| warden save (warden) | 0.1% | 0.09 | +0.0934 | +0.0081 | near zero |
| warden save (saved) | 0.0% | 0.06 | +0.0811 | +0.0052 | near zero |
| passed on a dead soul's reading that clashed with what they told me | 0.0% | 0.00 | -0.2945 | -0.0003 | near zero |

## Marked watch

- Games with Marked dealt: 207; with an evil Marked claim: 64.
- (a) The real holder was never hanged: 58 of 64 games with an evil Marked claim; 183 of 207 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 0 | — | 0 | 0 | 0 |
| Minion | 3 | -0.098 | 1 | 2 | 3 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (850 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 14965 | 0.49 | 5.18 | +0.55 (2501) | +0.39 (2765) | −0.36 (1813) | 47.5% | 35.1% | 2004 |
| gravedigger | 11427 | 0.28 | 4.25 | +0.19 (873) | +0.17 (1221) | −0.18 (1042) | 41.7% | 41.7% | 5179 |
| archivist | 87814 | 0.28 | 8.11 | +0.59 (4502) | +0.53 (8101) | −0.18 (18230) | 35.7% | 36.9% | 22261 |
| monitor | 9991 | 0.28 | 4.32 | +0.23 (1259) | +0.18 (2250) | −0.22 (1082) | 35.9% | 35.0% | 2065 |
| chronicler | 14212 | 0.28 | 4.55 | +0.28 (1462) | +0.24 (1515) | −0.20 (1199) | 49.1% | 41.7% | 6139 |
| veteran | 5157 | 0.26 | 2.46 | +0.42 (460) | +0.37 (285) | −0.23 (746) | 61.7% | 46.7% | 1947 |
| rumormonger | 89828 | 0.25 | 5.65 | +0.14 (18181) | +0.14 (26907) | −0.39 (4669) | 40.3% | 37.9% | 20946 |
| warden | 31 | 0.25 | 1.82 | +0.12 (9) | +0.12 (10) | – | 47.4% | 40.9% | 3 |
| martyr | 2954 | 0.22 | 2.92 | – | – | −0.15 (515) | – | – | 1162 |
| surveyor | 74518 | 0.22 | 5.56 | +0.25 (9765) | +0.21 (13703) | −0.17 (9354) | 41.6% | 36.8% | 18186 |
| secret_claim | 27354 | 0.21 | 5.79 | – | – | −0.12 (5280) | – | – | 9333 |
| claim | 13179 | 0.20 | 5.65 | – | – | −0.21 (633) | – | – | 1117 |
| magistrate | 8559 | 0.20 | 2.60 | +0.27 (748) | +0.15 (1184) | −0.19 (1124) | 38.7% | 37.0% | 2992 |
| alibi | 789 | 0.18 | 0.98 | +0.10 (72) | +0.09 (111) | −0.20 (160) | 39.3% | 36.5% | 53 |
| sighting | 1183 | 0.18 | 5.00 | +0.24 (77) | +0.14 (129) | −0.13 (194) | 37.4% | 32.7% | 35 |
| psychologist | 3270 | 0.15 | 2.13 | +0.46 (64) | +0.32 (187) | −0.11 (334) | 25.5% | 33.7% | 1003 |
| clerk | 48409 | 0.12 | 5.64 | +0.07 (7712) | +0.07 (12384) | −0.21 (3121) | 38.4% | 35.3% | 9016 |
| registrar | 1626 | 0.12 | 4.57 | +0.24 (37) | +0.21 (62) | −0.29 (49) | 37.4% | 39.6% | 116 |
| seer | 7777 | 0.12 | 3.61 | +0.14 (811) | +0.13 (1915) | −0.09 (1109) | 29.8% | 35.2% | 1025 |
| nightwatch | 1318 | 0.11 | 1.26 | +0.12 (162) | +0.10 (362) | −0.11 (191) | 30.9% | 31.3% | 3 |
| sexton | 50 | 0.06 | 0.08 | – | – | – | – | – | 0 |
| lamplighter | 30 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 9962 | 0.50 | 4.36 | +0.56 (1624) | +0.40 (1989) | −0.37 (1221) | 44.9% | 34.0% | 1236 |
| gravedigger | 7513 | 0.29 | 4.25 | +0.19 (554) | +0.17 (790) | −0.19 (592) | 41.2% | 41.2% | 3629 |
| warden | 15 | 0.29 | 1.82 | +0.15 (3) | +0.15 (3) | – | 50.0% | 42.9% | 3 |
| chronicler | 7620 | 0.28 | 4.40 | +0.30 (751) | +0.25 (698) | −0.22 (589) | 51.8% | 43.3% | 3597 |
| monitor | 8023 | 0.28 | 4.32 | +0.23 (997) | +0.18 (1887) | −0.23 (878) | 34.6% | 34.6% | 1643 |
| archivist | 33275 | 0.27 | 6.88 | +0.57 (1479) | +0.51 (2627) | −0.18 (6075) | 36.0% | 37.5% | 11556 |
| rumormonger | 33115 | 0.25 | 5.30 | +0.15 (5850) | +0.14 (8102) | −0.37 (1584) | 41.9% | 39.2% | 10725 |
| veteran | 2562 | 0.25 | 2.44 | +0.44 (209) | +0.38 (117) | −0.23 (325) | 64.1% | 49.9% | 1185 |
| surveyor | 26684 | 0.23 | 5.32 | +0.25 (2975) | +0.21 (4063) | −0.18 (3056) | 42.3% | 38.2% | 9136 |
| martyr | 1439 | 0.22 | 2.92 | – | – | −0.16 (213) | – | – | 651 |
| magistrate | 6797 | 0.20 | 2.60 | +0.28 (606) | +0.15 (982) | −0.19 (885) | 38.2% | 36.9% | 2384 |
| secret_claim | 12492 | 0.20 | 5.47 | – | – | −0.11 (2079) | – | – | 5347 |
| claim | 5406 | 0.19 | 5.40 | – | – | −0.18 (277) | – | – | 670 |
| alibi | 730 | 0.18 | 0.98 | +0.10 (66) | +0.09 (105) | −0.21 (145) | 38.6% | 36.1% | 49 |
| sighting | 1142 | 0.18 | 5.00 | +0.23 (69) | +0.14 (126) | −0.13 (191) | 35.4% | 32.2% | 33 |
| psychologist | 2002 | 0.16 | 1.93 | +0.38 (43) | +0.31 (118) | −0.11 (193) | 26.7% | 35.0% | 699 |
| clerk | 15965 | 0.13 | 5.03 | +0.08 (2192) | +0.07 (3483) | −0.21 (974) | 38.6% | 35.9% | 4177 |
| registrar | 1058 | 0.11 | 3.07 | +0.21 (17) | +0.20 (44) | −0.31 (39) | 27.9% | 35.5% | 80 |
| seer | 5493 | 0.11 | 3.46 | +0.14 (551) | +0.13 (1340) | −0.08 (825) | 29.1% | 33.6% | 625 |
| nightwatch | 1294 | 0.11 | 1.26 | +0.12 (162) | +0.10 (359) | −0.11 (185) | 31.1% | 31.2% | 3 |
| sexton | 23 | 0.06 | 0.08 | – | – | – | – | – | 0 |
| lamplighter | 30 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| archivist | 49.2% / 41.5% (2975) | 0.0% / 39.3% (62) | 1.3% / 26.3% (1069) | – | 37.8% of 11132 | 36.1% of 4651 | 835 (−0.15) / 122 (+0.44) | 249 (−0.10) / 206 (+0.52) |
| rumormonger | 45.8% / 41.9% (11169) | – | 26.5% / 28.6% (2783) | – | 27.4% of 3536 | 32.6% of 1888 | 1720 (−0.63) / 452 (+0.33) | 477 (−0.29) / 365 (+1.30) |
| surveyor | 51.6% / 42.3% (4982) | 18.6% / 35.8% (172) | 19.6% / 27.8% (1884) | – | 33.2% of 6187 | 34.8% of 2341 | 1057 (−0.06) / 27 (+0.17) | 410 (−0.06) / 37 (+1.47) |
| clerk | 48.2% / 39.7% (3640) | 34.1% / 40.7% (367) | 18.6% / 26.7% (1668) | – | 15.0% of 2075 | 50.6% of 1054 | 1620 (−0.06) / 231 (+0.22) | 650 (−0.07) / 163 (+0.52) |
| secret_claim | – | – | – | – | 47.5% of 1514 | 32.7% of 4156 | 0 / 443 (+0.58) | 0 / 1032 (+0.92) |
| dowser | 50.7% / 36.3% (2672) | 40.1% / 38.5% (147) | 26.4% / 25.3% (794) | – | 24.7% of 3565 | 24.7% of 945 | 201 (−0.16) / 40 (+0.26) | 43 (−0.07) / 21 (+1.82) |
| monitor | 40.7% / 39.5% (1746) | 50.0% / 37.9% (116) | 22.3% / 25.7% (1022) | – | 37.0% of 1679 | 32.2% of 687 | 425 (−0.81) / 214 (+0.43) | 236 (−0.72) / 90 (+0.68) |
| chronicler | 58.7% / 48.9% (939) | – | 39.2% / 33.0% (510) | – | 36.1% of 1054 | 28.0% of 744 | 356 (−0.47) / 69 (+0.23) | 213 (−0.34) / 138 (+1.11) |
| gravedigger | 54.9% / 54.8% (770) | – | 22.8% / 23.0% (574) | – | 31.6% of 1314 | 29.5% of 553 | 327 (−0.11) / 17 (+0.90) | 233 (−0.10) / 66 (+0.98) |
| magistrate | 51.4% / 43.8% (803) | 17.9% / 37.7% (28) | 24.8% / 29.5% (757) | – | 36.6% of 1656 | 36.8% of 691 | 211 (−0.10) / 15 (+0.37) | 183 (−0.08) / 17 (+0.35) |
| seer | 38.3% / 37.2% (1309) | 49.0% / 38.2% (98) | 0.4% / 23.1% (484) | – | 34.0% of 2058 | 29.3% of 242 | 315 (−0.16) / 83 (+0.16) | 22 (−0.16) / 102 (+0.12) |
| claim | – | – | – | – | 53.8% of 262 | 30.3% of 429 | 30 (−0.07) / 2629 (+0.13) | 34 (−0.07) / 1336 (+0.31) |
| veteran | 65.7% / 50.7% (318) | – | 0.0% / 20.4% (8) | – | 38.2% of 832 | 43.8% of 16 | 33 (−0.15) / 165 (+0.31) | 0 / 5 (+0.23) |
| psychologist | 62.5% / 46.6% (64) | – | 3.1% / 27.4% (97) | – | 35.9% of 309 | 30.3% of 241 | 257 (−0.10) / 6 (+0.08) | 262 (−0.09) / 31 (+0.31) |
| martyr | – | – | – | – | 34.3% of 493 | 29.2% of 72 | 15 (−0.06) / 103 (+0.62) | 0 / 18 (+0.46) |
| nightwatch | 32.5% / 35.0% (323) | 0.0% / 35.4% (2) | 29.1% / 25.0% (196) | – | 35.6% of 430 | 15.6% of 167 | 81 (−0.17) / 4 (+0.38) | 71 (−0.12) / 0 |
| sighting | 41.5% / 35.6% (130) | 100.0% / 33.3% (1) | 21.9% / 25.2% (64) | – | 31.5% of 492 | 24.0% of 150 | 9 (−0.86) / 182 (+0.22) | 8 (−1.22) / 67 (+0.35) |
| registrar | 66.7% / 55.8% (15) | – | 15.2% / 28.9% (46) | – | 53.3% of 15 | 44.9% of 69 | 565 (−0.07) / 2 (+0.29) | 236 (−0.07) / 14 (+0.64) |
| alibi | 38.6% / 36.1% (171) | – | – | – | 28.6% of 490 | – | 0 / 0 | – |
| lamplighter | – | – | – | – | – | – | 17 (−0.06) / 0 | 13 (−0.06) / 0 |
| sexton | – | – | – | – | – | – | 21 (−0.06) / 0 | 2 (−0.06) / 0 |
| warden | 50.0% / 42.9% (6) | – | – | – | 0.0% of 1 | – | 4 (−0.18) / 1 (+0.05) | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| core:alibix4+archivist+chronicler+clerk+dowserx3+lamplighterx2+monitorx3+nightwatchx4+rumormonger+seerx4+sightingx6+wardenx3 | 18 | 4.22 | 7.99 | – | – | – | – | – | 0 |
| core:alibix3+archivist+chronicler+clerk+dowserx3+lamplighterx2+monitorx2+nightwatchx3+rumormonger+seerx3+sightingx4+wardenx2 | 18 | 3.52 | 6.98 | – | – | – | – | – | 0 |
| item:alibix3+lamplighterx2+nightwatchx3+own_face+sightingx4 | 18 | 2.72 | 4.30 | – | – | −2.73 (1) | – | – | 4 |
| item:alibix5+nightwatchx3+sightingx8+warden | 23 | 2.65 | 5.94 | – | – | – | – | – | 3 |
| item:alibix3+nightwatchx2+sightingx4+wardenx2 | 24 | 2.61 | 6.33 | – | – | – | – | – | 10 |
| item:alibix5+lamplighterx2+nightwatchx4+sightingx4 | 18 | 2.52 | 4.67 | – | – | – | – | – | 4 |
| item:alibix6+lamplighterx3+nightwatchx3+sightingx2 | 18 | 2.49 | 5.44 | – | – | – | – | – | 2 |
| item:alibix4+nightwatchx4+own_face+sightingx6+warden | 18 | 2.32 | 4.30 | – | – | – | – | – | 2 |
| item:alibix5+lamplighterx2+nightwatchx4+own_face+sightingx5 | 17 | 2.24 | 5.03 | – | – | −0.91 (1) | – | – | 6 |
| item:alibix3+nightwatchx4+own_face+sightingx5+warden | 18 | 2.20 | 4.57 | – | – | – | – | – | 3 |
| item:alibix4+nightwatchx3+sightingx9+warden | 17 | 2.17 | 6.02 | – | – | – | – | – | 4 |
| item:alibi+lamplighterx2+nightwatchx2+own_face+sightingx5 | 18 | 2.14 | 4.92 | +1.07 (2) | – | – | 100.0% | 29.2% | 0 |
| item:alibix3+lamplighterx4+nightwatchx3+sightingx6 | 18 | 2.12 | 5.09 | – | – | −0.39 (2) | – | – | 4 |
| item:alibix4+nightwatchx4+sightingx11+wardenx2 | 18 | 2.11 | 4.39 | – | – | – | – | – | 3 |
| item:alibix4+nightwatchx4+own_face+sightingx5+warden | 27 | 2.11 | 5.09 | – | – | −1.36 (1) | – | – | 3 |
| item:alibix5+lamplighterx3+nightwatchx5+own_face+sightingx5 | 16 | 2.10 | 4.81 | – | – | −4.55 (1) | – | – | 5 |
| item:alibix4+lamplighterx2+nightwatchx4+sightingx6+wardenx3 | 27 | 2.08 | 3.83 | – | – | −2.30 (3) | – | – | 2 |
| item:alibix8+lamplighterx3+nightwatchx2+sightingx11 | 18 | 2.01 | 3.03 | – | – | – | – | – | 2 |
| item:alibix6+nightwatchx5+own_face+sightingx8 | 17 | 2.00 | 4.79 | – | – | – | – | – | 4 |
| item:alibix4+lamplighterx2+nightwatchx4+sightingx5 | 18 | 1.97 | 4.70 | – | – | – | – | – | 4 |
| item:alibix6+lamplighterx4+nightwatchx4+sightingx4 | 18 | 1.97 | 5.06 | – | – | – | – | – | 2 |
| core:alibix6+chronicler+claimx2+clerkx2+dowserx2+magistratex3+nightwatchx4+registrarx3+rumormonger+sightingx6 | 18 | 1.95 | 6.90 | – | – | – | – | – | 0 |
| item:alibix4+lamplighterx3+nightwatchx4+own_face+sightingx4 | 18 | 1.94 | 4.95 | – | – | −3.47 (1) | – | – | 3 |
| core:alibix5+archivist+gravedigger+monitorx3+nightwatchx2+own_face+registrarx2+rumormonger+seerx3+sightingx3+surveyor | 18 | 1.92 | 3.89 | – | – | – | – | – | 2 |
| core:alibi+archivist+dowserx2+lamplighterx2+monitorx2+nightwatchx4+own_face+registrarx4+rumormonger+sightingx3 | 18 | 1.89 | 4.40 | – | – | – | – | – | 4 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:archivistx2 | 16 | 0.50 | 3.43 | +0.16 (3) | +0.29 (1) | −0.38 (3) | 75.0% | 67.5% | 3 |
| npc:archivistx2+seerx2 | 15 | 0.43 | 2.25 | – | – | −0.12 (4) | – | – | 2 |
| npc:dowserx3+rumormonger+surveyor | 10 | 0.41 | 1.23 | – | – | – | – | – | 3 |
| npc:archivist+claim+rumormonger | 47 | 0.39 | 5.15 | +0.14 (6) | +0.12 (11) | – | 35.3% | 28.4% | 18 |
| npc:dowser+nightwatchx4+rumormonger+surveyor | 19 | 0.38 | 2.36 | – | +0.06 (1) | – | 0.0% | 0.0% | 8 |
| npc:dowser+magistratex2+monitor | 14 | 0.38 | 1.20 | – | – | – | – | – | 9 |
| npc:chronicler+registrar+seerx3 | 10 | 0.38 | 0.87 | +0.40 (2) | – | – | 100.0% | 66.7% | 3 |
| npc:archivist+chronicler+gravedigger+rumormonger+seerx3 | 20 | 0.38 | 1.49 | +0.14 (3) | – | – | 100.0% | 66.7% | 7 |
| npc:dowserx4+magistratex2 | 22 | 0.37 | 1.10 | – | +0.16 (2) | −0.28 (6) | 0.0% | 66.7% | 8 |
| npc:chronicler+magistratex2+rumormonger | 25 | 0.35 | 1.49 | +0.46 (3) | +0.19 (1) | −0.17 (2) | 75.0% | 58.3% | 7 |
| npc:archivist+claim+clerk | 46 | 0.35 | 3.24 | +0.08 (7) | +0.10 (11) | – | 38.9% | 43.5% | 19 |
| npc:nightwatchx3+registrar | 41 | 0.35 | 2.08 | +0.23 (2) | – | −0.14 (1) | 100.0% | 42.5% | 11 |
| npc:archivist+dowserx2+gravedigger | 24 | 0.35 | 1.89 | +0.25 (4) | – | −0.05 (1) | 100.0% | 91.7% | 7 |
| npc:monitorx2+sexton | 12 | 0.34 | 1.15 | – | – | −0.08 (2) | – | – | 4 |
| npc:archivist+chronicler+magistratex2+rumormonger | 30 | 0.34 | 1.17 | – | +0.57 (4) | −0.76 (2) | 0.0% | 33.3% | 10 |
| npc:dowserx3+rumormonger | 27 | 0.34 | 2.17 | – | +0.08 (2) | −0.10 (3) | 0.0% | 0.0% | 7 |
| npc:nightwatchx2+registrar | 11 | 0.33 | 1.22 | – | +0.34 (1) | −0.16 (4) | 0.0% | 75.0% | 3 |
| npc:lamplighterx2+nightwatchx2+rumormonger | 30 | 0.33 | 1.38 | +0.15 (3) | – | – | 100.0% | 55.6% | 11 |
| npc:dowser+nightwatch+registrarx2 | 12 | 0.33 | 0.85 | +0.25 (1) | – | – | 100.0% | 33.3% | 2 |
| npc:chronicler+dowserx3+psychologist | 13 | 0.32 | 1.17 | – | +0.11 (1) | – | 0.0% | 0.0% | 4 |
| npc:dowserx2+lamplighterx3+nightwatchx3+seer+surveyor | 10 | 0.32 | 1.11 | – | – | – | – | – | 3 |
| npc:monitorx3+registrar | 18 | 0.31 | 1.41 | – | +0.07 (1) | – | 0.0% | 33.3% | 5 |
| npc:chronicler+dowser+psychologistx2+registrarx2+rumormonger | 20 | 0.31 | 0.97 | +0.42 (2) | – | – | 100.0% | 50.0% | 5 |
| npc:clerk+magistrate+psychologist | 25 | 0.31 | 1.23 | – | +0.06 (1) | – | 0.0% | 50.0% | 8 |
| npc:archivist+claim+dowser | 10 | 0.31 | 1.22 | +0.11 (2) | +0.07 (2) | – | 50.0% | 40.0% | 1 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, passive, demon forced, maniac forced | 150.9 | 319.4 | 1054.8 |

Slowest seeds: 330319 (10 NPCs passive_force_demon_minion_maniac, 1055 s), 330148 (10 NPCs passive_force_demon_minion_maniac, 867 s), 330499 (10 NPCs passive_force_demon_minion_maniac, 775 s), 330030 (10 NPCs passive_force_demon_minion_maniac, 715 s), 330306 (10 NPCs passive_force_demon_minion_maniac, 688 s), 330451 (10 NPCs passive_force_demon_minion_maniac, 684 s), 330406 (10 NPCs passive_force_demon_minion_maniac, 669 s), 330365 (10 NPCs passive_force_demon_minion_maniac, 659 s), 330577 (10 NPCs passive_force_demon_minion_maniac, 655 s), 330126 (10 NPCs passive_force_demon_minion_maniac, 646 s), 330046 (10 NPCs passive_force_demon_minion_maniac, 637 s), 330494 (10 NPCs passive_force_demon_minion_maniac, 620 s), 330289 (10 NPCs passive_force_demon_minion_maniac, 618 s), 330251 (10 NPCs passive_force_demon_minion_maniac, 617 s), 330359 (10 NPCs passive_force_demon_minion_maniac, 560 s), 330062 (10 NPCs passive_force_demon_minion_maniac, 559 s), 330352 (10 NPCs passive_force_demon_minion_maniac, 549 s), 330476 (10 NPCs passive_force_demon_minion_maniac, 547 s), 330507 (10 NPCs passive_force_demon_minion_maniac, 546 s), 330389 (10 NPCs passive_force_demon_minion_maniac, 541 s)

