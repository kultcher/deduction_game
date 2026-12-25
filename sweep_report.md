# Balance sweep report

Records: 500 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `6b3a5ca25e`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 500 | 65.2% (60.9%–69.2%) | 4.37 | 0.76 | 1.93 | 2.52 | 4.8% | 0.12 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 8.65 | 10.1% | 24.8% | 3.43 | 10.6% | 9.9% | 8.2% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=500)

- The Demon's host was executed.: 326 (65.2%)
- Only two townsfolk remain and the Demon still walks among them.: 125 (25.0%)
- No good soul remains.: 49 (9.8%)
- Demon evidence on the board: 99.8% of games; good win rate 65.1% of 499
- Demon evidence reachable: 76.2% of games; good win rate 63.0% of 381
- Neither: 0.2% of games; good win rate 100.0% of 1
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, bot insight 1.0

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| augur | 112 | 55.4% | 388 | 68.0% | -12.7 (-23.0 to -2.4) **\*** |
| clerk | 296 | 69.9% | 204 | 58.3% | +11.6 (+3.1 to +20.1) **\*** |
| dowser | 190 | 71.6% | 310 | 61.3% | +10.3 (+1.9 to +18.7) **\*** |
| nightwatch | 167 | 71.9% | 333 | 61.9% | +10.0 (+1.4 to +18.6) **\*** |
| surveyor | 264 | 60.6% | 236 | 70.3% | -9.7 (-18.0 to -1.4) **\*** |
| chronicler | 100 | 58.0% | 400 | 67.0% | -9.0 (-19.7 to +1.7) |
| rumormonger | 292 | 61.6% | 208 | 70.2% | -8.5 (-16.9 to -0.2) **\*** |
| confessor | 129 | 58.9% | 371 | 67.4% | -8.5 (-18.2 to +1.3) |
| martyr | 111 | 59.5% | 389 | 66.8% | -7.4 (-17.6 to +2.9) |
| monitor | 122 | 70.5% | 378 | 63.5% | +7.0 (-2.4 to +16.4) |
| magistrate | 99 | 70.7% | 401 | 63.8% | +6.9 (-3.3 to +17.0) |
| warden | 137 | 70.1% | 363 | 63.4% | +6.7 (-2.4 to +15.8) |
| registrar | 242 | 67.8% | 258 | 62.8% | +5.0 (-3.4 to +13.3) |
| psychologist | 81 | 69.1% | 419 | 64.4% | +4.7 (-6.4 to +15.8) |
| executor | 83 | 61.4% | 417 | 65.9% | -4.5 (-15.9 to +6.9) |
| archivist | 264 | 64.0% | 236 | 66.5% | -2.5 (-10.9 to +5.8) |
| medium | 160 | 63.7% | 340 | 65.9% | -2.1 (-11.1 to +6.9) |
| seer | 110 | 63.6% | 390 | 65.6% | -2.0 (-12.2 to +8.1) |
| gravedigger | 183 | 63.9% | 317 | 65.9% | -2.0 (-10.7 to +6.7) |
| lamplighter | 143 | 66.4% | 357 | 64.7% | +1.7 (-7.5 to +10.9) |
| veteran | 115 | 66.1% | 385 | 64.9% | +1.2 (-8.7 to +11.0) |
| sexton | 100 | 65.0% | 400 | 65.2% | -0.2 (-10.7 to +10.2) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| poisoner | 240 | 59.2% | 260 | 70.8% | -11.6 (-19.9 to -3.3) **\*** |
| changeling | 262 | 69.8% | 238 | 60.1% | +9.8 (+1.4 to +18.1) **\*** |
| revenant | 258 | 66.3% | 242 | 64.0% | +2.2 (-6.1 to +10.6) |
| scion | 240 | 65.0% | 260 | 65.4% | -0.4 (-8.7 to +8.0) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| ill_omened | 127 | 74.8% | 373 | 61.9% | +12.9 (+3.9 to +21.9) **\*** |
| delusional | 135 | 58.5% | 365 | 67.7% | -9.2 (-18.7 to +0.4) |
| unrequited | 112 | 61.6% | 388 | 66.2% | -4.6 (-14.8 to +5.5) |
| marked | 126 | 65.9% | 374 | 65.0% | +0.9 (-8.7 to +10.5) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 5 night-walkers | 85 | 69.4% | 415 | 64.3% | +5.1 (-5.8 to +15.9) |
| 4 night-walkers | 180 | 62.8% | 320 | 66.6% | -3.8 (-12.5 to +5.0) |
| 3 night-walkers | 235 | 65.5% | 265 | 64.9% | +0.6 (-7.7 to +9.0) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 296 | 3.6 | 7.1% | 9.1% | 94.6% |
| rumormonger | 292 | 3.5 | 7.9% | 10.3% | 93.8% |
| archivist | 264 | 3.3 | 9.8% | 11.4% | 93.9% |
| surveyor | 264 | 3.6 | 6.1% | 15.9% | 93.2% |
| registrar | 242 | 2.5 | 38.0% | 7.9% | 76.0% |
| dowser | 190 | 2.4 | 38.9% | 15.8% | 90.5% |
| gravedigger | 183 | 1.9 | 49.7% | 12.0% | 78.7% |
| nightwatch | 167 | 2.1 | 51.5% | 3.6% | 82.6% |
| medium | 160 | 2.6 | 32.5% | 10.0% | 80.0% |
| lamplighter | 143 | 2.4 | 28.7% | 9.8% | 78.3% |
| warden | 137 | 2.8 | 29.9% | 8.8% | 89.1% |
| confessor | 129 | 2.7 | 33.3% | 10.9% | 90.7% |
| monitor | 122 | 2.6 | 26.2% | 9.8% | 83.6% |
| veteran | 115 | 4.0 | 3.5% | 7.8% | 97.4% |
| augur | 112 | 2.5 | 38.4% | 8.9% | 76.8% |
| martyr | 111 | 2.8 | 14.4% | 9.9% | 86.5% |
| seer | 110 | 2.5 | 35.5% | 11.8% | 79.1% |
| sexton | 100 | 2.6 | 28.0% | 10.0% | 75.0% |
| chronicler | 100 | 3.0 | 18.0% | 15.0% | 78.0% |
| magistrate | 99 | 2.4 | 35.4% | 4.0% | 78.8% |
| executor | 83 | 2.4 | 32.5% | 9.6% | 80.7% |
| psychologist | 81 | 2.5 | 35.8% | 3.7% | 80.2% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 120 | 70 | 0.0% | 78.3% |
| surveyor | 104 | 17 | 2.9% | 68.3% |
| archivist | 97 | 22 | 4.1% | 62.9% |
| gravedigger | 94 | 23 | 3.2% | 61.7% |
| rumormonger | 88 | 19 | 8.0% | 68.2% |
| dowser | 86 | 25 | 0.0% | 72.1% |
| clerk | 85 | 22 | 2.4% | 63.5% |
| registrar | 73 | 17 | 1.4% | 75.3% |
| medium | 72 | 44 | 1.4% | 62.5% |
| lamplighter | 70 | 47 | 0.0% | 55.7% |
| nightwatch | 70 | 37 | 0.0% | 57.1% |
| psychologist | 68 | 12 | 0.0% | 58.8% |
| magistrate | 67 | 14 | 0.0% | 62.7% |
| executor | 64 | 15 | 0.0% | 53.1% |
| seer | 63 | 22 | 0.0% | 58.7% |
| warden | 60 | 52 | 1.7% | 66.7% |
| chronicler | 56 | 18 | 0.0% | 67.9% |
| augur | 56 | 12 | 0.0% | 48.2% |
| monitor | 36 | 9 | 0.0% | 63.9% |
| martyr | 24 | 1 | 0.0% | 75.0% |
| veteran | 10 | 1 | 0.0% | 70.0% |
| sexton | 10 | 1 | 0.0% | 80.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| demon + poisoner | 240 | 59.2% | 260 | 70.8% | -11.6 (-19.9 to -3.3) |
| clerk + demon | 296 | 69.9% | 204 | 58.3% | +11.6 (+3.1 to +20.1) |

## Counters: evil's bluffs and Minions against the good roles dealt

Each size and player, with every Storyteller setting and build pooled. A deal played more than once counts once, as the average of its games. Pairs need 30 deals on each side. Listed: under a 1% chance of a gap this big if the pair did nothing, and for a bluff, as clearly apart from what the role does to evil's other bluffs. **\***: it holds up against the number of pairs compared (about 1 marked pair in 10 would be chance). An unmarked pair is a lead to check, not a finding. Every pair is in the summary JSON.

### 10 NPCs, bot insight 1.0

500 games of 500 deals.

**Evil's public bluff against a good role dealt: the bluffer hanged**

73 pairs compared; 0 listed, where chance alone would list about 0.7 at most; 0 marked.

**Evil's public bluff against a good role dealt: good won**

73 pairs compared; 0 listed, where chance alone would list about 0.7 at most; 0 marked.

**Minion against a good role dealt: good won**

88 pairs compared; 2 listed, where chance alone would list about 0.9 at most; 2 marked.

| Minion | Good role | Both dealt (deals) | Expected from each apart | Difference (95% CI) | Role alone (deals) | Minion alone (deals) |
|---|---|---|---|---|---|---|
| changeling | nightwatch | 65.9% (88) | 99.4% | -33.5 (-50.8 to -16.1) **\*** | 78.5% (79) | 71.8% (174) |
| poisoner | nightwatch | 78.6% (70) | 45.2% | +33.4 (+15.9 to +50.9) **\*** | 67.0% (97) | 51.2% (170) |

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|

## Watch list (Michael, Dec 13)

The items under "Watch in the next sweeps" in docs/balance_sweep.md, with the reference figure where there is one. Claim worth is the public record's (Evil.public_claim_value), the Warden kept apart. Records from before the watch are skipped.

### 10 NPCs, bot insight 1.0 (n=500)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 42 | 21.4% | – |
| One kill night survived | 304 | 37.2% | 36% |
| Two or more | 177 | 44.6% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 814 | 354 | 43.5% | 65% |
| Mid claim (worth 3) | 934 | 379 | 40.6% | 41% |
| Low claim (worth 2) | 359 | 122 | 34.0% | – |
| Claim worth nothing now (spent, Martyr, ...) | 2949 | 340 | 11.5% | – |
| The Warden | 179 | 69 | 38.5% | 22% |
| Never claimed | 2997 | 404 | 13.5% | 8% |

- Strong good claimants hanged: 73 of 600 (12.2%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.76 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 150, Minion 115, both 0, neither 115 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 379 (0.17 a day across the town; reference about 0.4). Good askers naming evil: 267 of 307 (87.0%) (reference 81%).
- Lookouts kept by the player (bot cells only): 1372; saw someone 948; saw the Demon 473.
- Vouches for a claim: 0.38 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.37 a game.
- Vouches caught (someone saw the subject out): 1, in 1 catches; lies about another rebutted at the meeting: 36.
- Readings about others doubted: 0.62 a game.
- Confronting a secret: 1.53 a game (568 honest answers, 198 evil denials, 0 admissions of the Mark). Lies: 29.73 a game, of which confrontation denials 0.40 a game.
- Evil alibi lies: 0.06 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 223 of 351 (63.5%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 1807 kill choices (43 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 137 of 1764 (7.8%), and to spare its Demon frame in 358 of 1764 (20.3%).
- Evil reworking a made-up reading: 57 of 3101 (1.8%) of the checked readings (3151 made up, 50 never checked). Of the rest: kept 2621, slipped through unnoticed 201, held back 217, told true instead 5. Lies that did little against the frame but were kept to shield a teammate: 7.
- "I lost the thread" in answer to a presented case: 32 of 15312 (0.2%) of fresh hearings ("that doesn't square with what I know": 77, apart).
- Spare the Delusional (smarter evil 3.1): evil took 30 kill candidates to be Delusional, 17 of 30 (56.7%) of them rightly; it saw through 17 of 340 (5.0%) of the real Delusional's candidacies. The spare changed the pick 11 times; 11 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 24 claimants poisoned (23 after a wrong poisoned reading, 1 after only true clears), declined 23, broke off 0. Kept poisoned 33 nights; of the 26 readings shared from them, 24 of 26 (92.3%) misled. Killed all the same while kept: 2.
- A failed kill's penalty lifted once its protector was gone: 7 candidacies; the Demon went back for them 4 times.
- Reading an unclaimed walker (smarter evil 3.5): 52 kill candidacies carried the walker bonus. Really a walking gift: 43 of 52 (82.7%); the Unrequited: 3; anything else: 6. The bonus changed the pick 13 times; 20 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 79 opportunities in 500 games (0.16 a game, 0.05 per evil soul); evil took 33 of 79 (41.8%). Told by gossip 19 times, at the meeting 31. Listeners noticed the swap 1 times (and an honest relay clashed 0 times).
- Contesting a relayed dead reading (Michael, Dec 21) in 500 games: evil answered a true relay 1 times (the town sided with the teller 2, the answer 2, neither 0). Evil had 1 chances to answer a true relay and took 1.
- Backing the Demon's walking claim (Michael, Dec 22) in 500 games: the Demon told the town a walking story in 64; a Minion had 25 nights it could back one and backed 5, telling the town of 2. Good souls caught it lying 0 times. In games with a backing the Demon was hanged in 2 and the backer in 3.
- A faked quiet night (Michael, Dec 22) in 500 games: evil held a Warden or Veteran bluff in 75, had 42 nights it could fake, and faked 16 (Warden 15, Veteran 1; 12 the Demon's own bluff). The bluffer claimed the gift in 16, was hanged within two days in 6, and evil won 8. The good's mean suspicion of the bluffer went 0.18 -> 0.25 from the fake to the end, and their trust 0.45 -> 0.26.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.184, good 0.136, evil/good 1.35× (target about 1.5×, #1106). Of all accusations: evil 1032 of 3079 (33.5%), good 1458 of 5337 (27.3%). Evil borrowed the town's reason: 1131; held its tongue: 1437.
- The Revenant as evil's frame (#1107): dealt in 258 game(s); evil switched to it in 258 of 258 (100.0%); hanged in 108, with its curse ready in 100; evil won 87 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 642 of 19108 (3.4%) of good votes (4090 carried the preference); in 279 of 500 (55.8%) games.

**Case reach by badge** (each listener's first hearing of a presented case)

| Badge | Hearings | Accept / partial / reject | Mean move toward the claim | Moved against | Cards push against | Voted on the target that day | Voted yes | Of those votes, near the line |
|---|---|---|---|---|---|---|---|---|
| strong | 1028 | 850 / 119 / 59 | +0.194 | 0.6% | 16.8% | 977 | 94.2% | 2.8% |
| damning | 29 | 21 / 7 / 1 | +0.190 | 0.0% | 13.8% | 28 | 100.0% | 0.0% |
| moderate | 1865 | 1145 / 443 / 277 | +0.121 | 1.8% | 9.0% | 1640 | 80.5% | 6.8% |
| weak | 3434 | 543 / 1366 / 1525 | +0.032 | 2.8% | 3.7% | 1956 | 55.0% | 13.7% |
| contradicts | 60 | 6 / 15 / 39 | +0.012 | 11.7% | 3.3% | 50 | 60.0% | 6.0% |
| ungraded | 2448 | 1131 / 165 / 1152 | +0.043 | 13.8% | 0.0% | 2419 | 81.7% | 5.3% |
| none | 1936 | 178 / 626 / 1132 | +0.020 | 5.1% | 2.0% | 1566 | 75.0% | 7.2% |

Near-the-line carry is a stand-in (no dry votes): of the listeners who voted on the case's target the same day, how many voted yes and how many sat within 0.05 of the line. It shows who was carried, not a before and after.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 116 | 531 | 4.58 |
| damning | 6 | 26 | 4.33 |
| moderate | 330 | 1283 | 3.89 |
| weak | 733 | 1967 | 2.68 |
| contradicts | 193 | 357 | 1.85 |
| none | 1874 | 3624 | 1.93 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| lamplighter | 329 | 33.7% | 14.8% |
| nightwatch | 297 | 12.1% | – |
| dowser | 272 | 38.6% | 27.5% |
| seer | 236 | 17.4% | 50.0% |
| gravedigger | 131 | 31.3% | – |
| surveyor | 105 | 23.8% | 50.0% |
| archivist | 98 | 0.0% | – |
| clerk | 86 | 4.7% | – |

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=500 games, 17049 good votes)

- Yes: 8069 (47.3%). Close: 1423 (8.3%). Pivotal: 2848 (16.7%); close and pivotal: 306 (1.8%).
- After a case about the nominee that day: 7281 votes, 5187 (71.2%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 7557 | 1391 |
| shared_execution_priority | 982 | 173 |
| prefers_block | 642 | 224 |
| town_pressure | 621 | 145 |
| player_votes_yes | 432 | 102 |
| self_nomination | 204 | 6 |
| player_votes_no | 104 | 25 |
| revenant_curse | 91 | 21 |
| ill_omened_cost | 35 | 11 |
| gravedigger_wants_hanging | 31 | 4 |
| trusts_nominee | 27 | 9 |
| resentment | 12 | 3 |
| distrusts_nominator | 9 | 8 |

## The belief model at the vote, and the killer's traces

For each good voter's ballot, the voter's chance that the nominee is evil as the judge weighs it and as the voter acts on it (after the acting squash, the badge lift and the player's words), from the refresh the vote read (tools/sweep_taps.gd). Killer traces: each searched kill scene's place-trace left by the killer, and whether the town could see that the killer fits it (their work, or a haunt the player had learned by the end; a passing walker's trace is left out).

### 10 NPCs, bot insight 1.0 (n=500 games, 16744 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.033, mean size 0.045. On opposite sides of even odds: 959 (5.7%), the acting value the higher in 59.
- On evil nominees (9719 ballots): judge 0.693, acting 0.653.
- On good nominees (7025 ballots): judge 0.445, acting 0.422.
- Searched killer place-traces: 1467. The killer's match visible to the town: 924 (63.0%); only through a haunt no card shows: 543 (37.0%); no match at all: 0 (0.0%).

## Where rapport, credibility and NPC trust come from

Every change to the three values, by the event that made it (sim/value_tally.gd). Share of movement is the source's absolute change over the value's total; a source at 40% or more is flagged dominant, under 1% near zero. Bot and passive cells are separate: a passive player does almost nothing, so its rapport and credibility rows show the town's own drift, not "no effect". Credibility moves only at dawn, toward the track record's target; "track record: <kind>" is each kind of claim's exact share of that move, beside the pull toward the middle, the declaration offset and the clamp.

### 10 NPCs, bot insight 1.0 (n=500 games)

**Rapport (NPCs' trust in the player):** per game, net +0.510, total movement 1.944.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| the Demonologist nominated me | 20.8% | 2.69 | -0.1500 | -0.4040 |  |
| a civil conversation with the Demonologist | 17.5% | 8.51 | +0.0400 | +0.3400 |  |
| the Demonologist voted to hang me | 8.4% | 2.04 | -0.0800 | -0.1629 |  |
| the Demonologist voted to spare me | 8.0% | 3.90 | +0.0399 | +0.1557 |  |
| time softens past slights | 5.8% | 5.10 | +0.0221 | +0.1125 |  |
| the Demonologist spared <someone>, whom I trust | 5.0% | 1.62 | +0.0599 | +0.0972 |  |
| the Demonologist spared me | 4.2% | 0.54 | +0.1496 | +0.0811 |  |
| the presented reports support the argument | 4.1% | 4.02 | +0.0200 | +0.0803 |  |
| the Demonologist was proven right about <someone> | 3.9% | 0.66 | +0.1146 | +0.0754 |  |
| the Demonologist kept their word | 2.8% | 1.21 | +0.0444 | +0.0539 |  |
| the Demonologist overruled my nomination | 2.3% | 0.55 | -0.0810 | -0.0442 |  |
| shared their gift with the Demonologist | 2.2% | 1.42 | +0.0300 | +0.0425 |  |
| the Demonologist warded their door | 2.0% | 0.77 | +0.0499 | +0.0384 |  |
| the Demonologist agreed with me | 1.4% | 1.33 | +0.0200 | +0.0266 |  |
| the Demonologist offered to watch over me tonight | 1.3% | 0.81 | +0.0300 | +0.0244 |  |
| the Demonologist offered to keep watch for me tonight | 1.1% | 0.74 | +0.0300 | +0.0223 |  |
| pressed with # questions today | 1.1% | 0.53 | -0.0408 | -0.0215 |  |
| the Demonologist disagreed with me | 1.0% | 0.68 | -0.0300 | -0.0203 |  |
| the Demonologist's ward stopped the Demon at my door | 1.0% | 0.10 | +0.2000 | +0.0200 |  |
| the Demonologist took stock of <someone> as I do | 0.9% | 0.84 | +0.0200 | +0.0168 | near zero |
| grief: the Demonologist nominated <someone> | 0.7% | 0.08 | -0.1802 | -0.0141 | near zero |
| apology: the Demonologist voted to hang me | 0.7% | 0.35 | +0.0386 | +0.0134 | near zero |
| the Demonologist took stock of <someone> otherwise | 0.6% | 0.40 | -0.0300 | -0.0119 | near zero |
| grief: the Demonologist voted to hang <someone> | 0.6% | 0.10 | -0.1156 | -0.0111 | near zero |
| the Demonologist padded a case with thin circumstantial smears | 0.6% | 1.42 | -0.0076 | -0.0109 | near zero |
| apology: the Demonologist nominated me | 0.4% | 0.19 | +0.0375 | +0.0073 | near zero |
| apology: the Demonologist disagreed with me | 0.3% | 0.42 | +0.0150 | +0.0062 | near zero |
| apology: the Demonologist overruled my nomination | 0.2% | 0.10 | +0.0390 | +0.0039 | near zero |
| pressed again before the town about night #, when they were home | 0.2% | 0.10 | -0.0365 | -0.0035 | near zero |
| the Demonologist broke my confidence at the meeting | 0.2% | 0.02 | -0.1700 | -0.0034 | near zero |
| apology: pressed with # questions today | 0.2% | 0.16 | +0.0206 | +0.0032 | near zero |
| the Demonologist backed hanging <someone>, an innocent friend | 0.2% | 0.05 | -0.0600 | -0.0031 | near zero |
| the Demonologist broke their word | 0.1% | 0.02 | -0.0800 | -0.0019 | near zero |
| apology: grief: the Demonologist voted to hang <someone> | 0.1% | 0.04 | +0.0438 | +0.0016 | near zero |
| the presented reports argue against the claim | 0.1% | 0.07 | -0.0200 | -0.0015 | near zero |
| the Demonologist spared <someone>, whom I suspect | 0.1% | 0.01 | -0.1000 | -0.0010 | near zero |
| the Demonologist kept my secret today | 0.0% | 0.03 | +0.0316 | +0.0009 | near zero |
| apology: grief: the Demonologist nominated <someone> | 0.0% | 0.02 | +0.0485 | +0.0009 | near zero |
| apology: the Demonologist took stock of <someone> otherwise | 0.0% | 0.05 | +0.0150 | +0.0008 | near zero |
| the Demonologist pressed me with evidence | 0.0% | 0.01 | -0.0599 | -0.0007 | near zero |
| the Demonologist pressed me before the town without cause | 0.0% | 0.02 | -0.0300 | -0.0006 | near zero |
| apology: the Demonologist backed hanging <someone>, an innocent friend | 0.0% | 0.01 | +0.0300 | +0.0004 | near zero |
| apology: the Demonologist broke their word | 0.0% | 0.01 | +0.0400 | +0.0004 | near zero |
| apology: pressed again before the town about night #, when they were home | 0.0% | 0.01 | +0.0208 | +0.0002 | near zero |
| apology: the Demonologist broke my confidence at the meeting | 0.0% | 0.00 | +0.0518 | +0.0002 | near zero |
| apology: the Demonologist pressed me with evidence | 0.0% | 0.01 | +0.0179 | +0.0002 | near zero |
| apology: the Demonologist spared <someone>, whom I suspect | 0.0% | 0.00 | +0.0500 | +0.0001 | near zero |
| apology: the Demonologist pressed me before the town without cause | 0.0% | 0.00 | +0.0150 | +0.0001 | near zero |

**Credibility (the player's track record):** per game, net +0.208, total movement 0.803.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| track record: nomination | 22.6% | 6.87 | +0.0190 | +0.1305 |  |
| track record: voted to hang | 19.5% | 9.44 | +0.0074 | +0.0700 |  |
| pull toward the middle | 19.5% | 9.61 | -0.0082 | -0.0789 |  |
| track record: presented case | 19.4% | 7.09 | -0.0034 | -0.0241 |  |
| track record: direct claim (accuse or defend) | 7.5% | 2.93 | +0.0144 | +0.0421 |  |
| track record: bare nomination | 4.4% | 1.67 | +0.0127 | +0.0212 |  |
| track record: scorched sigil | 4.3% | 0.79 | +0.0432 | +0.0343 |  |
| track record: took stock at the meeting | 1.1% | 0.58 | +0.0109 | +0.0063 |  |
| track record: answered a question | 1.0% | 0.62 | +0.0038 | +0.0024 | near zero |
| track record: said in conversation | 0.7% | 0.28 | +0.0141 | +0.0040 | near zero |

**NPCs' trust in each other:** per game, net -2.140, total movement 10.195.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| voted to hang me | 20.6% | 21.66 | -0.0971 | -2.1044 |  |
| agreement | 17.4% | 88.60 | +0.0200 | +1.7711 |  |
| nominated me | 13.5% | 6.13 | -0.2244 | -1.3754 |  |
| accused me | 12.9% | 13.52 | -0.0973 | -1.3151 |  |
| voted to spare me | 8.1% | 27.41 | +0.0300 | +0.8213 |  |
| accused me (sighting) | 5.8% | 1.79 | -0.3306 | -0.5925 |  |
| reading confirmed (moderate) | 4.5% | 5.78 | +0.0793 | +0.4578 |  |
| reading confirmed (known) | 3.5% | 2.44 | +0.1475 | +0.3601 |  |
| private share (gossip bond) | 3.4% | 17.51 | +0.0183 | +0.3206 |  |
| accused me (reading) | 3.0% | 0.98 | -0.3149 | -0.3073 |  |
| reading about others clashed with mine | 1.9% | 0.60 | -0.3186 | -0.1924 |  |
| reading confirmed (small) | 1.9% | 4.77 | +0.0399 | +0.1904 |  |
| hid an unrequited love | 1.7% | 0.62 | -0.2787 | -0.1734 |  |
| caught lying about another | 0.7% | 0.17 | -0.4416 | -0.0742 | near zero |
| confided in (listener) | 0.5% | 0.65 | +0.0796 | +0.0517 | near zero |
| confided in (teller) | 0.3% | 0.65 | +0.0400 | +0.0260 | near zero |
| grief: nominated a friend | 0.1% | 0.13 | -0.1132 | -0.0145 | near zero |
| warden save (warden) | 0.1% | 0.09 | +0.0893 | +0.0082 | near zero |
| warden save (saved) | 0.1% | 0.07 | +0.0769 | +0.0055 | near zero |
| warden save (withdrawn) | 0.0% | 0.01 | -0.1000 | -0.0014 | near zero |
| warden save (doubted) | 0.0% | 0.03 | -0.0449 | -0.0012 | near zero |
| passed on a dead soul's reading that clashed with what they told me | 0.0% | 0.00 | -0.5320 | -0.0011 | near zero |

## Marked watch

- Games with Marked dealt: 126; with an evil Marked claim: 30.
- (a) The real holder was never hanged: 24 of 30 games with an evil Marked claim; 103 of 126 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 1 | — | 0 | 1 | 1 |
| Minion | 1 | -0.201 | 1 | 0 | 0 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (500 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 9039 | 0.47 | 3.97 | +0.51 (1317) | +0.36 (1779) | −0.39 (1071) | 42.5% | 32.6% | 1346 |
| gravedigger | 7117 | 0.30 | 4.44 | +0.17 (382) | +0.16 (762) | −0.19 (750) | 33.4% | 32.8% | 3070 |
| monitor | 4180 | 0.29 | 4.65 | +0.27 (406) | +0.20 (746) | −0.17 (487) | 35.2% | 33.7% | 960 |
| archivist | 46348 | 0.28 | 8.65 | +0.60 (2145) | +0.56 (4207) | −0.18 (9310) | 33.8% | 35.0% | 11970 |
| chronicler | 6768 | 0.27 | 3.28 | +0.30 (570) | +0.24 (827) | −0.21 (478) | 40.8% | 36.1% | 3075 |
| rumormonger | 49852 | 0.24 | 5.64 | +0.14 (9514) | +0.14 (15331) | −0.38 (2160) | 38.3% | 35.6% | 12436 |
| augur | 1044 | 0.24 | 2.28 | +0.15 (80) | +0.31 (140) | −0.15 (60) | 36.4% | 33.1% | 477 |
| veteran | 1961 | 0.24 | 2.46 | +0.38 (199) | +0.34 (99) | −0.19 (183) | 66.8% | 44.1% | 838 |
| martyr | 2472 | 0.24 | 2.56 | – | – | −0.16 (436) | – | – | 980 |
| surveyor | 39866 | 0.22 | 5.20 | +0.23 (4917) | +0.21 (8057) | −0.18 (4732) | 37.9% | 34.1% | 9974 |
| magistrate | 3545 | 0.21 | 2.45 | +0.22 (308) | +0.14 (677) | −0.24 (347) | 31.3% | 31.6% | 1326 |
| secret_claim | 17931 | 0.21 | 5.85 | – | – | −0.12 (3471) | – | – | 5946 |
| alibi | 242 | 0.19 | 0.82 | +0.08 (4) | +0.08 (8) | −0.19 (67) | 33.3% | 35.7% | 5 |
| confessor | 52 | 0.19 | 1.03 | +0.12 (8) | +0.12 (28) | −0.63 (4) | 22.2% | 28.6% | 6 |
| claim | 6479 | 0.16 | 5.67 | +0.17 (1) | – | −0.23 (145) | 100.0% | 100.0% | 315 |
| nightwatch | 320 | 0.16 | 1.34 | +0.33 (30) | +0.24 (41) | −0.11 (55) | 42.3% | 34.2% | 0 |
| gift_hint | 4750 | 0.14 | 0.41 | +0.06 (874) | +0.05 (1818) | – | 32.5% | 31.7% | 671 |
| psychologist | 1670 | 0.13 | 1.11 | +0.30 (72) | +0.37 (81) | −0.11 (131) | 47.1% | 35.8% | 508 |
| sighting | 330 | 0.13 | 0.86 | +0.16 (25) | +0.14 (21) | −0.08 (61) | 54.3% | 34.5% | 2 |
| clerk | 26519 | 0.12 | 4.96 | +0.07 (4017) | +0.07 (6924) | −0.21 (1598) | 36.7% | 33.6% | 5026 |
| seer | 2356 | 0.11 | 2.22 | +0.09 (222) | +0.10 (627) | −0.09 (385) | 26.1% | 34.0% | 272 |
| refusal | 18 | 0.10 | 0.15 | – | – | – | – | – | 0 |
| registrar | 744 | 0.08 | 0.90 | +0.17 (9) | +0.10 (38) | −0.53 (12) | 19.1% | 33.1% | 52 |
| trace | 33 | 0.08 | 0.24 | +0.12 (4) | +0.08 (9) | −0.06 (4) | 30.8% | 37.1% | 5 |
| executor | 954 | 0.07 | 1.08 | – | – | – | – | – | 24 |
| sexton | 22 | 0.06 | 0.08 | – | – | – | – | – | 0 |
| lamplighter | 12 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 6264 | 0.47 | 3.97 | +0.50 (887) | +0.36 (1315) | −0.39 (717) | 40.3% | 31.7% | 935 |
| gravedigger | 4706 | 0.29 | 4.42 | +0.17 (227) | +0.15 (501) | −0.19 (437) | 31.2% | 30.7% | 2183 |
| monitor | 3175 | 0.28 | 4.65 | +0.27 (313) | +0.20 (601) | −0.17 (357) | 34.2% | 32.3% | 747 |
| archivist | 18039 | 0.28 | 8.65 | +0.62 (637) | +0.53 (1384) | −0.18 (3082) | 31.5% | 33.6% | 6321 |
| chronicler | 3926 | 0.27 | 3.28 | +0.31 (291) | +0.25 (428) | −0.22 (229) | 40.5% | 34.8% | 1949 |
| augur | 525 | 0.25 | 2.28 | +0.18 (32) | +0.29 (55) | −0.14 (23) | 36.8% | 31.0% | 278 |
| rumormonger | 18731 | 0.25 | 5.64 | +0.15 (2896) | +0.14 (4837) | −0.36 (727) | 37.4% | 35.2% | 6479 |
| veteran | 1022 | 0.25 | 2.46 | +0.41 (81) | +0.31 (40) | −0.19 (81) | 66.9% | 49.1% | 548 |
| martyr | 1253 | 0.24 | 2.52 | – | – | −0.17 (182) | – | – | 574 |
| surveyor | 14963 | 0.21 | 4.76 | +0.22 (1490) | +0.20 (2598) | −0.18 (1531) | 36.4% | 33.5% | 5249 |
| magistrate | 2777 | 0.21 | 2.35 | +0.23 (241) | +0.14 (528) | −0.22 (249) | 31.3% | 30.2% | 1057 |
| secret_claim | 8575 | 0.20 | 5.67 | – | – | −0.12 (1399) | – | – | 3534 |
| alibi | 239 | 0.19 | 0.82 | +0.08 (4) | +0.08 (8) | −0.19 (67) | 33.3% | 35.7% | 5 |
| confessor | 52 | 0.19 | 1.03 | +0.12 (8) | +0.12 (28) | −0.63 (4) | 22.2% | 28.6% | 6 |
| claim | 2814 | 0.16 | 5.64 | +0.17 (1) | – | −0.20 (82) | 100.0% | 100.0% | 237 |
| nightwatch | 320 | 0.16 | 1.34 | +0.33 (30) | +0.24 (41) | −0.11 (55) | 42.3% | 34.2% | 0 |
| psychologist | 1034 | 0.14 | 0.98 | +0.36 (36) | +0.36 (59) | −0.11 (80) | 37.9% | 31.1% | 369 |
| gift_hint | 1818 | 0.13 | 0.41 | +0.06 (294) | +0.06 (627) | – | 31.9% | 31.8% | 385 |
| sighting | 330 | 0.13 | 0.86 | +0.16 (25) | +0.14 (21) | −0.08 (61) | 54.3% | 34.5% | 2 |
| clerk | 8801 | 0.12 | 4.37 | +0.08 (1074) | +0.08 (1962) | −0.21 (487) | 35.4% | 33.2% | 2356 |
| seer | 1813 | 0.11 | 1.85 | +0.09 (170) | +0.11 (512) | −0.09 (292) | 24.9% | 33.2% | 161 |
| refusal | 18 | 0.10 | 0.15 | – | – | – | – | – | 0 |
| trace | 33 | 0.08 | 0.24 | +0.12 (4) | +0.08 (9) | −0.06 (4) | 30.8% | 37.1% | 5 |
| registrar | 485 | 0.08 | 0.90 | +0.21 (5) | +0.10 (17) | −0.52 (5) | 22.7% | 31.3% | 27 |
| executor | 415 | 0.07 | 0.94 | – | – | – | – | – | 13 |
| sexton | 13 | 0.06 | 0.08 | – | – | – | – | – | 0 |
| lamplighter | 12 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 41.1% / 38.0% (6143) | – | 23.2% / 24.5% (1590) | – | 24.7% of 1864 | 27.4% of 971 | 983 (−0.67) / 229 (+0.31) | 283 (−0.28) / 189 (+1.21) |
| archivist | 44.7% / 37.4% (1375) | 0.0% / 38.2% (84) | 4.1% / 23.7% (562) | – | 35.0% of 5963 | 31.2% of 2401 | 436 (−0.14) / 122 (+0.37) | 129 (−0.11) / 142 (+0.43) |
| surveyor | 45.5% / 37.7% (2798) | 20.7% / 34.8% (58) | 16.6% / 23.9% (1232) | – | 30.3% of 3455 | 32.8% of 1205 | 505 (−0.06) / 14 (+0.36) | 209 (−0.06) / 28 (+0.78) |
| clerk | 45.1% / 37.3% (1916) | 23.4% / 34.4% (222) | 17.5% / 24.2% (898) | – | 15.3% of 1119 | 45.1% of 521 | 1004 (−0.06) / 138 (+0.23) | 346 (−0.07) / 86 (+0.33) |
| secret_claim | – | – | – | – | 43.0% of 1385 | 30.2% of 2658 | 0 / 372 (+0.65) | 0 / 626 (+0.97) |
| dowser | 48.3% / 34.0% (1591) | 7.2% / 36.2% (69) | 20.8% / 24.3% (542) | – | 22.4% of 2268 | 27.4% of 475 | 145 (−0.23) / 13 (+0.17) | 35 (−0.07) / 13 (+0.91) |
| gravedigger | 49.5% / 48.1% (297) | 33.9% / 33.9% (56) | 16.3% / 16.5% (375) | – | 32.1% of 823 | 30.1% of 522 | 166 (−0.10) / 24 (+1.65) | 165 (−0.12) / 49 (+1.47) |
| chronicler | 46.7% / 39.2% (445) | – | 30.3% / 27.6% (274) | – | 29.5% of 481 | 22.9% of 380 | 190 (−0.44) / 32 (+0.23) | 110 (−0.38) / 65 (+0.52) |
| monitor | 41.6% / 36.4% (615) | 11.4% / 34.1% (35) | 20.1% / 22.3% (264) | – | 35.6% of 815 | 23.0% of 243 | 167 (−0.88) / 131 (+0.49) | 44 (−0.63) / 67 (+1.19) |
| claim | – | – | 100.0% / 100.0% (1) | – | 50.6% of 77 | 28.5% of 151 | 33 (−0.07) / 1487 (+0.13) | 71 (−0.07) / 757 (+0.22) |
| magistrate | 43.4% / 35.6% (366) | 33.3% / 40.9% (12) | 19.9% / 24.9% (391) | – | 28.3% of 502 | 37.7% of 247 | 78 (−0.11) / 7 (+0.17) | 60 (−0.07) / 25 (+0.27) |
| gift_hint | 42.2% / 42.6% (348) | – | 25.7% / 25.3% (573) | – | – | – | 262 (−0.32) / 0 | 244 (−0.32) / 0 |
| seer | 32.9% / 35.2% (462) | 26.1% / 38.2% (69) | 0.0% / 24.9% (151) | – | 37.4% of 644 | 32.8% of 67 | 136 (−0.17) / 16 (+0.16) | 2 (−0.06) / 27 (+0.11) |
| martyr | – | – | – | – | 33.1% of 471 | 42.9% of 14 | 6 (−0.07) / 97 (+0.68) | 0 / 4 (+0.66) |
| psychologist | 64.8% / 42.6% (54) | 100.0% / 40.0% (1) | 0.0% / 15.4% (40) | – | 33.0% of 176 | 21.0% of 100 | 96 (−0.11) / 7 (+0.09) | 166 (−0.08) / 14 (+0.26) |
| veteran | 66.9% / 49.1% (121) | – | – | – | 28.8% of 281 | – | 14 (−0.13) / 58 (+0.31) | – |
| augur | 51.3% / 41.1% (39) | 33.3% / 22.8% (9) | 23.1% / 22.7% (39) | – | 29.4% of 51 | 17.1% of 35 | 19 (−0.64) / 6 (+0.24) | 27 (−0.50) / 13 (+0.53) |
| registrar | 22.7% / 31.3% (22) | – | – | – | 80.0% of 5 | 33.3% of 3 | 321 (−0.07) / 0 | 89 (−0.07) / 0 |
| executor | – | – | – | – | – | – | 224 (−0.06) / 0 | 167 (−0.06) / 0 |
| sighting | 53.3% / 34.5% (45) | 100.0% / 33.3% (1) | – | – | 30.7% of 166 | 22.2% of 36 | 0 / 50 (+0.16) | 0 / 24 (+0.30) |
| nightwatch | 43.1% / 35.0% (65) | – | 33.3% / 25.0% (6) | – | 29.2% of 171 | 11.6% of 43 | 21 (−0.24) / 5 (+0.30) | 6 (−0.25) / 3 (+0.06) |
| alibi | 33.3% / 35.7% (12) | – | – | – | 30.0% of 213 | – | 0 / 0 | – |
| confessor | – | – | 22.2% / 28.6% (36) | – | – | 66.7% of 6 | – | 4 (−0.15) / 0 |
| trace | – | – | – | 30.8% / 37.1% (13) | – | – | – | – |
| refusal | – | – | – | – | – | – | 0 / 1 (+0.15) | 0 / 17 (+0.10) |
| sexton | – | – | – | – | – | – | 11 (−0.06) / 0 | 2 (−0.06) / 0 |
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
| item:alibix6+nightwatchx2+sightingx6 | 18 | 2.12 | 3.81 | – | – | – | – | – | 2 |
| item:alibi+confessorx2+nightwatchx3+own_face+refusalx2+sightingx7+trace | 25 | 2.11 | 4.38 | – | – | – | – | – | 5 |
| item:alibix4+confessorx2+lamplighterx3+nightwatchx4+own_face+sightingx5+trace | 17 | 2.09 | 5.50 | – | – | −1.56 (2) | – | – | 2 |
| item:alibix4+confessorx4+nightwatchx4+own_facex2+refusalx2+sightingx8+trace | 18 | 2.06 | 4.14 | – | – | – | – | – | 0 |
| item:alibix4+nightwatchx2+sightingx5+warden | 25 | 2.04 | 4.67 | +2.56 (2) | – | −0.48 (3) | 100.0% | 53.3% | 1 |
| item:alibix3+lamplighterx4+nightwatchx3+own_face+refusalx2+sightingx7+trace | 18 | 2.04 | 4.15 | – | – | – | – | – | 2 |
| item:alibix4+confessorx3+lamplighterx3+own_face+sightingx6 | 18 | 2.00 | 4.85 | – | – | −2.74 (2) | – | – | 4 |
| item:alibi+nightwatchx2+own_face+refusal+sightingx5 | 18 | 1.99 | 5.02 | +1.78 (2) | – | −1.62 (1) | 100.0% | 37.5% | 2 |
| item:alibix3+nightwatchx3+own_face+sightingx5 | 18 | 1.94 | 4.41 | – | – | −1.58 (2) | – | – | 0 |
| item:alibix7+nightwatchx3+sightingx9+trace | 18 | 1.92 | 4.60 | – | – | – | – | – | 3 |
| item:alibix5+confessorx2+refusalx2+sightingx7+trace+warden | 17 | 1.86 | 5.28 | – | – | – | – | – | 2 |
| item:alibix4+lamplighterx4+nightwatchx2+own_face+refusal+sightingx3+trace | 26 | 1.85 | 4.79 | – | – | – | – | – | 6 |
| item:alibix2+lamplighterx3+nightwatchx3+refusal+sightingx2 | 18 | 1.84 | 3.32 | – | – | −2.10 (4) | – | – | 5 |
| item:alibix3+lamplighterx3+nightwatchx3+sightingx6+trace | 27 | 1.83 | 4.99 | – | – | −0.23 (1) | – | – | 3 |
| core:alibix8+clerk+confessorx4+lamplighterx5+rumormonger+seerx4+sightingx11+surveyor+trace | 17 | 1.82 | 4.88 | – | – | – | – | – | 2 |
| item:alibix3+confessorx2+nightwatchx3+refusalx2+sightingx10+trace | 18 | 1.78 | 4.50 | – | – | −1.57 (2) | – | – | 2 |
| item:alibix5+nightwatchx3+sightingx6+trace | 27 | 1.77 | 4.87 | – | – | −1.17 (2) | – | – | 5 |
| item:alibi+nightwatchx2+own_face+refusal+sightingx12+trace | 18 | 1.76 | 5.06 | – | – | – | – | – | 4 |
| item:alibix3+lamplighterx3+nightwatchx3+own_face+refusal+sightingx7+trace | 17 | 1.74 | 5.35 | – | – | −0.81 (1) | – | – | 2 |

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
| npc:magistrate+nightwatchx2 | 15 | 0.35 | 1.71 | – | +0.14 (1) | – | 0.0% | 20.0% | 7 |
| npc:confessor+dowser+evening+locationx2+seerx2+surveyor | 14 | 0.32 | 1.55 | – | – | – | – | – | 8 |
| npc:augurx4+clerk+magistratex2+rumormonger | 18 | 0.32 | 1.14 | – | – | – | – | – | 7 |
| player:archivist+refusalx2 | 12 | 0.32 | 0.61 | – | – | −0.10 (1) | – | – | 2 |
| player:claim+contextx3+refusal+sighting+trace | 13 | 0.29 | 0.36 | – | – | – | – | – | 0 |
| npc:archivist+dowserx2+rumormonger+seer | 28 | 0.29 | 1.03 | +0.83 (2) | +0.07 (2) | – | 50.0% | 16.7% | 8 |
| npc:archivist+augurx2+claim+executorx2+gravedigger+nightwatch+psychologist+registrar+trace | 15 | 0.28 | 0.64 | – | – | −0.31 (2) | – | – | 1 |
| npc:archivist+dowser+rumormonger+surveyor | 55 | 0.27 | 1.05 | – | +0.27 (6) | – | 0.0% | 0.0% | 7 |
| npc:clerk+dowser+rumormonger+seer | 31 | 0.27 | 1.68 | – | +0.09 (4) | – | 0.0% | 0.0% | 13 |
| npc:dowserx2+executor+surveyor | 15 | 0.26 | 0.48 | – | – | −0.34 (2) | – | – | 6 |
| npc:dowser+rumormonger+sighting+trace | 22 | 0.26 | 1.28 | +0.09 (1) | +0.06 (2) | −0.06 (1) | 33.3% | 20.0% | 5 |
| npc:augurx4+confessor+dowserx2+evening+gravedigger+location | 10 | 0.25 | 0.72 | – | – | – | – | – | 4 |
| npc:dowser+location+rumormonger+sighting | 13 | 0.25 | 0.49 | +0.24 (2) | +0.06 (1) | – | 66.7% | 25.0% | 2 |
| npc:archivist+nightwatchx2+rumormonger+surveyor | 39 | 0.25 | 1.36 | +0.42 (7) | +0.12 (4) | −0.30 (1) | 63.6% | 45.2% | 4 |
| npc:archivist+chronicler+confessor+lamplighterx4+refusalx3+rumormonger+seer | 15 | 0.24 | 1.00 | – | – | – | – | – | 4 |
| npc:nightwatch+psychologist+sighting | 55 | 0.24 | 1.07 | +0.11 (1) | – | −0.05 (1) | 100.0% | 25.0% | 19 |
| player:claim+contextx4+nightwatch+refusal+trace | 19 | 0.24 | 0.50 | – | – | – | – | – | 0 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 350.8 | 672.7 | 1625.3 |

Slowest seeds: 100011 (10 NPCs bot, 1625 s), 100497 (10 NPCs bot, 1480 s), 100274 (10 NPCs bot, 1200 s), 100146 (10 NPCs bot, 1145 s), 100417 (10 NPCs bot, 1108 s), 100484 (10 NPCs bot, 1106 s), 100001 (10 NPCs bot, 1058 s), 100343 (10 NPCs bot, 1013 s), 100024 (10 NPCs bot, 989 s), 100210 (10 NPCs bot, 986 s), 100486 (10 NPCs bot, 981 s), 100032 (10 NPCs bot, 974 s), 100010 (10 NPCs bot, 970 s), 100465 (10 NPCs bot, 943 s), 100487 (10 NPCs bot, 934 s), 100414 (10 NPCs bot, 933 s), 100468 (10 NPCs bot, 925 s), 100294 (10 NPCs bot, 910 s), 100365 (10 NPCs bot, 908 s), 100117 (10 NPCs bot, 902 s)

