# Balance sweep report

Records: 1000 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `58427b56bd`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 500 | 69.8% (65.6%–73.7%) | 4.31 | 0.71 | 1.99 | 2.48 | 4.8% | 0.11 |
| 10 NPCs, passive | 500 | 35.2% (31.1%–39.5%) | 4.97 | 1.13 | 1.43 | 2.91 | 1.4% | 0.15 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 8.45 | 10.0% | 25.1% | 3.40 | 10.0% | 9.3% | 7.5% |
| 10 NPCs, passive | 11.07 | 9.9% | 36.0% | 5.07 | 20.9% | 20.5% | 18.4% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=500)

- The Demon's host was executed.: 349 (69.8%)
- Only two townsfolk remain and the Demon still walks among them.: 108 (21.6%)
- No good soul remains.: 43 (8.6%)
- Demon evidence on the board: 99.6% of games; good win rate 69.7% of 498
- Demon evidence reachable: 74.4% of games; good win rate 68.0% of 372
- Neither: 0.4% of games; good win rate 100.0% of 2
- Deal fallback (guarantees or night-walker band not met): 0 games

**10 NPCs, passive** (n=500)

- The Demon's host was executed.: 176 (35.2%)
- Only two townsfolk remain and the Demon still walks among them.: 163 (32.6%)
- No good soul remains.: 161 (32.2%)
- Demon evidence on the board: 75.8% of games; good win rate 38.8% of 379
- Demon evidence reachable: 100.0% of games; good win rate 35.2% of 500
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, bot insight 1.0

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| dowser | 190 | 78.4% | 310 | 64.5% | +13.9 (+6.0 to +21.8) **\*** |
| nightwatch | 167 | 74.3% | 333 | 67.6% | +6.7 (-1.6 to +15.0) |
| monitor | 122 | 74.6% | 378 | 68.3% | +6.3 (-2.7 to +15.4) |
| veteran | 115 | 73.9% | 385 | 68.6% | +5.3 (-3.9 to +14.6) |
| clerk | 296 | 72.0% | 204 | 66.7% | +5.3 (-3.0 to +13.5) |
| confessor | 129 | 65.9% | 371 | 71.2% | -5.3 (-14.7 to +4.1) |
| martyr | 111 | 65.8% | 389 | 71.0% | -5.2 (-15.1 to +4.7) |
| psychologist | 81 | 74.1% | 419 | 69.0% | +5.1 (-5.4 to +15.6) |
| surveyor | 264 | 67.4% | 236 | 72.5% | -5.0 (-13.1 to +3.0) |
| chronicler | 100 | 66.0% | 400 | 70.8% | -4.7 (-15.0 to +5.5) |
| archivist | 264 | 67.8% | 236 | 72.0% | -4.2 (-12.3 to +3.8) |
| gravedigger | 183 | 67.2% | 317 | 71.3% | -4.1 (-12.5 to +4.3) |
| magistrate | 99 | 66.7% | 401 | 70.6% | -3.9 (-14.2 to +6.4) |
| augur | 112 | 67.0% | 388 | 70.6% | -3.7 (-13.5 to +6.2) |
| sexton | 100 | 67.0% | 400 | 70.5% | -3.5 (-13.7 to +6.7) |
| executor | 83 | 67.5% | 417 | 70.3% | -2.8 (-13.8 to +8.2) |
| medium | 160 | 68.1% | 340 | 70.6% | -2.5 (-11.2 to +6.2) |
| registrar | 242 | 69.0% | 258 | 70.5% | -1.5 (-9.6 to +6.5) |
| warden | 137 | 70.8% | 363 | 69.4% | +1.4 (-7.6 to +10.3) |
| lamplighter | 143 | 70.6% | 357 | 69.5% | +1.2 (-7.7 to +10.0) |
| seer | 110 | 69.1% | 390 | 70.0% | -0.9 (-10.7 to +8.9) |
| rumormonger | 292 | 69.5% | 208 | 70.2% | -0.7 (-8.8 to +7.5) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling | 262 | 71.8% | 238 | 67.6% | +4.1 (-4.0 to +12.2) |
| revenant | 258 | 68.2% | 242 | 71.5% | -3.3 (-11.3 to +4.8) |
| poisoner | 240 | 68.8% | 260 | 70.8% | -2.0 (-10.1 to +6.0) |
| scion | 240 | 70.4% | 260 | 69.2% | +1.2 (-6.9 to +9.2) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| ill_omened | 127 | 81.1% | 373 | 66.0% | +15.2 (+6.8 to +23.5) **\*** |
| unrequited | 112 | 64.3% | 388 | 71.4% | -7.1 (-17.1 to +2.8) |
| delusional | 135 | 65.2% | 365 | 71.5% | -6.3 (-15.6 to +3.0) |
| marked | 126 | 68.3% | 374 | 70.3% | -2.1 (-11.4 to +7.3) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 4 night-walkers | 180 | 67.2% | 320 | 71.2% | -4.0 (-12.5 to +4.4) |
| 3 night-walkers | 235 | 71.1% | 265 | 68.7% | +2.4 (-5.7 to +10.4) |
| 5 night-walkers | 85 | 71.8% | 415 | 69.4% | +2.4 (-8.2 to +12.9) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 296 | 3.7 | 4.1% | 9.1% | 95.9% |
| rumormonger | 292 | 3.8 | 4.1% | 14.4% | 97.3% |
| surveyor | 264 | 3.8 | 5.3% | 14.8% | 94.3% |
| archivist | 264 | 3.5 | 5.7% | 14.4% | 95.8% |
| registrar | 242 | 2.3 | 41.3% | 5.4% | 78.1% |
| dowser | 190 | 2.2 | 42.1% | 8.4% | 90.0% |
| gravedigger | 183 | 2.0 | 45.9% | 9.3% | 86.3% |
| nightwatch | 167 | 2.0 | 56.3% | 6.6% | 86.2% |
| medium | 160 | 2.5 | 32.5% | 8.1% | 84.4% |
| lamplighter | 143 | 2.1 | 36.4% | 9.1% | 76.9% |
| warden | 137 | 2.4 | 38.0% | 6.6% | 85.4% |
| confessor | 129 | 2.3 | 41.9% | 7.0% | 91.5% |
| monitor | 122 | 2.5 | 26.2% | 4.9% | 82.0% |
| veteran | 115 | 4.2 | 3.5% | 7.8% | 98.3% |
| augur | 112 | 2.3 | 40.2% | 1.8% | 79.5% |
| martyr | 111 | 3.0 | 9.0% | 8.1% | 91.0% |
| seer | 110 | 2.3 | 39.1% | 5.5% | 80.0% |
| chronicler | 100 | 3.2 | 10.0% | 14.0% | 81.0% |
| sexton | 100 | 2.8 | 20.0% | 14.0% | 78.0% |
| magistrate | 99 | 2.5 | 32.3% | 8.1% | 85.9% |
| executor | 83 | 2.3 | 36.1% | 10.8% | 81.9% |
| psychologist | 81 | 2.7 | 25.9% | 6.2% | 81.5% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 118 | 69 | 0.0% | 66.1% |
| surveyor | 104 | 17 | 2.9% | 65.4% |
| archivist | 97 | 22 | 4.1% | 66.0% |
| gravedigger | 95 | 23 | 3.2% | 67.4% |
| rumormonger | 87 | 18 | 8.0% | 71.3% |
| clerk | 85 | 22 | 2.4% | 70.6% |
| dowser | 84 | 25 | 0.0% | 72.6% |
| registrar | 73 | 16 | 1.4% | 83.6% |
| lamplighter | 73 | 50 | 0.0% | 61.6% |
| medium | 71 | 44 | 1.4% | 60.6% |
| psychologist | 70 | 12 | 0.0% | 58.6% |
| nightwatch | 69 | 37 | 0.0% | 62.3% |
| magistrate | 67 | 14 | 0.0% | 68.7% |
| seer | 66 | 22 | 0.0% | 60.6% |
| executor | 60 | 14 | 0.0% | 63.3% |
| warden | 60 | 52 | 1.7% | 68.3% |
| augur | 57 | 12 | 0.0% | 52.6% |
| chronicler | 56 | 18 | 0.0% | 75.0% |
| monitor | 37 | 9 | 0.0% | 67.6% |
| martyr | 25 | 2 | 0.0% | 72.0% |
| sexton | 10 | 1 | 0.0% | 80.0% |
| veteran | 10 | 1 | 0.0% | 60.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

### 10 NPCs, passive

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 167 | 48.5% | 333 | 28.5% | +20.0 (+11.0 to +29.0) **\*** |
| dowser | 190 | 43.7% | 310 | 30.0% | +13.7 (+5.0 to +22.4) **\*** |
| confessor | 129 | 26.4% | 371 | 38.3% | -11.9 (-21.0 to -2.8) **\*** |
| executor | 83 | 26.5% | 417 | 36.9% | -10.4 (-21.0 to +0.1) |
| veteran | 115 | 42.6% | 385 | 33.0% | +9.6 (-0.6 to +19.8) |
| magistrate | 99 | 28.3% | 401 | 36.9% | -8.6 (-18.7 to +1.4) |
| clerk | 296 | 31.8% | 204 | 40.2% | -8.4 (-17.0 to +0.1) |
| gravedigger | 183 | 30.1% | 317 | 38.2% | -8.1 (-16.6 to +0.4) |
| registrar | 242 | 31.4% | 258 | 38.8% | -7.4 (-15.7 to +1.0) |
| sexton | 100 | 40.0% | 400 | 34.0% | +6.0 (-4.7 to +16.7) |
| archivist | 264 | 37.9% | 236 | 32.2% | +5.7 (-2.7 to +14.0) |
| chronicler | 100 | 32.0% | 400 | 36.0% | -4.0 (-14.3 to +6.3) |
| augur | 112 | 32.1% | 388 | 36.1% | -3.9 (-13.8 to +5.9) |
| surveyor | 264 | 33.7% | 236 | 36.9% | -3.2 (-11.5 to +5.2) |
| seer | 110 | 37.3% | 390 | 34.6% | +2.7 (-7.5 to +12.9) |
| lamplighter | 143 | 37.1% | 357 | 34.5% | +2.6 (-6.7 to +11.9) |
| psychologist | 81 | 37.0% | 419 | 34.8% | +2.2 (-9.3 to +13.7) |
| medium | 160 | 33.8% | 340 | 35.9% | -2.1 (-11.1 to +6.8) |
| warden | 137 | 36.5% | 363 | 34.7% | +1.8 (-7.6 to +11.2) |
| monitor | 122 | 34.4% | 378 | 35.4% | -1.0 (-10.7 to +8.7) |
| rumormonger | 292 | 35.6% | 208 | 34.6% | +1.0 (-7.5 to +9.5) |
| martyr | 111 | 35.1% | 389 | 35.2% | -0.1 (-10.2 to +10.0) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling | 262 | 38.2% | 238 | 31.9% | +6.2 (-2.1 to +14.6) |
| revenant | 258 | 32.6% | 242 | 38.0% | -5.5 (-13.8 to +2.9) |
| poisoner | 240 | 33.3% | 260 | 36.9% | -3.6 (-12.0 to +4.8) |
| scion | 240 | 36.7% | 260 | 33.8% | +2.8 (-5.6 to +11.2) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 135 | 23.7% | 365 | 39.5% | -15.7 (-24.5 to -7.0) **\*** |
| ill_omened | 127 | 42.5% | 373 | 32.7% | +9.8 (-0.0 to +19.6) |
| marked | 126 | 38.1% | 374 | 34.2% | +3.9 (-5.9 to +13.6) |
| unrequited | 112 | 37.5% | 388 | 34.5% | +3.0 (-7.2 to +13.1) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 5 night-walkers | 85 | 47.1% | 415 | 32.8% | +14.3 (+2.8 to +25.8) **\*** |
| 3 night-walkers | 235 | 31.5% | 265 | 38.5% | -7.0 (-15.3 to +1.3) |
| 4 night-walkers | 180 | 34.4% | 320 | 35.6% | -1.2 (-9.9 to +7.5) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 296 | 4.3 | 6.1% | 22.3% | 97.0% |
| rumormonger | 292 | 4.3 | 4.1% | 22.9% | 96.9% |
| surveyor | 264 | 4.2 | 7.2% | 22.7% | 95.5% |
| archivist | 264 | 4.1 | 6.1% | 26.1% | 96.6% |
| registrar | 242 | 2.7 | 38.0% | 15.7% | 85.1% |
| dowser | 190 | 2.3 | 50.0% | 14.7% | 88.9% |
| gravedigger | 183 | 2.5 | 47.0% | 12.0% | 88.5% |
| nightwatch | 167 | 2.0 | 52.1% | 5.4% | 85.6% |
| medium | 160 | 2.8 | 29.4% | 18.8% | 87.5% |
| lamplighter | 143 | 2.7 | 32.9% | 9.1% | 85.3% |
| warden | 137 | 2.6 | 43.8% | 5.1% | 89.1% |
| confessor | 129 | 2.5 | 44.2% | 10.9% | 91.5% |
| monitor | 122 | 3.0 | 31.1% | 6.6% | 86.1% |
| veteran | 115 | 3.8 | 8.7% | 19.1% | 94.8% |
| augur | 112 | 2.3 | 55.4% | 5.4% | 76.8% |
| martyr | 111 | 3.4 | 8.1% | 16.2% | 92.8% |
| seer | 110 | 2.4 | 45.5% | 7.3% | 83.6% |
| sexton | 100 | 2.8 | 36.0% | 11.0% | 77.0% |
| chronicler | 100 | 3.6 | 15.0% | 23.0% | 82.0% |
| magistrate | 99 | 2.6 | 37.4% | 10.1% | 86.9% |
| executor | 83 | 3.2 | 22.9% | 16.9% | 91.6% |
| psychologist | 81 | 3.0 | 24.7% | 8.6% | 87.7% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 120 | 69 | 0.0% | 51.7% |
| surveyor | 107 | 17 | 4.7% | 51.4% |
| archivist | 96 | 22 | 2.1% | 53.1% |
| gravedigger | 91 | 22 | 0.0% | 45.1% |
| dowser | 86 | 25 | 2.3% | 45.3% |
| clerk | 86 | 22 | 3.5% | 57.0% |
| rumormonger | 85 | 18 | 5.9% | 48.2% |
| registrar | 76 | 18 | 0.0% | 53.9% |
| lamplighter | 75 | 49 | 0.0% | 46.7% |
| nightwatch | 73 | 37 | 2.7% | 31.5% |
| psychologist | 70 | 12 | 0.0% | 41.4% |
| medium | 70 | 44 | 0.0% | 38.6% |
| magistrate | 68 | 14 | 0.0% | 51.5% |
| seer | 66 | 21 | 0.0% | 48.5% |
| executor | 65 | 15 | 0.0% | 43.1% |
| warden | 58 | 52 | 0.0% | 39.7% |
| chronicler | 56 | 17 | 0.0% | 44.6% |
| augur | 56 | 11 | 0.0% | 35.7% |
| monitor | 37 | 9 | 0.0% | 59.5% |
| martyr | 25 | 1 | 8.0% | 48.0% |
| sexton | 12 | 3 | 0.0% | 50.0% |
| veteran | 12 | 2 | 0.0% | 33.3% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|
| 10 | 10 NPCs, bot insight 1.0 | 500 | 203 (40.6%) | 30 (6.0%) | 146 | 121 |

## Watch list (Michael, Dec 13)

The items under "Watch in the next sweeps" in docs/balance_sweep.md, with the reference figure where there is one. Claim worth is the public record's (Evil.public_claim_value), the Warden kept apart. Records from before the watch are skipped.

### 10 NPCs, bot insight 1.0 (n=500)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 48 | 22.9% | – |
| One kill night survived | 253 | 36.0% | 36% |
| Two or more | 112 | 42.0% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 735 | 396 | 53.9% | 65% |
| Mid claim (worth 3) | 915 | 420 | 45.9% | 41% |
| Low claim (worth 2) | 350 | 124 | 35.4% | – |
| Claim worth nothing now (spent, Martyr, ...) | 2994 | 300 | 10.0% | – |
| The Warden | 144 | 68 | 47.2% | 22% |
| Never claimed | 2995 | 316 | 10.6% | 8% |

- Strong good claimants hanged: 44 of 610 (7.2%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.71 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 112, Minion 126, both 0, neither 117 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 364 (0.17 a day across the town; reference about 0.4). Good askers naming evil: 256 of 289 (88.6%) (reference 81%).
- Lookouts kept by the player (bot cells only): 1332; saw someone 910; saw the Demon 483.
- Vouches for a claim: 0.37 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.33 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 45.
- Readings about others doubted: 0.62 a game.
- Confronting a secret: 1.48 a game (535 honest answers, 204 evil denials, 0 admissions of the Mark). Lies: 28.07 a game, of which confrontation denials 0.41 a game.
- Evil alibi lies: 0.06 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 223 of 351 (63.5%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 1761 kill choices (46 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 135 of 1715 (7.9%), and to spare its Demon frame in 350 of 1715 (20.4%).
- Evil reworking a made-up reading: 45 of 3033 (1.5%) of the checked readings (3083 made up, 50 never checked). Of the rest: kept 2571, slipped through unnoticed 202, held back 213, told true instead 2. Lies that did little against the frame but were kept to shield a teammate: 10.
- "I lost the thread" in answer to a presented case: 38 of 15175 (0.3%) of fresh hearings ("that doesn't square with what I know": 92, apart).
- Spare the Delusional (smarter evil 3.1): evil took 32 kill candidates to be Delusional, 19 of 32 (59.4%) of them rightly; it saw through 19 of 347 (5.5%) of the real Delusional's candidacies. The spare changed the pick 14 times; 7 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 16 claimants poisoned (15 after a wrong poisoned reading, 1 after only true clears), declined 14, broke off 0. Kept poisoned 19 nights; of the 15 readings shared from them, 15 of 15 (100.0%) misled. Killed all the same while kept: 4.
- A failed kill's penalty lifted once its protector was gone: 10 candidacies; the Demon went back for them 5 times.
- Reading an unclaimed walker (smarter evil 3.5): 57 kill candidacies carried the walker bonus. Really a walking gift: 47 of 57 (82.5%); the Unrequited: 3; anything else: 7. The bonus changed the pick 16 times; 22 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 57 opportunities in 500 games (0.11 a game, 0.04 per evil soul); evil took 26 of 57 (45.6%). Told by gossip 11 times, at the meeting 26. Listeners noticed the swap 0 times (and an honest relay clashed 0 times).
- Contesting a relayed dead reading (Michael, Dec 21) in 500 games: no answers. Evil had 1 chances to answer a true relay and took 0.
- Backing the Demon's walking claim (Michael, Dec 22) in 500 games: the Demon told the town a walking story in 67; a Minion had 24 nights it could back one and backed 5, telling the town of 2. Good souls caught it lying 0 times. In games with a backing the Demon was hanged in 3 and the backer in 3.
- A faked quiet night (Michael, Dec 22) in 500 games: evil held a Warden or Veteran bluff in 75, had 43 nights it could fake, and faked 22 (Warden 20, Veteran 2; 19 the Demon's own bluff). The bluffer claimed the gift in 22, was hanged within two days in 8, and evil won 8. The good's mean suspicion of the bluffer went 0.20 -> 0.27 from the fake to the end, and their trust 0.51 -> 0.30.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.186, good 0.133, evil/good 1.40× (target about 1.5×, #1106). Of all accusations: evil 1027 of 3017 (34.0%), good 1422 of 5271 (27.0%). Evil borrowed the town's reason: 1100; held its tongue: 1428.
- The Revenant as evil's frame (#1107): dealt in 258 game(s); evil switched to it in 258 of 258 (100.0%); hanged in 107, with its curse ready in 100; evil won 82 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 698 of 19052 (3.7%) of good votes (4218 carried the preference); in 278 of 500 (55.6%) games.

**Case reach by badge** (each listener's first hearing of a presented case)

| Badge | Hearings | Accept / partial / reject | Mean move toward the claim | Moved against | Cards push against | Voted on the target that day | Voted yes | Of those votes, near the line |
|---|---|---|---|---|---|---|---|---|
| strong | 1103 | 908 / 120 / 75 | +0.198 | 1.0% | 18.1% | 1039 | 93.2% | 2.3% |
| damning | 25 | 22 / 3 / 0 | +0.145 | 0.0% | 12.0% | 25 | 100.0% | 0.0% |
| moderate | 1949 | 1169 / 490 / 290 | +0.117 | 2.5% | 8.6% | 1738 | 80.9% | 7.0% |
| weak | 3386 | 507 / 1374 / 1505 | +0.030 | 3.0% | 3.3% | 1934 | 55.0% | 12.5% |
| contradicts | 53 | 4 / 15 / 34 | +0.019 | 13.2% | 5.7% | 46 | 56.5% | 4.3% |
| ungraded | 2433 | 1115 / 159 / 1159 | +0.042 | 14.2% | 0.0% | 2417 | 83.5% | 4.6% |
| none | 1758 | 150 / 578 / 1030 | +0.020 | 4.7% | 2.0% | 1423 | 75.0% | 7.7% |

Near-the-line carry is a stand-in (no dry votes): of the listeners who voted on the case's target the same day, how many voted yes and how many sat within 0.05 of the line. It shows who was carried, not a before and after.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 104 | 482 | 4.63 |
| damning | 3 | 9 | 3.00 |
| moderate | 347 | 1328 | 3.83 |
| weak | 728 | 1948 | 2.68 |
| contradicts | 187 | 350 | 1.87 |
| none | 1802 | 3443 | 1.91 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| lamplighter | 326 | 32.8% | 14.5% |
| nightwatch | 280 | 15.0% | – |
| dowser | 264 | 36.0% | 27.3% |
| seer | 226 | 19.0% | 50.0% |
| gravedigger | 133 | 46.6% | – |
| surveyor | 105 | 24.8% | 50.0% |
| archivist | 98 | 0.0% | – |
| clerk | 86 | 3.5% | – |

### 10 NPCs, passive (n=500)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 35 | 25.7% | – |
| One kill night survived | 243 | 41.6% | 36% |
| Two or more | 124 | 59.7% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 795 | 442 | 55.6% | 65% |
| Mid claim (worth 3) | 1196 | 530 | 44.3% | 41% |
| Low claim (worth 2) | 448 | 176 | 39.3% | – |
| Claim worth nothing now (spent, Martyr, ...) | 3787 | 517 | 13.7% | – |
| The Warden | 161 | 98 | 60.9% | 22% |
| Never claimed | 3166 | 321 | 10.1% | 8% |

- Strong good claimants hanged: 65 of 608 (10.7%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 1.13 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 206, Minion 202, both 0, neither 158 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.55 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.41 a game.
- Vouches caught (someone saw the subject out): 1, in 1 catches; lies about another rebutted at the meeting: 44.
- Readings about others doubted: 0.70 a game.
- Confronting a secret: 2.17 a game (714 honest answers, 369 evil denials, 0 admissions of the Mark). Lies: 22.47 a game, of which confrontation denials 0.74 a game.
- Evil alibi lies: 0.10 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 223 of 351 (63.5%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 2192 kill choices (47 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 183 of 2145 (8.5%), and to spare its Demon frame in 475 of 2145 (22.1%).
- Evil reworking a made-up reading: 79 of 3774 (2.1%) of the checked readings (3828 made up, 54 never checked). Of the rest: kept 3177, slipped through unnoticed 249, held back 263, told true instead 6. Lies that did little against the frame but were kept to shield a teammate: 15.
- "I lost the thread": no presented cases heard in this cell.
- Spare the Delusional (smarter evil 3.1): evil took 39 kill candidates to be Delusional, 30 of 39 (76.9%) of them rightly; it saw through 30 of 408 (7.4%) of the real Delusional's candidacies. The spare changed the pick 14 times; 12 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 27 claimants poisoned (23 after a wrong poisoned reading, 4 after only true clears), declined 19, broke off 1. Kept poisoned 30 nights; of the 25 readings shared from them, 21 of 25 (84.0%) misled. Killed all the same while kept: 3.
- A failed kill's penalty lifted once its protector was gone: 8 candidacies; the Demon went back for them 7 times.
- Reading an unclaimed walker (smarter evil 3.5): 62 kill candidacies carried the walker bonus. Really a walking gift: 50 of 62 (80.6%); the Unrequited: 3; anything else: 9. The bonus changed the pick 17 times; 23 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 50 opportunities in 500 games (0.10 a game, 0.03 per evil soul); evil took 28 of 50 (56.0%). Told by gossip 16 times, at the meeting 24. Listeners noticed the swap 0 times (and an honest relay clashed 0 times).
- Contesting a relayed dead reading (Michael, Dec 21) in 500 games: no answers. Evil had 0 chances to answer a true relay and took 0.
- Backing the Demon's walking claim (Michael, Dec 22) in 500 games: the Demon told the town a walking story in 33; a Minion had 29 nights it could back one and backed 4, telling the town of 1. Good souls caught it lying 0 times. In games with a backing the Demon was hanged in 1 and the backer in 2.
- A faked quiet night (Michael, Dec 22) in 500 games: evil held a Warden or Veteran bluff in 74, had 56 nights it could fake, and faked 29 (Warden 27, Veteran 2; 24 the Demon's own bluff). The bluffer claimed the gift in 29, was hanged within two days in 2, and evil won 26. The good's mean suspicion of the bluffer went 0.13 -> 0.07 from the fake to the end, and their trust 0.54 -> 0.05.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.194, good 0.131, evil/good 1.48× (target about 1.5×, #1106). Of all accusations: evil 1292 of 3967 (32.6%), good 1498 of 5679 (26.4%). Evil borrowed the town's reason: 1338; held its tongue: 1765.
- The Revenant as evil's frame (#1107): dealt in 258 game(s); evil switched to it in 258 of 258 (100.0%); hanged in 130, with its curse ready in 124; evil won 174 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 519 of 22844 (2.3%) of good votes (3584 carried the preference); in 246 of 500 (49.2%) games.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 209 | 1019 | 4.88 |
| damning | 32 | 117 | 3.66 |
| moderate | 716 | 2647 | 3.70 |
| weak | 1418 | 3621 | 2.55 |
| contradicts | 208 | 392 | 1.88 |
| none | 2950 | 5992 | 2.03 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| lamplighter | 385 | 27.5% | 15.0% |
| nightwatch | 342 | 15.5% | – |
| dowser | 324 | 38.0% | 27.8% |
| seer | 288 | 16.0% | 50.0% |
| gravedigger | 141 | 58.9% | – |
| surveyor | 107 | 25.2% | 50.0% |
| archivist | 96 | 0.0% | – |
| clerk | 87 | 3.4% | – |

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=500 games, 17056 good votes)

- Yes: 8027 (47.1%). Close: 1363 (8.0%). Pivotal: 2686 (15.7%); close and pivotal: 253 (1.5%).
- After a case about the nominee that day: 7270 votes, 5188 (71.4%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 7472 | 1252 |
| shared_execution_priority | 971 | 139 |
| prefers_block | 698 | 247 |
| town_pressure | 597 | 107 |
| player_votes_yes | 419 | 93 |
| self_nomination | 195 | 5 |
| revenant_curse | 108 | 23 |
| player_votes_no | 107 | 17 |
| gravedigger_wants_hanging | 36 | 3 |
| trusts_nominee | 27 | 6 |
| ill_omened_cost | 24 | 5 |
| resentment | 11 | 4 |
| distrusts_nominator | 9 | 5 |

### 10 NPCs, passive (n=500 games, 20044 good votes)

- Yes: 8244 (41.1%). Close: 2027 (10.1%). Pivotal: 3420 (17.1%); close and pivotal: 340 (1.7%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 8207 | 1966 |
| shared_execution_priority | 1491 | 212 |
| town_pressure | 941 | 212 |
| prefers_block | 519 | 116 |
| player_votes_no | 448 | 90 |
| self_nomination | 371 | 7 |
| revenant_curse | 130 | 10 |
| gravedigger_wants_hanging | 67 | 8 |
| ill_omened_cost | 31 | 13 |
| trusts_nominee | 30 | 5 |
| resentment | 23 | 3 |
| distrusts_nominator | 1 | 0 |

## The belief model at the vote, and the killer's traces

For each good voter's ballot, the voter's chance that the nominee is evil as the judge weighs it and as the voter acts on it (after the acting squash, the badge lift and the player's words), from the refresh the vote read (tools/sweep_taps.gd). Killer traces: each searched kill scene's place-trace left by the killer, and whether the town could see that the killer fits it (their work, or a haunt the player had learned by the end; a passing walker's trace is left out).

### 10 NPCs, bot insight 1.0 (n=500 games, 16731 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.033, mean size 0.044. On opposite sides of even odds: 979 (5.9%), the acting value the higher in 57.
- On evil nominees (9770 ballots): judge 0.696, acting 0.657.
- On good nominees (6961 ballots): judge 0.444, acting 0.421.
- Searched killer place-traces: 1443. The killer's match visible to the town: 870 (60.3%); only through a haunt no card shows: 573 (39.7%); no match at all: 0 (0.0%).

### 10 NPCs, passive (n=500 games, 19648 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.037, mean size 0.050. On opposite sides of even odds: 1288 (6.6%), the acting value the higher in 56.
- On evil nominees (10850 ballots): judge 0.669, acting 0.621.
- On good nominees (8798 ballots): judge 0.443, acting 0.420.

## Where rapport, credibility and NPC trust come from

Every change to the three values, by the event that made it (sim/value_tally.gd). Share of movement is the source's absolute change over the value's total; a source at 40% or more is flagged dominant, under 1% near zero. Bot and passive cells are separate: a passive player does almost nothing, so its rapport and credibility rows show the town's own drift, not "no effect". Credibility moves only at dawn, toward the track record's target; "track record: <kind>" is each kind of claim's exact share of that move, beside the pull toward the middle, the declaration offset and the clamp.

### 10 NPCs, bot insight 1.0 (n=500 games)

**Rapport (NPCs' trust in the player):** per game, net +0.498, total movement 1.923.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| the Demonologist nominated me | 20.8% | 2.67 | -0.1500 | -0.3999 |  |
| a civil conversation with the Demonologist | 17.4% | 8.35 | +0.0400 | +0.3338 |  |
| the Demonologist voted to hang me | 8.4% | 2.02 | -0.0800 | -0.1616 |  |
| the Demonologist voted to spare me | 7.8% | 3.75 | +0.0400 | +0.1498 |  |
| time softens past slights | 5.5% | 4.76 | +0.0224 | +0.1064 |  |
| the Demonologist spared <someone>, whom I trust | 5.2% | 1.67 | +0.0599 | +0.0999 |  |
| the Demonologist spared me | 4.3% | 0.56 | +0.1495 | +0.0831 |  |
| the presented reports support the argument | 4.2% | 4.05 | +0.0200 | +0.0808 |  |
| the Demonologist was proven right about <someone> | 4.2% | 0.71 | +0.1139 | +0.0804 |  |
| the Demonologist kept their word | 2.6% | 1.14 | +0.0439 | +0.0503 |  |
| the Demonologist overruled my nomination | 2.4% | 0.56 | -0.0814 | -0.0452 |  |
| shared their gift with the Demonologist | 2.2% | 1.39 | +0.0300 | +0.0418 |  |
| the Demonologist warded their door | 2.0% | 0.76 | +0.0500 | +0.0380 |  |
| the Demonologist agreed with me | 1.3% | 1.26 | +0.0200 | +0.0253 |  |
| the Demonologist offered to watch over me tonight | 1.2% | 0.78 | +0.0300 | +0.0234 |  |
| the Demonologist offered to keep watch for me tonight | 1.1% | 0.72 | +0.0299 | +0.0216 |  |
| the Demonologist disagreed with me | 1.0% | 0.65 | -0.0300 | -0.0196 |  |
| the Demonologist's ward stopped the Demon at my door | 1.0% | 0.10 | +0.1983 | +0.0194 |  |
| pressed with # questions today | 1.0% | 0.47 | -0.0413 | -0.0192 | near zero |
| the Demonologist took stock of <someone> as I do | 0.9% | 0.87 | +0.0200 | +0.0173 | near zero |
| grief: the Demonologist nominated <someone> | 0.9% | 0.11 | -0.1618 | -0.0172 | near zero |
| apology: the Demonologist voted to hang me | 0.7% | 0.35 | +0.0393 | +0.0136 | near zero |
| the Demonologist took stock of <someone> otherwise | 0.6% | 0.41 | -0.0300 | -0.0124 | near zero |
| grief: the Demonologist voted to hang <someone> | 0.6% | 0.11 | -0.1064 | -0.0119 | near zero |
| the Demonologist padded a case with thin circumstantial smears | 0.5% | 1.30 | -0.0078 | -0.0102 | near zero |
| apology: the Demonologist nominated me | 0.4% | 0.19 | +0.0375 | +0.0071 | near zero |
| apology: the Demonologist disagreed with me | 0.3% | 0.40 | +0.0150 | +0.0060 | near zero |
| apology: the Demonologist overruled my nomination | 0.2% | 0.10 | +0.0408 | +0.0042 | near zero |
| pressed again before the town about night #, when they were home | 0.2% | 0.09 | -0.0398 | -0.0036 | near zero |
| the Demonologist backed hanging <someone>, an innocent friend | 0.2% | 0.06 | -0.0600 | -0.0035 | near zero |
| the Demonologist broke my confidence at the meeting | 0.2% | 0.02 | -0.1663 | -0.0030 | near zero |
| apology: pressed with # questions today | 0.1% | 0.12 | +0.0210 | +0.0025 | near zero |
| apology: grief: the Demonologist voted to hang <someone> | 0.1% | 0.04 | +0.0438 | +0.0017 | near zero |
| the Demonologist broke their word | 0.1% | 0.02 | -0.0800 | -0.0016 | near zero |
| the Demonologist spared <someone>, whom I suspect | 0.1% | 0.01 | -0.1000 | -0.0014 | near zero |
| apology: grief: the Demonologist nominated <someone> | 0.1% | 0.03 | +0.0458 | +0.0012 | near zero |
| the presented reports argue against the claim | 0.1% | 0.06 | -0.0200 | -0.0012 | near zero |
| the Demonologist kept my secret today | 0.0% | 0.03 | +0.0332 | +0.0009 | near zero |
| apology: the Demonologist took stock of <someone> otherwise | 0.0% | 0.04 | +0.0150 | +0.0007 | near zero |
| the Demonologist pressed me before the town without cause | 0.0% | 0.02 | -0.0300 | -0.0006 | near zero |
| the Demonologist pressed me with evidence | 0.0% | 0.01 | -0.0600 | -0.0005 | near zero |
| apology: the Demonologist backed hanging <someone>, an innocent friend | 0.0% | 0.01 | +0.0300 | +0.0004 | near zero |
| apology: the Demonologist broke their word | 0.0% | 0.01 | +0.0400 | +0.0002 | near zero |
| apology: the Demonologist pressed me with evidence | 0.0% | 0.01 | +0.0234 | +0.0001 | near zero |
| apology: the Demonologist broke my confidence at the meeting | 0.0% | 0.00 | +0.0540 | +0.0001 | near zero |
| apology: pressed again before the town about night #, when they were home | 0.0% | 0.00 | +0.0219 | +0.0001 | near zero |
| apology: the Demonologist pressed me before the town without cause | 0.0% | 0.00 | +0.0150 | +0.0001 | near zero |

**Credibility (the player's track record):** per game, net +0.218, total movement 0.790.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| track record: nomination | 23.1% | 6.68 | +0.0199 | +0.1330 |  |
| track record: presented case | 19.5% | 6.93 | -0.0030 | -0.0210 |  |
| pull toward the middle | 19.3% | 9.35 | -0.0085 | -0.0799 |  |
| track record: voted to hang | 19.2% | 9.19 | +0.0086 | +0.0791 |  |
| track record: direct claim (accuse or defend) | 6.9% | 2.70 | +0.0144 | +0.0388 |  |
| track record: bare nomination | 5.2% | 1.83 | +0.0119 | +0.0216 |  |
| track record: scorched sigil | 4.0% | 0.76 | +0.0421 | +0.0319 |  |
| track record: took stock at the meeting | 1.2% | 0.61 | +0.0115 | +0.0070 |  |
| track record: said in conversation | 0.8% | 0.30 | +0.0186 | +0.0057 | near zero |
| track record: answered a question | 0.8% | 0.51 | +0.0036 | +0.0018 | near zero |

**NPCs' trust in each other:** per game, net -2.070, total movement 10.055.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| voted to hang me | 20.7% | 21.38 | -0.0972 | -2.0793 |  |
| agreement | 17.7% | 88.96 | +0.0200 | +1.7782 |  |
| nominated me | 13.3% | 5.99 | -0.2239 | -1.3414 |  |
| accused me | 12.9% | 13.28 | -0.0977 | -1.2977 |  |
| voted to spare me | 8.1% | 27.34 | +0.0300 | +0.8194 |  |
| accused me (sighting) | 5.8% | 1.76 | -0.3318 | -0.5846 |  |
| reading confirmed (moderate) | 4.3% | 5.43 | +0.0794 | +0.4308 |  |
| reading confirmed (known) | 3.5% | 2.39 | +0.1476 | +0.3525 |  |
| private share (gossip bond) | 3.4% | 17.28 | +0.0184 | +0.3175 |  |
| accused me (reading) | 3.1% | 0.97 | -0.3221 | -0.3130 |  |
| reading about others clashed with mine | 1.9% | 0.62 | -0.3166 | -0.1950 |  |
| reading confirmed (small) | 1.9% | 4.75 | +0.0399 | +0.1895 |  |
| hid an unrequited love | 1.4% | 0.51 | -0.2684 | -0.1369 |  |
| caught lying about another | 0.8% | 0.19 | -0.4481 | -0.0833 | near zero |
| confided in (listener) | 0.5% | 0.65 | +0.0796 | +0.0517 | near zero |
| confided in (teller) | 0.3% | 0.65 | +0.0400 | +0.0260 | near zero |
| grief: nominated a friend | 0.1% | 0.14 | -0.1065 | -0.0149 | near zero |
| warden save (warden) | 0.1% | 0.09 | +0.0893 | +0.0079 | near zero |
| warden save (saved) | 0.1% | 0.06 | +0.0797 | +0.0051 | near zero |
| warden save (doubted) | 0.0% | 0.03 | -0.0476 | -0.0013 | near zero |
| warden save (withdrawn) | 0.0% | 0.01 | -0.0900 | -0.0009 | near zero |

### 10 NPCs, passive (n=500 games)

**Rapport (NPCs' trust in the player):** per game, net +0.443, total movement 0.443.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| the Demonologist voted to spare me | 100.0% | 11.07 | +0.0400 | +0.4426 | dominant |

**Credibility (the player's track record):** no changes recorded.

**NPCs' trust in each other:** per game, net -3.099, total movement 11.816.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| nominated me | 19.3% | 10.11 | -0.2260 | -2.2854 |  |
| voted to hang me | 19.3% | 23.72 | -0.0961 | -2.2799 |  |
| agreement | 15.5% | 91.50 | +0.0200 | +1.8292 |  |
| accused me | 13.0% | 15.91 | -0.0968 | -1.5403 |  |
| voted to spare me | 9.2% | 36.21 | +0.0300 | +1.0851 |  |
| accused me (sighting) | 4.5% | 1.73 | -0.3103 | -0.5375 |  |
| reading confirmed (moderate) | 3.7% | 5.46 | +0.0793 | +0.4327 |  |
| private share (gossip bond) | 3.2% | 18.81 | +0.0183 | +0.3433 |  |
| reading confirmed (known) | 3.1% | 2.47 | +0.1478 | +0.3645 |  |
| accused me (reading) | 2.9% | 1.06 | -0.3233 | -0.3414 |  |
| reading about others clashed with mine | 1.9% | 0.69 | -0.3150 | -0.2186 |  |
| reading confirmed (small) | 1.6% | 4.84 | +0.0399 | +0.1935 |  |
| hid an unrequited love | 1.2% | 0.54 | -0.2624 | -0.1417 |  |
| caught lying about another | 0.5% | 0.14 | -0.4394 | -0.0633 | near zero |
| confided in (listener) | 0.5% | 0.67 | +0.0798 | +0.0533 | near zero |
| grief: nominated a friend | 0.3% | 0.29 | -0.1145 | -0.0332 | near zero |
| confided in (teller) | 0.2% | 0.67 | +0.0400 | +0.0266 | near zero |
| warden save (warden) | 0.1% | 0.08 | +0.0983 | +0.0079 | near zero |
| warden save (saved) | 0.0% | 0.07 | +0.0876 | +0.0058 | near zero |

## Marked watch

- Games with Marked dealt: 252; with an evil Marked claim: 64.
- (a) The real holder was never hanged: 57 of 64 games with an evil Marked claim; 219 of 252 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 1 | +0.013 | 1 | 0 | 0 |
| Minion | 2 | -0.169 | 0 | 2 | 2 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (1000 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 19147 | 0.48 | 4.57 | +0.50 (2887) | +0.34 (3656) | −0.40 (2387) | 44.1% | 34.4% | 2886 |
| veteran | 3331 | 0.32 | 2.46 | +0.58 (299) | +0.52 (159) | −0.19 (390) | 65.3% | 48.4% | 1423 |
| gravedigger | 12854 | 0.29 | 5.21 | +0.18 (887) | +0.15 (1450) | −0.21 (1143) | 38.0% | 37.3% | 5727 |
| monitor | 8613 | 0.29 | 4.79 | +0.20 (889) | +0.19 (1651) | −0.20 (1049) | 35.0% | 35.6% | 1947 |
| archivist | 96263 | 0.28 | 8.18 | +0.62 (4749) | +0.57 (8473) | −0.18 (19763) | 35.9% | 36.1% | 24954 |
| chronicler | 15458 | 0.28 | 4.56 | +0.30 (1374) | +0.25 (1854) | −0.24 (1329) | 42.6% | 39.9% | 6688 |
| rumormonger | 102459 | 0.24 | 5.64 | +0.14 (20492) | +0.13 (31131) | −0.39 (4837) | 39.7% | 37.1% | 24865 |
| martyr | 5558 | 0.23 | 4.98 | – | – | −0.16 (1010) | – | – | 2202 |
| confessor | 274 | 0.22 | 1.44 | +0.14 (39) | +0.14 (131) | −0.73 (21) | 22.9% | 28.9% | 38 |
| surveyor | 82100 | 0.22 | 5.38 | +0.23 (10274) | +0.21 (16319) | −0.19 (10313) | 38.6% | 35.5% | 20099 |
| augur | 1783 | 0.21 | 2.61 | +0.19 (145) | +0.21 (242) | −0.14 (143) | 37.5% | 34.4% | 736 |
| magistrate | 7919 | 0.21 | 2.52 | +0.24 (816) | +0.14 (1273) | −0.22 (847) | 39.1% | 35.9% | 2891 |
| secret_claim | 34427 | 0.20 | 5.85 | +0.16 (1) | – | −0.11 (6581) | 100.0% | 100.0% | 11577 |
| alibi | 632 | 0.19 | 0.94 | +0.10 (38) | +0.10 (54) | −0.19 (153) | 41.3% | 38.3% | 31 |
| claim | 13571 | 0.16 | 5.67 | +0.18 (2) | – | −0.20 (365) | 100.0% | 100.0% | 786 |
| nightwatch | 710 | 0.15 | 1.46 | +0.33 (62) | +0.21 (90) | −0.11 (132) | 40.8% | 35.0% | 1 |
| sighting | 1036 | 0.15 | 2.77 | +0.23 (77) | +0.17 (78) | −0.10 (178) | 49.7% | 33.7% | 59 |
| psychologist | 3774 | 0.15 | 2.60 | +0.30 (156) | +0.35 (187) | −0.11 (353) | 45.5% | 39.8% | 1171 |
| gift_hint | 4175 | 0.14 | 0.41 | +0.05 (725) | +0.05 (1574) | – | 31.5% | 30.9% | 584 |
| clerk | 53519 | 0.11 | 8.03 | +0.07 (8408) | +0.07 (13997) | −0.20 (3322) | 37.5% | 34.5% | 9655 |
| refusal | 13 | 0.11 | 0.15 | – | – | – | – | – | 0 |
| seer | 5122 | 0.11 | 7.73 | +0.10 (506) | +0.11 (1296) | −0.09 (887) | 28.1% | 35.1% | 539 |
| warden | 1 | 0.10 | 0.10 | – | – | – | – | – | 0 |
| trace | 11 | 0.09 | 0.22 | +0.13 (4) | +0.07 (1) | −0.06 (1) | 80.0% | 32.1% | 2 |
| registrar | 1644 | 0.07 | 1.35 | +0.15 (7) | +0.16 (6) | −0.17 (11) | 53.8% | 43.8% | 39 |
| executor | 1708 | 0.07 | 1.62 | – | – | – | – | – | 15 |
| sexton | 54 | 0.06 | 0.08 | – | – | – | – | – | 0 |
| lamplighter | 31 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 12120 | 0.48 | 3.97 | +0.48 (1759) | +0.35 (2592) | −0.40 (1473) | 40.4% | 33.0% | 1815 |
| veteran | 1865 | 0.32 | 2.46 | +0.57 (157) | +0.46 (70) | −0.20 (188) | 69.2% | 53.8% | 942 |
| chronicler | 8328 | 0.29 | 4.54 | +0.30 (668) | +0.25 (876) | −0.24 (614) | 43.3% | 40.8% | 4042 |
| gravedigger | 9030 | 0.29 | 5.21 | +0.18 (581) | +0.15 (1047) | −0.20 (695) | 35.7% | 35.2% | 4258 |
| monitor | 6374 | 0.28 | 4.79 | +0.20 (684) | +0.19 (1327) | −0.20 (745) | 34.0% | 34.9% | 1451 |
| archivist | 36846 | 0.27 | 6.53 | +0.61 (1519) | +0.54 (2682) | −0.17 (6511) | 36.2% | 36.0% | 13006 |
| rumormonger | 37842 | 0.25 | 5.64 | +0.15 (6314) | +0.13 (9480) | −0.35 (1687) | 40.0% | 37.9% | 12836 |
| martyr | 2685 | 0.23 | 4.63 | – | – | −0.16 (401) | – | – | 1272 |
| confessor | 274 | 0.22 | 1.44 | +0.14 (39) | +0.14 (131) | −0.73 (21) | 22.9% | 28.9% | 38 |
| surveyor | 30536 | 0.22 | 5.38 | +0.23 (3179) | +0.20 (5084) | −0.18 (3444) | 38.5% | 36.2% | 10628 |
| augur | 947 | 0.22 | 2.61 | +0.23 (75) | +0.19 (103) | −0.14 (68) | 42.1% | 39.0% | 461 |
| magistrate | 5764 | 0.21 | 2.52 | +0.23 (617) | +0.14 (949) | −0.22 (569) | 39.4% | 35.8% | 2126 |
| secret_claim | 16259 | 0.20 | 5.67 | +0.16 (1) | – | −0.12 (2670) | 100.0% | 100.0% | 6814 |
| alibi | 613 | 0.19 | 0.94 | +0.10 (38) | +0.10 (54) | −0.19 (149) | 41.3% | 38.3% | 31 |
| claim | 5773 | 0.16 | 5.64 | +0.18 (2) | – | −0.19 (196) | 100.0% | 100.0% | 533 |
| psychologist | 2399 | 0.15 | 2.27 | +0.34 (96) | +0.34 (126) | −0.12 (214) | 43.2% | 37.4% | 832 |
| nightwatch | 694 | 0.15 | 1.46 | +0.33 (61) | +0.21 (89) | −0.11 (128) | 40.7% | 34.9% | 1 |
| sighting | 954 | 0.15 | 2.77 | +0.24 (69) | +0.16 (67) | −0.10 (167) | 50.7% | 34.0% | 45 |
| gift_hint | 1474 | 0.14 | 0.41 | +0.06 (209) | +0.06 (486) | – | 30.1% | 30.1% | 313 |
| clerk | 17293 | 0.12 | 6.39 | +0.08 (2204) | +0.07 (3804) | −0.21 (1004) | 36.7% | 34.3% | 4427 |
| refusal | 13 | 0.11 | 0.15 | – | – | – | – | – | 0 |
| seer | 3516 | 0.11 | 7.64 | +0.10 (313) | +0.11 (923) | −0.09 (607) | 25.3% | 33.2% | 318 |
| warden | 1 | 0.10 | 0.10 | – | – | – | – | – | 0 |
| trace | 11 | 0.09 | 0.22 | +0.13 (4) | +0.07 (1) | −0.06 (1) | 80.0% | 32.1% | 2 |
| registrar | 911 | 0.08 | 1.35 | +0.15 (7) | +0.16 (6) | −0.18 (10) | 53.8% | 43.8% | 30 |
| executor | 744 | 0.07 | 1.62 | – | – | – | – | – | 15 |
| sexton | 32 | 0.06 | 0.07 | – | – | – | – | – | 0 |
| lamplighter | 30 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 43.9% / 40.7% (12568) | – | 24.6% / 26.8% (3226) | – | 27.1% of 3862 | 32.8% of 1949 | 2009 (−0.68) / 488 (+0.31) | 557 (−0.30) / 347 (+1.21) |
| archivist | 50.1% / 40.2% (2910) | 0.0% / 35.1% (149) | 5.3% / 25.5% (1142) | – | 36.8% of 12160 | 33.2% of 4899 | 908 (−0.16) / 228 (+0.35) | 256 (−0.09) / 278 (+0.40) |
| surveyor | 47.5% / 40.4% (5593) | 25.3% / 40.0% (146) | 19.1% / 26.8% (2524) | – | 33.5% of 6738 | 35.9% of 2758 | 1078 (−0.06) / 35 (+0.17) | 518 (−0.07) / 54 (+0.90) |
| clerk | 45.6% / 37.7% (3760) | 29.0% / 38.4% (428) | 20.1% / 26.5% (1820) | – | 14.4% of 2204 | 47.3% of 1133 | 2004 (−0.06) / 286 (+0.23) | 711 (−0.07) / 169 (+0.37) |
| secret_claim | 100.0% / 100.0% (1) | – | – | – | 44.1% of 2182 | 31.9% of 5362 | 0 / 610 (+0.60) | 0 / 1290 (+0.96) |
| dowser | 48.3% / 35.4% (3046) | 21.7% / 38.3% (198) | 22.1% / 25.5% (1107) | – | 24.7% of 4297 | 28.7% of 904 | 271 (−0.22) / 30 (+0.37) | 82 (−0.07) / 19 (+0.76) |
| gravedigger | 48.7% / 48.0% (727) | 41.0% / 37.8% (39) | 24.5% / 24.3% (862) | – | 33.1% of 1364 | 25.0% of 879 | 322 (−0.13) / 42 (+2.00) | 368 (−0.09) / 66 (+1.38) |
| chronicler | 51.9% / 47.5% (1027) | – | 26.1% / 27.6% (517) | – | 36.1% of 1027 | 28.4% of 856 | 396 (−0.43) / 71 (+0.30) | 226 (−0.34) / 166 (+0.92) |
| monitor | 37.5% / 38.2% (1444) | 22.2% / 35.2% (45) | 25.3% / 25.6% (522) | – | 38.1% of 1590 | 25.9% of 432 | 352 (−0.78) / 224 (+0.33) | 124 (−0.68) / 100 (+1.53) |
| claim | 100.0% / 100.0% (1) | – | 100.0% / 100.0% (1) | – | 57.0% of 151 | 30.6% of 360 | 40 (−0.07) / 3058 (+0.13) | 108 (−0.07) / 1521 (+0.23) |
| magistrate | 49.8% / 41.7% (797) | 52.6% / 51.1% (19) | 28.0% / 29.1% (750) | – | 33.1% of 999 | 34.6% of 641 | 168 (−0.13) / 10 (+0.24) | 175 (−0.10) / 52 (+0.36) |
| seer | 34.4% / 36.0% (825) | 27.4% / 35.8% (106) | 0.0% / 24.7% (305) | – | 38.6% of 1330 | 32.8% of 137 | 255 (−0.16) / 54 (+0.37) | 1 (−0.05) / 54 (+0.11) |
| martyr | – | – | – | – | 35.1% of 912 | 39.3% of 84 | 20 (−0.07) / 193 (+0.59) | 0 / 27 (+0.63) |
| psychologist | 77.1% / 50.5% (105) | 55.6% / 46.7% (9) | 9.3% / 23.9% (108) | – | 32.3% of 403 | 27.3% of 264 | 214 (−0.10) / 11 (+0.23) | 380 (−0.08) / 32 (+0.29) |
| veteran | 71.0% / 54.6% (210) | – | 47.1% / 43.3% (17) | – | 35.3% of 502 | 30.6% of 36 | 126 (−0.53) / 7 (+0.14) | 25 (−0.35) / 0 |
| gift_hint | 39.9% / 40.6% (208) | 71.4% / 71.2% (7) | 25.2% / 24.9% (480) | – | – | – | 239 (−0.31) / 0 | 215 (−0.32) / 0 |
| sighting | 54.4% / 35.5% (114) | 100.0% / 33.3% (2) | 25.0% / 25.8% (20) | – | 29.5% of 457 | 22.2% of 126 | 10 (−0.46) / 115 (+0.21) | 2 (−1.34) / 52 (+0.33) |
| augur | 45.7% / 42.8% (70) | 60.0% / 50.0% (5) | 38.8% / 35.9% (103) | – | 42.3% of 97 | 27.9% of 86 | 28 (−0.51) / 14 (+0.25) | 58 (−0.48) / 17 (+0.29) |
| registrar | 53.8% / 43.8% (13) | – | – | – | 66.7% of 9 | 28.6% of 14 | 609 (−0.06) / 0 | 191 (−0.07) / 4 (+0.51) |
| executor | – | – | – | – | – | – | 442 (−0.06) / 0 | 266 (−0.06) / 0 |
| nightwatch | 41.0% / 35.3% (144) | – | 33.3% / 25.0% (6) | – | 29.4% of 412 | 10.6% of 66 | 44 (−0.24) / 10 (+0.44) | 8 (−0.22) / 3 (+0.06) |
| alibi | 41.9% / 39.0% (86) | 33.3% / 28.6% (6) | – | – | 30.4% of 470 | – | 0 / 0 | – |
| confessor | 37.5% / 37.5% (8) | – | 22.2% / 28.4% (162) | – | 30.0% of 10 | 64.3% of 28 | 1 (−0.06) / 2 (+0.33) | 25 (−0.17) / 0 |
| sexton | – | – | – | – | – | – | 28 (−0.06) / 0 | 4 (−0.05) / 0 |
| lamplighter | – | – | – | – | – | – | 20 (−0.06) / 0 | 10 (−0.06) / 0 |
| refusal | – | – | – | – | – | – | 0 / 1 (+0.15) | 0 / 12 (+0.11) |
| trace | – | – | – | 80.0% / 32.1% (5) | – | – | – | – |
| warden | – | – | – | – | – | – | – | 1 (−0.10) / 0 |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibix5+nightwatchx4+own_face+sightingx14+warden | 18 | 3.28 | 5.05 | – | – | – | – | – | 4 |
| item:alibix4+nightwatchx3+own_face+sightingx11+warden | 18 | 2.80 | 5.04 | – | – | – | – | – | 2 |
| core:alibi+archivistx2+augur+dowser+location+own_face+psychologist+rumormonger+sightingx8+veteran | 18 | 2.72 | 11.07 | – | – | – | – | – | 2 |
| item:alibix3+nightwatchx3+own_face+sightingx5 | 18 | 2.42 | 8.35 | – | – | −2.08 (2) | – | – | 0 |
| core:alibix2+confessorx2+dowser+gravedigger+lamplighterx3+monitorx2+nightwatch+registrarx3+rumormonger+sightingx3+surveyor | 17 | 2.29 | 4.44 | – | – | – | – | – | 2 |
| item:alibix3+lamplighterx3+nightwatchx2+sightingx6 | 18 | 2.20 | 4.63 | – | – | −1.46 (1) | – | – | 2 |
| item:alibix4+confessorx3+lamplighterx2+own_face+sightingx3 | 18 | 2.19 | 4.95 | – | – | −2.25 (2) | – | – | 7 |
| item:alibix4+lamplighterx3+nightwatchx2+sightingx8 | 18 | 2.15 | 4.78 | – | – | – | – | – | 2 |
| core:alibix2+archivist+confessorx3+nightwatchx2+registrarx3+rumormonger+seerx3+sightingx3 | 17 | 2.11 | 3.54 | – | +0.18 (1) | – | 0.0% | 0.0% | 2 |
| item:alibix4+nightwatchx2+sightingx5+warden | 25 | 2.04 | 4.67 | +2.56 (2) | – | −0.48 (3) | 100.0% | 53.3% | 1 |
| core:alibix7+archivist+chronicler+clerk+confessor+dowserx3+executorx2+nightwatchx4+own_face+registrarx3+rumormonger+sightingx6+surveyor | 18 | 2.02 | 4.34 | – | – | – | – | – | 0 |
| item:alibi+nightwatchx2+own_face+refusal+sightingx5 | 18 | 1.99 | 5.02 | +1.78 (2) | – | −1.62 (1) | 100.0% | 37.5% | 2 |
| item:alibix5+lamplighterx3+nightwatchx3+sightingx9 | 17 | 1.96 | 5.23 | – | – | – | – | – | 2 |
| item:alibix5+nightwatchx2+sightingx15+trace+warden | 16 | 1.95 | 4.86 | +0.92 (1) | – | – | 100.0% | 33.3% | 2 |
| item:alibix3+lamplighterx3+nightwatchx3+sightingx5+trace | 27 | 1.94 | 4.93 | – | +0.08 (1) | – | 0.0% | 0.0% | 5 |
| core:alibix4+archivistx2+claim+psychologist+secret_claim+sightingx3+surveyor | 18 | 1.92 | 10.58 | – | +0.87 (3) | – | 0.0% | 0.0% | 3 |
| item:alibix6+nightwatchx3+sightingx7+trace | 18 | 1.91 | 4.67 | – | – | – | – | – | 3 |
| item:alibix5+confessorx2+refusalx2+sightingx7+trace+warden | 18 | 1.87 | 5.28 | – | – | – | – | – | 2 |
| item:alibix2+lamplighterx3+nightwatchx3+sighting | 18 | 1.87 | 4.77 | +0.41 (1) | – | −1.79 (2) | 100.0% | 66.7% | 5 |
| item:alibix7+lamplighterx4+nightwatch+own_facex3+sightingx12+tracex2 | 18 | 1.86 | 4.87 | – | – | – | – | – | 4 |
| item:alibix4+lamplighterx3+nightwatchx3+sightingx5+trace | 26 | 1.85 | 4.92 | – | +0.18 (1) | – | 0.0% | 0.0% | 4 |
| item:alibix7+nightwatchx2+refusal+sightingx9+trace | 17 | 1.85 | 4.58 | – | – | −1.50 (2) | – | – | 2 |
| item:alibix2+lamplighterx3+nightwatchx3+refusal+sightingx2 | 18 | 1.84 | 3.32 | – | – | −2.10 (4) | – | – | 5 |
| item:alibix5+confessorx3+refusalx2+sightingx7+trace+wardenx2 | 18 | 1.83 | 5.27 | – | – | – | – | – | 2 |
| core:alibix8+clerk+confessorx4+lamplighterx5+rumormonger+seerx4+sightingx11+surveyor+trace | 17 | 1.82 | 4.88 | – | – | – | – | – | 2 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:augurx3+clerk+magistrate+nightwatchx4 | 33 | 0.69 | 3.33 | +0.33 (1) | +0.98 (4) | −0.16 (3) | 20.0% | 36.7% | 7 |
| npc:dowserx2+monitorx2+seer+surveyor | 16 | 0.64 | 2.39 | – | – | – | – | – | 1 |
| player:claim+contextx3+seer+sighting+trace | 10 | 0.53 | 1.43 | +0.06 (1) | +0.06 (1) | – | 50.0% | 30.9% | 0 |
| player:claim+nightwatch+sighting | 23 | 0.45 | 0.61 | – | – | – | – | – | 0 |
| player:alibi+claim+nightwatch+refusalx2+sighting | 13 | 0.42 | 0.53 | – | – | – | – | – | 0 |
| npc:claimx2+rumormonger+sighting+surveyor | 28 | 0.40 | 2.22 | – | +0.12 (5) | −0.15 (8) | 0.0% | 54.7% | 5 |
| npc:nightwatch+psychologist+registrar | 23 | 0.40 | 2.03 | – | – | −0.06 (1) | – | – | 8 |
| npc:dowser+gravediggerx2+rumormonger | 18 | 0.36 | 1.77 | – | – | −0.17 (2) | – | – | 8 |
| npc:confessorx3+registrarx4 | 11 | 0.36 | 1.84 | – | – | −1.25 (2) | – | – | 5 |
| npc:clerk+executor | 22 | 0.36 | 2.01 | – | – | −0.13 (2) | – | – | 4 |
| npc:dowser+psychologist+rumormonger | 47 | 0.36 | 3.33 | +0.07 (5) | +0.06 (4) | – | 55.6% | 23.3% | 8 |
| player:claim+contextx3+evening+refusal+sighting+trace | 13 | 0.35 | 0.58 | – | – | – | – | – | 4 |
| npc:magistrate+nightwatchx2 | 15 | 0.35 | 1.71 | – | +0.14 (1) | – | 0.0% | 20.0% | 7 |
| npc:archivist+confessorx2+dowser+seerx2 | 114 | 0.35 | 1.78 | – | +0.07 (2) | −0.44 (21) | 0.0% | 32.5% | 9 |
| npc:augur+confessor+dowserx2 | 11 | 0.34 | 0.73 | +0.56 (1) | +0.40 (2) | −0.07 (1) | 33.3% | 50.0% | 2 |
| npc:clerk+dowser+gravedigger+seerx4+sighting+surveyor | 21 | 0.34 | 0.86 | +0.06 (1) | – | – | 100.0% | 50.0% | 6 |
| npc:archivist+nightwatch+sighting | 21 | 0.34 | 1.87 | – | +0.19 (1) | −0.06 (2) | 0.0% | 40.0% | 11 |
| npc:archivist+dowser+registrar | 72 | 0.34 | 1.93 | +0.14 (5) | +0.08 (1) | −0.49 (2) | 83.3% | 20.0% | 8 |
| npc:clerk+magistratex2+rumormonger+surveyor | 28 | 0.34 | 1.25 | +0.05 (1) | – | −0.07 (1) | 100.0% | 66.7% | 4 |
| npc:augurx2+clerk+executorx2+gravedigger+nightwatch+registrar+trace | 37 | 0.34 | 1.33 | +0.66 (4) | +0.09 (2) | −0.53 (1) | 66.7% | 38.9% | 7 |
| npc:chronicler+dowserx2+registrar+rumormonger | 18 | 0.33 | 0.91 | +0.56 (2) | – | −0.17 (2) | 100.0% | 75.0% | 4 |
| npc:lamplighterx2+nightwatchx2+rumormonger | 56 | 0.33 | 2.86 | +0.22 (3) | +0.14 (7) | −0.07 (3) | 30.0% | 32.8% | 4 |
| npc:clerk+nightwatch+own_face+psychologist | 21 | 0.32 | 1.40 | +0.07 (1) | – | – | 100.0% | 50.0% | 7 |
| npc:archivist+dowserx3 | 23 | 0.32 | 1.21 | +0.14 (1) | +0.53 (1) | −0.31 (3) | 50.0% | 54.2% | 10 |
| npc:clerk+dowserx2+surveyor | 16 | 0.32 | 1.01 | +0.55 (4) | +0.11 (1) | – | 80.0% | 66.7% | 8 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 323.0 | 686.3 | 1468.7 |
| 10 NPCs, passive | 107.6 | 217.7 | 736.8 |

Slowest seeds: 100494 (10 NPCs bot, 1469 s), 100343 (10 NPCs bot, 1450 s), 100478 (10 NPCs bot, 1428 s), 100487 (10 NPCs bot, 1334 s), 100316 (10 NPCs bot, 1203 s), 100484 (10 NPCs bot, 1191 s), 100465 (10 NPCs bot, 1115 s), 100001 (10 NPCs bot, 1073 s), 100210 (10 NPCs bot, 1051 s), 100205 (10 NPCs bot, 1040 s), 100444 (10 NPCs bot, 998 s), 100301 (10 NPCs bot, 992 s), 100010 (10 NPCs bot, 973 s), 100083 (10 NPCs bot, 970 s), 100139 (10 NPCs bot, 940 s), 100090 (10 NPCs bot, 938 s), 100084 (10 NPCs bot, 937 s), 100477 (10 NPCs bot, 929 s), 100137 (10 NPCs bot, 928 s), 100368 (10 NPCs bot, 918 s)

