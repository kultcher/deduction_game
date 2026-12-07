# Balance sweep report

Records: 4799 games, 1 failed, 0 stuck (left out of the rates). Commit(s): `6605946dc7`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 7 NPCs, passive | 600 | 37.2% (33.4%–41.1%) | 3.59 | 0.75 | 0.82 | 2.56 | 3.3% | 0.10 |
| 7 NPCs, passive, Storyteller neutral | 600 | 40.5% (36.6%–44.5%) | 3.55 | 0.75 | 0.89 | 2.55 | 3.0% | 0.11 |
| 7 NPCs, passive, Storyteller off | 600 | 37.7% (33.9%–41.6%) | 3.61 | 0.69 | 0.86 | 2.49 | 3.8% | 0.10 |
| 10 NPCs, bot insight 1.0 | 599 | 65.4% (61.5%–69.1%) | 4.19 | 0.77 | 1.97 | 2.34 | 9.5% | 0.18 |
| 10 NPCs, bot insight 1.0, Storyteller off | 600 | 66.8% (63.0%–70.5%) | 4.16 | 0.73 | 2.01 | 2.41 | 7.7% | 0.16 |
| 10 NPCs, passive | 600 | 43.7% (39.8%–47.7%) | 4.58 | 1.12 | 1.53 | 2.60 | 4.0% | 0.23 |
| 10 NPCs, passive, Storyteller neutral | 600 | 46.3% (42.4%–50.3%) | 4.55 | 1.03 | 1.54 | 2.59 | 3.8% | 0.21 |
| 10 NPCs, passive, Storyteller off | 600 | 48.0% (44.0%–52.0%) | 4.50 | 1.00 | 1.58 | 2.56 | 4.8% | 0.23 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 7 NPCs, passive | 6.29 | 16.1% | 42.0% | 3.02 | 23.1% | 22.1% | 20.8% |
| 7 NPCs, passive, Storyteller neutral | 6.19 | 16.9% | 41.3% | 2.91 | 23.9% | 22.6% | 21.2% |
| 7 NPCs, passive, Storyteller off | 6.51 | 15.0% | 43.1% | 3.06 | 21.1% | 20.1% | 18.7% |
| 10 NPCs, bot insight 1.0 | 9.05 | 12.6% | 24.7% | 3.98 | 11.3% | 10.7% | 9.1% |
| 10 NPCs, bot insight 1.0, Storyteller off | 9.10 | 12.7% | 24.5% | 3.99 | 11.0% | 9.9% | 8.7% |
| 10 NPCs, passive | 10.61 | 10.2% | 34.8% | 5.08 | 22.1% | 21.3% | 18.0% |
| 10 NPCs, passive, Storyteller neutral | 10.46 | 9.9% | 35.6% | 5.01 | 20.6% | 20.2% | 16.8% |
| 10 NPCs, passive, Storyteller off | 10.35 | 9.5% | 35.0% | 4.89 | 20.7% | 19.7% | 16.2% |

### End reasons and solvability

**7 NPCs, passive** (n=600)

- Only two townsfolk remain and the Demon still walks among them.: 377 (62.8%)
- The Demon's host was executed.: 223 (37.2%)
- Demon evidence on the board: 55.5% of games; good win rate 47.1% of 333
- Demon evidence reachable: 99.8% of games; good win rate 37.1% of 599
- Neither: 0.2% of games; good win rate 100.0% of 1
- Deal fallback (guarantees or night-walker band not met): 0 games

**7 NPCs, passive, Storyteller neutral** (n=600)

- Only two townsfolk remain and the Demon still walks among them.: 356 (59.3%)
- The Demon's host was executed.: 243 (40.5%)
- Time ran out: the Demon survived 6 days.: 1 (0.2%)
- Demon evidence on the board: 59.3% of games; good win rate 50.6% of 356
- Demon evidence reachable: 99.8% of games; good win rate 40.4% of 599
- Neither: 0.2% of games; good win rate 100.0% of 1
- Deal fallback (guarantees or night-walker band not met): 0 games

**7 NPCs, passive, Storyteller off** (n=600)

- Only two townsfolk remain and the Demon still walks among them.: 373 (62.2%)
- The Demon's host was executed.: 226 (37.7%)
- Time ran out: the Demon survived 6 days.: 1 (0.2%)
- Demon evidence on the board: 63.8% of games; good win rate 44.6% of 383
- Demon evidence reachable: 100.0% of games; good win rate 37.7% of 600
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

**10 NPCs, bot insight 1.0** (n=599)

- The Demon's host was executed.: 392 (65.4%)
- Only two townsfolk remain and the Demon still walks among them.: 159 (26.5%)
- No good soul remains.: 47 (7.8%)
- Time ran out: the Demon survived 8 days.: 1 (0.2%)
- Demon evidence on the board: 99.7% of games; good win rate 65.3% of 597
- Demon evidence reachable: 78.3% of games; good win rate 65.0% of 469
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

**10 NPCs, bot insight 1.0, Storyteller off** (n=600)

- The Demon's host was executed.: 401 (66.8%)
- Only two townsfolk remain and the Demon still walks among them.: 151 (25.2%)
- No good soul remains.: 48 (8.0%)
- Demon evidence on the board: 99.7% of games; good win rate 66.7% of 598
- Demon evidence reachable: 78.2% of games; good win rate 68.0% of 469
- Neither: 0.2% of games; good win rate 100.0% of 1
- Deal fallback (guarantees or night-walker band not met): 0 games

**10 NPCs, passive** (n=600)

- The Demon's host was executed.: 262 (43.7%)
- Only two townsfolk remain and the Demon still walks among them.: 189 (31.5%)
- No good soul remains.: 149 (24.8%)
- Demon evidence on the board: 76.0% of games; good win rate 48.5% of 456
- Demon evidence reachable: 100.0% of games; good win rate 43.7% of 600
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

**10 NPCs, passive, Storyteller neutral** (n=600)

- The Demon's host was executed.: 278 (46.3%)
- Only two townsfolk remain and the Demon still walks among them.: 184 (30.7%)
- No good soul remains.: 138 (23.0%)
- Demon evidence on the board: 76.8% of games; good win rate 50.5% of 461
- Demon evidence reachable: 100.0% of games; good win rate 46.3% of 600
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

**10 NPCs, passive, Storyteller off** (n=600)

- The Demon's host was executed.: 288 (48.0%)
- Only two townsfolk remain and the Demon still walks among them.: 171 (28.5%)
- No good soul remains.: 141 (23.5%)
- Demon evidence on the board: 78.8% of games; good win rate 52.4% of 473
- Demon evidence reachable: 99.8% of games; good win rate 47.9% of 599
- Neither: 0.2% of games; good win rate 100.0% of 1
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 7 NPCs, passive

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 171 | 49.7% | 429 | 32.2% | +17.5 (+8.8 to +26.2) **\*** |
| dowser | 180 | 46.7% | 420 | 33.1% | +13.6 (+5.0 to +22.1) **\*** |
| registrar | 206 | 31.1% | 394 | 40.4% | -9.3 (-17.3 to -1.3) **\*** |
| executor | 48 | 29.2% | 552 | 37.9% | -8.7 (-22.2 to +4.8) |
| monitor | 51 | 45.1% | 549 | 36.4% | +8.7 (-5.6 to +22.9) |
| lamplighter | 153 | 32.7% | 447 | 38.7% | -6.0 (-14.7 to +2.7) |
| psychologist | 38 | 31.6% | 562 | 37.5% | -6.0 (-21.3 to +9.3) |
| sexton | 41 | 31.7% | 559 | 37.6% | -5.9 (-20.7 to +8.9) |
| martyr | 47 | 31.9% | 553 | 37.6% | -5.7 (-19.6 to +8.2) |
| gravedigger | 146 | 33.6% | 454 | 38.3% | -4.8 (-13.6 to +4.1) |
| surveyor | 263 | 34.6% | 337 | 39.2% | -4.6 (-12.3 to +3.2) |
| medium | 119 | 33.6% | 481 | 38.0% | -4.4 (-14.0 to +5.1) |
| augur | 113 | 33.6% | 487 | 38.0% | -4.4 (-14.1 to +5.4) |
| chronicler | 33 | 33.3% | 567 | 37.4% | -4.1 (-20.6 to +12.5) |
| archivist | 270 | 39.3% | 330 | 35.5% | +3.8 (-4.0 to +11.6) |
| warden | 111 | 39.6% | 489 | 36.6% | +3.0 (-7.0 to +13.1) |
| clerk | 372 | 37.9% | 228 | 36.0% | +1.9 (-6.0 to +9.9) |
| veteran | 42 | 35.7% | 558 | 37.3% | -1.6 (-16.6 to +13.5) |
| confessor | 108 | 36.1% | 492 | 37.4% | -1.3 (-11.3 to +8.7) |
| magistrate | 34 | 38.2% | 566 | 37.1% | +1.1 (-15.7 to +17.9) |
| rumormonger | 341 | 37.0% | 259 | 37.5% | -0.5 (-8.3 to +7.3) |
| seer | 113 | 37.2% | 487 | 37.2% | +0.0 (-9.9 to +9.9) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer | 166 | 57.2% | 434 | 29.5% | +27.7 (+19.1 to +36.4) **\*** |
| revenant | 148 | 24.3% | 452 | 41.4% | -17.0 (-25.3 to -8.8) **\*** |
| poisoner | 130 | 27.7% | 470 | 39.8% | -12.1 (-21.0 to -3.2) **\*** |
| scion | 156 | 35.9% | 444 | 37.6% | -1.7 (-10.5 to +7.1) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 143 | 29.4% | 457 | 39.6% | -10.2 (-18.9 to -1.5) **\*** |
| ill_omened | 160 | 40.6% | 440 | 35.9% | +4.7 (-4.1 to +13.5) |
| unrequited | 148 | 39.9% | 452 | 36.3% | +3.6 (-5.5 to +12.6) |
| marked | 149 | 38.3% | 451 | 36.8% | +1.4 (-7.5 to +10.4) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 3 night-walkers | 204 | 39.2% | 396 | 36.1% | +3.1 (-5.1 to +11.3) |
| 2 night-walkers | 328 | 36.0% | 272 | 38.6% | -2.6 (-10.4 to +5.1) |
| 4 night-walkers | 68 | 36.8% | 532 | 37.2% | -0.5 (-12.6 to +11.7) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 372 | 2.9 | 15.9% | 21.0% | 94.6% |
| rumormonger | 341 | 2.8 | 19.4% | 21.7% | 95.0% |
| archivist | 270 | 2.4 | 32.6% | 17.0% | 97.8% |
| surveyor | 263 | 2.7 | 20.5% | 17.5% | 94.3% |
| registrar | 206 | 2.1 | 50.0% | 13.6% | 84.0% |
| dowser | 180 | 1.7 | 66.1% | 6.7% | 86.1% |
| nightwatch | 171 | 2.0 | 51.5% | 2.3% | 87.7% |
| lamplighter | 153 | 2.4 | 30.1% | 13.1% | 87.6% |
| gravedigger | 146 | 2.0 | 50.0% | 15.1% | 89.7% |
| medium | 119 | 2.1 | 48.7% | 16.0% | 89.9% |
| augur | 113 | 2.1 | 52.2% | 10.6% | 84.1% |
| seer | 113 | 1.9 | 59.3% | 8.0% | 80.5% |
| warden | 111 | 2.0 | 50.5% | 7.2% | 82.9% |
| confessor | 108 | 1.9 | 55.6% | 11.1% | 82.4% |
| monitor | 51 | 2.0 | 52.9% | 5.9% | 80.4% |
| executor | 48 | 2.5 | 31.2% | 12.5% | 85.4% |
| martyr | 47 | 3.1 | 12.8% | 31.9% | 80.9% |
| veteran | 42 | 3.8 | 2.4% | 26.2% | 97.6% |
| sexton | 41 | 2.6 | 36.6% | 17.1% | 78.0% |
| psychologist | 38 | 2.3 | 39.5% | 10.5% | 89.5% |
| magistrate | 34 | 2.0 | 61.8% | 8.8% | 79.4% |
| chronicler | 33 | 2.4 | 24.2% | 27.3% | 75.8% |

**Evil bluffs claimed**

| Bluff | Times claimed | Contested | Bluffer executed |
|---|---|---|---|
| confessor | 94 | 0.0% | 47.9% |
| medium | 90 | 1.1% | 38.9% |
| gravedigger | 89 | 0.0% | 36.0% |
| lamplighter | 83 | 4.8% | 50.6% |
| archivist | 74 | 2.7% | 48.6% |
| registrar | 73 | 0.0% | 52.1% |
| surveyor | 72 | 1.4% | 43.1% |
| dowser | 72 | 0.0% | 36.1% |
| nightwatch | 65 | 0.0% | 12.3% |
| rumormonger | 65 | 4.6% | 47.7% |
| clerk | 62 | 6.5% | 50.0% |
| magistrate | 51 | 0.0% | 35.3% |
| psychologist | 47 | 0.0% | 53.2% |
| chronicler | 46 | 0.0% | 47.8% |
| augur | 45 | 0.0% | 46.7% |
| seer | 44 | 0.0% | 22.7% |
| executor | 43 | 0.0% | 32.6% |
| monitor | 40 | 0.0% | 27.5% |
| warden | 10 | 0.0% | 60.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

### 7 NPCs, passive, Storyteller neutral

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 171 | 56.1% | 429 | 34.3% | +21.9 (+13.2 to +30.6) **\*** |
| sexton | 41 | 26.8% | 559 | 41.5% | -14.7 (-28.8 to -0.5) **\*** |
| chronicler | 33 | 27.3% | 567 | 41.3% | -14.0 (-29.7 to +1.7) |
| martyr | 47 | 29.8% | 553 | 41.4% | -11.6 (-25.3 to +2.1) |
| warden | 111 | 49.5% | 489 | 38.4% | +11.1 (+0.9 to +21.4) **\*** |
| augur | 113 | 31.9% | 487 | 42.5% | -10.6 (-20.3 to -1.0) **\*** |
| psychologist | 38 | 31.6% | 562 | 41.1% | -9.5 (-24.9 to +5.8) |
| dowser | 180 | 46.7% | 420 | 37.9% | +8.8 (+0.2 to +17.4) **\*** |
| gravedigger | 146 | 34.2% | 454 | 42.5% | -8.3 (-17.2 to +0.7) |
| seer | 113 | 46.9% | 487 | 39.0% | +7.9 (-2.3 to +18.1) |
| monitor | 51 | 47.1% | 549 | 39.9% | +7.2 (-7.1 to +21.5) |
| registrar | 206 | 35.9% | 394 | 42.9% | -7.0 (-15.1 to +1.2) |
| rumormonger | 341 | 37.5% | 259 | 44.4% | -6.9 (-14.8 to +1.1) |
| surveyor | 263 | 43.0% | 337 | 38.6% | +4.4 (-3.5 to +12.3) |
| lamplighter | 153 | 37.3% | 447 | 41.6% | -4.4 (-13.3 to +4.6) |
| medium | 119 | 37.8% | 481 | 41.2% | -3.3 (-13.1 to +6.4) |
| executor | 48 | 37.5% | 552 | 40.8% | -3.3 (-17.6 to +11.0) |
| confessor | 108 | 38.0% | 492 | 41.1% | -3.1 (-13.2 to +7.0) |
| archivist | 270 | 41.5% | 330 | 39.7% | +1.8 (-6.1 to +9.7) |
| clerk | 372 | 40.9% | 228 | 39.9% | +0.9 (-7.1 to +9.0) |
| magistrate | 34 | 41.2% | 566 | 40.5% | +0.7 (-16.3 to +17.7) |
| veteran | 42 | 40.5% | 558 | 40.5% | -0.0 (-15.4 to +15.4) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer | 166 | 65.7% | 434 | 30.9% | +34.8 (+26.4 to +43.2) **\*** |
| revenant | 148 | 25.7% | 452 | 45.4% | -19.7 (-28.1 to -11.3) **\*** |
| poisoner | 130 | 26.2% | 470 | 44.5% | -18.3 (-27.1 to -9.5) **\*** |
| scion | 156 | 39.7% | 444 | 40.8% | -1.0 (-10.0 to +7.9) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 143 | 32.9% | 457 | 42.9% | -10.0 (-19.0 to -1.1) **\*** |
| marked | 149 | 45.0% | 451 | 39.0% | +5.9 (-3.2 to +15.1) |
| ill_omened | 160 | 42.5% | 440 | 39.8% | +2.7 (-6.2 to +11.6) |
| unrequited | 148 | 41.2% | 452 | 40.3% | +1.0 (-8.2 to +10.1) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 4 night-walkers | 68 | 45.6% | 532 | 39.8% | +5.7 (-6.8 to +18.3) |
| 2 night-walkers | 328 | 39.0% | 272 | 42.3% | -3.3 (-11.2 to +4.6) |
| 3 night-walkers | 204 | 41.2% | 396 | 40.2% | +1.0 (-7.3 to +9.3) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 372 | 2.7 | 18.3% | 22.0% | 94.1% |
| rumormonger | 341 | 2.8 | 17.6% | 25.2% | 95.6% |
| archivist | 270 | 2.4 | 33.3% | 17.4% | 96.3% |
| surveyor | 263 | 2.6 | 20.9% | 18.3% | 93.9% |
| registrar | 206 | 2.1 | 50.5% | 11.2% | 84.0% |
| dowser | 180 | 1.8 | 62.8% | 8.9% | 84.4% |
| nightwatch | 171 | 2.0 | 48.0% | 2.3% | 90.6% |
| lamplighter | 153 | 2.4 | 26.8% | 13.1% | 88.2% |
| gravedigger | 146 | 2.0 | 55.5% | 8.9% | 87.0% |
| medium | 119 | 2.1 | 44.5% | 15.1% | 86.6% |
| augur | 113 | 2.1 | 55.8% | 5.3% | 84.1% |
| seer | 113 | 2.0 | 54.9% | 5.3% | 80.5% |
| warden | 111 | 2.1 | 53.2% | 10.8% | 81.1% |
| confessor | 108 | 2.0 | 48.1% | 13.0% | 80.6% |
| monitor | 51 | 2.1 | 37.3% | 9.8% | 80.4% |
| executor | 48 | 2.1 | 41.7% | 8.3% | 77.1% |
| martyr | 47 | 3.0 | 8.5% | 27.7% | 83.0% |
| veteran | 42 | 3.3 | 2.4% | 19.0% | 97.6% |
| sexton | 41 | 2.6 | 29.3% | 19.5% | 80.5% |
| psychologist | 38 | 2.1 | 50.0% | 7.9% | 84.2% |
| magistrate | 34 | 1.9 | 64.7% | 2.9% | 82.4% |
| chronicler | 33 | 2.6 | 24.2% | 33.3% | 69.7% |

**Evil bluffs claimed**

| Bluff | Times claimed | Contested | Bluffer executed |
|---|---|---|---|
| medium | 92 | 0.0% | 31.5% |
| confessor | 92 | 0.0% | 44.6% |
| gravedigger | 88 | 0.0% | 44.3% |
| lamplighter | 83 | 6.0% | 51.8% |
| archivist | 74 | 2.7% | 51.4% |
| registrar | 74 | 0.0% | 56.8% |
| dowser | 72 | 0.0% | 40.3% |
| surveyor | 71 | 1.4% | 43.7% |
| nightwatch | 67 | 0.0% | 16.4% |
| rumormonger | 65 | 4.6% | 64.6% |
| clerk | 61 | 4.9% | 52.5% |
| magistrate | 51 | 0.0% | 47.1% |
| psychologist | 47 | 0.0% | 44.7% |
| chronicler | 45 | 0.0% | 57.8% |
| augur | 44 | 0.0% | 45.5% |
| seer | 44 | 0.0% | 27.3% |
| monitor | 41 | 0.0% | 58.5% |
| executor | 41 | 0.0% | 34.1% |
| warden | 10 | 0.0% | 80.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

### 7 NPCs, passive, Storyteller off

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| martyr | 47 | 23.4% | 553 | 38.9% | -15.5 (-28.2 to -2.7) **\*** |
| nightwatch | 171 | 48.5% | 429 | 33.3% | +15.2 (+6.5 to +23.9) **\*** |
| executor | 48 | 27.1% | 552 | 38.6% | -11.5 (-24.7 to +1.7) |
| veteran | 42 | 47.6% | 558 | 36.9% | +10.7 (-4.9 to +26.3) |
| magistrate | 34 | 47.1% | 566 | 37.1% | +10.0 (-7.3 to +27.2) |
| rumormonger | 341 | 33.4% | 259 | 43.2% | -9.8 (-17.7 to -2.0) **\*** |
| dowser | 180 | 42.8% | 420 | 35.5% | +7.3 (-1.3 to +15.9) |
| medium | 119 | 32.8% | 481 | 38.9% | -6.1 (-15.6 to +3.4) |
| warden | 111 | 42.3% | 489 | 36.6% | +5.7 (-4.4 to +15.9) |
| confessor | 108 | 33.3% | 492 | 38.6% | -5.3 (-15.2 to +4.6) |
| chronicler | 33 | 33.3% | 567 | 37.9% | -4.6 (-21.2 to +12.0) |
| clerk | 372 | 39.2% | 228 | 35.1% | +4.2 (-3.8 to +12.1) |
| seer | 113 | 34.5% | 487 | 38.4% | -3.9 (-13.7 to +5.9) |
| gravedigger | 146 | 34.9% | 454 | 38.5% | -3.6 (-12.6 to +5.3) |
| archivist | 270 | 39.6% | 330 | 36.1% | +3.6 (-4.2 to +11.4) |
| registrar | 206 | 35.9% | 394 | 38.6% | -2.7 (-10.8 to +5.5) |
| monitor | 51 | 35.3% | 549 | 37.9% | -2.6 (-16.3 to +11.1) |
| lamplighter | 153 | 36.6% | 447 | 38.0% | -1.4 (-10.3 to +7.4) |
| surveyor | 263 | 38.4% | 337 | 37.1% | +1.3 (-6.5 to +9.1) |
| sexton | 41 | 36.6% | 559 | 37.7% | -1.2 (-16.4 to +14.1) |
| psychologist | 38 | 36.8% | 562 | 37.7% | -0.9 (-16.7 to +15.0) |
| augur | 113 | 37.2% | 487 | 37.8% | -0.6 (-10.5 to +9.3) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer | 166 | 59.6% | 434 | 29.3% | +30.4 (+21.8 to +39.0) **\*** |
| revenant | 148 | 23.6% | 452 | 42.3% | -18.6 (-26.8 to -10.4) **\*** |
| poisoner | 130 | 24.6% | 470 | 41.3% | -16.7 (-25.3 to -8.0) **\*** |
| scion | 156 | 38.5% | 444 | 37.4% | +1.1 (-7.8 to +9.9) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| marked | 149 | 33.6% | 451 | 39.0% | -5.5 (-14.3 to +3.4) |
| ill_omened | 160 | 41.2% | 440 | 36.4% | +4.9 (-4.0 to +13.7) |
| unrequited | 148 | 40.5% | 452 | 36.7% | +3.8 (-5.3 to +12.9) |
| delusional | 143 | 35.0% | 457 | 38.5% | -3.5 (-12.5 to +5.5) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 3 night-walkers | 204 | 36.8% | 396 | 38.1% | -1.4 (-9.5 to +6.8) |
| 2 night-walkers | 328 | 38.1% | 272 | 37.1% | +1.0 (-6.8 to +8.8) |
| 4 night-walkers | 68 | 38.2% | 532 | 37.6% | +0.6 (-11.6 to +12.9) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 372 | 2.8 | 19.4% | 18.5% | 94.9% |
| rumormonger | 341 | 2.9 | 16.4% | 22.3% | 96.2% |
| archivist | 270 | 2.4 | 33.0% | 13.0% | 94.1% |
| surveyor | 263 | 2.9 | 18.3% | 19.8% | 95.8% |
| registrar | 206 | 2.0 | 51.5% | 10.2% | 81.1% |
| dowser | 180 | 1.8 | 65.6% | 5.6% | 85.0% |
| nightwatch | 171 | 2.0 | 50.3% | 3.5% | 86.5% |
| lamplighter | 153 | 2.6 | 23.5% | 11.1% | 92.2% |
| gravedigger | 146 | 1.9 | 50.7% | 8.9% | 87.7% |
| medium | 119 | 2.2 | 41.2% | 11.8% | 85.7% |
| seer | 113 | 2.0 | 57.5% | 11.5% | 78.8% |
| augur | 113 | 1.9 | 58.4% | 8.0% | 84.1% |
| warden | 111 | 2.2 | 46.8% | 10.8% | 78.4% |
| confessor | 108 | 1.9 | 54.6% | 12.0% | 83.3% |
| monitor | 51 | 2.0 | 56.9% | 9.8% | 78.4% |
| executor | 48 | 2.4 | 37.5% | 18.8% | 83.3% |
| martyr | 47 | 3.3 | 8.5% | 27.7% | 85.1% |
| veteran | 42 | 3.7 | 7.1% | 23.8% | 85.7% |
| sexton | 41 | 2.6 | 36.6% | 14.6% | 75.6% |
| psychologist | 38 | 2.0 | 47.4% | 10.5% | 81.6% |
| magistrate | 34 | 2.0 | 50.0% | 2.9% | 82.4% |
| chronicler | 33 | 2.6 | 15.2% | 15.2% | 81.8% |

**Evil bluffs claimed**

| Bluff | Times claimed | Contested | Bluffer executed |
|---|---|---|---|
| confessor | 94 | 1.1% | 43.6% |
| gravedigger | 87 | 0.0% | 35.6% |
| medium | 86 | 0.0% | 45.3% |
| archivist | 76 | 3.9% | 42.1% |
| lamplighter | 75 | 0.0% | 46.7% |
| surveyor | 74 | 1.4% | 37.8% |
| registrar | 72 | 0.0% | 47.2% |
| dowser | 71 | 0.0% | 49.3% |
| rumormonger | 67 | 6.0% | 68.7% |
| nightwatch | 66 | 0.0% | 31.8% |
| clerk | 62 | 6.5% | 56.5% |
| magistrate | 50 | 0.0% | 48.0% |
| seer | 46 | 2.2% | 26.1% |
| chronicler | 45 | 0.0% | 44.4% |
| psychologist | 45 | 0.0% | 44.4% |
| augur | 45 | 0.0% | 37.8% |
| executor | 43 | 0.0% | 34.9% |
| monitor | 40 | 0.0% | 37.5% |
| warden | 10 | 0.0% | 50.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

### 10 NPCs, bot insight 1.0

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 248 | 72.2% | 351 | 60.7% | +11.5 (+3.9 to +19.1) **\*** |
| chronicler | 67 | 56.7% | 532 | 66.5% | -9.8 (-22.3 to +2.7) |
| dowser | 211 | 70.6% | 388 | 62.6% | +8.0 (+0.2 to +15.8) **\*** |
| surveyor | 309 | 69.3% | 290 | 61.4% | +7.9 (+0.3 to +15.5) **\*** |
| sexton | 99 | 59.6% | 500 | 66.6% | -7.0 (-17.5 to +3.5) |
| monitor | 84 | 71.4% | 515 | 64.5% | +7.0 (-3.5 to +17.5) |
| executor | 82 | 59.8% | 517 | 66.3% | -6.6 (-18.0 to +4.8) |
| medium | 243 | 61.7% | 356 | 68.0% | -6.2 (-14.0 to +1.6) |
| rumormonger | 355 | 63.1% | 244 | 68.9% | -5.8 (-13.4 to +1.9) |
| registrar | 250 | 62.8% | 349 | 67.3% | -4.5 (-12.3 to +3.2) |
| veteran | 81 | 61.7% | 518 | 66.0% | -4.3 (-15.6 to +7.0) |
| martyr | 112 | 62.5% | 487 | 66.1% | -3.6 (-13.5 to +6.3) |
| psychologist | 99 | 62.6% | 500 | 66.0% | -3.4 (-13.8 to +7.0) |
| lamplighter | 270 | 67.0% | 329 | 64.1% | +2.9 (-4.7 to +10.5) |
| magistrate | 96 | 63.5% | 503 | 65.8% | -2.3 (-12.7 to +8.2) |
| confessor | 217 | 66.8% | 382 | 64.7% | +2.2 (-5.7 to +10.0) |
| gravedigger | 199 | 64.3% | 400 | 66.0% | -1.7 (-9.8 to +6.4) |
| warden | 194 | 66.5% | 405 | 64.9% | +1.6 (-6.5 to +9.7) |
| augur | 147 | 64.6% | 452 | 65.7% | -1.1 (-10.0 to +7.8) |
| seer | 142 | 66.2% | 457 | 65.2% | +1.0 (-7.9 to +9.9) |
| archivist | 313 | 65.2% | 286 | 65.7% | -0.6 (-8.2 to +7.1) |
| clerk | 375 | 65.6% | 224 | 65.2% | +0.4 (-7.5 to +8.3) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer | 309 | 71.5% | 290 | 59.0% | +12.6 (+5.0 to +20.1) **\*** |
| poisoner | 290 | 60.3% | 309 | 70.2% | -9.9 (-17.5 to -2.3) **\*** |
| revenant | 311 | 63.7% | 288 | 67.4% | -3.7 (-11.3 to +3.9) |
| scion | 288 | 66.0% | 311 | 65.0% | +1.0 (-6.6 to +8.6) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 151 | 58.9% | 448 | 67.6% | -8.7 (-17.7 to +0.3) |
| marked | 150 | 71.3% | 449 | 63.5% | +7.9 (-0.6 to +16.4) |
| ill_omened | 164 | 65.9% | 435 | 65.3% | +0.6 (-8.0 to +9.1) |
| unrequited | 134 | 65.7% | 465 | 65.4% | +0.3 (-8.8 to +9.4) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 3 night-walkers | 283 | 64.7% | 316 | 66.1% | -1.5 (-9.1 to +6.2) |
| 4 night-walkers | 234 | 66.2% | 365 | 64.9% | +1.3 (-6.5 to +9.1) |
| 5 night-walkers | 82 | 65.9% | 517 | 65.4% | +0.5 (-10.6 to +11.5) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 375 | 3.4 | 7.7% | 16.8% | 97.6% |
| rumormonger | 355 | 3.2 | 11.5% | 12.1% | 95.2% |
| archivist | 313 | 2.6 | 21.4% | 14.1% | 95.2% |
| surveyor | 309 | 3.0 | 10.0% | 12.0% | 94.5% |
| lamplighter | 270 | 2.8 | 18.9% | 6.7% | 88.5% |
| registrar | 250 | 2.6 | 29.2% | 7.2% | 87.6% |
| nightwatch | 248 | 2.0 | 45.6% | 5.2% | 91.1% |
| medium | 243 | 2.6 | 26.3% | 13.2% | 84.8% |
| confessor | 217 | 2.2 | 43.8% | 12.4% | 90.8% |
| dowser | 211 | 2.0 | 54.5% | 5.2% | 88.2% |
| gravedigger | 199 | 2.5 | 27.6% | 13.1% | 89.9% |
| warden | 194 | 2.6 | 35.1% | 8.2% | 80.9% |
| augur | 147 | 2.2 | 36.1% | 6.8% | 83.7% |
| seer | 142 | 2.2 | 45.1% | 2.8% | 88.7% |
| martyr | 112 | 2.9 | 9.8% | 9.8% | 90.2% |
| sexton | 99 | 3.1 | 20.2% | 16.2% | 69.7% |
| psychologist | 99 | 3.1 | 16.2% | 13.1% | 87.9% |
| magistrate | 96 | 2.5 | 35.4% | 7.3% | 85.4% |
| monitor | 84 | 2.8 | 20.2% | 6.0% | 89.3% |
| executor | 82 | 3.0 | 19.5% | 9.8% | 84.1% |
| veteran | 81 | 3.3 | 8.6% | 16.0% | 88.9% |
| chronicler | 67 | 2.9 | 17.9% | 14.9% | 79.1% |

**Evil bluffs claimed**

| Bluff | Times claimed | Contested | Bluffer executed |
|---|---|---|---|
| gravedigger | 134 | 0.7% | 61.9% |
| surveyor | 131 | 5.3% | 62.6% |
| archivist | 127 | 6.3% | 66.9% |
| rumormonger | 122 | 4.9% | 71.3% |
| confessor | 118 | 0.8% | 69.5% |
| nightwatch | 113 | 0.0% | 63.7% |
| dowser | 110 | 0.0% | 62.7% |
| medium | 104 | 0.0% | 67.3% |
| registrar | 97 | 0.0% | 78.4% |
| clerk | 96 | 1.0% | 74.0% |
| lamplighter | 83 | 1.2% | 75.9% |
| psychologist | 72 | 1.4% | 68.1% |
| monitor | 70 | 0.0% | 62.9% |
| magistrate | 69 | 0.0% | 65.2% |
| chronicler | 68 | 0.0% | 75.0% |
| executor | 67 | 0.0% | 55.2% |
| augur | 58 | 0.0% | 39.7% |
| seer | 57 | 0.0% | 59.6% |
| warden | 19 | 5.3% | 73.7% |
| martyr | 15 | 6.7% | 26.7% |
| sexton | 10 | 0.0% | 70.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer + demon | 309 | 71.5% | 290 | 59.0% | +12.6 (+5.0 to +20.1) |
| demon + nightwatch | 248 | 72.2% | 351 | 60.7% | +11.5 (+3.9 to +19.1) |

### 10 NPCs, bot insight 1.0, Storyteller off

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| dowser | 212 | 74.5% | 388 | 62.6% | +11.9 (+4.3 to +19.5) **\*** |
| medium | 243 | 60.9% | 357 | 70.9% | -10.0 (-17.7 to -2.2) **\*** |
| archivist | 313 | 71.6% | 287 | 61.7% | +9.9 (+2.4 to +17.4) **\*** |
| registrar | 250 | 61.6% | 350 | 70.6% | -9.0 (-16.7 to -1.3) **\*** |
| veteran | 81 | 60.5% | 519 | 67.8% | -7.3 (-18.7 to +4.1) |
| nightwatch | 248 | 70.6% | 352 | 64.2% | +6.4 (-1.2 to +13.9) |
| chronicler | 67 | 61.2% | 533 | 67.5% | -6.3 (-18.7 to +6.0) |
| lamplighter | 271 | 70.1% | 329 | 64.1% | +6.0 (-1.5 to +13.5) |
| monitor | 84 | 70.2% | 516 | 66.3% | +4.0 (-6.6 to +14.6) |
| psychologist | 99 | 63.6% | 501 | 67.5% | -3.8 (-14.2 to +6.5) |
| martyr | 112 | 64.3% | 488 | 67.4% | -3.1 (-12.9 to +6.7) |
| clerk | 376 | 65.7% | 224 | 68.8% | -3.1 (-10.8 to +4.7) |
| rumormonger | 355 | 65.6% | 245 | 68.6% | -2.9 (-10.6 to +4.7) |
| augur | 147 | 64.6% | 453 | 67.5% | -2.9 (-11.8 to +5.9) |
| magistrate | 96 | 68.8% | 504 | 66.5% | +2.3 (-7.9 to +12.4) |
| confessor | 218 | 65.6% | 382 | 67.5% | -1.9 (-9.8 to +5.9) |
| warden | 195 | 67.7% | 405 | 66.4% | +1.3 (-6.7 to +9.3) |
| gravedigger | 199 | 67.3% | 401 | 66.6% | +0.8 (-7.2 to +8.7) |
| executor | 82 | 67.1% | 518 | 66.8% | +0.3 (-10.7 to +11.2) |
| sexton | 100 | 67.0% | 500 | 66.8% | +0.2 (-9.9 to +10.3) |
| surveyor | 310 | 66.8% | 290 | 66.9% | -0.1 (-7.7 to +7.4) |
| seer | 142 | 66.9% | 458 | 66.8% | +0.1 (-8.8 to +8.9) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer | 310 | 74.5% | 290 | 58.6% | +15.9 (+8.4 to +23.4) **\*** |
| revenant | 312 | 62.8% | 288 | 71.2% | -8.4 (-15.9 to -0.9) **\*** |
| poisoner | 290 | 64.5% | 310 | 69.0% | -4.5 (-12.1 to +3.0) |
| scion | 288 | 65.3% | 312 | 68.3% | -3.0 (-10.5 to +4.6) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| marked | 150 | 76.0% | 450 | 63.8% | +12.2 (+4.1 to +20.4) **\*** |
| delusional | 152 | 59.2% | 448 | 69.4% | -10.2 (-19.1 to -1.3) **\*** |
| ill_omened | 164 | 62.8% | 436 | 68.3% | -5.5 (-14.1 to +3.0) |
| unrequited | 134 | 70.1% | 466 | 65.9% | +4.3 (-4.6 to +13.1) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 5 night-walkers | 82 | 67.1% | 518 | 66.8% | +0.3 (-10.7 to +11.2) |
| 3 night-walkers | 283 | 66.8% | 317 | 66.9% | -0.1 (-7.6 to +7.5) |
| 4 night-walkers | 235 | 66.8% | 365 | 66.8% | -0.0 (-7.8 to +7.7) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 376 | 3.4 | 7.4% | 16.8% | 96.3% |
| rumormonger | 355 | 3.2 | 10.1% | 13.8% | 96.1% |
| archivist | 313 | 2.8 | 19.2% | 6.4% | 94.6% |
| surveyor | 310 | 3.4 | 9.0% | 10.6% | 95.8% |
| lamplighter | 271 | 2.8 | 20.3% | 5.2% | 91.1% |
| registrar | 250 | 2.5 | 31.6% | 13.2% | 87.2% |
| nightwatch | 248 | 2.1 | 50.0% | 4.8% | 87.5% |
| medium | 243 | 2.7 | 24.3% | 11.9% | 87.2% |
| confessor | 218 | 2.3 | 36.7% | 6.9% | 89.0% |
| dowser | 212 | 1.9 | 52.8% | 5.7% | 86.8% |
| gravedigger | 199 | 2.2 | 40.2% | 7.0% | 88.9% |
| warden | 195 | 2.4 | 31.3% | 12.8% | 83.6% |
| augur | 147 | 2.2 | 41.5% | 6.8% | 83.0% |
| seer | 142 | 2.4 | 37.3% | 4.2% | 88.0% |
| martyr | 112 | 2.6 | 11.6% | 16.1% | 92.0% |
| sexton | 100 | 2.6 | 22.0% | 15.0% | 66.0% |
| psychologist | 99 | 2.9 | 21.2% | 6.1% | 87.9% |
| magistrate | 96 | 2.6 | 28.1% | 13.5% | 81.2% |
| monitor | 84 | 2.7 | 27.4% | 7.1% | 88.1% |
| executor | 82 | 3.0 | 19.5% | 9.8% | 87.8% |
| veteran | 81 | 3.7 | 1.2% | 13.6% | 85.2% |
| chronicler | 67 | 2.9 | 10.4% | 16.4% | 85.1% |

**Evil bluffs claimed**

| Bluff | Times claimed | Contested | Bluffer executed |
|---|---|---|---|
| gravedigger | 132 | 2.3% | 69.7% |
| archivist | 130 | 5.4% | 67.7% |
| surveyor | 124 | 1.6% | 65.3% |
| rumormonger | 122 | 6.6% | 62.3% |
| confessor | 121 | 0.8% | 75.2% |
| nightwatch | 113 | 0.0% | 64.6% |
| dowser | 113 | 0.0% | 67.3% |
| medium | 101 | 1.0% | 68.3% |
| clerk | 101 | 5.9% | 74.3% |
| registrar | 96 | 0.0% | 78.1% |
| lamplighter | 84 | 1.2% | 69.0% |
| psychologist | 74 | 2.7% | 73.0% |
| executor | 71 | 0.0% | 63.4% |
| monitor | 69 | 0.0% | 66.7% |
| magistrate | 68 | 0.0% | 64.7% |
| chronicler | 68 | 0.0% | 69.1% |
| augur | 56 | 0.0% | 28.6% |
| seer | 53 | 0.0% | 52.8% |
| warden | 19 | 5.3% | 63.2% |
| martyr | 17 | 0.0% | 82.4% |
| sexton | 10 | 0.0% | 80.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer + demon | 310 | 74.5% | 290 | 58.6% | +15.9 (+8.4 to +23.4) |
| demon + dowser | 212 | 74.5% | 388 | 62.6% | +11.9 (+4.3 to +19.5) |

### 10 NPCs, passive

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 248 | 53.6% | 352 | 36.6% | +17.0 (+9.0 to +25.0) **\*** |
| medium | 243 | 35.0% | 357 | 49.6% | -14.6 (-22.5 to -6.7) **\*** |
| dowser | 212 | 52.8% | 388 | 38.7% | +14.2 (+5.9 to +22.5) **\*** |
| chronicler | 67 | 31.3% | 533 | 45.2% | -13.9 (-25.8 to -2.0) **\*** |
| psychologist | 99 | 33.3% | 501 | 45.7% | -12.4 (-22.6 to -2.1) **\*** |
| veteran | 81 | 33.3% | 519 | 45.3% | -11.9 (-23.1 to -0.8) **\*** |
| magistrate | 96 | 49.0% | 504 | 42.7% | +6.3 (-4.6 to +17.2) |
| sexton | 100 | 48.0% | 500 | 42.8% | +5.2 (-5.5 to +15.9) |
| clerk | 376 | 41.8% | 224 | 46.9% | -5.1 (-13.3 to +3.1) |
| lamplighter | 271 | 46.1% | 329 | 41.6% | +4.5 (-3.5 to +12.5) |
| archivist | 313 | 45.7% | 287 | 41.5% | +4.2 (-3.7 to +12.2) |
| confessor | 218 | 45.9% | 382 | 42.4% | +3.5 (-4.8 to +11.7) |
| rumormonger | 355 | 42.3% | 245 | 45.7% | -3.5 (-11.5 to +4.6) |
| martyr | 112 | 41.1% | 488 | 44.3% | -3.2 (-13.3 to +6.9) |
| registrar | 250 | 42.0% | 350 | 44.9% | -2.9 (-10.9 to +5.2) |
| executor | 82 | 41.5% | 518 | 44.0% | -2.6 (-14.0 to +8.9) |
| augur | 147 | 42.2% | 453 | 44.2% | -2.0 (-11.2 to +7.2) |
| seer | 142 | 45.1% | 458 | 43.2% | +1.8 (-7.5 to +11.2) |
| warden | 195 | 42.6% | 405 | 44.2% | -1.6 (-10.1 to +6.8) |
| gravedigger | 199 | 42.7% | 401 | 44.1% | -1.4 (-9.8 to +7.0) |
| surveyor | 310 | 44.2% | 290 | 43.1% | +1.1 (-6.9 to +9.0) |
| monitor | 84 | 44.0% | 516 | 43.6% | +0.4 (-11.0 to +11.9) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer | 310 | 52.3% | 290 | 34.5% | +17.8 (+10.0 to +25.6) **\*** |
| poisoner | 290 | 37.2% | 310 | 49.7% | -12.4 (-20.3 to -4.6) **\*** |
| revenant | 312 | 38.1% | 288 | 49.7% | -11.5 (-19.4 to -3.6) **\*** |
| scion | 288 | 46.9% | 312 | 40.7% | +6.2 (-1.8 to +14.1) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 152 | 34.9% | 448 | 46.7% | -11.8 (-20.7 to -2.9) **\*** |
| marked | 150 | 52.0% | 450 | 40.9% | +11.1 (+1.9 to +20.3) **\*** |
| unrequited | 134 | 46.3% | 466 | 42.9% | +3.4 (-6.2 to +12.9) |
| ill_omened | 164 | 42.1% | 436 | 44.3% | -2.2 (-11.1 to +6.7) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 4 night-walkers | 235 | 42.6% | 365 | 44.4% | -1.8 (-10.0 to +6.3) |
| 3 night-walkers | 283 | 44.5% | 317 | 42.9% | +1.6 (-6.3 to +9.6) |
| 5 night-walkers | 82 | 43.9% | 518 | 43.6% | +0.3 (-11.3 to +11.8) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 376 | 3.9 | 10.1% | 23.4% | 94.9% |
| rumormonger | 355 | 3.7 | 9.3% | 22.3% | 97.2% |
| archivist | 313 | 3.0 | 24.0% | 16.6% | 95.8% |
| surveyor | 310 | 3.7 | 8.1% | 21.3% | 95.8% |
| lamplighter | 271 | 3.0 | 19.9% | 10.3% | 93.0% |
| registrar | 250 | 2.6 | 34.4% | 11.6% | 88.0% |
| nightwatch | 248 | 2.2 | 48.4% | 6.5% | 92.3% |
| medium | 243 | 2.8 | 25.5% | 13.6% | 90.9% |
| confessor | 218 | 2.4 | 36.7% | 16.5% | 92.2% |
| dowser | 212 | 2.0 | 63.2% | 3.8% | 92.0% |
| gravedigger | 199 | 2.5 | 36.7% | 10.6% | 88.9% |
| warden | 195 | 2.7 | 32.3% | 13.3% | 90.3% |
| augur | 147 | 2.5 | 36.1% | 9.5% | 90.5% |
| seer | 142 | 2.3 | 44.4% | 4.9% | 91.5% |
| martyr | 112 | 3.1 | 8.9% | 17.9% | 93.8% |
| sexton | 100 | 3.2 | 17.0% | 24.0% | 76.0% |
| psychologist | 99 | 3.2 | 20.2% | 14.1% | 85.9% |
| magistrate | 96 | 2.5 | 33.3% | 15.6% | 90.6% |
| monitor | 84 | 2.7 | 33.3% | 9.5% | 88.1% |
| executor | 82 | 3.1 | 28.0% | 18.3% | 89.0% |
| veteran | 81 | 4.1 | 4.9% | 34.6% | 95.1% |
| chronicler | 67 | 3.2 | 17.9% | 20.9% | 79.1% |

**Evil bluffs claimed**

| Bluff | Times claimed | Contested | Bluffer executed |
|---|---|---|---|
| gravedigger | 134 | 1.5% | 45.5% |
| archivist | 129 | 6.2% | 48.8% |
| surveyor | 125 | 2.4% | 51.2% |
| confessor | 122 | 0.8% | 47.5% |
| rumormonger | 120 | 3.3% | 58.3% |
| nightwatch | 114 | 0.0% | 43.9% |
| dowser | 112 | 0.0% | 51.8% |
| medium | 102 | 0.0% | 56.9% |
| clerk | 100 | 5.0% | 51.0% |
| registrar | 98 | 1.0% | 54.1% |
| lamplighter | 87 | 3.4% | 56.3% |
| psychologist | 74 | 0.0% | 50.0% |
| monitor | 70 | 0.0% | 50.0% |
| executor | 69 | 0.0% | 47.8% |
| chronicler | 69 | 0.0% | 66.7% |
| magistrate | 66 | 0.0% | 50.0% |
| augur | 61 | 3.3% | 47.5% |
| seer | 55 | 0.0% | 45.5% |
| warden | 21 | 4.8% | 71.4% |
| martyr | 16 | 12.5% | 37.5% |
| sexton | 10 | 0.0% | 50.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer + demon | 310 | 52.3% | 290 | 34.5% | +17.8 (+10.0 to +25.6) |
| demon + nightwatch | 248 | 53.6% | 352 | 36.6% | +17.0 (+9.0 to +25.0) |
| demon + medium | 243 | 35.0% | 357 | 49.6% | -14.6 (-22.5 to -6.7) |
| demon + dowser | 212 | 52.8% | 388 | 38.7% | +14.2 (+5.9 to +22.5) |
| demon + poisoner | 290 | 37.2% | 310 | 49.7% | -12.4 (-20.3 to -4.6) |
| demon + revenant | 312 | 38.1% | 288 | 49.7% | -11.5 (-19.4 to -3.6) |

### 10 NPCs, passive, Storyteller neutral

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| veteran | 81 | 29.6% | 519 | 48.9% | -19.3 (-30.1 to -8.5) **\*** |
| nightwatch | 248 | 57.3% | 352 | 38.6% | +18.6 (+10.6 to +26.6) **\*** |
| dowser | 212 | 57.1% | 388 | 40.5% | +16.6 (+8.4 to +24.9) **\*** |
| psychologist | 99 | 37.4% | 501 | 48.1% | -10.7 (-21.2 to -0.2) **\*** |
| chronicler | 67 | 37.3% | 533 | 47.5% | -10.2 (-22.5 to +2.2) |
| surveyor | 310 | 50.6% | 290 | 41.7% | +8.9 (+1.0 to +16.9) **\*** |
| medium | 243 | 41.6% | 357 | 49.6% | -8.0 (-16.1 to +0.1) |
| rumormonger | 355 | 43.4% | 245 | 50.6% | -7.2 (-15.3 to +0.9) |
| seer | 142 | 41.5% | 458 | 47.8% | -6.3 (-15.6 to +3.0) |
| gravedigger | 199 | 50.3% | 401 | 44.4% | +5.9 (-2.6 to +14.3) |
| lamplighter | 271 | 49.4% | 329 | 43.8% | +5.7 (-2.3 to +13.7) |
| martyr | 112 | 42.0% | 488 | 47.3% | -5.4 (-15.5 to +4.8) |
| registrar | 250 | 43.2% | 350 | 48.6% | -5.4 (-13.4 to +2.7) |
| confessor | 218 | 43.6% | 382 | 47.9% | -4.3 (-12.6 to +3.9) |
| sexton | 100 | 43.0% | 500 | 47.0% | -4.0 (-14.6 to +6.6) |
| archivist | 313 | 48.2% | 287 | 44.3% | +4.0 (-4.0 to +12.0) |
| monitor | 84 | 44.0% | 516 | 46.7% | -2.7 (-14.1 to +8.8) |
| clerk | 376 | 45.5% | 224 | 47.8% | -2.3 (-10.5 to +6.0) |
| magistrate | 96 | 44.8% | 504 | 46.6% | -1.8 (-12.7 to +9.0) |
| executor | 82 | 47.6% | 518 | 46.1% | +1.4 (-10.2 to +13.1) |
| warden | 195 | 46.2% | 405 | 46.4% | -0.3 (-8.8 to +8.3) |
| augur | 147 | 46.3% | 453 | 46.4% | -0.1 (-9.4 to +9.2) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer | 310 | 56.5% | 290 | 35.5% | +20.9 (+13.1 to +28.7) **\*** |
| poisoner | 290 | 40.0% | 310 | 52.3% | -12.3 (-20.2 to -4.3) **\*** |
| revenant | 312 | 41.7% | 288 | 51.4% | -9.7 (-17.7 to -1.8) **\*** |
| scion | 288 | 46.9% | 312 | 45.8% | +1.0 (-6.9 to +9.0) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 152 | 34.2% | 448 | 50.4% | -16.2 (-25.1 to -7.4) **\*** |
| ill_omened | 164 | 50.6% | 436 | 44.7% | +5.9 (-3.1 to +14.8) |
| unrequited | 134 | 50.7% | 466 | 45.1% | +5.7 (-3.9 to +15.3) |
| marked | 150 | 50.0% | 450 | 45.1% | +4.9 (-4.3 to +14.1) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 5 night-walkers | 82 | 50.0% | 518 | 45.8% | +4.2 (-7.4 to +15.9) |
| 3 night-walkers | 283 | 45.6% | 317 | 47.0% | -1.4 (-9.4 to +6.6) |
| 4 night-walkers | 235 | 46.0% | 365 | 46.6% | -0.6 (-8.8 to +7.6) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 376 | 3.8 | 9.0% | 22.6% | 96.0% |
| rumormonger | 355 | 3.7 | 10.7% | 19.4% | 97.2% |
| archivist | 313 | 3.2 | 21.4% | 16.9% | 95.5% |
| surveyor | 310 | 3.7 | 8.7% | 20.0% | 97.7% |
| lamplighter | 271 | 2.9 | 22.9% | 10.0% | 92.3% |
| registrar | 250 | 2.7 | 32.0% | 9.6% | 88.4% |
| nightwatch | 248 | 2.1 | 51.6% | 4.4% | 93.5% |
| medium | 243 | 2.8 | 25.9% | 13.6% | 90.5% |
| confessor | 218 | 2.4 | 44.5% | 11.5% | 88.1% |
| dowser | 212 | 1.9 | 61.3% | 4.7% | 88.2% |
| gravedigger | 199 | 2.6 | 33.7% | 11.1% | 91.5% |
| warden | 195 | 2.8 | 30.3% | 14.9% | 88.2% |
| augur | 147 | 2.5 | 33.3% | 6.8% | 89.1% |
| seer | 142 | 2.2 | 47.2% | 7.7% | 87.3% |
| martyr | 112 | 3.2 | 7.1% | 17.9% | 89.3% |
| sexton | 100 | 3.1 | 21.0% | 20.0% | 72.0% |
| psychologist | 99 | 3.4 | 23.2% | 12.1% | 87.9% |
| magistrate | 96 | 2.6 | 28.1% | 10.4% | 87.5% |
| monitor | 84 | 2.9 | 20.2% | 13.1% | 91.7% |
| executor | 82 | 3.2 | 22.0% | 13.4% | 92.7% |
| veteran | 81 | 4.5 | 4.9% | 33.3% | 96.3% |
| chronicler | 67 | 3.2 | 17.9% | 14.9% | 79.1% |

**Evil bluffs claimed**

| Bluff | Times claimed | Contested | Bluffer executed |
|---|---|---|---|
| gravedigger | 135 | 2.2% | 51.1% |
| archivist | 130 | 6.2% | 49.2% |
| surveyor | 125 | 3.2% | 46.4% |
| confessor | 122 | 0.8% | 54.1% |
| rumormonger | 120 | 3.3% | 56.7% |
| dowser | 113 | 0.0% | 49.6% |
| nightwatch | 111 | 0.0% | 37.8% |
| medium | 103 | 0.0% | 55.3% |
| clerk | 100 | 6.0% | 54.0% |
| registrar | 98 | 1.0% | 58.2% |
| lamplighter | 87 | 3.4% | 66.7% |
| executor | 72 | 0.0% | 48.6% |
| monitor | 71 | 0.0% | 50.7% |
| psychologist | 71 | 0.0% | 54.9% |
| chronicler | 68 | 0.0% | 60.3% |
| magistrate | 65 | 0.0% | 53.8% |
| augur | 60 | 1.7% | 40.0% |
| seer | 53 | 0.0% | 41.5% |
| warden | 21 | 4.8% | 76.2% |
| martyr | 14 | 0.0% | 64.3% |
| sexton | 10 | 0.0% | 40.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer + demon | 310 | 56.5% | 290 | 35.5% | +20.9 (+13.1 to +28.7) |
| demon + nightwatch | 248 | 57.3% | 352 | 38.6% | +18.6 (+10.6 to +26.6) |
| demon + dowser | 212 | 57.1% | 388 | 40.5% | +16.6 (+8.4 to +24.9) |
| demon + poisoner | 290 | 40.0% | 310 | 52.3% | -12.3 (-20.2 to -4.3) |

### 10 NPCs, passive, Storyteller off

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 248 | 59.3% | 352 | 40.1% | +19.2 (+11.2 to +27.2) **\*** |
| dowser | 212 | 59.4% | 388 | 41.8% | +17.7 (+9.4 to +25.9) **\*** |
| martyr | 112 | 36.6% | 488 | 50.6% | -14.0 (-24.0 to -4.0) **\*** |
| veteran | 81 | 37.0% | 519 | 49.7% | -12.7 (-24.0 to -1.3) **\*** |
| psychologist | 99 | 40.4% | 501 | 49.5% | -9.1 (-19.7 to +1.5) |
| chronicler | 67 | 40.3% | 533 | 49.0% | -8.7 (-21.2 to +3.8) |
| sexton | 100 | 44.0% | 500 | 48.8% | -4.8 (-15.5 to +5.9) |
| medium | 243 | 45.3% | 357 | 49.9% | -4.6 (-12.7 to +3.5) |
| archivist | 313 | 50.2% | 287 | 45.6% | +4.5 (-3.5 to +12.5) |
| registrar | 250 | 46.0% | 350 | 49.4% | -3.4 (-11.5 to +4.7) |
| confessor | 218 | 45.9% | 382 | 49.2% | -3.3 (-11.6 to +5.0) |
| lamplighter | 271 | 49.8% | 329 | 46.5% | +3.3 (-4.7 to +11.3) |
| seer | 142 | 45.8% | 458 | 48.7% | -2.9 (-12.3 to +6.5) |
| surveyor | 310 | 49.4% | 290 | 46.6% | +2.8 (-5.2 to +10.8) |
| warden | 195 | 46.2% | 405 | 48.9% | -2.7 (-11.3 to +5.8) |
| clerk | 376 | 47.1% | 224 | 49.6% | -2.5 (-10.7 to +5.8) |
| executor | 82 | 50.0% | 518 | 47.7% | +2.3 (-9.3 to +14.0) |
| monitor | 84 | 46.4% | 516 | 48.3% | -1.8 (-13.3 to +9.7) |
| rumormonger | 355 | 47.3% | 245 | 49.0% | -1.7 (-9.8 to +6.5) |
| magistrate | 96 | 46.9% | 504 | 48.2% | -1.3 (-12.2 to +9.6) |
| augur | 147 | 47.6% | 453 | 48.1% | -0.5 (-9.8 to +8.8) |
| gravedigger | 199 | 48.2% | 401 | 47.9% | +0.4 (-8.1 to +8.9) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer | 310 | 58.1% | 290 | 37.2% | +20.8 (+13.0 to +28.6) **\*** |
| poisoner | 290 | 41.4% | 310 | 54.2% | -12.8 (-20.7 to -4.9) **\*** |
| revenant | 312 | 43.6% | 288 | 52.8% | -9.2 (-17.2 to -1.2) **\*** |
| scion | 288 | 48.6% | 312 | 47.4% | +1.2 (-6.8 to +9.2) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 152 | 38.8% | 448 | 51.1% | -12.3 (-21.3 to -3.3) **\*** |
| unrequited | 134 | 56.7% | 466 | 45.5% | +11.2 (+1.7 to +20.8) **\*** |
| marked | 150 | 50.0% | 450 | 47.3% | +2.7 (-6.6 to +11.9) |
| ill_omened | 164 | 47.6% | 436 | 48.2% | -0.6 (-9.6 to +8.4) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 3 night-walkers | 283 | 45.2% | 317 | 50.5% | -5.2 (-13.2 to +2.8) |
| 5 night-walkers | 82 | 51.2% | 518 | 47.5% | +3.7 (-7.9 to +15.4) |
| 4 night-walkers | 235 | 50.2% | 365 | 46.6% | +3.6 (-4.6 to +11.8) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 376 | 3.8 | 8.5% | 18.1% | 96.5% |
| rumormonger | 355 | 3.5 | 12.1% | 22.8% | 97.5% |
| archivist | 313 | 3.0 | 24.3% | 12.8% | 96.2% |
| surveyor | 310 | 3.7 | 11.0% | 16.5% | 97.4% |
| lamplighter | 271 | 3.0 | 19.9% | 14.0% | 91.9% |
| registrar | 250 | 2.5 | 39.6% | 8.0% | 89.2% |
| nightwatch | 248 | 2.2 | 46.4% | 2.8% | 94.4% |
| medium | 243 | 2.8 | 23.5% | 16.0% | 92.6% |
| confessor | 218 | 2.4 | 39.0% | 11.5% | 89.9% |
| dowser | 212 | 2.0 | 58.0% | 6.6% | 91.0% |
| gravedigger | 199 | 2.5 | 36.7% | 6.0% | 89.9% |
| warden | 195 | 2.7 | 34.9% | 15.9% | 87.7% |
| augur | 147 | 2.7 | 26.5% | 10.2% | 90.5% |
| seer | 142 | 2.2 | 47.2% | 3.5% | 87.3% |
| martyr | 112 | 3.1 | 11.6% | 22.3% | 90.2% |
| sexton | 100 | 3.0 | 23.0% | 30.0% | 77.0% |
| psychologist | 99 | 3.0 | 24.2% | 8.1% | 88.9% |
| magistrate | 96 | 2.6 | 36.5% | 10.4% | 91.7% |
| monitor | 84 | 3.0 | 21.4% | 11.9% | 89.3% |
| executor | 82 | 3.1 | 17.1% | 18.3% | 89.0% |
| veteran | 81 | 4.2 | 3.7% | 30.9% | 91.4% |
| chronicler | 67 | 3.2 | 10.4% | 16.4% | 83.6% |

**Evil bluffs claimed**

| Bluff | Times claimed | Contested | Bluffer executed |
|---|---|---|---|
| gravedigger | 133 | 0.8% | 46.6% |
| surveyor | 129 | 3.9% | 56.6% |
| archivist | 128 | 5.5% | 48.4% |
| confessor | 123 | 1.6% | 59.3% |
| rumormonger | 121 | 5.8% | 57.9% |
| dowser | 113 | 0.0% | 59.3% |
| nightwatch | 111 | 0.0% | 39.6% |
| registrar | 100 | 1.0% | 54.0% |
| medium | 99 | 0.0% | 51.5% |
| clerk | 99 | 5.1% | 55.6% |
| lamplighter | 86 | 1.2% | 60.5% |
| chronicler | 72 | 0.0% | 65.3% |
| psychologist | 72 | 1.4% | 47.2% |
| executor | 71 | 0.0% | 49.3% |
| monitor | 69 | 0.0% | 59.4% |
| magistrate | 67 | 1.5% | 49.3% |
| augur | 57 | 0.0% | 36.8% |
| seer | 56 | 0.0% | 50.0% |
| warden | 17 | 0.0% | 70.6% |
| martyr | 16 | 6.2% | 50.0% |
| sexton | 10 | 0.0% | 70.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer + demon | 310 | 58.1% | 290 | 37.2% | +20.8 (+13.0 to +28.6) |
| demon + nightwatch | 248 | 59.3% | 352 | 40.1% | +19.2 (+11.2 to +27.2) |
| demon + dowser | 212 | 59.4% | 388 | 41.8% | +17.7 (+9.4 to +25.9) |
| demon + poisoner | 290 | 41.4% | 310 | 54.2% | -12.8 (-20.7 to -4.9) |

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|
| 10 | 10 NPCs, bot insight 1.0 | 599 | 194 (32.4%) | 64 (10.7%) | 198 | 143 |
| 10 | 10 NPCs, bot insight 1.0, Storyteller off | 600 | 180 (30.0%) | 67 (11.2%) | 221 | 132 |

## Marked watch

- Games with Marked dealt: 1197; with an evil Marked claim: 282.
- (a) The real holder was never hanged: 262 of 282 games with an evil Marked claim; 1079 of 1197 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 1 | -0.265 | 0 | 1 | 1 |
| Minion | 15 | +0.037 | 1 | 14 | 14 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (4799 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 75148 | 0.56 | 5.23 | +0.52 (11988) | +0.40 (14821) | −0.48 (8283) | 44.7% | 33.9% | 12084 |
| lamplighter | 165 | 0.49 | 2.24 | – | – | −0.30 (52) | – | – | 6 |
| veteran | 4549 | 0.45 | 2.93 | +0.63 (490) | +0.70 (233) | −0.26 (468) | 67.8% | 45.3% | 1684 |
| gravedigger | 46190 | 0.36 | 5.11 | +0.21 (3008) | +0.18 (5119) | −0.23 (3898) | 37.0% | 37.1% | 20469 |
| chronicler | 30373 | 0.33 | 4.57 | +0.35 (2355) | +0.29 (3417) | −0.23 (2560) | 40.8% | 38.7% | 13502 |
| rumormonger | 388087 | 0.32 | 5.71 | +0.19 (73043) | +0.18 (116404) | −0.49 (22095) | 38.6% | 36.6% | 88465 |
| archivist | 340121 | 0.32 | 5.69 | +0.63 (21889) | +0.57 (30711) | −0.22 (64628) | 41.6% | 35.4% | 79107 |
| augur | 5690 | 0.29 | 5.31 | +0.26 (494) | +0.23 (777) | −0.21 (406) | 38.9% | 36.9% | 2495 |
| monitor | 25384 | 0.29 | 5.11 | +0.20 (2981) | +0.15 (5517) | −0.22 (2115) | 35.1% | 32.8% | 6087 |
| martyr | 12474 | 0.28 | 5.11 | +0.15 (2) | – | −0.19 (2126) | 100.0% | 75.0% | 4815 |
| sighting | 12552 | 0.28 | 4.75 | +0.26 (1353) | +0.15 (2335) | −0.24 (1266) | 36.7% | 34.0% | 1391 |
| surveyor | 309198 | 0.28 | 5.30 | +0.31 (39883) | +0.25 (59854) | −0.25 (36398) | 40.0% | 35.6% | 72674 |
| confessor | 79015 | 0.28 | 3.60 | +0.20 (11377) | +0.19 (23981) | −0.50 (6452) | 32.2% | 32.9% | 19707 |
| warden | 101 | 0.27 | 1.45 | +0.11 (29) | +0.11 (44) | – | 39.7% | 35.9% | 9 |
| magistrate | 28173 | 0.26 | 3.32 | +0.26 (2585) | +0.17 (4732) | −0.26 (3225) | 35.3% | 34.0% | 8986 |
| secret_claim | 105757 | 0.24 | 5.99 | +0.17 (2) | – | −0.13 (19304) | 100.0% | 50.0% | 32571 |
| refusal | 43 | 0.16 | 0.18 | – | – | – | – | – | 0 |
| clerk | 260631 | 0.15 | 5.93 | +0.10 (44147) | +0.09 (76230) | −0.27 (15724) | 36.7% | 34.7% | 47550 |
| claim | 71487 | 0.15 | 5.93 | +0.09 (8) | – | −0.09 (7890) | 100.0% | 83.3% | 9684 |
| seer | 26694 | 0.13 | 2.23 | +0.10 (3573) | +0.12 (7284) | −0.11 (3136) | 32.9% | 34.9% | 2972 |
| coverage | 2 | 0.13 | 0.14 | – | – | −0.13 (2) | – | – | 0 |
| nightwatch | 1860 | 0.12 | 2.53 | +0.10 (307) | +0.09 (661) | −0.13 (144) | 31.7% | 33.9% | 28 |
| gift_hint | 23685 | 0.12 | 0.41 | +0.06 (4612) | +0.06 (9998) | – | 31.6% | 30.8% | 5369 |
| registrar | 7403 | 0.11 | 4.32 | +0.13 (149) | +0.13 (276) | −0.78 (36) | 35.1% | 35.6% | 350 |
| executor | 6370 | 0.10 | 2.99 | +0.16 (17) | +0.18 (22) | −0.37 (12) | 43.6% | 43.6% | 229 |
| location | 39537 | 0.10 | 0.69 | +0.10 (9636) | +0.09 (6845) | −0.07 (4985) | 58.5% | 37.7% | 13070 |
| evening | 117914 | 0.10 | 1.27 | +0.10 (33309) | +0.09 (35885) | −0.08 (10786) | 48.1% | 35.5% | 29755 |
| psychologist | 3519 | 0.09 | 4.43 | +0.06 (1) | +0.06 (5) | −0.30 (8) | 16.7% | 41.7% | 12 |
| trace | 67 | 0.09 | 0.24 | +0.10 (11) | +0.07 (13) | −0.05 (7) | 45.8% | 27.2% | 29 |
| sexton | 144 | 0.08 | 0.08 | – | – | – | – | – | 2 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 44991 | 0.56 | 5.23 | +0.51 (6791) | +0.39 (9655) | −0.51 (4552) | 41.3% | 32.1% | 7961 |
| lamplighter | 138 | 0.49 | 2.24 | – | – | −0.31 (43) | – | – | 6 |
| veteran | 2650 | 0.47 | 2.93 | +0.66 (263) | +0.73 (113) | −0.25 (246) | 69.9% | 49.5% | 1173 |
| gravedigger | 33240 | 0.36 | 5.11 | +0.22 (2184) | +0.18 (3817) | −0.24 (2371) | 36.4% | 36.6% | 15464 |
| chronicler | 17787 | 0.34 | 4.57 | +0.37 (1231) | +0.29 (1773) | −0.24 (1350) | 41.0% | 38.9% | 8689 |
| rumormonger | 154183 | 0.33 | 5.57 | +0.20 (24540) | +0.18 (37743) | −0.46 (8293) | 39.4% | 37.7% | 49542 |
| archivist | 134989 | 0.32 | 5.32 | +0.63 (7377) | +0.55 (10016) | −0.22 (22006) | 42.4% | 35.7% | 44571 |
| augur | 3449 | 0.30 | 5.31 | +0.25 (257) | +0.22 (416) | −0.23 (216) | 38.2% | 36.5% | 1680 |
| surveyor | 122926 | 0.29 | 5.11 | +0.32 (13523) | +0.25 (19483) | −0.26 (12737) | 41.0% | 36.6% | 40785 |
| monitor | 19284 | 0.29 | 5.11 | +0.20 (2250) | +0.15 (4327) | −0.22 (1500) | 34.2% | 32.0% | 4765 |
| confessor | 55966 | 0.28 | 3.60 | +0.20 (7616) | +0.19 (17635) | −0.54 (4384) | 30.2% | 31.5% | 14471 |
| martyr | 6219 | 0.28 | 5.04 | +0.15 (2) | – | −0.19 (839) | 100.0% | 75.0% | 2877 |
| sighting | 11479 | 0.27 | 4.75 | +0.26 (1235) | +0.15 (2131) | −0.24 (1129) | 36.7% | 33.9% | 1229 |
| warden | 101 | 0.27 | 1.45 | +0.11 (29) | +0.11 (44) | – | 39.7% | 35.9% | 9 |
| magistrate | 20732 | 0.26 | 3.32 | +0.25 (1830) | +0.18 (3725) | −0.28 (2232) | 32.9% | 32.8% | 6811 |
| secret_claim | 51542 | 0.24 | 5.90 | +0.17 (2) | – | −0.13 (7953) | 100.0% | 50.0% | 19940 |
| clerk | 94371 | 0.17 | 5.71 | +0.11 (13510) | +0.10 (22959) | −0.29 (5167) | 37.0% | 35.1% | 24043 |
| refusal | 43 | 0.16 | 0.18 | – | – | – | – | – | 0 |
| claim | 34625 | 0.15 | 5.71 | +0.09 (8) | – | −0.09 (4035) | 100.0% | 83.3% | 7015 |
| seer | 18424 | 0.13 | 2.23 | +0.11 (2221) | +0.13 (5022) | −0.11 (2327) | 30.7% | 33.7% | 2006 |
| coverage | 2 | 0.13 | 0.14 | – | – | −0.13 (2) | – | – | 0 |
| nightwatch | 1767 | 0.12 | 2.53 | +0.10 (279) | +0.08 (627) | −0.13 (140) | 30.8% | 33.5% | 24 |
| executor | 3151 | 0.12 | 2.99 | +0.16 (13) | +0.20 (17) | −0.37 (10) | 43.3% | 44.2% | 173 |
| registrar | 4619 | 0.12 | 4.32 | +0.14 (96) | +0.15 (211) | −0.87 (32) | 31.3% | 34.4% | 248 |
| gift_hint | 10125 | 0.12 | 0.41 | +0.07 (1631) | +0.06 (3872) | – | 29.6% | 29.3% | 3175 |
| location | 21722 | 0.10 | 0.69 | +0.10 (4289) | +0.09 (3521) | −0.08 (2607) | 54.9% | 38.5% | 8740 |
| evening | 59770 | 0.10 | 1.27 | +0.11 (11811) | +0.09 (17633) | −0.09 (5858) | 40.1% | 36.1% | 20535 |
| psychologist | 2253 | 0.09 | 4.13 | +0.06 (1) | +0.06 (5) | −0.29 (4) | 16.7% | 41.7% | 10 |
| trace | 65 | 0.09 | 0.24 | +0.11 (9) | +0.07 (13) | −0.05 (7) | 40.9% | 26.6% | 29 |
| sexton | 93 | 0.08 | 0.08 | – | – | – | – | – | 2 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 43.6% / 40.6% (49129) | – | 23.6% / 26.6% (13154) | – | 30.7% of 17982 | 31.5% of 8785 | 8834 (−0.80) / 2453 (+0.49) | 2543 (−0.35) / 1761 (+1.57) |
| archivist | 59.4% / 40.0% (12182) | 3.2% / 40.2% (567) | 2.6% / 24.1% (4644) | – | 32.4% of 43033 | 34.2% of 19136 | 4578 (−0.15) / 674 (+0.32) | 1297 (−0.11) / 1328 (+0.61) |
| surveyor | 49.8% / 40.8% (22684) | 32.2% / 42.6% (1021) | 20.4% / 25.7% (9301) | – | 31.0% of 28341 | 31.0% of 11144 | 5766 (−0.07) / 167 (+0.33) | 2611 (−0.07) / 237 (+0.57) |
| clerk | 44.1% / 38.4% (26107) | 39.9% / 38.8% (1352) | 16.2% / 25.2% (9010) | – | 23.7% of 12260 | 46.3% of 4287 | 11093 (−0.08) / 1124 (+0.34) | 3259 (−0.08) / 699 (+0.62) |
| evening | 38.9% / 35.7% (27211) | 44.8% / 38.7% (1092) | 0.0% / 19.3% (18) | 65.4% / 41.5% (1123) | 60.5% of 8551 | 100.0% of 17 | 6 (−0.11) / 20 (+0.08) | 14 (−0.10) / 192 (+0.11) |
| confessor | 44.8% / 37.6% (11565) | 34.4% / 41.5% (666) | 16.9% / 25.5% (13020) | – | 26.7% of 7359 | 62.7% of 3235 | 1664 (−0.21) / 850 (+0.30) | 1752 (−0.20) / 356 (+0.35) |
| secret_claim | – | – | 100.0% / 50.0% (2) | – | 44.3% of 5355 | 28.2% of 19775 | 0 / 1721 (+0.63) | 0 / 4749 (+1.04) |
| dowser | 49.6% / 35.4% (10988) | 38.1% / 40.5% (378) | 23.6% / 24.4% (5080) | – | 22.9% of 14019 | 25.8% of 4022 | 1055 (−0.20) / 211 (+0.60) | 477 (−0.08) / 51 (+0.81) |
| claim | 100.0% / 100.0% (3) | – | 100.0% / 73.3% (5) | – | 51.9% of 5739 | 28.7% of 3650 | 345 (−0.08) / 11345 (+0.17) | 315 (−0.08) / 6177 (+0.27) |
| gravedigger | 53.1% / 53.0% (2597) | 31.7% / 31.9% (180) | 23.2% / 23.6% (3224) | – | 29.0% of 4946 | 26.7% of 3208 | 1403 (−0.12) / 115 (+1.86) | 1443 (−0.11) / 360 (+1.43) |
| location | 50.8% / 38.2% (6102) | 52.5% / 38.5% (259) | – | 72.7% / 39.8% (1449) | 50.9% of 3965 | – | 0 / 0 | 0 / 129 (+0.08) |
| magistrate | 44.2% / 40.0% (2673) | 39.3% / 48.2% (117) | 21.8% / 25.3% (2765) | – | 32.2% of 4554 | 33.6% of 2208 | 662 (−0.13) / 58 (+0.24) | 683 (−0.09) / 147 (+0.43) |
| monitor | 42.1% / 38.0% (3728) | 29.8% / 29.7% (94) | 23.7% / 24.1% (2755) | – | 29.6% of 2642 | 24.2% of 2775 | 631 (−1.12) / 448 (+0.28) | 760 (−0.52) / 499 (+0.88) |
| seer | 36.4% / 35.7% (5860) | 21.9% / 35.2% (187) | 4.1% / 23.7% (1196) | – | 32.1% of 6170 | 25.7% of 1023 | 1006 (−0.20) / 291 (+0.31) | 232 (−0.25) / 194 (+0.14) |
| chronicler | 50.6% / 46.7% (1791) | – | 26.8% / 27.4% (1213) | – | 37.4% of 1842 | 28.7% of 2302 | 714 (−0.51) / 106 (+0.28) | 587 (−0.40) / 543 (+1.08) |
| sighting | 39.5% / 35.4% (2832) | 39.3% / 35.4% (112) | 16.3% / 23.5% (406) | 37.5% / 34.3% (16) | 24.3% of 3141 | 21.9% of 1466 | 131 (−0.80) / 1162 (+0.18) | 79 (−0.62) / 683 (+0.66) |
| gift_hint | 39.1% / 39.2% (1641) | 50.0% / 50.0% (24) | 25.5% / 25.0% (3838) | – | – | – | 549 (−0.40) / 0 | 874 (−0.41) / 0 |
| martyr | 100.0% / 75.0% (2) | – | – | – | 29.1% of 2201 | 38.3% of 415 | 68 (−0.08) / 489 (+0.71) | 1 (−0.09) / 97 (+0.62) |
| registrar | 39.6% / 38.2% (154) | 66.7% / 47.2% (12) | 19.1% / 29.2% (141) | – | 4.2% of 24 | 39.7% of 78 | 2413 (−0.08) / 1 (+0.13) | 1465 (−0.08) / 7 (+1.05) |
| augur | 45.6% / 43.1% (362) | 34.3% / 35.1% (35) | 29.0% / 28.0% (276) | – | 37.3% of 397 | 23.8% of 202 | 133 (−0.44) / 74 (+0.39) | 145 (−0.66) / 69 (+0.41) |
| executor | 73.3% / 71.7% (15) | – | 13.3% / 16.7% (15) | – | 27.8% of 36 | 0.0% of 5 | 1600 (−0.08) / 1 (+0.17) | 1161 (−0.08) / 2 (+0.45) |
| veteran | 69.8% / 49.3% (374) | – | 100.0% / 75.0% (2) | – | 28.1% of 869 | 40.0% of 5 | 221 (−0.78) / 3 (+0.10) | 2 (−0.90) / 1 (+0.10) |
| psychologist | 100.0% / 100.0% (1) | – | 0.0% / 30.0% (5) | – | – | 33.3% of 12 | 847 (−0.08) / 0 | 1374 (−0.08) / 2 (+4.13) |
| nightwatch | 37.4% / 36.7% (690) | 34.9% / 34.2% (43) | 3.5% / 20.4% (173) | – | 26.5% of 422 | 10.7% of 28 | 222 (−0.14) / 8 (+0.64) | 63 (−0.09) / 1 (+1.56) |
| lamplighter | – | – | – | – | 39.8% of 98 | – | 0 / 19 (+1.50) | 0 / 3 (+0.05) |
| warden | 39.7% / 35.9% (73) | – | – | – | 0.0% of 8 | – | 11 (−0.51) / 0 | – |
| sexton | – | – | – | – | – | – | 86 (−0.08) / 0 | 5 (−0.08) / 0 |
| trace | – | – | – | 40.9% / 26.6% (22) | – | – | – | – |
| refusal | – | – | – | – | – | – | 0 / 21 (+0.15) | 0 / 22 (+0.16) |
| context | 100.0% / 39.6% (4) | – | 100.0% / 50.0% (1) | 100.0% / 52.1% (7) | – | – | 0 / 0 | 0 / 0 |
| alibi | 100.0% / 33.3% (1) | – | – | – | – | – | 0 / 0 | – |
| coverage | – | – | – | – | – | – | – | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| core:alibi+archivist+confessorx3+dowserx4+nightwatchx4+registrarx4+sightingx3+warden | 12 | 5.28 | 7.91 | – | – | – | – | – | 0 |
| core:alibi+confessorx4+dowserx4+nightwatchx4+registrarx5+sightingx4+warden | 12 | 5.23 | 8.70 | – | – | – | – | – | 0 |
| core:alibix3+archivist+dowserx2+rumormonger+seerx3+sightingx2 | 12 | 4.43 | 7.23 | – | – | – | – | – | 2 |
| core:alibix3+archivist+dowserx3+magistratex2+nightwatch+registrarx4+rumormonger+sightingx4+surveyor | 18 | 4.25 | 7.48 | – | – | – | – | – | 4 |
| core:alibi+confessorx4+dowserx4+nightwatchx4+registrarx5+sightingx3+surveyor | 12 | 3.79 | 5.05 | – | – | – | – | – | 0 |
| core:alibi+archivist+confessorx2+dowserx3+nightwatchx3+registrarx3+sightingx3+wardenx2 | 12 | 3.54 | 5.16 | – | – | – | – | – | 0 |
| core:alibix4+dowserx3+magistratex3+nightwatch+registrarx5+rumormonger+sightingx6+surveyor+trace | 18 | 3.47 | 5.77 | – | – | – | – | – | 4 |
| core:archivist+confessorx2+dowserx3+nightwatchx3+registrarx3+sightingx3+warden | 12 | 3.43 | 5.52 | – | – | – | – | – | 0 |
| core:alibi+confessorx2+coverage+lamplighterx2+monitorx2+nightwatchx3+rumormonger+sightingx4+surveyor | 16 | 3.39 | 5.81 | +3.31 (2) | – | – | 100.0% | 33.3% | 0 |
| core:augur+claim+clerk+dowserx2+locationx2+psychologist+surveyor | 10 | 3.23 | 4.13 | – | – | – | – | – | 0 |
| core:alibix3+archivist+confessor+nightwatchx2+rumormonger+seerx2+sightingx4+surveyor | 11 | 3.15 | 5.01 | – | – | – | – | – | 0 |
| core:alibix7+augurx4+clerk+confessorx2+lamplighterx4+locationx8+magistratex3+nightwatchx2+rumormonger+sightingx11+surveyor | 27 | 3.05 | 5.35 | – | – | – | – | – | 0 |
| core:alibix2+archivist+confessor+nightwatchx2+rumormonger+seerx2+sexton+sightingx5+surveyor | 12 | 3.01 | 5.31 | – | – | – | – | – | 0 |
| item:alibix4+lamplighterx4+nightwatchx4+sightingx2 | 18 | 2.92 | 4.60 | – | – | – | – | – | 4 |
| core:alibix5+archivist+confessor+dowserx5+gravediggerx2+lamplighterx5+locationx2+nightwatchx3+refusal+rumormonger+sightingx8+surveyor+tracex2+warden | 16 | 2.82 | 6.76 | – | – | – | – | – | 2 |
| core:alibix2+confessor+dowserx3+monitorx2+rumormonger+sightingx3 | 12 | 2.77 | 4.30 | – | – | – | – | – | 2 |
| core:archivist+confessor+psychologist+rumormonger+sightingx4 | 12 | 2.76 | 5.22 | – | – | – | – | – | 3 |
| core:alibix3+claimx2+clerkx2+confessorx2+gravediggerx2+lamplighterx3+nightwatchx3+rumormonger+secret_claimx3+sightingx9+surveyor+trace | 18 | 2.75 | 7.88 | – | – | – | – | – | 2 |
| core:dowserx2+nightwatchx2+rumormonger+sighting | 12 | 2.74 | 4.55 | +2.18 (2) | +3.61 (2) | – | 50.0% | 33.3% | 2 |
| core:archivist+confessor+dowserx2+psychologist+registrarx3+rumormonger+seer+surveyor | 18 | 2.69 | 5.97 | +2.33 (1) | – | – | 100.0% | 50.0% | 1 |
| core:alibix6+archivist+confessor+dowserx6+lamplighterx5+nightwatchx3+refusal+rumormonger+sightingx9+surveyor+tracex2 | 18 | 2.68 | 4.99 | – | – | – | – | – | 4 |
| core:archivist+chronicler+confessorx3+gravedigger+monitor+registrarx4+rumormonger+sightingx3+surveyor | 18 | 2.67 | 4.38 | – | – | – | – | – | 2 |
| core:alibix2+augurx2+confessor+dowserx2+lamplighterx4+locationx4+nightwatchx4+psychologist+registrarx3+rumormonger+sightingx3+surveyor | 27 | 2.64 | 4.71 | – | +2.23 (3) | – | 0.0% | 0.0% | 0 |
| core:alibi+clerk+dowser+lamplighterx2+nightwatchx2+rumormonger+sightingx5+surveyor | 18 | 2.53 | 5.16 | – | – | – | – | – | 3 |
| core:alibi+archivist+confessor+dowserx3+gravedigger+nightwatchx3+registrarx3+rumormonger+secret_claim+sightingx6 | 18 | 2.53 | 7.29 | – | – | – | – | – | 2 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:nightwatchx2+registrarx3 | 11 | 0.72 | 1.32 | +0.15 (1) | – | – | 100.0% | 100.0% | 1 |
| npc:nightwatchx2+psychologistx2+trace | 19 | 0.67 | 2.17 | – | +1.91 (2) | −0.81 (3) | 0.0% | 41.7% | 7 |
| npc:archivist+claim+registrar+sighting+surveyor | 12 | 0.67 | 1.72 | +0.13 (3) | – | – | 100.0% | 100.0% | 0 |
| npc:chronicler+dowserx3+seerx2 | 11 | 0.64 | 1.11 | – | – | – | – | – | 3 |
| npc:confessorx2+evening+refusal+seer+tracex2 | 10 | 0.57 | 1.59 | +0.67 (2) | +0.32 (2) | – | 50.0% | 40.0% | 2 |
| npc:clerk+confessorx3+location+nightwatchx3+refusal+sighting | 15 | 0.57 | 2.74 | – | – | −0.46 (2) | – | – | 7 |
| npc:alibix2+archivist+claim+confessor+lamplighter+nightwatch+psychologist+registrarx2+seerx2+sightingx2 | 26 | 0.56 | 4.42 | +0.07 (2) | – | −0.66 (2) | 100.0% | 100.0% | 0 |
| npc:archivist+confessorx2+registrarx2 | 11 | 0.53 | 2.91 | +0.80 (1) | +0.05 (1) | −0.12 (1) | 50.0% | 66.7% | 3 |
| npc:archivist+confessor+nightwatch+rumormonger | 19 | 0.51 | 2.32 | – | – | – | – | – | 1 |
| npc:chronicler+registrar+seerx4+surveyor | 23 | 0.47 | 1.54 | – | +0.18 (1) | −0.20 (2) | 0.0% | 50.0% | 9 |
| npc:archivistx2+clerk+gravedigger+location+nightwatchx2+psychologistx3+seer+trace | 13 | 0.47 | 1.15 | – | – | – | – | – | 4 |
| npc:archivist+confessorx2+executor+lamplighterx3+rumormonger+seerx3+surveyor | 14 | 0.46 | 2.39 | +1.92 (2) | – | −0.08 (1) | 100.0% | 50.0% | 1 |
| npc:claim+confessor+dowser+location+nightwatchx3+registrar+seerx3+sighting | 19 | 0.46 | 1.23 | – | – | – | – | – | 6 |
| npc:archivist+chronicler+clerk+dowserx3+locationx2+magistrate+nightwatchx2+rumormonger | 53 | 0.44 | 1.89 | – | +0.11 (1) | – | 0.0% | 0.0% | 8 |
| npc:confessor+dowserx3+gravedigger+seer | 17 | 0.44 | 1.22 | – | – | – | – | – | 4 |
| player:archivist+contextx10+eveningx2+locationx7+trace | 10 | 0.44 | 1.47 | – | – | – | – | – | 5 |
| npc:dowser+magistratex2+nightwatch+registrar | 11 | 0.44 | 2.01 | – | – | – | – | – | 3 |
| player:archivist+contextx2+sightingx2+trace | 20 | 0.44 | 0.92 | +0.14 (6) | +0.06 (1) | – | 85.7% | 34.8% | 13 |
| npc:claim+confessor+nightwatch+surveyor | 24 | 0.44 | 1.70 | +0.08 (3) | – | – | 100.0% | 44.4% | 4 |
| npc:archivist+clerk+confessorx3+locationx2+nightwatch+sightingx2 | 17 | 0.43 | 1.25 | – | +0.33 (1) | – | 0.0% | 0.0% | 7 |
| npc:dowserx2+gravedigger+nightwatch | 12 | 0.43 | 1.76 | +1.29 (2) | +0.30 (2) | – | 50.0% | 37.5% | 3 |
| npc:nightwatchx3+psychologist+surveyor | 15 | 0.43 | 1.01 | +0.32 (3) | – | – | 100.0% | 66.7% | 9 |
| npc:clerk+dowserx2+gravedigger | 14 | 0.43 | 2.10 | +0.13 (2) | – | −0.20 (1) | 100.0% | 83.3% | 5 |
| player:contextx6+dowser+eveningx2+locationx7 | 26 | 0.42 | 1.20 | +0.45 (3) | – | – | 100.0% | 44.4% | 13 |
| npc:augur+chronicler+clerk+dowser+sighting | 25 | 0.42 | 1.87 | +0.36 (2) | +0.10 (2) | – | 50.0% | 31.2% | 6 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 1 — seeds 100503 (timeout)
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 7 NPCs, passive | 10.4 | 19.5 | 105.3 |
| 7 NPCs, passive, Storyteller neutral | 8.7 | 17.1 | 108.8 |
| 7 NPCs, passive, Storyteller off | 10.9 | 20.2 | 66.3 |
| 10 NPCs, bot insight 1.0 | 315.7 | 639.6 | 1588.0 |
| 10 NPCs, bot insight 1.0, Storyteller off | 370.7 | 759.1 | 1472.4 |
| 10 NPCs, passive | 123.2 | 273.9 | 1089.9 |
| 10 NPCs, passive, Storyteller neutral | 105.4 | 269.4 | 1030.1 |
| 10 NPCs, passive, Storyteller off | 86.4 | 231.2 | 870.1 |

Slowest seeds: 100423 (10 NPCs bot, 1588 s), 100416 (10 NPCs bot_st_off, 1472 s), 100113 (10 NPCs bot_st_off, 1457 s), 100567 (10 NPCs bot_st_off, 1447 s), 100571 (10 NPCs bot_st_off, 1428 s), 100537 (10 NPCs bot, 1392 s), 100457 (10 NPCs bot, 1387 s), 100283 (10 NPCs bot, 1384 s), 100042 (10 NPCs bot_st_off, 1353 s), 100529 (10 NPCs bot, 1315 s), 100197 (10 NPCs bot_st_off, 1281 s), 100385 (10 NPCs bot_st_off, 1237 s), 100496 (10 NPCs bot, 1225 s), 100346 (10 NPCs bot_st_off, 1208 s), 100587 (10 NPCs bot_st_off, 1205 s), 100211 (10 NPCs bot_st_off, 1202 s), 100347 (10 NPCs bot_st_off, 1197 s), 100487 (10 NPCs bot_st_off, 1196 s), 100008 (10 NPCs bot_st_off, 1175 s), 100397 (10 NPCs bot, 1134 s)

