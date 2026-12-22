# Balance sweep report

Records: 4000 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `f52cdfa8fa`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 7 NPCs, bot insight 1.0, Storyteller evil | 500 | 65.6% (61.3%–69.6%) | 3.23 | 0.48 | 1.23 | 2.44 | 5.6% | 0.07 |
| 7 NPCs, bot insight 1.0, Storyteller good | 500 | 73.2% (69.2%–76.9%) | 3.08 | 0.39 | 1.28 | 2.35 | 5.6% | 0.05 |
| 7 NPCs, passive, Storyteller evil | 500 | 30.8% (26.9%–35.0%) | 3.93 | 0.75 | 0.71 | 2.82 | 1.8% | 0.06 |
| 7 NPCs, passive, Storyteller good | 500 | 40.8% (36.6%–45.2%) | 3.77 | 0.63 | 0.86 | 2.88 | 1.6% | 0.04 |
| 10 NPCs, bot insight 1.0, Storyteller evil | 500 | 69.4% (65.2%–73.3%) | 4.32 | 0.72 | 2.04 | 2.49 | 5.2% | 0.11 |
| 10 NPCs, bot insight 1.0, Storyteller good | 500 | 73.6% (69.6%–77.3%) | 4.21 | 0.61 | 2.06 | 2.41 | 7.0% | 0.11 |
| 10 NPCs, passive, Storyteller evil | 500 | 29.4% (25.6%–33.5%) | 5.01 | 1.23 | 1.31 | 3.01 | 0.8% | 0.18 |
| 10 NPCs, passive, Storyteller good | 500 | 39.2% (35.0%–43.5%) | 4.87 | 1.05 | 1.46 | 2.86 | 2.2% | 0.13 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 7 NPCs, bot insight 1.0, Storyteller evil | 4.49 | 19.5% | 24.9% | 1.84 | 12.6% | 12.3% | 11.0% |
| 7 NPCs, bot insight 1.0, Storyteller good | 4.08 | 18.7% | 24.7% | 1.65 | 11.0% | 11.0% | 10.2% |
| 7 NPCs, passive, Storyteller evil | 6.53 | 14.6% | 43.2% | 3.12 | 22.6% | 22.3% | 21.1% |
| 7 NPCs, passive, Storyteller good | 6.18 | 15.6% | 42.2% | 2.95 | 20.9% | 20.0% | 18.9% |
| 10 NPCs, bot insight 1.0, Storyteller evil | 8.27 | 13.5% | 24.0% | 3.42 | 11.8% | 10.7% | 8.8% |
| 10 NPCs, bot insight 1.0, Storyteller good | 8.01 | 13.7% | 22.5% | 3.31 | 9.6% | 8.8% | 7.1% |
| 10 NPCs, passive, Storyteller evil | 11.08 | 10.0% | 34.9% | 5.28 | 22.9% | 22.7% | 19.1% |
| 10 NPCs, passive, Storyteller good | 10.66 | 10.1% | 35.0% | 4.93 | 21.2% | 20.9% | 18.3% |

### End reasons and solvability

**7 NPCs, bot insight 1.0, Storyteller evil** (n=500)

- The Demon's host was executed.: 328 (65.6%)
- Only two townsfolk remain and the Demon still walks among them.: 172 (34.4%)
- Demon evidence on the board: 98.8% of games; good win rate 65.2% of 494
- Demon evidence reachable: 63.8% of games; good win rate 61.8% of 319
- Neither: 1.0% of games; good win rate 100.0% of 5
- Deal fallback (guarantees or night-walker band not met): 0 games

**7 NPCs, bot insight 1.0, Storyteller good** (n=500)

- The Demon's host was executed.: 366 (73.2%)
- Only two townsfolk remain and the Demon still walks among them.: 133 (26.6%)
- Time ran out: the Demon survived 6 days.: 1 (0.2%)
- Demon evidence on the board: 99.2% of games; good win rate 73.0% of 496
- Demon evidence reachable: 71.4% of games; good win rate 70.6% of 357
- Neither: 0.6% of games; good win rate 100.0% of 3
- Deal fallback (guarantees or night-walker band not met): 0 games

**7 NPCs, passive, Storyteller evil** (n=500)

- Only two townsfolk remain and the Demon still walks among them.: 345 (69.0%)
- The Demon's host was executed.: 154 (30.8%)
- Time ran out: the Demon survived 6 days.: 1 (0.2%)
- Demon evidence on the board: 52.6% of games; good win rate 37.6% of 263
- Demon evidence reachable: 99.4% of games; good win rate 30.4% of 497
- Neither: 0.6% of games; good win rate 100.0% of 3
- Deal fallback (guarantees or night-walker band not met): 0 games

**7 NPCs, passive, Storyteller good** (n=500)

- Only two townsfolk remain and the Demon still walks among them.: 294 (58.8%)
- The Demon's host was executed.: 204 (40.8%)
- Time ran out: the Demon survived 6 days.: 2 (0.4%)
- Demon evidence on the board: 72.2% of games; good win rate 45.7% of 361
- Demon evidence reachable: 99.4% of games; good win rate 40.4% of 497
- Neither: 0.6% of games; good win rate 100.0% of 3
- Deal fallback (guarantees or night-walker band not met): 0 games

**10 NPCs, bot insight 1.0, Storyteller evil** (n=500)

- The Demon's host was executed.: 347 (69.4%)
- Only two townsfolk remain and the Demon still walks among them.: 113 (22.6%)
- No good soul remains.: 40 (8.0%)
- Demon evidence on the board: 99.8% of games; good win rate 69.3% of 499
- Demon evidence reachable: 72.0% of games; good win rate 68.3% of 360
- Neither: 0.2% of games; good win rate 100.0% of 1
- Deal fallback (guarantees or night-walker band not met): 0 games

**10 NPCs, bot insight 1.0, Storyteller good** (n=500)

- The Demon's host was executed.: 368 (73.6%)
- Only two townsfolk remain and the Demon still walks among them.: 99 (19.8%)
- No good soul remains.: 33 (6.6%)
- Demon evidence on the board: 99.8% of games; good win rate 73.5% of 499
- Demon evidence reachable: 77.0% of games; good win rate 72.7% of 385
- Neither: 0.2% of games; good win rate 100.0% of 1
- Deal fallback (guarantees or night-walker band not met): 0 games

**10 NPCs, passive, Storyteller evil** (n=500)

- No good soul remains.: 178 (35.6%)
- Only two townsfolk remain and the Demon still walks among them.: 175 (35.0%)
- The Demon's host was executed.: 147 (29.4%)
- Demon evidence on the board: 74.2% of games; good win rate 32.1% of 371
- Demon evidence reachable: 100.0% of games; good win rate 29.4% of 500
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

**10 NPCs, passive, Storyteller good** (n=500)

- The Demon's host was executed.: 196 (39.2%)
- No good soul remains.: 154 (30.8%)
- Only two townsfolk remain and the Demon still walks among them.: 150 (30.0%)
- Demon evidence on the board: 80.2% of games; good win rate 43.1% of 401
- Demon evidence reachable: 99.8% of games; good win rate 39.1% of 499
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 7 NPCs, bot insight 1.0, Storyteller evil

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| medium | 84 | 50.0% | 416 | 68.8% | -18.8 (-30.3 to -7.2) **\*** |
| nightwatch | 110 | 76.4% | 390 | 62.6% | +13.8 (+4.5 to +23.1) **\*** |
| chronicler | 47 | 53.2% | 453 | 66.9% | -13.7 (-28.6 to +1.2) |
| registrar | 204 | 59.8% | 296 | 69.6% | -9.8 (-18.3 to -1.3) **\*** |
| seer | 86 | 73.3% | 414 | 64.0% | +9.2 (-1.2 to +19.7) |
| veteran | 59 | 72.9% | 441 | 64.6% | +8.3 (-3.9 to +20.4) |
| archivist | 233 | 61.8% | 267 | 68.9% | -7.1 (-15.5 to +1.2) |
| dowser | 141 | 70.2% | 359 | 63.8% | +6.4 (-2.6 to +15.5) |
| gravedigger | 125 | 70.4% | 375 | 64.0% | +6.4 (-3.0 to +15.8) |
| surveyor | 254 | 68.5% | 246 | 62.6% | +5.9 (-2.4 to +14.2) |
| executor | 48 | 70.8% | 452 | 65.0% | +5.8 (-7.8 to +19.4) |
| confessor | 74 | 60.8% | 426 | 66.4% | -5.6 (-17.6 to +6.4) |
| martyr | 47 | 70.2% | 453 | 65.1% | +5.1 (-8.7 to +18.9) |
| clerk | 268 | 63.4% | 232 | 68.1% | -4.7 (-13.0 to +3.6) |
| monitor | 61 | 68.9% | 439 | 65.1% | +3.7 (-8.7 to +16.2) |
| psychologist | 45 | 68.9% | 455 | 65.3% | +3.6 (-10.6 to +17.8) |
| warden | 62 | 62.9% | 438 | 66.0% | -3.1 (-15.9 to +9.7) |
| augur | 90 | 63.3% | 410 | 66.1% | -2.8 (-13.7 to +8.2) |
| rumormonger | 294 | 66.7% | 206 | 64.1% | +2.6 (-5.9 to +11.1) |
| lamplighter | 92 | 64.1% | 408 | 65.9% | -1.8 (-12.6 to +9.0) |
| sexton | 39 | 66.7% | 461 | 65.5% | +1.2 (-14.3 to +16.6) |
| magistrate | 37 | 64.9% | 463 | 65.7% | -0.8 (-16.8 to +15.2) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling | 145 | 77.9% | 355 | 60.6% | +17.4 (+8.9 to +25.8) **\*** |
| poisoner | 111 | 52.3% | 389 | 69.4% | -17.2 (-27.5 to -6.8) **\*** |
| revenant | 123 | 63.4% | 377 | 66.3% | -2.9 (-12.7 to +6.9) |
| scion | 121 | 65.3% | 379 | 65.7% | -0.4 (-10.1 to +9.3) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| unrequited | 129 | 60.5% | 371 | 67.4% | -6.9 (-16.6 to +2.8) |
| ill_omened | 133 | 67.7% | 367 | 64.9% | +2.8 (-6.5 to +12.1) |
| marked | 116 | 67.2% | 384 | 65.1% | +2.1 (-7.6 to +11.9) |
| delusional | 122 | 67.2% | 378 | 65.1% | +2.1 (-7.5 to +11.8) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 4 night-walkers | 51 | 54.9% | 449 | 66.8% | -11.9 (-26.2 to +2.4) |
| 2 night-walkers | 244 | 68.0% | 256 | 63.3% | +4.8 (-3.6 to +13.1) |
| 3 night-walkers | 205 | 65.4% | 295 | 65.8% | -0.4 (-8.9 to +8.1) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 294 | 2.4 | 13.3% | 8.2% | 95.2% |
| clerk | 268 | 2.4 | 14.9% | 15.7% | 92.2% |
| surveyor | 254 | 2.3 | 16.9% | 15.0% | 92.5% |
| archivist | 233 | 2.3 | 19.7% | 12.0% | 94.8% |
| registrar | 204 | 1.9 | 48.0% | 9.3% | 72.5% |
| dowser | 141 | 1.7 | 57.4% | 4.3% | 77.3% |
| gravedigger | 125 | 2.0 | 46.4% | 6.4% | 79.2% |
| nightwatch | 110 | 1.6 | 54.5% | 5.5% | 84.5% |
| lamplighter | 92 | 1.8 | 39.1% | 10.9% | 88.0% |
| augur | 90 | 1.8 | 57.8% | 6.7% | 73.3% |
| seer | 86 | 1.9 | 51.2% | 4.7% | 87.2% |
| medium | 84 | 2.2 | 39.3% | 9.5% | 85.7% |
| confessor | 74 | 1.9 | 51.4% | 8.1% | 83.8% |
| warden | 62 | 2.2 | 37.1% | 9.7% | 82.3% |
| monitor | 61 | 2.1 | 39.3% | 4.9% | 82.0% |
| veteran | 59 | 3.0 | 5.1% | 6.8% | 89.8% |
| executor | 48 | 1.8 | 50.0% | 12.5% | 79.2% |
| chronicler | 47 | 2.3 | 27.7% | 6.4% | 63.8% |
| martyr | 47 | 2.1 | 14.9% | 8.5% | 80.9% |
| psychologist | 45 | 2.3 | 28.9% | 6.7% | 86.7% |
| sexton | 39 | 2.1 | 28.2% | 7.7% | 66.7% |
| magistrate | 37 | 1.8 | 45.9% | 0.0% | 75.7% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 100 | 64 | 0.0% | 76.0% |
| nightwatch | 82 | 52 | 0.0% | 51.2% |
| lamplighter | 81 | 65 | 0.0% | 64.2% |
| medium | 76 | 52 | 0.0% | 65.8% |
| gravedigger | 62 | 25 | 4.8% | 61.3% |
| surveyor | 56 | 19 | 1.8% | 51.8% |
| archivist | 54 | 25 | 7.4% | 64.8% |
| clerk | 50 | 17 | 2.0% | 68.0% |
| dowser | 48 | 21 | 0.0% | 56.2% |
| executor | 46 | 17 | 0.0% | 52.2% |
| warden | 43 | 42 | 0.0% | 67.4% |
| psychologist | 37 | 17 | 0.0% | 54.1% |
| rumormonger | 37 | 12 | 10.8% | 70.3% |
| magistrate | 36 | 10 | 0.0% | 69.4% |
| chronicler | 34 | 13 | 0.0% | 61.8% |
| registrar | 32 | 15 | 0.0% | 71.9% |
| seer | 30 | 11 | 0.0% | 33.3% |
| augur | 28 | 12 | 0.0% | 50.0% |
| monitor | 27 | 10 | 0.0% | 63.0% |
| martyr | 10 | 1 | 0.0% | 60.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

### 7 NPCs, bot insight 1.0, Storyteller good

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| psychologist | 45 | 57.8% | 455 | 74.7% | -16.9 (-31.9 to -2.0) **\*** |
| confessor | 74 | 60.8% | 426 | 75.4% | -14.5 (-26.4 to -2.7) **\*** |
| chronicler | 47 | 61.7% | 453 | 74.4% | -12.7 (-27.2 to +1.8) |
| sexton | 39 | 61.5% | 461 | 74.2% | -12.6 (-28.4 to +3.1) |
| nightwatch | 110 | 82.7% | 390 | 70.5% | +12.2 (+3.8 to +20.6) **\*** |
| rumormonger | 294 | 68.7% | 206 | 79.6% | -10.9 (-18.5 to -3.3) **\*** |
| archivist | 233 | 78.5% | 267 | 68.5% | +10.0 (+2.3 to +17.7) **\*** |
| medium | 84 | 67.9% | 416 | 74.3% | -6.4 (-17.3 to +4.4) |
| monitor | 61 | 78.7% | 439 | 72.4% | +6.3 (-4.8 to +17.3) |
| warden | 62 | 77.4% | 438 | 72.6% | +4.8 (-6.4 to +16.0) |
| dowser | 141 | 76.6% | 359 | 71.9% | +4.7 (-3.7 to +13.1) |
| martyr | 47 | 76.6% | 453 | 72.8% | +3.7 (-9.0 to +16.5) |
| gravedigger | 125 | 76.0% | 375 | 72.3% | +3.7 (-5.0 to +12.5) |
| lamplighter | 92 | 76.1% | 408 | 72.5% | +3.5 (-6.2 to +13.3) |
| veteran | 59 | 76.3% | 441 | 72.8% | +3.5 (-8.1 to +15.1) |
| executor | 48 | 75.0% | 452 | 73.0% | +2.0 (-10.9 to +14.9) |
| augur | 90 | 72.2% | 410 | 73.4% | -1.2 (-11.4 to +9.0) |
| registrar | 204 | 73.5% | 296 | 73.0% | +0.6 (-7.3 to +8.4) |
| magistrate | 37 | 73.0% | 463 | 73.2% | -0.2 (-15.1 to +14.6) |
| clerk | 268 | 73.1% | 232 | 73.3% | -0.1 (-7.9 to +7.6) |
| seer | 86 | 73.3% | 414 | 73.2% | +0.1 (-10.2 to +10.3) |
| surveyor | 254 | 73.2% | 246 | 73.2% | +0.1 (-7.7 to +7.8) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| poisoner | 111 | 63.1% | 389 | 76.1% | -13.0 (-23.0 to -3.1) **\*** |
| changeling | 145 | 80.0% | 355 | 70.4% | +9.6 (+1.5 to +17.6) **\*** |
| scion | 121 | 76.9% | 379 | 72.0% | +4.8 (-3.9 to +13.6) |
| revenant | 123 | 70.7% | 377 | 74.0% | -3.3 (-12.5 to +5.9) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| marked | 116 | 78.4% | 384 | 71.6% | +6.8 (-1.9 to +15.6) |
| delusional | 122 | 70.5% | 378 | 74.1% | -3.6 (-12.8 to +5.6) |
| unrequited | 129 | 71.3% | 371 | 73.9% | -2.5 (-11.5 to +6.5) |
| ill_omened | 133 | 72.9% | 367 | 73.3% | -0.4 (-9.2 to +8.4) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 2 night-walkers | 244 | 73.8% | 256 | 72.7% | +1.1 (-6.6 to +8.9) |
| 3 night-walkers | 205 | 72.7% | 295 | 73.6% | -0.9 (-8.8 to +7.0) |
| 4 night-walkers | 51 | 72.5% | 449 | 73.3% | -0.7 (-13.6 to +12.2) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 294 | 2.1 | 19.7% | 8.2% | 91.8% |
| clerk | 268 | 2.3 | 13.4% | 13.1% | 93.7% |
| surveyor | 254 | 2.2 | 16.5% | 9.1% | 96.9% |
| archivist | 233 | 1.7 | 40.3% | 5.2% | 94.0% |
| registrar | 204 | 2.0 | 32.4% | 8.8% | 81.4% |
| dowser | 141 | 1.6 | 50.4% | 6.4% | 77.3% |
| gravedigger | 125 | 1.9 | 38.4% | 4.0% | 83.2% |
| nightwatch | 110 | 1.6 | 56.4% | 2.7% | 83.6% |
| lamplighter | 92 | 1.7 | 39.1% | 6.5% | 72.8% |
| augur | 90 | 1.8 | 45.6% | 4.4% | 71.1% |
| seer | 86 | 2.1 | 41.9% | 4.7% | 82.6% |
| medium | 84 | 2.1 | 34.5% | 6.0% | 78.6% |
| confessor | 74 | 1.9 | 51.4% | 8.1% | 87.8% |
| warden | 62 | 1.9 | 46.8% | 4.8% | 77.4% |
| monitor | 61 | 1.7 | 39.3% | 6.6% | 78.7% |
| veteran | 59 | 2.8 | 8.5% | 10.2% | 88.1% |
| executor | 48 | 1.9 | 41.7% | 4.2% | 81.2% |
| chronicler | 47 | 2.3 | 19.1% | 17.0% | 61.7% |
| martyr | 47 | 1.8 | 21.3% | 10.6% | 70.2% |
| psychologist | 45 | 2.3 | 17.8% | 13.3% | 88.9% |
| sexton | 39 | 2.2 | 33.3% | 12.8% | 76.9% |
| magistrate | 37 | 2.2 | 32.4% | 2.7% | 64.9% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 97 | 65 | 0.0% | 77.3% |
| nightwatch | 82 | 52 | 0.0% | 53.7% |
| lamplighter | 80 | 65 | 0.0% | 66.2% |
| medium | 75 | 52 | 0.0% | 84.0% |
| gravedigger | 61 | 25 | 4.9% | 62.3% |
| surveyor | 54 | 19 | 1.9% | 50.0% |
| archivist | 53 | 25 | 5.7% | 73.6% |
| clerk | 52 | 17 | 5.8% | 73.1% |
| dowser | 48 | 21 | 0.0% | 60.4% |
| warden | 44 | 42 | 0.0% | 63.6% |
| executor | 43 | 17 | 0.0% | 62.8% |
| psychologist | 37 | 17 | 0.0% | 59.5% |
| rumormonger | 37 | 12 | 10.8% | 75.7% |
| magistrate | 36 | 10 | 0.0% | 52.8% |
| registrar | 34 | 15 | 0.0% | 85.3% |
| seer | 31 | 11 | 0.0% | 38.7% |
| chronicler | 30 | 13 | 0.0% | 66.7% |
| augur | 29 | 12 | 0.0% | 44.8% |
| monitor | 28 | 10 | 0.0% | 67.9% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| demon + rumormonger | 294 | 68.7% | 206 | 79.6% | -10.9 (-18.5 to -3.3) |
| archivist + demon | 233 | 78.5% | 267 | 68.5% | +10.0 (+2.3 to +17.7) |

### 7 NPCs, passive, Storyteller evil

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| dowser | 141 | 46.1% | 359 | 24.8% | +21.3 (+11.9 to +30.7) **\*** |
| nightwatch | 110 | 45.5% | 390 | 26.7% | +18.8 (+8.5 to +29.1) **\*** |
| veteran | 59 | 42.4% | 441 | 29.3% | +13.1 (-0.2 to +26.4) |
| martyr | 47 | 19.1% | 453 | 32.0% | -12.9 (-24.9 to -0.8) **\*** |
| chronicler | 47 | 21.3% | 453 | 31.8% | -10.5 (-23.0 to +2.0) |
| registrar | 204 | 25.0% | 296 | 34.8% | -9.8 (-17.8 to -1.8) **\*** |
| executor | 48 | 22.9% | 452 | 31.6% | -8.7 (-21.4 to +3.9) |
| medium | 84 | 23.8% | 416 | 32.2% | -8.4 (-18.6 to +1.8) |
| confessor | 74 | 24.3% | 426 | 31.9% | -7.6 (-18.3 to +3.1) |
| gravedigger | 125 | 26.4% | 375 | 32.3% | -5.9 (-14.9 to +3.2) |
| lamplighter | 92 | 26.1% | 408 | 31.9% | -5.8 (-15.8 to +4.3) |
| archivist | 233 | 33.5% | 267 | 28.5% | +5.0 (-3.1 to +13.1) |
| monitor | 61 | 34.4% | 439 | 30.3% | +4.1 (-8.5 to +16.8) |
| rumormonger | 294 | 29.3% | 206 | 33.0% | -3.8 (-12.0 to +4.5) |
| augur | 90 | 27.8% | 410 | 31.5% | -3.7 (-14.0 to +6.6) |
| sexton | 39 | 28.2% | 461 | 31.0% | -2.8 (-17.6 to +11.9) |
| seer | 86 | 32.6% | 414 | 30.4% | +2.1 (-8.7 to +13.0) |
| warden | 62 | 29.0% | 438 | 31.1% | -2.0 (-14.1 to +10.1) |
| clerk | 268 | 31.7% | 232 | 29.7% | +2.0 (-6.1 to +10.1) |
| magistrate | 37 | 29.7% | 463 | 30.9% | -1.2 (-16.5 to +14.2) |
| surveyor | 254 | 30.3% | 246 | 31.3% | -1.0 (-9.1 to +7.1) |
| psychologist | 45 | 31.1% | 455 | 30.8% | +0.3 (-13.8 to +14.5) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| poisoner | 111 | 23.4% | 389 | 32.9% | -9.5 (-18.6 to -0.3) **\*** |
| changeling | 145 | 36.6% | 355 | 28.5% | +8.1 (-1.0 to +17.2) |
| revenant | 123 | 27.6% | 377 | 31.8% | -4.2 (-13.4 to +5.0) |
| scion | 121 | 33.9% | 379 | 29.8% | +4.1 (-5.5 to +13.7) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 122 | 20.5% | 378 | 34.1% | -13.6 (-22.2 to -5.0) **\*** |
| unrequited | 129 | 38.0% | 371 | 28.3% | +9.7 (+0.1 to +19.2) **\*** |
| ill_omened | 133 | 36.1% | 367 | 28.9% | +7.2 (-2.2 to +16.6) |
| marked | 116 | 27.6% | 384 | 31.8% | -4.2 (-13.6 to +5.2) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 2 night-walkers | 244 | 27.5% | 256 | 34.0% | -6.5 (-14.6 to +1.5) |
| 3 night-walkers | 205 | 34.1% | 295 | 28.5% | +5.7 (-2.6 to +14.0) |
| 4 night-walkers | 51 | 33.3% | 449 | 30.5% | +2.8 (-10.8 to +16.4) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 294 | 3.0 | 17.3% | 23.8% | 95.2% |
| clerk | 268 | 3.0 | 20.1% | 18.3% | 94.0% |
| surveyor | 254 | 3.1 | 18.5% | 24.8% | 94.9% |
| archivist | 233 | 2.9 | 24.9% | 16.3% | 94.0% |
| registrar | 204 | 2.1 | 53.4% | 10.8% | 77.5% |
| dowser | 141 | 2.0 | 60.3% | 7.1% | 82.3% |
| gravedigger | 125 | 2.3 | 49.6% | 12.0% | 92.0% |
| nightwatch | 110 | 1.8 | 60.0% | 1.8% | 85.5% |
| lamplighter | 92 | 2.1 | 46.7% | 8.7% | 83.7% |
| augur | 90 | 2.0 | 56.7% | 11.1% | 77.8% |
| seer | 86 | 2.0 | 66.3% | 4.7% | 82.6% |
| medium | 84 | 2.4 | 40.5% | 10.7% | 85.7% |
| confessor | 74 | 2.2 | 54.1% | 10.8% | 86.5% |
| warden | 62 | 2.5 | 43.5% | 8.1% | 79.0% |
| monitor | 61 | 2.2 | 42.6% | 8.2% | 88.5% |
| veteran | 59 | 3.6 | 10.2% | 25.4% | 96.6% |
| executor | 48 | 2.4 | 52.1% | 12.5% | 91.7% |
| martyr | 47 | 2.7 | 27.7% | 14.9% | 80.9% |
| chronicler | 47 | 2.6 | 29.8% | 19.1% | 63.8% |
| psychologist | 45 | 2.5 | 28.9% | 11.1% | 77.8% |
| sexton | 39 | 2.6 | 35.9% | 15.4% | 74.4% |
| magistrate | 37 | 2.3 | 54.1% | 8.1% | 75.7% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 101 | 65 | 0.0% | 31.7% |
| lamplighter | 84 | 65 | 0.0% | 42.9% |
| nightwatch | 82 | 52 | 0.0% | 28.0% |
| medium | 74 | 52 | 0.0% | 33.8% |
| gravedigger | 61 | 25 | 3.3% | 44.3% |
| surveyor | 55 | 19 | 0.0% | 38.2% |
| archivist | 54 | 25 | 5.6% | 22.2% |
| clerk | 53 | 17 | 7.5% | 43.4% |
| dowser | 46 | 21 | 0.0% | 41.3% |
| executor | 45 | 17 | 0.0% | 40.0% |
| warden | 44 | 42 | 0.0% | 27.3% |
| magistrate | 38 | 10 | 0.0% | 26.3% |
| psychologist | 37 | 17 | 0.0% | 32.4% |
| rumormonger | 36 | 12 | 5.6% | 50.0% |
| chronicler | 35 | 13 | 0.0% | 34.3% |
| registrar | 33 | 15 | 0.0% | 51.5% |
| seer | 30 | 11 | 0.0% | 20.0% |
| augur | 29 | 12 | 0.0% | 31.0% |
| monitor | 28 | 10 | 3.6% | 35.7% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

### 7 NPCs, passive, Storyteller good

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| dowser | 141 | 56.7% | 359 | 34.5% | +22.2 (+12.7 to +31.7) **\*** |
| nightwatch | 110 | 56.4% | 390 | 36.4% | +20.0 (+9.5 to +30.4) **\*** |
| archivist | 233 | 49.4% | 267 | 33.3% | +16.0 (+7.5 to +24.6) **\*** |
| rumormonger | 294 | 34.7% | 206 | 49.5% | -14.8 (-23.6 to -6.1) **\*** |
| warden | 62 | 29.0% | 438 | 42.5% | -13.4 (-25.6 to -1.2) **\*** |
| psychologist | 45 | 28.9% | 455 | 42.0% | -13.1 (-27.1 to +0.9) |
| medium | 84 | 32.1% | 416 | 42.5% | -10.4 (-21.5 to +0.7) |
| monitor | 61 | 49.2% | 439 | 39.6% | +9.5 (-3.8 to +22.9) |
| registrar | 204 | 35.8% | 296 | 44.3% | -8.5 (-17.1 to +0.2) |
| martyr | 47 | 34.0% | 453 | 41.5% | -7.5 (-21.7 to +6.8) |
| chronicler | 47 | 34.0% | 453 | 41.5% | -7.5 (-21.7 to +6.8) |
| seer | 86 | 34.9% | 414 | 42.0% | -7.1 (-18.3 to +4.0) |
| augur | 90 | 37.8% | 410 | 41.5% | -3.7 (-14.8 to +7.4) |
| lamplighter | 92 | 38.0% | 408 | 41.4% | -3.4 (-14.4 to +7.6) |
| magistrate | 37 | 37.8% | 463 | 41.0% | -3.2 (-19.5 to +13.1) |
| sexton | 39 | 43.6% | 461 | 40.6% | +3.0 (-13.2 to +19.2) |
| surveyor | 254 | 39.4% | 246 | 42.3% | -2.9 (-11.5 to +5.7) |
| clerk | 268 | 41.8% | 232 | 39.7% | +2.1 (-6.5 to +10.8) |
| executor | 48 | 39.6% | 452 | 40.9% | -1.3 (-15.9 to +13.2) |
| confessor | 74 | 41.9% | 426 | 40.6% | +1.3 (-10.9 to +13.5) |
| gravedigger | 125 | 41.6% | 375 | 40.5% | +1.1 (-8.9 to +11.0) |
| veteran | 59 | 40.7% | 441 | 40.8% | -0.1 (-13.5 to +13.2) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling | 145 | 49.7% | 355 | 37.2% | +12.5 (+2.9 to +22.0) **\*** |
| revenant | 123 | 31.7% | 377 | 43.8% | -12.1 (-21.7 to -2.4) **\*** |
| poisoner | 111 | 33.3% | 389 | 42.9% | -9.6 (-19.7 to +0.5) |
| scion | 121 | 46.3% | 379 | 39.1% | +7.2 (-2.9 to +17.4) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 122 | 30.3% | 378 | 44.2% | -13.9 (-23.4 to -4.3) **\*** |
| marked | 116 | 45.7% | 384 | 39.3% | +6.4 (-3.9 to +16.7) |
| ill_omened | 133 | 44.4% | 367 | 39.5% | +4.9 (-5.0 to +14.7) |
| unrequited | 129 | 42.6% | 371 | 40.2% | +2.5 (-7.4 to +12.4) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 3 night-walkers | 205 | 44.4% | 295 | 38.3% | +6.1 (-2.7 to +14.9) |
| 2 night-walkers | 244 | 37.7% | 256 | 43.8% | -6.0 (-14.6 to +2.6) |
| 4 night-walkers | 51 | 41.2% | 449 | 40.8% | +0.4 (-13.8 to +14.7) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 294 | 2.9 | 19.4% | 17.3% | 95.2% |
| clerk | 268 | 3.0 | 17.2% | 18.7% | 95.5% |
| surveyor | 254 | 2.9 | 19.3% | 16.1% | 93.7% |
| archivist | 233 | 2.1 | 45.5% | 12.4% | 92.7% |
| registrar | 204 | 2.2 | 49.0% | 9.3% | 82.4% |
| dowser | 141 | 1.9 | 56.0% | 8.5% | 80.9% |
| gravedigger | 125 | 1.9 | 54.4% | 8.0% | 85.6% |
| nightwatch | 110 | 1.8 | 58.2% | 2.7% | 90.0% |
| lamplighter | 92 | 2.2 | 43.5% | 2.2% | 85.9% |
| augur | 90 | 2.1 | 51.1% | 12.2% | 75.6% |
| seer | 86 | 2.1 | 51.2% | 9.3% | 86.0% |
| medium | 84 | 2.4 | 40.5% | 8.3% | 77.4% |
| confessor | 74 | 2.2 | 56.8% | 2.7% | 83.8% |
| warden | 62 | 2.3 | 54.8% | 8.1% | 71.0% |
| monitor | 61 | 2.4 | 29.5% | 9.8% | 82.0% |
| veteran | 59 | 3.6 | 3.4% | 20.3% | 94.9% |
| executor | 48 | 2.3 | 39.6% | 16.7% | 87.5% |
| martyr | 47 | 2.9 | 14.9% | 6.4% | 89.4% |
| chronicler | 47 | 2.6 | 14.9% | 29.8% | 74.5% |
| psychologist | 45 | 2.7 | 24.4% | 20.0% | 86.7% |
| sexton | 39 | 2.9 | 25.6% | 15.4% | 64.1% |
| magistrate | 37 | 2.2 | 48.6% | 5.4% | 83.8% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 99 | 65 | 0.0% | 39.4% |
| lamplighter | 83 | 65 | 0.0% | 48.2% |
| nightwatch | 82 | 52 | 0.0% | 39.0% |
| medium | 76 | 52 | 0.0% | 44.7% |
| gravedigger | 63 | 25 | 4.8% | 50.8% |
| surveyor | 56 | 19 | 1.8% | 35.7% |
| archivist | 53 | 25 | 3.8% | 37.7% |
| clerk | 50 | 17 | 2.0% | 46.0% |
| dowser | 47 | 21 | 0.0% | 38.3% |
| warden | 44 | 42 | 0.0% | 34.1% |
| executor | 44 | 17 | 0.0% | 40.9% |
| magistrate | 38 | 10 | 0.0% | 39.5% |
| psychologist | 37 | 17 | 0.0% | 37.8% |
| chronicler | 37 | 13 | 0.0% | 48.6% |
| rumormonger | 37 | 12 | 8.1% | 54.1% |
| registrar | 34 | 15 | 0.0% | 61.8% |
| seer | 31 | 11 | 0.0% | 25.8% |
| monitor | 30 | 10 | 3.3% | 53.3% |
| augur | 28 | 12 | 0.0% | 46.4% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| archivist + demon | 233 | 49.4% | 267 | 33.3% | +16.0 (+7.5 to +24.6) |
| demon + rumormonger | 294 | 34.7% | 206 | 49.5% | -14.8 (-23.6 to -6.1) |

### 10 NPCs, bot insight 1.0, Storyteller evil

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| dowser | 190 | 77.9% | 310 | 64.2% | +13.7 (+5.7 to +21.7) **\*** |
| nightwatch | 167 | 77.8% | 333 | 65.2% | +12.7 (+4.6 to +20.8) **\*** |
| seer | 110 | 60.9% | 390 | 71.8% | -10.9 (-21.0 to -0.7) **\*** |
| monitor | 122 | 77.0% | 378 | 66.9% | +10.1 (+1.3 to +19.0) **\*** |
| registrar | 242 | 65.7% | 258 | 72.9% | -7.2 (-15.2 to +0.9) |
| martyr | 111 | 64.0% | 389 | 71.0% | -7.0 (-17.0 to +3.0) |
| confessor | 129 | 64.3% | 371 | 71.2% | -6.8 (-16.3 to +2.6) |
| chronicler | 100 | 65.0% | 400 | 70.5% | -5.5 (-15.9 to +4.9) |
| executor | 83 | 65.1% | 417 | 70.3% | -5.2 (-16.4 to +6.0) |
| surveyor | 264 | 67.0% | 236 | 72.0% | -5.0 (-13.0 to +3.1) |
| rumormonger | 292 | 70.9% | 208 | 67.3% | +3.6 (-4.7 to +11.8) |
| psychologist | 81 | 66.7% | 419 | 69.9% | -3.3 (-14.4 to +7.9) |
| warden | 137 | 71.5% | 363 | 68.6% | +2.9 (-6.0 to +11.9) |
| magistrate | 99 | 71.7% | 401 | 68.8% | +2.9 (-7.1 to +12.9) |
| archivist | 264 | 68.2% | 236 | 70.8% | -2.6 (-10.7 to +5.5) |
| medium | 160 | 70.6% | 340 | 68.8% | +1.8 (-6.8 to +10.4) |
| augur | 112 | 70.5% | 388 | 69.1% | +1.5 (-8.2 to +11.1) |
| veteran | 115 | 70.4% | 385 | 69.1% | +1.3 (-8.2 to +10.9) |
| lamplighter | 143 | 68.5% | 357 | 69.7% | -1.2 (-10.2 to +7.8) |
| clerk | 296 | 68.9% | 204 | 70.1% | -1.2 (-9.4 to +7.0) |
| gravedigger | 183 | 68.9% | 317 | 69.7% | -0.9 (-9.3 to +7.5) |
| sexton | 100 | 70.0% | 400 | 69.2% | +0.7 (-9.3 to +10.8) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| scion | 240 | 73.3% | 260 | 65.8% | +7.6 (-0.5 to +15.6) |
| revenant | 258 | 65.9% | 242 | 73.1% | -7.2 (-15.3 to +0.8) |
| poisoner | 240 | 66.7% | 260 | 71.9% | -5.3 (-13.3 to +2.8) |
| changeling | 262 | 71.8% | 238 | 66.8% | +4.9 (-3.1 to +13.0) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| ill_omened | 127 | 78.0% | 373 | 66.5% | +11.5 (+2.8 to +20.1) **\*** |
| delusional | 135 | 63.0% | 365 | 71.8% | -8.8 (-18.2 to +0.5) |
| unrequited | 112 | 63.4% | 388 | 71.1% | -7.7 (-17.7 to +2.3) |
| marked | 126 | 73.0% | 374 | 68.2% | +4.8 (-4.2 to +13.9) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 5 night-walkers | 85 | 74.1% | 415 | 68.4% | +5.7 (-4.6 to +16.0) |
| 4 night-walkers | 180 | 67.2% | 320 | 70.6% | -3.4 (-11.9 to +5.1) |
| 3 night-walkers | 235 | 69.4% | 265 | 69.4% | -0.1 (-8.2 to +8.0) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 296 | 3.4 | 9.1% | 12.5% | 95.3% |
| rumormonger | 292 | 3.3 | 7.2% | 9.6% | 96.2% |
| archivist | 264 | 3.1 | 12.5% | 14.8% | 94.3% |
| surveyor | 264 | 3.2 | 10.2% | 15.5% | 93.9% |
| registrar | 242 | 2.7 | 28.9% | 12.0% | 87.6% |
| dowser | 190 | 2.2 | 42.1% | 8.4% | 90.5% |
| gravedigger | 183 | 2.3 | 41.5% | 8.7% | 88.5% |
| nightwatch | 167 | 2.0 | 60.5% | 4.8% | 88.6% |
| medium | 160 | 2.5 | 28.7% | 8.1% | 86.9% |
| lamplighter | 143 | 2.2 | 39.2% | 5.6% | 79.0% |
| warden | 137 | 2.4 | 39.4% | 11.7% | 89.8% |
| confessor | 129 | 2.3 | 40.3% | 8.5% | 89.9% |
| monitor | 122 | 2.8 | 23.8% | 2.5% | 88.5% |
| veteran | 115 | 4.2 | 2.6% | 7.8% | 92.2% |
| augur | 112 | 2.3 | 33.9% | 0.9% | 86.6% |
| martyr | 111 | 3.1 | 9.9% | 9.9% | 91.0% |
| seer | 110 | 2.3 | 41.8% | 7.3% | 86.4% |
| chronicler | 100 | 2.8 | 14.0% | 11.0% | 82.0% |
| sexton | 100 | 2.7 | 22.0% | 13.0% | 77.0% |
| magistrate | 99 | 2.8 | 25.3% | 8.1% | 88.9% |
| executor | 83 | 2.9 | 21.7% | 13.3% | 88.0% |
| psychologist | 81 | 2.7 | 24.7% | 4.9% | 84.0% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 118 | 69 | 0.0% | 72.0% |
| surveyor | 105 | 17 | 3.8% | 64.8% |
| archivist | 97 | 22 | 4.1% | 64.9% |
| gravedigger | 91 | 22 | 2.2% | 69.2% |
| rumormonger | 86 | 18 | 7.0% | 74.4% |
| lamplighter | 85 | 58 | 0.0% | 64.7% |
| clerk | 85 | 22 | 2.4% | 69.4% |
| dowser | 85 | 25 | 0.0% | 76.5% |
| medium | 72 | 44 | 1.4% | 65.3% |
| nightwatch | 70 | 37 | 0.0% | 52.9% |
| registrar | 70 | 15 | 0.0% | 72.9% |
| psychologist | 69 | 12 | 0.0% | 59.4% |
| magistrate | 66 | 14 | 0.0% | 63.6% |
| seer | 66 | 22 | 0.0% | 68.2% |
| executor | 62 | 14 | 0.0% | 64.5% |
| warden | 59 | 52 | 1.7% | 71.2% |
| augur | 56 | 11 | 0.0% | 58.9% |
| chronicler | 54 | 17 | 0.0% | 70.4% |
| monitor | 36 | 9 | 0.0% | 77.8% |
| martyr | 20 | 0 | 0.0% | 80.0% |
| veteran | 10 | 0 | 0.0% | 80.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

### 10 NPCs, bot insight 1.0, Storyteller good

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| dowser | 190 | 82.1% | 310 | 68.4% | +13.7 (+6.2 to +21.2) **\*** |
| confessor | 129 | 66.7% | 371 | 76.0% | -9.3 (-18.6 to -0.1) **\*** |
| nightwatch | 167 | 79.0% | 333 | 70.9% | +8.2 (+0.3 to +16.0) **\*** |
| registrar | 242 | 69.8% | 258 | 77.1% | -7.3 (-15.0 to +0.4) |
| warden | 137 | 78.1% | 363 | 71.9% | +6.2 (-2.1 to +14.5) |
| chronicler | 100 | 69.0% | 400 | 74.8% | -5.8 (-15.8 to +4.3) |
| gravedigger | 183 | 70.5% | 317 | 75.4% | -4.9 (-13.0 to +3.2) |
| monitor | 122 | 77.0% | 378 | 72.5% | +4.6 (-4.2 to +13.3) |
| augur | 112 | 76.8% | 388 | 72.7% | +4.1 (-4.9 to +13.1) |
| rumormonger | 292 | 71.9% | 208 | 76.0% | -4.0 (-11.8 to +3.7) |
| medium | 160 | 71.2% | 340 | 74.7% | -3.5 (-11.9 to +4.9) |
| seer | 110 | 70.9% | 390 | 74.4% | -3.4 (-13.0 to +6.1) |
| sexton | 100 | 76.0% | 400 | 73.0% | +3.0 (-6.4 to +12.4) |
| surveyor | 264 | 72.3% | 236 | 75.0% | -2.7 (-10.4 to +5.1) |
| psychologist | 81 | 75.3% | 419 | 73.3% | +2.0 (-8.3 to +12.3) |
| executor | 83 | 72.3% | 417 | 73.9% | -1.6 (-12.1 to +8.9) |
| martyr | 111 | 74.8% | 389 | 73.3% | +1.5 (-7.7 to +10.7) |
| veteran | 115 | 73.0% | 385 | 73.8% | -0.7 (-9.9 to +8.5) |
| archivist | 264 | 73.9% | 236 | 73.3% | +0.6 (-7.2 to +8.3) |
| lamplighter | 143 | 73.4% | 357 | 73.7% | -0.2 (-8.8 to +8.3) |
| magistrate | 99 | 73.7% | 401 | 73.6% | +0.2 (-9.5 to +9.9) |
| clerk | 296 | 73.6% | 204 | 73.5% | +0.1 (-7.7 to +8.0) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling | 262 | 77.9% | 238 | 68.9% | +9.0 (+1.2 to +16.7) **\*** |
| poisoner | 240 | 70.0% | 260 | 76.9% | -6.9 (-14.7 to +0.8) |
| revenant | 258 | 71.7% | 242 | 75.6% | -3.9 (-11.6 to +3.8) |
| scion | 240 | 74.6% | 260 | 72.7% | +1.9 (-5.8 to +9.6) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 135 | 65.2% | 365 | 76.7% | -11.5 (-20.7 to -2.4) **\*** |
| ill_omened | 127 | 80.3% | 373 | 71.3% | +9.0 (+0.7 to +17.3) **\*** |
| marked | 126 | 77.8% | 374 | 72.2% | +5.6 (-3.0 to +14.1) |
| unrequited | 112 | 71.4% | 388 | 74.2% | -2.8 (-12.2 to +6.6) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 4 night-walkers | 180 | 75.6% | 320 | 72.5% | +3.1 (-4.9 to +11.0) |
| 3 night-walkers | 235 | 72.3% | 265 | 74.7% | -2.4 (-10.1 to +5.4) |
| 5 night-walkers | 85 | 72.9% | 415 | 73.7% | -0.8 (-11.1 to +9.6) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 296 | 3.0 | 10.1% | 12.2% | 94.9% |
| rumormonger | 292 | 3.4 | 8.2% | 8.9% | 96.6% |
| archivist | 264 | 2.5 | 24.6% | 8.7% | 96.2% |
| surveyor | 264 | 3.3 | 6.8% | 12.1% | 97.7% |
| registrar | 242 | 2.7 | 28.9% | 8.3% | 88.4% |
| dowser | 190 | 2.2 | 48.9% | 10.0% | 88.9% |
| gravedigger | 183 | 2.3 | 41.5% | 6.6% | 90.2% |
| nightwatch | 167 | 2.0 | 56.9% | 3.0% | 85.6% |
| medium | 160 | 2.7 | 27.5% | 10.0% | 83.1% |
| lamplighter | 143 | 2.2 | 39.9% | 1.4% | 80.4% |
| warden | 137 | 2.6 | 24.8% | 14.6% | 89.1% |
| confessor | 129 | 2.7 | 27.9% | 7.8% | 89.1% |
| monitor | 122 | 2.7 | 19.7% | 4.1% | 88.5% |
| veteran | 115 | 4.0 | 2.6% | 13.9% | 90.4% |
| augur | 112 | 2.5 | 28.6% | 4.5% | 84.8% |
| martyr | 111 | 2.9 | 10.8% | 7.2% | 89.2% |
| seer | 110 | 2.4 | 36.4% | 4.5% | 88.2% |
| chronicler | 100 | 3.2 | 10.0% | 9.0% | 77.0% |
| sexton | 100 | 2.7 | 28.0% | 8.0% | 73.0% |
| magistrate | 99 | 2.8 | 21.2% | 7.1% | 86.9% |
| executor | 83 | 2.8 | 20.5% | 10.8% | 91.6% |
| psychologist | 81 | 3.2 | 12.3% | 3.7% | 81.5% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 115 | 69 | 0.0% | 77.4% |
| surveyor | 105 | 17 | 3.8% | 69.5% |
| archivist | 94 | 22 | 2.1% | 60.6% |
| gravedigger | 91 | 22 | 1.1% | 64.8% |
| rumormonger | 86 | 18 | 8.1% | 68.6% |
| clerk | 85 | 22 | 2.4% | 78.8% |
| lamplighter | 84 | 58 | 0.0% | 70.2% |
| dowser | 81 | 25 | 0.0% | 69.1% |
| medium | 72 | 44 | 2.8% | 73.6% |
| nightwatch | 70 | 37 | 1.4% | 74.3% |
| registrar | 70 | 15 | 0.0% | 71.4% |
| magistrate | 69 | 14 | 0.0% | 66.7% |
| psychologist | 68 | 12 | 0.0% | 57.4% |
| seer | 66 | 22 | 0.0% | 63.6% |
| executor | 63 | 14 | 0.0% | 60.3% |
| warden | 59 | 52 | 1.7% | 72.9% |
| chronicler | 54 | 17 | 0.0% | 72.2% |
| augur | 54 | 11 | 1.9% | 64.8% |
| monitor | 37 | 9 | 0.0% | 64.9% |
| martyr | 25 | 0 | 4.0% | 72.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

### 10 NPCs, passive, Storyteller evil

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| dowser | 190 | 44.2% | 310 | 20.3% | +23.9 (+15.5 to +32.3) **\*** |
| nightwatch | 167 | 42.5% | 333 | 22.8% | +19.7 (+10.9 to +28.4) **\*** |
| confessor | 129 | 20.2% | 371 | 32.6% | -12.5 (-20.9 to -4.1) **\*** |
| seer | 110 | 20.0% | 390 | 32.1% | -12.1 (-20.8 to -3.3) **\*** |
| warden | 137 | 36.5% | 363 | 26.7% | +9.8 (+0.5 to +19.0) **\*** |
| sexton | 100 | 36.0% | 400 | 27.8% | +8.2 (-2.1 to +18.6) |
| surveyor | 264 | 25.8% | 236 | 33.5% | -7.7 (-15.7 to +0.3) |
| medium | 160 | 24.4% | 340 | 31.8% | -7.4 (-15.7 to +0.9) |
| registrar | 242 | 26.0% | 258 | 32.6% | -6.5 (-14.5 to +1.4) |
| chronicler | 100 | 25.0% | 400 | 30.5% | -5.5 (-15.1 to +4.1) |
| executor | 83 | 25.3% | 417 | 30.2% | -4.9 (-15.3 to +5.4) |
| veteran | 115 | 26.1% | 385 | 30.4% | -4.3 (-13.6 to +4.9) |
| monitor | 122 | 32.0% | 378 | 28.6% | +3.4 (-6.0 to +12.8) |
| martyr | 111 | 27.0% | 389 | 30.1% | -3.1 (-12.5 to +6.4) |
| archivist | 264 | 28.0% | 236 | 30.9% | -2.9 (-10.9 to +5.1) |
| psychologist | 81 | 27.2% | 419 | 29.8% | -2.7 (-13.3 to +8.0) |
| lamplighter | 143 | 28.0% | 357 | 30.0% | -2.0 (-10.8 to +6.8) |
| clerk | 296 | 30.1% | 204 | 28.4% | +1.6 (-6.5 to +9.7) |
| magistrate | 99 | 28.3% | 401 | 29.7% | -1.4 (-11.3 to +8.5) |
| gravedigger | 183 | 29.0% | 317 | 29.7% | -0.7 (-9.0 to +7.6) |
| rumormonger | 292 | 29.5% | 208 | 29.3% | +0.1 (-8.0 to +8.2) |
| augur | 112 | 29.5% | 388 | 29.4% | +0.1 (-9.5 to +9.7) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling | 262 | 33.2% | 238 | 25.2% | +8.0 (+0.1 to +15.9) **\*** |
| revenant | 258 | 26.7% | 242 | 32.2% | -5.5 (-13.5 to +2.5) |
| poisoner | 240 | 26.7% | 260 | 31.9% | -5.3 (-13.2 to +2.7) |
| scion | 240 | 30.8% | 260 | 28.1% | +2.8 (-5.2 to +10.8) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| ill_omened | 127 | 36.2% | 373 | 27.1% | +9.1 (-0.4 to +18.6) |
| delusional | 135 | 25.9% | 365 | 30.7% | -4.8 (-13.5 to +4.0) |
| unrequited | 112 | 27.7% | 388 | 29.9% | -2.2 (-11.7 to +7.2) |
| marked | 126 | 27.8% | 374 | 29.9% | -2.2 (-11.3 to +6.9) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 3 night-walkers | 235 | 26.4% | 265 | 32.1% | -5.7 (-13.7 to +2.3) |
| 5 night-walkers | 85 | 34.1% | 415 | 28.4% | +5.7 (-5.3 to +16.7) |
| 4 night-walkers | 180 | 31.1% | 320 | 28.4% | +2.7 (-5.7 to +11.1) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 296 | 4.0 | 10.8% | 21.3% | 96.6% |
| rumormonger | 292 | 4.1 | 7.2% | 21.6% | 97.6% |
| surveyor | 264 | 4.0 | 9.8% | 22.3% | 95.8% |
| archivist | 264 | 3.6 | 15.2% | 24.2% | 96.2% |
| registrar | 242 | 2.7 | 41.3% | 13.2% | 90.5% |
| dowser | 190 | 2.3 | 50.0% | 12.1% | 94.7% |
| gravedigger | 183 | 2.5 | 42.1% | 18.0% | 91.3% |
| nightwatch | 167 | 1.9 | 66.5% | 3.6% | 87.4% |
| medium | 160 | 3.0 | 22.5% | 23.1% | 91.9% |
| lamplighter | 143 | 2.7 | 31.5% | 11.2% | 88.1% |
| warden | 137 | 2.6 | 37.2% | 10.2% | 83.9% |
| confessor | 129 | 2.6 | 38.8% | 14.7% | 93.8% |
| monitor | 122 | 3.3 | 25.4% | 7.4% | 90.2% |
| veteran | 115 | 4.5 | 6.1% | 35.7% | 99.1% |
| augur | 112 | 2.8 | 36.6% | 12.5% | 87.5% |
| martyr | 111 | 3.5 | 10.8% | 17.1% | 92.8% |
| seer | 110 | 2.6 | 43.6% | 8.2% | 93.6% |
| sexton | 100 | 3.1 | 30.0% | 18.0% | 84.0% |
| chronicler | 100 | 3.5 | 11.0% | 13.0% | 87.0% |
| magistrate | 99 | 2.8 | 28.3% | 8.1% | 88.9% |
| executor | 83 | 3.1 | 25.3% | 20.5% | 92.8% |
| psychologist | 81 | 3.4 | 22.2% | 13.6% | 87.7% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 119 | 69 | 0.0% | 37.0% |
| surveyor | 107 | 17 | 5.6% | 41.1% |
| archivist | 94 | 22 | 0.0% | 45.7% |
| gravedigger | 92 | 22 | 1.1% | 47.8% |
| lamplighter | 86 | 58 | 0.0% | 44.2% |
| dowser | 86 | 25 | 1.2% | 44.2% |
| clerk | 86 | 22 | 3.5% | 40.7% |
| rumormonger | 84 | 18 | 4.8% | 51.2% |
| registrar | 73 | 15 | 0.0% | 46.6% |
| nightwatch | 72 | 37 | 2.8% | 38.9% |
| magistrate | 70 | 14 | 0.0% | 44.3% |
| medium | 69 | 43 | 0.0% | 42.0% |
| psychologist | 68 | 12 | 0.0% | 45.6% |
| executor | 65 | 14 | 0.0% | 53.8% |
| seer | 64 | 22 | 0.0% | 45.3% |
| warden | 58 | 52 | 0.0% | 25.9% |
| augur | 56 | 11 | 0.0% | 37.5% |
| chronicler | 55 | 17 | 0.0% | 56.4% |
| monitor | 37 | 9 | 0.0% | 54.1% |
| martyr | 25 | 1 | 8.0% | 52.0% |
| veteran | 11 | 0 | 9.1% | 27.3% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

### 10 NPCs, passive, Storyteller good

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 167 | 50.3% | 333 | 33.6% | +16.7 (+7.5 to +25.8) **\*** |
| dowser | 190 | 47.4% | 310 | 34.2% | +13.2 (+4.3 to +22.0) **\*** |
| martyr | 111 | 31.5% | 389 | 41.4% | -9.9 (-19.8 to +0.1) |
| medium | 160 | 32.5% | 340 | 42.4% | -9.9 (-18.8 to -0.9) **\*** |
| warden | 137 | 45.3% | 363 | 36.9% | +8.3 (-1.4 to +18.0) |
| lamplighter | 143 | 34.3% | 357 | 41.2% | -6.9 (-16.2 to +2.4) |
| archivist | 264 | 42.0% | 236 | 36.0% | +6.0 (-2.5 to +14.6) |
| sexton | 100 | 44.0% | 400 | 38.0% | +6.0 (-4.8 to +16.8) |
| rumormonger | 292 | 37.0% | 208 | 42.3% | -5.3 (-14.0 to +3.4) |
| magistrate | 99 | 35.4% | 401 | 40.1% | -4.8 (-15.4 to +5.8) |
| gravedigger | 183 | 36.6% | 317 | 40.7% | -4.1 (-12.9 to +4.7) |
| registrar | 242 | 37.2% | 258 | 41.1% | -3.9 (-12.4 to +4.7) |
| confessor | 129 | 36.4% | 371 | 40.2% | -3.7 (-13.4 to +6.0) |
| veteran | 115 | 36.5% | 385 | 40.0% | -3.5 (-13.5 to +6.6) |
| seer | 110 | 41.8% | 390 | 38.5% | +3.4 (-7.0 to +13.8) |
| chronicler | 100 | 37.0% | 400 | 39.8% | -2.8 (-13.4 to +7.9) |
| clerk | 296 | 38.2% | 204 | 40.7% | -2.5 (-11.2 to +6.2) |
| monitor | 122 | 41.0% | 378 | 38.6% | +2.4 (-7.7 to +12.4) |
| psychologist | 81 | 40.7% | 419 | 38.9% | +1.8 (-9.8 to +13.5) |
| surveyor | 264 | 38.6% | 236 | 39.8% | -1.2 (-9.8 to +7.4) |
| augur | 112 | 38.4% | 388 | 39.4% | -1.0 (-11.3 to +9.2) |
| executor | 83 | 38.6% | 417 | 39.3% | -0.8 (-12.2 to +10.7) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| scion | 240 | 42.1% | 260 | 36.5% | +5.5 (-3.0 to +14.1) |
| revenant | 258 | 37.2% | 242 | 41.3% | -4.1 (-12.7 to +4.4) |
| poisoner | 240 | 37.9% | 260 | 40.4% | -2.5 (-11.0 to +6.1) |
| changeling | 262 | 39.7% | 238 | 38.7% | +1.0 (-7.5 to +9.6) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 135 | 25.9% | 365 | 44.1% | -18.2 (-27.2 to -9.2) **\*** |
| ill_omened | 127 | 50.4% | 373 | 35.4% | +15.0 (+5.0 to +25.0) **\*** |
| marked | 126 | 42.9% | 374 | 38.0% | +4.9 (-5.1 to +14.8) |
| unrequited | 112 | 38.4% | 388 | 39.4% | -1.0 (-11.3 to +9.2) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 4 night-walkers | 180 | 46.7% | 320 | 35.0% | +11.7 (+2.7 to +20.6) **\*** |
| 5 night-walkers | 85 | 32.9% | 415 | 40.5% | -7.5 (-18.6 to +3.5) |
| 3 night-walkers | 235 | 35.7% | 265 | 42.3% | -6.5 (-15.1 to +2.0) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 296 | 3.9 | 9.8% | 20.3% | 95.6% |
| rumormonger | 292 | 4.0 | 11.0% | 20.2% | 97.3% |
| archivist | 264 | 3.1 | 27.3% | 15.2% | 97.7% |
| surveyor | 264 | 3.8 | 10.6% | 19.7% | 95.1% |
| registrar | 242 | 2.8 | 35.1% | 11.6% | 90.5% |
| dowser | 190 | 2.2 | 52.6% | 11.6% | 88.4% |
| gravedigger | 183 | 2.6 | 37.7% | 14.2% | 90.2% |
| nightwatch | 167 | 2.1 | 64.7% | 3.0% | 91.6% |
| medium | 160 | 3.1 | 21.9% | 14.4% | 92.5% |
| lamplighter | 143 | 2.7 | 38.5% | 4.9% | 82.5% |
| warden | 137 | 2.7 | 30.7% | 10.2% | 83.2% |
| confessor | 129 | 2.5 | 41.1% | 13.2% | 87.6% |
| monitor | 122 | 3.4 | 18.9% | 6.6% | 92.6% |
| veteran | 115 | 4.5 | 1.7% | 31.3% | 93.9% |
| augur | 112 | 2.6 | 33.0% | 5.4% | 87.5% |
| martyr | 111 | 3.7 | 13.5% | 20.7% | 93.7% |
| seer | 110 | 2.7 | 33.6% | 4.5% | 94.5% |
| sexton | 100 | 3.1 | 28.0% | 23.0% | 81.0% |
| chronicler | 100 | 3.4 | 11.0% | 18.0% | 86.0% |
| magistrate | 99 | 2.7 | 35.4% | 14.1% | 90.9% |
| executor | 83 | 3.5 | 22.9% | 21.7% | 91.6% |
| psychologist | 81 | 3.6 | 13.6% | 8.6% | 88.9% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 119 | 69 | 0.0% | 44.5% |
| surveyor | 109 | 17 | 6.4% | 50.5% |
| archivist | 95 | 22 | 2.1% | 41.1% |
| gravedigger | 91 | 22 | 0.0% | 49.5% |
| lamplighter | 87 | 58 | 1.1% | 52.9% |
| clerk | 87 | 22 | 4.6% | 55.2% |
| dowser | 85 | 25 | 0.0% | 50.6% |
| rumormonger | 83 | 18 | 3.6% | 51.8% |
| registrar | 73 | 15 | 0.0% | 57.5% |
| nightwatch | 71 | 37 | 1.4% | 33.8% |
| magistrate | 70 | 14 | 1.4% | 51.4% |
| medium | 69 | 44 | 0.0% | 40.6% |
| psychologist | 68 | 12 | 0.0% | 39.7% |
| seer | 66 | 22 | 0.0% | 39.4% |
| executor | 65 | 14 | 0.0% | 46.2% |
| warden | 58 | 52 | 0.0% | 44.8% |
| augur | 55 | 11 | 0.0% | 45.5% |
| chronicler | 55 | 17 | 0.0% | 60.0% |
| monitor | 37 | 9 | 0.0% | 56.8% |
| martyr | 24 | 0 | 4.2% | 62.5% |
| veteran | 10 | 0 | 0.0% | 30.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|
| 7 | 7 NPCs, bot insight 1.0, Storyteller evil | 500 | 209 (41.8%) | 35 (7.0%) | 119 | 137 |
| 7 | 7 NPCs, bot insight 1.0, Storyteller good | 500 | 200 (40.0%) | 38 (7.6%) | 166 | 96 |
| 10 | 10 NPCs, bot insight 1.0, Storyteller evil | 500 | 224 (44.8%) | 24 (4.8%) | 123 | 129 |
| 10 | 10 NPCs, bot insight 1.0, Storyteller good | 500 | 202 (40.4%) | 30 (6.0%) | 166 | 102 |

## Watch list (Michael, Dec 13)

The items under "Watch in the next sweeps" in docs/balance_sweep.md, with the reference figure where there is one. Claim worth is the public record's (Evil.public_claim_value), the Warden kept apart. Records from before the watch are skipped.

### 7 NPCs, bot insight 1.0, Storyteller evil (n=500)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 22 | 18.2% | – |
| One kill night survived | 78 | 38.5% | 36% |
| Two or more | 15 | 60.0% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 342 | 257 | 75.1% | 65% |
| Mid claim (worth 3) | 422 | 240 | 56.9% | 41% |
| Low claim (worth 2) | 139 | 66 | 47.5% | – |
| Claim worth nothing now (spent, Martyr, ...) | 1643 | 283 | 17.2% | – |
| The Warden | 40 | 27 | 67.5% | 22% |
| Never claimed | 1677 | 241 | 14.4% | 8% |

- Strong good claimants hanged: 28 of 405 (6.9%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.48 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 107, Minion 98, both 2, neither 35 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 181 (0.11 a day across the town; reference about 0.4). Good askers naming evil: 125 of 134 (93.3%) (reference 81%).
- Lookouts kept by the player (bot cells only): 869; saw someone 521; saw the Demon 317.
- Vouches for a claim: 0.12 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.17 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 13.
- Readings about others doubted: 0.23 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 15.65 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.00 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 227 of 358 (63.4%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 1221 kill choices (23 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 144 of 1198 (12.0%), and to spare its Demon frame in 216 of 1198 (18.0%).
- Evil reworking a made-up reading: 17 of 1667 (1.0%) of the checked readings (1705 made up, 38 never checked). Of the rest: kept 1444, slipped through unnoticed 97, held back 109, told true instead 0. Lies that did little against the frame but were kept to shield a teammate: 0.
- "I lost the thread" in answer to a presented case: 152 of 7300 (2.1%) of fresh hearings ("that doesn't square with what I know": 43, apart).
- Spare the Delusional (smarter evil 3.1): evil took 76 kill candidates to be Delusional, 33 of 76 (43.4%) of them rightly; it saw through 33 of 247 (13.4%) of the real Delusional's candidacies. The spare changed the pick 16 times; 9 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 1 claimants poisoned (1 after a wrong poisoned reading, 0 after only true clears), declined 5, broke off 0. Kept poisoned 0 nights; of the 0 readings shared from them, – (none) misled. Killed all the same while kept: 1.
- A failed kill's penalty lifted once its protector was gone: 1 candidacies; the Demon went back for them 1 times.
- Reading an unclaimed walker (smarter evil 3.5): 30 kill candidacies carried the walker bonus. Really a walking gift: 21 of 30 (70.0%); the Unrequited: 7; anything else: 2. The bonus changed the pick 11 times; 14 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 33 opportunities in 500 games (0.07 a game, 0.03 per evil soul); evil took 19 of 33 (57.6%). Told by gossip 1 times, at the meeting 18. Listeners noticed the swap 0 times (and an honest relay clashed 0 times).
- Contesting a relayed dead reading (Michael, Dec 21) in 500 games: no answers. Evil had 0 chances to answer a true relay and took 0.
- Backing the Demon's walking claim (Michael, Dec 22) in 500 games: the Demon told the town a walking story in 84; a Minion had 10 nights it could back one and backed 2, telling the town of 0. Good souls caught it lying 0 times. In games with a backing the Demon was hanged in 0 and the backer in 0.
- A faked quiet night (Michael, Dec 22) in 500 games: evil held a Warden or Veteran bluff in 52, had 18 nights it could fake, and faked 6 (Warden 6, Veteran 0; 6 the Demon's own bluff). The bluffer claimed the gift in 6, was hanged within two days in 4, and evil won 2. The good's mean suspicion of the bluffer went 0.17 -> 0.34 from the fake to the end, and their trust 0.53 -> 0.32.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.181, good 0.124, evil/good 1.46× (target about 1.5×, #1106). Of all accusations: evil 538 of 1492 (36.1%), good 747 of 2385 (31.3%). Evil borrowed the town's reason: 617; held its tongue: 617.
- The Revenant as evil's frame (#1107): dealt in 123 game(s); evil switched to it in 122 of 123 (99.2%); hanged in 46, with its curse ready in 43; evil won 45 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 120 of 7430 (1.6%) of good votes (1001 carried the preference); in 79 of 500 (15.8%) games.

**Case reach by badge** (each listener's first hearing of a presented case)

| Badge | Hearings | Accept / partial / reject | Mean move toward the claim | Moved against | Cards push against | Voted on the target that day | Voted yes | Of those votes, near the line |
|---|---|---|---|---|---|---|---|---|
| strong | 592 | 510 / 48 / 34 | +0.239 | 0.2% | 9.6% | 560 | 92.7% | 2.1% |
| damning | 24 | 22 / 2 / 0 | +0.144 | 0.0% | 0.0% | 24 | 95.8% | 0.0% |
| moderate | 809 | 537 / 136 / 136 | +0.133 | 1.9% | 9.9% | 704 | 77.3% | 9.5% |
| weak | 2085 | 515 / 756 / 814 | +0.041 | 2.0% | 3.0% | 1161 | 55.8% | 11.9% |
| contradicts | 20 | 2 / 4 / 14 | +0.016 | 25.0% | 0.0% | 16 | 75.0% | 12.5% |
| ungraded | 1123 | 549 / 84 / 490 | +0.030 | 10.3% | 0.0% | 1110 | 84.4% | 5.2% |
| none | 679 | 103 / 170 / 406 | +0.020 | 7.5% | 2.5% | 523 | 70.7% | 8.0% |

Near-the-line carry is a stand-in (no dry votes): of the listeners who voted on the case's target the same day, how many voted yes and how many sat within 0.05 of the line. It shows who was carried, not a before and after.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 76 | 310 | 4.08 |
| damning | 3 | 13 | 4.33 |
| moderate | 166 | 474 | 2.86 |
| weak | 474 | 1024 | 2.16 |
| contradicts | 110 | 179 | 1.63 |
| none | 774 | 1243 | 1.61 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| nightwatch | 275 | 27.3% | – |
| lamplighter | 269 | 42.0% | 18.6% |
| dowser | 113 | 38.1% | 29.5% |
| seer | 85 | 4.7% | 50.0% |
| archivist | 56 | 0.0% | – |
| surveyor | 56 | 28.6% | 50.0% |
| clerk | 50 | 8.0% | – |
| gravedigger | 41 | 39.0% | – |

### 7 NPCs, bot insight 1.0, Storyteller good (n=500)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 24 | 50.0% | – |
| One kill night survived | 86 | 43.0% | 36% |
| Two or more | 15 | 33.3% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 316 | 220 | 69.6% | 65% |
| Mid claim (worth 3) | 392 | 197 | 50.3% | 41% |
| Low claim (worth 2) | 121 | 51 | 42.1% | – |
| Claim worth nothing now (spent, Martyr, ...) | 1504 | 303 | 20.1% | – |
| The Warden | 36 | 26 | 72.2% | 22% |
| Never claimed | 1683 | 236 | 14.0% | 8% |

- Strong good claimants hanged: 26 of 401 (6.5%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.39 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 96, Minion 70, both 0, neither 29 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 174 (0.11 a day across the town; reference about 0.4). Good askers naming evil: 123 of 132 (93.2%) (reference 81%).
- Lookouts kept by the player (bot cells only): 803; saw someone 534; saw the Demon 332.
- Vouches for a claim: 0.14 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.18 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 9.
- Readings about others doubted: 0.23 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 14.85 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.01 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 227 of 358 (63.4%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 1134 kill choices (19 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 130 of 1115 (11.7%), and to spare its Demon frame in 244 of 1115 (21.9%).
- Evil reworking a made-up reading: 25 of 1587 (1.6%) of the checked readings (1616 made up, 29 never checked). Of the rest: kept 1323, slipped through unnoticed 106, held back 132, told true instead 1. Lies that did little against the frame but were kept to shield a teammate: 2.
- "I lost the thread" in answer to a presented case: 118 of 7245 (1.6%) of fresh hearings ("that doesn't square with what I know": 69, apart).
- Spare the Delusional (smarter evil 3.1): evil took 32 kill candidates to be Delusional, 27 of 32 (84.4%) of them rightly; it saw through 27 of 224 (12.1%) of the real Delusional's candidacies. The spare changed the pick 6 times; 8 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 3 claimants poisoned (3 after a wrong poisoned reading, 0 after only true clears), declined 2, broke off 0. Kept poisoned 3 nights; of the 2 readings shared from them, 2 of 2 (100.0%) misled. Killed all the same while kept: 1.
- A failed kill's penalty lifted once its protector was gone: 5 candidacies; the Demon went back for them 1 times.
- Reading an unclaimed walker (smarter evil 3.5): 33 kill candidacies carried the walker bonus. Really a walking gift: 25 of 33 (75.8%); the Unrequited: 5; anything else: 3. The bonus changed the pick 16 times; 19 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 28 opportunities in 500 games (0.06 a game, 0.03 per evil soul); evil took 17 of 28 (60.7%). Told by gossip 1 times, at the meeting 14. Listeners noticed the swap 0 times (and an honest relay clashed 0 times).
- Contesting a relayed dead reading (Michael, Dec 21) in 500 games: no answers. Evil had 0 chances to answer a true relay and took 0.
- Backing the Demon's walking claim (Michael, Dec 22) in 500 games: the Demon told the town a walking story in 80; a Minion had 7 nights it could back one and backed 2, telling the town of 0. Good souls caught it lying 0 times. In games with a backing the Demon was hanged in 1 and the backer in 1.
- A faked quiet night (Michael, Dec 22) in 500 games: evil held a Warden or Veteran bluff in 51, had 12 nights it could fake, and faked 6 (Warden 6, Veteran 0; 5 the Demon's own bluff). The bluffer claimed the gift in 6, was hanged within two days in 2, and evil won 3. The good's mean suspicion of the bluffer went 0.14 -> 0.23 from the fake to the end, and their trust 0.58 -> 0.28.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.163, good 0.122, evil/good 1.34× (target about 1.5×, #1106). Of all accusations: evil 462 of 1399 (33.0%), good 716 of 2413 (29.7%). Evil borrowed the town's reason: 595; held its tongue: 613.
- The Revenant as evil's frame (#1107): dealt in 123 game(s); evil switched to it in 123 of 123 (100.0%); hanged in 41, with its curse ready in 40; evil won 36 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 151 of 6967 (2.2%) of good votes (1056 carried the preference); in 94 of 500 (18.8%) games.

**Case reach by badge** (each listener's first hearing of a presented case)

| Badge | Hearings | Accept / partial / reject | Mean move toward the claim | Moved against | Cards push against | Voted on the target that day | Voted yes | Of those votes, near the line |
|---|---|---|---|---|---|---|---|---|
| strong | 688 | 598 / 54 / 36 | +0.234 | 1.3% | 18.3% | 658 | 95.9% | 1.8% |
| damning | 20 | 14 / 6 / 0 | +0.107 | 0.0% | 5.0% | 20 | 100.0% | 0.0% |
| moderate | 816 | 502 / 185 / 129 | +0.115 | 2.5% | 14.0% | 718 | 74.1% | 9.3% |
| weak | 2126 | 421 / 892 / 813 | +0.037 | 2.6% | 5.3% | 1167 | 62.6% | 11.7% |
| contradicts | 2 | 0 / 1 / 1 | +0.022 | 0.0% | 0.0% | 2 | 50.0% | 0.0% |
| ungraded | 1264 | 638 / 90 / 536 | +0.027 | 11.8% | 0.0% | 1254 | 86.8% | 3.7% |
| none | 550 | 59 / 143 / 348 | +0.017 | 9.1% | 4.7% | 425 | 67.1% | 9.9% |

Near-the-line carry is a stand-in (no dry votes): of the listeners who voted on the case's target the same day, how many voted yes and how many sat within 0.05 of the line. It shows who was carried, not a before and after.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 59 | 248 | 4.20 |
| damning | 2 | 8 | 4.00 |
| moderate | 187 | 559 | 2.99 |
| weak | 393 | 840 | 2.14 |
| contradicts | 101 | 156 | 1.54 |
| none | 703 | 1057 | 1.50 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| nightwatch | 254 | 28.0% | – |
| lamplighter | 253 | 46.2% | 18.4% |
| dowser | 109 | 30.3% | 29.6% |
| seer | 90 | 5.6% | 50.0% |
| surveyor | 56 | 28.6% | 50.0% |
| archivist | 55 | 0.0% | – |
| clerk | 52 | 1.9% | – |
| gravedigger | 32 | 43.8% | – |

### 7 NPCs, passive, Storyteller evil (n=500)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 13 | 15.4% | – |
| One kill night survived | 91 | 47.3% | 36% |
| Two or more | 23 | 73.9% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 430 | 316 | 73.5% | 65% |
| Mid claim (worth 3) | 624 | 359 | 57.5% | 41% |
| Low claim (worth 2) | 188 | 90 | 47.9% | – |
| Claim worth nothing now (spent, Martyr, ...) | 2388 | 493 | 20.6% | – |
| The Warden | 58 | 39 | 67.2% | 22% |
| Never claimed | 1800 | 265 | 14.7% | 8% |

- Strong good claimants hanged: 34 of 415 (8.2%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.75 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 120, Minion 215, both 0, neither 38 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.18 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.26 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 4.
- Readings about others doubted: 0.23 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 11.41 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.01 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 227 of 358 (63.4%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 1620 kill choices (30 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 198 of 1590 (12.5%), and to spare its Demon frame in 287 of 1590 (18.1%).
- Evil reworking a made-up reading: 25 of 2166 (1.2%) of the checked readings (2205 made up, 39 never checked). Of the rest: kept 1868, slipped through unnoticed 135, held back 136, told true instead 2. Lies that did little against the frame but were kept to shield a teammate: 0.
- "I lost the thread": no presented cases heard in this cell.
- Spare the Delusional (smarter evil 3.1): evil took 83 kill candidates to be Delusional, 34 of 83 (41.0%) of them rightly; it saw through 34 of 267 (12.7%) of the real Delusional's candidacies. The spare changed the pick 13 times; 18 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 1 claimants poisoned (1 after a wrong poisoned reading, 0 after only true clears), declined 10, broke off 0. Kept poisoned 0 nights; of the 0 readings shared from them, – (none) misled. Killed all the same while kept: 1.
- A failed kill's penalty lifted once its protector was gone: 5 candidacies; the Demon went back for them 3 times.
- Reading an unclaimed walker (smarter evil 3.5): 38 kill candidacies carried the walker bonus. Really a walking gift: 32 of 38 (84.2%); the Unrequited: 4; anything else: 2. The bonus changed the pick 12 times; 20 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 37 opportunities in 500 games (0.07 a game, 0.04 per evil soul); evil took 17 of 37 (45.9%). Told by gossip 3 times, at the meeting 15. Listeners noticed the swap 0 times (and an honest relay clashed 0 times).
- Contesting a relayed dead reading (Michael, Dec 21) in 500 games: no answers. Evil had 0 chances to answer a true relay and took 0.
- Backing the Demon's walking claim (Michael, Dec 22) in 500 games: the Demon told the town a walking story in 48; a Minion had 7 nights it could back one and backed 1, telling the town of 0. Good souls caught it lying 0 times. In games with a backing the Demon was hanged in 0 and the backer in 0.
- A faked quiet night (Michael, Dec 22) in 500 games: evil held a Warden or Veteran bluff in 49, had 17 nights it could fake, and faked 12 (Warden 11, Veteran 1; 9 the Demon's own bluff). The bluffer claimed the gift in 12, was hanged within two days in 3, and evil won 9. The good's mean suspicion of the bluffer went 0.19 -> 0.18 from the fake to the end, and their trust 0.49 -> 0.14.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.174, good 0.124, evil/good 1.40× (target about 1.5×, #1106). Of all accusations: evil 655 of 1986 (33.0%), good 819 of 2940 (27.9%). Evil borrowed the town's reason: 846; held its tongue: 702.
- The Revenant as evil's frame (#1107): dealt in 123 game(s); evil switched to it in 123 of 123 (100.0%); hanged in 53, with its curse ready in 53; evil won 89 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 64 of 9487 (0.7%) of good votes (769 carried the preference); in 51 of 500 (10.2%) games.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 175 | 514 | 2.94 |
| damning | 12 | 32 | 2.67 |
| moderate | 443 | 1028 | 2.32 |
| weak | 910 | 1635 | 1.80 |
| contradicts | 152 | 237 | 1.56 |
| none | 1571 | 2573 | 1.64 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| lamplighter | 329 | 46.2% | 19.3% |
| nightwatch | 316 | 21.8% | – |
| dowser | 120 | 31.7% | 29.8% |
| seer | 100 | 1.0% | 50.0% |
| surveyor | 55 | 32.7% | 50.0% |
| archivist | 55 | 0.0% | – |
| clerk | 53 | 1.9% | – |
| gravedigger | 30 | 66.7% | – |

### 7 NPCs, passive, Storyteller good (n=500)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 27 | 29.6% | – |
| One kill night survived | 99 | 55.6% | 36% |
| Two or more | 19 | 52.6% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 409 | 291 | 71.1% | 65% |
| Mid claim (worth 3) | 575 | 307 | 53.4% | 41% |
| Low claim (worth 2) | 198 | 85 | 42.9% | – |
| Claim worth nothing now (spent, Martyr, ...) | 2214 | 488 | 22.0% | – |
| The Warden | 49 | 34 | 69.4% | 22% |
| Never claimed | 1826 | 255 | 14.0% | 8% |

- Strong good claimants hanged: 36 of 417 (8.6%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.63 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 113, Minion 161, both 0, neither 39 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.19 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.27 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 4.
- Readings about others doubted: 0.24 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 10.62 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.03 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 227 of 358 (63.4%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 1527 kill choices (17 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 148 of 1510 (9.8%), and to spare its Demon frame in 274 of 1510 (18.1%).
- Evil reworking a made-up reading: 33 of 2036 (1.6%) of the checked readings (2071 made up, 35 never checked). Of the rest: kept 1724, slipped through unnoticed 137, held back 141, told true instead 1. Lies that did little against the frame but were kept to shield a teammate: 2.
- "I lost the thread": no presented cases heard in this cell.
- Spare the Delusional (smarter evil 3.1): evil took 36 kill candidates to be Delusional, 32 of 36 (88.9%) of them rightly; it saw through 32 of 263 (12.2%) of the real Delusional's candidacies. The spare changed the pick 9 times; 11 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 5 claimants poisoned (3 after a wrong poisoned reading, 2 after only true clears), declined 8, broke off 0. Kept poisoned 6 nights; of the 4 readings shared from them, 2 of 4 (50.0%) misled. Killed all the same while kept: 1.
- A failed kill's penalty lifted once its protector was gone: 9 candidacies; the Demon went back for them 7 times.
- Reading an unclaimed walker (smarter evil 3.5): 43 kill candidacies carried the walker bonus. Really a walking gift: 35 of 43 (81.4%); the Unrequited: 5; anything else: 3. The bonus changed the pick 13 times; 22 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 40 opportunities in 500 games (0.08 a game, 0.04 per evil soul); evil took 23 of 40 (57.5%). Told by gossip 9 times, at the meeting 21. Listeners noticed the swap 0 times (and an honest relay clashed 0 times).
- Contesting a relayed dead reading (Michael, Dec 21) in 500 games: no answers. Evil had 0 chances to answer a true relay and took 0.
- Backing the Demon's walking claim (Michael, Dec 22) in 500 games: the Demon told the town a walking story in 49; a Minion had 10 nights it could back one and backed 3, telling the town of 1. Good souls caught it lying 0 times. In games with a backing the Demon was hanged in 0 and the backer in 1.
- A faked quiet night (Michael, Dec 22) in 500 games: evil held a Warden or Veteran bluff in 53, had 24 nights it could fake, and faked 15 (Warden 13, Veteran 2; 10 the Demon's own bluff). The bluffer claimed the gift in 15, was hanged within two days in 5, and evil won 9. The good's mean suspicion of the bluffer went 0.23 -> 0.28 from the fake to the end, and their trust 0.51 -> 0.24.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.179, good 0.115, evil/good 1.56× (target about 1.5×, #1106). Of all accusations: evil 643 of 1905 (33.8%), good 749 of 2782 (26.9%). Evil borrowed the town's reason: 768; held its tongue: 781.
- The Revenant as evil's frame (#1107): dealt in 123 game(s); evil switched to it in 123 of 123 (100.0%); hanged in 56, with its curse ready in 56; evil won 84 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 77 of 9283 (0.8%) of good votes (883 carried the preference); in 58 of 500 (11.6%) games.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 173 | 536 | 3.10 |
| damning | 14 | 37 | 2.64 |
| moderate | 418 | 1006 | 2.41 |
| weak | 968 | 1829 | 1.89 |
| contradicts | 152 | 242 | 1.59 |
| none | 1364 | 2221 | 1.63 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| lamplighter | 314 | 44.3% | 19.1% |
| nightwatch | 306 | 20.3% | – |
| dowser | 114 | 36.0% | 29.4% |
| seer | 98 | 1.0% | 50.0% |
| surveyor | 56 | 25.0% | 50.0% |
| archivist | 54 | 0.0% | – |
| clerk | 50 | 0.0% | – |
| gravedigger | 34 | 52.9% | – |

### 10 NPCs, bot insight 1.0, Storyteller evil (n=500)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 48 | 18.8% | – |
| One kill night survived | 205 | 34.1% | 36% |
| Two or more | 85 | 43.5% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 680 | 405 | 59.6% | 65% |
| Mid claim (worth 3) | 1048 | 429 | 40.9% | 41% |
| Low claim (worth 2) | 391 | 116 | 29.7% | – |
| Claim worth nothing now (spent, Martyr, ...) | 2817 | 345 | 12.2% | – |
| The Warden | 146 | 77 | 52.7% | 22% |
| Never claimed | 3018 | 248 | 8.2% | 8% |

- Strong good claimants hanged: 44 of 628 (7.0%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.72 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 127, Minion 125, both 0, neither 109 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 364 (0.17 a day across the town; reference about 0.4). Good askers naming evil: 272 of 311 (87.5%) (reference 81%).
- Lookouts kept by the player (bot cells only): 1319; saw someone 909; saw the Demon 461.
- Vouches for a claim: 0.36 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.36 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 51.
- Readings about others doubted: 0.60 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 27.21 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.08 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 223 of 351 (63.5%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 1761 kill choices (51 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 124 of 1710 (7.3%), and to spare its Demon frame in 345 of 1710 (20.2%).
- Evil reworking a made-up reading: 53 of 3074 (1.7%) of the checked readings (3125 made up, 51 never checked). Of the rest: kept 2622, slipped through unnoticed 194, held back 203, told true instead 2. Lies that did little against the frame but were kept to shield a teammate: 10.
- "I lost the thread" in answer to a presented case: 659 of 15312 (4.3%) of fresh hearings ("that doesn't square with what I know": 68, apart).
- Spare the Delusional (smarter evil 3.1): evil took 110 kill candidates to be Delusional, 54 of 110 (49.1%) of them rightly; it saw through 54 of 334 (16.2%) of the real Delusional's candidacies. The spare changed the pick 16 times; 12 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 12 claimants poisoned (8 after a wrong poisoned reading, 4 after only true clears), declined 15, broke off 0. Kept poisoned 13 nights; of the 13 readings shared from them, 13 of 13 (100.0%) misled. Killed all the same while kept: 4.
- A failed kill's penalty lifted once its protector was gone: 15 candidacies; the Demon went back for them 8 times.
- Reading an unclaimed walker (smarter evil 3.5): 61 kill candidacies carried the walker bonus. Really a walking gift: 45 of 61 (73.8%); the Unrequited: 6; anything else: 10. The bonus changed the pick 21 times; 28 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 45 opportunities in 500 games (0.09 a game, 0.03 per evil soul); evil took 24 of 45 (53.3%). Told by gossip 17 times, at the meeting 21. Listeners noticed the swap 0 times (and an honest relay clashed 0 times).
- Contesting a relayed dead reading (Michael, Dec 21) in 500 games: no answers. Evil had 0 chances to answer a true relay and took 0.
- Backing the Demon's walking claim (Michael, Dec 22) in 500 games: the Demon told the town a walking story in 70; a Minion had 26 nights it could back one and backed 6, telling the town of 4. Good souls caught it lying 0 times. In games with a backing the Demon was hanged in 2 and the backer in 2.
- A faked quiet night (Michael, Dec 22) in 500 games: evil held a Warden or Veteran bluff in 75, had 49 nights it could fake, and faked 20 (Warden 16, Veteran 4; 12 the Demon's own bluff). The bluffer claimed the gift in 20, was hanged within two days in 9, and evil won 6. The good's mean suspicion of the bluffer went 0.16 -> 0.33 from the fake to the end, and their trust 0.50 -> 0.20.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.200, good 0.119, evil/good 1.68× (target about 1.5×, #1106). Of all accusations: evil 1109 of 2841 (39.0%), good 1277 of 4510 (28.3%). Evil borrowed the town's reason: 951; held its tongue: 1206.
- The Revenant as evil's frame (#1107): dealt in 258 game(s); evil switched to it in 258 of 258 (100.0%); hanged in 120, with its curse ready in 109; evil won 88 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 716 of 18537 (3.9%) of good votes (4042 carried the preference); in 282 of 500 (56.4%) games.

**Case reach by badge** (each listener's first hearing of a presented case)

| Badge | Hearings | Accept / partial / reject | Mean move toward the claim | Moved against | Cards push against | Voted on the target that day | Voted yes | Of those votes, near the line |
|---|---|---|---|---|---|---|---|---|
| strong | 1128 | 862 / 182 / 84 | +0.179 | 1.7% | 15.1% | 1080 | 92.3% | 2.0% |
| damning | 23 | 15 / 6 / 2 | +0.123 | 4.3% | 13.0% | 22 | 86.4% | 0.0% |
| moderate | 1944 | 1211 / 458 / 275 | +0.118 | 1.8% | 8.6% | 1743 | 79.1% | 7.9% |
| weak | 3437 | 544 / 1297 / 1596 | +0.032 | 1.9% | 3.7% | 1986 | 53.0% | 11.1% |
| contradicts | 63 | 5 / 26 / 32 | +0.023 | 11.1% | 4.8% | 56 | 60.7% | 8.9% |
| ungraded | 2426 | 1187 / 178 / 1061 | +0.047 | 11.0% | 0.0% | 2405 | 82.4% | 4.2% |
| none | 1679 | 154 / 536 / 989 | +0.020 | 6.3% | 2.7% | 1444 | 75.1% | 7.8% |

Near-the-line carry is a stand-in (no dry votes): of the listeners who voted on the case's target the same day, how many voted yes and how many sat within 0.05 of the line. It shows who was carried, not a before and after.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 117 | 526 | 4.50 |
| damning | 8 | 33 | 4.12 |
| moderate | 346 | 1403 | 4.05 |
| weak | 682 | 1720 | 2.52 |
| contradicts | 166 | 311 | 1.87 |
| none | 1769 | 3506 | 1.98 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| lamplighter | 345 | 29.6% | 14.7% |
| nightwatch | 303 | 17.8% | – |
| dowser | 277 | 36.1% | 27.5% |
| seer | 240 | 18.8% | 50.0% |
| gravedigger | 109 | 39.4% | – |
| surveyor | 106 | 34.9% | 50.0% |
| archivist | 98 | 0.0% | – |
| clerk | 86 | 2.3% | – |

### 10 NPCs, bot insight 1.0, Storyteller good (n=500)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 59 | 16.9% | – |
| One kill night survived | 203 | 32.0% | 36% |
| Two or more | 87 | 49.4% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 670 | 389 | 58.1% | 65% |
| Mid claim (worth 3) | 1025 | 404 | 39.4% | 41% |
| Low claim (worth 2) | 397 | 120 | 30.2% | – |
| Claim worth nothing now (spent, Martyr, ...) | 2745 | 366 | 13.3% | – |
| The Warden | 124 | 50 | 40.3% | 22% |
| Never claimed | 2939 | 226 | 7.7% | 8% |

- Strong good claimants hanged: 44 of 619 (7.1%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.61 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 119, Minion 102, both 0, neither 86 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 361 (0.17 a day across the town; reference about 0.4). Good askers naming evil: 279 of 309 (90.3%) (reference 81%).
- Lookouts kept by the player (bot cells only): 1286; saw someone 887; saw the Demon 472.
- Vouches for a claim: 0.39 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.31 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 44.
- Readings about others doubted: 0.64 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 25.85 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.06 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 223 of 351 (63.5%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 1696 kill choices (44 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 148 of 1652 (9.0%), and to spare its Demon frame in 349 of 1652 (21.1%).
- Evil reworking a made-up reading: 41 of 2956 (1.4%) of the checked readings (2999 made up, 43 never checked). Of the rest: kept 2470, slipped through unnoticed 230, held back 210, told true instead 5. Lies that did little against the frame but were kept to shield a teammate: 7.
- "I lost the thread" in answer to a presented case: 635 of 15277 (4.2%) of fresh hearings ("that doesn't square with what I know": 129, apart).
- Spare the Delusional (smarter evil 3.1): evil took 44 kill candidates to be Delusional, 40 of 44 (90.9%) of them rightly; it saw through 40 of 344 (11.6%) of the real Delusional's candidacies. The spare changed the pick 6 times; 7 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 13 claimants poisoned (9 after a wrong poisoned reading, 4 after only true clears), declined 10, broke off 1. Kept poisoned 8 nights; of the 6 readings shared from them, 3 of 6 (50.0%) misled. Killed all the same while kept: 5.
- A failed kill's penalty lifted once its protector was gone: 8 candidacies; the Demon went back for them 3 times.
- Reading an unclaimed walker (smarter evil 3.5): 63 kill candidacies carried the walker bonus. Really a walking gift: 50 of 63 (79.4%); the Unrequited: 7; anything else: 6. The bonus changed the pick 22 times; 28 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 41 opportunities in 500 games (0.08 a game, 0.03 per evil soul); evil took 20 of 41 (48.8%). Told by gossip 11 times, at the meeting 18. Listeners noticed the swap 0 times (and an honest relay clashed 0 times).
- Contesting a relayed dead reading (Michael, Dec 21) in 500 games: no answers. Evil had 0 chances to answer a true relay and took 0.
- Backing the Demon's walking claim (Michael, Dec 22) in 500 games: the Demon told the town a walking story in 65; a Minion had 23 nights it could back one and backed 5, telling the town of 2. Good souls caught it lying 0 times. In games with a backing the Demon was hanged in 2 and the backer in 2.
- A faked quiet night (Michael, Dec 22) in 500 games: evil held a Warden or Veteran bluff in 78, had 44 nights it could fake, and faked 19 (Warden 14, Veteran 5; 12 the Demon's own bluff). The bluffer claimed the gift in 19, was hanged within two days in 4, and evil won 10. The good's mean suspicion of the bluffer went 0.18 -> 0.22 from the fake to the end, and their trust 0.55 -> 0.19.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.197, good 0.115, evil/good 1.71× (target about 1.5×, #1106). Of all accusations: evil 1057 of 2800 (37.8%), good 1223 of 4548 (26.9%). Evil borrowed the town's reason: 978; held its tongue: 1164.
- The Revenant as evil's frame (#1107): dealt in 258 game(s); evil switched to it in 258 of 258 (100.0%); hanged in 108, with its curse ready in 101; evil won 73 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 719 of 18421 (3.9%) of good votes (4111 carried the preference); in 283 of 500 (56.6%) games.

**Case reach by badge** (each listener's first hearing of a presented case)

| Badge | Hearings | Accept / partial / reject | Mean move toward the claim | Moved against | Cards push against | Voted on the target that day | Voted yes | Of those votes, near the line |
|---|---|---|---|---|---|---|---|---|
| strong | 1137 | 948 / 142 / 47 | +0.202 | 1.0% | 22.7% | 1107 | 92.3% | 3.1% |
| damning | 33 | 16 / 8 / 9 | +0.111 | 15.2% | 33.3% | 33 | 93.9% | 9.1% |
| moderate | 1765 | 1000 / 477 / 288 | +0.110 | 2.5% | 11.4% | 1589 | 76.7% | 8.7% |
| weak | 3631 | 491 / 1645 / 1495 | +0.032 | 2.1% | 4.4% | 2100 | 58.7% | 9.9% |
| contradicts | 53 | 1 / 9 / 43 | -0.002 | 20.8% | 1.9% | 46 | 63.0% | 6.5% |
| ungraded | 2517 | 1177 / 197 / 1143 | +0.039 | 9.6% | 0.0% | 2487 | 83.2% | 4.7% |
| none | 1682 | 135 / 549 / 998 | +0.019 | 5.6% | 2.8% | 1425 | 77.1% | 6.6% |

Near-the-line carry is a stand-in (no dry votes): of the listeners who voted on the case's target the same day, how many voted yes and how many sat within 0.05 of the line. It shows who was carried, not a before and after.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 117 | 624 | 5.33 |
| damning | 12 | 56 | 4.67 |
| moderate | 307 | 1253 | 4.08 |
| weak | 727 | 1921 | 2.64 |
| contradicts | 158 | 286 | 1.81 |
| none | 1646 | 3241 | 1.97 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| lamplighter | 305 | 28.9% | 13.8% |
| nightwatch | 280 | 10.7% | – |
| dowser | 260 | 41.2% | 27.6% |
| seer | 242 | 18.2% | 50.0% |
| gravedigger | 121 | 42.1% | – |
| surveyor | 106 | 32.1% | 50.0% |
| archivist | 96 | 0.0% | – |
| clerk | 86 | 2.3% | – |

### 10 NPCs, passive, Storyteller evil (n=500)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 30 | 20.0% | – |
| One kill night survived | 224 | 34.4% | 36% |
| Two or more | 117 | 50.4% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 821 | 484 | 59.0% | 65% |
| Mid claim (worth 3) | 1315 | 554 | 42.1% | 41% |
| Low claim (worth 2) | 512 | 169 | 33.0% | – |
| Claim worth nothing now (spent, Martyr, ...) | 3687 | 622 | 16.9% | – |
| The Warden | 162 | 78 | 48.1% | 22% |
| Never claimed | 3152 | 231 | 7.3% | 8% |

- Strong good claimants hanged: 71 of 648 (11.0%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 1.23 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 213, Minion 233, both 0, neither 171 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.50 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.44 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 62.
- Readings about others doubted: 0.64 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 21.06 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.09 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 223 of 351 (63.5%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 2228 kill choices (38 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 187 of 2190 (8.5%), and to spare its Demon frame in 472 of 2190 (21.6%).
- Evil reworking a made-up reading: 68 of 3864 (1.8%) of the checked readings (3917 made up, 53 never checked). Of the rest: kept 3290, slipped through unnoticed 234, held back 265, told true instead 7. Lies that did little against the frame but were kept to shield a teammate: 16.
- "I lost the thread": no presented cases heard in this cell.
- Spare the Delusional (smarter evil 3.1): evil took 147 kill candidates to be Delusional, 51 of 147 (34.7%) of them rightly; it saw through 51 of 361 (14.1%) of the real Delusional's candidacies. The spare changed the pick 25 times; 20 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 25 claimants poisoned (23 after a wrong poisoned reading, 2 after only true clears), declined 15, broke off 1. Kept poisoned 21 nights; of the 19 readings shared from them, 14 of 19 (73.7%) misled. Killed all the same while kept: 12.
- A failed kill's penalty lifted once its protector was gone: 23 candidacies; the Demon went back for them 10 times.
- Reading an unclaimed walker (smarter evil 3.5): 69 kill candidacies carried the walker bonus. Really a walking gift: 57 of 69 (82.6%); the Unrequited: 4; anything else: 8. The bonus changed the pick 24 times; 31 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 38 opportunities in 500 games (0.08 a game, 0.03 per evil soul); evil took 24 of 38 (63.2%). Told by gossip 14 times, at the meeting 22. Listeners noticed the swap 0 times (and an honest relay clashed 0 times).
- Contesting a relayed dead reading (Michael, Dec 21) in 500 games: no answers. Evil had 0 chances to answer a true relay and took 0.
- Backing the Demon's walking claim (Michael, Dec 22) in 500 games: the Demon told the town a walking story in 33; a Minion had 26 nights it could back one and backed 1, telling the town of 1. Good souls caught it lying 0 times. In games with a backing the Demon was hanged in 0 and the backer in 1.
- A faked quiet night (Michael, Dec 22) in 500 games: evil held a Warden or Veteran bluff in 75, had 47 nights it could fake, and faked 17 (Warden 16, Veteran 1; 15 the Demon's own bluff). The bluffer claimed the gift in 17, was hanged within two days in 0, and evil won 16. The good's mean suspicion of the bluffer went 0.12 -> 0.09 from the fake to the end, and their trust 0.50 -> 0.11.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.182, good 0.111, evil/good 1.64× (target about 1.5×, #1106). Of all accusations: evil 1234 of 3567 (34.6%), good 1268 of 5031 (25.2%). Evil borrowed the town's reason: 1339; held its tongue: 1433.
- The Revenant as evil's frame (#1107): dealt in 258 game(s); evil switched to it in 257 of 258 (99.6%); hanged in 135, with its curse ready in 130; evil won 189 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 504 of 22708 (2.2%) of good votes (3355 carried the preference); in 238 of 500 (47.6%) games.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 256 | 1232 | 4.81 |
| damning | 32 | 135 | 4.22 |
| moderate | 690 | 2554 | 3.70 |
| weak | 1393 | 3504 | 2.52 |
| contradicts | 241 | 503 | 2.09 |
| none | 2927 | 5943 | 2.03 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| lamplighter | 425 | 31.5% | 15.3% |
| nightwatch | 347 | 12.4% | – |
| dowser | 316 | 37.3% | 27.6% |
| seer | 287 | 18.1% | 50.0% |
| gravedigger | 140 | 55.7% | – |
| surveyor | 108 | 33.3% | 50.0% |
| archivist | 94 | 0.0% | – |
| clerk | 87 | 3.4% | – |

### 10 NPCs, passive, Storyteller good (n=500)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 33 | 15.2% | – |
| One kill night survived | 222 | 39.2% | 36% |
| Two or more | 91 | 48.4% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 762 | 455 | 59.7% | 65% |
| Mid claim (worth 3) | 1249 | 522 | 41.8% | 41% |
| Low claim (worth 2) | 493 | 163 | 33.1% | – |
| Claim worth nothing now (spent, Martyr, ...) | 3528 | 577 | 16.4% | – |
| The Warden | 151 | 71 | 47.0% | 22% |
| Never claimed | 3226 | 238 | 7.4% | 8% |

- Strong good claimants hanged: 55 of 636 (8.6%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 1.05 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 174, Minion 219, both 0, neither 132 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.44 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.47 a game.
- Vouches caught (someone saw the subject out): 1, in 2 catches; lies about another rebutted at the meeting: 57.
- Readings about others doubted: 0.66 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 20.18 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.11 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 223 of 351 (63.5%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 2120 kill choices (43 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 189 of 2077 (9.1%), and to spare its Demon frame in 458 of 2077 (22.1%).
- Evil reworking a made-up reading: 56 of 3706 (1.5%) of the checked readings (3755 made up, 49 never checked). Of the rest: kept 3131, slipped through unnoticed 235, held back 278, told true instead 6. Lies that did little against the frame but were kept to shield a teammate: 11.
- "I lost the thread": no presented cases heard in this cell.
- Spare the Delusional (smarter evil 3.1): evil took 46 kill candidates to be Delusional, 37 of 46 (80.4%) of them rightly; it saw through 37 of 375 (9.9%) of the real Delusional's candidacies. The spare changed the pick 4 times; 9 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 18 claimants poisoned (15 after a wrong poisoned reading, 3 after only true clears), declined 17, broke off 1. Kept poisoned 18 nights; of the 16 readings shared from them, 12 of 16 (75.0%) misled. Killed all the same while kept: 8.
- A failed kill's penalty lifted once its protector was gone: 18 candidacies; the Demon went back for them 11 times.
- Reading an unclaimed walker (smarter evil 3.5): 73 kill candidacies carried the walker bonus. Really a walking gift: 54 of 73 (74.0%); the Unrequited: 5; anything else: 14. The bonus changed the pick 18 times; 26 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 42 opportunities in 500 games (0.08 a game, 0.03 per evil soul); evil took 23 of 42 (54.8%). Told by gossip 14 times, at the meeting 19. Listeners noticed the swap 0 times (and an honest relay clashed 0 times).
- Contesting a relayed dead reading (Michael, Dec 21) in 500 games: no answers. Evil had 1 chances to answer a true relay and took 0.
- Backing the Demon's walking claim (Michael, Dec 22) in 500 games: the Demon told the town a walking story in 33; a Minion had 26 nights it could back one and backed 5, telling the town of 2. Good souls caught it lying 0 times. In games with a backing the Demon was hanged in 0 and the backer in 1.
- A faked quiet night (Michael, Dec 22) in 500 games: evil held a Warden or Veteran bluff in 80, had 49 nights it could fake, and faked 24 (Warden 21, Veteran 3; 16 the Demon's own bluff). The bluffer claimed the gift in 24, was hanged within two days in 2, and evil won 23. The good's mean suspicion of the bluffer went 0.13 -> 0.02 from the fake to the end, and their trust 0.53 -> 0.02.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.188, good 0.113, evil/good 1.66× (target about 1.5×, #1106). Of all accusations: evil 1230 of 3468 (35.5%), good 1283 of 4938 (26.0%). Evil borrowed the town's reason: 1289; held its tongue: 1446.
- The Revenant as evil's frame (#1107): dealt in 258 game(s); evil switched to it in 258 of 258 (100.0%); hanged in 135, with its curse ready in 130; evil won 162 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 588 of 22255 (2.6%) of good votes (3434 carried the preference); in 258 of 500 (51.6%) games.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 268 | 1285 | 4.79 |
| damning | 27 | 100 | 3.70 |
| moderate | 683 | 2596 | 3.80 |
| weak | 1459 | 3671 | 2.52 |
| contradicts | 191 | 390 | 2.04 |
| none | 2700 | 5461 | 2.02 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| lamplighter | 399 | 32.3% | 14.9% |
| nightwatch | 349 | 14.6% | – |
| dowser | 303 | 41.3% | 27.7% |
| seer | 286 | 12.2% | 50.0% |
| gravedigger | 129 | 49.6% | – |
| surveyor | 109 | 32.1% | 50.0% |
| archivist | 96 | 0.0% | – |
| clerk | 88 | 2.3% | – |

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 7 NPCs, bot insight 1.0, Storyteller evil (n=500 games, 6404 good votes)

- Yes: 3280 (51.2%). Close: 606 (9.5%). Pivotal: 1578 (24.6%); close and pivotal: 154 (2.4%).
- After a case about the nominee that day: 3377 votes, 2366 (70.1%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 3247 | 763 |
| shared_execution_priority | 503 | 106 |
| town_pressure | 258 | 62 |
| player_votes_yes | 216 | 65 |
| prefers_block | 120 | 82 |
| revenant_curse | 99 | 24 |
| self_nomination | 94 | 8 |
| player_votes_no | 36 | 6 |
| gravedigger_wants_hanging | 31 | 7 |
| ill_omened_cost | 14 | 3 |
| trusts_nominee | 12 | 4 |
| resentment | 8 | 3 |
| distrusts_nominator | 4 | 3 |

### 7 NPCs, bot insight 1.0, Storyteller good (n=500 games, 6116 good votes)

- Yes: 3184 (52.1%). Close: 549 (9.0%). Pivotal: 1340 (21.9%); close and pivotal: 154 (2.5%).
- After a case about the nominee that day: 3381 votes, 2456 (72.6%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 3143 | 630 |
| shared_execution_priority | 459 | 109 |
| town_pressure | 236 | 54 |
| player_votes_yes | 209 | 70 |
| prefers_block | 151 | 80 |
| revenant_curse | 116 | 34 |
| self_nomination | 78 | 4 |
| player_votes_no | 27 | 6 |
| gravedigger_wants_hanging | 23 | 2 |
| ill_omened_cost | 12 | 5 |
| trusts_nominee | 11 | 4 |
| resentment | 6 | 3 |
| distrusts_nominator | 3 | 3 |

### 7 NPCs, passive, Storyteller evil (n=500 games, 7763 good votes)

- Yes: 3379 (43.5%). Close: 999 (12.9%). Pivotal: 2127 (27.4%); close and pivotal: 224 (2.9%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 3376 | 1120 |
| shared_execution_priority | 765 | 151 |
| town_pressure | 441 | 130 |
| self_nomination | 241 | 13 |
| player_votes_no | 202 | 58 |
| revenant_curse | 99 | 13 |
| prefers_block | 64 | 23 |
| gravedigger_wants_hanging | 51 | 3 |
| ill_omened_cost | 20 | 5 |
| trusts_nominee | 9 | 4 |
| resentment | 5 | 0 |

### 7 NPCs, passive, Storyteller good (n=500 games, 7699 good votes)

- Yes: 3418 (44.4%). Close: 889 (11.5%). Pivotal: 2202 (28.6%); close and pivotal: 204 (2.6%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 3416 | 1232 |
| shared_execution_priority | 764 | 155 |
| town_pressure | 416 | 127 |
| player_votes_no | 191 | 64 |
| self_nomination | 186 | 7 |
| revenant_curse | 119 | 23 |
| prefers_block | 77 | 32 |
| gravedigger_wants_hanging | 40 | 2 |
| ill_omened_cost | 16 | 4 |
| trusts_nominee | 10 | 5 |
| resentment | 4 | 0 |
| distrusts_nominator | 1 | 0 |

### 10 NPCs, bot insight 1.0, Storyteller evil (n=500 games, 16657 good votes)

- Yes: 7918 (47.5%). Close: 1297 (7.8%). Pivotal: 2748 (16.5%); close and pivotal: 262 (1.6%).
- After a case about the nominee that day: 7408 votes, 5194 (70.1%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 7454 | 1421 |
| shared_execution_priority | 998 | 216 |
| prefers_block | 716 | 243 |
| town_pressure | 538 | 135 |
| player_votes_yes | 429 | 113 |
| self_nomination | 195 | 6 |
| player_votes_no | 85 | 15 |
| revenant_curse | 85 | 9 |
| gravedigger_wants_hanging | 38 | 6 |
| ill_omened_cost | 30 | 4 |
| trusts_nominee | 26 | 5 |
| distrusts_nominator | 8 | 3 |
| resentment | 6 | 2 |

### 10 NPCs, bot insight 1.0, Storyteller good (n=500 games, 16704 good votes)

- Yes: 7941 (47.5%). Close: 1301 (7.8%). Pivotal: 2662 (15.9%); close and pivotal: 277 (1.7%).
- After a case about the nominee that day: 7405 votes, 5296 (71.5%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 7373 | 1292 |
| shared_execution_priority | 975 | 183 |
| prefers_block | 719 | 263 |
| town_pressure | 570 | 119 |
| player_votes_yes | 456 | 105 |
| self_nomination | 141 | 4 |
| revenant_curse | 132 | 12 |
| player_votes_no | 92 | 23 |
| gravedigger_wants_hanging | 50 | 7 |
| ill_omened_cost | 28 | 8 |
| trusts_nominee | 22 | 5 |
| distrusts_nominator | 14 | 9 |
| resentment | 7 | 3 |

### 10 NPCs, passive, Storyteller evil (n=500 games, 19837 good votes)

- Yes: 8039 (40.5%). Close: 2134 (10.8%). Pivotal: 3485 (17.6%); close and pivotal: 420 (2.1%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 8006 | 1982 |
| shared_execution_priority | 1609 | 256 |
| town_pressure | 890 | 229 |
| player_votes_no | 520 | 126 |
| prefers_block | 504 | 121 |
| self_nomination | 392 | 15 |
| revenant_curse | 146 | 30 |
| gravedigger_wants_hanging | 103 | 9 |
| ill_omened_cost | 49 | 15 |
| trusts_nominee | 29 | 9 |
| resentment | 22 | 6 |
| distrusts_nominator | 1 | 0 |

### 10 NPCs, passive, Storyteller good (n=500 games, 19732 good votes)

- Yes: 8140 (41.3%). Close: 2060 (10.4%). Pivotal: 3350 (17.0%); close and pivotal: 386 (2.0%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 8098 | 1940 |
| shared_execution_priority | 1537 | 246 |
| town_pressure | 936 | 210 |
| prefers_block | 588 | 116 |
| player_votes_no | 491 | 114 |
| self_nomination | 324 | 7 |
| revenant_curse | 125 | 15 |
| gravedigger_wants_hanging | 84 | 11 |
| ill_omened_cost | 39 | 16 |
| trusts_nominee | 19 | 7 |
| resentment | 19 | 4 |
| distrusts_nominator | 4 | 3 |

## The belief model at the vote, and the killer's traces

For each good voter's ballot, the voter's chance that the nominee is evil as the judge weighs it and as the voter acts on it (after the acting squash, the badge lift and the player's words), from the refresh the vote read (tools/sweep_taps.gd). Killer traces: each searched kill scene's place-trace left by the killer, and whether the town could see that the killer fits it (their work, or a haunt the player had learned by the end; a passing walker's trace is left out).

### 7 NPCs, bot insight 1.0, Storyteller evil (n=500 games, 6319 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.034, mean size 0.045. On opposite sides of even odds: 387 (6.1%), the acting value the higher in 23.
- On evil nominees (3911 ballots): judge 0.722, acting 0.682.
- On good nominees (2408 ballots): judge 0.456, acting 0.432.
- Searched killer place-traces: 952. The killer's match visible to the town: 607 (63.8%); only through a haunt no card shows: 345 (36.2%); no match at all: 0 (0.0%).

### 7 NPCs, bot insight 1.0, Storyteller good (n=500 games, 6060 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.035, mean size 0.045. On opposite sides of even odds: 313 (5.2%), the acting value the higher in 22.
- On evil nominees (3987 ballots): judge 0.736, acting 0.695.
- On good nominees (2073 ballots): judge 0.438, acting 0.415.
- Searched killer place-traces: 885. The killer's match visible to the town: 563 (63.6%); only through a haunt no card shows: 322 (36.4%); no match at all: 0 (0.0%).

### 7 NPCs, passive, Storyteller evil (n=500 games, 7674 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.042, mean size 0.054. On opposite sides of even odds: 531 (6.9%), the acting value the higher in 15.
- On evil nominees (4380 ballots): judge 0.709, acting 0.654.
- On good nominees (3294 ballots): judge 0.445, acting 0.420.

### 7 NPCs, passive, Storyteller good (n=500 games, 7608 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.041, mean size 0.052. On opposite sides of even odds: 485 (6.4%), the acting value the higher in 23.
- On evil nominees (4469 ballots): judge 0.724, acting 0.669.
- On good nominees (3139 ballots): judge 0.426, acting 0.405.

### 10 NPCs, bot insight 1.0, Storyteller evil (n=500 games, 16319 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.033, mean size 0.045. On opposite sides of even odds: 962 (5.9%), the acting value the higher in 71.
- On evil nominees (9760 ballots): judge 0.698, acting 0.658.
- On good nominees (6559 ballots): judge 0.441, acting 0.419.
- Searched killer place-traces: 1441. The killer's match visible to the town: 859 (59.6%); only through a haunt no card shows: 582 (40.4%); no match at all: 0 (0.0%).

### 10 NPCs, bot insight 1.0, Storyteller good (n=500 games, 16421 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.033, mean size 0.044. On opposite sides of even odds: 1024 (6.2%), the acting value the higher in 70.
- On evil nominees (10357 ballots): judge 0.698, acting 0.658.
- On good nominees (6064 ballots): judge 0.440, acting 0.420.
- Searched killer place-traces: 1397. The killer's match visible to the town: 840 (60.1%); only through a haunt no card shows: 557 (39.9%); no match at all: 0 (0.0%).

### 10 NPCs, passive, Storyteller evil (n=500 games, 19374 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.038, mean size 0.050. On opposite sides of even odds: 1379 (7.1%), the acting value the higher in 51.
- On evil nominees (10375 ballots): judge 0.670, acting 0.621.
- On good nominees (8999 ballots): judge 0.454, acting 0.429.

### 10 NPCs, passive, Storyteller good (n=500 games, 19280 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.038, mean size 0.050. On opposite sides of even odds: 1341 (7.0%), the acting value the higher in 51.
- On evil nominees (11434 ballots): judge 0.679, acting 0.631.
- On good nominees (7846 ballots): judge 0.438, acting 0.416.

## Where rapport, credibility and NPC trust come from

Every change to the three values, by the event that made it (sim/value_tally.gd). Share of movement is the source's absolute change over the value's total; a source at 40% or more is flagged dominant, under 1% near zero. Bot and passive cells are separate: a passive player does almost nothing, so its rapport and credibility rows show the town's own drift, not "no effect". Credibility moves only at dawn, toward the track record's target; "track record: <kind>" is each kind of claim's exact share of that move, beside the pull toward the middle, the declaration offset and the clamp.

### 7 NPCs, bot insight 1.0, Storyteller evil (n=500 games)

**Rapport (NPCs' trust in the player):** per game, net +0.316, total movement 1.148.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| a civil conversation with the Demonologist | 22.5% | 6.45 | +0.0400 | +0.2581 |  |
| the Demonologist nominated me | 21.3% | 1.63 | -0.1500 | -0.2445 |  |
| the Demonologist voted to hang me | 7.4% | 1.06 | -0.0800 | -0.0851 |  |
| the Demonologist voted to spare me | 6.2% | 1.79 | +0.0399 | +0.0715 |  |
| the Demonologist spared me | 4.5% | 0.35 | +0.1489 | +0.0515 |  |
| time softens past slights | 4.0% | 2.14 | +0.0214 | +0.0457 |  |
| the presented reports support the argument | 3.8% | 2.21 | +0.0200 | +0.0441 |  |
| shared their gift with the Demonologist | 3.3% | 1.28 | +0.0300 | +0.0384 |  |
| the Demonologist spared <someone>, whom I trust | 3.3% | 0.64 | +0.0600 | +0.0383 |  |
| the Demonologist kept their word | 3.3% | 0.76 | +0.0497 | +0.0380 |  |
| the Demonologist's ward stopped the Demon at my door | 2.6% | 0.15 | +0.1989 | +0.0298 |  |
| the Demonologist overruled my nomination | 2.4% | 0.35 | -0.0801 | -0.0277 |  |
| the Demonologist warded their door | 2.3% | 0.53 | +0.0500 | +0.0263 |  |
| the Demonologist offered to watch over me tonight | 2.1% | 0.82 | +0.0300 | +0.0245 |  |
| the Demonologist was proven right about <someone> | 1.4% | 0.14 | +0.1143 | +0.0165 |  |
| the Demonologist agreed with me | 1.3% | 0.75 | +0.0200 | +0.0151 |  |
| the Demonologist disagreed with me | 1.3% | 0.49 | -0.0300 | -0.0148 |  |
| pressed with # questions today | 1.3% | 0.38 | -0.0386 | -0.0148 |  |
| the Demonologist offered to keep watch for me tonight | 0.9% | 0.35 | +0.0300 | +0.0106 | near zero |
| grief: the Demonologist voted to hang <someone> | 0.6% | 0.07 | -0.1056 | -0.0072 | near zero |
| grief: the Demonologist nominated <someone> | 0.6% | 0.04 | -0.1773 | -0.0067 | near zero |
| the Demonologist padded a case with thin circumstantial smears | 0.5% | 0.68 | -0.0082 | -0.0056 | near zero |
| apology: the Demonologist voted to hang me | 0.5% | 0.13 | +0.0400 | +0.0054 | near zero |
| apology: the Demonologist nominated me | 0.4% | 0.14 | +0.0375 | +0.0051 | near zero |
| apology: the Demonologist disagreed with me | 0.4% | 0.29 | +0.0149 | +0.0043 | near zero |
| apology: pressed with # questions today | 0.2% | 0.13 | +0.0212 | +0.0028 | near zero |
| the Demonologist broke my confidence at the meeting | 0.2% | 0.02 | -0.1742 | -0.0028 | near zero |
| the Demonologist broke their word | 0.2% | 0.02 | -0.0800 | -0.0019 | near zero |
| pressed again before the town about night #, when they were home | 0.2% | 0.04 | -0.0488 | -0.0018 | near zero |
| the Demonologist kept my secret today | 0.1% | 0.05 | +0.0330 | +0.0016 | near zero |
| apology: the Demonologist overruled my nomination | 0.1% | 0.03 | +0.0400 | +0.0013 | near zero |
| apology: grief: the Demonologist voted to hang <someone> | 0.1% | 0.02 | +0.0418 | +0.0009 | near zero |
| apology: grief: the Demonologist nominated <someone> | 0.1% | 0.02 | +0.0500 | +0.0008 | near zero |
| the Demonologist took stock of <someone> as I do | 0.1% | 0.03 | +0.0200 | +0.0006 | near zero |
| the Demonologist pressed me with evidence | 0.1% | 0.01 | -0.0520 | -0.0006 | near zero |
| the presented reports argue against the claim | 0.0% | 0.03 | -0.0200 | -0.0006 | near zero |
| the Demonologist took stock of <someone> otherwise | 0.0% | 0.02 | -0.0300 | -0.0005 | near zero |
| apology: the Demonologist broke their word | 0.0% | 0.01 | +0.0400 | +0.0005 | near zero |
| the Demonologist spared <someone>, whom I suspect | 0.0% | 0.00 | -0.1000 | -0.0004 | near zero |
| the Demonologist backed hanging <someone>, an innocent friend | 0.0% | 0.01 | -0.0600 | -0.0004 | near zero |
| the Demonologist pressed me before the town without cause | 0.0% | 0.01 | -0.0300 | -0.0004 | near zero |
| apology: the Demonologist pressed me with evidence | 0.0% | 0.01 | +0.0245 | +0.0003 | near zero |
| apology: the Demonologist broke my confidence at the meeting | 0.0% | 0.00 | +0.0470 | +0.0002 | near zero |
| apology: the Demonologist spared <someone>, whom I suspect | 0.0% | 0.00 | +0.0500 | +0.0001 | near zero |

**Credibility (the player's track record):** per game, net +0.095, total movement 0.277.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| track record: presented case | 28.2% | 3.07 | -0.0008 | -0.0023 |  |
| track record: voted to hang | 21.9% | 2.92 | +0.0112 | +0.0326 |  |
| track record: nomination | 19.6% | 1.87 | +0.0229 | +0.0429 |  |
| pull toward the middle | 13.3% | 2.66 | -0.0055 | -0.0146 |  |
| track record: scorched sigil | 7.3% | 0.40 | +0.0509 | +0.0201 |  |
| track record: direct claim (accuse or defend) | 6.6% | 0.77 | +0.0168 | +0.0129 |  |
| track record: bare nomination | 2.1% | 0.26 | +0.0086 | +0.0023 |  |
| track record: answered a question | 0.8% | 0.17 | +0.0047 | +0.0008 | near zero |
| track record: said in conversation | 0.3% | 0.05 | +0.0035 | +0.0002 | near zero |

**NPCs' trust in each other:** per game, net -1.656, total movement 4.181.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| voted to hang me | 20.4% | 8.80 | -0.0972 | -0.8550 |  |
| accused me | 16.9% | 7.18 | -0.0983 | -0.7060 |  |
| nominated me | 16.0% | 3.03 | -0.2204 | -0.6677 |  |
| agreement | 11.2% | 23.43 | +0.0200 | +0.4685 |  |
| accused me (sighting) | 8.6% | 1.01 | -0.3572 | -0.3601 |  |
| voted to spare me | 6.3% | 8.78 | +0.0300 | +0.2634 |  |
| reading confirmed (known) | 4.6% | 1.30 | +0.1491 | +0.1936 |  |
| accused me (reading) | 3.3% | 0.43 | -0.3132 | -0.1359 |  |
| private share (gossip bond) | 3.0% | 6.24 | +0.0189 | +0.1179 |  |
| hid an unrequited love | 2.5% | 0.42 | -0.2509 | -0.1044 |  |
| reading confirmed (moderate) | 2.3% | 1.19 | +0.0795 | +0.0943 |  |
| reading confirmed (small) | 1.7% | 1.73 | +0.0400 | +0.0693 |  |
| reading about others clashed with mine | 1.5% | 0.23 | -0.2674 | -0.0620 |  |
| confided in (listener) | 0.7% | 0.38 | +0.0798 | +0.0307 | near zero |
| confided in (teller) | 0.4% | 0.38 | +0.0400 | +0.0152 | near zero |
| caught lying about another | 0.3% | 0.04 | -0.3429 | -0.0144 | near zero |
| grief: nominated a friend | 0.2% | 0.08 | -0.1010 | -0.0079 | near zero |
| warden save (warden) | 0.1% | 0.04 | +0.1000 | +0.0040 | near zero |
| warden save (saved) | 0.1% | 0.03 | +0.0908 | +0.0024 | near zero |
| warden save (withdrawn) | 0.0% | 0.01 | -0.1000 | -0.0012 | near zero |
| warden save (doubted) | 0.0% | 0.01 | -0.0500 | -0.0004 | near zero |

### 7 NPCs, bot insight 1.0, Storyteller good (n=500 games)

**Rapport (NPCs' trust in the player):** per game, net +0.311, total movement 1.111.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| a civil conversation with the Demonologist | 22.1% | 6.15 | +0.0400 | +0.2461 |  |
| the Demonologist nominated me | 21.2% | 1.57 | -0.1500 | -0.2352 |  |
| the Demonologist voted to hang me | 7.0% | 0.98 | -0.0800 | -0.0781 |  |
| the Demonologist voted to spare me | 5.5% | 1.53 | +0.0400 | +0.0613 |  |
| the Demonologist spared me | 5.0% | 0.37 | +0.1497 | +0.0560 |  |
| the presented reports support the argument | 4.3% | 2.40 | +0.0200 | +0.0479 |  |
| the Demonologist spared <someone>, whom I trust | 3.9% | 0.72 | +0.0599 | +0.0434 |  |
| time softens past slights | 3.6% | 1.76 | +0.0227 | +0.0399 |  |
| shared their gift with the Demonologist | 3.5% | 1.31 | +0.0300 | +0.0392 |  |
| the Demonologist kept their word | 3.3% | 0.76 | +0.0488 | +0.0369 |  |
| the Demonologist overruled my nomination | 2.7% | 0.37 | -0.0803 | -0.0300 |  |
| the Demonologist's ward stopped the Demon at my door | 2.3% | 0.13 | +0.1968 | +0.0260 |  |
| the Demonologist warded their door | 2.3% | 0.50 | +0.0500 | +0.0252 |  |
| the Demonologist offered to watch over me tonight | 2.1% | 0.79 | +0.0300 | +0.0236 |  |
| the Demonologist was proven right about <someone> | 1.8% | 0.18 | +0.1132 | +0.0199 |  |
| the Demonologist agreed with me | 1.3% | 0.74 | +0.0200 | +0.0148 |  |
| pressed with # questions today | 1.3% | 0.38 | -0.0382 | -0.0145 |  |
| the Demonologist disagreed with me | 1.2% | 0.43 | -0.0300 | -0.0130 |  |
| the Demonologist offered to keep watch for me tonight | 0.9% | 0.34 | +0.0300 | +0.0101 | near zero |
| grief: the Demonologist nominated <someone> | 0.8% | 0.05 | -0.1722 | -0.0093 | near zero |
| grief: the Demonologist voted to hang <someone> | 0.7% | 0.07 | -0.1095 | -0.0079 | near zero |
| apology: the Demonologist voted to hang me | 0.5% | 0.13 | +0.0400 | +0.0052 | near zero |
| the Demonologist padded a case with thin circumstantial smears | 0.4% | 0.54 | -0.0080 | -0.0043 | near zero |
| apology: the Demonologist disagreed with me | 0.3% | 0.25 | +0.0150 | +0.0037 | near zero |
| apology: the Demonologist nominated me | 0.3% | 0.09 | +0.0375 | +0.0035 | near zero |
| the Demonologist broke my confidence at the meeting | 0.3% | 0.02 | -0.1760 | -0.0028 | near zero |
| apology: pressed with # questions today | 0.2% | 0.10 | +0.0212 | +0.0022 | near zero |
| apology: the Demonologist overruled my nomination | 0.2% | 0.05 | +0.0400 | +0.0018 | near zero |
| the Demonologist kept my secret today | 0.1% | 0.03 | +0.0398 | +0.0014 | near zero |
| the Demonologist took stock of <someone> as I do | 0.1% | 0.06 | +0.0200 | +0.0011 | near zero |
| the Demonologist broke their word | 0.1% | 0.01 | -0.0800 | -0.0011 | near zero |
| the Demonologist backed hanging <someone>, an innocent friend | 0.1% | 0.02 | -0.0600 | -0.0011 | near zero |
| apology: grief: the Demonologist voted to hang <someone> | 0.1% | 0.02 | +0.0435 | +0.0010 | near zero |
| the Demonologist took stock of <someone> otherwise | 0.1% | 0.02 | -0.0300 | -0.0007 | near zero |
| apology: grief: the Demonologist nominated <someone> | 0.1% | 0.01 | +0.0503 | +0.0006 | near zero |
| the presented reports argue against the claim | 0.1% | 0.03 | -0.0200 | -0.0006 | near zero |
| the Demonologist spared <someone>, whom I suspect | 0.1% | 0.01 | -0.1000 | -0.0006 | near zero |
| pressed again before the town about night #, when they were home | 0.0% | 0.01 | -0.0393 | -0.0004 | near zero |
| apology: the Demonologist broke their word | 0.0% | 0.01 | +0.0400 | +0.0003 | near zero |
| the Demonologist pressed me with evidence | 0.0% | 0.00 | -0.0675 | -0.0003 | near zero |
| the Demonologist pressed me before the town without cause | 0.0% | 0.01 | -0.0300 | -0.0002 | near zero |
| apology: the Demonologist broke my confidence at the meeting | 0.0% | 0.00 | +0.0500 | +0.0001 | near zero |
| apology: the Demonologist pressed me with evidence | 0.0% | 0.00 | +0.0219 | +0.0001 | near zero |
| apology: the Demonologist backed hanging <someone>, an innocent friend | 0.0% | 0.00 | +0.0300 | +0.0001 | near zero |

**Credibility (the player's track record):** per game, net +0.123, total movement 0.242.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| track record: presented case | 25.2% | 2.74 | +0.0107 | +0.0293 |  |
| track record: nomination | 22.1% | 1.76 | +0.0227 | +0.0399 |  |
| track record: voted to hang | 19.9% | 2.43 | +0.0146 | +0.0354 |  |
| pull toward the middle | 12.6% | 2.20 | -0.0099 | -0.0218 |  |
| track record: scorched sigil | 8.5% | 0.40 | +0.0512 | +0.0206 |  |
| track record: direct claim (accuse or defend) | 8.4% | 0.80 | +0.0194 | +0.0156 |  |
| track record: bare nomination | 2.0% | 0.19 | +0.0172 | +0.0032 |  |
| track record: answered a question | 0.9% | 0.15 | +0.0012 | +0.0002 | near zero |
| track record: said in conversation | 0.3% | 0.06 | +0.0097 | +0.0006 | near zero |

**NPCs' trust in each other:** per game, net -1.529, total movement 3.999.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| voted to hang me | 20.1% | 8.31 | -0.0968 | -0.8048 |  |
| accused me | 17.3% | 7.02 | -0.0984 | -0.6905 |  |
| nominated me | 15.2% | 2.72 | -0.2229 | -0.6060 |  |
| agreement | 11.6% | 23.13 | +0.0200 | +0.4623 |  |
| accused me (sighting) | 8.5% | 0.94 | -0.3620 | -0.3410 |  |
| voted to spare me | 6.1% | 8.15 | +0.0300 | +0.2444 |  |
| reading confirmed (known) | 4.7% | 1.29 | +0.1469 | +0.1889 |  |
| accused me (reading) | 3.7% | 0.46 | -0.3173 | -0.1472 |  |
| private share (gossip bond) | 3.0% | 6.06 | +0.0188 | +0.1141 |  |
| reading confirmed (moderate) | 2.4% | 1.21 | +0.0791 | +0.0960 |  |
| reading confirmed (small) | 1.8% | 1.83 | +0.0400 | +0.0730 |  |
| hid an unrequited love | 1.8% | 0.28 | -0.2572 | -0.0720 |  |
| reading about others clashed with mine | 1.8% | 0.23 | -0.3075 | -0.0713 |  |
| confided in (listener) | 0.8% | 0.38 | +0.0795 | +0.0304 | near zero |
| caught lying about another | 0.5% | 0.04 | -0.4351 | -0.0183 | near zero |
| confided in (teller) | 0.4% | 0.38 | +0.0399 | +0.0153 | near zero |
| grief: nominated a friend | 0.2% | 0.08 | -0.1067 | -0.0083 | near zero |
| warden save (warden) | 0.1% | 0.04 | +0.1000 | +0.0042 | near zero |
| warden save (saved) | 0.1% | 0.03 | +0.0919 | +0.0029 | near zero |
| warden save (withdrawn) | 0.0% | 0.00 | -0.1000 | -0.0004 | near zero |
| warden save (doubted) | 0.0% | 0.01 | -0.0500 | -0.0003 | near zero |

### 7 NPCs, passive, Storyteller evil (n=500 games)

**Rapport (NPCs' trust in the player):** per game, net +0.261, total movement 0.261.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| the Demonologist voted to spare me | 100.0% | 6.53 | +0.0400 | +0.2610 | dominant |

**Credibility (the player's track record):** no changes recorded.

**NPCs' trust in each other:** per game, net -2.273, total movement 5.144.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| nominated me | 24.8% | 5.85 | -0.2178 | -1.2735 |  |
| voted to hang me | 17.6% | 9.50 | -0.0954 | -0.9061 |  |
| accused me | 17.3% | 9.18 | -0.0971 | -0.8915 |  |
| agreement | 9.1% | 23.45 | +0.0200 | +0.4687 |  |
| voted to spare me | 7.5% | 12.87 | +0.0300 | +0.3860 |  |
| accused me (sighting) | 6.3% | 0.97 | -0.3346 | -0.3259 |  |
| reading confirmed (known) | 3.9% | 1.33 | +0.1490 | +0.1985 |  |
| accused me (reading) | 3.1% | 0.49 | -0.3239 | -0.1593 |  |
| private share (gossip bond) | 2.8% | 7.16 | +0.0186 | +0.1329 |  |
| reading confirmed (moderate) | 2.0% | 1.31 | +0.0794 | +0.1039 |  |
| reading confirmed (small) | 1.5% | 1.95 | +0.0400 | +0.0781 |  |
| hid an unrequited love | 1.3% | 0.28 | -0.2492 | -0.0693 |  |
| reading about others clashed with mine | 1.2% | 0.22 | -0.2821 | -0.0632 |  |
| confided in (listener) | 0.7% | 0.44 | +0.0790 | +0.0349 | near zero |
| confided in (teller) | 0.3% | 0.44 | +0.0400 | +0.0176 | near zero |
| grief: nominated a friend | 0.2% | 0.09 | -0.1053 | -0.0093 | near zero |
| warden save (warden) | 0.1% | 0.06 | +0.0982 | +0.0055 | near zero |
| caught lying about another | 0.1% | 0.02 | -0.2750 | -0.0055 | near zero |
| warden save (saved) | 0.1% | 0.04 | +0.0941 | +0.0041 | near zero |

### 7 NPCs, passive, Storyteller good (n=500 games)

**Rapport (NPCs' trust in the player):** per game, net +0.247, total movement 0.247.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| the Demonologist voted to spare me | 100.0% | 6.18 | +0.0400 | +0.2471 | dominant |

**Credibility (the player's track record):** no changes recorded.

**NPCs' trust in each other:** per game, net -2.219, total movement 5.050.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| nominated me | 24.2% | 5.59 | -0.2182 | -1.2200 |  |
| voted to hang me | 17.7% | 9.41 | -0.0952 | -0.8959 |  |
| accused me | 16.8% | 8.74 | -0.0973 | -0.8499 |  |
| agreement | 9.3% | 23.39 | +0.0200 | +0.4675 |  |
| voted to spare me | 7.3% | 12.28 | +0.0300 | +0.3682 |  |
| accused me (sighting) | 6.6% | 0.96 | -0.3495 | -0.3341 |  |
| reading confirmed (known) | 3.9% | 1.34 | +0.1471 | +0.1965 |  |
| accused me (reading) | 3.5% | 0.51 | -0.3475 | -0.1758 |  |
| private share (gossip bond) | 2.7% | 6.89 | +0.0186 | +0.1279 |  |
| reading confirmed (moderate) | 2.2% | 1.38 | +0.0793 | +0.1093 |  |
| reading confirmed (small) | 1.6% | 2.03 | +0.0400 | +0.0811 |  |
| reading about others clashed with mine | 1.4% | 0.23 | -0.3104 | -0.0726 |  |
| hid an unrequited love | 1.2% | 0.21 | -0.2942 | -0.0606 |  |
| confided in (listener) | 0.7% | 0.42 | +0.0792 | +0.0336 | near zero |
| confided in (teller) | 0.3% | 0.42 | +0.0398 | +0.0168 | near zero |
| caught lying about another | 0.2% | 0.03 | -0.3999 | -0.0120 | near zero |
| grief: nominated a friend | 0.2% | 0.08 | -0.1126 | -0.0088 | near zero |
| warden save (warden) | 0.1% | 0.06 | +0.0975 | +0.0055 | near zero |
| warden save (saved) | 0.1% | 0.04 | +0.0932 | +0.0041 | near zero |

### 10 NPCs, bot insight 1.0, Storyteller evil (n=500 games)

**Rapport (NPCs' trust in the player):** per game, net +0.510, total movement 1.939.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| the Demonologist nominated me | 20.7% | 2.68 | -0.1500 | -0.4020 |  |
| a civil conversation with the Demonologist | 17.5% | 8.51 | +0.0400 | +0.3400 |  |
| the Demonologist voted to hang me | 8.0% | 1.94 | -0.0800 | -0.1552 |  |
| the Demonologist voted to spare me | 7.5% | 3.64 | +0.0399 | +0.1449 |  |
| the Demonologist spared <someone>, whom I trust | 5.3% | 1.70 | +0.0600 | +0.1022 |  |
| time softens past slights | 5.2% | 4.70 | +0.0216 | +0.1017 |  |
| the Demonologist spared me | 4.5% | 0.59 | +0.1490 | +0.0879 |  |
| the presented reports support the argument | 4.4% | 4.22 | +0.0200 | +0.0844 |  |
| the Demonologist was proven right about <someone> | 4.2% | 0.71 | +0.1132 | +0.0808 |  |
| the Demonologist kept their word | 2.7% | 1.16 | +0.0444 | +0.0514 |  |
| the Demonologist overruled my nomination | 2.5% | 0.59 | -0.0808 | -0.0477 |  |
| shared their gift with the Demonologist | 2.3% | 1.51 | +0.0300 | +0.0452 |  |
| the Demonologist warded their door | 1.9% | 0.76 | +0.0500 | +0.0378 |  |
| the Demonologist agreed with me | 1.4% | 1.34 | +0.0200 | +0.0267 |  |
| the Demonologist's ward stopped the Demon at my door | 1.3% | 0.13 | +0.1994 | +0.0251 |  |
| the Demonologist offered to watch over me tonight | 1.2% | 0.78 | +0.0300 | +0.0233 |  |
| pressed with # questions today | 1.1% | 0.53 | -0.0397 | -0.0212 |  |
| the Demonologist offered to keep watch for me tonight | 1.1% | 0.70 | +0.0300 | +0.0211 |  |
| the Demonologist disagreed with me | 1.1% | 0.69 | -0.0300 | -0.0208 |  |
| the Demonologist took stock of <someone> as I do | 0.8% | 0.76 | +0.0200 | +0.0151 | near zero |
| grief: the Demonologist nominated <someone> | 0.7% | 0.09 | -0.1605 | -0.0141 | near zero |
| grief: the Demonologist voted to hang <someone> | 0.7% | 0.12 | -0.1132 | -0.0134 | near zero |
| the Demonologist took stock of <someone> otherwise | 0.7% | 0.43 | -0.0300 | -0.0130 | near zero |
| apology: the Demonologist voted to hang me | 0.6% | 0.29 | +0.0394 | +0.0113 | near zero |
| the Demonologist padded a case with thin circumstantial smears | 0.4% | 1.20 | -0.0072 | -0.0087 | near zero |
| apology: the Demonologist nominated me | 0.4% | 0.20 | +0.0375 | +0.0077 | near zero |
| apology: the Demonologist disagreed with me | 0.3% | 0.43 | +0.0150 | +0.0065 | near zero |
| the Demonologist backed hanging <someone>, an innocent friend | 0.2% | 0.07 | -0.0600 | -0.0043 | near zero |
| pressed again before the town about night #, when they were home | 0.2% | 0.09 | -0.0399 | -0.0034 | near zero |
| the Demonologist broke their word | 0.2% | 0.04 | -0.0800 | -0.0034 | near zero |
| the Demonologist broke my confidence at the meeting | 0.2% | 0.02 | -0.1656 | -0.0030 | near zero |
| apology: pressed with # questions today | 0.1% | 0.14 | +0.0199 | +0.0029 | near zero |
| apology: the Demonologist overruled my nomination | 0.1% | 0.07 | +0.0383 | +0.0028 | near zero |
| the Demonologist spared <someone>, whom I suspect | 0.1% | 0.02 | -0.1000 | -0.0022 | near zero |
| the presented reports argue against the claim | 0.1% | 0.08 | -0.0200 | -0.0016 | near zero |
| apology: grief: the Demonologist voted to hang <someone> | 0.1% | 0.03 | +0.0446 | +0.0014 | near zero |
| the Demonologist kept my secret today | 0.1% | 0.02 | +0.0462 | +0.0010 | near zero |
| apology: grief: the Demonologist nominated <someone> | 0.0% | 0.02 | +0.0337 | +0.0008 | near zero |
| apology: the Demonologist backed hanging <someone>, an innocent friend | 0.0% | 0.02 | +0.0300 | +0.0007 | near zero |
| the Demonologist pressed me with evidence | 0.0% | 0.01 | -0.0499 | -0.0006 | near zero |
| apology: the Demonologist broke their word | 0.0% | 0.01 | +0.0400 | +0.0006 | near zero |
| apology: the Demonologist took stock of <someone> otherwise | 0.0% | 0.03 | +0.0150 | +0.0004 | near zero |
| apology: the Demonologist spared <someone>, whom I suspect | 0.0% | 0.01 | +0.0437 | +0.0003 | near zero |
| the Demonologist pressed me before the town without cause | 0.0% | 0.01 | -0.0300 | -0.0003 | near zero |
| apology: the Demonologist pressed me with evidence | 0.0% | 0.01 | +0.0231 | +0.0002 | near zero |
| apology: the Demonologist broke my confidence at the meeting | 0.0% | 0.00 | +0.0540 | +0.0001 | near zero |
| apology: the Demonologist pressed me before the town without cause | 0.0% | 0.00 | +0.0150 | +0.0000 | near zero |

**Credibility (the player's track record):** per game, net +0.222, total movement 0.806.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| track record: nomination | 22.5% | 6.56 | +0.0204 | +0.1337 |  |
| track record: presented case | 21.0% | 7.36 | -0.0031 | -0.0231 |  |
| pull toward the middle | 19.2% | 9.28 | -0.0082 | -0.0759 |  |
| track record: voted to hang | 18.7% | 8.83 | +0.0095 | +0.0839 |  |
| track record: direct claim (accuse or defend) | 7.1% | 2.81 | +0.0113 | +0.0318 |  |
| track record: scorched sigil | 4.7% | 0.85 | +0.0447 | +0.0380 |  |
| track record: bare nomination | 4.7% | 1.74 | +0.0144 | +0.0250 |  |
| track record: took stock at the meeting | 1.0% | 0.51 | +0.0105 | +0.0054 | near zero |
| track record: answered a question | 0.8% | 0.51 | +0.0030 | +0.0015 | near zero |
| track record: said in conversation | 0.3% | 0.17 | +0.0101 | +0.0017 | near zero |

**NPCs' trust in each other:** per game, net -2.139, total movement 10.078.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| voted to hang me | 21.1% | 21.84 | -0.0973 | -2.1254 |  |
| agreement | 17.7% | 89.16 | +0.0200 | +1.7825 |  |
| nominated me | 13.0% | 5.84 | -0.2239 | -1.3086 |  |
| accused me | 12.8% | 13.19 | -0.0978 | -1.2908 |  |
| voted to spare me | 7.7% | 25.81 | +0.0300 | +0.7733 |  |
| accused me (sighting) | 6.0% | 1.83 | -0.3313 | -0.6069 |  |
| reading confirmed (moderate) | 4.7% | 5.99 | +0.0794 | +0.4754 |  |
| private share (gossip bond) | 3.4% | 17.32 | +0.0184 | +0.3187 |  |
| reading confirmed (known) | 3.3% | 2.24 | +0.1475 | +0.3309 |  |
| accused me (reading) | 2.8% | 0.90 | -0.3155 | -0.2834 |  |
| hid an unrequited love | 1.9% | 0.68 | -0.2851 | -0.1927 |  |
| reading about others clashed with mine | 1.9% | 0.59 | -0.3172 | -0.1884 |  |
| reading confirmed (small) | 1.8% | 4.55 | +0.0400 | +0.1818 |  |
| caught lying about another | 0.8% | 0.18 | -0.4325 | -0.0787 | near zero |
| confided in (listener) | 0.5% | 0.65 | +0.0796 | +0.0514 | near zero |
| confided in (teller) | 0.3% | 0.65 | +0.0400 | +0.0258 | near zero |
| grief: nominated a friend | 0.2% | 0.16 | -0.1112 | -0.0173 | near zero |
| warden save (warden) | 0.1% | 0.10 | +0.0944 | +0.0094 | near zero |
| warden save (saved) | 0.1% | 0.08 | +0.0807 | +0.0065 | near zero |
| warden save (withdrawn) | 0.0% | 0.02 | -0.1000 | -0.0020 | near zero |
| warden save (doubted) | 0.0% | 0.02 | -0.0439 | -0.0010 | near zero |

### 10 NPCs, bot insight 1.0, Storyteller good (n=500 games)

**Rapport (NPCs' trust in the player):** per game, net +0.499, total movement 1.917.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| the Demonologist nominated me | 20.8% | 2.65 | -0.1500 | -0.3980 |  |
| a civil conversation with the Demonologist | 17.4% | 8.33 | +0.0400 | +0.3332 |  |
| the Demonologist voted to hang me | 8.3% | 2.00 | -0.0800 | -0.1600 |  |
| the Demonologist voted to spare me | 7.0% | 3.33 | +0.0400 | +0.1333 |  |
| time softens past slights | 5.5% | 4.56 | +0.0230 | +0.1048 |  |
| the Demonologist spared <someone>, whom I trust | 5.4% | 1.73 | +0.0600 | +0.1037 |  |
| the Demonologist was proven right about <someone> | 4.6% | 0.78 | +0.1142 | +0.0891 |  |
| the Demonologist spared me | 4.5% | 0.58 | +0.1496 | +0.0868 |  |
| the presented reports support the argument | 4.4% | 4.22 | +0.0200 | +0.0842 |  |
| the Demonologist kept their word | 2.6% | 1.13 | +0.0434 | +0.0493 |  |
| the Demonologist overruled my nomination | 2.5% | 0.58 | -0.0808 | -0.0470 |  |
| shared their gift with the Demonologist | 2.3% | 1.44 | +0.0300 | +0.0433 |  |
| the Demonologist warded their door | 1.8% | 0.71 | +0.0499 | +0.0352 |  |
| the Demonologist agreed with me | 1.3% | 1.24 | +0.0200 | +0.0247 |  |
| the Demonologist offered to watch over me tonight | 1.2% | 0.76 | +0.0300 | +0.0229 |  |
| the Demonologist's ward stopped the Demon at my door | 1.2% | 0.11 | +0.2000 | +0.0228 |  |
| the Demonologist disagreed with me | 1.1% | 0.71 | -0.0300 | -0.0214 |  |
| the Demonologist offered to keep watch for me tonight | 1.1% | 0.71 | +0.0300 | +0.0212 |  |
| grief: the Demonologist nominated <someone> | 0.9% | 0.11 | -0.1595 | -0.0182 | near zero |
| pressed with # questions today | 0.9% | 0.45 | -0.0400 | -0.0180 | near zero |
| the Demonologist took stock of <someone> as I do | 0.9% | 0.88 | +0.0199 | +0.0175 | near zero |
| grief: the Demonologist voted to hang <someone> | 0.7% | 0.12 | -0.1095 | -0.0136 | near zero |
| apology: the Demonologist voted to hang me | 0.7% | 0.35 | +0.0385 | +0.0133 | near zero |
| the Demonologist took stock of <someone> otherwise | 0.6% | 0.39 | -0.0300 | -0.0117 | near zero |
| the Demonologist padded a case with thin circumstantial smears | 0.4% | 1.15 | -0.0075 | -0.0086 | near zero |
| apology: the Demonologist disagreed with me | 0.3% | 0.43 | +0.0150 | +0.0064 | near zero |
| apology: the Demonologist nominated me | 0.3% | 0.16 | +0.0375 | +0.0059 | near zero |
| apology: the Demonologist overruled my nomination | 0.2% | 0.08 | +0.0388 | +0.0032 | near zero |
| pressed again before the town about night #, when they were home | 0.1% | 0.06 | -0.0438 | -0.0028 | near zero |
| the Demonologist backed hanging <someone>, an innocent friend | 0.1% | 0.04 | -0.0600 | -0.0026 | near zero |
| apology: pressed with # questions today | 0.1% | 0.11 | +0.0207 | +0.0024 | near zero |
| the Demonologist spared <someone>, whom I suspect | 0.1% | 0.02 | -0.1000 | -0.0022 | near zero |
| the Demonologist broke their word | 0.1% | 0.03 | -0.0800 | -0.0021 | near zero |
| apology: grief: the Demonologist voted to hang <someone> | 0.1% | 0.03 | +0.0444 | +0.0012 | near zero |
| the Demonologist kept my secret today | 0.1% | 0.03 | +0.0358 | +0.0011 | near zero |
| the presented reports argue against the claim | 0.1% | 0.05 | -0.0200 | -0.0010 | near zero |
| the Demonologist broke my confidence at the meeting | 0.0% | 0.01 | -0.1500 | -0.0009 | near zero |
| apology: grief: the Demonologist nominated <someone> | 0.0% | 0.02 | +0.0472 | +0.0008 | near zero |
| the Demonologist pressed me with evidence | 0.0% | 0.01 | -0.0598 | -0.0005 | near zero |
| apology: the Demonologist spared <someone>, whom I suspect | 0.0% | 0.01 | +0.0500 | +0.0004 | near zero |
| apology: the Demonologist broke their word | 0.0% | 0.01 | +0.0400 | +0.0004 | near zero |
| apology: the Demonologist backed hanging <someone>, an innocent friend | 0.0% | 0.01 | +0.0300 | +0.0004 | near zero |
| apology: the Demonologist took stock of <someone> otherwise | 0.0% | 0.02 | +0.0150 | +0.0003 | near zero |
| the Demonologist pressed me before the town without cause | 0.0% | 0.01 | -0.0300 | -0.0003 | near zero |
| apology: the Demonologist pressed me with evidence | 0.0% | 0.01 | +0.0211 | +0.0002 | near zero |
| apology: pressed again before the town about night #, when they were home | 0.0% | 0.00 | +0.0320 | +0.0001 | near zero |

**Credibility (the player's track record):** per game, net +0.277, total movement 0.763.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| track record: nomination | 23.6% | 6.39 | +0.0231 | +0.1473 |  |
| track record: voted to hang | 21.2% | 9.25 | +0.0108 | +0.0997 |  |
| pull toward the middle | 20.1% | 9.04 | -0.0122 | -0.1102 |  |
| track record: presented case | 15.8% | 6.05 | +0.0055 | +0.0331 |  |
| track record: direct claim (accuse or defend) | 7.8% | 2.79 | +0.0153 | +0.0427 |  |
| track record: scorched sigil | 5.2% | 0.93 | +0.0427 | +0.0396 |  |
| track record: bare nomination | 3.5% | 1.24 | +0.0089 | +0.0110 |  |
| track record: took stock at the meeting | 1.1% | 0.49 | +0.0135 | +0.0065 |  |
| track record: said in conversation | 0.9% | 0.34 | +0.0147 | +0.0051 | near zero |
| track record: answered a question | 0.8% | 0.49 | +0.0048 | +0.0023 | near zero |

**NPCs' trust in each other:** per game, net -2.053, total movement 9.950.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| voted to hang me | 21.1% | 21.54 | -0.0974 | -2.0981 |  |
| agreement | 18.0% | 89.69 | +0.0200 | +1.7929 |  |
| accused me | 12.9% | 13.15 | -0.0975 | -1.2818 |  |
| nominated me | 12.6% | 5.60 | -0.2242 | -1.2556 |  |
| voted to spare me | 7.6% | 25.31 | +0.0300 | +0.7585 |  |
| accused me (sighting) | 6.0% | 1.77 | -0.3393 | -0.6005 |  |
| reading confirmed (moderate) | 4.5% | 5.67 | +0.0793 | +0.4492 |  |
| private share (gossip bond) | 3.4% | 17.17 | +0.0184 | +0.3157 |  |
| reading confirmed (known) | 3.4% | 2.31 | +0.1473 | +0.3397 |  |
| accused me (reading) | 3.0% | 0.92 | -0.3289 | -0.3013 |  |
| reading about others clashed with mine | 2.1% | 0.64 | -0.3343 | -0.2133 |  |
| reading confirmed (small) | 1.9% | 4.76 | +0.0400 | +0.1900 |  |
| hid an unrequited love | 1.5% | 0.53 | -0.2791 | -0.1468 |  |
| caught lying about another | 0.7% | 0.16 | -0.4641 | -0.0743 | near zero |
| confided in (listener) | 0.5% | 0.59 | +0.0798 | +0.0472 | near zero |
| confided in (teller) | 0.2% | 0.59 | +0.0399 | +0.0235 | near zero |
| grief: nominated a friend | 0.1% | 0.14 | -0.1071 | -0.0148 | near zero |
| warden save (warden) | 0.1% | 0.11 | +0.0973 | +0.0107 | near zero |
| warden save (saved) | 0.1% | 0.08 | +0.0864 | +0.0073 | near zero |
| warden save (doubted) | 0.0% | 0.03 | -0.0500 | -0.0013 | near zero |
| warden save (withdrawn) | 0.0% | 0.01 | -0.1000 | -0.0006 | near zero |

### 10 NPCs, passive, Storyteller evil (n=500 games)

**Rapport (NPCs' trust in the player):** per game, net +0.443, total movement 0.443.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| the Demonologist voted to spare me | 100.0% | 11.08 | +0.0400 | +0.4431 | dominant |

**Credibility (the player's track record):** no changes recorded.

**NPCs' trust in each other:** per game, net -3.138, total movement 11.842.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| voted to hang me | 19.4% | 23.85 | -0.0962 | -2.2939 |  |
| nominated me | 19.2% | 10.16 | -0.2240 | -2.2764 |  |
| agreement | 15.4% | 91.20 | +0.0200 | +1.8231 |  |
| accused me | 12.9% | 15.74 | -0.0971 | -1.5284 |  |
| voted to spare me | 9.1% | 36.09 | +0.0300 | +1.0813 |  |
| accused me (sighting) | 4.8% | 1.79 | -0.3200 | -0.5728 |  |
| reading confirmed (moderate) | 4.0% | 5.93 | +0.0792 | +0.4697 |  |
| private share (gossip bond) | 3.2% | 18.73 | +0.0183 | +0.3420 |  |
| accused me (reading) | 3.0% | 1.07 | -0.3362 | -0.3597 |  |
| reading confirmed (known) | 2.8% | 2.24 | +0.1484 | +0.3320 |  |
| reading confirmed (small) | 1.6% | 4.87 | +0.0399 | +0.1944 |  |
| reading about others clashed with mine | 1.6% | 0.63 | -0.3049 | -0.1921 |  |
| hid an unrequited love | 1.2% | 0.52 | -0.2629 | -0.1373 |  |
| caught lying about another | 0.7% | 0.19 | -0.4244 | -0.0798 | near zero |
| confided in (listener) | 0.4% | 0.66 | +0.0797 | +0.0529 | near zero |
| grief: nominated a friend | 0.3% | 0.31 | -0.1089 | -0.0336 | near zero |
| confided in (teller) | 0.2% | 0.66 | +0.0400 | +0.0266 | near zero |
| warden save (warden) | 0.1% | 0.09 | +0.0948 | +0.0083 | near zero |
| warden save (saved) | 0.1% | 0.08 | +0.0787 | +0.0060 | near zero |

### 10 NPCs, passive, Storyteller good (n=500 games)

**Rapport (NPCs' trust in the player):** per game, net +0.426, total movement 0.426.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| the Demonologist voted to spare me | 100.0% | 10.66 | +0.0400 | +0.4262 | dominant |

**Credibility (the player's track record):** no changes recorded.

**NPCs' trust in each other:** per game, net -2.867, total movement 11.640.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| voted to hang me | 19.3% | 23.35 | -0.0961 | -2.2440 |  |
| nominated me | 18.9% | 9.78 | -0.2249 | -2.1993 |  |
| agreement | 15.8% | 91.77 | +0.0200 | +1.8344 |  |
| accused me | 12.8% | 15.31 | -0.0971 | -1.4873 |  |
| voted to spare me | 9.0% | 35.00 | +0.0300 | +1.0490 |  |
| accused me (sighting) | 4.8% | 1.71 | -0.3246 | -0.5557 |  |
| reading confirmed (moderate) | 4.3% | 6.33 | +0.0793 | +0.5020 |  |
| private share (gossip bond) | 3.1% | 18.32 | +0.0183 | +0.3349 |  |
| reading confirmed (known) | 3.1% | 2.44 | +0.1480 | +0.3612 |  |
| accused me (reading) | 2.8% | 0.97 | -0.3328 | -0.3215 |  |
| reading about others clashed with mine | 1.7% | 0.65 | -0.3016 | -0.1960 |  |
| reading confirmed (small) | 1.7% | 4.87 | +0.0400 | +0.1946 |  |
| hid an unrequited love | 0.9% | 0.41 | -0.2665 | -0.1098 | near zero |
| caught lying about another | 0.8% | 0.20 | -0.4783 | -0.0938 | near zero |
| confided in (listener) | 0.5% | 0.66 | +0.0798 | +0.0530 | near zero |
| grief: nominated a friend | 0.3% | 0.29 | -0.1035 | -0.0304 | near zero |
| confided in (teller) | 0.2% | 0.66 | +0.0399 | +0.0264 | near zero |
| warden save (warden) | 0.1% | 0.09 | +0.0974 | +0.0090 | near zero |
| warden save (saved) | 0.1% | 0.07 | +0.0872 | +0.0063 | near zero |

## Marked watch

- Games with Marked dealt: 968; with an evil Marked claim: 228.
- (a) The real holder was never hanged: 214 of 228 games with an evil Marked claim; 876 of 968 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 1 | — | 0 | 1 | 1 |
| Minion | 8 | -0.111 | 2 | 6 | 8 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (4000 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 51317 | 0.52 | 5.63 | +0.54 (7854) | +0.39 (9703) | −0.40 (6118) | 44.7% | 34.3% | 7978 |
| veteran | 6104 | 0.41 | 3.09 | +0.69 (565) | +0.60 (344) | −0.25 (727) | 62.2% | 45.4% | 2155 |
| gravedigger | 29712 | 0.32 | 6.82 | +0.20 (1670) | +0.17 (2744) | −0.22 (2961) | 37.8% | 37.1% | 13210 |
| monitor | 21329 | 0.32 | 4.79 | +0.27 (2387) | +0.21 (4026) | −0.20 (2156) | 37.2% | 34.1% | 4825 |
| archivist | 254190 | 0.31 | 8.29 | +0.55 (23575) | +0.58 (19141) | −0.21 (42477) | 55.2% | 37.0% | 60553 |
| chronicler | 34632 | 0.29 | 4.58 | +0.34 (3547) | +0.24 (3917) | −0.22 (2793) | 47.5% | 42.1% | 14885 |
| rumormonger | 276319 | 0.27 | 5.66 | +0.16 (55295) | +0.15 (80360) | −0.39 (14766) | 40.8% | 37.9% | 62860 |
| martyr | 11222 | 0.25 | 5.17 | – | – | −0.16 (2046) | – | – | 4350 |
| surveyor | 224202 | 0.25 | 8.53 | +0.27 (31132) | +0.22 (43720) | −0.22 (27028) | 41.6% | 36.6% | 52589 |
| confessor | 56894 | 0.25 | 2.80 | +0.18 (7352) | +0.18 (17116) | −0.42 (4764) | 30.0% | 31.4% | 12868 |
| augur | 5521 | 0.25 | 2.74 | +0.22 (498) | +0.20 (694) | −0.19 (454) | 41.8% | 38.8% | 2307 |
| magistrate | 20471 | 0.23 | 2.91 | +0.25 (1873) | +0.16 (3215) | −0.24 (2169) | 36.8% | 35.2% | 7650 |
| secret_claim | 83144 | 0.21 | 5.96 | +0.11 (1) | +0.11 (1) | −0.12 (15062) | 50.0% | 33.3% | 27198 |
| warden | 188 | 0.21 | 1.30 | +0.09 (54) | +0.09 (88) | – | 38.0% | 35.7% | 7 |
| sighting | 8715 | 0.20 | 3.56 | +0.20 (883) | +0.14 (1380) | −0.16 (1266) | 39.0% | 34.8% | 860 |
| psychologist | 8134 | 0.16 | 2.60 | +0.42 (212) | +0.37 (333) | −0.13 (692) | 38.9% | 38.5% | 2554 |
| nightwatch | 3223 | 0.15 | 1.60 | +0.32 (286) | +0.22 (306) | −0.10 (572) | 48.3% | 35.0% | 40 |
| claim | 51096 | 0.14 | 5.67 | +0.06 (6) | – | −0.09 (5183) | 100.0% | 94.4% | 5675 |
| gift_hint | 13874 | 0.14 | 0.41 | +0.07 (2345) | +0.07 (5722) | – | 29.1% | 28.6% | 2402 |
| refusal | 67 | 0.12 | 0.17 | – | – | – | – | – | 0 |
| clerk | 165645 | 0.12 | 5.66 | +0.09 (24040) | +0.08 (43860) | −0.19 (13872) | 35.4% | 35.0% | 30817 |
| seer | 14357 | 0.12 | 1.24 | +0.12 (1857) | +0.12 (3361) | −0.10 (1935) | 35.6% | 35.2% | 1451 |
| trace | 359 | 0.09 | 0.41 | +0.12 (66) | +0.08 (64) | −0.08 (30) | 50.8% | 38.6% | 106 |
| alibi | 6 | 0.09 | 0.26 | +0.05 (3) | – | – | 100.0% | 44.4% | 2 |
| executor | 5016 | 0.09 | 2.70 | +0.19 (17) | +0.14 (22) | −0.29 (9) | 43.6% | 44.4% | 168 |
| registrar | 5076 | 0.08 | 2.67 | +0.19 (58) | +0.16 (84) | −0.23 (41) | 40.8% | 36.8% | 186 |
| sexton | 106 | 0.06 | 0.08 | – | – | – | – | – | 0 |
| lamplighter | 134 | 0.06 | 0.07 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 32755 | 0.54 | 5.63 | +0.55 (4671) | +0.41 (6629) | −0.43 (3826) | 41.3% | 33.0% | 5408 |
| veteran | 3542 | 0.41 | 3.09 | +0.66 (247) | +0.57 (180) | −0.25 (389) | 57.8% | 49.8% | 1536 |
| gravedigger | 20890 | 0.33 | 6.82 | +0.21 (1138) | +0.17 (1916) | −0.22 (1751) | 37.3% | 36.8% | 9928 |
| monitor | 16912 | 0.31 | 4.79 | +0.27 (1915) | +0.20 (3273) | −0.19 (1653) | 36.9% | 33.5% | 3885 |
| archivist | 102276 | 0.31 | 8.29 | +0.55 (7805) | +0.57 (6323) | −0.21 (14986) | 55.2% | 37.8% | 34133 |
| chronicler | 19511 | 0.31 | 4.58 | +0.36 (1715) | +0.25 (1926) | −0.24 (1448) | 47.1% | 42.8% | 9347 |
| rumormonger | 108310 | 0.28 | 5.23 | +0.18 (18176) | +0.15 (25611) | −0.37 (5419) | 41.5% | 38.9% | 35285 |
| surveyor | 87815 | 0.26 | 8.53 | +0.28 (10306) | +0.22 (14163) | −0.23 (9338) | 42.1% | 37.8% | 29659 |
| confessor | 41806 | 0.26 | 2.80 | +0.18 (5188) | +0.18 (12850) | −0.45 (3333) | 28.8% | 30.5% | 9807 |
| augur | 3042 | 0.25 | 2.74 | +0.22 (232) | +0.20 (340) | −0.20 (206) | 40.6% | 39.0% | 1470 |
| martyr | 5596 | 0.25 | 3.69 | – | – | −0.17 (828) | – | – | 2556 |
| magistrate | 15606 | 0.23 | 2.74 | +0.25 (1489) | +0.16 (2656) | −0.26 (1468) | 35.9% | 34.5% | 5994 |
| warden | 149 | 0.22 | 1.30 | +0.09 (43) | +0.09 (71) | – | 37.7% | 34.9% | 5 |
| secret_claim | 41527 | 0.21 | 5.91 | +0.11 (1) | +0.11 (1) | −0.12 (6367) | 50.0% | 33.3% | 16798 |
| sighting | 7777 | 0.20 | 3.01 | +0.19 (789) | +0.14 (1243) | −0.15 (1136) | 38.8% | 34.6% | 705 |
| psychologist | 5115 | 0.17 | 2.60 | +0.47 (124) | +0.38 (213) | −0.13 (417) | 36.8% | 38.7% | 1779 |
| nightwatch | 2959 | 0.15 | 1.60 | +0.31 (263) | +0.22 (299) | −0.10 (537) | 46.8% | 34.9% | 31 |
| claim | 24371 | 0.15 | 5.66 | +0.06 (6) | – | −0.09 (2560) | 100.0% | 94.4% | 4257 |
| clerk | 60635 | 0.13 | 5.66 | +0.10 (7418) | +0.09 (13342) | −0.20 (4478) | 35.7% | 35.2% | 16393 |
| gift_hint | 5709 | 0.13 | 0.41 | +0.07 (748) | +0.07 (2098) | – | 26.3% | 26.0% | 1495 |
| refusal | 67 | 0.12 | 0.17 | – | – | – | – | – | 0 |
| seer | 10319 | 0.12 | 1.24 | +0.13 (1207) | +0.12 (2519) | −0.10 (1447) | 32.4% | 33.7% | 1015 |
| executor | 2360 | 0.10 | 2.70 | +0.20 (14) | +0.13 (14) | −0.29 (9) | 50.0% | 50.0% | 126 |
| registrar | 2983 | 0.09 | 2.67 | +0.21 (50) | +0.18 (71) | −0.27 (28) | 41.3% | 36.3% | 147 |
| trace | 334 | 0.09 | 0.41 | +0.12 (63) | +0.09 (59) | −0.08 (26) | 51.6% | 38.8% | 99 |
| alibi | 6 | 0.09 | 0.26 | +0.05 (3) | – | – | 100.0% | 44.4% | 2 |
| sexton | 75 | 0.06 | 0.08 | – | – | – | – | – | 0 |
| lamplighter | 131 | 0.06 | 0.07 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 45.3% / 41.4% (36367) | – | 23.1% / 26.7% (7420) | – | 28.3% of 13138 | 33.5% of 5094 | 6932 (−0.68) / 1619 (+0.36) | 1490 (−0.30) / 965 (+1.47) |
| archivist | 72.8% / 41.8% (10583) | 3.7% / 38.0% (347) | 2.8% / 24.5% (3198) | – | 28.8% of 34627 | 34.1% of 12029 | 3467 (−0.14) / 688 (+0.42) | 650 (−0.09) / 698 (+0.42) |
| surveyor | 51.3% / 42.0% (17131) | 28.9% / 39.6% (890) | 19.6% / 26.5% (6448) | – | 31.2% of 20359 | 32.6% of 7295 | 3109 (−0.06) / 114 (+0.46) | 1367 (−0.07) / 168 (+0.82) |
| clerk | 43.0% / 38.3% (14708) | 27.7% / 38.5% (1256) | 15.5% / 24.8% (4796) | – | 28.3% of 8943 | 48.3% of 3144 | 6894 (−0.07) / 723 (+0.23) | 2051 (−0.07) / 548 (+0.46) |
| confessor | 46.1% / 39.1% (6235) | 36.6% / 39.8% (246) | 19.2% / 25.6% (11557) | – | 30.1% of 4614 | 45.1% of 3968 | 1204 (−0.21) / 523 (+0.46) | 2835 (−0.22) / 346 (+0.87) |
| secret_claim | – | – | 50.0% / 33.3% (2) | – | 45.1% of 4608 | 29.1% of 14716 | 0 / 1502 (+0.50) | 0 / 3901 (+0.92) |
| dowser | 49.8% / 35.6% (7819) | 32.9% / 39.0% (568) | 20.3% / 24.9% (2913) | – | 23.0% of 10426 | 29.2% of 3235 | 708 (−0.20) / 64 (+0.39) | 282 (−0.08) / 130 (+1.15) |
| claim | 100.0% / 83.3% (2) | – | 100.0% / 100.0% (4) | – | 50.4% of 3868 | 27.0% of 2222 | 154 (−0.07) / 9396 (+0.15) | 437 (−0.08) / 4007 (+0.26) |
| gravedigger | 50.7% / 50.0% (1348) | 38.7% / 36.6% (199) | 25.1% / 25.1% (1507) | – | 30.6% of 3923 | 25.7% of 1847 | 792 (−0.13) / 122 (+1.90) | 763 (−0.09) / 181 (+1.69) |
| chronicler | 53.5% / 47.9% (2553) | – | 32.0% / 30.9% (1088) | – | 36.1% of 2485 | 28.2% of 1947 | 954 (−0.47) / 169 (+0.27) | 548 (−0.35) / 420 (+1.19) |
| monitor | 42.7% / 38.4% (3435) | 43.6% / 40.1% (55) | 25.0% / 23.5% (1698) | – | 33.5% of 4134 | 20.4% of 1167 | 1127 (−0.82) / 439 (+0.42) | 499 (−0.54) / 330 (+1.13) |
| magistrate | 51.5% / 43.8% (1748) | 43.5% / 52.2% (69) | 24.0% / 26.9% (2328) | – | 33.3% of 2623 | 31.9% of 1733 | 415 (−0.13) / 29 (+0.21) | 490 (−0.10) / 100 (+0.35) |
| seer | 40.4% / 36.3% (2786) | 33.3% / 36.7% (219) | 1.1% / 22.7% (721) | – | 31.9% of 3907 | 30.7% of 348 | 669 (−0.19) / 155 (+0.18) | 130 (−0.20) / 96 (+0.12) |
| sighting | 41.8% / 36.6% (1628) | 42.0% / 34.8% (88) | 19.3% / 22.1% (264) | 38.5% / 33.5% (52) | 31.6% of 2787 | 23.1% of 962 | 84 (−0.73) / 586 (+0.27) | 55 (−0.79) / 413 (+0.42) |
| gift_hint | 43.6% / 42.2% (665) | 33.3% / 35.4% (24) | 20.9% / 20.9% (2157) | – | – | – | 513 (−0.32) / 0 | 837 (−0.33) / 0 |
| martyr | – | – | – | – | 31.8% of 1993 | 42.4% of 165 | 62 (−0.07) / 451 (+0.64) | 1 (−0.08) / 44 (+0.64) |
| psychologist | 63.7% / 50.7% (179) | – | 6.3% / 25.2% (158) | – | 33.8% of 742 | 32.7% of 490 | 713 (−0.10) / 16 (+0.19) | 919 (−0.08) / 82 (+0.27) |
| veteran | 61.7% / 51.6% (389) | – | 18.4% / 31.1% (38) | – | 30.3% of 1117 | 40.7% of 123 | 281 (−0.65) / 6 (+0.17) | 52 (−0.56) / 0 |
| augur | 48.6% / 42.8% (280) | 41.0% / 52.0% (39) | 31.6% / 32.8% (253) | – | 33.0% of 349 | 33.3% of 204 | 135 (−0.36) / 67 (+0.44) | 136 (−0.44) / 62 (+0.37) |
| registrar | 47.3% / 38.3% (74) | 57.1% / 71.4% (7) | 27.5% / 26.3% (40) | – | 26.2% of 42 | 20.9% of 43 | 1845 (−0.06) / 1 (+0.84) | 602 (−0.07) / 7 (+0.61) |
| nightwatch | 50.2% / 35.8% (514) | 0.0% / 34.1% (11) | 13.5% / 22.4% (37) | – | 28.9% of 1684 | 15.0% of 227 | 276 (−0.17) / 38 (+0.56) | 87 (−0.16) / 11 (+0.06) |
| executor | 66.7% / 66.7% (12) | – | 37.5% / 37.5% (16) | – | 33.3% of 27 | – | 1262 (−0.06) / 0 | 834 (−0.06) / 0 |
| trace | – | – | – | 51.6% / 38.8% (122) | – | – | – | – |
| warden | 36.4% / 34.3% (110) | 75.0% / 50.0% (4) | – | – | 0.0% of 12 | – | 17 (−0.42) / 0 | – |
| lamplighter | – | – | – | – | – | – | 72 (−0.06) / 0 | 54 (−0.06) / 0 |
| sexton | – | – | – | – | – | – | 69 (−0.06) / 0 | 6 (−0.06) / 0 |
| refusal | – | – | – | – | – | – | 0 / 21 (+0.15) | 0 / 46 (+0.11) |
| alibi | 100.0% / 44.4% (3) | – | – | – | – | – | 1 (−0.26) / 0 | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| core:alibix4+archivist+clerk+confessorx3+gravedigger+psychologistx2+registrarx4+seer+sightingx8+surveyor+trace | 14 | 3.66 | 5.65 | – | – | – | – | – | 0 |
| core:alibix4+archivist+clerk+confessorx3+gravedigger+psychologistx3+registrarx5+seer+sightingx9+surveyor+trace | 14 | 3.46 | 6.11 | – | – | – | – | – | 0 |
| core:alibix4+archivist+clerk+confessorx3+gravedigger+psychologistx2+registrarx4+seerx4+sightingx7+surveyor+trace | 14 | 2.92 | 5.77 | – | – | – | – | – | 0 |
| item:alibix5+lamplighterx2+nightwatchx5+sightingx15 | 16 | 2.64 | 5.43 | – | – | – | – | – | 0 |
| core:alibix2+dowserx3+monitorx2+refusal+rumormonger+sightingx3+surveyor+warden | 17 | 2.61 | 4.39 | – | – | – | – | – | 4 |
| core:confessor+dowser+executorx2+psychologist+registrarx2+sightingx2+surveyor | 12 | 2.61 | 4.03 | – | – | – | – | – | 0 |
| core:alibix4+archivist+clerk+confessorx3+gravedigger+psychologistx3+registrarx5+seerx5+sightingx10+surveyor+trace | 14 | 2.55 | 5.30 | – | – | – | – | – | 0 |
| core:alibix3+archivist+clerk+confessorx3+gravedigger+psychologistx3+registrarx5+seerx5+sightingx9+surveyor+trace | 16 | 2.50 | 5.14 | – | – | – | – | – | 0 |
| core:alibix5+archivist+clerk+confessorx3+gravedigger+psychologistx4+registrarx4+seerx6+sightingx12+surveyor+trace | 14 | 2.48 | 5.09 | – | – | – | – | – | 0 |
| core:confessor+dowser+executor+psychologist+rumormonger+sightingx2+surveyor | 12 | 2.45 | 4.45 | – | – | – | – | – | 2 |
| item:alibix3+nightwatchx2+refusal+sightingx2+trace | 12 | 2.45 | 5.06 | – | – | −2.29 (2) | – | – | 2 |
| core:chronicler+dowserx3+executor+gravedigger+registrarx3+secret_claim+surveyor | 18 | 2.44 | 5.42 | – | +0.94 (1) | – | 0.0% | 0.0% | 6 |
| core:alibix3+archivist+coverage+gravediggerx2+lamplighterx3+magistratex2+registrarx3+secret_claim+sightingx11+surveyorx2+trace | 18 | 2.43 | 4.92 | – | – | – | – | – | 2 |
| item:alibix5+lamplighterx2+nightwatchx4+sightingx11 | 18 | 2.41 | 5.37 | – | – | −1.15 (2) | – | – | 0 |
| core:alibi+chronicler+confessorx2+lamplighterx3+martyr+refusal+sightingx5+trace | 12 | 2.38 | 5.99 | – | – | – | – | – | 4 |
| core:archivist+dowserx3+monitorx2+rumormonger+surveyor | 17 | 2.36 | 4.57 | – | +0.20 (1) | – | 0.0% | 0.0% | 8 |
| item:alibix3+nightwatchx2+sighting+tracex2 | 27 | 2.36 | 4.25 | +1.34 (1) | – | −1.28 (1) | 100.0% | 40.0% | 4 |
| core:alibi+claim+confessorx2+nightwatchx3+surveyor+trace | 12 | 2.35 | 5.16 | – | – | – | – | – | 6 |
| core:alibix4+archivist+confessorx2+rumormonger+sexton+sightingx8+surveyor+trace | 12 | 2.33 | 5.38 | – | – | – | – | – | 2 |
| core:alibix2+claim+clerk+dowserx2+nightwatch+sightingx4+surveyor | 11 | 2.28 | 3.42 | – | +2.59 (1) | – | 0.0% | 0.0% | 1 |
| core:chronicler+clerk+dowserx3+lamplighter+nightwatchx2+refusal+registrarx2+rumormonger+sightingx5+surveyor+tracex2 | 18 | 2.25 | 5.13 | – | – | – | – | – | 0 |
| item:alibix3+lamplighterx4+nightwatchx2+sightingx5+trace | 12 | 2.25 | 4.70 | – | – | – | – | – | 2 |
| core:alibix3+archivist+chronicler+claim+confessorx2+dowserx2+nightwatchx4+rumormonger+seerx2+sightingx2 | 26 | 2.24 | 6.55 | – | – | – | – | – | 0 |
| item:alibix8+lamplighterx5+nightwatchx3+sightingx5 | 18 | 2.21 | 5.06 | – | – | – | – | – | 2 |
| item:alibix5+lamplighterx3+nightwatchx4+sightingx3 | 18 | 2.20 | 4.20 | – | – | – | – | – | 5 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:lamplighterx2+nightwatchx2+rumormonger+sightingx2 | 12 | 0.81 | 2.22 | +0.66 (2) | – | – | 100.0% | 50.0% | 2 |
| npc:archivist+augur+monitor | 11 | 0.73 | 4.77 | +0.64 (1) | +0.06 (1) | – | 50.0% | 41.7% | 3 |
| npc:confessor+dowserx3+psychologistx2 | 18 | 0.72 | 2.05 | – | – | – | – | – | 5 |
| npc:confessor+registrar+rumormonger+seer | 28 | 0.65 | 2.05 | – | +0.10 (1) | – | 0.0% | 0.0% | 5 |
| npc:clerk+rumormongerx2+surveyor | 26 | 0.64 | 2.70 | – | – | – | – | – | 8 |
| npc:claim+clerk+monitorx2+surveyor | 11 | 0.60 | 2.37 | – | – | −0.30 (2) | – | – | 2 |
| npc:clerk+confessor+magistratex3 | 13 | 0.57 | 2.85 | +1.73 (2) | – | – | 100.0% | 83.3% | 4 |
| npc:clerkx2+registrar+surveyor | 13 | 0.52 | 2.73 | – | – | −0.11 (1) | – | – | 3 |
| npc:alibi+executor+lamplighter+registrar+seerx3+sighting+surveyor | 26 | 0.50 | 2.30 | – | +0.07 (4) | – | 0.0% | 0.0% | 1 |
| npc:surveyorx2 | 42 | 0.47 | 2.87 | – | – | −0.22 (16) | – | – | 3 |
| npc:augur+clerk+registrarx4+rumormonger+surveyor | 62 | 0.47 | 3.60 | – | +0.29 (9) | −0.86 (6) | 0.0% | 23.0% | 4 |
| npc:archivist+augur+nightwatchx2+rumormonger | 39 | 0.46 | 1.79 | +0.14 (4) | +0.08 (2) | −0.15 (2) | 66.7% | 38.9% | 2 |
| npc:gravedigger+monitor | 30 | 0.46 | 1.99 | +0.06 (1) | +0.23 (2) | – | 33.3% | 13.3% | 12 |
| npc:claim+clerk+monitor+registrar+surveyor | 27 | 0.46 | 1.90 | – | – | −0.41 (5) | – | – | 4 |
| npc:confessor+rumormonger+seerx2 | 10 | 0.45 | 0.98 | – | – | – | – | – | 2 |
| npc:archivist+clerk+seer | 10 | 0.45 | 1.44 | – | – | – | – | – | 3 |
| npc:executor+nightwatchx2+rumormonger+surveyor | 16 | 0.45 | 1.62 | – | +0.27 (2) | – | 0.0% | 0.0% | 5 |
| npc:archivist+confessor+nightwatchx2 | 10 | 0.43 | 1.09 | – | +0.32 (1) | −0.48 (1) | 0.0% | 33.3% | 2 |
| npc:archivist+chronicler+dowser+gravedigger | 20 | 0.43 | 1.92 | +0.22 (1) | +0.52 (1) | −0.17 (3) | 50.0% | 66.7% | 7 |
| npc:archivist+registrar+surveyor+veteran | 18 | 0.43 | 1.70 | +0.39 (1) | – | – | 100.0% | 100.0% | 7 |
| npc:confessorx3+nightwatch+seer+surveyor | 14 | 0.42 | 1.56 | – | – | – | – | – | 6 |
| npc:archivist+lamplighterx2+monitorx2+rumormonger+surveyor | 16 | 0.41 | 1.20 | +0.77 (3) | – | – | 100.0% | 100.0% | 3 |
| npc:chronicler+dowserx2+magistrate+registrarx2 | 13 | 0.41 | 1.44 | – | – | – | – | – | 6 |
| npc:dowser+magistratex2+seerx2+sighting | 11 | 0.40 | 1.45 | – | – | – | – | – | 4 |
| npc:magistrate+nightwatchx3+registrar | 27 | 0.40 | 2.50 | – | – | −0.16 (2) | – | – | 9 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 7 NPCs, bot insight 1.0, Storyteller evil | 67.5 | 128.7 | 444.7 |
| 7 NPCs, bot insight 1.0, Storyteller good | 70.7 | 142.7 | 396.8 |
| 7 NPCs, passive, Storyteller evil | 18.3 | 35.0 | 103.0 |
| 7 NPCs, passive, Storyteller good | 24.9 | 48.8 | 252.1 |
| 10 NPCs, bot insight 1.0, Storyteller evil | 368.0 | 722.1 | 1745.4 |
| 10 NPCs, bot insight 1.0, Storyteller good | 349.4 | 711.0 | 1619.6 |
| 10 NPCs, passive, Storyteller evil | 133.5 | 295.6 | 1052.3 |
| 10 NPCs, passive, Storyteller good | 141.0 | 297.4 | 813.5 |

Slowest seeds: 100343 (10 NPCs bot_st_evil, 1745 s), 100041 (10 NPCs bot_st_evil, 1730 s), 100249 (10 NPCs bot_st_good, 1620 s), 100274 (10 NPCs bot_st_good, 1560 s), 100339 (10 NPCs bot_st_good, 1349 s), 100035 (10 NPCs bot_st_good, 1286 s), 100352 (10 NPCs bot_st_evil, 1273 s), 100034 (10 NPCs bot_st_good, 1213 s), 100014 (10 NPCs bot_st_good, 1182 s), 100068 (10 NPCs bot_st_evil, 1180 s), 100449 (10 NPCs bot_st_evil, 1151 s), 100396 (10 NPCs bot_st_evil, 1146 s), 100007 (10 NPCs bot_st_good, 1141 s), 100032 (10 NPCs bot_st_good, 1116 s), 100399 (10 NPCs bot_st_good, 1109 s), 100349 (10 NPCs bot_st_good, 1091 s), 100050 (10 NPCs bot_st_good, 1085 s), 100331 (10 NPCs bot_st_good, 1063 s), 100190 (10 NPCs bot_st_good, 1054 s), 100379 (10 NPCs passive_st_evil, 1052 s)

