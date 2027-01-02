# Balance sweep report

Records: 4000 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `ef0396614c`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 7 NPCs, bot insight 1.0, The Usual Sinners | 500 | 65.4% (61.1%–69.4%) | 3.25 | 0.46 | 1.31 | 2.40 | 4.6% | 0.07 |
| 7 NPCs, bot insight 1.0, The Usual Sinners, good lies on | 500 | 65.0% (60.7%–69.1%) | 3.26 | 0.53 | 1.28 | 2.43 | 4.8% | 0.09 |
| 7 NPCs, passive, The Usual Sinners | 500 | 38.2% (34.0%–42.5%) | 3.79 | 0.71 | 0.92 | 2.80 | 2.0% | 0.09 |
| 7 NPCs, passive, The Usual Sinners, good lies on | 500 | 38.0% (33.9%–42.3%) | 3.79 | 0.73 | 0.90 | 2.78 | 1.8% | 0.08 |
| 10 NPCs, bot insight 1.0, The Usual Sinners | 500 | 65.4% (61.1%–69.4%) | 4.44 | 0.85 | 1.98 | 2.50 | 4.4% | 0.19 |
| 10 NPCs, bot insight 1.0, The Usual Sinners, good lies on | 500 | 66.0% (61.7%–70.0%) | 4.41 | 0.84 | 1.96 | 2.54 | 4.2% | 0.21 |
| 10 NPCs, passive, The Usual Sinners | 500 | 36.6% (32.5%–40.9%) | 4.99 | 1.21 | 1.57 | 2.96 | 1.4% | 0.24 |
| 10 NPCs, passive, The Usual Sinners, good lies on | 500 | 38.2% (34.0%–42.5%) | 4.91 | 1.20 | 1.55 | 2.92 | 1.4% | 0.23 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 7 NPCs, bot insight 1.0, The Usual Sinners | 4.77 | 21.2% | 23.7% | 1.80 | 12.3% | 11.4% | 9.8% |
| 7 NPCs, bot insight 1.0, The Usual Sinners, good lies on | 4.72 | 21.9% | 24.4% | 1.78 | 12.3% | 11.4% | 9.9% |
| 7 NPCs, passive, The Usual Sinners | 6.45 | 20.0% | 39.9% | 3.03 | 22.6% | 21.7% | 19.2% |
| 7 NPCs, passive, The Usual Sinners, good lies on | 6.39 | 19.7% | 39.8% | 2.96 | 22.7% | 22.3% | 20.1% |
| 10 NPCs, bot insight 1.0, The Usual Sinners | 8.63 | 15.9% | 22.7% | 3.21 | 14.6% | 13.7% | 11.2% |
| 10 NPCs, bot insight 1.0, The Usual Sinners, good lies on | 8.54 | 15.7% | 23.3% | 3.23 | 13.0% | 12.1% | 9.7% |
| 10 NPCs, passive, The Usual Sinners | 10.78 | 15.8% | 33.9% | 4.86 | 23.3% | 22.9% | 18.4% |
| 10 NPCs, passive, The Usual Sinners, good lies on | 10.54 | 15.4% | 34.8% | 4.72 | 23.9% | 23.4% | 19.0% |

### End reasons and solvability

**7 NPCs, bot insight 1.0, The Usual Sinners** (n=500)

- The Demon's host was executed.: 327 (65.4%)
- Only two townsfolk remain and the Demon still walks among them.: 172 (34.4%)
- Time ran out: the Demon survived 6 days.: 1 (0.2%)
- Demon evidence on the board: 99.0% of games; good win rate 65.3% of 495
- Demon evidence reachable: 65.8% of games; good win rate 60.5% of 329
- Neither: 0.4% of games; good win rate 100.0% of 2
- Deal fallback (guarantees or night-walker band not met): 0 games

**7 NPCs, bot insight 1.0, The Usual Sinners, good lies on** (n=500)

- The Demon's host was executed.: 325 (65.0%)
- Only two townsfolk remain and the Demon still walks among them.: 175 (35.0%)
- Demon evidence on the board: 99.6% of games; good win rate 64.9% of 498
- Demon evidence reachable: 68.8% of games; good win rate 61.3% of 344
- Neither: 0.2% of games; good win rate 100.0% of 1
- Deal fallback (guarantees or night-walker band not met): 0 games

**7 NPCs, passive, The Usual Sinners** (n=500)

- Only two townsfolk remain and the Demon still walks among them.: 309 (61.8%)
- The Demon's host was executed.: 191 (38.2%)
- Demon evidence on the board: 64.6% of games; good win rate 41.5% of 323
- Demon evidence reachable: 99.4% of games; good win rate 37.8% of 497
- Neither: 0.6% of games; good win rate 100.0% of 3
- Deal fallback (guarantees or night-walker band not met): 0 games

**7 NPCs, passive, The Usual Sinners, good lies on** (n=500)

- Only two townsfolk remain and the Demon still walks among them.: 310 (62.0%)
- The Demon's host was executed.: 190 (38.0%)
- Demon evidence on the board: 65.8% of games; good win rate 42.6% of 329
- Demon evidence reachable: 99.6% of games; good win rate 37.8% of 498
- Neither: 0.4% of games; good win rate 100.0% of 2
- Deal fallback (guarantees or night-walker band not met): 0 games

**10 NPCs, bot insight 1.0, The Usual Sinners** (n=500)

- The Demon's host was executed.: 327 (65.4%)
- Only two townsfolk remain and the Demon still walks among them.: 139 (27.8%)
- No good soul remains.: 34 (6.8%)
- Demon evidence on the board: 99.2% of games; good win rate 65.5% of 496
- Demon evidence reachable: 80.6% of games; good win rate 66.3% of 403
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

**10 NPCs, bot insight 1.0, The Usual Sinners, good lies on** (n=500)

- The Demon's host was executed.: 330 (66.0%)
- Only two townsfolk remain and the Demon still walks among them.: 144 (28.8%)
- No good soul remains.: 26 (5.2%)
- Demon evidence on the board: 99.8% of games; good win rate 66.1% of 499
- Demon evidence reachable: 79.2% of games; good win rate 65.2% of 396
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

**10 NPCs, passive, The Usual Sinners** (n=500)

- Only two townsfolk remain and the Demon still walks among them.: 204 (40.8%)
- The Demon's host was executed.: 183 (36.6%)
- No good soul remains.: 113 (22.6%)
- Demon evidence on the board: 81.4% of games; good win rate 38.6% of 407
- Demon evidence reachable: 99.8% of games; good win rate 36.5% of 499
- Neither: 0.2% of games; good win rate 100.0% of 1
- Deal fallback (guarantees or night-walker band not met): 0 games

**10 NPCs, passive, The Usual Sinners, good lies on** (n=500)

- The Demon's host was executed.: 191 (38.2%)
- Only two townsfolk remain and the Demon still walks among them.: 182 (36.4%)
- No good soul remains.: 127 (25.4%)
- Demon evidence on the board: 82.4% of games; good win rate 41.3% of 412
- Demon evidence reachable: 99.8% of games; good win rate 38.1% of 499
- Neither: 0.2% of games; good win rate 100.0% of 1
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 7 NPCs, bot insight 1.0, The Usual Sinners

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| veteran | 86 | 80.2% | 414 | 62.3% | +17.9 (+8.3 to +27.5) **\*** |
| psychologist | 74 | 56.8% | 426 | 66.9% | -10.1 (-22.3 to +2.0) |
| gravedigger | 148 | 58.8% | 352 | 68.2% | -9.4 (-18.7 to -0.1) **\*** |
| warden | 91 | 72.5% | 409 | 63.8% | +8.7 (-1.6 to +19.0) |
| medium | 103 | 62.1% | 397 | 66.2% | -4.1 (-14.6 to +6.3) |
| surveyor | 227 | 67.4% | 273 | 63.7% | +3.7 (-4.7 to +12.0) |
| sexton | 64 | 62.5% | 436 | 65.8% | -3.3 (-16.0 to +9.3) |
| dowser | 250 | 64.0% | 250 | 66.8% | -2.8 (-11.1 to +5.5) |
| lamplighter | 173 | 67.1% | 327 | 64.5% | +2.5 (-6.2 to +11.2) |
| clerk | 290 | 64.5% | 210 | 66.7% | -2.2 (-10.6 to +6.2) |
| archivist | 216 | 64.4% | 284 | 66.2% | -1.8 (-10.3 to +6.6) |
| nightwatch | 173 | 66.5% | 327 | 64.8% | +1.6 (-7.1 to +10.4) |
| rumormonger | 309 | 65.7% | 191 | 64.9% | +0.8 (-7.8 to +9.4) |
| seer | 215 | 65.6% | 285 | 65.3% | +0.3 (-8.1 to +8.7) |
| martyr | 81 | 65.4% | 419 | 65.4% | +0.0 (-11.3 to +11.4) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| revenant | 123 | 58.5% | 377 | 67.6% | -9.1 (-19.0 to +0.8) |
| scion | 121 | 68.6% | 379 | 64.4% | +4.2 (-5.4 to +13.8) |
| changeling | 145 | 67.6% | 355 | 64.5% | +3.1 (-6.0 to +12.2) |
| poisoner | 111 | 66.7% | 389 | 65.0% | +1.6 (-8.3 to +11.6) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 122 | 56.6% | 378 | 68.3% | -11.7 (-21.7 to -1.7) **\*** |
| ill_omened | 129 | 69.8% | 371 | 63.9% | +5.9 (-3.4 to +15.2) |
| marked | 133 | 67.7% | 367 | 64.6% | +3.1 (-6.2 to +12.4) |
| unrequited | 116 | 67.2% | 384 | 64.8% | +2.4 (-7.4 to +12.2) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 2 night-walkers | 191 | 59.2% | 309 | 69.3% | -10.1 (-18.8 to -1.4) **\*** |
| 3 night-walkers | 206 | 69.9% | 294 | 62.2% | +7.7 (-0.7 to +16.0) |
| 4 night-walkers | 103 | 68.0% | 397 | 64.7% | +3.2 (-6.9 to +13.4) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 309 | 2.6 | 12.3% | 10.7% | 90.0% |
| clerk | 290 | 2.4 | 15.9% | 9.0% | 84.5% |
| dowser | 250 | 1.8 | 57.6% | 7.2% | 74.8% |
| surveyor | 227 | 2.6 | 8.4% | 16.3% | 97.8% |
| archivist | 216 | 2.5 | 13.9% | 11.1% | 94.9% |
| seer | 215 | 1.7 | 59.5% | 3.7% | 80.5% |
| nightwatch | 173 | 1.8 | 52.6% | 6.4% | 80.9% |
| lamplighter | 173 | 2.0 | 38.2% | 4.0% | 78.0% |
| gravedigger | 148 | 2.0 | 45.9% | 9.5% | 55.4% |
| medium | 103 | 2.1 | 37.9% | 9.7% | 60.2% |
| warden | 91 | 2.0 | 48.4% | 6.6% | 61.5% |
| veteran | 86 | 3.0 | 4.7% | 10.5% | 62.8% |
| martyr | 81 | 1.9 | 33.3% | 7.4% | 42.0% |
| psychologist | 74 | 1.9 | 50.0% | 8.1% | 63.5% |
| sexton | 64 | 2.0 | 40.6% | 15.6% | 46.9% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| medium | 148 | 96 | 0.0% | 75.7% |
| nightwatch | 142 | 85 | 1.4% | 62.0% |
| lamplighter | 136 | 89 | 0.0% | 55.1% |
| psychologist | 118 | 39 | 0.8% | 66.9% |
| seer | 79 | 35 | 1.3% | 58.2% |
| warden | 67 | 58 | 0.0% | 71.6% |
| dowser | 56 | 15 | 0.0% | 64.3% |
| archivist | 53 | 23 | 7.5% | 73.6% |
| surveyor | 49 | 21 | 2.0% | 57.1% |
| clerk | 42 | 11 | 4.8% | 81.0% |
| rumormonger | 36 | 12 | 11.1% | 69.4% |
| gravedigger | 23 | 15 | 0.0% | 78.3% |
| martyr | 11 | 0 | 0.0% | 72.7% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

### 7 NPCs, bot insight 1.0, The Usual Sinners, good lies on

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| gravedigger | 148 | 54.1% | 352 | 69.6% | -15.5 (-24.9 to -6.2) **\*** |
| veteran | 86 | 73.3% | 414 | 63.3% | +10.0 (-0.5 to +20.4) |
| psychologist | 74 | 56.8% | 426 | 66.4% | -9.7 (-21.8 to +2.5) |
| archivist | 216 | 60.2% | 284 | 68.7% | -8.5 (-16.9 to -0.0) **\*** |
| rumormonger | 309 | 68.0% | 191 | 60.2% | +7.8 (-0.9 to +16.4) |
| nightwatch | 173 | 69.4% | 327 | 62.7% | +6.7 (-2.0 to +15.3) |
| warden | 91 | 69.2% | 409 | 64.1% | +5.2 (-5.4 to +15.7) |
| lamplighter | 173 | 68.2% | 327 | 63.3% | +4.9 (-3.8 to +13.6) |
| clerk | 290 | 63.1% | 210 | 67.6% | -4.5 (-12.9 to +3.9) |
| medium | 103 | 62.1% | 397 | 65.7% | -3.6 (-14.1 to +6.9) |
| surveyor | 227 | 67.0% | 273 | 63.4% | +3.6 (-4.8 to +12.0) |
| sexton | 64 | 67.2% | 436 | 64.7% | +2.5 (-9.8 to +14.9) |
| seer | 215 | 65.6% | 285 | 64.6% | +1.0 (-7.4 to +9.5) |
| martyr | 81 | 65.4% | 419 | 64.9% | +0.5 (-10.8 to +11.8) |
| dowser | 250 | 65.2% | 250 | 64.8% | +0.4 (-8.0 to +8.8) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| scion | 121 | 71.1% | 379 | 63.1% | +8.0 (-1.4 to +17.4) |
| revenant | 123 | 59.3% | 377 | 66.8% | -7.5 (-17.4 to +2.4) |
| changeling | 145 | 64.8% | 355 | 65.1% | -0.2 (-9.5 to +9.0) |
| poisoner | 111 | 64.9% | 389 | 65.0% | -0.2 (-10.2 to +9.9) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 122 | 54.1% | 378 | 68.5% | -14.4 (-24.4 to -4.4) **\*** |
| ill_omened | 129 | 74.4% | 371 | 61.7% | +12.7 (+3.7 to +21.7) **\*** |
| marked | 133 | 66.2% | 367 | 64.6% | +1.6 (-7.8 to +11.0) |
| unrequited | 116 | 64.7% | 384 | 65.1% | -0.4 (-10.4 to +9.5) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 3 night-walkers | 206 | 72.3% | 294 | 59.9% | +12.5 (+4.2 to +20.8) **\*** |
| 2 night-walkers | 191 | 57.6% | 309 | 69.6% | -12.0 (-20.7 to -3.3) **\*** |
| 4 night-walkers | 103 | 64.1% | 397 | 65.2% | -1.2 (-11.5 to +9.2) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 309 | 2.6 | 11.3% | 10.4% | 90.0% |
| clerk | 290 | 2.5 | 17.2% | 10.3% | 83.4% |
| dowser | 250 | 1.8 | 55.6% | 9.2% | 76.4% |
| surveyor | 227 | 2.6 | 10.1% | 15.0% | 97.8% |
| archivist | 216 | 2.4 | 15.3% | 14.4% | 93.5% |
| seer | 215 | 1.7 | 60.0% | 4.2% | 82.8% |
| lamplighter | 173 | 1.9 | 42.2% | 4.6% | 76.3% |
| nightwatch | 173 | 1.7 | 54.9% | 9.8% | 79.2% |
| gravedigger | 148 | 2.1 | 44.6% | 11.5% | 55.4% |
| medium | 103 | 2.1 | 34.0% | 11.7% | 61.2% |
| warden | 91 | 1.9 | 51.6% | 11.0% | 58.2% |
| veteran | 86 | 3.1 | 4.7% | 12.8% | 66.3% |
| martyr | 81 | 2.0 | 33.3% | 8.6% | 42.0% |
| psychologist | 74 | 1.9 | 43.2% | 10.8% | 67.6% |
| sexton | 64 | 2.0 | 39.1% | 12.5% | 51.6% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| nightwatch | 149 | 89 | 2.7% | 65.8% |
| lamplighter | 147 | 90 | 0.7% | 50.3% |
| medium | 143 | 92 | 0.0% | 69.9% |
| psychologist | 110 | 35 | 0.9% | 65.5% |
| warden | 85 | 67 | 0.0% | 70.6% |
| seer | 74 | 33 | 1.4% | 54.1% |
| dowser | 53 | 15 | 0.0% | 64.2% |
| archivist | 51 | 21 | 7.8% | 72.5% |
| surveyor | 44 | 20 | 2.3% | 61.4% |
| clerk | 37 | 11 | 8.1% | 67.6% |
| rumormonger | 33 | 11 | 9.1% | 72.7% |
| gravedigger | 22 | 15 | 0.0% | 81.8% |
| sexton | 14 | 1 | 0.0% | 64.3% |
| martyr | 10 | 0 | 0.0% | 90.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

### 7 NPCs, passive, The Usual Sinners

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| medium | 103 | 22.3% | 397 | 42.3% | -20.0 (-29.4 to -10.6) **\*** |
| veteran | 86 | 48.8% | 414 | 36.0% | +12.8 (+1.3 to +24.4) **\*** |
| warden | 91 | 48.4% | 409 | 35.9% | +12.4 (+1.1 to +23.7) **\*** |
| rumormonger | 309 | 42.7% | 191 | 30.9% | +11.8 (+3.3 to +20.4) **\*** |
| dowser | 250 | 44.0% | 250 | 32.4% | +11.6 (+3.1 to +20.1) **\*** |
| nightwatch | 173 | 45.7% | 327 | 34.3% | +11.4 (+2.4 to +20.4) **\*** |
| clerk | 290 | 34.5% | 210 | 43.3% | -8.9 (-17.5 to -0.2) **\*** |
| seer | 215 | 34.0% | 285 | 41.4% | -7.5 (-16.0 to +1.1) |
| martyr | 81 | 32.1% | 419 | 39.4% | -7.3 (-18.5 to +3.9) |
| lamplighter | 173 | 34.7% | 327 | 40.1% | -5.4 (-14.2 to +3.5) |
| gravedigger | 148 | 34.5% | 352 | 39.8% | -5.3 (-14.5 to +3.9) |
| archivist | 216 | 35.2% | 284 | 40.5% | -5.3 (-13.9 to +3.2) |
| psychologist | 74 | 35.1% | 426 | 38.7% | -3.6 (-15.4 to +8.2) |
| surveyor | 227 | 39.6% | 273 | 37.0% | +2.7 (-5.9 to +11.2) |
| sexton | 64 | 35.9% | 436 | 38.5% | -2.6 (-15.2 to +10.0) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| revenant | 123 | 28.5% | 377 | 41.4% | -12.9 (-22.3 to -3.5) **\*** |
| scion | 121 | 46.3% | 379 | 35.6% | +10.7 (+0.6 to +20.8) **\*** |
| changeling | 145 | 45.5% | 355 | 35.2% | +10.3 (+0.8 to +19.8) **\*** |
| poisoner | 111 | 30.6% | 389 | 40.4% | -9.7 (-19.6 to +0.1) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 122 | 23.0% | 378 | 43.1% | -20.2 (-29.1 to -11.2) **\*** |
| unrequited | 116 | 48.3% | 384 | 35.2% | +13.1 (+2.8 to +23.4) **\*** |
| ill_omened | 129 | 45.7% | 371 | 35.6% | +10.2 (+0.3 to +20.0) **\*** |
| marked | 133 | 36.1% | 367 | 39.0% | -2.9 (-12.4 to +6.7) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 4 night-walkers | 103 | 44.7% | 397 | 36.5% | +8.1 (-2.6 to +18.8) |
| 2 night-walkers | 191 | 34.6% | 309 | 40.5% | -5.9 (-14.6 to +2.8) |
| 3 night-walkers | 206 | 38.3% | 294 | 38.1% | +0.3 (-8.4 to +8.9) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 309 | 2.8 | 18.4% | 14.6% | 90.3% |
| clerk | 290 | 3.0 | 17.9% | 20.0% | 86.2% |
| dowser | 250 | 2.0 | 58.4% | 10.8% | 78.0% |
| surveyor | 227 | 3.0 | 13.7% | 22.5% | 96.9% |
| archivist | 216 | 3.1 | 16.2% | 18.5% | 97.2% |
| seer | 215 | 1.8 | 65.1% | 9.3% | 82.8% |
| nightwatch | 173 | 2.0 | 55.5% | 8.1% | 86.1% |
| lamplighter | 173 | 2.2 | 48.6% | 6.4% | 76.3% |
| gravedigger | 148 | 2.0 | 52.7% | 14.2% | 47.3% |
| medium | 103 | 2.4 | 37.9% | 13.6% | 64.1% |
| warden | 91 | 2.3 | 46.2% | 6.6% | 47.3% |
| veteran | 86 | 3.2 | 11.6% | 17.4% | 79.1% |
| martyr | 81 | 2.3 | 37.0% | 7.4% | 37.0% |
| psychologist | 74 | 2.3 | 48.6% | 13.5% | 59.5% |
| sexton | 64 | 2.2 | 39.1% | 10.9% | 42.2% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| medium | 159 | 97 | 0.6% | 46.5% |
| nightwatch | 139 | 85 | 0.0% | 40.3% |
| lamplighter | 135 | 88 | 0.0% | 38.5% |
| psychologist | 118 | 39 | 0.0% | 52.5% |
| seer | 82 | 36 | 3.7% | 39.0% |
| warden | 71 | 56 | 0.0% | 47.9% |
| dowser | 57 | 15 | 1.8% | 43.9% |
| archivist | 52 | 23 | 3.8% | 50.0% |
| surveyor | 51 | 21 | 5.9% | 49.0% |
| clerk | 42 | 11 | 7.1% | 54.8% |
| rumormonger | 32 | 12 | 0.0% | 50.0% |
| gravedigger | 21 | 15 | 0.0% | 57.1% |
| martyr | 10 | 0 | 0.0% | 100.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| demon + dowser | 250 | 44.0% | 250 | 32.4% | +11.6 (+3.1 to +20.1) |

### 7 NPCs, passive, The Usual Sinners, good lies on

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| medium | 103 | 25.2% | 397 | 41.3% | -16.1 (-25.8 to -6.4) **\*** |
| nightwatch | 173 | 47.4% | 327 | 33.0% | +14.4 (+5.4 to +23.4) **\*** |
| clerk | 290 | 33.1% | 210 | 44.8% | -11.7 (-20.3 to -3.0) **\*** |
| rumormonger | 309 | 42.4% | 191 | 30.9% | +11.5 (+2.9 to +20.1) **\*** |
| dowser | 250 | 42.4% | 250 | 33.6% | +8.8 (+0.3 to +17.3) **\*** |
| martyr | 81 | 30.9% | 419 | 39.4% | -8.5 (-19.6 to +2.6) |
| veteran | 86 | 44.2% | 414 | 36.7% | +7.5 (-4.0 to +18.9) |
| warden | 91 | 44.0% | 409 | 36.7% | +7.3 (-3.9 to +18.5) |
| lamplighter | 173 | 33.5% | 327 | 40.4% | -6.8 (-15.7 to +2.0) |
| gravedigger | 148 | 33.8% | 352 | 39.8% | -6.0 (-15.2 to +3.2) |
| sexton | 64 | 42.2% | 436 | 37.4% | +4.8 (-8.1 to +17.7) |
| seer | 215 | 36.3% | 285 | 39.3% | -3.0 (-11.6 to +5.6) |
| archivist | 216 | 36.6% | 284 | 39.1% | -2.5 (-11.1 to +6.1) |
| psychologist | 74 | 36.5% | 426 | 38.3% | -1.8 (-13.7 to +10.1) |
| surveyor | 227 | 38.3% | 273 | 37.7% | +0.6 (-8.0 to +9.1) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling | 145 | 49.0% | 355 | 33.5% | +15.4 (+5.9 to +24.9) **\*** |
| poisoner | 111 | 27.9% | 389 | 40.9% | -12.9 (-22.6 to -3.3) **\*** |
| revenant | 123 | 29.3% | 377 | 40.8% | -11.6 (-21.0 to -2.1) **\*** |
| scion | 121 | 43.0% | 379 | 36.4% | +6.6 (-3.5 to +16.6) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 122 | 27.0% | 378 | 41.5% | -14.5 (-23.8 to -5.2) **\*** |
| unrequited | 116 | 47.4% | 384 | 35.2% | +12.3 (+2.0 to +22.5) **\*** |
| ill_omened | 129 | 45.0% | 371 | 35.6% | +9.4 (-0.5 to +19.3) |
| marked | 133 | 33.1% | 367 | 39.8% | -6.7 (-16.1 to +2.7) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 2 night-walkers | 191 | 32.5% | 309 | 41.4% | -9.0 (-17.6 to -0.3) **\*** |
| 4 night-walkers | 103 | 43.7% | 397 | 36.5% | +7.2 (-3.5 to +17.9) |
| 3 night-walkers | 206 | 40.3% | 294 | 36.4% | +3.9 (-4.8 to +12.6) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 309 | 2.7 | 19.1% | 12.3% | 89.0% |
| clerk | 290 | 3.0 | 20.0% | 22.8% | 86.2% |
| dowser | 250 | 2.1 | 58.4% | 12.4% | 79.6% |
| surveyor | 227 | 3.1 | 11.9% | 24.7% | 97.4% |
| archivist | 216 | 3.0 | 16.2% | 19.0% | 96.8% |
| seer | 215 | 1.9 | 65.1% | 8.4% | 81.9% |
| nightwatch | 173 | 2.0 | 60.1% | 9.8% | 86.1% |
| lamplighter | 173 | 2.1 | 48.0% | 4.6% | 74.6% |
| gravedigger | 148 | 2.1 | 48.6% | 12.8% | 56.1% |
| medium | 103 | 2.4 | 35.9% | 10.7% | 66.0% |
| warden | 91 | 2.2 | 47.3% | 5.5% | 50.5% |
| veteran | 86 | 3.4 | 10.5% | 23.3% | 82.6% |
| martyr | 81 | 2.3 | 42.0% | 8.6% | 40.7% |
| psychologist | 74 | 2.3 | 45.9% | 16.2% | 63.5% |
| sexton | 64 | 2.2 | 37.5% | 10.9% | 46.9% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| nightwatch | 154 | 91 | 0.0% | 39.6% |
| lamplighter | 150 | 94 | 1.3% | 40.0% |
| medium | 139 | 85 | 0.0% | 47.5% |
| warden | 117 | 86 | 0.9% | 55.6% |
| psychologist | 101 | 31 | 1.0% | 47.5% |
| seer | 70 | 31 | 4.3% | 35.7% |
| dowser | 47 | 10 | 2.1% | 29.8% |
| archivist | 45 | 17 | 4.4% | 44.4% |
| surveyor | 44 | 17 | 6.8% | 40.9% |
| clerk | 33 | 8 | 9.1% | 63.6% |
| rumormonger | 28 | 10 | 3.6% | 57.1% |
| gravedigger | 18 | 12 | 0.0% | 61.1% |
| sexton | 18 | 6 | 0.0% | 61.1% |
| martyr | 11 | 0 | 0.0% | 81.8% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| clerk + demon | 290 | 33.1% | 210 | 44.8% | -11.7 (-20.3 to -3.0) |

### 10 NPCs, bot insight 1.0, The Usual Sinners

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| medium | 240 | 58.8% | 260 | 71.5% | -12.8 (-21.1 to -4.5) **\*** |
| psychologist | 213 | 60.6% | 287 | 69.0% | -8.4 (-16.9 to +0.0) |
| lamplighter | 244 | 68.9% | 256 | 62.1% | +6.7 (-1.6 to +15.1) |
| veteran | 173 | 69.4% | 327 | 63.3% | +6.1 (-2.6 to +14.7) |
| nightwatch | 252 | 68.3% | 248 | 62.5% | +5.8 (-2.6 to +14.1) |
| rumormonger | 290 | 63.1% | 210 | 68.6% | -5.5 (-13.9 to +2.9) |
| seer | 278 | 67.3% | 222 | 63.1% | +4.2 (-4.2 to +12.6) |
| surveyor | 274 | 66.8% | 226 | 63.7% | +3.1 (-5.3 to +11.5) |
| sexton | 177 | 67.2% | 323 | 64.4% | +2.8 (-5.8 to +11.5) |
| clerk | 302 | 66.2% | 198 | 64.1% | +2.1 (-6.5 to +10.6) |
| martyr | 156 | 64.1% | 344 | 66.0% | -1.9 (-10.9 to +7.2) |
| gravedigger | 201 | 64.7% | 299 | 65.9% | -1.2 (-9.7 to +7.3) |
| archivist | 260 | 65.0% | 240 | 65.8% | -0.8 (-9.2 to +7.5) |
| dowser | 275 | 65.5% | 225 | 65.3% | +0.1 (-8.3 to +8.5) |
| warden | 165 | 65.5% | 335 | 65.4% | +0.1 (-8.8 to +8.9) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling | 262 | 67.6% | 238 | 63.0% | +4.5 (-3.8 to +12.9) |
| revenant | 258 | 64.0% | 242 | 66.9% | -3.0 (-11.3 to +5.3) |
| poisoner | 240 | 65.0% | 260 | 65.8% | -0.8 (-9.1 to +7.6) |
| scion | 240 | 65.0% | 260 | 65.8% | -0.8 (-9.1 to +7.6) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| unrequited | 126 | 57.9% | 374 | 67.9% | -10.0 (-19.8 to -0.1) **\*** |
| marked | 127 | 69.3% | 373 | 64.1% | +5.2 (-4.2 to +14.6) |
| ill_omened | 112 | 68.8% | 388 | 64.4% | +4.3 (-5.5 to +14.1) |
| delusional | 135 | 65.9% | 365 | 65.2% | +0.7 (-8.6 to +10.1) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 3 night-walkers | 128 | 68.8% | 372 | 64.2% | +4.5 (-4.9 to +13.9) |
| 4 night-walkers | 215 | 63.7% | 285 | 66.7% | -2.9 (-11.4 to +5.5) |
| 5 night-walkers | 157 | 65.0% | 343 | 65.6% | -0.6 (-9.6 to +8.4) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 302 | 3.3 | 11.3% | 15.9% | 84.4% |
| rumormonger | 290 | 3.4 | 10.3% | 11.7% | 90.0% |
| seer | 278 | 2.5 | 33.5% | 8.6% | 74.1% |
| dowser | 275 | 2.5 | 40.4% | 6.2% | 69.1% |
| surveyor | 274 | 3.7 | 6.9% | 12.8% | 96.7% |
| archivist | 260 | 3.5 | 8.5% | 18.5% | 95.4% |
| nightwatch | 252 | 2.4 | 43.3% | 6.0% | 76.2% |
| lamplighter | 244 | 2.5 | 33.2% | 4.1% | 70.5% |
| medium | 240 | 2.9 | 26.2% | 21.7% | 64.6% |
| psychologist | 213 | 2.6 | 30.0% | 7.5% | 76.5% |
| gravedigger | 201 | 2.6 | 28.9% | 9.5% | 60.7% |
| sexton | 177 | 2.6 | 28.8% | 15.3% | 54.2% |
| veteran | 173 | 3.7 | 5.2% | 9.8% | 62.4% |
| warden | 165 | 2.6 | 32.7% | 11.5% | 57.0% |
| martyr | 156 | 2.9 | 17.3% | 14.1% | 58.3% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| lamplighter | 157 | 78 | 0.0% | 47.8% |
| psychologist | 149 | 39 | 1.3% | 74.5% |
| nightwatch | 144 | 73 | 0.0% | 47.2% |
| medium | 143 | 74 | 0.0% | 74.1% |
| archivist | 110 | 32 | 7.3% | 76.4% |
| seer | 104 | 23 | 2.9% | 71.2% |
| dowser | 102 | 23 | 0.0% | 71.6% |
| surveyor | 101 | 27 | 5.0% | 70.3% |
| rumormonger | 95 | 24 | 1.1% | 67.4% |
| clerk | 94 | 26 | 4.3% | 75.5% |
| gravedigger | 90 | 22 | 0.0% | 77.8% |
| warden | 76 | 58 | 0.0% | 76.3% |
| martyr | 28 | 0 | 0.0% | 67.9% |
| sexton | 17 | 0 | 11.8% | 76.5% |
| veteran | 17 | 0 | 0.0% | 70.6% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| demon + medium | 240 | 58.8% | 260 | 71.5% | -12.8 (-21.1 to -4.5) |

### 10 NPCs, bot insight 1.0, The Usual Sinners, good lies on

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| sexton | 177 | 76.3% | 323 | 60.4% | +15.9 (+7.7 to +24.1) **\*** |
| medium | 240 | 60.0% | 260 | 71.5% | -11.5 (-19.8 to -3.3) **\*** |
| veteran | 173 | 71.7% | 327 | 63.0% | +8.7 (+0.2 to +17.2) **\*** |
| martyr | 156 | 60.3% | 344 | 68.6% | -8.3 (-17.5 to +0.8) |
| nightwatch | 252 | 69.4% | 248 | 62.5% | +6.9 (-1.3 to +15.2) |
| psychologist | 213 | 62.4% | 287 | 68.6% | -6.2 (-14.6 to +2.2) |
| dowser | 275 | 64.0% | 225 | 68.4% | -4.4 (-12.8 to +3.9) |
| warden | 165 | 63.0% | 335 | 67.5% | -4.4 (-13.3 to +4.5) |
| lamplighter | 244 | 68.0% | 256 | 64.1% | +4.0 (-4.3 to +12.3) |
| seer | 278 | 67.6% | 222 | 64.0% | +3.7 (-4.7 to +12.0) |
| gravedigger | 201 | 64.2% | 299 | 67.2% | -3.0 (-11.5 to +5.5) |
| clerk | 302 | 66.9% | 198 | 64.6% | +2.2 (-6.3 to +10.8) |
| archivist | 260 | 65.0% | 240 | 67.1% | -2.1 (-10.4 to +6.2) |
| rumormonger | 290 | 65.5% | 210 | 66.7% | -1.1 (-9.6 to +7.3) |
| surveyor | 274 | 66.1% | 226 | 65.9% | +0.1 (-8.2 to +8.5) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| poisoner | 240 | 68.8% | 260 | 63.5% | +5.3 (-3.0 to +13.6) |
| revenant | 258 | 63.6% | 242 | 68.6% | -5.0 (-13.3 to +3.3) |
| scion | 240 | 65.8% | 260 | 66.2% | -0.3 (-8.6 to +8.0) |
| changeling | 262 | 66.0% | 238 | 66.0% | +0.1 (-8.3 to +8.4) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| ill_omened | 112 | 74.1% | 388 | 63.7% | +10.4 (+1.0 to +19.9) **\*** |
| delusional | 135 | 58.5% | 365 | 68.8% | -10.2 (-19.8 to -0.7) **\*** |
| marked | 127 | 70.9% | 373 | 64.3% | +6.5 (-2.8 to +15.8) |
| unrequited | 126 | 61.9% | 374 | 67.4% | -5.5 (-15.2 to +4.2) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 4 night-walkers | 215 | 60.9% | 285 | 69.8% | -8.9 (-17.3 to -0.5) **\*** |
| 3 night-walkers | 128 | 71.9% | 372 | 64.0% | +7.9 (-1.3 to +17.1) |
| 5 night-walkers | 157 | 68.2% | 343 | 65.0% | +3.1 (-5.7 to +12.0) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 302 | 3.2 | 10.9% | 15.2% | 85.4% |
| rumormonger | 290 | 3.2 | 13.1% | 10.0% | 87.2% |
| seer | 278 | 2.5 | 34.5% | 7.6% | 72.3% |
| dowser | 275 | 2.4 | 37.1% | 7.6% | 70.5% |
| surveyor | 274 | 3.7 | 5.5% | 15.0% | 95.6% |
| archivist | 260 | 3.5 | 7.7% | 18.1% | 94.2% |
| nightwatch | 252 | 2.2 | 46.4% | 8.7% | 77.4% |
| lamplighter | 244 | 2.5 | 34.8% | 6.1% | 68.9% |
| medium | 240 | 2.9 | 24.2% | 20.4% | 63.3% |
| psychologist | 213 | 2.6 | 33.3% | 10.8% | 74.6% |
| gravedigger | 201 | 2.7 | 29.9% | 10.4% | 62.2% |
| sexton | 177 | 2.6 | 27.7% | 8.5% | 59.3% |
| veteran | 173 | 3.9 | 4.0% | 9.8% | 67.1% |
| warden | 165 | 2.8 | 28.5% | 12.1% | 60.0% |
| martyr | 156 | 2.8 | 17.9% | 10.9% | 52.6% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| lamplighter | 177 | 85 | 1.1% | 50.3% |
| nightwatch | 159 | 80 | 1.9% | 58.5% |
| psychologist | 136 | 33 | 0.7% | 69.9% |
| medium | 134 | 68 | 0.0% | 75.4% |
| warden | 115 | 81 | 3.5% | 80.0% |
| surveyor | 95 | 23 | 5.3% | 65.3% |
| seer | 95 | 19 | 3.2% | 69.5% |
| archivist | 94 | 26 | 7.4% | 67.0% |
| clerk | 87 | 23 | 8.0% | 71.3% |
| dowser | 87 | 18 | 0.0% | 75.9% |
| rumormonger | 84 | 21 | 1.2% | 72.6% |
| gravedigger | 74 | 13 | 0.0% | 71.6% |
| sexton | 37 | 10 | 10.8% | 75.7% |
| martyr | 29 | 0 | 0.0% | 72.4% |
| veteran | 19 | 0 | 0.0% | 57.9% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| demon + medium | 240 | 60.0% | 260 | 71.5% | -11.5 (-19.8 to -3.3) |

### 10 NPCs, passive, The Usual Sinners

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| medium | 240 | 29.2% | 260 | 43.5% | -14.3 (-22.6 to -6.0) **\*** |
| rumormonger | 290 | 39.3% | 210 | 32.9% | +6.5 (-2.0 to +14.9) |
| nightwatch | 252 | 39.7% | 248 | 33.5% | +6.2 (-2.2 to +14.6) |
| surveyor | 274 | 33.9% | 226 | 39.8% | -5.9 (-14.4 to +2.6) |
| archivist | 260 | 39.2% | 240 | 33.8% | +5.5 (-2.9 to +13.9) |
| warden | 165 | 33.3% | 335 | 38.2% | -4.9 (-13.8 to +4.0) |
| sexton | 177 | 39.5% | 323 | 35.0% | +4.6 (-4.3 to +13.4) |
| gravedigger | 201 | 34.8% | 299 | 37.8% | -3.0 (-11.5 to +5.6) |
| clerk | 302 | 35.4% | 198 | 38.4% | -3.0 (-11.6 to +5.7) |
| veteran | 173 | 38.2% | 327 | 35.8% | +2.4 (-6.5 to +11.3) |
| lamplighter | 244 | 37.7% | 256 | 35.5% | +2.2 (-6.3 to +10.6) |
| seer | 278 | 37.4% | 222 | 35.6% | +1.8 (-6.7 to +10.3) |
| dowser | 275 | 37.1% | 225 | 36.0% | +1.1 (-7.4 to +9.6) |
| martyr | 156 | 37.2% | 344 | 36.3% | +0.8 (-8.3 to +10.0) |
| psychologist | 213 | 36.6% | 287 | 36.6% | +0.0 (-8.5 to +8.6) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| revenant | 258 | 30.2% | 242 | 43.4% | -13.2 (-21.5 to -4.8) **\*** |
| scion | 240 | 39.6% | 260 | 33.8% | +5.7 (-2.7 to +14.2) |
| changeling | 262 | 39.3% | 238 | 33.6% | +5.7 (-2.7 to +14.1) |
| poisoner | 240 | 37.5% | 260 | 35.8% | +1.7 (-6.7 to +10.2) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| ill_omened | 112 | 44.6% | 388 | 34.3% | +10.4 (+0.0 to +20.7) **\*** |
| delusional | 135 | 29.6% | 365 | 39.2% | -9.5 (-18.7 to -0.4) **\*** |
| unrequited | 126 | 38.1% | 374 | 36.1% | +2.0 (-7.8 to +11.8) |
| marked | 127 | 35.4% | 373 | 37.0% | -1.6 (-11.2 to +8.1) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 4 night-walkers | 215 | 31.6% | 285 | 40.4% | -8.7 (-17.2 to -0.3) **\*** |
| 3 night-walkers | 128 | 41.4% | 372 | 34.9% | +6.5 (-3.4 to +16.3) |
| 5 night-walkers | 157 | 39.5% | 343 | 35.3% | +4.2 (-5.0 to +13.4) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 302 | 3.8 | 13.6% | 27.2% | 82.8% |
| rumormonger | 290 | 3.8 | 7.9% | 18.3% | 91.7% |
| seer | 278 | 2.8 | 31.7% | 13.7% | 78.8% |
| dowser | 275 | 2.5 | 46.2% | 11.3% | 71.3% |
| surveyor | 274 | 4.2 | 5.8% | 22.6% | 97.1% |
| archivist | 260 | 3.9 | 10.0% | 21.9% | 94.2% |
| nightwatch | 252 | 2.5 | 44.4% | 8.7% | 74.6% |
| lamplighter | 244 | 2.8 | 34.8% | 4.5% | 73.0% |
| medium | 240 | 3.1 | 24.6% | 25.4% | 66.2% |
| psychologist | 213 | 2.8 | 35.7% | 13.1% | 77.0% |
| gravedigger | 201 | 2.7 | 39.3% | 10.0% | 51.7% |
| sexton | 177 | 3.0 | 31.6% | 15.8% | 53.1% |
| veteran | 173 | 4.3 | 4.0% | 26.0% | 82.1% |
| warden | 165 | 2.8 | 33.9% | 15.2% | 59.4% |
| martyr | 156 | 3.1 | 21.8% | 15.4% | 55.8% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| lamplighter | 157 | 77 | 0.0% | 37.6% |
| medium | 153 | 74 | 0.7% | 60.1% |
| psychologist | 150 | 38 | 2.0% | 54.0% |
| nightwatch | 148 | 73 | 1.4% | 38.5% |
| archivist | 113 | 32 | 5.3% | 51.3% |
| dowser | 107 | 23 | 3.7% | 57.0% |
| surveyor | 102 | 27 | 6.9% | 50.0% |
| seer | 98 | 22 | 2.0% | 59.2% |
| rumormonger | 94 | 24 | 1.1% | 55.3% |
| clerk | 92 | 26 | 4.3% | 59.8% |
| gravedigger | 87 | 22 | 0.0% | 71.3% |
| warden | 85 | 61 | 0.0% | 47.1% |
| martyr | 26 | 0 | 0.0% | 46.2% |
| veteran | 23 | 0 | 0.0% | 73.9% |
| sexton | 14 | 0 | 0.0% | 85.7% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| demon + medium | 240 | 29.2% | 260 | 43.5% | -14.3 (-22.6 to -6.0) |
| demon + revenant | 258 | 30.2% | 242 | 43.4% | -13.2 (-21.5 to -4.8) |

### 10 NPCs, passive, The Usual Sinners, good lies on

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| medium | 240 | 28.3% | 260 | 47.3% | -19.0 (-27.3 to -10.6) **\*** |
| nightwatch | 252 | 44.0% | 248 | 32.3% | +11.8 (+3.3 to +20.2) **\*** |
| rumormonger | 290 | 42.8% | 210 | 31.9% | +10.9 (+2.4 to +19.3) **\*** |
| martyr | 156 | 31.4% | 344 | 41.3% | -9.9 (-18.8 to -0.9) **\*** |
| sexton | 177 | 42.4% | 323 | 35.9% | +6.5 (-2.5 to +15.4) |
| dowser | 275 | 40.7% | 225 | 35.1% | +5.6 (-2.9 to +14.1) |
| gravedigger | 201 | 35.3% | 299 | 40.1% | -4.8 (-13.4 to +3.8) |
| surveyor | 274 | 36.1% | 226 | 40.7% | -4.6 (-13.1 to +4.0) |
| seer | 278 | 39.6% | 222 | 36.5% | +3.1 (-5.5 to +11.6) |
| warden | 165 | 36.4% | 335 | 39.1% | -2.7 (-11.8 to +6.3) |
| lamplighter | 244 | 39.3% | 256 | 37.1% | +2.2 (-6.3 to +10.8) |
| archivist | 260 | 39.2% | 240 | 37.1% | +2.1 (-6.4 to +10.7) |
| clerk | 302 | 37.4% | 198 | 39.4% | -2.0 (-10.7 to +6.7) |
| veteran | 173 | 37.6% | 327 | 38.5% | -1.0 (-9.9 to +8.0) |
| psychologist | 213 | 38.5% | 287 | 38.0% | +0.5 (-8.1 to +9.1) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| revenant | 258 | 31.8% | 242 | 45.0% | -13.3 (-21.7 to -4.8) **\*** |
| scion | 240 | 43.3% | 260 | 33.5% | +9.9 (+1.4 to +18.4) **\*** |
| poisoner | 240 | 39.6% | 260 | 36.9% | +2.7 (-5.9 to +11.2) |
| changeling | 262 | 38.5% | 238 | 37.8% | +0.7 (-7.8 to +9.3) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| ill_omened | 112 | 47.3% | 388 | 35.6% | +11.8 (+1.4 to +22.2) **\*** |
| delusional | 135 | 31.1% | 365 | 40.8% | -9.7 (-19.0 to -0.4) **\*** |
| marked | 127 | 33.1% | 373 | 39.9% | -6.9 (-16.4 to +2.7) |
| unrequited | 126 | 42.9% | 374 | 36.6% | +6.2 (-3.7 to +16.2) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 5 night-walkers | 157 | 38.9% | 343 | 37.9% | +1.0 (-8.2 to +10.1) |
| 4 night-walkers | 215 | 37.7% | 285 | 38.6% | -0.9 (-9.5 to +7.7) |
| 3 night-walkers | 128 | 38.3% | 372 | 38.2% | +0.1 (-9.7 to +9.9) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 302 | 3.7 | 13.6% | 22.8% | 82.1% |
| rumormonger | 290 | 3.9 | 8.3% | 21.7% | 91.0% |
| seer | 278 | 2.7 | 34.9% | 10.4% | 78.4% |
| dowser | 275 | 2.6 | 44.4% | 13.1% | 72.4% |
| surveyor | 274 | 4.2 | 5.1% | 21.2% | 96.7% |
| archivist | 260 | 3.9 | 10.4% | 25.0% | 94.2% |
| nightwatch | 252 | 2.4 | 46.0% | 6.7% | 73.4% |
| lamplighter | 244 | 2.7 | 34.0% | 6.6% | 73.4% |
| medium | 240 | 3.1 | 26.7% | 24.6% | 67.1% |
| psychologist | 213 | 2.8 | 32.9% | 11.3% | 77.5% |
| gravedigger | 201 | 2.6 | 35.8% | 13.9% | 55.2% |
| sexton | 177 | 3.0 | 30.5% | 13.6% | 52.0% |
| veteran | 173 | 4.3 | 5.2% | 25.4% | 80.9% |
| warden | 165 | 2.7 | 32.7% | 14.5% | 60.0% |
| martyr | 156 | 3.3 | 23.1% | 16.0% | 59.0% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| lamplighter | 192 | 88 | 1.6% | 40.1% |
| nightwatch | 177 | 86 | 2.3% | 42.4% |
| warden | 154 | 110 | 3.9% | 51.9% |
| psychologist | 126 | 26 | 2.4% | 56.3% |
| medium | 126 | 54 | 0.8% | 55.6% |
| archivist | 96 | 25 | 6.2% | 58.3% |
| dowser | 90 | 15 | 4.4% | 61.1% |
| surveyor | 84 | 18 | 7.1% | 57.1% |
| rumormonger | 81 | 18 | 4.9% | 55.6% |
| gravedigger | 80 | 17 | 0.0% | 65.0% |
| seer | 80 | 15 | 2.5% | 45.0% |
| clerk | 76 | 15 | 3.9% | 56.6% |
| sexton | 32 | 9 | 12.5% | 65.6% |
| veteran | 25 | 0 | 4.0% | 72.0% |
| martyr | 22 | 0 | 4.5% | 59.1% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| demon + medium | 240 | 28.3% | 260 | 47.3% | -19.0 (-27.3 to -10.6) |
| demon + revenant | 258 | 31.8% | 242 | 45.0% | -13.3 (-21.7 to -4.8) |
| demon + nightwatch | 252 | 44.0% | 248 | 32.3% | +11.8 (+3.3 to +20.2) |
| demon + rumormonger | 290 | 42.8% | 210 | 31.9% | +10.9 (+2.4 to +19.3) |

## Counters: evil's bluffs and Minions against the good roles dealt

Each size and player, with every Storyteller setting and build pooled. A deal played more than once counts once, as the average of its games. Pairs need 30 deals on each side. Listed: under a 1% chance of a gap this big if the pair did nothing, and for a bluff, as clearly apart from what the role does to evil's other bluffs. **\***: it holds up against the number of pairs compared (about 1 marked pair in 10 would be chance). An unmarked pair is a lead to check, not a finding. Every pair is in the summary JSON.

### 7 NPCs, bot insight 1.0, The Usual Sinners

500 games of 500 deals.

**Evil's public bluff against a good role dealt: the bluffer hanged**

43 pairs compared; 0 listed, where chance alone would list about 0.4 at most; 0 marked.

**Evil's public bluff against a good role dealt: good won**

43 pairs compared; 1 listed, where chance alone would list about 0.4 at most; 1 marked.

| Bluff | Good role | Good won with it (deals) | Without it (deals) | Difference (95% CI) | The role's difference over other bluffs |
|---|---|---|---|---|---|
| lamplighter | gravedigger | 34.1% (41) | 71.3% (94) | -37.1 (-54.1 to -20.2) **\*** | -5.5 |

**Minion against a good role dealt: good won**

37 pairs compared; 0 listed, where chance alone would list about 0.4 at most; 0 marked.

### 7 NPCs, bot insight 1.0, The Usual Sinners, good lies on

500 games of 500 deals.

**Evil's public bluff against a good role dealt: the bluffer hanged**

46 pairs compared; 0 listed, where chance alone would list about 0.5 at most; 0 marked.

**Evil's public bluff against a good role dealt: good won**

46 pairs compared; 0 listed, where chance alone would list about 0.5 at most; 0 marked.

**Minion against a good role dealt: good won**

37 pairs compared; 0 listed, where chance alone would list about 0.4 at most; 0 marked.

### 7 NPCs, passive, The Usual Sinners

500 games of 500 deals.

**Evil's public bluff against a good role dealt: the bluffer hanged**

46 pairs compared; 0 listed, where chance alone would list about 0.5 at most; 0 marked.

**Evil's public bluff against a good role dealt: good won**

46 pairs compared; 0 listed, where chance alone would list about 0.5 at most; 0 marked.

**Minion against a good role dealt: good won**

37 pairs compared; 1 listed, where chance alone would list about 0.4 at most; 0 marked.

| Minion | Good role | Both dealt (deals) | Expected from each apart | Difference (95% CI) | Role alone (deals) | Minion alone (deals) |
|---|---|---|---|---|---|---|
| revenant | nightwatch | 47.9% (48) | 21.1% | +26.8 (+6.7 to +46.9) | 44.8% (125) | 16.0% (75) |

### 7 NPCs, passive, The Usual Sinners, good lies on

500 games of 500 deals.

**Evil's public bluff against a good role dealt: the bluffer hanged**

47 pairs compared; 0 listed, where chance alone would list about 0.5 at most; 0 marked.

**Evil's public bluff against a good role dealt: good won**

47 pairs compared; 0 listed, where chance alone would list about 0.5 at most; 0 marked.

**Minion against a good role dealt: good won**

37 pairs compared; 2 listed, where chance alone would list about 0.4 at most; 0 marked.

| Minion | Good role | Both dealt (deals) | Expected from each apart | Difference (95% CI) | Role alone (deals) | Minion alone (deals) |
|---|---|---|---|---|---|---|
| revenant | seer | 40.0% (50) | 11.8% | +28.2 (+8.3 to +48.1) | 35.2% (165) | 21.9% (73) |
| revenant | dowser | 23.3% (60) | 50.2% | -26.9 (-46.4 to -7.3) | 48.4% (190) | 34.9% (63) |

### 10 NPCs, bot insight 1.0, The Usual Sinners

500 games of 500 deals.

**Evil's public bluff against a good role dealt: the bluffer hanged**

150 pairs compared; 1 listed, where chance alone would list about 1.5 at most; 0 marked.

| Bluff | Good role | Hanged with it (deals) | Without it (deals) | Difference (95% CI) | The role's difference over other bluffs |
|---|---|---|---|---|---|
| rumormonger | dowser | 52.4% (42) | 79.2% (53) | -26.9 (-45.3 to -8.5) | +5.5 |

**Evil's public bluff against a good role dealt: good won**

150 pairs compared; 1 listed, where chance alone would list about 1.5 at most; 0 marked.

| Bluff | Good role | Good won with it (deals) | Without it (deals) | Difference (95% CI) | The role's difference over other bluffs |
|---|---|---|---|---|---|
| surveyor | warden | 81.2% (32) | 53.6% (69) | +27.6 (+7.9 to +47.4) | -1.6 |

**Minion against a good role dealt: good won**

60 pairs compared; 0 listed, where chance alone would list about 0.6 at most; 0 marked.

### 10 NPCs, bot insight 1.0, The Usual Sinners, good lies on

500 games of 500 deals.

**Evil's public bluff against a good role dealt: the bluffer hanged**

138 pairs compared; 0 listed, where chance alone would list about 1.4 at most; 0 marked.

**Evil's public bluff against a good role dealt: good won**

138 pairs compared; 0 listed, where chance alone would list about 1.4 at most; 0 marked.

**Minion against a good role dealt: good won**

60 pairs compared; 0 listed, where chance alone would list about 0.6 at most; 0 marked.

### 10 NPCs, passive, The Usual Sinners

500 games of 500 deals.

**Evil's public bluff against a good role dealt: the bluffer hanged**

154 pairs compared; 1 listed, where chance alone would list about 1.5 at most; 0 marked.

| Bluff | Good role | Hanged with it (deals) | Without it (deals) | Difference (95% CI) | The role's difference over other bluffs |
|---|---|---|---|---|---|
| rumormonger | dowser | 39.0% (41) | 67.9% (53) | -28.9 (-48.5 to -9.3) | +4.8 |

**Evil's public bluff against a good role dealt: good won**

154 pairs compared; 0 listed, where chance alone would list about 1.5 at most; 0 marked.

**Minion against a good role dealt: good won**

60 pairs compared; 0 listed, where chance alone would list about 0.6 at most; 0 marked.

### 10 NPCs, passive, The Usual Sinners, good lies on

500 games of 500 deals.

**Evil's public bluff against a good role dealt: the bluffer hanged**

139 pairs compared; 1 listed, where chance alone would list about 1.4 at most; 1 marked.

| Bluff | Good role | Hanged with it (deals) | Without it (deals) | Difference (95% CI) | The role's difference over other bluffs |
|---|---|---|---|---|---|
| archivist | dowser | 72.4% (58) | 36.8% (38) | +35.6 (+16.5 to +54.6) **\*** | +3.1 |

**Evil's public bluff against a good role dealt: good won**

139 pairs compared; 0 listed, where chance alone would list about 1.4 at most; 0 marked.

**Minion against a good role dealt: good won**

60 pairs compared; 0 listed, where chance alone would list about 0.6 at most; 0 marked.

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|
| 7 | 7 NPCs, bot insight 1.0, The Usual Sinners | 500 | 183 (36.6%) | 47 (9.4%) | 144 | 126 |
| 7 | 7 NPCs, bot insight 1.0, The Usual Sinners, good lies on | 500 | 182 (36.4%) | 47 (9.4%) | 143 | 128 |
| 10 | 10 NPCs, bot insight 1.0, The Usual Sinners | 500 | 185 (37.0%) | 41 (8.2%) | 142 | 132 |
| 10 | 10 NPCs, bot insight 1.0, The Usual Sinners, good lies on | 500 | 187 (37.4%) | 48 (9.6%) | 143 | 122 |

## Good lies on and off

Games played both ways: the same seed, size, script and player.

| Cell | Paired games | Good wins, off | Good wins, on | Good wins only when off | Good wins only when on |
|---|---|---|---|---|---|
| 7 NPCs, bot insight 1.0, The Usual Sinners, good lies on | 500 | 327 (65.4%) | 325 (65.0%) | 45 | 43 |
| 7 NPCs, passive, The Usual Sinners, good lies on | 500 | 191 (38.2%) | 190 (38.0%) | 42 | 41 |
| 10 NPCs, bot insight 1.0, The Usual Sinners, good lies on | 500 | 327 (65.4%) | 330 (66.0%) | 55 | 58 |
| 10 NPCs, passive, The Usual Sinners, good lies on | 500 | 183 (36.6%) | 191 (38.2%) | 45 | 53 |

### 7 NPCs, bot insight 1.0, The Usual Sinners, good lies on

Good people who lied: 106, in 100 of 500 games. Of them: 2 told a made-up reading, 78 took it back, 37 hanged, 47 killed at night.

| Gift claimed before the town | Falsely, by someone good | Falsely, by someone evil | Truly |
|---|---|---|---|
| veteran | 22 | 5 | 57 |
| clerk | 18 | 41 | 242 |
| sexton | 17 | 13 | 33 |
| martyr | 16 | 9 | 34 |
| surveyor | 12 | 49 | 222 |
| rumormonger | 11 | 36 | 278 |
| psychologist | 10 | 117 | 43 |

### 7 NPCs, passive, The Usual Sinners, good lies on

Good people who lied: 97, in 91 of 500 games. Of them: 0 told a made-up reading, 74 took it back, 22 hanged, 62 killed at night.

| Gift claimed before the town | Falsely, by someone good | Falsely, by someone evil | Truly |
|---|---|---|---|
| veteran | 24 | 6 | 71 |
| sexton | 17 | 18 | 30 |
| martyr | 13 | 11 | 33 |
| clerk | 11 | 42 | 250 |
| psychologist | 11 | 118 | 45 |
| rumormonger | 11 | 31 | 275 |
| surveyor | 10 | 51 | 221 |

### 10 NPCs, bot insight 1.0, The Usual Sinners, good lies on

Good people who lied: 157, in 142 of 500 games. Of them: 2 told a made-up reading, 121 took it back, 54 hanged, 60 killed at night.

| Gift claimed before the town | Falsely, by someone good | Falsely, by someone evil | Truly |
|---|---|---|---|
| veteran | 37 | 16 | 116 |
| sexton | 35 | 35 | 105 |
| clerk | 25 | 92 | 258 |
| martyr | 22 | 28 | 82 |
| rumormonger | 15 | 91 | 253 |
| psychologist | 13 | 145 | 155 |
| surveyor | 10 | 101 | 262 |

### 10 NPCs, passive, The Usual Sinners, good lies on

Good people who lied: 165, in 140 of 500 games. Of them: 1 told a made-up reading, 130 took it back, 56 hanged, 87 killed at night.

| Gift claimed before the town | Falsely, by someone good | Falsely, by someone evil | Truly |
|---|---|---|---|
| sexton | 36 | 32 | 92 |
| veteran | 33 | 25 | 140 |
| martyr | 29 | 23 | 92 |
| rumormonger | 20 | 94 | 264 |
| clerk | 18 | 90 | 248 |
| psychologist | 16 | 146 | 156 |
| surveyor | 13 | 104 | 265 |

## Watch list (Michael, Dec 13)

The items under "Watch in the next sweeps" in docs/balance_sweep.md, with the reference figure where there is one. Claim worth is the public record's (Evil.public_claim_value), the Warden kept apart. Records from before the watch are skipped.

### 7 NPCs, bot insight 1.0, The Usual Sinners (n=500)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 59 | 27.1% | – |
| One kill night survived | 163 | 52.8% | 36% |
| Two or more | 39 | 46.2% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 492 | 300 | 61.0% | 65% |
| Mid claim (worth 3) | 101 | 69 | 68.3% | 41% |
| Low claim (worth 2) | 214 | 101 | 47.2% | – |
| Claim worth nothing now (spent, Martyr, ...) | 1545 | 203 | 13.1% | – |
| The Warden | 39 | 26 | 66.7% | 22% |
| Never claimed | 1903 | 410 | 21.5% | 8% |

- Strong good claimants hanged: 37 of 500 (7.4%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.46 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 103, Minion 89, both 1, neither 39 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 287 (0.18 a day across the town; reference about 0.4). Good askers naming evil: 181 of 203 (89.2%) (reference 81%).
- Lookouts kept by the player (bot cells only): 880; saw someone 578; saw the Demon 296.
- Vouches for a claim: 0.04 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.19 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 12.
- Readings about others doubted: 0.17 a game.
- Confronting a secret: 0.78 a game (292 honest answers, 100 evil denials, 0 admissions of the Mark). Lies: 17.74 a game, of which confrontation denials 0.20 a game.
- Evil alibi lies: 0.00 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 207 of 319 (64.9%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 1244 kill choices (27 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 138 of 1217 (11.3%), and to spare its Demon frame in 235 of 1217 (19.3%).
- Evil reworking a made-up reading: 7 of 1742 (0.4%) of the checked readings (1744 made up, 2 never checked). Of the rest: kept 1678, slipped through unnoticed 32, held back 23, told true instead 2. Lies that did little against the frame but were kept to shield a teammate: 4.
- "I lost the thread" in answer to a presented case: 9 of 7696 (0.1%) of fresh hearings ("that doesn't square with what I know": 95, apart).
- Spare the Delusional (smarter evil 3.1): evil took 23 kill candidates to be Delusional, 18 of 23 (78.3%) of them rightly; it saw through 18 of 230 (7.8%) of the real Delusional's candidacies. The spare changed the pick 9 times; 8 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 8 claimants poisoned (7 after a wrong poisoned reading, 1 after only true clears), declined 5, broke off 1. Kept poisoned 9 nights; of the 7 readings shared from them, 4 of 7 (57.1%) misled. Killed all the same while kept: 0.
- A failed kill's penalty lifted once its protector was gone: 5 candidacies; the Demon went back for them 3 times.
- Reading an unclaimed walker (smarter evil 3.5): 40 kill candidacies carried the walker bonus. Really a walking gift: 33 of 40 (82.5%); the Unrequited: 3; anything else: 4. The bonus changed the pick 7 times; 14 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 50 opportunities in 500 games (0.10 a game, 0.05 per evil soul); evil took 24 of 50 (48.0%). Told by gossip 5 times, at the meeting 19. Listeners noticed the swap 1 times (and an honest relay clashed 0 times).
- Contesting a relayed dead reading (Michael, Dec 21) in 500 games: a good soul answered an invented one 1 times (the town sided with the teller 1, the answer 1, neither 0). Evil had 1 chances to answer a true relay and took 0.
- Backing the Demon's walking claim (Michael, Dec 22) in 500 games: the Demon told the town a walking story in 111; a Minion had 16 nights it could back one and backed 2, telling the town of 2. Good souls caught it lying 0 times. In games with a backing the Demon was hanged in 0 and the backer in 1.
- A faked quiet night (Michael, Dec 22) in 500 games: evil held a Warden or Veteran bluff in 81, had 10 nights it could fake, and faked 3 (Warden 2, Veteran 1; 1 the Demon's own bluff). The bluffer claimed the gift in 2, was hanged within two days in 2, and evil won 0. The good's mean suspicion of the bluffer went 0.26 -> 0.31 from the fake to the end, and their trust 0.45 -> 0.42.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.161, good 0.149, evil/good 1.08× (target about 1.5×, #1106). Of all accusations: evil 474 of 1644 (28.8%), good 912 of 3343 (27.3%). Evil borrowed the town's reason: 765; held its tongue: 617.
- The Revenant as evil's frame (#1107): dealt in 123 game(s); evil switched to it in 123 of 123 (100.0%); hanged in 53, with its curse ready in 50; evil won 51 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 145 of 7997 (1.8%) of good votes (986 carried the preference); in 103 of 500 (20.6%) games.

**Case reach by badge** (each listener's first hearing of a presented case)

| Badge | Hearings | Accept / partial / reject | Mean move toward the claim | Moved against | Cards push against | Voted on the target that day | Voted yes | Of those votes, near the line |
|---|---|---|---|---|---|---|---|---|
| strong | 707 | 574 / 86 / 47 | +0.199 | 0.1% | 0.0% | 662 | 89.7% | 3.0% |
| damning | 23 | 8 / 13 / 2 | +0.074 | 0.0% | 0.0% | 21 | 95.2% | 0.0% |
| moderate | 782 | 529 / 155 / 98 | +0.143 | 0.9% | 0.0% | 704 | 78.4% | 7.2% |
| weak | 2286 | 473 / 810 / 1003 | +0.036 | 1.0% | 0.0% | 1228 | 58.0% | 13.1% |
| contradicts | 16 | 0 / 1 / 15 | -0.007 | 12.5% | 0.0% | 7 | 14.3% | 0.0% |
| ungraded | 1132 | 539 / 50 / 543 | +0.029 | 7.4% | 0.0% | 1122 | 86.1% | 4.4% |
| none | 532 | 71 / 150 / 311 | +0.022 | 3.6% | 0.0% | 430 | 80.2% | 8.4% |

Near-the-line carry is a stand-in (no dry votes): of the listeners who voted on the case's target the same day, how many voted yes and how many sat within 0.05 of the line. It shows who was carried, not a before and after.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 45 | 156 | 3.47 |
| damning | 5 | 23 | 4.60 |
| moderate | 179 | 508 | 2.84 |
| weak | 626 | 1324 | 2.12 |
| contradicts | 161 | 285 | 1.77 |
| none | 729 | 1329 | 1.82 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| lamplighter | 462 | 30.1% | 18.5% |
| nightwatch | 419 | 50.1% | 50.0% |
| seer | 225 | 2.2% | 50.0% |
| dowser | 135 | 42.2% | 50.0% |
| archivist | 54 | 0.0% | – |
| surveyor | 49 | 16.3% | 50.0% |
| clerk | 42 | 2.4% | – |
| gravedigger | 19 | 57.9% | – |

### 7 NPCs, bot insight 1.0, The Usual Sinners, good lies on (n=500)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 55 | 30.9% | – |
| One kill night survived | 149 | 53.0% | 36% |
| Two or more | 29 | 48.3% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 473 | 301 | 63.6% | 65% |
| Mid claim (worth 3) | 89 | 61 | 68.5% | 41% |
| Low claim (worth 2) | 214 | 97 | 45.3% | – |
| Claim worth nothing now (spent, Martyr, ...) | 1616 | 222 | 13.7% | – |
| The Warden | 30 | 22 | 73.3% | 22% |
| Never claimed | 1878 | 413 | 22.0% | 8% |

- Strong good claimants hanged: 35 of 473 (7.4%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.53 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 110, Minion 108, both 3, neither 44 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 264 (0.16 a day across the town; reference about 0.4). Good askers naming evil: 177 of 191 (92.7%) (reference 81%).
- Lookouts kept by the player (bot cells only): 889; saw someone 560; saw the Demon 287.
- Vouches for a claim: 0.04 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.18 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 11.
- Readings about others doubted: 0.18 a game.
- Confronting a secret: 0.74 a game (294 honest answers, 77 evil denials, 0 admissions of the Mark). Lies: 17.80 a game, of which confrontation denials 0.15 a game.
- Evil alibi lies: 0.00 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 207 of 319 (64.9%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 1247 kill choices (25 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 123 of 1222 (10.1%), and to spare its Demon frame in 227 of 1222 (18.6%).
- Evil reworking a made-up reading: 10 of 1792 (0.6%) of the checked readings (1802 made up, 10 never checked). Of the rest: kept 1719, slipped through unnoticed 31, held back 28, told true instead 4. Lies that did little against the frame but were kept to shield a teammate: 4.
- "I lost the thread" in answer to a presented case: 16 of 7699 (0.2%) of fresh hearings ("that doesn't square with what I know": 78, apart).
- Spare the Delusional (smarter evil 3.1): evil took 21 kill candidates to be Delusional, 16 of 21 (76.2%) of them rightly; it saw through 16 of 225 (7.1%) of the real Delusional's candidacies. The spare changed the pick 9 times; 8 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 10 claimants poisoned (10 after a wrong poisoned reading, 0 after only true clears), declined 8, broke off 1. Kept poisoned 11 nights; of the 9 readings shared from them, 7 of 9 (77.8%) misled. Killed all the same while kept: 2.
- A failed kill's penalty lifted once its protector was gone: 4 candidacies; the Demon went back for them 4 times.
- Reading an unclaimed walker (smarter evil 3.5): 38 kill candidacies carried the walker bonus. Really a walking gift: 29 of 38 (76.3%); the Unrequited: 5; anything else: 4. The bonus changed the pick 8 times; 18 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 55 opportunities in 500 games (0.11 a game, 0.06 per evil soul); evil took 30 of 55 (54.5%). Told by gossip 7 times, at the meeting 27. Listeners noticed the swap 1 times (and an honest relay clashed 0 times).
- Contesting a relayed dead reading (Michael, Dec 21) in 500 games: a good soul answered an invented one 1 times (the town sided with the teller 1, the answer 1, neither 0). Evil had 1 chances to answer a true relay and took 0.
- Backing the Demon's walking claim (Michael, Dec 22) in 500 games: the Demon told the town a walking story in 129; a Minion had 13 nights it could back one and backed 0, telling the town of 0. Good souls caught it lying 0 times. In games with a backing the Demon was hanged in 0 and the backer in 0.
- A faked quiet night (Michael, Dec 22) in 500 games: evil held a Warden or Veteran bluff in 95, had 11 nights it could fake, and faked 4 (Warden 3, Veteran 1; 1 the Demon's own bluff). The bluffer claimed the gift in 3, was hanged within two days in 3, and evil won 0. The good's mean suspicion of the bluffer went 0.17 -> 0.38 from the fake to the end, and their trust 0.47 -> 0.34.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.167, good 0.149, evil/good 1.12× (target about 1.5×, #1106). Of all accusations: evil 495 of 1666 (29.7%), good 909 of 3319 (27.4%). Evil borrowed the town's reason: 764; held its tongue: 663.
- The Revenant as evil's frame (#1107): dealt in 123 game(s); evil switched to it in 123 of 123 (100.0%); hanged in 54, with its curse ready in 52; evil won 50 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 113 of 7839 (1.4%) of good votes (967 carried the preference); in 76 of 500 (15.2%) games.

**Case reach by badge** (each listener's first hearing of a presented case)

| Badge | Hearings | Accept / partial / reject | Mean move toward the claim | Moved against | Cards push against | Voted on the target that day | Voted yes | Of those votes, near the line |
|---|---|---|---|---|---|---|---|---|
| strong | 668 | 500 / 98 / 70 | +0.176 | 0.1% | 0.0% | 605 | 85.1% | 3.6% |
| damning | 17 | 5 / 7 / 5 | +0.028 | 0.0% | 0.0% | 14 | 92.9% | 7.1% |
| moderate | 901 | 597 / 145 / 159 | +0.137 | 1.0% | 0.0% | 772 | 76.4% | 7.1% |
| weak | 2245 | 474 / 814 / 957 | +0.037 | 0.9% | 0.0% | 1212 | 60.1% | 13.4% |
| contradicts | 18 | 5 / 4 / 9 | +0.004 | 22.2% | 0.0% | 17 | 82.4% | 5.9% |
| ungraded | 1110 | 395 / 51 / 664 | +0.023 | 9.5% | 0.0% | 1095 | 82.6% | 4.0% |
| none | 548 | 69 / 156 / 323 | +0.020 | 5.1% | 0.0% | 429 | 79.3% | 9.1% |

Near-the-line carry is a stand-in (no dry votes): of the listeners who voted on the case's target the same day, how many voted yes and how many sat within 0.05 of the line. It shows who was carried, not a before and after.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 35 | 117 | 3.34 |
| damning | 6 | 30 | 5.00 |
| moderate | 179 | 524 | 2.93 |
| weak | 610 | 1325 | 2.17 |
| contradicts | 161 | 278 | 1.73 |
| none | 735 | 1317 | 1.79 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| lamplighter | 482 | 32.2% | 18.7% |
| nightwatch | 425 | 49.6% | 50.0% |
| seer | 232 | 2.6% | 50.0% |
| dowser | 133 | 41.4% | 50.0% |
| archivist | 54 | 0.0% | – |
| surveyor | 49 | 16.3% | 50.0% |
| clerk | 42 | 2.4% | – |
| gravedigger | 14 | 57.1% | – |

### 7 NPCs, passive, The Usual Sinners (n=500)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 41 | 17.1% | – |
| One kill night survived | 177 | 47.5% | 36% |
| Two or more | 87 | 39.1% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 618 | 360 | 58.3% | 65% |
| Mid claim (worth 3) | 116 | 75 | 64.7% | 41% |
| Low claim (worth 2) | 280 | 128 | 45.7% | – |
| Claim worth nothing now (spent, Martyr, ...) | 2116 | 381 | 18.0% | – |
| The Warden | 32 | 22 | 68.8% | 22% |
| Never claimed | 2109 | 491 | 23.3% | 8% |

- Strong good claimants hanged: 61 of 522 (11.7%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.71 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 140, Minion 162, both 0, neither 51 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.07 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.24 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 9.
- Readings about others doubted: 0.19 a game.
- Confronting a secret: 1.25 a game (482 honest answers, 145 evil denials, 0 admissions of the Mark). Lies: 12.22 a game, of which confrontation denials 0.29 a game.
- Evil alibi lies: 0.01 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 207 of 319 (64.9%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 1554 kill choices (23 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 181 of 1531 (11.8%), and to spare its Demon frame in 272 of 1531 (17.8%).
- Evil reworking a made-up reading: 16 of 2132 (0.8%) of the checked readings (2132 made up, 0 never checked). Of the rest: kept 2041, slipped through unnoticed 42, held back 30, told true instead 3. Lies that did little against the frame but were kept to shield a teammate: 2.
- "I lost the thread": no presented cases heard in this cell.
- Spare the Delusional (smarter evil 3.1): evil took 39 kill candidates to be Delusional, 28 of 39 (71.8%) of them rightly; it saw through 28 of 252 (11.1%) of the real Delusional's candidacies. The spare changed the pick 15 times; 15 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 16 claimants poisoned (15 after a wrong poisoned reading, 1 after only true clears), declined 15, broke off 0. Kept poisoned 28 nights; of the 18 readings shared from them, 14 of 18 (77.8%) misled. Killed all the same while kept: 4.
- A failed kill's penalty lifted once its protector was gone: 2 candidacies; the Demon went back for them 2 times.
- Reading an unclaimed walker (smarter evil 3.5): 56 kill candidacies carried the walker bonus. Really a walking gift: 50 of 56 (89.3%); the Unrequited: 2; anything else: 4. The bonus changed the pick 16 times; 35 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 72 opportunities in 500 games (0.14 a game, 0.07 per evil soul); evil took 33 of 72 (45.8%). Told by gossip 5 times, at the meeting 28. Listeners noticed the swap 1 times (and an honest relay clashed 0 times).
- Contesting a relayed dead reading (Michael, Dec 21) in 500 games: no answers. Evil had 0 chances to answer a true relay and took 0.
- Backing the Demon's walking claim (Michael, Dec 22) in 500 games: the Demon told the town a walking story in 80; a Minion had 19 nights it could back one and backed 4, telling the town of 3. Good souls caught it lying 0 times. In games with a backing the Demon was hanged in 0 and the backer in 2.
- A faked quiet night (Michael, Dec 22) in 500 games: evil held a Warden or Veteran bluff in 82, had 16 nights it could fake, and faked 5 (Warden 3, Veteran 2; 1 the Demon's own bluff). The bluffer claimed the gift in 5, was hanged within two days in 2, and evil won 4. The good's mean suspicion of the bluffer went 0.21 -> 0.20 from the fake to the end, and their trust 0.44 -> 0.19.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.175, good 0.142, evil/good 1.23× (target about 1.5×, #1106). Of all accusations: evil 623 of 2155 (28.9%), good 944 of 3746 (25.2%). Evil borrowed the town's reason: 948; held its tongue: 734.
- The Revenant as evil's frame (#1107): dealt in 123 game(s); evil switched to it in 122 of 123 (99.2%); hanged in 55, with its curse ready in 54; evil won 88 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 98 of 9878 (1.0%) of good votes (1020 carried the preference); in 76 of 500 (15.2%) games.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 128 | 383 | 2.99 |
| damning | 28 | 66 | 2.36 |
| moderate | 450 | 1163 | 2.58 |
| weak | 1163 | 2257 | 1.94 |
| contradicts | 219 | 359 | 1.64 |
| none | 1239 | 2136 | 1.72 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| lamplighter | 550 | 29.3% | 19.3% |
| nightwatch | 494 | 41.1% | 50.0% |
| seer | 265 | 3.0% | 50.0% |
| dowser | 144 | 43.1% | 50.0% |
| archivist | 52 | 0.0% | – |
| surveyor | 51 | 17.6% | 50.0% |
| clerk | 43 | 7.0% | – |
| gravedigger | 15 | 53.3% | – |

### 7 NPCs, passive, The Usual Sinners, good lies on (n=500)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 39 | 15.4% | – |
| One kill night survived | 170 | 47.1% | 36% |
| Two or more | 79 | 36.7% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 614 | 365 | 59.4% | 65% |
| Mid claim (worth 3) | 118 | 82 | 69.5% | 41% |
| Low claim (worth 2) | 283 | 126 | 44.5% | – |
| Claim worth nothing now (spent, Martyr, ...) | 2150 | 379 | 17.6% | – |
| The Warden | 33 | 25 | 75.8% | 22% |
| Never claimed | 2059 | 472 | 22.9% | 8% |

- Strong good claimants hanged: 61 of 499 (12.2%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.73 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 147, Minion 169, both 0, neither 47 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.09 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.21 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 10.
- Readings about others doubted: 0.18 a game.
- Confronting a secret: 1.24 a game (494 honest answers, 124 evil denials, 0 admissions of the Mark). Lies: 12.32 a game, of which confrontation denials 0.25 a game.
- Evil alibi lies: 0.01 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 207 of 319 (64.9%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 1544 kill choices (16 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 167 of 1528 (10.9%), and to spare its Demon frame in 262 of 1528 (17.1%).
- Evil reworking a made-up reading: 11 of 2209 (0.5%) of the checked readings (2221 made up, 12 never checked). Of the rest: kept 2123, slipped through unnoticed 42, held back 29, told true instead 4. Lies that did little against the frame but were kept to shield a teammate: 2.
- "I lost the thread": no presented cases heard in this cell.
- Spare the Delusional (smarter evil 3.1): evil took 34 kill candidates to be Delusional, 25 of 34 (73.5%) of them rightly; it saw through 25 of 245 (10.2%) of the real Delusional's candidacies. The spare changed the pick 11 times; 15 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 18 claimants poisoned (17 after a wrong poisoned reading, 1 after only true clears), declined 16, broke off 2. Kept poisoned 28 nights; of the 19 readings shared from them, 13 of 19 (68.4%) misled. Killed all the same while kept: 2.
- A failed kill's penalty lifted once its protector was gone: 4 candidacies; the Demon went back for them 4 times.
- Reading an unclaimed walker (smarter evil 3.5): 51 kill candidacies carried the walker bonus. Really a walking gift: 43 of 51 (84.3%); the Unrequited: 6; anything else: 2. The bonus changed the pick 16 times; 31 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 68 opportunities in 500 games (0.14 a game, 0.07 per evil soul); evil took 34 of 68 (50.0%). Told by gossip 6 times, at the meeting 28. Listeners noticed the swap 1 times (and an honest relay clashed 0 times).
- Contesting a relayed dead reading (Michael, Dec 21) in 500 games: no answers. Evil had 0 chances to answer a true relay and took 0.
- Backing the Demon's walking claim (Michael, Dec 22) in 500 games: the Demon told the town a walking story in 84; a Minion had 18 nights it could back one and backed 2, telling the town of 1. Good souls caught it lying 0 times. In games with a backing the Demon was hanged in 0 and the backer in 1.
- A faked quiet night (Michael, Dec 22) in 500 games: evil held a Warden or Veteran bluff in 124, had 18 nights it could fake, and faked 5 (Warden 3, Veteran 2; 1 the Demon's own bluff). The bluffer claimed the gift in 4, was hanged within two days in 3, and evil won 4. The good's mean suspicion of the bluffer went 0.18 -> 0.38 from the fake to the end, and their trust 0.48 -> 0.26.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.173, good 0.144, evil/good 1.20× (target about 1.5×, #1106). Of all accusations: evil 616 of 2102 (29.3%), good 954 of 3717 (25.7%). Evil borrowed the town's reason: 944; held its tongue: 782.
- The Revenant as evil's frame (#1107): dealt in 123 game(s); evil switched to it in 123 of 123 (100.0%); hanged in 49, with its curse ready in 49; evil won 87 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 93 of 9689 (1.0%) of good votes (983 carried the preference); in 73 of 500 (14.6%) games.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 87 | 251 | 2.89 |
| damning | 38 | 111 | 2.92 |
| moderate | 380 | 971 | 2.56 |
| weak | 1146 | 2289 | 2.00 |
| contradicts | 237 | 418 | 1.76 |
| none | 1308 | 2270 | 1.74 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| lamplighter | 574 | 29.3% | 19.4% |
| nightwatch | 524 | 40.8% | 50.0% |
| seer | 259 | 2.7% | 50.0% |
| dowser | 143 | 47.6% | 50.0% |
| archivist | 52 | 0.0% | – |
| surveyor | 52 | 17.3% | 50.0% |
| clerk | 43 | 7.0% | – |
| gravedigger | 14 | 64.3% | – |

### 10 NPCs, bot insight 1.0, The Usual Sinners (n=500)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 81 | 24.7% | – |
| One kill night survived | 275 | 34.9% | 36% |
| Two or more | 154 | 36.4% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 758 | 358 | 47.2% | 65% |
| Mid claim (worth 3) | 283 | 115 | 40.6% | 41% |
| Low claim (worth 2) | 594 | 202 | 34.0% | – |
| Claim worth nothing now (spent, Martyr, ...) | 2429 | 291 | 12.0% | – |
| The Warden | 85 | 43 | 50.6% | 22% |
| Never claimed | 3918 | 609 | 15.5% | 8% |

- Strong good claimants hanged: 56 of 588 (9.5%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.85 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 151, Minion 121, both 0, neither 154 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 473 (0.21 a day across the town; reference about 0.4). Good askers naming evil: 305 of 373 (81.8%) (reference 81%).
- Lookouts kept by the player (bot cells only): 1394; saw someone 994; saw the Demon 458.
- Vouches for a claim: 0.18 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.48 a game.
- Vouches caught (someone saw the subject out): 1, in 1 catches; lies about another rebutted at the meeting: 92.
- Readings about others doubted: 0.57 a game.
- Confronting a secret: 1.59 a game (566 honest answers, 228 evil denials, 0 admissions of the Mark). Lies: 30.27 a game, of which confrontation denials 0.46 a game.
- Evil alibi lies: 0.06 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 184 of 297 (62.0%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 1828 kill choices (45 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 157 of 1783 (8.8%), and to spare its Demon frame in 364 of 1783 (20.4%).
- Evil reworking a made-up reading: 36 of 3097 (1.2%) of the checked readings (3108 made up, 11 never checked). Of the rest: kept 2933, slipped through unnoticed 71, held back 54, told true instead 3. Lies that did little against the frame but were kept to shield a teammate: 20.
- "I lost the thread" in answer to a presented case: 32 of 15988 (0.2%) of fresh hearings ("that doesn't square with what I know": 107, apart).
- Spare the Delusional (smarter evil 3.1): evil took 39 kill candidates to be Delusional, 36 of 39 (92.3%) of them rightly; it saw through 36 of 344 (10.5%) of the real Delusional's candidacies. The spare changed the pick 12 times; 14 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 29 claimants poisoned (25 after a wrong poisoned reading, 4 after only true clears), declined 30, broke off 1. Kept poisoned 44 nights; of the 38 readings shared from them, 30 of 38 (78.9%) misled. Killed all the same while kept: 1.
- A failed kill's penalty lifted once its protector was gone: 10 candidacies; the Demon went back for them 7 times.
- Reading an unclaimed walker (smarter evil 3.5): 180 kill candidacies carried the walker bonus. Really a walking gift: 134 of 180 (74.4%); the Unrequited: 22; anything else: 24. The bonus changed the pick 44 times; 74 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 114 opportunities in 500 games (0.23 a game, 0.08 per evil soul); evil took 51 of 114 (44.7%). Told by gossip 24 times, at the meeting 48. Listeners noticed the swap 1 times (and an honest relay clashed 1 times).
- Contesting a relayed dead reading (Michael, Dec 21) in 500 games: a good soul answered a true relay 1 times (the town sided with the teller 3, the answer 2, neither 0); a good soul answered an invented one 1 times (the town sided with the teller 2, the answer 3, neither 0). Evil had 1 chances to answer a true relay and took 0.
- Backing the Demon's walking claim (Michael, Dec 22) in 500 games: the Demon told the town a walking story in 114; a Minion had 49 nights it could back one and backed 9, telling the town of 3. Good souls caught it lying 0 times. In games with a backing the Demon was hanged in 4 and the backer in 4.
- A faked quiet night (Michael, Dec 22) in 500 games: evil held a Warden or Veteran bluff in 119, had 41 nights it could fake, and faked 18 (Warden 16, Veteran 2; 12 the Demon's own bluff). The bluffer claimed the gift in 18, was hanged within two days in 5, and evil won 9. The good's mean suspicion of the bluffer went 0.16 -> 0.33 from the fake to the end, and their trust 0.56 -> 0.31.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.166, good 0.148, evil/good 1.12× (target about 1.5×, #1106). Of all accusations: evil 937 of 3112 (30.1%), good 1638 of 5920 (27.7%). Evil borrowed the town's reason: 1183; held its tongue: 1447.
- The Revenant as evil's frame (#1107): dealt in 258 game(s); evil switched to it in 257 of 258 (99.6%); hanged in 129, with its curse ready in 116; evil won 93 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 697 of 19528 (3.6%) of good votes (3498 carried the preference); in 297 of 500 (59.4%) games.

**Case reach by badge** (each listener's first hearing of a presented case)

| Badge | Hearings | Accept / partial / reject | Mean move toward the claim | Moved against | Cards push against | Voted on the target that day | Voted yes | Of those votes, near the line |
|---|---|---|---|---|---|---|---|---|
| strong | 867 | 744 / 79 / 44 | +0.228 | 0.6% | 0.0% | 817 | 91.9% | 2.3% |
| damning | 54 | 37 / 9 / 8 | +0.131 | 0.0% | 0.0% | 52 | 100.0% | 0.0% |
| moderate | 1788 | 1156 / 382 / 250 | +0.134 | 0.8% | 0.0% | 1544 | 72.3% | 7.3% |
| weak | 3721 | 614 / 1435 / 1672 | +0.035 | 1.0% | 0.0% | 2158 | 53.6% | 11.6% |
| contradicts | 66 | 0 / 28 / 38 | +0.017 | 6.1% | 0.0% | 48 | 64.6% | 2.1% |
| ungraded | 2582 | 1127 / 152 / 1303 | +0.045 | 7.7% | 0.0% | 2560 | 76.8% | 5.0% |
| none | 1804 | 157 / 514 / 1133 | +0.020 | 3.2% | 0.0% | 1358 | 70.2% | 8.6% |

Near-the-line carry is a stand-in (no dry votes): of the listeners who voted on the case's target the same day, how many voted yes and how many sat within 0.05 of the line. It shows who was carried, not a before and after.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 87 | 323 | 3.71 |
| damning | 14 | 39 | 2.79 |
| moderate | 410 | 1571 | 3.83 |
| weak | 1008 | 2861 | 2.84 |
| contradicts | 205 | 422 | 2.06 |
| none | 1510 | 3221 | 2.13 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| lamplighter | 724 | 31.8% | 14.9% |
| nightwatch | 594 | 50.7% | 50.0% |
| seer | 373 | 15.5% | 50.0% |
| dowser | 337 | 50.4% | 50.0% |
| archivist | 117 | 0.0% | – |
| gravedigger | 104 | 49.0% | – |
| surveyor | 102 | 19.6% | 50.0% |
| clerk | 94 | 9.6% | – |

### 10 NPCs, bot insight 1.0, The Usual Sinners, good lies on (n=500)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 87 | 25.3% | – |
| One kill night survived | 214 | 37.9% | 36% |
| Two or more | 115 | 40.0% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 682 | 344 | 50.4% | 65% |
| Mid claim (worth 3) | 238 | 117 | 49.2% | 41% |
| Low claim (worth 2) | 589 | 210 | 35.7% | – |
| Claim worth nothing now (spent, Martyr, ...) | 2475 | 270 | 10.9% | – |
| The Warden | 107 | 48 | 44.9% | 22% |
| Never claimed | 3908 | 630 | 16.1% | 8% |

- Strong good claimants hanged: 52 of 550 (9.5%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.84 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 147, Minion 137, both 1, neither 135 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 467 (0.21 a day across the town; reference about 0.4). Good askers naming evil: 305 of 364 (83.8%) (reference 81%).
- Lookouts kept by the player (bot cells only): 1393; saw someone 1020; saw the Demon 475.
- Vouches for a claim: 0.14 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.47 a game.
- Vouches caught (someone saw the subject out): 1, in 1 catches; lies about another rebutted at the meeting: 85.
- Readings about others doubted: 0.53 a game.
- Confronting a secret: 1.60 a game (579 honest answers, 220 evil denials, 0 admissions of the Mark). Lies: 30.26 a game, of which confrontation denials 0.44 a game.
- Evil alibi lies: 0.04 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 184 of 297 (62.0%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 1825 kill choices (25 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 170 of 1800 (9.4%), and to spare its Demon frame in 355 of 1800 (19.7%).
- Evil reworking a made-up reading: 28 of 3246 (0.9%) of the checked readings (3281 made up, 35 never checked). Of the rest: kept 3076, slipped through unnoticed 75, held back 60, told true instead 7. Lies that did little against the frame but were kept to shield a teammate: 18.
- "I lost the thread" in answer to a presented case: 32 of 16137 (0.2%) of fresh hearings ("that doesn't square with what I know": 91, apart).
- Spare the Delusional (smarter evil 3.1): evil took 39 kill candidates to be Delusional, 31 of 39 (79.5%) of them rightly; it saw through 31 of 329 (9.4%) of the real Delusional's candidacies. The spare changed the pick 9 times; 17 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 28 claimants poisoned (25 after a wrong poisoned reading, 3 after only true clears), declined 35, broke off 2. Kept poisoned 40 nights; of the 30 readings shared from them, 24 of 30 (80.0%) misled. Killed all the same while kept: 3.
- A failed kill's penalty lifted once its protector was gone: 13 candidacies; the Demon went back for them 8 times.
- Reading an unclaimed walker (smarter evil 3.5): 164 kill candidacies carried the walker bonus. Really a walking gift: 126 of 164 (76.8%); the Unrequited: 18; anything else: 20. The bonus changed the pick 51 times; 79 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 112 opportunities in 500 games (0.22 a game, 0.07 per evil soul); evil took 50 of 112 (44.6%). Told by gossip 25 times, at the meeting 47. Listeners noticed the swap 1 times (and an honest relay clashed 0 times).
- Contesting a relayed dead reading (Michael, Dec 21) in 500 games: no answers. Evil had 1 chances to answer a true relay and took 0.
- Backing the Demon's walking claim (Michael, Dec 22) in 500 games: the Demon told the town a walking story in 138; a Minion had 53 nights it could back one and backed 12, telling the town of 6. Good souls caught it lying 0 times. In games with a backing the Demon was hanged in 4 and the backer in 5.
- A faked quiet night (Michael, Dec 22) in 500 games: evil held a Warden or Veteran bluff in 156, had 40 nights it could fake, and faked 15 (Warden 12, Veteran 3; 9 the Demon's own bluff). The bluffer claimed the gift in 15, was hanged within two days in 7, and evil won 6. The good's mean suspicion of the bluffer went 0.14 -> 0.32 from the fake to the end, and their trust 0.55 -> 0.26.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.170, good 0.146, evil/good 1.16× (target about 1.5×, #1106). Of all accusations: evil 961 of 3121 (30.8%), good 1606 of 5815 (27.6%). Evil borrowed the town's reason: 1181; held its tongue: 1412.
- The Revenant as evil's frame (#1107): dealt in 258 game(s); evil switched to it in 257 of 258 (99.6%); hanged in 125, with its curse ready in 110; evil won 94 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 656 of 19170 (3.4%) of good votes (3475 carried the preference); in 289 of 500 (57.8%) games.

**Case reach by badge** (each listener's first hearing of a presented case)

| Badge | Hearings | Accept / partial / reject | Mean move toward the claim | Moved against | Cards push against | Voted on the target that day | Voted yes | Of those votes, near the line |
|---|---|---|---|---|---|---|---|---|
| strong | 874 | 650 / 133 / 91 | +0.179 | 0.2% | 0.0% | 785 | 86.1% | 5.1% |
| damning | 102 | 64 / 24 / 14 | +0.077 | 0.0% | 0.0% | 93 | 93.5% | 1.1% |
| moderate | 1874 | 1205 / 364 / 305 | +0.129 | 0.9% | 0.0% | 1686 | 72.2% | 6.2% |
| weak | 3580 | 637 / 1384 / 1559 | +0.038 | 1.1% | 0.0% | 2040 | 56.4% | 10.7% |
| contradicts | 81 | 14 / 36 / 31 | +0.028 | 6.2% | 0.0% | 66 | 77.3% | 3.0% |
| ungraded | 2749 | 901 / 190 / 1658 | +0.038 | 9.2% | 0.0% | 2727 | 77.6% | 5.7% |
| none | 1751 | 179 / 460 / 1112 | +0.021 | 3.8% | 0.0% | 1269 | 74.0% | 7.3% |

Near-the-line carry is a stand-in (no dry votes): of the listeners who voted on the case's target the same day, how many voted yes and how many sat within 0.05 of the line. It shows who was carried, not a before and after.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 58 | 263 | 4.53 |
| damning | 14 | 64 | 4.57 |
| moderate | 338 | 1383 | 4.09 |
| weak | 1043 | 2970 | 2.85 |
| contradicts | 199 | 440 | 2.21 |
| none | 1542 | 3279 | 2.13 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| lamplighter | 769 | 32.9% | 15.1% |
| nightwatch | 613 | 49.3% | 50.0% |
| seer | 375 | 16.5% | 50.0% |
| dowser | 336 | 49.1% | 50.0% |
| archivist | 118 | 0.0% | – |
| gravedigger | 108 | 53.7% | – |
| surveyor | 101 | 18.8% | 50.0% |
| clerk | 94 | 6.4% | – |

### 10 NPCs, passive, The Usual Sinners (n=500)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 67 | 16.4% | – |
| One kill night survived | 298 | 32.2% | 36% |
| Two or more | 196 | 36.7% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 868 | 391 | 45.0% | 65% |
| Mid claim (worth 3) | 292 | 144 | 49.3% | 41% |
| Low claim (worth 2) | 664 | 254 | 38.3% | – |
| Claim worth nothing now (spent, Martyr, ...) | 2857 | 407 | 14.2% | – |
| The Warden | 88 | 52 | 59.1% | 22% |
| Never claimed | 4457 | 727 | 16.3% | 8% |

- Strong good claimants hanged: 91 of 603 (15.1%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 1.21 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 201, Minion 245, both 0, neither 160 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.24 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.61 a game.
- Vouches caught (someone saw the subject out): 2, in 3 catches; lies about another rebutted at the meeting: 68.
- Readings about others doubted: 0.51 a game.
- Confronting a secret: 2.18 a game (714 honest answers, 376 evil denials, 0 admissions of the Mark). Lies: 21.99 a game, of which confrontation denials 0.75 a game.
- Evil alibi lies: 0.07 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 184 of 297 (62.0%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 2159 kill choices (41 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 221 of 2118 (10.4%), and to spare its Demon frame in 422 of 2118 (19.9%).
- Evil reworking a made-up reading: 50 of 3583 (1.4%) of the checked readings (3594 made up, 11 never checked). Of the rest: kept 3361, slipped through unnoticed 94, held back 72, told true instead 6. Lies that did little against the frame but were kept to shield a teammate: 26.
- "I lost the thread": no presented cases heard in this cell.
- Spare the Delusional (smarter evil 3.1): evil took 41 kill candidates to be Delusional, 27 of 41 (65.9%) of them rightly; it saw through 27 of 361 (7.5%) of the real Delusional's candidacies. The spare changed the pick 5 times; 15 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 38 claimants poisoned (32 after a wrong poisoned reading, 6 after only true clears), declined 48, broke off 6. Kept poisoned 61 nights; of the 53 readings shared from them, 43 of 53 (81.1%) misled. Killed all the same while kept: 5.
- A failed kill's penalty lifted once its protector was gone: 14 candidacies; the Demon went back for them 10 times.
- Reading an unclaimed walker (smarter evil 3.5): 188 kill candidacies carried the walker bonus. Really a walking gift: 144 of 188 (76.6%); the Unrequited: 18; anything else: 26. The bonus changed the pick 76 times; 103 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 131 opportunities in 500 games (0.26 a game, 0.09 per evil soul); evil took 62 of 131 (47.3%). Told by gossip 30 times, at the meeting 60. Listeners noticed the swap 0 times (and an honest relay clashed 0 times).
- Contesting a relayed dead reading (Michael, Dec 21) in 500 games: evil answered a true relay 2 times (the town sided with the teller 6, the answer 2, neither 2). Evil had 1 chances to answer a true relay and took 1.
- Backing the Demon's walking claim (Michael, Dec 22) in 500 games: the Demon told the town a walking story in 69; a Minion had 62 nights it could back one and backed 11, telling the town of 3. Good souls caught it lying 1 times. In games with a backing the Demon was hanged in 0 and the backer in 8.
- A faked quiet night (Michael, Dec 22) in 500 games: evil held a Warden or Veteran bluff in 120, had 57 nights it could fake, and faked 20 (Warden 15, Veteran 5; 9 the Demon's own bluff). The bluffer claimed the gift in 20, was hanged within two days in 6, and evil won 17. The good's mean suspicion of the bluffer went 0.17 -> 0.13 from the fake to the end, and their trust 0.51 -> 0.17.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.179, good 0.123, evil/good 1.46× (target about 1.5×, #1106). Of all accusations: evil 1186 of 3868 (30.7%), good 1431 of 6067 (23.6%). Evil borrowed the town's reason: 1572; held its tongue: 1713.
- The Revenant as evil's frame (#1107): dealt in 258 game(s); evil switched to it in 258 of 258 (100.0%); hanged in 150, with its curse ready in 141; evil won 180 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 603 of 22604 (2.7%) of good votes (3365 carried the preference); in 284 of 500 (56.8%) games.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 150 | 642 | 4.28 |
| damning | 34 | 127 | 3.74 |
| moderate | 745 | 2900 | 3.89 |
| weak | 1745 | 4670 | 2.68 |
| contradicts | 293 | 685 | 2.34 |
| none | 2421 | 5069 | 2.09 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| lamplighter | 824 | 30.2% | 15.3% |
| nightwatch | 676 | 44.8% | 50.0% |
| seer | 402 | 12.9% | 50.0% |
| dowser | 385 | 52.2% | 50.0% |
| gravedigger | 123 | 48.0% | – |
| archivist | 115 | 0.0% | – |
| surveyor | 103 | 23.3% | 50.0% |
| clerk | 94 | 5.3% | – |

### 10 NPCs, passive, The Usual Sinners, good lies on (n=500)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 60 | 15.0% | – |
| One kill night survived | 283 | 28.6% | 36% |
| Two or more | 170 | 29.4% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 824 | 372 | 45.1% | 65% |
| Mid claim (worth 3) | 281 | 124 | 44.1% | 41% |
| Low claim (worth 2) | 706 | 262 | 37.1% | – |
| Claim worth nothing now (spent, Martyr, ...) | 2929 | 424 | 14.5% | – |
| The Warden | 89 | 46 | 51.7% | 22% |
| Never claimed | 4288 | 712 | 16.6% | 8% |

- Strong good claimants hanged: 69 of 565 (12.2%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 1.20 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 227, Minion 225, both 0, neither 146 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.25 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.56 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 70.
- Readings about others doubted: 0.49 a game.
- Confronting a secret: 2.10 a game (716 honest answers, 334 evil denials, 0 admissions of the Mark). Lies: 21.95 a game, of which confrontation denials 0.67 a game.
- Evil alibi lies: 0.07 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 184 of 297 (62.0%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 2124 kill choices (48 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 213 of 2076 (10.3%), and to spare its Demon frame in 393 of 2076 (18.9%).
- Evil reworking a made-up reading: 42 of 3776 (1.1%) of the checked readings (3809 made up, 33 never checked). Of the rest: kept 3571, slipped through unnoticed 93, held back 68, told true instead 2. Lies that did little against the frame but were kept to shield a teammate: 26.
- "I lost the thread": no presented cases heard in this cell.
- Spare the Delusional (smarter evil 3.1): evil took 32 kill candidates to be Delusional, 25 of 32 (78.1%) of them rightly; it saw through 25 of 353 (7.1%) of the real Delusional's candidacies. The spare changed the pick 7 times; 17 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 43 claimants poisoned (35 after a wrong poisoned reading, 8 after only true clears), declined 45, broke off 5. Kept poisoned 64 nights; of the 55 readings shared from them, 42 of 55 (76.4%) misled. Killed all the same while kept: 4.
- A failed kill's penalty lifted once its protector was gone: 14 candidacies; the Demon went back for them 11 times.
- Reading an unclaimed walker (smarter evil 3.5): 179 kill candidacies carried the walker bonus. Really a walking gift: 134 of 179 (74.9%); the Unrequited: 20; anything else: 25. The bonus changed the pick 75 times; 105 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 145 opportunities in 500 games (0.29 a game, 0.10 per evil soul); evil took 69 of 145 (47.6%). Told by gossip 36 times, at the meeting 63. Listeners noticed the swap 0 times (and an honest relay clashed 0 times).
- Contesting a relayed dead reading (Michael, Dec 21) in 500 games: evil answered a true relay 2 times (the town sided with the teller 6, the answer 2, neither 2). Evil had 1 chances to answer a true relay and took 1.
- Backing the Demon's walking claim (Michael, Dec 22) in 500 games: the Demon told the town a walking story in 78; a Minion had 66 nights it could back one and backed 18, telling the town of 7. Good souls caught it lying 0 times. In games with a backing the Demon was hanged in 2 and the backer in 9.
- A faked quiet night (Michael, Dec 22) in 500 games: evil held a Warden or Veteran bluff in 191, had 51 nights it could fake, and faked 21 (Warden 16, Veteran 5; 10 the Demon's own bluff). The bluffer claimed the gift in 19, was hanged within two days in 5, and evil won 17. The good's mean suspicion of the bluffer went 0.16 -> 0.09 from the fake to the end, and their trust 0.53 -> 0.09.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.169, good 0.123, evil/good 1.37× (target about 1.5×, #1106). Of all accusations: evil 1100 of 3689 (29.8%), good 1424 of 6040 (23.6%). Evil borrowed the town's reason: 1414; held its tongue: 1725.
- The Revenant as evil's frame (#1107): dealt in 258 game(s); evil switched to it in 258 of 258 (100.0%); hanged in 155, with its curse ready in 143; evil won 176 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 577 of 22359 (2.6%) of good votes (3387 carried the preference); in 279 of 500 (55.8%) games.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 97 | 408 | 4.21 |
| damning | 75 | 300 | 4.00 |
| moderate | 595 | 2307 | 3.88 |
| weak | 1732 | 4837 | 2.79 |
| contradicts | 265 | 630 | 2.38 |
| none | 2505 | 5238 | 2.09 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| lamplighter | 869 | 28.5% | 15.4% |
| nightwatch | 708 | 45.5% | 50.0% |
| seer | 423 | 13.2% | 50.0% |
| dowser | 372 | 50.0% | 50.0% |
| gravedigger | 122 | 53.3% | – |
| archivist | 115 | 0.0% | – |
| surveyor | 105 | 24.8% | 50.0% |
| clerk | 94 | 5.3% | – |

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 7 NPCs, bot insight 1.0, The Usual Sinners (n=500 games, 6866 good votes)

- Yes: 3610 (52.6%). Close: 666 (9.7%). Pivotal: 1674 (24.4%); close and pivotal: 168 (2.4%).
- After a case about the nominee that day: 3415 votes, 2462 (72.1%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 3553 | 869 |
| shared_execution_priority | 510 | 98 |
| town_pressure | 343 | 91 |
| player_votes_yes | 180 | 56 |
| prefers_block | 145 | 99 |
| self_nomination | 139 | 8 |
| revenant_curse | 74 | 21 |
| player_votes_no | 51 | 11 |
| gravedigger_wants_hanging | 45 | 6 |
| trusts_nominee | 19 | 2 |
| ill_omened_cost | 4 | 2 |
| distrusts_nominator | 3 | 3 |
| resentment | 3 | 1 |

### 7 NPCs, bot insight 1.0, The Usual Sinners, good lies on (n=500 games, 6677 good votes)

- Yes: 3536 (53.0%). Close: 647 (9.7%). Pivotal: 1538 (23.0%); close and pivotal: 148 (2.2%).
- After a case about the nominee that day: 3395 votes, 2419 (71.3%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 3482 | 750 |
| shared_execution_priority | 483 | 82 |
| town_pressure | 328 | 74 |
| player_votes_yes | 184 | 55 |
| self_nomination | 128 | 2 |
| prefers_block | 113 | 75 |
| revenant_curse | 71 | 12 |
| player_votes_no | 59 | 13 |
| gravedigger_wants_hanging | 39 | 4 |
| trusts_nominee | 9 | 1 |
| ill_omened_cost | 7 | 2 |
| distrusts_nominator | 4 | 4 |
| resentment | 2 | 0 |

### 7 NPCs, passive, The Usual Sinners (n=500 games, 8126 good votes)

- Yes: 3664 (45.1%). Close: 921 (11.3%). Pivotal: 2288 (28.2%); close and pivotal: 233 (2.9%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 3656 | 1294 |
| shared_execution_priority | 695 | 123 |
| town_pressure | 512 | 148 |
| player_votes_no | 221 | 84 |
| self_nomination | 194 | 3 |
| revenant_curse | 108 | 20 |
| prefers_block | 98 | 36 |
| gravedigger_wants_hanging | 46 | 5 |
| trusts_nominee | 15 | 7 |
| ill_omened_cost | 6 | 2 |
| resentment | 5 | 3 |
| distrusts_nominator | 1 | 1 |

### 7 NPCs, passive, The Usual Sinners, good lies on (n=500 games, 7961 good votes)

- Yes: 3651 (45.9%). Close: 932 (11.7%). Pivotal: 2259 (28.4%); close and pivotal: 234 (2.9%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 3643 | 1284 |
| shared_execution_priority | 731 | 153 |
| town_pressure | 523 | 157 |
| player_votes_no | 201 | 69 |
| self_nomination | 198 | 4 |
| revenant_curse | 98 | 12 |
| prefers_block | 93 | 36 |
| gravedigger_wants_hanging | 61 | 7 |
| ill_omened_cost | 12 | 6 |
| trusts_nominee | 12 | 5 |
| resentment | 4 | 2 |

### 10 NPCs, bot insight 1.0, The Usual Sinners (n=500 games, 17247 good votes)

- Yes: 8186 (47.5%). Close: 1529 (8.9%). Pivotal: 3008 (17.4%); close and pivotal: 295 (1.7%).
- After a case about the nominee that day: 7193 votes, 4815 (66.9%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 7625 | 1587 |
| shared_execution_priority | 1030 | 174 |
| prefers_block | 697 | 273 |
| town_pressure | 687 | 144 |
| player_votes_yes | 442 | 97 |
| self_nomination | 234 | 7 |
| player_votes_no | 151 | 29 |
| revenant_curse | 128 | 21 |
| gravedigger_wants_hanging | 68 | 5 |
| trusts_nominee | 49 | 5 |
| ill_omened_cost | 24 | 5 |
| resentment | 9 | 1 |
| distrusts_nominator | 8 | 6 |

### 10 NPCs, bot insight 1.0, The Usual Sinners, good lies on (n=500 games, 16898 good votes)

- Yes: 8060 (47.7%). Close: 1409 (8.3%). Pivotal: 2952 (17.5%); close and pivotal: 276 (1.6%).
- After a case about the nominee that day: 7170 votes, 4899 (68.3%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 7515 | 1501 |
| shared_execution_priority | 960 | 148 |
| prefers_block | 656 | 289 |
| town_pressure | 656 | 154 |
| player_votes_yes | 424 | 101 |
| self_nomination | 228 | 7 |
| player_votes_no | 129 | 30 |
| revenant_curse | 101 | 18 |
| gravedigger_wants_hanging | 79 | 14 |
| trusts_nominee | 50 | 11 |
| ill_omened_cost | 23 | 4 |
| resentment | 10 | 2 |
| distrusts_nominator | 7 | 7 |

### 10 NPCs, passive, The Usual Sinners (n=500 games, 19742 good votes)

- Yes: 8165 (41.4%). Close: 2036 (10.3%). Pivotal: 3263 (16.5%); close and pivotal: 367 (1.9%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 8104 | 1879 |
| shared_execution_priority | 1452 | 221 |
| town_pressure | 1046 | 222 |
| prefers_block | 603 | 155 |
| player_votes_no | 519 | 97 |
| self_nomination | 329 | 9 |
| revenant_curse | 165 | 15 |
| gravedigger_wants_hanging | 98 | 16 |
| trusts_nominee | 41 | 7 |
| ill_omened_cost | 36 | 7 |
| resentment | 15 | 3 |
| distrusts_nominator | 2 | 1 |

### 10 NPCs, passive, The Usual Sinners, good lies on (n=500 games, 19529 good votes)

- Yes: 7979 (40.9%). Close: 2043 (10.5%). Pivotal: 3064 (15.7%); close and pivotal: 361 (1.8%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 7930 | 1850 |
| shared_execution_priority | 1466 | 240 |
| town_pressure | 1000 | 246 |
| prefers_block | 577 | 120 |
| player_votes_no | 568 | 101 |
| self_nomination | 344 | 10 |
| revenant_curse | 190 | 17 |
| gravedigger_wants_hanging | 97 | 16 |
| ill_omened_cost | 40 | 9 |
| trusts_nominee | 34 | 8 |
| resentment | 23 | 6 |

## The belief model at the vote, and the killer's traces

For each good voter's ballot, the voter's chance that the nominee is evil as the judge weighs it and as the voter acts on it (after the acting squash, the badge lift and the player's words), from the refresh the vote read (tools/sweep_taps.gd). Killer traces: each searched kill scene's place-trace left by the killer, and whether the town could see that the killer fits it (their work, or a haunt the player had learned by the end; a passing walker's trace is left out).

### 7 NPCs, bot insight 1.0, The Usual Sinners (n=500 games, 6764 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.024, mean size 0.039. On opposite sides of even odds: 329 (4.9%), the acting value the higher in 37.
- On evil nominees (4170 ballots): judge 0.737, acting 0.707.
- On good nominees (2594 ballots): judge 0.449, acting 0.435.
- Searched killer place-traces: 939. The killer's match visible to the town: 609 (64.9%); only through a haunt no card shows: 330 (35.1%); no match at all: 0 (0.0%).

### 7 NPCs, bot insight 1.0, The Usual Sinners, good lies on (n=500 games, 6579 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.024, mean size 0.039. On opposite sides of even odds: 323 (4.9%), the acting value the higher in 33.
- On evil nominees (3966 ballots): judge 0.741, acting 0.710.
- On good nominees (2613 ballots): judge 0.453, acting 0.441.
- Searched killer place-traces: 935. The killer's match visible to the town: 622 (66.5%); only through a haunt no card shows: 313 (33.5%); no match at all: 0 (0.0%).

### 7 NPCs, passive, The Usual Sinners (n=500 games, 7967 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.027, mean size 0.044. On opposite sides of even odds: 384 (4.8%), the acting value the higher in 37.
- On evil nominees (4429 ballots): judge 0.726, acting 0.685.
- On good nominees (3538 ballots): judge 0.438, acting 0.428.

### 7 NPCs, passive, The Usual Sinners, good lies on (n=500 games, 7809 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.028, mean size 0.045. On opposite sides of even odds: 392 (5.0%), the acting value the higher in 48.
- On evil nominees (4340 ballots): judge 0.724, acting 0.684.
- On good nominees (3469 ballots): judge 0.443, acting 0.430.

### 10 NPCs, bot insight 1.0, The Usual Sinners (n=500 games, 16856 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.026, mean size 0.041. On opposite sides of even odds: 876 (5.2%), the acting value the higher in 77.
- On evil nominees (9620 ballots): judge 0.703, acting 0.669.
- On good nominees (7236 ballots): judge 0.461, acting 0.445.
- Searched killer place-traces: 1425. The killer's match visible to the town: 871 (61.1%); only through a haunt no card shows: 554 (38.9%); no match at all: 0 (0.0%).

### 10 NPCs, bot insight 1.0, The Usual Sinners, good lies on (n=500 games, 16528 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.027, mean size 0.042. On opposite sides of even odds: 865 (5.2%), the acting value the higher in 84.
- On evil nominees (9321 ballots): judge 0.704, acting 0.668.
- On good nominees (7207 ballots): judge 0.458, acting 0.443.
- Searched killer place-traces: 1433. The killer's match visible to the town: 882 (61.5%); only through a haunt no card shows: 551 (38.5%); no match at all: 0 (0.0%).

### 10 NPCs, passive, The Usual Sinners (n=500 games, 19242 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.030, mean size 0.045. On opposite sides of even odds: 1105 (5.7%), the acting value the higher in 82.
- On evil nominees (10355 ballots): judge 0.681, acting 0.640.
- On good nominees (8887 ballots): judge 0.457, acting 0.441.

### 10 NPCs, passive, The Usual Sinners, good lies on (n=500 games, 19041 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.031, mean size 0.046. On opposite sides of even odds: 1093 (5.7%), the acting value the higher in 73.
- On evil nominees (10221 ballots): judge 0.677, acting 0.635.
- On good nominees (8820 ballots): judge 0.459, acting 0.442.

## Where rapport, credibility and NPC trust come from

Every change to the three values, by the event that made it (sim/value_tally.gd). Share of movement is the source's absolute change over the value's total; a source at 40% or more is flagged dominant, under 1% near zero. Bot and passive cells are separate: a passive player does almost nothing, so its rapport and credibility rows show the town's own drift, not "no effect". Credibility moves only at dawn, toward the track record's target; "track record: <kind>" is each kind of claim's exact share of that move, beside the pull toward the middle, the declaration offset and the clamp.

### 7 NPCs, bot insight 1.0, The Usual Sinners (n=500 games)

**Rapport (NPCs' trust in the player):** per game, net +0.339, total movement 1.208.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| a civil conversation with the Demonologist | 21.9% | 6.62 | +0.0400 | +0.2645 |  |
| the Demonologist nominated me | 20.1% | 1.62 | -0.1500 | -0.2429 |  |
| the Demonologist voted to hang me | 7.6% | 1.14 | -0.0800 | -0.0912 |  |
| the Demonologist voted to spare me | 6.6% | 2.00 | +0.0400 | +0.0799 |  |
| shared their gift with the Demonologist | 4.6% | 1.84 | +0.0300 | +0.0553 |  |
| the Demonologist spared me | 4.2% | 0.34 | +0.1484 | +0.0508 |  |
| time softens past slights | 3.9% | 2.17 | +0.0219 | +0.0476 |  |
| the presented reports support the argument | 3.8% | 2.29 | +0.0200 | +0.0457 |  |
| the Demonologist kept their word | 3.6% | 0.90 | +0.0481 | +0.0433 |  |
| the Demonologist spared <someone>, whom I trust | 3.0% | 0.60 | +0.0600 | +0.0361 |  |
| the Demonologist warded their door | 2.5% | 0.60 | +0.0500 | +0.0298 |  |
| the Demonologist overruled my nomination | 2.3% | 0.34 | -0.0811 | -0.0277 |  |
| the Demonologist offered to watch over me tonight | 2.1% | 0.85 | +0.0300 | +0.0254 |  |
| the Demonologist's ward stopped the Demon at my door | 1.8% | 0.11 | +0.1997 | +0.0216 |  |
| the Demonologist agreed with me | 1.4% | 0.85 | +0.0200 | +0.0171 |  |
| the Demonologist disagreed with me | 1.4% | 0.56 | -0.0300 | -0.0168 |  |
| the Demonologist offered to keep watch for me tonight | 1.4% | 0.56 | +0.0300 | +0.0167 |  |
| the Demonologist was proven right about <someone> | 1.2% | 0.13 | +0.1122 | +0.0150 |  |
| pressed with # questions today | 1.1% | 0.37 | -0.0373 | -0.0139 |  |
| grief: the Demonologist nominated <someone> | 1.0% | 0.07 | -0.1676 | -0.0121 | near zero |
| grief: the Demonologist voted to hang <someone> | 0.7% | 0.08 | -0.1048 | -0.0088 | near zero |
| the Demonologist broke my confidence at the meeting | 0.7% | 0.05 | -0.1744 | -0.0084 | near zero |
| apology: the Demonologist voted to hang me | 0.5% | 0.16 | +0.0395 | +0.0063 | near zero |
| the Demonologist padded a case with thin circumstantial smears | 0.5% | 0.68 | -0.0082 | -0.0056 | near zero |
| apology: the Demonologist disagreed with me | 0.5% | 0.37 | +0.0150 | +0.0055 | near zero |
| apology: the Demonologist nominated me | 0.4% | 0.12 | +0.0375 | +0.0044 | near zero |
| pressed again before the town about night #, when they were home | 0.2% | 0.05 | -0.0408 | -0.0022 | near zero |
| apology: pressed with # questions today | 0.2% | 0.10 | +0.0207 | +0.0020 | near zero |
| the Demonologist broke their word | 0.1% | 0.02 | -0.0800 | -0.0016 | near zero |
| the Demonologist took stock of <someone> as I do | 0.1% | 0.08 | +0.0199 | +0.0016 | near zero |
| apology: the Demonologist overruled my nomination | 0.1% | 0.03 | +0.0406 | +0.0014 | near zero |
| the Demonologist took stock of <someone> otherwise | 0.1% | 0.03 | -0.0300 | -0.0010 | near zero |
| apology: grief: the Demonologist voted to hang <someone> | 0.1% | 0.02 | +0.0422 | +0.0009 | near zero |
| the Demonologist pressed me with evidence | 0.1% | 0.02 | -0.0532 | -0.0009 | near zero |
| the Demonologist kept my secret today | 0.1% | 0.02 | +0.0431 | +0.0008 | near zero |
| apology: grief: the Demonologist nominated <someone> | 0.1% | 0.02 | +0.0442 | +0.0007 | near zero |
| the Demonologist spared <someone>, whom I suspect | 0.0% | 0.01 | -0.1000 | -0.0006 | near zero |
| the presented reports argue against the claim | 0.0% | 0.02 | -0.0200 | -0.0004 | near zero |
| the Demonologist backed hanging <someone>, an innocent friend | 0.0% | 0.01 | -0.0600 | -0.0004 | near zero |
| apology: the Demonologist pressed me with evidence | 0.0% | 0.01 | +0.0209 | +0.0003 | near zero |
| apology: the Demonologist broke my confidence at the meeting | 0.0% | 0.00 | +0.0510 | +0.0002 | near zero |
| apology: the Demonologist broke their word | 0.0% | 0.00 | +0.0400 | +0.0002 | near zero |
| apology: pressed again before the town about night #, when they were home | 0.0% | 0.00 | +0.0325 | +0.0001 | near zero |
| apology: the Demonologist backed hanging <someone>, an innocent friend | 0.0% | 0.00 | +0.0300 | +0.0001 | near zero |
| the Demonologist pressed me before the town without cause | 0.0% | 0.00 | -0.0300 | -0.0001 | near zero |

**Credibility (the player's track record):** per game, net +0.059, total movement 0.283.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| track record: presented case | 31.8% | 3.37 | -0.0021 | -0.0071 |  |
| track record: voted to hang | 20.9% | 2.71 | +0.0094 | +0.0255 |  |
| track record: nomination | 16.8% | 1.66 | +0.0150 | +0.0249 |  |
| pull toward the middle | 14.7% | 2.75 | -0.0046 | -0.0127 |  |
| track record: direct claim (accuse or defend) | 6.6% | 0.80 | +0.0118 | +0.0094 |  |
| track record: scorched sigil | 5.2% | 0.30 | +0.0493 | +0.0147 |  |
| track record: bare nomination | 2.8% | 0.35 | +0.0100 | +0.0035 |  |
| track record: answered a question | 0.8% | 0.20 | +0.0021 | +0.0004 | near zero |
| track record: said in conversation | 0.4% | 0.07 | +0.0097 | +0.0006 | near zero |
| track record: took stock at the meeting | 0.0% | 0.00 | -0.0051 | -0.0000 | near zero |

**NPCs' trust in each other:** per game, net -1.870, total movement 4.426.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| voted to hang me | 20.3% | 9.35 | -0.0962 | -0.8997 |  |
| accused me | 18.9% | 8.57 | -0.0978 | -0.8380 |  |
| nominated me | 16.1% | 3.21 | -0.2218 | -0.7128 |  |
| agreement | 11.5% | 25.37 | +0.0200 | +0.5072 |  |
| accused me (sighting) | 8.6% | 1.04 | -0.3639 | -0.3785 |  |
| voted to spare me | 6.2% | 9.08 | +0.0300 | +0.2722 |  |
| reading confirmed (known) | 3.5% | 1.05 | +0.1480 | +0.1554 |  |
| private share (gossip bond) | 3.0% | 6.63 | +0.0187 | +0.1242 |  |
| accused me (reading) | 2.8% | 0.48 | -0.2597 | -0.1236 |  |
| hid an unrequited love | 2.4% | 0.37 | -0.2883 | -0.1072 |  |
| confided in (listener) | 1.4% | 0.76 | +0.0799 | +0.0605 |  |
| reading confirmed (small) | 1.3% | 1.45 | +0.0399 | +0.0579 |  |
| reading confirmed (moderate) | 1.2% | 0.67 | +0.0797 | +0.0531 |  |
| reading about others clashed with mine | 1.1% | 0.17 | -0.2908 | -0.0494 |  |
| confided in (teller) | 0.7% | 0.76 | +0.0400 | +0.0303 | near zero |
| caught lying about another | 0.5% | 0.05 | -0.4351 | -0.0218 | near zero |
| grief: nominated a friend | 0.2% | 0.10 | -0.1047 | -0.0105 | near zero |
| warden save (warden) | 0.2% | 0.08 | +0.0973 | +0.0078 | near zero |
| warden save (saved) | 0.1% | 0.06 | +0.0882 | +0.0049 | near zero |
| warden save (doubted) | 0.0% | 0.02 | -0.0500 | -0.0012 | near zero |
| passed on a dead soul's reading that clashed with what they told me | 0.0% | 0.00 | -0.3705 | -0.0007 | near zero |
| warden save (withdrawn) | 0.0% | 0.00 | -0.1000 | -0.0002 | near zero |

### 7 NPCs, bot insight 1.0, The Usual Sinners, good lies on (n=500 games)

**Rapport (NPCs' trust in the player):** per game, net +0.337, total movement 1.187.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| a civil conversation with the Demonologist | 22.2% | 6.59 | +0.0400 | +0.2633 |  |
| the Demonologist nominated me | 20.4% | 1.61 | -0.1500 | -0.2421 |  |
| the Demonologist voted to hang me | 7.2% | 1.06 | -0.0800 | -0.0850 |  |
| the Demonologist voted to spare me | 6.9% | 2.04 | +0.0399 | +0.0815 |  |
| shared their gift with the Demonologist | 4.7% | 1.84 | +0.0300 | +0.0553 |  |
| the Demonologist spared me | 4.4% | 0.35 | +0.1498 | +0.0518 |  |
| the presented reports support the argument | 3.8% | 2.25 | +0.0200 | +0.0450 |  |
| time softens past slights | 3.7% | 2.12 | +0.0208 | +0.0439 |  |
| the Demonologist kept their word | 3.6% | 0.89 | +0.0477 | +0.0424 |  |
| the Demonologist spared <someone>, whom I trust | 3.0% | 0.60 | +0.0600 | +0.0360 |  |
| the Demonologist warded their door | 2.5% | 0.58 | +0.0500 | +0.0291 |  |
| the Demonologist overruled my nomination | 2.4% | 0.35 | -0.0810 | -0.0280 |  |
| the Demonologist offered to watch over me tonight | 2.1% | 0.84 | +0.0300 | +0.0251 |  |
| the Demonologist's ward stopped the Demon at my door | 1.9% | 0.11 | +0.1987 | +0.0223 |  |
| the Demonologist disagreed with me | 1.4% | 0.54 | -0.0300 | -0.0163 |  |
| the Demonologist agreed with me | 1.4% | 0.81 | +0.0200 | +0.0162 |  |
| the Demonologist offered to keep watch for me tonight | 1.3% | 0.52 | +0.0300 | +0.0157 |  |
| pressed with # questions today | 1.1% | 0.35 | -0.0382 | -0.0134 |  |
| the Demonologist was proven right about <someone> | 1.0% | 0.11 | +0.1104 | +0.0119 |  |
| grief: the Demonologist nominated <someone> | 0.9% | 0.06 | -0.1619 | -0.0104 | near zero |
| the Demonologist broke my confidence at the meeting | 0.7% | 0.05 | -0.1801 | -0.0083 | near zero |
| grief: the Demonologist voted to hang <someone> | 0.6% | 0.07 | -0.0993 | -0.0072 | near zero |
| the Demonologist padded a case with thin circumstantial smears | 0.6% | 0.81 | -0.0081 | -0.0066 | near zero |
| apology: the Demonologist disagreed with me | 0.5% | 0.37 | +0.0150 | +0.0056 | near zero |
| apology: the Demonologist voted to hang me | 0.4% | 0.13 | +0.0397 | +0.0052 | near zero |
| apology: the Demonologist nominated me | 0.3% | 0.10 | +0.0375 | +0.0037 | near zero |
| the Demonologist broke their word | 0.2% | 0.03 | -0.0800 | -0.0024 | near zero |
| apology: pressed with # questions today | 0.2% | 0.10 | +0.0213 | +0.0022 | near zero |
| pressed again before the town about night #, when they were home | 0.2% | 0.04 | -0.0439 | -0.0018 | near zero |
| apology: the Demonologist overruled my nomination | 0.1% | 0.03 | +0.0412 | +0.0014 | near zero |
| the Demonologist took stock of <someone> as I do | 0.1% | 0.06 | +0.0199 | +0.0012 | near zero |
| the Demonologist spared <someone>, whom I suspect | 0.1% | 0.01 | -0.1000 | -0.0010 | near zero |
| the Demonologist took stock of <someone> otherwise | 0.1% | 0.03 | -0.0300 | -0.0008 | near zero |
| apology: grief: the Demonologist voted to hang <someone> | 0.1% | 0.02 | +0.0411 | +0.0008 | near zero |
| the Demonologist pressed me with evidence | 0.1% | 0.01 | -0.0524 | -0.0007 | near zero |
| the Demonologist backed hanging <someone>, an innocent friend | 0.1% | 0.01 | -0.0600 | -0.0007 | near zero |
| the Demonologist kept my secret today | 0.1% | 0.02 | +0.0436 | +0.0007 | near zero |
| apology: the Demonologist broke my confidence at the meeting | 0.0% | 0.01 | +0.0473 | +0.0004 | near zero |
| the presented reports argue against the claim | 0.0% | 0.02 | -0.0200 | -0.0003 | near zero |
| apology: the Demonologist pressed me with evidence | 0.0% | 0.01 | +0.0197 | +0.0003 | near zero |
| apology: grief: the Demonologist nominated <someone> | 0.0% | 0.00 | +0.0420 | +0.0002 | near zero |
| apology: the Demonologist broke their word | 0.0% | 0.00 | +0.0400 | +0.0002 | near zero |
| the Demonologist pressed me before the town without cause | 0.0% | 0.00 | -0.0300 | -0.0001 | near zero |
| apology: the Demonologist backed hanging <someone>, an innocent friend | 0.0% | 0.00 | +0.0300 | +0.0001 | near zero |
| apology: pressed again before the town about night #, when they were home | 0.0% | 0.00 | +0.0325 | +0.0001 | near zero |

**Credibility (the player's track record):** per game, net +0.059, total movement 0.281.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| track record: presented case | 31.6% | 3.33 | -0.0020 | -0.0068 |  |
| track record: voted to hang | 20.1% | 2.65 | +0.0104 | +0.0276 |  |
| track record: nomination | 17.3% | 1.62 | +0.0119 | +0.0193 |  |
| pull toward the middle | 13.8% | 2.65 | -0.0050 | -0.0132 |  |
| track record: direct claim (accuse or defend) | 6.8% | 0.80 | +0.0108 | +0.0087 |  |
| track record: scorched sigil | 5.9% | 0.33 | +0.0501 | +0.0166 |  |
| track record: bare nomination | 2.8% | 0.32 | +0.0138 | +0.0044 |  |
| track record: answered a question | 1.0% | 0.20 | +0.0028 | +0.0006 | near zero |
| track record: said in conversation | 0.7% | 0.09 | +0.0146 | +0.0013 | near zero |

**NPCs' trust in each other:** per game, net -1.944, total movement 4.439.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| voted to hang me | 20.2% | 9.31 | -0.0964 | -0.8974 |  |
| accused me | 19.0% | 8.60 | -0.0979 | -0.8419 |  |
| nominated me | 16.0% | 3.19 | -0.2223 | -0.7088 |  |
| agreement | 11.1% | 24.71 | +0.0200 | +0.4940 |  |
| accused me (sighting) | 8.5% | 1.05 | -0.3603 | -0.3783 |  |
| voted to spare me | 5.9% | 8.79 | +0.0300 | +0.2636 |  |
| reading confirmed (known) | 3.4% | 1.03 | +0.1482 | +0.1527 |  |
| private share (gossip bond) | 3.0% | 6.56 | +0.0187 | +0.1227 |  |
| accused me (reading) | 2.6% | 0.47 | -0.2453 | -0.1153 |  |
| hid an unrequited love | 2.3% | 0.36 | -0.2834 | -0.1014 |  |
| took back a claim | 1.6% | 0.68 | -0.1019 | -0.0693 |  |
| confided in (listener) | 1.4% | 0.77 | +0.0799 | +0.0615 |  |
| reading confirmed (small) | 1.3% | 1.40 | +0.0399 | +0.0558 |  |
| reading confirmed (moderate) | 1.2% | 0.66 | +0.0796 | +0.0525 |  |
| reading about others clashed with mine | 1.0% | 0.17 | -0.2580 | -0.0444 | near zero |
| confided in (teller) | 0.7% | 0.77 | +0.0400 | +0.0308 | near zero |
| caught lying about another | 0.5% | 0.05 | -0.4391 | -0.0202 | near zero |
| grief: nominated a friend | 0.2% | 0.09 | -0.0991 | -0.0085 | near zero |
| warden save (warden) | 0.1% | 0.06 | +0.0977 | +0.0061 | near zero |
| warden save (saved) | 0.1% | 0.04 | +0.0850 | +0.0037 | near zero |
| passed on a dead soul's reading that clashed with what they told me | 0.0% | 0.00 | -0.3705 | -0.0007 | near zero |
| warden save (doubted) | 0.0% | 0.01 | -0.0500 | -0.0006 | near zero |
| warden save (withdrawn) | 0.0% | 0.00 | -0.1000 | -0.0002 | near zero |

### 7 NPCs, passive, The Usual Sinners (n=500 games)

**Rapport (NPCs' trust in the player):** per game, net +0.258, total movement 0.258.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| the Demonologist voted to spare me | 100.0% | 6.45 | +0.0400 | +0.2582 | dominant |

**Credibility (the player's track record):** no changes recorded.

**NPCs' trust in each other:** per game, net -2.503, total movement 5.368.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| nominated me | 23.7% | 5.77 | -0.2200 | -1.2705 |  |
| accused me | 19.2% | 10.57 | -0.0974 | -1.0291 |  |
| voted to hang me | 18.0% | 10.22 | -0.0947 | -0.9680 |  |
| agreement | 9.6% | 25.69 | +0.0200 | +0.5135 |  |
| accused me (sighting) | 7.3% | 1.12 | -0.3490 | -0.3916 |  |
| voted to spare me | 7.0% | 12.53 | +0.0300 | +0.3756 |  |
| private share (gossip bond) | 3.0% | 8.10 | +0.0186 | +0.1504 |  |
| reading confirmed (known) | 2.8% | 1.01 | +0.1479 | +0.1500 |  |
| accused me (reading) | 2.3% | 0.47 | -0.2610 | -0.1216 |  |
| confided in (listener) | 1.4% | 0.95 | +0.0796 | +0.0759 |  |
| hid an unrequited love | 1.4% | 0.27 | -0.2754 | -0.0744 |  |
| reading confirmed (small) | 1.1% | 1.44 | +0.0400 | +0.0575 |  |
| reading confirmed (moderate) | 1.0% | 0.65 | +0.0797 | +0.0518 | near zero |
| reading about others clashed with mine | 0.9% | 0.18 | -0.2589 | -0.0476 | near zero |
| confided in (teller) | 0.7% | 0.96 | +0.0400 | +0.0383 | near zero |
| caught lying about another | 0.3% | 0.03 | -0.4684 | -0.0150 | near zero |
| grief: nominated a friend | 0.2% | 0.09 | -0.1209 | -0.0114 | near zero |
| warden save (warden) | 0.2% | 0.09 | +0.0963 | +0.0083 | near zero |
| warden save (saved) | 0.1% | 0.06 | +0.0897 | +0.0054 | near zero |
| passed on a dead soul's reading that clashed with what they told me | 0.0% | 0.00 | -0.1520 | -0.0003 | near zero |

### 7 NPCs, passive, The Usual Sinners, good lies on (n=500 games)

**Rapport (NPCs' trust in the player):** per game, net +0.256, total movement 0.256.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| the Demonologist voted to spare me | 100.0% | 6.39 | +0.0400 | +0.2557 | dominant |

**Credibility (the player's track record):** no changes recorded.

**NPCs' trust in each other:** per game, net -2.590, total movement 5.391.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| nominated me | 23.3% | 5.72 | -0.2196 | -1.2567 |  |
| accused me | 18.9% | 10.47 | -0.0971 | -1.0172 |  |
| voted to hang me | 17.9% | 10.15 | -0.0948 | -0.9623 |  |
| agreement | 9.3% | 25.19 | +0.0200 | +0.5034 |  |
| accused me (sighting) | 7.5% | 1.17 | -0.3463 | -0.4044 |  |
| voted to spare me | 6.8% | 12.18 | +0.0300 | +0.3651 |  |
| private share (gossip bond) | 2.9% | 7.82 | +0.0186 | +0.1450 |  |
| reading confirmed (known) | 2.8% | 1.02 | +0.1477 | +0.1512 |  |
| accused me (reading) | 2.0% | 0.42 | -0.2550 | -0.1076 |  |
| took back a claim | 1.6% | 0.84 | -0.1048 | -0.0885 |  |
| confided in (listener) | 1.4% | 0.94 | +0.0796 | +0.0748 |  |
| hid an unrequited love | 1.4% | 0.28 | -0.2620 | -0.0728 |  |
| reading confirmed (small) | 1.0% | 1.40 | +0.0400 | +0.0560 |  |
| reading confirmed (moderate) | 0.9% | 0.61 | +0.0797 | +0.0486 | near zero |
| reading about others clashed with mine | 0.9% | 0.17 | -0.2646 | -0.0460 | near zero |
| confided in (teller) | 0.7% | 0.94 | +0.0400 | +0.0376 | near zero |
| caught lying about another | 0.4% | 0.04 | -0.4657 | -0.0196 | near zero |
| grief: nominated a friend | 0.2% | 0.09 | -0.1056 | -0.0091 | near zero |
| warden save (warden) | 0.2% | 0.08 | +0.0983 | +0.0083 | near zero |
| warden save (saved) | 0.1% | 0.06 | +0.0871 | +0.0049 | near zero |
| passed on a dead soul's reading that clashed with what they told me | 0.0% | 0.00 | -0.1520 | -0.0003 | near zero |

### 10 NPCs, bot insight 1.0, The Usual Sinners (n=500 games)

**Rapport (NPCs' trust in the player):** per game, net +0.508, total movement 1.943.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| the Demonologist nominated me | 20.2% | 2.62 | -0.1500 | -0.3932 |  |
| a civil conversation with the Demonologist | 18.3% | 8.88 | +0.0400 | +0.3552 |  |
| the Demonologist voted to hang me | 8.6% | 2.09 | -0.0800 | -0.1672 |  |
| the Demonologist voted to spare me | 8.0% | 3.90 | +0.0400 | +0.1557 |  |
| time softens past slights | 5.5% | 4.99 | +0.0215 | +0.1073 |  |
| the presented reports support the argument | 4.0% | 3.87 | +0.0200 | +0.0773 |  |
| the Demonologist spared <someone>, whom I trust | 3.8% | 1.22 | +0.0600 | +0.0733 |  |
| shared their gift with the Demonologist | 3.7% | 2.38 | +0.0300 | +0.0715 |  |
| the Demonologist spared me | 3.5% | 0.46 | +0.1486 | +0.0681 |  |
| the Demonologist was proven right about <someone> | 3.5% | 0.60 | +0.1138 | +0.0678 |  |
| the Demonologist kept their word | 2.9% | 1.29 | +0.0431 | +0.0557 |  |
| the Demonologist warded their door | 2.0% | 0.77 | +0.0500 | +0.0386 |  |
| the Demonologist overruled my nomination | 1.9% | 0.46 | -0.0811 | -0.0372 |  |
| the Demonologist offered to keep watch for me tonight | 1.4% | 0.92 | +0.0300 | +0.0275 |  |
| the Demonologist agreed with me | 1.3% | 1.31 | +0.0200 | +0.0262 |  |
| the Demonologist offered to watch over me tonight | 1.2% | 0.80 | +0.0300 | +0.0240 |  |
| pressed with # questions today | 1.2% | 0.62 | -0.0383 | -0.0238 |  |
| the Demonologist disagreed with me | 1.1% | 0.71 | -0.0300 | -0.0212 |  |
| the Demonologist's ward stopped the Demon at my door | 1.0% | 0.10 | +0.1967 | +0.0189 | near zero |
| the Demonologist took stock of <someone> as I do | 0.9% | 0.89 | +0.0200 | +0.0177 | near zero |
| grief: the Demonologist nominated <someone> | 0.8% | 0.09 | -0.1785 | -0.0154 | near zero |
| the Demonologist took stock of <someone> otherwise | 0.7% | 0.47 | -0.0300 | -0.0140 | near zero |
| grief: the Demonologist voted to hang <someone> | 0.7% | 0.12 | -0.1134 | -0.0136 | near zero |
| apology: the Demonologist voted to hang me | 0.7% | 0.33 | +0.0394 | +0.0131 | near zero |
| the Demonologist padded a case with thin circumstantial smears | 0.6% | 1.44 | -0.0078 | -0.0112 | near zero |
| apology: the Demonologist nominated me | 0.4% | 0.23 | +0.0375 | +0.0087 | near zero |
| apology: the Demonologist disagreed with me | 0.3% | 0.45 | +0.0150 | +0.0067 | near zero |
| the Demonologist broke my confidence at the meeting | 0.3% | 0.04 | -0.1592 | -0.0064 | near zero |
| apology: pressed with # questions today | 0.2% | 0.19 | +0.0209 | +0.0040 | near zero |
| the Demonologist backed hanging <someone>, an innocent friend | 0.2% | 0.05 | -0.0600 | -0.0030 | near zero |
| pressed again before the town about night #, when they were home | 0.1% | 0.07 | -0.0403 | -0.0028 | near zero |
| the Demonologist broke their word | 0.1% | 0.03 | -0.0800 | -0.0026 | near zero |
| apology: the Demonologist overruled my nomination | 0.1% | 0.06 | +0.0397 | +0.0023 | near zero |
| the presented reports argue against the claim | 0.1% | 0.11 | -0.0200 | -0.0022 | near zero |
| the Demonologist spared <someone>, whom I suspect | 0.1% | 0.02 | -0.1000 | -0.0018 | near zero |
| apology: grief: the Demonologist voted to hang <someone> | 0.1% | 0.04 | +0.0404 | +0.0018 | near zero |
| the Demonologist pressed me with evidence | 0.1% | 0.03 | -0.0578 | -0.0017 | near zero |
| apology: grief: the Demonologist nominated <someone> | 0.1% | 0.03 | +0.0477 | +0.0014 | near zero |
| the Demonologist kept my secret today | 0.0% | 0.02 | +0.0390 | +0.0009 | near zero |
| apology: the Demonologist took stock of <someone> otherwise | 0.0% | 0.05 | +0.0150 | +0.0008 | near zero |
| apology: the Demonologist pressed me with evidence | 0.0% | 0.03 | +0.0230 | +0.0006 | near zero |
| apology: the Demonologist broke their word | 0.0% | 0.01 | +0.0400 | +0.0003 | near zero |
| apology: the Demonologist backed hanging <someone>, an innocent friend | 0.0% | 0.01 | +0.0300 | +0.0002 | near zero |
| the Demonologist pressed me before the town without cause | 0.0% | 0.01 | -0.0300 | -0.0002 | near zero |
| apology: pressed again before the town about night #, when they were home | 0.0% | 0.01 | +0.0205 | +0.0001 | near zero |
| apology: the Demonologist spared <someone>, whom I suspect | 0.0% | 0.00 | +0.0500 | +0.0001 | near zero |

**Credibility (the player's track record):** per game, net +0.165, total movement 0.794.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| track record: presented case | 26.0% | 8.52 | -0.0038 | -0.0325 |  |
| pull toward the middle | 19.6% | 9.85 | -0.0066 | -0.0647 |  |
| track record: voted to hang | 19.3% | 8.87 | +0.0101 | +0.0896 |  |
| track record: nomination | 16.2% | 5.24 | +0.0163 | +0.0856 |  |
| track record: direct claim (accuse or defend) | 6.9% | 2.87 | +0.0063 | +0.0181 |  |
| track record: bare nomination | 5.4% | 1.85 | +0.0129 | +0.0238 |  |
| track record: scorched sigil | 4.5% | 0.79 | +0.0449 | +0.0356 |  |
| track record: answered a question | 0.7% | 0.52 | +0.0036 | +0.0019 | near zero |
| track record: took stock at the meeting | 0.7% | 0.47 | +0.0065 | +0.0031 | near zero |
| track record: said in conversation | 0.6% | 0.30 | +0.0143 | +0.0043 | near zero |

**NPCs' trust in each other:** per game, net -2.454, total movement 10.124.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| voted to hang me | 21.4% | 22.40 | -0.0969 | -2.1714 |  |
| agreement | 18.4% | 92.94 | +0.0200 | +1.8579 |  |
| accused me | 14.5% | 15.10 | -0.0974 | -1.4710 |  |
| nominated me | 13.5% | 6.05 | -0.2255 | -1.3653 |  |
| voted to spare me | 7.8% | 26.30 | +0.0300 | +0.7884 |  |
| accused me (sighting) | 5.7% | 1.70 | -0.3383 | -0.5758 |  |
| private share (gossip bond) | 3.8% | 19.30 | +0.0182 | +0.3512 |  |
| reading confirmed (small) | 2.0% | 5.18 | +0.0400 | +0.2072 |  |
| hid an unrequited love | 2.0% | 0.78 | -0.2541 | -0.1982 |  |
| reading confirmed (known) | 1.9% | 1.29 | +0.1475 | +0.1902 |  |
| accused me (reading) | 1.8% | 0.72 | -0.2574 | -0.1843 |  |
| reading about others clashed with mine | 1.7% | 0.56 | -0.3025 | -0.1700 |  |
| reading confirmed (moderate) | 1.6% | 2.05 | +0.0797 | +0.1632 |  |
| confided in (listener) | 1.6% | 1.98 | +0.0799 | +0.1579 |  |
| caught lying about another | 1.1% | 0.27 | -0.4172 | -0.1126 |  |
| confided in (teller) | 0.8% | 1.97 | +0.0399 | +0.0787 | near zero |
| grief: nominated a friend | 0.2% | 0.16 | -0.1146 | -0.0188 | near zero |
| warden save (warden) | 0.1% | 0.16 | +0.0960 | +0.0150 | near zero |
| warden save (saved) | 0.1% | 0.10 | +0.0812 | +0.0080 | near zero |
| passed on a dead soul's reading that clashed with what they told me | 0.0% | 0.00 | -0.5225 | -0.0021 | near zero |
| warden save (doubted) | 0.0% | 0.04 | -0.0500 | -0.0019 | near zero |
| warden save (withdrawn) | 0.0% | 0.00 | -0.1000 | -0.0004 | near zero |

### 10 NPCs, bot insight 1.0, The Usual Sinners, good lies on (n=500 games)

**Rapport (NPCs' trust in the player):** per game, net +0.478, total movement 1.920.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| the Demonologist nominated me | 20.4% | 2.61 | -0.1500 | -0.3909 |  |
| a civil conversation with the Demonologist | 18.4% | 8.86 | +0.0400 | +0.3542 |  |
| the Demonologist voted to hang me | 8.7% | 2.09 | -0.0800 | -0.1670 |  |
| the Demonologist voted to spare me | 8.0% | 3.83 | +0.0399 | +0.1527 |  |
| time softens past slights | 5.4% | 5.00 | +0.0209 | +0.1043 |  |
| shared their gift with the Demonologist | 3.8% | 2.43 | +0.0300 | +0.0728 |  |
| the presented reports support the argument | 3.7% | 3.51 | +0.0200 | +0.0701 |  |
| the Demonologist spared <someone>, whom I trust | 3.6% | 1.17 | +0.0599 | +0.0698 |  |
| the Demonologist spared me | 3.5% | 0.45 | +0.1487 | +0.0675 |  |
| the Demonologist was proven right about <someone> | 3.3% | 0.56 | +0.1133 | +0.0639 |  |
| the Demonologist kept their word | 2.9% | 1.30 | +0.0423 | +0.0552 |  |
| the Demonologist warded their door | 2.0% | 0.77 | +0.0500 | +0.0384 |  |
| the Demonologist overruled my nomination | 1.9% | 0.46 | -0.0813 | -0.0371 |  |
| the Demonologist offered to keep watch for me tonight | 1.4% | 0.91 | +0.0299 | +0.0271 |  |
| the Demonologist agreed with me | 1.3% | 1.28 | +0.0200 | +0.0257 |  |
| the Demonologist offered to watch over me tonight | 1.3% | 0.81 | +0.0300 | +0.0242 |  |
| the Demonologist disagreed with me | 1.1% | 0.73 | -0.0300 | -0.0220 |  |
| pressed with # questions today | 1.1% | 0.56 | -0.0383 | -0.0216 |  |
| grief: the Demonologist nominated <someone> | 1.1% | 0.12 | -0.1844 | -0.0214 |  |
| the Demonologist's ward stopped the Demon at my door | 0.9% | 0.09 | +0.2000 | +0.0180 | near zero |
| the Demonologist took stock of <someone> as I do | 0.9% | 0.86 | +0.0200 | +0.0172 | near zero |
| the Demonologist took stock of <someone> otherwise | 0.8% | 0.49 | -0.0300 | -0.0146 | near zero |
| grief: the Demonologist voted to hang <someone> | 0.7% | 0.14 | -0.0979 | -0.0133 | near zero |
| apology: the Demonologist voted to hang me | 0.6% | 0.31 | +0.0388 | +0.0119 | near zero |
| the Demonologist padded a case with thin circumstantial smears | 0.6% | 1.45 | -0.0079 | -0.0115 | near zero |
| apology: the Demonologist disagreed with me | 0.4% | 0.49 | +0.0150 | +0.0074 | near zero |
| apology: the Demonologist nominated me | 0.4% | 0.19 | +0.0375 | +0.0071 | near zero |
| the Demonologist broke my confidence at the meeting | 0.3% | 0.03 | -0.1739 | -0.0049 | near zero |
| apology: pressed with # questions today | 0.2% | 0.18 | +0.0205 | +0.0036 | near zero |
| the Demonologist backed hanging <someone>, an innocent friend | 0.2% | 0.06 | -0.0600 | -0.0036 | near zero |
| pressed again before the town about night #, when they were home | 0.2% | 0.08 | -0.0415 | -0.0034 | near zero |
| the Demonologist broke their word | 0.2% | 0.04 | -0.0800 | -0.0034 | near zero |
| the presented reports argue against the claim | 0.1% | 0.14 | -0.0200 | -0.0029 | near zero |
| the Demonologist spared <someone>, whom I suspect | 0.1% | 0.02 | -0.1000 | -0.0022 | near zero |
| apology: the Demonologist overruled my nomination | 0.1% | 0.05 | +0.0413 | +0.0019 | near zero |
| apology: grief: the Demonologist nominated <someone> | 0.1% | 0.03 | +0.0514 | +0.0016 | near zero |
| the Demonologist pressed me with evidence | 0.1% | 0.02 | -0.0591 | -0.0014 | near zero |
| apology: grief: the Demonologist voted to hang <someone> | 0.1% | 0.03 | +0.0345 | +0.0012 | near zero |
| the Demonologist kept my secret today | 0.0% | 0.02 | +0.0393 | +0.0009 | near zero |
| apology: the Demonologist took stock of <someone> otherwise | 0.0% | 0.05 | +0.0150 | +0.0008 | near zero |
| apology: the Demonologist broke their word | 0.0% | 0.01 | +0.0400 | +0.0006 | near zero |
| apology: the Demonologist backed hanging <someone>, an innocent friend | 0.0% | 0.01 | +0.0300 | +0.0004 | near zero |
| apology: the Demonologist pressed me with evidence | 0.0% | 0.02 | +0.0209 | +0.0004 | near zero |
| apology: pressed again before the town about night #, when they were home | 0.0% | 0.01 | +0.0178 | +0.0001 | near zero |
| apology: the Demonologist broke my confidence at the meeting | 0.0% | 0.00 | +0.0515 | +0.0001 | near zero |
| apology: the Demonologist spared <someone>, whom I suspect | 0.0% | 0.00 | +0.0500 | +0.0001 | near zero |
| the Demonologist pressed me before the town without cause | 0.0% | 0.00 | -0.0300 | -0.0001 | near zero |

**Credibility (the player's track record):** per game, net +0.159, total movement 0.776.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| track record: presented case | 25.5% | 8.31 | -0.0019 | -0.0159 |  |
| track record: voted to hang | 20.5% | 9.20 | +0.0102 | +0.0936 |  |
| pull toward the middle | 19.4% | 9.71 | -0.0071 | -0.0687 |  |
| track record: nomination | 16.1% | 5.33 | +0.0141 | +0.0750 |  |
| track record: direct claim (accuse or defend) | 7.0% | 2.90 | +0.0055 | +0.0160 |  |
| track record: bare nomination | 4.8% | 1.67 | +0.0114 | +0.0191 |  |
| track record: scorched sigil | 4.6% | 0.79 | +0.0446 | +0.0354 |  |
| track record: said in conversation | 0.8% | 0.34 | +0.0053 | +0.0018 | near zero |
| track record: took stock at the meeting | 0.7% | 0.52 | +0.0053 | +0.0027 | near zero |
| track record: answered a question | 0.7% | 0.53 | +0.0006 | +0.0003 | near zero |

**NPCs' trust in each other:** per game, net -2.661, total movement 10.191.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| voted to hang me | 21.3% | 22.37 | -0.0970 | -2.1713 |  |
| agreement | 18.0% | 91.64 | +0.0200 | +1.8319 |  |
| accused me | 14.3% | 14.92 | -0.0976 | -1.4555 |  |
| nominated me | 13.4% | 6.04 | -0.2255 | -1.3622 |  |
| voted to spare me | 7.5% | 25.46 | +0.0300 | +0.7628 |  |
| accused me (sighting) | 5.6% | 1.71 | -0.3319 | -0.5689 |  |
| private share (gossip bond) | 3.7% | 19.12 | +0.0182 | +0.3489 |  |
| reading confirmed (small) | 2.0% | 5.09 | +0.0399 | +0.2032 |  |
| hid an unrequited love | 2.0% | 0.77 | -0.2631 | -0.2021 |  |
| took back a claim | 1.9% | 1.82 | -0.1051 | -0.1917 |  |
| reading confirmed (known) | 1.9% | 1.29 | +0.1482 | +0.1909 |  |
| accused me (reading) | 1.8% | 0.71 | -0.2616 | -0.1847 |  |
| confided in (listener) | 1.5% | 1.94 | +0.0798 | +0.1551 |  |
| reading confirmed (moderate) | 1.5% | 1.94 | +0.0798 | +0.1545 |  |
| reading about others clashed with mine | 1.4% | 0.52 | -0.2678 | -0.1403 |  |
| caught lying about another | 1.1% | 0.26 | -0.4351 | -0.1123 |  |
| confided in (teller) | 0.8% | 1.95 | +0.0399 | +0.0778 | near zero |
| grief: nominated a friend | 0.2% | 0.17 | -0.0991 | -0.0170 | near zero |
| warden save (warden) | 0.2% | 0.16 | +0.0940 | +0.0154 | near zero |
| warden save (saved) | 0.1% | 0.10 | +0.0784 | +0.0080 | near zero |
| warden save (doubted) | 0.0% | 0.04 | -0.0468 | -0.0020 | near zero |
| passed on a dead soul's reading that clashed with what they told me | 0.0% | 0.00 | -0.5225 | -0.0010 | near zero |
| warden save (withdrawn) | 0.0% | 0.01 | -0.1000 | -0.0010 | near zero |

### 10 NPCs, passive, The Usual Sinners (n=500 games)

**Rapport (NPCs' trust in the player):** per game, net +0.431, total movement 0.431.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| the Demonologist voted to spare me | 100.0% | 10.78 | +0.0400 | +0.4310 | dominant |

**Credibility (the player's track record):** no changes recorded.

**NPCs' trust in each other:** per game, net -3.287, total movement 11.713.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| voted to hang me | 19.9% | 24.48 | -0.0954 | -2.3359 |  |
| nominated me | 19.2% | 9.97 | -0.2260 | -2.2521 |  |
| agreement | 16.4% | 95.95 | +0.0200 | +1.9182 |  |
| accused me | 14.2% | 17.08 | -0.0973 | -1.6619 |  |
| voted to spare me | 8.7% | 33.86 | +0.0300 | +1.0145 |  |
| accused me (sighting) | 5.2% | 1.86 | -0.3284 | -0.6121 |  |
| private share (gossip bond) | 3.6% | 20.94 | +0.0182 | +0.3820 |  |
| reading confirmed (small) | 1.8% | 5.38 | +0.0399 | +0.2151 |  |
| accused me (reading) | 1.7% | 0.76 | -0.2576 | -0.1953 |  |
| reading confirmed (moderate) | 1.6% | 2.38 | +0.0795 | +0.1890 |  |
| reading confirmed (known) | 1.6% | 1.27 | +0.1473 | +0.1865 |  |
| confided in (listener) | 1.5% | 2.22 | +0.0799 | +0.1770 |  |
| hid an unrequited love | 1.3% | 0.58 | -0.2698 | -0.1554 |  |
| reading about others clashed with mine | 1.3% | 0.50 | -0.2941 | -0.1476 |  |
| confided in (teller) | 0.8% | 2.21 | +0.0400 | +0.0881 | near zero |
| caught lying about another | 0.7% | 0.20 | -0.4094 | -0.0835 | near zero |
| grief: nominated a friend | 0.3% | 0.34 | -0.1107 | -0.0381 | near zero |
| warden save (warden) | 0.1% | 0.15 | +0.0975 | +0.0150 | near zero |
| warden save (saved) | 0.1% | 0.11 | +0.0838 | +0.0092 | near zero |

### 10 NPCs, passive, The Usual Sinners, good lies on (n=500 games)

**Rapport (NPCs' trust in the player):** per game, net +0.422, total movement 0.422.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| the Demonologist voted to spare me | 100.0% | 10.54 | +0.0400 | +0.4215 | dominant |

**Credibility (the player's track record):** no changes recorded.

**NPCs' trust in each other:** per game, net -3.389, total movement 11.721.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| voted to hang me | 19.5% | 23.89 | -0.0955 | -2.2808 |  |
| nominated me | 18.8% | 9.78 | -0.2254 | -2.2053 |  |
| agreement | 16.2% | 95.12 | +0.0200 | +1.9013 |  |
| accused me | 13.9% | 16.73 | -0.0975 | -1.6317 |  |
| voted to spare me | 8.6% | 33.64 | +0.0300 | +1.0082 |  |
| accused me (sighting) | 5.2% | 1.92 | -0.3180 | -0.6118 |  |
| private share (gossip bond) | 3.5% | 20.73 | +0.0180 | +0.3739 |  |
| took back a claim | 2.0% | 2.20 | -0.1049 | -0.2311 |  |
| reading confirmed (small) | 1.8% | 5.34 | +0.0400 | +0.2135 |  |
| reading confirmed (known) | 1.6% | 1.26 | +0.1466 | +0.1850 |  |
| reading confirmed (moderate) | 1.6% | 2.30 | +0.0794 | +0.1826 |  |
| accused me (reading) | 1.5% | 0.73 | -0.2458 | -0.1785 |  |
| confided in (listener) | 1.5% | 2.18 | +0.0799 | +0.1741 |  |
| hid an unrequited love | 1.3% | 0.57 | -0.2656 | -0.1504 |  |
| reading about others clashed with mine | 1.1% | 0.48 | -0.2635 | -0.1260 |  |
| confided in (teller) | 0.7% | 2.17 | +0.0400 | +0.0868 | near zero |
| caught lying about another | 0.7% | 0.21 | -0.4142 | -0.0853 | near zero |
| grief: nominated a friend | 0.3% | 0.33 | -0.1056 | -0.0346 | near zero |
| warden save (warden) | 0.1% | 0.14 | +0.0946 | +0.0131 | near zero |
| warden save (saved) | 0.1% | 0.09 | +0.0866 | +0.0076 | near zero |

## Marked watch

- Games with Marked dealt: 1040; with an evil Marked claim: 226.
- (a) The real holder was never hanged: 206 of 226 games with an evil Marked claim; 872 of 1040 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 4 | -0.287 | 0 | 4 | 4 |
| Minion | 8 | -0.074 | 2 | 6 | 8 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (4000 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| rumormonger | 228099 | 0.38 | 5.89 | +0.22 (45537) | +0.20 (64692) | −0.42 (9677) | 41.3% | 37.3% | 56210 |
| veteran | 28034 | 0.36 | 4.61 | +0.58 (2919) | +0.41 (2214) | −0.29 (3997) | 56.9% | 40.2% | 6495 |
| archivist | 237658 | 0.34 | 9.04 | +0.62 (13560) | +0.53 (25747) | −0.21 (47525) | 34.5% | 36.2% | 54350 |
| gravedigger | 25997 | 0.33 | 5.19 | +0.17 (2151) | +0.14 (3038) | −0.23 (2148) | 41.5% | 41.4% | 11882 |
| medium | 13361 | 0.33 | 4.59 | +0.13 (742) | +0.19 (1689) | −0.21 (935) | 30.5% | 33.2% | 6337 |
| dowser | 57158 | 0.31 | 6.52 | +0.29 (8996) | +0.28 (12831) | −0.31 (6765) | 41.2% | 35.3% | 8350 |
| claim_withdrawn | 26119 | 0.27 | 1.79 | – | – | −0.16 (4374) | – | – | 8346 |
| martyr | 14191 | 0.26 | 3.26 | +0.08 (3) | +0.08 (9) | −0.17 (2548) | 25.0% | 25.0% | 5452 |
| surveyor | 209256 | 0.25 | 5.82 | +0.26 (28164) | +0.23 (42336) | −0.21 (26967) | 39.9% | 36.3% | 44563 |
| warden | 43 | 0.25 | 1.27 | +0.11 (13) | +0.11 (19) | – | 40.6% | 35.2% | 0 |
| secret_claim | 186069 | 0.19 | 5.96 | +0.11 (5) | – | −0.11 (36609) | 100.0% | 100.0% | 54663 |
| psychologist | 21207 | 0.19 | 2.33 | +0.37 (826) | +0.33 (1730) | −0.12 (2627) | 32.3% | 35.3% | 7545 |
| sighting | 5316 | 0.18 | 4.69 | +0.14 (517) | +0.10 (805) | −0.16 (609) | 39.1% | 33.2% | 191 |
| alibi | 1330 | 0.17 | 1.09 | +0.12 (100) | +0.11 (151) | −0.18 (269) | 39.8% | 37.6% | 85 |
| claim | 44129 | 0.17 | 5.76 | +0.10 (4) | – | −0.11 (4650) | 100.0% | 100.0% | 6006 |
| nightwatch | 1272 | 0.15 | 1.57 | +0.21 (129) | +0.14 (272) | −0.10 (91) | 32.2% | 33.5% | 31 |
| clerk | 122281 | 0.13 | 5.76 | +0.09 (19875) | +0.09 (30153) | −0.22 (6757) | 39.7% | 34.7% | 23588 |
| gift_hint | 12895 | 0.13 | 0.41 | +0.07 (2331) | +0.07 (5140) | – | 31.2% | 30.7% | 2654 |
| seer | 46060 | 0.13 | 3.93 | +0.13 (5585) | +0.13 (12078) | −0.10 (6153) | 31.6% | 34.8% | 4905 |
| refusal | 25 | 0.12 | 0.16 | – | – | – | – | – | 0 |
| trace | 63 | 0.10 | 0.36 | +0.12 (15) | +0.13 (13) | −0.08 (10) | 53.6% | 40.0% | 1 |
| lamplighter | 113 | 0.07 | 1.13 | – | – | −0.24 (2) | – | – | 0 |
| sexton | 159 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| rumormonger | 100742 | 0.40 | 5.89 | +0.24 (17127) | +0.21 (24187) | −0.40 (4170) | 41.5% | 37.9% | 32471 |
| veteran | 14955 | 0.39 | 4.61 | +0.71 (1208) | +0.42 (1062) | −0.32 (1990) | 53.2% | 41.3% | 4496 |
| gravedigger | 19226 | 0.35 | 4.98 | +0.18 (1491) | +0.14 (2139) | −0.24 (1459) | 41.1% | 41.2% | 9166 |
| archivist | 102663 | 0.34 | 9.04 | +0.60 (5482) | +0.51 (9686) | −0.21 (18003) | 36.1% | 36.8% | 30854 |
| medium | 8510 | 0.34 | 4.59 | +0.14 (433) | +0.20 (960) | −0.22 (518) | 31.1% | 33.4% | 4348 |
| dowser | 41046 | 0.32 | 6.52 | +0.30 (6337) | +0.29 (9466) | −0.31 (4883) | 40.1% | 34.3% | 5720 |
| claim_withdrawn | 14138 | 0.28 | 1.79 | – | – | −0.17 (2058) | – | – | 5397 |
| martyr | 7505 | 0.26 | 3.26 | +0.09 (1) | +0.09 (3) | −0.18 (1146) | 25.0% | 25.0% | 3318 |
| surveyor | 90113 | 0.26 | 5.82 | +0.26 (10704) | +0.23 (16368) | −0.22 (10504) | 39.5% | 36.3% | 25285 |
| warden | 43 | 0.25 | 1.27 | +0.11 (13) | +0.11 (19) | – | 40.6% | 35.2% | 0 |
| secret_claim | 89027 | 0.20 | 5.96 | +0.11 (5) | – | −0.11 (14981) | 100.0% | 100.0% | 33317 |
| psychologist | 13146 | 0.19 | 2.33 | +0.36 (491) | +0.32 (1025) | −0.13 (1410) | 32.4% | 34.8% | 5253 |
| sighting | 5042 | 0.18 | 4.69 | +0.13 (494) | +0.11 (758) | −0.16 (582) | 39.5% | 33.5% | 179 |
| alibi | 1280 | 0.17 | 1.09 | +0.12 (100) | +0.11 (151) | −0.18 (264) | 39.8% | 37.6% | 82 |
| claim | 22173 | 0.17 | 5.58 | +0.10 (4) | – | −0.11 (2390) | 100.0% | 100.0% | 4445 |
| nightwatch | 1217 | 0.15 | 1.57 | +0.21 (121) | +0.14 (255) | −0.10 (91) | 32.2% | 33.2% | 27 |
| clerk | 48719 | 0.14 | 4.89 | +0.10 (6415) | +0.09 (10184) | −0.22 (2628) | 38.6% | 34.6% | 12676 |
| seer | 35058 | 0.13 | 3.93 | +0.13 (3988) | +0.13 (9391) | −0.10 (4751) | 29.8% | 33.6% | 3610 |
| gift_hint | 5268 | 0.12 | 0.41 | +0.07 (798) | +0.07 (1782) | – | 30.9% | 30.7% | 1595 |
| refusal | 25 | 0.12 | 0.16 | – | – | – | – | – | 0 |
| trace | 63 | 0.10 | 0.36 | +0.12 (15) | +0.13 (13) | −0.08 (10) | 53.6% | 40.0% | 1 |
| lamplighter | 107 | 0.07 | 1.13 | – | – | −0.24 (2) | – | – | 0 |
| sexton | 86 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| archivist | 48.0% / 40.4% (11148) | 6.2% / 37.6% (464) | 3.0% / 25.4% (3556) | – | 35.2% of 35977 | 33.6% of 13215 | 3106 (−0.18) / 767 (+0.34) | 846 (−0.12) / 804 (+0.53) |
| rumormonger | 44.3% / 39.6% (35121) | – | 25.5% / 28.2% (6193) | – | 22.4% of 11618 | 32.6% of 4816 | 7048 (−1.02) / 1103 (+0.41) | 1360 (−0.78) / 1010 (+1.62) |
| surveyor | 47.3% / 39.9% (19790) | 17.8% / 37.0% (552) | 18.6% / 25.9% (6730) | – | 31.4% of 22920 | 32.5% of 8333 | 3535 (−0.07) / 170 (+0.26) | 1313 (−0.07) / 227 (+0.86) |
| secret_claim | 100.0% / 100.0% (3) | – | 100.0% / 100.0% (2) | – | 42.4% of 15850 | 30.3% of 27296 | 0 / 5131 (+0.45) | 0 / 7428 (+0.84) |
| clerk | 47.5% / 37.5% (11465) | 29.8% / 38.6% (1210) | 15.5% / 24.9% (3924) | – | 13.5% of 6916 | 47.8% of 2693 | 5711 (−0.07) / 923 (+0.25) | 1690 (−0.07) / 445 (+0.54) |
| dowser | 44.3% / 35.8% (12782) | 28.4% / 37.0% (926) | 19.8% / 24.2% (2095) | – | 27.2% of 13152 | 28.6% of 2599 | 1628 (−0.10) / 119 (+0.25) | 581 (−0.08) / 32 (+0.67) |
| seer | 39.4% / 37.1% (9451) | 29.3% / 36.4% (658) | 2.1% / 22.8% (3270) | – | 34.2% of 11279 | 33.7% of 1629 | 2091 (−0.19) / 733 (+0.16) | 930 (−0.21) / 402 (+0.16) |
| claim | 100.0% / 100.0% (4) | – | – | – | 47.6% of 3735 | 29.7% of 2045 | 305 (−0.07) / 8090 (+0.16) | 473 (−0.07) / 3045 (+0.37) |
| gravedigger | 53.8% / 53.8% (2091) | 36.8% / 37.5% (76) | 23.1% / 23.3% (1463) | – | 34.6% of 3357 | 21.9% of 1196 | 921 (−0.17) / 85 (+1.32) | 576 (−0.17) / 190 (+0.86) |
| veteran | 53.9% / 41.3% (2188) | – | 35.4% / 41.4% (82) | – | 29.6% of 6466 | 37.7% of 199 | 474 (−0.23) / 972 (+0.36) | 25 (−0.18) / 53 (+0.49) |
| claim_withdrawn | – | – | – | – | 48.1% of 1276 | 30.2% of 4663 | 0 / 1266 (+0.28) | 0 / 1421 (+1.06) |
| psychologist | 59.2% / 43.6% (595) | 32.3% / 34.5% (31) | 14.5% / 28.9% (890) | – | 34.7% of 2075 | 31.8% of 2065 | 874 (−0.13) / 80 (+0.17) | 868 (−0.17) / 259 (+0.31) |
| medium | 39.9% / 42.8% (158) | 50.0% / 52.9% (20) | 29.6% / 31.9% (1215) | – | 56.6% of 173 | 31.3% of 1294 | 222 (−0.13) / 40 (+1.07) | 532 (−0.37) / 460 (+1.32) |
| martyr | – | 25.0% / 25.0% (4) | – | – | 34.0% of 2765 | 33.0% of 558 | 45 (−0.07) / 598 (+0.72) | 2 (−0.07) / 152 (+0.62) |
| gift_hint | 45.3% / 44.8% (629) | 41.2% / 45.6% (17) | 26.2% / 26.0% (1934) | – | – | – | 362 (−0.32) / 0 | 715 (−0.33) / 0 |
| sighting | 42.4% / 35.1% (962) | 37.2% / 34.3% (86) | 23.2% / 23.1% (181) | 52.2% / 47.3% (23) | 23.8% of 1782 | 18.6% of 633 | 21 (−1.00) / 656 (+0.19) | 29 (−1.12) / 351 (+0.35) |
| alibi | 39.5% / 37.6% (243) | 50.0% / 40.0% (8) | – | – | 27.7% of 900 | – | 0 / 0 | – |
| nightwatch | 41.2% / 35.7% (274) | 9.1% / 35.3% (22) | 7.5% / 23.9% (80) | – | 30.5% of 259 | 0.0% of 154 | 201 (−0.17) / 20 (+0.41) | 131 (−0.15) / 0 |
| lamplighter | – | – | – | – | 40.0% of 5 | – | 46 (−0.06) / 1 (+1.13) | 53 (−0.06) / 0 |
| sexton | – | – | – | – | – | – | 83 (−0.06) / 0 | 3 (−0.06) / 0 |
| trace | – | – | – | 53.6% / 40.0% (28) | – | – | – | – |
| warden | 40.6% / 35.2% (32) | – | – | – | 0.0% of 5 | – | 5 (−0.25) / 1 (+0.11) | – |
| refusal | – | – | – | – | – | – | 0 / 10 (+0.15) | 0 / 15 (+0.10) |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibix2+nightwatchx5+sightingx3+warden | 11 | 3.77 | 5.10 | – | – | – | – | – | 0 |
| item:alibi+lamplighter+nightwatchx2+refusalx2+sightingx3+trace | 12 | 3.67 | 5.87 | – | – | – | – | – | 0 |
| item:alibix3+lamplighterx3+nightwatchx2+sightingx3+warden | 20 | 3.17 | 5.14 | – | – | – | – | – | 0 |
| item:alibix3+lamplighter+nightwatchx3+refusal+sighting | 27 | 3.12 | 5.37 | – | – | – | – | – | 0 |
| core:alibix7+archivist+clerkx2+gravediggerx3+lamplighterx2+nightwatchx4+own_face+rumormonger+sightingx7+trace | 18 | 3.10 | 8.82 | – | +0.94 (2) | – | 0.0% | 0.0% | 2 |
| item:alibi+lamplighter+nightwatchx2+refusalx2+sighting+trace | 20 | 3.07 | 5.52 | – | – | – | – | – | 0 |
| core:alibix4+archivist+clerkx2+dowserx3+gravediggerx2+lamplighterx2+nightwatchx4+own_face+rumormonger+sightingx7+trace | 18 | 3.04 | 5.25 | – | +0.46 (2) | – | 0.0% | 0.0% | 0 |
| item:alibix2+lamplighterx3+nightwatchx2+sightingx3+warden | 10 | 3.03 | 4.29 | – | – | – | – | – | 0 |
| core:archivist+claim+dowserx4+rumormonger+seerx4 | 10 | 3.00 | 3.94 | +3.59 (2) | – | – | 100.0% | 50.0% | 0 |
| core:alibi+archivist+clerk+dowserx4+lamplighterx4+medium+nightwatchx2+refusal+rumormonger+sightingx11+surveyor+tracex2 | 16 | 2.99 | 7.51 | – | – | −3.93 (1) | – | – | 1 |
| item:alibix2+lamplighterx3+refusal+sightingx3+warden | 10 | 2.98 | 4.15 | – | – | – | – | – | 2 |
| core:archivist+claim+clerk+dowserx3+lamplighterx3+medium+nightwatchx2+psychologist+refusal+rumormonger+sightingx8+surveyor+trace | 18 | 2.98 | 7.27 | – | – | – | – | – | 0 |
| item:alibix4+lamplighterx3+nightwatchx2+own_face+sightingx8 | 11 | 2.97 | 5.48 | – | – | – | – | – | 0 |
| core:alibix6+archivist+clerkx2+dowserx3+gravediggerx2+lamplighterx2+nightwatchx4+own_face+rumormonger+sightingx6+trace | 16 | 2.96 | 6.37 | – | – | – | – | – | 0 |
| item:alibix5+lamplighterx3+nightwatchx3+refusalx3+sightingx2+trace | 10 | 2.94 | 4.17 | – | – | – | – | – | 2 |
| core:alibix6+archivist+dowserx2+lamplighterx3+nightwatchx3+own_facex2+rumormonger+sightingx8 | 16 | 2.90 | 4.57 | – | – | – | – | – | 0 |
| core:alibi+archivist+clerk+dowserx3+lamplighterx3+medium+nightwatchx2+psychologist+refusal+rumormonger+sightingx9+surveyor+trace | 18 | 2.83 | 6.78 | – | – | – | – | – | 0 |
| core:alibix3+archivist+claimx2+clerk+dowserx3+lamplighterx4+nightwatchx3+psychologistx3+secret_claim+seerx3+sightingx6+tracex2 | 16 | 2.78 | 7.80 | – | +7.80 (1) | – | 0.0% | 0.0% | 1 |
| core:alibix2+dowserx2+nightwatch+rumormonger+secret_claim+sexton+sightingx4 | 12 | 2.77 | 4.33 | +2.87 (2) | – | – | 100.0% | 100.0% | 0 |
| core:alibi+archivist+dowserx3+lamplighterx3+medium+nightwatchx2+refusal+rumormonger+sightingx8+surveyor+trace | 18 | 2.74 | 6.61 | – | – | −2.01 (2) | – | – | 0 |
| core:alibi+clerk+dowserx2+lamplighterx3+rumormonger+secret_claim+sightingx2+veteran | 12 | 2.72 | 4.53 | – | – | – | – | – | 2 |
| item:alibix4+lamplighterx5+nightwatchx3+sightingx5+warden | 10 | 2.71 | 3.72 | – | – | – | – | – | 0 |
| item:alibix3+lamplighterx3+nightwatch+own_face+refusalx2+sightingx4 | 12 | 2.70 | 4.45 | – | – | – | – | – | 0 |
| core:alibi+gravedigger+lamplighterx2+nightwatchx3+rumormonger+secret_claim+seerx3+sighting+surveyor | 12 | 2.68 | 5.43 | – | – | – | – | – | 0 |
| item:alibix4+lamplighterx3+nightwatchx3+refusalx4+sightingx3+trace | 12 | 2.66 | 4.91 | – | – | – | – | – | 2 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:archivist+claimx2+dowser+nightwatchx3+rumormonger+surveyor | 10 | 0.85 | 3.03 | – | – | – | – | – | 0 |
| npc:clerk+dowser+nightwatchx5+psychologistx2+surveyor+wardenx2 | 12 | 0.57 | 2.51 | +0.22 (2) | – | – | 100.0% | 50.0% | 4 |
| player:archivist+claim+refusal+sighting | 30 | 0.56 | 1.99 | – | – | −0.06 (9) | – | – | 0 |
| npc:archivist+clerk+dowser+nightwatchx2+rumormonger+seerx3 | 46 | 0.50 | 3.14 | +0.07 (3) | +0.11 (4) | – | 42.9% | 35.7% | 9 |
| npc:alibi+archivist+nightwatchx2+rumormonger+secret_claim+seer+sighting | 22 | 0.49 | 3.40 | – | – | – | – | – | 0 |
| npc:archivist+claimx2+clerk+coverage+lamplighterx2+rumormonger+secret_claim+seer | 20 | 0.49 | 2.71 | – | – | – | – | – | 0 |
| npc:archivist+dowserx2+lamplighterx2+nightwatch+rumormonger+sightingx4 | 17 | 0.48 | 1.89 | – | – | −0.41 (2) | – | – | 4 |
| npc:clerk+dowserx4+rumormonger+seerx2+sighting | 17 | 0.40 | 2.36 | +0.23 (2) | – | – | 100.0% | 75.0% | 7 |
| npc:clerk+medium+nightwatchx2+rumormonger+seer+sighting+surveyor | 12 | 0.40 | 1.10 | – | – | – | – | – | 0 |
| npc:archivist+clerkx2+gravediggerx2+lamplighterx2+medium+seerx2 | 17 | 0.40 | 1.91 | – | +0.36 (1) | – | 0.0% | 0.0% | 4 |
| npc:archivist+clerk+dowser+lamplighterx4+nightwatchx3+rumormonger+seerx4+surveyor | 27 | 0.39 | 2.78 | – | +1.23 (4) | – | 0.0% | 0.0% | 5 |
| npc:archivist+claim+clerk+lamplighter+sighting | 20 | 0.39 | 1.98 | – | – | −0.16 (6) | – | – | 3 |
| npc:archivist+claimx2+dowserx2+psychologist+rumormonger+surveyor | 49 | 0.39 | 3.00 | +0.13 (5) | – | −0.07 (2) | 100.0% | 76.7% | 1 |
| player:claim+dowser+refusal | 17 | 0.38 | 1.43 | +0.09 (1) | +0.09 (1) | – | 50.0% | 50.0% | 2 |
| npc:archivist+clerk+dowserx3+rumormonger+sightingx2 | 10 | 0.38 | 1.39 | – | – | – | – | – | 4 |
| npc:archivist+dowserx3+lamplighterx5+nightwatch+rumormonger+seer | 10 | 0.38 | 0.51 | – | – | – | – | – | 2 |
| npc:alibix2+archivist+claim+gravedigger+nightwatchx4+psychologistx2+sightingx2 | 19 | 0.37 | 1.66 | +0.80 (3) | – | – | 100.0% | 38.9% | 4 |
| npc:dowser+nightwatch+seer+sighting | 18 | 0.37 | 1.60 | +0.19 (2) | – | −0.30 (2) | 100.0% | 50.0% | 6 |
| npc:alibi+archivist+claimx3+clerk+lamplighterx2+nightwatch+psychologist+secret_claim+sighting+surveyor | 25 | 0.36 | 1.02 | – | – | – | – | – | 0 |
| npc:dowser+nightwatchx6+psychologist+seerx2 | 14 | 0.36 | 1.19 | – | – | – | – | – | 7 |
| npc:archivist+clerk+nightwatchx2+seerx4 | 14 | 0.36 | 1.07 | – | +0.08 (1) | −0.34 (2) | 0.0% | 50.0% | 5 |
| npc:dowser+psychologist+warden | 17 | 0.35 | 1.07 | – | – | – | – | – | 10 |
| npc:archivist+nightwatchx2+rumormonger+secret_claim+seer | 12 | 0.35 | 1.16 | – | – | – | – | – | 0 |
| npc:archivist+clerk+rumormonger+secret_claim | 13 | 0.35 | 1.57 | – | – | – | – | – | 3 |
| npc:dowser+lamplighterx4+psychologistx2+seer | 13 | 0.34 | 0.92 | +0.59 (3) | – | – | 100.0% | 88.9% | 5 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 7 NPCs, bot insight 1.0, The Usual Sinners | 39.8 | 77.3 | 270.0 |
| 7 NPCs, bot insight 1.0, The Usual Sinners, good lies on | 38.3 | 78.5 | 250.3 |
| 7 NPCs, passive, The Usual Sinners | 16.2 | 27.6 | 59.2 |
| 7 NPCs, passive, The Usual Sinners, good lies on | 16.8 | 28.5 | 92.2 |
| 10 NPCs, bot insight 1.0, The Usual Sinners | 174.8 | 360.2 | 1246.6 |
| 10 NPCs, bot insight 1.0, The Usual Sinners, good lies on | 200.7 | 408.5 | 1403.5 |
| 10 NPCs, passive, The Usual Sinners | 98.9 | 193.0 | 406.2 |
| 10 NPCs, passive, The Usual Sinners, good lies on | 81.3 | 150.6 | 403.9 |

Slowest seeds: 100210 (10 NPCs bot_sinners_lies, 1403 s), 100352 (10 NPCs bot_sinners, 1247 s), 100230 (10 NPCs bot_sinners_lies, 953 s), 100282 (10 NPCs bot_sinners, 834 s), 100044 (10 NPCs bot_sinners_lies, 745 s), 100439 (10 NPCs bot_sinners_lies, 744 s), 100152 (10 NPCs bot_sinners, 688 s), 100101 (10 NPCs bot_sinners, 669 s), 100162 (10 NPCs bot_sinners_lies, 664 s), 100408 (10 NPCs bot_sinners, 657 s), 100034 (10 NPCs bot_sinners_lies, 653 s), 100104 (10 NPCs bot_sinners, 629 s), 100255 (10 NPCs bot_sinners_lies, 619 s), 100307 (10 NPCs bot_sinners_lies, 606 s), 100446 (10 NPCs bot_sinners_lies, 603 s), 100245 (10 NPCs bot_sinners_lies, 591 s), 100003 (10 NPCs bot_sinners_lies, 586 s), 100352 (10 NPCs bot_sinners_lies, 586 s), 100288 (10 NPCs bot_sinners, 580 s), 100350 (10 NPCs bot_sinners, 573 s)

