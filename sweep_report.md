# Balance sweep report

Records: 500 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `6509b0bf56`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 500 | 63.0% (58.7%–67.1%) | 4.35 | 0.80 | 1.94 | 2.49 | 4.6% | 0.14 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 8.33 | 13.2% | 22.9% | 3.53 | 12.5% | 12.2% | 10.1% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=500)

- The Demon's host was executed.: 315 (63.0%)
- Only two townsfolk remain and the Demon still walks among them.: 133 (26.6%)
- No good soul remains.: 52 (10.4%)
- Demon evidence on the board: 99.8% of games; good win rate 62.9% of 499
- Demon evidence reachable: 74.6% of games; good win rate 59.5% of 373
- Neither: 0.2% of games; good win rate 100.0% of 1
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, bot insight 1.0

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| dowser | 190 | 75.3% | 310 | 55.5% | +19.8 (+11.5 to +28.0) **\*** |
| nightwatch | 167 | 69.5% | 333 | 59.8% | +9.7 (+1.0 to +18.4) **\*** |
| martyr | 111 | 55.9% | 389 | 65.0% | -9.2 (-19.6 to +1.2) |
| seer | 110 | 56.4% | 390 | 64.9% | -8.5 (-18.9 to +1.9) |
| surveyor | 264 | 59.1% | 236 | 67.4% | -8.3 (-16.7 to +0.1) |
| registrar | 242 | 59.1% | 258 | 66.7% | -7.6 (-16.0 to +0.9) |
| confessor | 129 | 58.9% | 371 | 64.4% | -5.5 (-15.3 to +4.3) |
| gravedigger | 183 | 59.6% | 317 | 65.0% | -5.4 (-14.3 to +3.4) |
| veteran | 115 | 67.0% | 385 | 61.8% | +5.1 (-4.7 to +15.0) |
| psychologist | 81 | 66.7% | 419 | 62.3% | +4.4 (-6.9 to +15.6) |
| medium | 160 | 60.6% | 340 | 64.1% | -3.5 (-12.6 to +5.6) |
| monitor | 122 | 65.6% | 378 | 62.2% | +3.4 (-6.3 to +13.2) |
| rumormonger | 292 | 64.4% | 208 | 61.1% | +3.3 (-5.3 to +11.9) |
| executor | 83 | 60.2% | 417 | 63.5% | -3.3 (-14.8 to +8.2) |
| lamplighter | 143 | 60.8% | 357 | 63.9% | -3.0 (-12.5 to +6.4) |
| magistrate | 99 | 60.6% | 401 | 63.6% | -3.0 (-13.7 to +7.7) |
| clerk | 296 | 64.2% | 204 | 61.3% | +2.9 (-5.7 to +11.5) |
| augur | 112 | 65.2% | 388 | 62.4% | +2.8 (-7.2 to +12.9) |
| warden | 137 | 65.0% | 363 | 62.3% | +2.7 (-6.7 to +12.1) |
| archivist | 264 | 64.0% | 236 | 61.9% | +2.2 (-6.3 to +10.6) |
| sexton | 100 | 62.0% | 400 | 63.2% | -1.2 (-11.9 to +9.4) |
| chronicler | 100 | 62.0% | 400 | 63.2% | -1.2 (-11.9 to +9.4) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling | 262 | 68.7% | 238 | 56.7% | +12.0 (+3.5 to +20.4) **\*** |
| poisoner | 240 | 59.2% | 260 | 66.5% | -7.4 (-15.8 to +1.1) |
| revenant | 258 | 60.9% | 242 | 65.3% | -4.4 (-12.9 to +4.0) |
| scion | 240 | 62.9% | 260 | 63.1% | -0.2 (-8.6 to +8.3) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 135 | 52.6% | 365 | 66.8% | -14.3 (-24.0 to -4.5) **\*** |
| ill_omened | 127 | 70.1% | 373 | 60.6% | +9.5 (+0.1 to +18.9) **\*** |
| marked | 126 | 69.0% | 374 | 61.0% | +8.1 (-1.4 to +17.6) |
| unrequited | 112 | 60.7% | 388 | 63.7% | -2.9 (-13.2 to +7.3) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 3 night-walkers | 235 | 61.7% | 265 | 64.2% | -2.4 (-10.9 to +6.0) |
| 5 night-walkers | 85 | 64.7% | 415 | 62.7% | +2.1 (-9.1 to +13.2) |
| 4 night-walkers | 180 | 63.9% | 320 | 62.5% | +1.4 (-7.4 to +10.2) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 296 | 3.3 | 10.1% | 11.5% | 95.3% |
| rumormonger | 292 | 3.4 | 7.9% | 11.6% | 97.3% |
| surveyor | 264 | 3.3 | 10.6% | 16.7% | 95.5% |
| archivist | 264 | 3.0 | 15.9% | 16.7% | 96.6% |
| registrar | 242 | 2.6 | 30.2% | 9.1% | 88.0% |
| dowser | 190 | 2.1 | 44.7% | 8.4% | 92.6% |
| gravedigger | 183 | 2.3 | 38.3% | 9.8% | 88.5% |
| nightwatch | 167 | 2.0 | 60.5% | 6.6% | 87.4% |
| medium | 160 | 2.7 | 28.1% | 10.6% | 86.2% |
| lamplighter | 143 | 2.2 | 41.3% | 10.5% | 79.0% |
| warden | 137 | 2.6 | 35.8% | 13.1% | 86.1% |
| confessor | 129 | 2.5 | 38.0% | 7.8% | 89.1% |
| monitor | 122 | 2.6 | 29.5% | 3.3% | 89.3% |
| veteran | 115 | 4.1 | 2.6% | 13.0% | 95.7% |
| augur | 112 | 2.5 | 30.4% | 5.4% | 89.3% |
| martyr | 111 | 3.1 | 9.9% | 9.0% | 89.2% |
| seer | 110 | 2.4 | 37.3% | 8.2% | 89.1% |
| chronicler | 100 | 2.9 | 16.0% | 11.0% | 79.0% |
| sexton | 100 | 2.8 | 23.0% | 15.0% | 74.0% |
| magistrate | 99 | 2.7 | 27.3% | 7.1% | 86.9% |
| executor | 83 | 2.7 | 26.5% | 12.0% | 86.7% |
| psychologist | 81 | 2.7 | 22.2% | 9.9% | 80.2% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 116 | 69 | 0.0% | 71.6% |
| surveyor | 103 | 17 | 3.9% | 67.0% |
| archivist | 97 | 22 | 4.1% | 64.9% |
| gravedigger | 92 | 22 | 2.2% | 63.0% |
| dowser | 86 | 25 | 0.0% | 57.0% |
| clerk | 85 | 22 | 2.4% | 65.9% |
| lamplighter | 85 | 58 | 0.0% | 69.4% |
| rumormonger | 83 | 18 | 6.0% | 72.3% |
| registrar | 72 | 15 | 1.4% | 80.6% |
| medium | 72 | 44 | 1.4% | 63.9% |
| nightwatch | 70 | 37 | 0.0% | 54.3% |
| psychologist | 69 | 12 | 0.0% | 58.0% |
| magistrate | 67 | 14 | 0.0% | 71.6% |
| seer | 66 | 22 | 0.0% | 51.5% |
| executor | 63 | 14 | 0.0% | 52.4% |
| warden | 58 | 52 | 1.7% | 65.5% |
| augur | 54 | 11 | 0.0% | 44.4% |
| chronicler | 52 | 17 | 0.0% | 73.1% |
| monitor | 37 | 9 | 0.0% | 67.6% |
| martyr | 22 | 0 | 4.5% | 68.2% |
| veteran | 10 | 0 | 0.0% | 70.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling + demon | 262 | 68.7% | 238 | 56.7% | +12.0 (+3.5 to +20.4) |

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
| No kill night survived since the claim | 39 | 12.8% | – |
| One kill night survived | 207 | 40.6% | 36% |
| Two or more | 99 | 47.5% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 701 | 405 | 57.8% | 65% |
| Mid claim (worth 3) | 1039 | 460 | 44.3% | 41% |
| Low claim (worth 2) | 369 | 106 | 28.7% | – |
| Claim worth nothing now (spent, Martyr, ...) | 2888 | 402 | 13.9% | – |
| The Warden | 140 | 68 | 48.6% | 22% |
| Never claimed | 3086 | 249 | 8.1% | 8% |

- Strong good claimants hanged: 52 of 635 (8.2%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.80 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 132, Minion 143, both 0, neither 126 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 359 (0.17 a day across the town; reference about 0.4). Good askers naming evil: 257 of 293 (87.7%) (reference 81%).
- Lookouts kept by the player (bot cells only): 1371; saw someone 945; saw the Demon 496.
- Vouches for a claim: 0.39 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.40 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 60.
- Readings about others doubted: 0.58 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 27.41 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.06 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 223 of 351 (63.5%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 1797 kill choices (42 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 126 of 1755 (7.2%), and to spare its Demon frame in 347 of 1755 (19.8%).
- Evil reworking a made-up reading: 52 of 3163 (1.6%) of the checked readings (3216 made up, 53 never checked). Of the rest: kept 2680, slipped through unnoticed 205, held back 218, told true instead 8.
- "I lost the thread" in answer to a presented case: 681 of 15348 (4.4%) of fresh hearings ("that doesn't square with what I know": 101, apart).
- Spare the Delusional (smarter evil 3.1): evil took 128 kill candidates to be Delusional, 68 of 128 (53.1%) of them rightly; it saw through 68 of 368 (18.5%) of the real Delusional's candidacies. The spare changed the pick 17 times; 11 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 10 claimants poisoned (10 after a wrong poisoned reading, 0 after only true clears), declined 17, broke off 0. Kept poisoned 8 nights; of the 7 readings shared from them, 4 of 7 (57.1%) misled. Killed all the same while kept: 4.
- A failed kill's penalty lifted once its protector was gone: 10 candidacies; the Demon went back for them 7 times.
- Reading an unclaimed walker (smarter evil 3.5): 65 kill candidacies carried the walker bonus. Really a walking gift: 55 of 65 (84.6%); the Unrequited: 2; anything else: 8. The bonus changed the pick 27 times; 38 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 48 opportunities in 500 games (0.10 a game, 0.03 per evil soul); evil took 26 of 48 (54.2%). Told by gossip 19 times, at the meeting 23. Listeners noticed the swap 0 times (and an honest relay clashed 0 times).
- Contesting a relayed dead reading (Michael, Dec 21) in 500 games: no answers. Evil had 0 chances to answer a true relay and took 0.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.188, good 0.107, evil/good 1.76× (target about 1.5×, #1106). Of all accusations: evil 1059 of 2864 (37.0%), good 1131 of 4402 (25.7%). Evil borrowed the town's reason: 1005; held its tongue: 1127.
- The Revenant as evil's frame (#1107): dealt in 258 game(s); evil switched to it in 258 of 258 (100.0%); hanged in 120, with its curse ready in 113; evil won 101 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 662 of 18239 (3.6%) of good votes (3840 carried the preference); in 273 of 500 (54.6%) games.

**Case reach by badge** (each listener's first hearing of a presented case)

| Badge | Hearings | Accept / partial / reject | Mean move toward the claim | Moved against | Cards push against | Voted on the target that day | Voted yes | Of those votes, near the line |
|---|---|---|---|---|---|---|---|---|
| strong | 661 | 517 / 100 / 44 | +0.133 | 0.6% | 18.3% | 619 | 93.2% | 4.5% |
| damning | 22 | 7 / 13 / 2 | +0.068 | 4.5% | 9.1% | 21 | 100.0% | 0.0% |
| moderate | 1671 | 993 / 415 / 263 | +0.099 | 2.7% | 14.5% | 1481 | 81.0% | 9.3% |
| weak | 4180 | 1032 / 1552 / 1596 | +0.044 | 1.3% | 3.2% | 2580 | 59.8% | 11.7% |
| contradicts | 58 | 2 / 8 / 48 | +0.005 | 19.0% | 3.4% | 49 | 49.0% | 4.1% |
| ungraded | 2453 | 663 / 257 / 1533 | +0.025 | 8.4% | 0.0% | 2426 | 80.2% | 7.1% |
| none | 1651 | 154 / 582 / 915 | +0.022 | 6.2% | 2.6% | 1377 | 73.7% | 7.9% |

Near-the-line carry is a stand-in (no dry votes): of the listeners who voted on the case's target the same day, how many voted yes and how many sat within 0.05 of the line. It shows who was carried, not a before and after.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 97 | 500 | 5.15 |
| damning | 5 | 18 | 3.60 |
| moderate | 315 | 1361 | 4.32 |
| weak | 792 | 2252 | 2.84 |
| contradicts | 179 | 335 | 1.87 |
| none | 1792 | 3551 | 1.98 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| lamplighter | 339 | 31.9% | 14.5% |
| nightwatch | 316 | 10.8% | – |
| dowser | 283 | 37.5% | 27.4% |
| seer | 259 | 18.5% | 50.0% |
| gravedigger | 133 | 46.6% | – |
| surveyor | 106 | 29.2% | 50.0% |
| archivist | 98 | 0.0% | – |
| clerk | 86 | 3.5% | – |

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=500 games, 16320 good votes)

- Yes: 7830 (48.0%). Close: 1446 (8.9%). Pivotal: 2838 (17.4%); close and pivotal: 284 (1.7%).
- After a case about the nominee that day: 7190 votes, 5028 (69.9%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 7415 | 1335 |
| shared_execution_priority | 1037 | 170 |
| prefers_block | 662 | 293 |
| town_pressure | 612 | 120 |
| player_votes_yes | 512 | 105 |
| self_nomination | 182 | 2 |
| player_votes_no | 99 | 16 |
| revenant_curse | 97 | 10 |
| gravedigger_wants_hanging | 48 | 10 |
| ill_omened_cost | 38 | 12 |
| trusts_nominee | 29 | 9 |
| resentment | 10 | 2 |
| distrusts_nominator | 8 | 5 |

## The belief model at the vote, and the killer's traces

For each good voter's ballot, the voter's chance that the nominee is evil as the judge weighs it and as the voter acts on it (after the acting squash, the badge lift and the player's words), from the refresh the vote read (tools/sweep_taps.gd). Killer traces: each searched kill scene's place-trace left by the killer, and whether the town could see that the killer fits it (their work, or a haunt the player had learned by the end; a passing walker's trace is left out).

### 10 NPCs, bot insight 1.0 (n=500 games, 15989 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.036, mean size 0.047. On opposite sides of even odds: 1009 (6.3%), the acting value the higher in 60.
- On evil nominees (9446 ballots): judge 0.690, acting 0.645.
- On good nominees (6543 ballots): judge 0.461, acting 0.438.
- Searched killer place-traces: 1497. The killer's match visible to the town: 903 (60.3%); only through a haunt no card shows: 594 (39.7%); no match at all: 0 (0.0%).

## Where rapport, credibility and NPC trust come from

Every change to the three values, by the event that made it (sim/value_tally.gd). Share of movement is the source's absolute change over the value's total; a source at 40% or more is flagged dominant, under 1% near zero. Bot and passive cells are separate: a passive player does almost nothing, so its rapport and credibility rows show the town's own drift, not "no effect". Credibility moves only at dawn, toward the track record's target; "track record: <kind>" is each kind of claim's exact share of that move, beside the pull toward the middle, the declaration offset and the clamp.

### 10 NPCs, bot insight 1.0 (n=500 games)

**Rapport (NPCs' trust in the player):** per game, net +0.447, total movement 1.896.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| the Demonologist nominated me | 20.3% | 2.57 | -0.1500 | -0.3851 |  |
| a civil conversation with the Demonologist | 17.8% | 8.42 | +0.0400 | +0.3368 |  |
| the Demonologist voted to hang me | 9.3% | 2.20 | -0.0800 | -0.1757 |  |
| the Demonologist voted to spare me | 7.5% | 3.55 | +0.0399 | +0.1416 |  |
| time softens past slights | 5.8% | 4.81 | +0.0229 | +0.1102 |  |
| the Demonologist spared <someone>, whom I trust | 5.2% | 1.63 | +0.0600 | +0.0977 |  |
| the Demonologist spared me | 4.7% | 0.60 | +0.1485 | +0.0894 |  |
| the Demonologist was proven right about <someone> | 4.2% | 0.71 | +0.1123 | +0.0793 |  |
| the Demonologist kept their word | 2.6% | 1.11 | +0.0448 | +0.0498 |  |
| the Demonologist overruled my nomination | 2.5% | 0.60 | -0.0803 | -0.0483 |  |
| shared their gift with the Demonologist | 2.3% | 1.48 | +0.0300 | +0.0445 |  |
| the presented reports support the argument | 2.2% | 2.09 | +0.0200 | +0.0419 |  |
| the Demonologist warded their door | 2.0% | 0.74 | +0.0500 | +0.0371 |  |
| the Demonologist agreed with me | 1.3% | 1.21 | +0.0200 | +0.0242 |  |
| the Demonologist offered to watch over me tonight | 1.2% | 0.76 | +0.0300 | +0.0229 |  |
| the Demonologist disagreed with me | 1.1% | 0.72 | -0.0300 | -0.0215 |  |
| the Demonologist offered to keep watch for me tonight | 1.1% | 0.70 | +0.0300 | +0.0210 |  |
| the Demonologist's ward stopped the Demon at my door | 1.1% | 0.11 | +0.1959 | +0.0208 |  |
| pressed with # questions today | 1.1% | 0.51 | -0.0404 | -0.0204 |  |
| grief: the Demonologist voted to hang <someone> | 1.0% | 0.16 | -0.1159 | -0.0190 |  |
| grief: the Demonologist nominated <someone> | 0.9% | 0.10 | -0.1683 | -0.0165 | near zero |
| the Demonologist took stock of <someone> as I do | 0.9% | 0.82 | +0.0200 | +0.0163 | near zero |
| apology: the Demonologist voted to hang me | 0.7% | 0.33 | +0.0390 | +0.0130 | near zero |
| the Demonologist took stock of <someone> otherwise | 0.6% | 0.40 | -0.0300 | -0.0121 | near zero |
| the Demonologist padded a case with thin circumstantial smears | 0.5% | 1.21 | -0.0076 | -0.0093 | near zero |
| apology: the Demonologist disagreed with me | 0.4% | 0.45 | +0.0150 | +0.0068 | near zero |
| apology: the Demonologist nominated me | 0.3% | 0.15 | +0.0375 | +0.0058 | near zero |
| the Demonologist backed hanging <someone>, an innocent friend | 0.2% | 0.08 | -0.0595 | -0.0046 | near zero |
| apology: the Demonologist overruled my nomination | 0.2% | 0.09 | +0.0391 | +0.0035 | near zero |
| pressed again before the town about night #, when they were home | 0.2% | 0.08 | -0.0425 | -0.0034 | near zero |
| apology: pressed with # questions today | 0.2% | 0.16 | +0.0214 | +0.0033 | near zero |
| the Demonologist broke my confidence at the meeting | 0.2% | 0.02 | -0.1452 | -0.0029 | near zero |
| the Demonologist broke their word | 0.1% | 0.03 | -0.0800 | -0.0024 | near zero |
| apology: grief: the Demonologist voted to hang <someone> | 0.1% | 0.05 | +0.0399 | +0.0020 | near zero |
| the Demonologist spared <someone>, whom I suspect | 0.1% | 0.02 | -0.1000 | -0.0016 | near zero |
| apology: grief: the Demonologist nominated <someone> | 0.1% | 0.03 | +0.0406 | +0.0012 | near zero |
| the Demonologist kept my secret today | 0.0% | 0.03 | +0.0306 | +0.0008 | near zero |
| the Demonologist pressed me with evidence | 0.0% | 0.01 | -0.0633 | -0.0008 | near zero |
| the Demonologist pressed me before the town without cause | 0.0% | 0.02 | -0.0300 | -0.0007 | near zero |
| apology: the Demonologist took stock of <someone> otherwise | 0.0% | 0.04 | +0.0150 | +0.0006 | near zero |
| apology: the Demonologist backed hanging <someone>, an innocent friend | 0.0% | 0.02 | +0.0283 | +0.0005 | near zero |
| apology: the Demonologist broke their word | 0.0% | 0.01 | +0.0400 | +0.0005 | near zero |
| the presented reports argue against the claim | 0.0% | 0.01 | -0.0200 | -0.0003 | near zero |
| apology: the Demonologist pressed me with evidence | 0.0% | 0.01 | +0.0185 | +0.0002 | near zero |
| apology: pressed again before the town about night #, when they were home | 0.0% | 0.01 | +0.0251 | +0.0002 | near zero |
| apology: the Demonologist pressed me before the town without cause | 0.0% | 0.00 | +0.0150 | +0.0000 | near zero |

**Credibility (the player's track record):** per game, net +0.235, total movement 0.814.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| track record: nomination | 23.2% | 6.65 | +0.0220 | +0.1463 |  |
| track record: presented case | 20.1% | 7.22 | -0.0018 | -0.0130 |  |
| track record: voted to hang | 19.8% | 9.50 | +0.0088 | +0.0835 |  |
| pull toward the middle | 19.3% | 9.42 | -0.0091 | -0.0859 |  |
| track record: direct claim (accuse or defend) | 7.4% | 2.81 | +0.0161 | +0.0453 |  |
| track record: scorched sigil | 4.2% | 0.79 | +0.0437 | +0.0343 |  |
| track record: bare nomination | 4.2% | 1.46 | +0.0115 | +0.0168 |  |
| track record: answered a question | 0.9% | 0.54 | +0.0041 | +0.0022 | near zero |
| track record: took stock at the meeting | 0.8% | 0.47 | +0.0103 | +0.0049 | near zero |
| track record: said in conversation | 0.2% | 0.12 | +0.0082 | +0.0010 | near zero |

**NPCs' trust in each other:** per game, net -2.237, total movement 10.008.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| voted to hang me | 21.2% | 21.87 | -0.0971 | -2.1241 |  |
| agreement | 17.4% | 87.04 | +0.0200 | +1.7400 |  |
| nominated me | 13.4% | 5.99 | -0.2235 | -1.3384 |  |
| accused me | 12.9% | 13.19 | -0.0978 | -1.2890 |  |
| voted to spare me | 7.6% | 25.27 | +0.0300 | +0.7573 |  |
| accused me (sighting) | 6.2% | 1.88 | -0.3283 | -0.6185 |  |
| reading confirmed (moderate) | 4.4% | 5.56 | +0.0793 | +0.4405 |  |
| reading confirmed (known) | 3.4% | 2.33 | +0.1475 | +0.3432 |  |
| private share (gossip bond) | 3.4% | 16.81 | +0.0184 | +0.3100 |  |
| accused me (reading) | 3.1% | 1.00 | -0.3126 | -0.3114 |  |
| reading confirmed (small) | 1.9% | 4.80 | +0.0399 | +0.1917 |  |
| reading about others clashed with mine | 1.8% | 0.57 | -0.3121 | -0.1773 |  |
| hid an unrequited love | 1.6% | 0.57 | -0.2910 | -0.1647 |  |
| caught lying about another | 0.6% | 0.22 | -0.2854 | -0.0628 | near zero |
| confided in (listener) | 0.5% | 0.63 | +0.0796 | +0.0501 | near zero |
| confided in (teller) | 0.3% | 0.63 | +0.0400 | +0.0252 | near zero |
| grief: nominated a friend | 0.2% | 0.19 | -0.1114 | -0.0209 | near zero |
| warden save (warden) | 0.1% | 0.09 | +0.0964 | +0.0085 | near zero |
| warden save (saved) | 0.1% | 0.07 | +0.0816 | +0.0060 | near zero |
| warden save (withdrawn) | 0.0% | 0.01 | -0.0929 | -0.0013 | near zero |
| warden save (doubted) | 0.0% | 0.02 | -0.0500 | -0.0012 | near zero |

## Marked watch

- Games with Marked dealt: 126; with an evil Marked claim: 31.
- (a) The real holder was never hanged: 28 of 31 games with an evil Marked claim; 112 of 126 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 0 | — | 0 | 0 | 0 |
| Minion | 3 | +0.068 | 1 | 1 | 3 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (500 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 9959 | 0.50 | 4.60 | +0.56 (1406) | +0.35 (1851) | −0.43 (1212) | 43.2% | 33.2% | 1525 |
| gravedigger | 7595 | 0.30 | 5.16 | +0.17 (464) | +0.16 (776) | −0.21 (756) | 37.4% | 36.9% | 3243 |
| veteran | 486 | 0.30 | 2.31 | +0.56 (57) | +0.65 (16) | −0.19 (48) | 78.1% | 53.4% | 227 |
| archivist | 45347 | 0.29 | 5.89 | +0.61 (2230) | +0.57 (4103) | −0.19 (9017) | 35.2% | 34.3% | 11339 |
| monitor | 4478 | 0.29 | 3.92 | +0.20 (473) | +0.16 (815) | −0.20 (484) | 36.7% | 34.4% | 1132 |
| chronicler | 5949 | 0.27 | 3.39 | +0.32 (528) | +0.24 (641) | −0.21 (457) | 45.2% | 39.1% | 2712 |
| rumormonger | 48267 | 0.24 | 4.81 | +0.14 (9336) | +0.13 (14982) | −0.38 (2223) | 38.4% | 35.8% | 11608 |
| martyr | 2799 | 0.24 | 2.52 | – | – | −0.16 (507) | – | – | 1154 |
| augur | 755 | 0.23 | 2.25 | +0.18 (59) | +0.21 (107) | −0.15 (49) | 35.5% | 33.4% | 338 |
| surveyor | 38622 | 0.21 | 5.31 | +0.22 (4769) | +0.20 (7822) | −0.19 (4705) | 37.9% | 34.9% | 9413 |
| magistrate | 4154 | 0.21 | 2.41 | +0.22 (406) | +0.15 (654) | −0.20 (431) | 38.3% | 37.0% | 1567 |
| confessor | 10202 | 0.21 | 2.35 | +0.15 (1431) | +0.14 (3342) | −0.41 (762) | 30.0% | 30.6% | 2406 |
| secret_claim | 21012 | 0.20 | 5.85 | – | – | −0.11 (3776) | – | – | 7047 |
| sighting | 744 | 0.16 | 2.66 | +0.20 (45) | +0.14 (62) | −0.12 (131) | 42.1% | 31.6% | 15 |
| psychologist | 1599 | 0.15 | 1.21 | +0.38 (46) | +0.30 (92) | −0.10 (100) | 33.3% | 26.9% | 534 |
| claim | 6310 | 0.15 | 5.66 | – | – | −0.18 (155) | – | – | 329 |
| nightwatch | 365 | 0.14 | 1.22 | +0.23 (39) | +0.23 (51) | −0.11 (57) | 43.3% | 34.9% | 3 |
| gift_hint | 4980 | 0.14 | 0.41 | +0.06 (1041) | +0.06 (1793) | – | 36.7% | 36.2% | 708 |
| refusal | 23 | 0.13 | 0.18 | – | – | – | – | – | 0 |
| clerk | 26407 | 0.11 | 4.96 | +0.07 (3965) | +0.07 (6909) | −0.20 (1637) | 36.5% | 33.4% | 5005 |
| seer | 2568 | 0.11 | 5.90 | +0.09 (283) | +0.11 (715) | −0.10 (393) | 28.4% | 35.2% | 295 |
| registrar | 762 | 0.09 | 2.06 | +0.15 (20) | +0.15 (33) | −0.57 (6) | 37.7% | 37.1% | 36 |
| executor | 792 | 0.09 | 2.61 | – | +0.13 (2) | −0.23 (8) | 0.0% | 0.0% | 39 |
| trace | 56 | 0.08 | 0.21 | +0.09 (7) | +0.09 (17) | −0.06 (7) | 29.2% | 37.2% | 9 |
| sexton | 25 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 6281 | 0.50 | 4.25 | +0.53 (813) | +0.37 (1291) | −0.45 (785) | 38.6% | 31.8% | 976 |
| gravedigger | 5387 | 0.30 | 4.53 | +0.17 (340) | +0.16 (599) | −0.21 (437) | 36.2% | 36.2% | 2431 |
| veteran | 337 | 0.29 | 2.31 | +0.55 (34) | +0.55 (9) | −0.18 (29) | 79.1% | 55.7% | 180 |
| archivist | 18120 | 0.29 | 5.13 | +0.62 (729) | +0.55 (1384) | −0.19 (3040) | 34.5% | 33.1% | 6195 |
| chronicler | 3529 | 0.28 | 3.39 | +0.33 (262) | +0.24 (370) | −0.24 (229) | 41.5% | 36.1% | 1753 |
| monitor | 3150 | 0.27 | 3.92 | +0.20 (350) | +0.16 (630) | −0.20 (305) | 35.7% | 34.3% | 820 |
| rumormonger | 18827 | 0.24 | 4.81 | +0.14 (3006) | +0.13 (4918) | −0.35 (789) | 37.9% | 35.7% | 6290 |
| augur | 461 | 0.24 | 2.14 | +0.21 (33) | +0.23 (58) | −0.16 (22) | 36.3% | 33.0% | 226 |
| martyr | 1348 | 0.22 | 2.52 | – | – | −0.15 (200) | – | – | 664 |
| surveyor | 15075 | 0.21 | 5.31 | +0.22 (1533) | +0.19 (2627) | −0.19 (1576) | 36.9% | 34.9% | 5146 |
| magistrate | 2921 | 0.21 | 2.17 | +0.22 (296) | +0.15 (480) | −0.23 (272) | 38.1% | 37.0% | 1161 |
| confessor | 7481 | 0.21 | 2.35 | +0.15 (1012) | +0.14 (2516) | −0.43 (530) | 28.7% | 29.8% | 1845 |
| secret_claim | 9734 | 0.20 | 5.76 | – | – | −0.11 (1442) | – | – | 4100 |
| sighting | 727 | 0.16 | 2.66 | +0.19 (43) | +0.14 (62) | −0.12 (128) | 41.0% | 31.6% | 15 |
| claim | 2828 | 0.16 | 5.66 | – | – | −0.18 (92) | – | – | 253 |
| psychologist | 944 | 0.15 | 1.21 | +0.34 (31) | +0.26 (43) | −0.10 (44) | 41.9% | 27.5% | 354 |
| nightwatch | 358 | 0.14 | 1.22 | +0.23 (39) | +0.21 (48) | −0.11 (57) | 44.8% | 34.8% | 3 |
| gift_hint | 1864 | 0.13 | 0.41 | +0.06 (330) | +0.06 (597) | – | 35.6% | 35.3% | 394 |
| refusal | 23 | 0.13 | 0.18 | – | – | – | – | – | 0 |
| clerk | 9243 | 0.12 | 4.96 | +0.08 (1125) | +0.07 (2081) | −0.21 (504) | 35.1% | 32.4% | 2523 |
| seer | 1802 | 0.11 | 4.68 | +0.09 (168) | +0.11 (465) | −0.09 (288) | 26.5% | 33.9% | 198 |
| registrar | 507 | 0.11 | 2.06 | +0.15 (20) | +0.15 (33) | −0.57 (6) | 37.7% | 37.1% | 36 |
| executor | 434 | 0.10 | 2.61 | – | +0.13 (2) | −0.23 (8) | 0.0% | 0.0% | 39 |
| trace | 56 | 0.08 | 0.21 | +0.09 (7) | +0.09 (17) | −0.06 (7) | 29.2% | 37.2% | 9 |
| sexton | 18 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 41.2% / 37.9% (6415) | – | 23.9% / 26.1% (1509) | – | 25.1% of 1963 | 30.8% of 965 | 1003 (−0.64) / 236 (+0.32) | 261 (−0.29) / 185 (+1.23) |
| archivist | 48.7% / 37.1% (1444) | 0.0% / 36.3% (88) | 4.5% / 22.7% (581) | – | 33.8% of 6152 | 30.7% of 2354 | 451 (−0.16) / 100 (+0.36) | 129 (−0.10) / 119 (+0.42) |
| surveyor | 45.2% / 38.8% (2869) | 17.3% / 38.3% (75) | 18.3% / 25.4% (1216) | – | 30.5% of 3445 | 32.1% of 1311 | 530 (−0.06) / 18 (+0.20) | 217 (−0.07) / 27 (+0.85) |
| secret_claim | – | – | – | – | 41.1% of 1102 | 29.1% of 3396 | 0 / 299 (+0.56) | 0 / 837 (+0.92) |
| clerk | 44.9% / 36.6% (1979) | 23.0% / 33.8% (196) | 18.6% / 24.0% (1031) | – | 14.0% of 1220 | 46.0% of 569 | 960 (−0.06) / 143 (+0.21) | 371 (−0.07) / 90 (+0.39) |
| confessor | 40.4% / 35.0% (1359) | 31.0% / 40.3% (42) | 21.2% / 26.4% (2127) | – | 28.6% of 818 | 51.3% of 493 | 190 (−0.16) / 112 (+0.27) | 343 (−0.12) / 49 (+0.35) |
| dowser | 49.8% / 34.7% (1369) | 9.8% / 37.5% (61) | 18.5% / 25.6% (674) | – | 22.8% of 2172 | 32.5% of 653 | 135 (−0.26) / 10 (+0.55) | 46 (−0.07) / 16 (+0.59) |
| gravedigger | 47.8% / 47.6% (433) | 37.9% / 37.9% (95) | 23.6% / 23.7% (411) | – | 29.8% of 920 | 23.2% of 621 | 175 (−0.13) / 24 (+1.71) | 161 (−0.10) / 55 (+1.53) |
| chronicler | 49.0% / 42.0% (412) | – | 27.3% / 25.0% (220) | – | 32.8% of 467 | 23.8% of 319 | 167 (−0.38) / 37 (+0.25) | 90 (−0.32) / 64 (+0.89) |
| monitor | 39.6% / 37.7% (756) | 22.2% / 34.3% (9) | 22.8% / 22.1% (215) | – | 34.9% of 650 | 25.0% of 272 | 176 (−0.88) / 108 (+0.25) | 38 (−0.72) / 68 (+1.56) |
| magistrate | 50.6% / 41.3% (409) | 38.9% / 47.9% (18) | 23.5% / 31.4% (349) | – | 30.3% of 545 | 41.6% of 243 | 97 (−0.13) / 4 (+0.11) | 60 (−0.07) / 23 (+0.21) |
| claim | – | – | – | – | 50.5% of 97 | 29.5% of 146 | 36 (−0.07) / 1517 (+0.12) | 53 (−0.08) / 726 (+0.22) |
| gift_hint | 42.0% / 41.9% (400) | 66.7% / 72.2% (9) | 30.1% / 29.5% (518) | – | – | – | 292 (−0.32) / 0 | 240 (−0.33) / 0 |
| seer | 34.1% / 36.1% (457) | 29.3% / 39.7% (41) | 0.0% / 24.9% (135) | – | 36.4% of 656 | 29.9% of 87 | 124 (−0.17) / 17 (+0.39) | 0 / 30 (+0.16) |
| martyr | – | – | – | – | 35.4% of 441 | 38.8% of 49 | 18 (−0.06) / 106 (+0.54) | 0 / 13 (+0.39) |
| psychologist | 59.4% / 35.8% (32) | – | 28.6% / 21.1% (42) | – | 26.7% of 105 | 12.3% of 130 | 106 (−0.10) / 1 (+0.05) | 140 (−0.08) / 26 (+0.31) |
| sighting | 46.9% / 35.9% (64) | 100.0% / 33.3% (1) | 25.7% / 22.9% (35) | 60.0% / 37.5% (5) | 33.2% of 328 | 20.0% of 75 | 0 / 124 (+0.20) | 7 (−0.33) / 55 (+0.30) |
| registrar | 36.4% / 29.3% (33) | – | 40.0% / 50.0% (20) | – | 15.4% of 13 | 66.7% of 6 | 268 (−0.06) / 1 (+0.37) | 115 (−0.07) / 0 |
| augur | 40.9% / 38.3% (44) | – | 31.9% / 28.1% (47) | – | 33.3% of 42 | 19.5% of 41 | 14 (−0.68) / 12 (+0.28) | 26 (−0.46) / 9 (+0.39) |
| executor | – | – | 0.0% / 0.0% (2) | – | 47.1% of 17 | 0.0% of 2 | 237 (−0.06) / 0 | 121 (−0.07) / 0 |
| nightwatch | 47.6% / 35.4% (82) | – | 0.0% / 25.0% (5) | – | 25.8% of 178 | 15.9% of 69 | 13 (−0.15) / 3 (+0.25) | 0 / 5 (+0.06) |
| veteran | 79.1% / 55.7% (43) | – | – | – | 33.0% of 88 | – | 26 (−0.48) / 0 | – |
| trace | – | – | – | 29.2% / 37.2% (24) | – | – | – | – |
| refusal | – | – | – | – | – | – | 0 / 6 (+0.18) | 0 / 17 (+0.11) |
| sexton | – | – | – | – | – | – | 16 (−0.06) / 0 | 2 (−0.05) / 0 |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibi+lamplighterx2+nightwatchx3+refusal+sightingx3+trace | 18 | 2.14 | 5.13 | – | – | −1.94 (2) | – | – | 0 |
| item:alibix2+lamplighter+nightwatchx3+refusal+sightingx4 | 17 | 2.03 | 5.64 | – | – | −2.07 (2) | – | – | 0 |
| item:alibix6+lamplighterx3+nightwatchx2+sightingx12 | 18 | 1.92 | 4.27 | – | – | – | – | – | 0 |
| item:alibix5+lamplighterx2+nightwatchx2+sightingx11 | 27 | 1.90 | 4.53 | – | – | −1.15 (3) | – | – | 0 |
| item:alibix5+nightwatchx2+refusalx2+sightingx8+warden | 18 | 1.90 | 3.57 | – | – | −1.72 (2) | – | – | 4 |
| item:alibix2+lamplighterx2+nightwatchx3+refusal+sightingx2+trace | 26 | 1.85 | 5.50 | – | – | −1.27 (3) | – | – | 2 |
| item:alibix4+nightwatchx3+sightingx9+trace | 18 | 1.72 | 5.30 | – | – | −1.03 (1) | – | – | 0 |
| item:alibix4+nightwatchx2+refusalx2+sightingx6 | 18 | 1.72 | 3.32 | – | – | −1.80 (2) | – | – | 2 |
| core:alibix3+clerk+confessorx3+gravediggerx2+lamplighterx2+magistratex2+seerx4+sightingx11+surveyor+tracex2 | 18 | 1.71 | 3.80 | – | – | – | – | – | 2 |
| item:alibix3+lamplighterx3+nightwatchx3+sightingx9+tracex2 | 18 | 1.69 | 4.59 | – | – | – | – | – | 4 |
| core:alibix2+archivist+augurx2+claim+clerk+executorx2+gravediggerx2+locationx5+nightwatch+psychologist+refusal+registrarx2+sightingx6+trace | 18 | 1.66 | 5.52 | – | – | −1.20 (2) | – | – | 0 |
| item:alibix3+lamplighterx3+nightwatchx2+sightingx5+tracex2 | 27 | 1.63 | 4.50 | – | – | −1.08 (5) | – | – | 3 |
| item:alibix5+nightwatchx3+sightingx9+trace | 26 | 1.63 | 3.44 | – | – | −1.23 (2) | – | – | 2 |
| item:alibix5+lamplighterx2+nightwatch+sightingx9+trace | 27 | 1.61 | 2.82 | – | – | −1.33 (3) | – | – | 0 |
| item:alibi+lamplighterx2+nightwatchx2+refusal+sightingx6+trace | 18 | 1.60 | 2.26 | – | – | −1.38 (4) | – | – | 0 |
| item:alibix3+nightwatchx4+sightingx7+trace | 18 | 1.60 | 4.00 | – | – | −2.60 (1) | – | – | 5 |
| item:alibix2+lamplighterx3+nightwatchx2+refusal+sightingx7+trace | 17 | 1.58 | 4.66 | – | – | – | – | – | 3 |
| item:alibix4+lamplighterx4+nightwatchx4+refusal+sightingx8 | 18 | 1.57 | 4.54 | – | – | – | – | – | 5 |
| item:alibix3+nightwatchx4+sightingx3 | 17 | 1.56 | 3.20 | – | – | −2.29 (2) | – | – | 2 |
| item:alibix7+nightwatchx2+refusal+sightingx12 | 16 | 1.53 | 3.60 | – | – | – | – | – | 4 |
| item:alibix4+nightwatchx4+sightingx7+trace | 18 | 1.52 | 4.31 | – | – | – | – | – | 2 |
| item:alibix3+lamplighterx3+nightwatch+refusalx2+sightingx5 | 18 | 1.52 | 3.85 | – | – | – | – | – | 4 |
| item:alibi+lamplighterx3+nightwatchx3+refusal+sightingx3+tracex2 | 18 | 1.51 | 3.65 | – | – | −1.89 (2) | – | – | 4 |
| item:alibix3+lamplighter+nightwatchx2+refusal+sightingx2 | 18 | 1.50 | 3.60 | – | – | −0.56 (2) | – | – | 2 |
| item:alibix3+nightwatchx2+sightingx8 | 26 | 1.48 | 5.36 | +0.12 (2) | +0.12 (2) | −0.84 (2) | 50.0% | 40.0% | 1 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:confessorx2+location+magistratex2+rumormonger+surveyor | 10 | 0.58 | 2.12 | – | – | – | – | – | 4 |
| player:archivist+context+location+refusal+registrar | 17 | 0.46 | 0.65 | – | +0.36 (1) | −0.50 (6) | 0.0% | 66.7% | 4 |
| npc:archivist+claim+clerk+rumormonger+sighting | 15 | 0.41 | 1.66 | +1.04 (3) | – | −0.25 (3) | 100.0% | 77.8% | 1 |
| npc:archivist+clerk+confessorx3+rumormonger+seer | 11 | 0.37 | 1.17 | – | – | −0.33 (1) | – | – | 2 |
| player:alibi+archivist+clerk+contextx2+trace | 15 | 0.34 | 0.77 | – | +0.07 (1) | −0.05 (1) | 0.0% | 50.0% | 0 |
| npc:archivist+dowser+seerx2 | 12 | 0.33 | 1.22 | +0.24 (2) | – | – | 100.0% | 66.7% | 5 |
| npc:chronicler+dowserx3 | 12 | 0.33 | 1.13 | +0.27 (1) | +0.24 (1) | – | 50.0% | 33.3% | 6 |
| player:context+dowser+refusal+registrar+sighting | 12 | 0.33 | 1.11 | – | – | – | – | – | 2 |
| player:archivist+dowser+nightwatchx2 | 62 | 0.32 | 2.30 | +0.29 (9) | – | – | 100.0% | 41.3% | 21 |
| npc:confessor+monitorx2+rumormonger+surveyor | 23 | 0.32 | 1.67 | – | +0.11 (1) | – | 0.0% | 33.3% | 9 |
| npc:archivist+clerk+confessorx2+evening+executorx2+rumormonger | 19 | 0.31 | 0.83 | +0.27 (2) | – | – | 100.0% | 100.0% | 8 |
| npc:confessor+nightwatch+rumormonger+sightingx2 | 57 | 0.31 | 1.89 | +0.08 (4) | – | −0.11 (7) | 100.0% | 47.5% | 8 |
| npc:archivist+clerk+dowser+registrarx2+rumormonger+sightingx2 | 66 | 0.30 | 0.91 | – | +0.21 (4) | −0.34 (3) | 0.0% | 16.2% | 9 |
| npc:clerk+psychologist+trace | 16 | 0.30 | 1.17 | – | – | −0.11 (3) | – | – | 2 |
| npc:archivist+chronicler+sighting | 15 | 0.29 | 1.05 | – | – | −0.21 (1) | – | – | 5 |
| npc:confessor+lamplighterx2+nightwatchx2+trace | 14 | 0.29 | 1.19 | +0.15 (2) | +0.13 (4) | – | 33.3% | 36.7% | 3 |
| npc:alibi+augurx3+monitor+nightwatch+refusal+sighting | 15 | 0.29 | 0.83 | +0.24 (2) | – | −0.80 (2) | 100.0% | 100.0% | 7 |
| npc:chronicler+confessorx2+psychologist+rumormonger | 11 | 0.28 | 1.24 | – | – | – | – | – | 5 |
| npc:archivist+magistrate+registrar+rumormonger+secret_claim | 65 | 0.28 | 1.68 | +0.14 (2) | +0.09 (1) | −0.12 (9) | 66.7% | 38.9% | 14 |
| npc:dowser+lamplighter+nightwatchx2+trace | 31 | 0.28 | 2.34 | +0.17 (1) | – | −0.08 (3) | 100.0% | 25.0% | 9 |
| npc:archivist+clerk | 15 | 0.27 | 1.65 | – | +0.19 (3) | – | 0.0% | 25.0% | 4 |
| npc:archivist+chronicler+clerk+confessorx2+dowser+registrar+rumormonger | 30 | 0.27 | 1.65 | +0.11 (1) | +0.07 (1) | – | 50.0% | 33.3% | 0 |
| player:dowserx2+locationx2 | 21 | 0.27 | 0.93 | +0.89 (2) | +0.10 (1) | −0.50 (1) | 66.7% | 25.0% | 9 |
| npc:archivist+augurx2+chronicler | 19 | 0.26 | 0.87 | +0.09 (2) | – | −0.11 (1) | 100.0% | 100.0% | 6 |
| npc:clerk+dowserx3+registrarx2+rumormonger+sighting | 26 | 0.26 | 1.27 | – | – | – | – | – | 12 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 1
  - Most common lines:
    - 1× `SCRIPT ERROR: Invalid access to property or key of type 'String' on a base object of type 'Dictionary'.`
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 328.4 | 693.3 | 1712.0 |

Slowest seeds: 100352 (10 NPCs bot, 1712 s), 100300 (10 NPCs bot, 1651 s), 100386 (10 NPCs bot, 1636 s), 100098 (10 NPCs bot, 1560 s), 100449 (10 NPCs bot, 1528 s), 100485 (10 NPCs bot, 1261 s), 100106 (10 NPCs bot, 1253 s), 100478 (10 NPCs bot, 1210 s), 100012 (10 NPCs bot, 1183 s), 100343 (10 NPCs bot, 1142 s), 100092 (10 NPCs bot, 1105 s), 100387 (10 NPCs bot, 1041 s), 100124 (10 NPCs bot, 948 s), 100403 (10 NPCs bot, 945 s), 100296 (10 NPCs bot, 934 s), 100474 (10 NPCs bot, 933 s), 100080 (10 NPCs bot, 926 s), 100301 (10 NPCs bot, 919 s), 100383 (10 NPCs bot, 913 s), 100013 (10 NPCs bot, 906 s)

