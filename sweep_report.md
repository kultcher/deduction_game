# Balance sweep report

Records: 1346 games, 4 failed, 0 stuck (left out of the rates). Commit(s): `cd25a07682`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 449 | 65.5% (61.0%–69.7%) | 4.35 | 0.85 | 1.90 | 2.48 | 6.7% | 0.14 |
| 10 NPCs, bot, no presenting insight 1.0 | 447 | 62.9% (58.3%–67.2%) | 4.36 | 0.89 | 1.88 | 2.47 | 7.4% | 0.17 |
| 10 NPCs, passive | 450 | 34.4% (30.2%–38.9%) | 4.84 | 1.29 | 1.31 | 2.75 | 2.4% | 0.22 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 8.80 | 12.0% | 24.6% | 3.71 | 12.9% | 11.5% | 9.6% |
| 10 NPCs, bot, no presenting insight 1.0 | 8.74 | 11.9% | 24.7% | 3.59 | 12.8% | 12.3% | 10.1% |
| 10 NPCs, passive | 10.96 | 9.4% | 35.3% | 5.00 | 22.1% | 22.4% | 19.6% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=449)

- The Demon's host was executed.: 294 (65.5%)
- Only two townsfolk remain and the Demon still walks among them.: 116 (25.8%)
- No good soul remains.: 39 (8.7%)
- Demon evidence on the board: 99.6% of games; good win rate 65.3% of 447
- Demon evidence reachable: 74.6% of games; good win rate 65.7% of 335
- Neither: 0.2% of games; good win rate 100.0% of 1
- Deal fallback (guarantees or night-walker band not met): 0 games

**10 NPCs, bot, no presenting insight 1.0** (n=447)

- The Demon's host was executed.: 281 (62.9%)
- Only two townsfolk remain and the Demon still walks among them.: 120 (26.8%)
- No good soul remains.: 46 (10.3%)
- Demon evidence on the board: 99.6% of games; good win rate 62.7% of 445
- Demon evidence reachable: 77.2% of games; good win rate 60.9% of 345
- Neither: 0.2% of games; good win rate 100.0% of 1
- Deal fallback (guarantees or night-walker band not met): 0 games

**10 NPCs, passive** (n=450)

- The Demon's host was executed.: 155 (34.4%)
- No good soul remains.: 152 (33.8%)
- Only two townsfolk remain and the Demon still walks among them.: 143 (31.8%)
- Demon evidence on the board: 73.1% of games; good win rate 38.0% of 329
- Demon evidence reachable: 99.8% of games; good win rate 34.3% of 449
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, bot insight 1.0

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 149 | 76.5% | 300 | 60.0% | +16.5 (+7.7 to +25.3) **\*** |
| dowser | 173 | 74.0% | 276 | 60.1% | +13.8 (+5.1 to +22.6) **\*** |
| registrar | 219 | 60.3% | 230 | 70.4% | -10.2 (-18.9 to -1.4) **\*** |
| psychologist | 74 | 58.1% | 375 | 66.9% | -8.8 (-21.0 to +3.4) |
| surveyor | 240 | 61.7% | 209 | 69.9% | -8.2 (-16.9 to +0.6) |
| confessor | 114 | 59.6% | 335 | 67.5% | -7.8 (-18.1 to +2.5) |
| martyr | 99 | 61.6% | 350 | 66.6% | -5.0 (-15.7 to +5.8) |
| archivist | 233 | 67.4% | 216 | 63.4% | +4.0 (-4.8 to +12.8) |
| warden | 132 | 68.2% | 317 | 64.4% | +3.8 (-5.7 to +13.4) |
| veteran | 101 | 68.3% | 348 | 64.7% | +3.7 (-6.7 to +14.0) |
| gravedigger | 161 | 63.4% | 288 | 66.7% | -3.3 (-12.5 to +5.9) |
| rumormonger | 268 | 64.2% | 181 | 67.4% | -3.2 (-12.1 to +5.7) |
| magistrate | 90 | 67.8% | 359 | 64.9% | +2.9 (-8.0 to +13.7) |
| monitor | 108 | 67.6% | 341 | 64.8% | +2.8 (-7.4 to +13.0) |
| sexton | 90 | 63.3% | 359 | 66.0% | -2.7 (-13.8 to +8.4) |
| seer | 96 | 63.5% | 353 | 66.0% | -2.5 (-13.3 to +8.4) |
| medium | 145 | 64.1% | 304 | 66.1% | -2.0 (-11.4 to +7.5) |
| executor | 75 | 66.7% | 374 | 65.2% | +1.4 (-10.3 to +13.1) |
| clerk | 262 | 66.0% | 187 | 64.7% | +1.3 (-7.6 to +10.3) |
| lamplighter | 125 | 66.4% | 324 | 65.1% | +1.3 (-8.5 to +11.0) |
| chronicler | 88 | 64.8% | 361 | 65.7% | -0.9 (-12.0 to +10.2) |
| augur | 101 | 65.3% | 348 | 65.5% | -0.2 (-10.7 to +10.4) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| poisoner | 213 | 61.5% | 236 | 69.1% | -7.6 (-16.4 to +1.2) |
| scion | 217 | 69.1% | 232 | 62.1% | +7.1 (-1.7 to +15.8) |
| changeling | 235 | 68.1% | 214 | 62.6% | +5.5 (-3.3 to +14.3) |
| revenant | 233 | 63.1% | 216 | 68.1% | -5.0 (-13.7 to +3.8) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 120 | 49.2% | 329 | 71.4% | -22.3 (-32.5 to -12.1) **\*** |
| ill_omened | 112 | 75.9% | 337 | 62.0% | +13.9 (+4.4 to +23.3) **\*** |
| marked | 112 | 70.5% | 337 | 63.8% | +6.7 (-3.1 to +16.6) |
| unrequited | 105 | 67.6% | 344 | 64.8% | +2.8 (-7.5 to +13.1) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 3 night-walkers | 207 | 61.4% | 242 | 69.0% | -7.7 (-16.5 to +1.2) |
| 5 night-walkers | 78 | 70.5% | 371 | 64.4% | +6.1 (-5.1 to +17.3) |
| 4 night-walkers | 164 | 68.3% | 285 | 63.9% | +4.4 (-4.6 to +13.5) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 268 | 3.7 | 6.0% | 12.7% | 97.0% |
| clerk | 262 | 3.3 | 10.7% | 14.5% | 95.0% |
| surveyor | 240 | 3.5 | 10.4% | 16.7% | 95.8% |
| archivist | 233 | 2.8 | 18.0% | 17.6% | 96.6% |
| registrar | 219 | 2.6 | 33.8% | 8.7% | 90.0% |
| dowser | 173 | 2.0 | 56.1% | 6.4% | 90.8% |
| gravedigger | 161 | 2.2 | 38.5% | 10.6% | 88.8% |
| nightwatch | 149 | 1.9 | 64.4% | 3.4% | 85.9% |
| medium | 145 | 2.6 | 29.0% | 13.1% | 85.5% |
| warden | 132 | 2.6 | 30.3% | 11.4% | 90.9% |
| lamplighter | 125 | 2.5 | 27.2% | 8.8% | 92.0% |
| confessor | 114 | 2.4 | 36.0% | 12.3% | 91.2% |
| monitor | 108 | 2.7 | 20.4% | 2.8% | 90.7% |
| veteran | 101 | 4.2 | 4.0% | 15.8% | 95.0% |
| augur | 101 | 2.5 | 30.7% | 8.9% | 89.1% |
| martyr | 99 | 3.3 | 6.1% | 13.1% | 90.9% |
| seer | 96 | 2.3 | 40.6% | 7.3% | 88.5% |
| magistrate | 90 | 2.5 | 32.2% | 6.7% | 87.8% |
| sexton | 90 | 2.9 | 20.0% | 16.7% | 83.3% |
| chronicler | 88 | 3.0 | 11.4% | 9.1% | 84.1% |
| executor | 75 | 3.1 | 13.3% | 16.0% | 90.7% |
| psychologist | 74 | 2.5 | 23.0% | 8.1% | 86.5% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 110 | 67 | 0.0% | 67.3% |
| surveyor | 92 | 15 | 3.3% | 51.1% |
| archivist | 84 | 21 | 1.2% | 59.5% |
| gravedigger | 83 | 19 | 2.4% | 72.3% |
| clerk | 76 | 17 | 3.9% | 59.2% |
| dowser | 76 | 23 | 1.3% | 68.4% |
| lamplighter | 75 | 53 | 0.0% | 72.0% |
| rumormonger | 72 | 12 | 4.2% | 72.2% |
| medium | 66 | 41 | 1.5% | 68.2% |
| nightwatch | 63 | 32 | 3.2% | 54.0% |
| magistrate | 62 | 13 | 0.0% | 64.5% |
| registrar | 62 | 14 | 1.6% | 71.0% |
| psychologist | 62 | 10 | 1.6% | 66.1% |
| seer | 59 | 20 | 0.0% | 62.7% |
| executor | 58 | 13 | 0.0% | 51.7% |
| augur | 51 | 10 | 0.0% | 51.0% |
| warden | 50 | 45 | 0.0% | 62.0% |
| chronicler | 46 | 15 | 0.0% | 67.4% |
| monitor | 34 | 9 | 2.9% | 70.6% |
| martyr | 18 | 0 | 0.0% | 55.6% |
| veteran | 10 | 0 | 0.0% | 70.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| demon + registrar | 219 | 60.3% | 230 | 70.4% | -10.2 (-18.9 to -1.4) |

### 10 NPCs, bot, no presenting insight 1.0

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| dowser | 172 | 71.5% | 275 | 57.5% | +14.1 (+5.1 to +23.0) **\*** |
| nightwatch | 148 | 70.9% | 299 | 58.9% | +12.1 (+2.9 to +21.3) **\*** |
| augur | 100 | 70.0% | 347 | 60.8% | +9.2 (-1.2 to +19.5) |
| surveyor | 238 | 58.8% | 209 | 67.5% | -8.6 (-17.6 to +0.3) |
| medium | 145 | 57.2% | 302 | 65.6% | -8.3 (-18.0 to +1.4) |
| seer | 96 | 57.3% | 351 | 64.4% | -7.1 (-18.2 to +4.0) |
| confessor | 114 | 57.9% | 333 | 64.6% | -6.7 (-17.1 to +3.7) |
| registrar | 217 | 59.9% | 230 | 65.7% | -5.7 (-14.7 to +3.2) |
| warden | 131 | 66.4% | 316 | 61.4% | +5.0 (-4.7 to +14.7) |
| martyr | 99 | 59.6% | 348 | 63.8% | -4.2 (-15.1 to +6.7) |
| archivist | 233 | 64.8% | 214 | 60.7% | +4.1 (-4.9 to +13.0) |
| chronicler | 88 | 60.2% | 359 | 63.5% | -3.3 (-14.7 to +8.1) |
| sexton | 91 | 60.4% | 356 | 63.5% | -3.0 (-14.3 to +8.2) |
| clerk | 262 | 64.1% | 185 | 61.1% | +3.0 (-6.1 to +12.2) |
| rumormonger | 266 | 62.0% | 181 | 64.1% | -2.1 (-11.2 to +7.0) |
| magistrate | 90 | 64.4% | 357 | 62.5% | +2.0 (-9.1 to +13.1) |
| lamplighter | 123 | 61.8% | 324 | 63.3% | -1.5 (-11.5 to +8.6) |
| gravedigger | 158 | 62.0% | 289 | 63.3% | -1.3 (-10.7 to +8.1) |
| veteran | 100 | 62.0% | 347 | 63.1% | -1.1 (-11.9 to +9.7) |
| psychologist | 74 | 63.5% | 373 | 62.7% | +0.8 (-11.2 to +12.8) |
| monitor | 109 | 63.3% | 338 | 62.7% | +0.6 (-9.8 to +11.0) |
| executor | 75 | 62.7% | 372 | 62.9% | -0.2 (-12.2 to +11.8) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| poisoner | 212 | 56.6% | 235 | 68.5% | -11.9 (-20.8 to -3.0) **\*** |
| changeling | 233 | 68.2% | 214 | 57.0% | +11.2 (+2.3 to +20.2) **\*** |
| scion | 216 | 64.8% | 231 | 61.0% | +3.8 (-5.2 to +12.7) |
| revenant | 233 | 61.4% | 214 | 64.5% | -3.1 (-12.1 to +5.8) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 120 | 49.2% | 327 | 67.9% | -18.7 (-29.0 to -8.4) **\*** |
| unrequited | 106 | 68.9% | 341 | 61.0% | +7.9 (-2.4 to +18.1) |
| ill_omened | 109 | 67.9% | 338 | 61.2% | +6.6 (-3.5 to +16.8) |
| marked | 112 | 67.0% | 335 | 61.5% | +5.5 (-4.7 to +15.6) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 3 night-walkers | 207 | 59.9% | 240 | 65.4% | -5.5 (-14.5 to +3.5) |
| 4 night-walkers | 162 | 66.0% | 285 | 61.1% | +5.0 (-4.2 to +14.2) |
| 5 night-walkers | 78 | 64.1% | 369 | 62.6% | +1.5 (-10.2 to +13.2) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 266 | 3.5 | 6.0% | 18.4% | 97.7% |
| clerk | 262 | 3.1 | 11.1% | 13.7% | 95.4% |
| surveyor | 238 | 3.5 | 10.9% | 18.1% | 96.6% |
| archivist | 233 | 3.1 | 16.3% | 16.3% | 96.1% |
| registrar | 217 | 2.6 | 32.3% | 6.9% | 88.9% |
| dowser | 172 | 2.1 | 50.0% | 9.3% | 89.5% |
| gravedigger | 158 | 2.4 | 37.3% | 14.6% | 91.1% |
| nightwatch | 148 | 1.8 | 62.8% | 5.4% | 86.5% |
| medium | 145 | 2.6 | 28.3% | 15.9% | 86.9% |
| warden | 131 | 2.5 | 31.3% | 14.5% | 90.8% |
| lamplighter | 123 | 2.5 | 28.5% | 11.4% | 89.4% |
| confessor | 114 | 2.4 | 39.5% | 12.3% | 89.5% |
| monitor | 109 | 3.0 | 16.5% | 7.3% | 92.7% |
| augur | 100 | 2.5 | 33.0% | 7.0% | 90.0% |
| veteran | 100 | 4.3 | 3.0% | 11.0% | 96.0% |
| martyr | 99 | 3.2 | 13.1% | 12.1% | 91.9% |
| seer | 96 | 2.3 | 44.8% | 5.2% | 84.4% |
| sexton | 91 | 2.8 | 23.1% | 13.2% | 82.4% |
| magistrate | 90 | 2.5 | 31.1% | 5.6% | 86.7% |
| chronicler | 88 | 3.3 | 9.1% | 8.0% | 84.1% |
| executor | 75 | 3.0 | 14.7% | 13.3% | 93.3% |
| psychologist | 74 | 2.6 | 24.3% | 8.1% | 86.5% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 110 | 67 | 0.0% | 70.0% |
| surveyor | 91 | 15 | 2.2% | 56.0% |
| archivist | 84 | 21 | 1.2% | 60.7% |
| gravedigger | 82 | 19 | 2.4% | 68.3% |
| dowser | 76 | 23 | 1.3% | 69.7% |
| lamplighter | 75 | 52 | 0.0% | 65.3% |
| clerk | 74 | 15 | 4.1% | 60.8% |
| rumormonger | 73 | 13 | 4.1% | 68.5% |
| medium | 66 | 41 | 1.5% | 71.2% |
| nightwatch | 64 | 32 | 3.1% | 56.2% |
| registrar | 63 | 14 | 1.6% | 68.3% |
| psychologist | 61 | 10 | 1.6% | 65.6% |
| magistrate | 60 | 13 | 0.0% | 70.0% |
| seer | 58 | 20 | 0.0% | 50.0% |
| executor | 57 | 13 | 0.0% | 49.1% |
| augur | 50 | 10 | 0.0% | 54.0% |
| warden | 50 | 45 | 0.0% | 54.0% |
| chronicler | 46 | 15 | 0.0% | 63.0% |
| monitor | 34 | 9 | 2.9% | 67.6% |
| martyr | 18 | 0 | 0.0% | 61.1% |
| veteran | 10 | 0 | 0.0% | 70.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| demon + poisoner | 212 | 56.6% | 235 | 68.5% | -11.9 (-20.8 to -3.0) |
| changeling + demon | 233 | 68.2% | 214 | 57.0% | +11.2 (+2.3 to +20.2) |

### 10 NPCs, passive

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 149 | 48.3% | 301 | 27.6% | +20.7 (+11.3 to +30.2) **\*** |
| dowser | 174 | 41.4% | 276 | 30.1% | +11.3 (+2.2 to +20.4) **\*** |
| seer | 96 | 27.1% | 354 | 36.4% | -9.4 (-19.6 to +0.8) |
| registrar | 219 | 29.7% | 231 | 39.0% | -9.3 (-18.0 to -0.6) **\*** |
| warden | 133 | 40.6% | 317 | 31.9% | +8.7 (-1.1 to +18.5) |
| veteran | 101 | 27.7% | 349 | 36.4% | -8.7 (-18.8 to +1.4) |
| medium | 145 | 29.7% | 305 | 36.7% | -7.1 (-16.3 to +2.1) |
| executor | 75 | 30.7% | 375 | 35.2% | -4.5 (-16.0 to +7.0) |
| sexton | 91 | 37.4% | 359 | 33.7% | +3.7 (-7.4 to +14.7) |
| chronicler | 88 | 31.8% | 362 | 35.1% | -3.3 (-14.2 to +7.6) |
| archivist | 234 | 32.9% | 216 | 36.1% | -3.2 (-12.0 to +5.6) |
| martyr | 99 | 32.3% | 351 | 35.0% | -2.7 (-13.2 to +7.8) |
| confessor | 114 | 32.5% | 336 | 35.1% | -2.7 (-12.7 to +7.3) |
| surveyor | 240 | 35.4% | 210 | 33.3% | +2.1 (-6.7 to +10.9) |
| augur | 101 | 35.6% | 349 | 34.1% | +1.5 (-9.0 to +12.1) |
| lamplighter | 125 | 33.6% | 325 | 34.8% | -1.2 (-10.9 to +8.6) |
| psychologist | 74 | 33.8% | 376 | 34.6% | -0.8 (-12.6 to +11.0) |
| monitor | 109 | 34.9% | 341 | 34.3% | +0.6 (-9.7 to +10.8) |
| clerk | 263 | 34.2% | 187 | 34.8% | -0.5 (-9.5 to +8.4) |
| magistrate | 91 | 34.1% | 359 | 34.5% | -0.5 (-11.4 to +10.4) |
| gravedigger | 161 | 34.2% | 289 | 34.6% | -0.4 (-9.6 to +8.7) |
| rumormonger | 268 | 34.3% | 182 | 34.6% | -0.3 (-9.2 to +8.7) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| scion | 218 | 38.1% | 232 | 31.0% | +7.0 (-1.7 to +15.8) |
| revenant | 234 | 31.6% | 216 | 37.5% | -5.9 (-14.7 to +2.9) |
| changeling | 235 | 33.2% | 215 | 35.8% | -2.6 (-11.4 to +6.2) |
| poisoner | 213 | 35.2% | 237 | 33.8% | +1.5 (-7.3 to +10.3) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| ill_omened | 112 | 37.5% | 338 | 33.4% | +4.1 (-6.2 to +14.3) |
| delusional | 120 | 32.5% | 330 | 35.2% | -2.7 (-12.5 to +7.2) |
| unrequited | 106 | 33.0% | 344 | 34.9% | -1.9 (-12.1 to +8.4) |
| marked | 112 | 34.8% | 338 | 34.3% | +0.5 (-9.7 to +10.7) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 5 night-walkers | 78 | 43.6% | 372 | 32.5% | +11.1 (-0.9 to +23.1) |
| 3 night-walkers | 208 | 30.3% | 242 | 38.0% | -7.7 (-16.5 to +1.0) |
| 4 night-walkers | 164 | 35.4% | 286 | 33.9% | +1.4 (-7.7 to +10.6) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 268 | 3.8 | 5.6% | 23.1% | 98.1% |
| clerk | 263 | 3.8 | 11.4% | 19.8% | 96.6% |
| surveyor | 240 | 3.9 | 8.8% | 24.6% | 96.7% |
| archivist | 234 | 3.6 | 16.7% | 23.5% | 97.0% |
| registrar | 219 | 2.8 | 37.4% | 15.5% | 90.4% |
| dowser | 174 | 2.0 | 58.0% | 10.9% | 90.8% |
| gravedigger | 161 | 2.6 | 36.6% | 14.9% | 90.7% |
| nightwatch | 149 | 2.0 | 64.4% | 4.7% | 89.3% |
| medium | 145 | 2.7 | 29.7% | 23.4% | 90.3% |
| warden | 133 | 2.7 | 32.3% | 12.8% | 93.2% |
| lamplighter | 125 | 2.7 | 30.4% | 13.6% | 89.6% |
| confessor | 114 | 2.3 | 45.6% | 21.9% | 92.1% |
| monitor | 109 | 3.0 | 23.9% | 9.2% | 87.2% |
| augur | 101 | 2.7 | 29.7% | 7.9% | 86.1% |
| veteran | 101 | 4.4 | 3.0% | 36.6% | 98.0% |
| martyr | 99 | 3.5 | 7.1% | 18.2% | 92.9% |
| seer | 96 | 2.6 | 41.7% | 9.4% | 91.7% |
| sexton | 91 | 3.1 | 24.2% | 26.4% | 82.4% |
| magistrate | 91 | 2.6 | 36.3% | 13.2% | 87.9% |
| chronicler | 88 | 3.2 | 15.9% | 9.1% | 78.4% |
| executor | 75 | 3.4 | 21.3% | 13.3% | 92.0% |
| psychologist | 74 | 2.9 | 29.7% | 16.2% | 86.5% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 109 | 67 | 0.0% | 33.9% |
| surveyor | 97 | 15 | 6.2% | 45.4% |
| archivist | 86 | 21 | 2.3% | 39.5% |
| gravedigger | 83 | 19 | 1.2% | 45.8% |
| lamplighter | 77 | 53 | 0.0% | 45.5% |
| clerk | 77 | 17 | 3.9% | 45.5% |
| dowser | 76 | 23 | 2.6% | 47.4% |
| rumormonger | 71 | 13 | 2.8% | 43.7% |
| medium | 67 | 41 | 0.0% | 41.8% |
| nightwatch | 65 | 32 | 3.1% | 21.5% |
| magistrate | 62 | 13 | 0.0% | 41.9% |
| registrar | 62 | 14 | 0.0% | 53.2% |
| psychologist | 60 | 10 | 0.0% | 40.0% |
| seer | 60 | 20 | 0.0% | 41.7% |
| executor | 57 | 13 | 0.0% | 42.1% |
| augur | 52 | 10 | 0.0% | 51.9% |
| warden | 51 | 45 | 0.0% | 43.1% |
| chronicler | 46 | 15 | 0.0% | 54.3% |
| monitor | 33 | 9 | 0.0% | 63.6% |
| martyr | 22 | 0 | 4.5% | 45.5% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|
| 10 | 10 NPCs, bot insight 1.0 | 449 | 173 (38.5%) | 33 (7.3%) | 121 | 122 |
| 10 | 10 NPCs, bot, no presenting insight 1.0 | 447 | 170 (38.0%) | 42 (9.4%) | 111 | 124 |

## Watch list (Michael, Dec 13)

The items under "Watch in the next sweeps" in docs/balance_sweep.md, with the reference figure where there is one. Claim worth is the public record's (Evil.public_claim_value), the Warden kept apart. Records from before the watch are skipped.

### 10 NPCs, bot insight 1.0 (n=449)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 49 | 20.4% | – |
| One kill night survived | 169 | 49.7% | 36% |
| Two or more | 81 | 44.4% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 629 | 386 | 61.4% | 65% |
| Mid claim (worth 3) | 943 | 385 | 40.8% | 41% |
| Low claim (worth 2) | 380 | 110 | 28.9% | – |
| Claim worth nothing now (spent, Martyr, ...) | 2627 | 343 | 13.1% | – |
| The Warden | 153 | 73 | 47.7% | 22% |
| Never claimed | 2596 | 187 | 7.2% | 8% |

- Strong good claimants hanged: 46 of 564 (8.2%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.85 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 132, Minion 180, both 1, neither 67 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 578 (0.30 a day across the town; reference about 0.4). Good askers naming evil: 388 of 470 (82.6%) (reference 81%).
- Lookouts kept by the player (bot cells only): 1211; saw someone 795; saw the Demon 379.
- Vouches for a claim: 0.31 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.38 a game.
- Vouches caught (someone saw the subject out): 1, in 1 catches; lies about another rebutted at the meeting: 59.
- Readings about others doubted: 0.57 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 26.87 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.08 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 204 of 313 (65.2%) (target about 65%, #966).

### 10 NPCs, bot, no presenting insight 1.0 (n=447)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 55 | 14.5% | – |
| One kill night survived | 178 | 42.7% | 36% |
| Two or more | 81 | 48.1% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 627 | 379 | 60.4% | 65% |
| Mid claim (worth 3) | 940 | 394 | 41.9% | 41% |
| Low claim (worth 2) | 361 | 115 | 31.9% | – |
| Claim worth nothing now (spent, Martyr, ...) | 2632 | 358 | 13.6% | – |
| The Warden | 122 | 63 | 51.6% | 22% |
| Never claimed | 2588 | 182 | 7.0% | 8% |

- Strong good claimants hanged: 50 of 555 (9.0%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.89 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 146, Minion 191, both 2, neither 57 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 522 (0.27 a day across the town; reference about 0.4). Good askers naming evil: 335 of 419 (80.0%) (reference 81%).
- Lookouts kept by the player (bot cells only): 1225; saw someone 804; saw the Demon 404.
- Vouches for a claim: 0.31 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.42 a game.
- Vouches caught (someone saw the subject out): 2, in 2 catches; lies about another rebutted at the meeting: 46.
- Readings about others doubted: 0.56 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 26.71 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.08 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 203 of 312 (65.1%) (target about 65%, #966).

### 10 NPCs, passive (n=450)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 24 | 16.7% | – |
| One kill night survived | 188 | 36.7% | 36% |
| Two or more | 87 | 47.1% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 690 | 417 | 60.4% | 65% |
| Mid claim (worth 3) | 1143 | 462 | 40.4% | 41% |
| Low claim (worth 2) | 435 | 148 | 34.0% | – |
| Claim worth nothing now (spent, Martyr, ...) | 3171 | 529 | 16.7% | – |
| The Warden | 168 | 85 | 50.6% | 22% |
| Never claimed | 2758 | 208 | 7.5% | 8% |

- Strong good claimants hanged: 68 of 571 (11.9%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 1.29 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 219, Minion 302, both 0, neither 58 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.48 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.50 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 57.
- Readings about others doubted: 0.56 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 20.00 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.11 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 204 of 314 (65.0%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=449 games, 15979 good votes)

- Yes: 7280 (45.6%). Close: 1557 (9.7%). Pivotal: 2681 (16.8%); close and pivotal: 240 (1.5%).
- After a case about the nominee that day: 6778 votes, 4472 (66.0%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 6899 | 1303 |
| shared_execution_priority | 980 | 158 |
| town_pressure | 928 | 183 |
| prefers_block | 565 | 211 |
| player_votes_yes | 401 | 88 |
| revenant_curse | 366 | 21 |
| self_nomination | 182 | 6 |
| player_votes_no | 157 | 17 |
| trusts_nominee | 67 | 12 |
| ill_omened_cost | 44 | 7 |
| gravedigger_wants_hanging | 43 | 9 |
| distrusts_nominator | 21 | 12 |
| resentment | 12 | 3 |

### 10 NPCs, bot, no presenting insight 1.0 (n=447 games, 15719 good votes)

- Yes: 7184 (45.7%). Close: 1497 (9.5%). Pivotal: 2696 (17.2%); close and pivotal: 267 (1.7%).
- After a case about the nominee that day: 5680 votes, 4082 (71.9%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 6802 | 1307 |
| shared_execution_priority | 978 | 161 |
| town_pressure | 940 | 195 |
| prefers_block | 571 | 218 |
| player_votes_yes | 381 | 94 |
| revenant_curse | 312 | 28 |
| self_nomination | 189 | 4 |
| player_votes_no | 161 | 29 |
| trusts_nominee | 63 | 14 |
| gravedigger_wants_hanging | 42 | 8 |
| ill_omened_cost | 37 | 6 |
| distrusts_nominator | 16 | 9 |
| resentment | 12 | 3 |

### 10 NPCs, passive (n=450 games, 18261 good votes)

- Yes: 7321 (40.1%). Close: 2034 (11.1%). Pivotal: 3060 (16.8%); close and pivotal: 325 (1.8%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 7278 | 1739 |
| town_pressure | 1376 | 335 |
| shared_execution_priority | 1357 | 226 |
| player_votes_no | 768 | 102 |
| prefers_block | 537 | 110 |
| revenant_curse | 383 | 3 |
| self_nomination | 292 | 7 |
| trusts_nominee | 77 | 16 |
| ill_omened_cost | 53 | 9 |
| gravedigger_wants_hanging | 52 | 6 |
| resentment | 16 | 4 |
| distrusts_nominator | 10 | 1 |

## Marked watch

- Games with Marked dealt: 336; with an evil Marked claim: 92.
- (a) The real holder was never hanged: 80 of 92 games with an evil Marked claim; 285 of 336 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 2 | +0.009 | 1 | 1 | 1 |
| Minion | 9 | -0.070 | 0 | 9 | 9 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (1346 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 31941 | 0.52 | 4.93 | +0.60 (4712) | +0.35 (5697) | −0.43 (3796) | 45.3% | 34.2% | 5280 |
| veteran | 2254 | 0.36 | 2.18 | +0.62 (161) | +0.58 (148) | −0.23 (301) | 52.1% | 47.7% | 947 |
| gravedigger | 21049 | 0.36 | 5.00 | +0.19 (1373) | +0.16 (2188) | −0.25 (2165) | 38.6% | 38.0% | 9021 |
| monitor | 11395 | 0.32 | 5.32 | +0.24 (1220) | +0.20 (2394) | −0.22 (1379) | 33.8% | 33.7% | 2513 |
| rumormonger | 138371 | 0.30 | 5.55 | +0.17 (27406) | +0.17 (42522) | −0.50 (6436) | 39.2% | 36.8% | 33260 |
| archivist | 130164 | 0.30 | 5.27 | +0.64 (6319) | +0.59 (11607) | −0.19 (26219) | 35.3% | 35.4% | 32732 |
| chronicler | 18632 | 0.29 | 4.53 | +0.31 (1639) | +0.27 (2078) | −0.22 (1563) | 44.1% | 39.4% | 8383 |
| augur | 2407 | 0.26 | 3.08 | +0.21 (206) | +0.22 (361) | −0.17 (169) | 36.3% | 32.8% | 1025 |
| warden | 50 | 0.26 | 1.31 | +0.10 (12) | +0.10 (21) | – | 36.4% | 31.3% | 5 |
| martyr | 7362 | 0.26 | 2.70 | – | – | −0.17 (1318) | – | – | 2794 |
| surveyor | 118233 | 0.24 | 5.38 | +0.26 (13836) | +0.23 (22757) | −0.21 (14841) | 37.8% | 35.1% | 28655 |
| confessor | 29986 | 0.24 | 3.95 | +0.17 (4065) | +0.16 (9561) | −0.46 (2440) | 29.8% | 31.5% | 6930 |
| magistrate | 13276 | 0.24 | 3.45 | +0.22 (1304) | +0.17 (2123) | −0.23 (1349) | 38.1% | 35.6% | 4648 |
| secret_claim | 48856 | 0.23 | 5.75 | +0.05 (2) | – | −0.13 (9308) | 100.0% | 100.0% | 15283 |
| sighting | 2522 | 0.19 | 3.20 | +0.25 (139) | +0.18 (188) | −0.14 (438) | 42.5% | 33.3% | 155 |
| psychologist | 5241 | 0.18 | 2.72 | +0.40 (158) | +0.36 (169) | −0.13 (446) | 48.3% | 37.0% | 1725 |
| claim | 19255 | 0.16 | 5.38 | – | – | −0.15 (634) | – | – | 1847 |
| nightwatch | 1517 | 0.14 | 1.42 | +0.23 (158) | +0.13 (201) | −0.12 (216) | 44.0% | 32.7% | 36 |
| clerk | 89541 | 0.13 | 5.30 | +0.08 (15700) | +0.08 (26969) | −0.26 (4387) | 36.8% | 33.7% | 16204 |
| gift_hint | 17595 | 0.13 | 0.41 | +0.06 (3466) | +0.06 (6703) | – | 34.1% | 33.7% | 4140 |
| refusal | 43 | 0.12 | 0.18 | – | – | – | – | – | 0 |
| seer | 8975 | 0.11 | 0.92 | +0.10 (1005) | +0.10 (2440) | −0.10 (1467) | 29.2% | 35.2% | 901 |
| executor | 2541 | 0.11 | 2.41 | +0.06 (2) | +0.06 (1) | −0.22 (8) | 66.7% | 50.0% | 101 |
| registrar | 2312 | 0.10 | 2.52 | +0.12 (50) | +0.11 (51) | −1.23 (1) | 49.5% | 44.4% | 75 |
| trace | 41 | 0.10 | 0.22 | +0.09 (12) | +0.07 (10) | – | 54.5% | 37.4% | 19 |
| sexton | 78 | 0.08 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 18314 | 0.53 | 4.93 | +0.57 (2537) | +0.36 (3587) | −0.44 (2073) | 41.4% | 32.6% | 3222 |
| gravedigger | 14689 | 0.36 | 5.00 | +0.19 (919) | +0.17 (1506) | −0.26 (1350) | 37.9% | 37.7% | 6577 |
| veteran | 1406 | 0.34 | 2.01 | +0.60 (91) | +0.54 (79) | −0.22 (150) | 53.5% | 50.9% | 724 |
| monitor | 8826 | 0.31 | 5.32 | +0.25 (988) | +0.19 (1858) | −0.21 (990) | 34.7% | 33.2% | 2020 |
| rumormonger | 52957 | 0.31 | 5.55 | +0.18 (8886) | +0.17 (13620) | −0.47 (2328) | 39.5% | 37.6% | 17484 |
| chronicler | 10451 | 0.30 | 4.43 | +0.34 (776) | +0.27 (1047) | −0.22 (830) | 42.6% | 38.2% | 5118 |
| archivist | 50067 | 0.30 | 5.27 | +0.64 (2023) | +0.57 (3740) | −0.19 (8642) | 35.1% | 35.5% | 17264 |
| warden | 50 | 0.26 | 1.31 | +0.10 (12) | +0.10 (21) | – | 36.4% | 31.3% | 5 |
| augur | 1361 | 0.26 | 3.08 | +0.25 (95) | +0.21 (176) | −0.17 (74) | 35.1% | 32.7% | 670 |
| martyr | 3339 | 0.26 | 2.52 | – | – | −0.17 (506) | – | – | 1526 |
| surveyor | 45091 | 0.25 | 5.16 | +0.26 (4531) | +0.23 (7427) | −0.22 (4890) | 37.9% | 35.7% | 15102 |
| confessor | 21752 | 0.24 | 3.95 | +0.17 (2905) | +0.16 (7122) | −0.47 (1698) | 29.0% | 30.8% | 5069 |
| magistrate | 9863 | 0.24 | 3.45 | +0.22 (939) | +0.17 (1619) | −0.24 (961) | 36.7% | 34.4% | 3548 |
| secret_claim | 22703 | 0.23 | 5.75 | +0.05 (2) | – | −0.13 (3636) | 100.0% | 100.0% | 9084 |
| sighting | 2430 | 0.19 | 3.20 | +0.24 (135) | +0.19 (180) | −0.14 (419) | 42.9% | 33.8% | 147 |
| psychologist | 3087 | 0.18 | 2.72 | +0.40 (67) | +0.33 (104) | −0.13 (228) | 39.2% | 34.8% | 1179 |
| claim | 8781 | 0.18 | 5.28 | – | – | −0.16 (380) | – | – | 1320 |
| clerk | 29801 | 0.14 | 5.18 | +0.09 (4381) | +0.08 (7614) | −0.27 (1315) | 36.5% | 33.5% | 7479 |
| nightwatch | 1461 | 0.14 | 1.42 | +0.23 (156) | +0.13 (198) | −0.12 (202) | 44.1% | 32.7% | 36 |
| gift_hint | 6838 | 0.12 | 0.41 | +0.07 (1104) | +0.06 (2268) | – | 32.7% | 32.6% | 2296 |
| refusal | 43 | 0.12 | 0.18 | – | – | – | – | – | 0 |
| seer | 6530 | 0.11 | 0.92 | +0.10 (650) | +0.11 (1746) | −0.09 (1101) | 27.1% | 34.1% | 608 |
| executor | 1326 | 0.11 | 2.41 | +0.07 (1) | +0.06 (1) | −0.22 (8) | 50.0% | 50.0% | 66 |
| trace | 37 | 0.10 | 0.22 | +0.10 (10) | +0.08 (8) | – | 55.6% | 36.2% | 19 |
| registrar | 1371 | 0.10 | 2.52 | +0.11 (26) | +0.12 (25) | −1.23 (1) | 51.0% | 45.9% | 45 |
| sexton | 56 | 0.08 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 43.1% / 40.3% (18407) | – | 23.3% / 25.7% (4099) | – | 27.8% of 5439 | 31.3% of 2608 | 3014 (−0.81) / 677 (+0.36) | 750 (−0.36) / 479 (+1.42) |
| archivist | 49.4% / 39.7% (3992) | 5.4% / 38.5% (184) | 2.5% / 24.6% (1587) | – | 35.0% of 16577 | 33.3% of 6831 | 1465 (−0.17) / 243 (+0.35) | 417 (−0.10) / 293 (+0.44) |
| surveyor | 47.2% / 39.8% (8003) | 20.2% / 39.2% (297) | 18.9% / 26.2% (3658) | – | 32.7% of 9990 | 33.0% of 3998 | 2248 (−0.07) / 48 (+0.28) | 973 (−0.07) / 88 (+0.71) |
| clerk | 44.9% / 36.9% (7971) | 27.3% / 36.8% (754) | 18.2% / 24.3% (3270) | – | 14.2% of 3276 | 44.5% of 1477 | 3309 (−0.08) / 378 (+0.28) | 1136 (−0.08) / 227 (+0.44) |
| secret_claim | – | – | 100.0% / 100.0% (2) | – | 43.7% of 3017 | 29.1% of 7966 | 0 / 764 (+0.74) | 0 / 1870 (+1.07) |
| confessor | 42.5% / 37.3% (3655) | 24.2% / 37.0% (161) | 21.1% / 26.7% (6211) | – | 30.6% of 2696 | 51.4% of 1561 | 594 (−0.16) / 328 (+0.33) | 1141 (−0.13) / 128 (+0.49) |
| dowser | 49.5% / 35.1% (4381) | 23.5% / 39.8% (234) | 20.9% / 24.3% (1509) | – | 23.0% of 6397 | 28.4% of 1431 | 502 (−0.24) / 41 (+0.22) | 135 (−0.08) / 22 (+1.14) |
| gravedigger | 49.9% / 49.6% (1171) | 36.9% / 36.0% (122) | 25.6% / 25.7% (1132) | – | 32.9% of 2627 | 29.2% of 1427 | 666 (−0.11) / 94 (+2.35) | 503 (−0.11) / 161 (+1.85) |
| chronicler | 49.1% / 42.3% (1293) | – | 26.6% / 28.2% (530) | – | 35.4% of 1487 | 31.1% of 979 | 523 (−0.48) / 94 (+0.21) | 239 (−0.34) / 188 (+0.92) |
| magistrate | 50.7% / 40.9% (1222) | 36.6% / 40.1% (71) | 23.2% / 27.8% (1265) | – | 28.5% of 2013 | 37.5% of 978 | 376 (−0.14) / 13 (+0.26) | 264 (−0.08) / 47 (+0.35) |
| monitor | 39.0% / 36.4% (2077) | 28.8% / 39.2% (73) | 22.7% / 22.9% (696) | – | 36.8% of 2192 | 25.8% of 621 | 480 (−1.08) / 285 (+0.34) | 99 (−0.74) / 186 (+1.37) |
| claim | – | – | – | – | 44.3% of 542 | 32.4% of 432 | 87 (−0.08) / 4369 (+0.16) | 119 (−0.08) / 1907 (+0.25) |
| gift_hint | 42.6% / 42.7% (1487) | – | 24.9% / 24.7% (1885) | – | – | – | 644 (−0.41) / 0 | 526 (−0.41) / 0 |
| seer | 34.6% / 36.6% (1710) | 28.3% / 40.2% (198) | 0.4% / 23.0% (488) | – | 37.4% of 2135 | 30.5% of 561 | 259 (−0.21) / 89 (+0.39) | 8 (−0.12) / 138 (+0.13) |
| martyr | – | – | – | – | 32.5% of 1136 | 36.9% of 122 | 25 (−0.08) / 244 (+0.55) | 0 / 34 (+0.65) |
| psychologist | 58.3% / 40.9% (115) | – | 0.0% / 22.1% (56) | – | 28.7% of 502 | 31.8% of 264 | 330 (−0.14) / 9 (+0.41) | 587 (−0.09) / 37 (+0.42) |
| sighting | 48.0% / 35.4% (229) | – | 23.8% / 28.9% (80) | 100.0% / 35.4% (6) | 31.9% of 1029 | 24.4% of 340 | 7 (−0.85) / 378 (+0.23) | 11 (−0.42) / 165 (+0.42) |
| nightwatch | 50.0% / 35.4% (260) | 0.0% / 37.5% (1) | 28.0% / 25.0% (93) | – | 23.6% of 709 | 14.7% of 218 | 42 (−0.08) / 38 (+0.23) | 0 / 56 (+0.06) |
| veteran | 53.5% / 50.9% (170) | – | – | – | 36.9% of 407 | – | 105 (−0.60) / 0 | – |
| registrar | 52.2% / 45.4% (46) | 40.0% / 50.0% (5) | – | – | 0.0% of 14 | 0.0% of 1 | 952 (−0.08) / 0 | 284 (−0.08) / 0 |
| augur | 37.2% / 38.6% (113) | 0.0% / 50.0% (1) | 33.8% / 28.4% (157) | – | 33.3% of 126 | 23.1% of 130 | 40 (−0.47) / 18 (+0.32) | 74 (−0.50) / 28 (+0.45) |
| executor | 50.0% / 50.0% (2) | – | – | – | 47.1% of 17 | – | 762 (−0.08) / 0 | 453 (−0.08) / 0 |
| sexton | – | – | – | – | – | – | 53 (−0.08) / 0 | 3 (−0.07) / 0 |
| warden | 36.4% / 31.3% (33) | – | – | – | 0.0% of 4 | – | 8 (−0.51) / 0 | – |
| refusal | – | – | – | – | – | – | 0 / 2 (+0.18) | 0 / 41 (+0.12) |
| trace | – | – | – | 55.6% / 36.2% (18) | – | – | – | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| core:alibix2+archivist+confessor+nightwatchx2+rumormonger+sightingx10 | 18 | 2.98 | 6.33 | – | – | – | – | – | 2 |
| core:alibix3+archivist+confessorx2+coverage+lamplighterx2+nightwatchx2+registrarx3+rumormonger+sightingx8+surveyor+trace | 18 | 2.78 | 5.33 | – | – | – | – | – | 0 |
| core:chronicler+claim+clerk+confessorx2+dowserx2+executorx2+registrarx2+rumormonger+surveyor | 27 | 2.76 | 4.10 | +2.58 (2) | – | – | 100.0% | 100.0% | 4 |
| core:alibi+archivist+claim+clerk+confessor+nightwatchx2+rumormonger+sightingx9 | 18 | 2.63 | 6.71 | – | – | – | – | – | 0 |
| core:alibix3+archivist+confessorx2+coverage+lamplighterx2+nightwatchx2+refusal+registrarx4+sightingx8+surveyor+tracex2 | 18 | 2.53 | 5.30 | – | – | – | – | – | 2 |
| item:alibix6+lamplighterx4+nightwatchx4+sightingx8+warden | 18 | 2.43 | 3.92 | – | – | – | – | – | 0 |
| item:alibix5+lamplighterx4+nightwatchx4+sightingx6 | 18 | 2.34 | 4.46 | – | – | – | – | – | 0 |
| item:alibix6+lamplighterx4+nightwatchx4+sightingx7+warden | 18 | 2.34 | 3.91 | – | – | – | – | – | 0 |
| core:augurx2+chronicler+confessorx3+dowserx3+gravediggerx2+locationx5+rumormonger | 18 | 2.34 | 6.00 | – | – | – | – | – | 4 |
| core:alibix2+claim+confessor+nightwatchx2+rumormonger+sightingx10 | 16 | 2.33 | 6.08 | – | – | – | – | – | 2 |
| core:alibix2+archivist+dowser+psychologistx2+rumormonger+sightingx2 | 18 | 2.32 | 7.27 | +1.71 (2) | +1.45 (4) | – | 33.3% | 33.3% | 4 |
| core:alibix2+chronicler+clerk+lamplighterx4+magistratex2+nightwatchx4+refusalx4+registrarx3+rumormonger+sightingx7+surveyor+tracex2 | 18 | 2.28 | 5.05 | – | – | – | – | – | 2 |
| item:alibix7+lamplighterx4+nightwatchx4+sightingx11+wardenx3 | 18 | 2.21 | 3.79 | – | – | – | – | – | 0 |
| core:alibix3+clerk+confessorx2+dowserx3+monitorx2+psychologistx2+refusalx2+rumormonger+sightingx7+surveyor | 18 | 2.18 | 4.62 | – | – | – | – | – | 4 |
| core:alibi+archivist+dowserx2+lamplighterx2+martyr+monitorx2+nightwatchx2+psychologistx2+refusal+registrarx3+sightingx4+surveyor | 34 | 2.16 | 3.24 | – | – | – | – | – | 0 |
| core:alibix4+augurx4+clerk+gravedigger+lamplighterx5+locationx18+monitorx3+refusal+rumormonger+sightingx11+surveyor+warden | 18 | 2.15 | 4.73 | – | – | – | – | – | 0 |
| item:alibix4+lamplighterx2+nightwatchx3+sightingx5+warden | 18 | 2.15 | 4.70 | – | – | – | – | – | 2 |
| core:alibix4+augurx2+confessorx2+dowserx2+gravedigger+locationx8+nightwatchx3+registrarx2+rumormonger+sightingx5+trace | 18 | 2.14 | 4.11 | – | – | – | – | – | 2 |
| core:alibi+chronicler+clerk+lamplighterx3+magistrate+nightwatchx3+refusalx3+registrarx3+rumormonger+sightingx5+surveyor+tracex2 | 18 | 2.14 | 4.29 | – | – | – | – | – | 2 |
| core:alibi+archivist+augur+confessorx2+dowserx4+locationx3+nightwatchx4+registrarx4+rumormonger+sightingx5 | 18 | 2.13 | 4.09 | – | – | – | – | – | 2 |
| item:alibix4+lamplighterx5+nightwatchx5+refusalx2+sightingx12 | 18 | 2.12 | 4.79 | – | – | −3.94 (2) | – | – | 2 |
| core:alibix4+archivist+augur+clerk+dowserx3+lamplighterx3+locationx3+nightwatchx2+rumormonger+sightingx5+surveyor+trace | 16 | 2.12 | 4.14 | – | – | – | – | – | 0 |
| core:archivist+chronicler+claim+clerk+confessor+dowserx2+executorx2+registrarx2+rumormonger+surveyor | 18 | 2.11 | 4.12 | – | – | – | – | – | 2 |
| item:alibix2+lamplighterx4+nightwatchx2+refusal+sightingx14+trace | 18 | 2.08 | 4.34 | – | – | −2.98 (1) | – | – | 5 |
| item:alibix7+lamplighterx5+nightwatchx2+sightingx15+trace | 18 | 2.08 | 3.88 | – | – | −2.21 (2) | – | – | 2 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:archivist+clerk+confessorx4+refusalx2+registrarx2+trace | 15 | 0.60 | 2.93 | – | – | – | – | – | 6 |
| npc:dowser+gravedigger+rumormonger | 30 | 0.45 | 3.91 | – | +0.06 (1) | −0.07 (2) | 0.0% | 66.7% | 12 |
| npc:confessor+monitorx2 | 16 | 0.44 | 1.21 | +0.99 (4) | – | −0.15 (3) | 100.0% | 80.0% | 0 |
| npc:archivist+dowserx3+monitorx3+seerx2 | 16 | 0.44 | 1.77 | +1.47 (2) | – | −0.13 (2) | 100.0% | 100.0% | 5 |
| npc:confessor+nightwatch+trace | 12 | 0.43 | 0.75 | – | +0.05 (2) | – | 0.0% | 33.3% | 0 |
| npc:claim+dowser+registrar | 11 | 0.42 | 2.13 | +0.38 (1) | +0.06 (2) | −0.48 (1) | 33.3% | 40.0% | 0 |
| npc:archivist+clerk+gravediggerx2+monitorx3+registrarx4+seerx2+sighting | 26 | 0.42 | 1.87 | – | – | – | – | – | 8 |
| npc:archivist+augurx3+gravedigger+nightwatch+rumormonger+sighting | 17 | 0.41 | 2.12 | +0.26 (3) | – | −2.12 (1) | 100.0% | 66.7% | 4 |
| npc:augur+dowser+rumormonger | 27 | 0.40 | 2.73 | +0.32 (3) | – | −0.05 (1) | 100.0% | 66.7% | 8 |
| npc:archivist+confessorx2+dowserx2+nightwatchx3+registrarx4+rumormonger+surveyor | 28 | 0.40 | 1.28 | – | – | – | – | – | 4 |
| npc:magistrate+registrar+rumormonger | 27 | 0.37 | 1.58 | – | – | −0.18 (4) | – | – | 10 |
| npc:archivist+chronicler+dowser+gravedigger | 29 | 0.37 | 3.70 | +0.32 (2) | +0.14 (2) | – | 50.0% | 25.0% | 11 |
| npc:clerk+dowserx2+magistrate+nightwatchx2+rumormonger | 35 | 0.36 | 2.28 | – | +0.09 (2) | – | 0.0% | 0.0% | 11 |
| player:contextx7+dowser+eveningx2+gravedigger+location+sighting+trace | 23 | 0.36 | 1.24 | – | – | – | – | – | 7 |
| npc:archivist+augur+dowser | 16 | 0.35 | 1.23 | – | +0.05 (1) | −0.10 (2) | 0.0% | 50.0% | 4 |
| npc:augurx2+claim+registrar | 19 | 0.35 | 1.89 | – | – | −0.18 (4) | – | – | 7 |
| npc:confessorx3+dowserx2+rumormonger | 16 | 0.35 | 0.67 | +0.41 (1) | – | −0.20 (3) | 100.0% | 100.0% | 7 |
| npc:magistratex2+nightwatch+rumormonger | 18 | 0.35 | 1.79 | – | +0.32 (1) | −0.72 (1) | 0.0% | 33.3% | 4 |
| npc:archivist+claim+clerk+registrar | 38 | 0.34 | 1.86 | +0.05 (1) | – | −0.05 (4) | 100.0% | 100.0% | 5 |
| npc:claim+clerk+confessor+location+magistrate+registrar+rumormonger+seer+sighting+trace | 16 | 0.34 | 1.99 | – | – | – | – | – | 2 |
| npc:archivistx2+claim | 16 | 0.34 | 1.22 | – | – | – | – | – | 0 |
| npc:context+registrar+seerx2+sighting | 10 | 0.33 | 1.13 | – | – | −0.06 (1) | – | – | 4 |
| npc:dowserx3+executor+magistrate+registrarx3 | 54 | 0.33 | 2.39 | +0.14 (3) | – | −0.07 (1) | 100.0% | 44.4% | 13 |
| npc:confessor+lamplighter+nightwatch | 15 | 0.33 | 2.72 | +0.10 (2) | +0.08 (3) | – | 40.0% | 33.3% | 3 |
| npc:confessor+nightwatchx2 | 10 | 0.33 | 1.12 | – | – | −0.10 (2) | – | – | 2 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 4 — seeds 100363 (timeout), 100352 (timeout), 100306 (timeout), 100411 (timeout)
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 371.3 | 768.5 | 1761.1 |
| 10 NPCs, bot, no presenting insight 1.0 | 336.5 | 724.4 | 1699.5 |
| 10 NPCs, passive | 120.1 | 286.1 | 922.9 |

Slowest seeds: 100230 (10 NPCs bot, 1761 s), 100230 (10 NPCs no_present, 1700 s), 100150 (10 NPCs bot, 1661 s), 100352 (10 NPCs bot, 1646 s), 100306 (10 NPCs bot, 1643 s), 100386 (10 NPCs bot, 1551 s), 100039 (10 NPCs no_present, 1503 s), 100301 (10 NPCs bot, 1374 s), 100300 (10 NPCs bot, 1351 s), 100259 (10 NPCs bot, 1321 s), 100416 (10 NPCs bot, 1313 s), 100112 (10 NPCs no_present, 1295 s), 100336 (10 NPCs bot, 1294 s), 100416 (10 NPCs no_present, 1262 s), 100001 (10 NPCs bot, 1255 s), 100259 (10 NPCs no_present, 1251 s), 100157 (10 NPCs no_present, 1241 s), 100001 (10 NPCs no_present, 1222 s), 100231 (10 NPCs no_present, 1203 s), 100261 (10 NPCs no_present, 1166 s)

