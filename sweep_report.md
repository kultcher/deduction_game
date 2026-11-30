# Balance sweep report

Records: 2747 games, 300 failed, 0 stuck (left out of the rates). Commit(s): `98a4ddd857`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 1777 | 67.2% (65.0%–69.3%) | 4.11 | 0.78 | 1.91 | 2.43 | 8.4% | 0.32 |
| 10 NPCs, passive | 970 | 41.6% (38.6%–44.8%) | 4.55 | 1.17 | 1.44 | 2.65 | 3.6% | 0.36 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 9.14 | 11.5% | 26.1% | 3.85 | 11.7% | 10.9% | 9.8% |
| 10 NPCs, passive | 10.39 | 10.0% | 35.1% | 4.87 | 23.2% | 22.5% | 20.1% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=1777)

- The Demon's host was executed.: 1194 (67.2%)
- Only two townsfolk remain and the Demon still walks among them.: 439 (24.7%)
- No good soul remains.: 144 (8.1%)
- Demon evidence on the board: 99.3% of games; good win rate 67.0% of 1764
- Demon evidence reachable: 78.1% of games; good win rate 66.3% of 1387
- Neither: 0.5% of games; good win rate 100.0% of 9
- Deal fallback (guarantees or night-walker band not met): 0 games

**10 NPCs, passive** (n=970)

- The Demon's host was executed.: 404 (41.6%)
- Only two townsfolk remain and the Demon still walks among them.: 308 (31.8%)
- No good soul remains.: 257 (26.5%)
- Time ran out: the Demon survived 8 days.: 1 (0.1%)
- Demon evidence on the board: 76.4% of games; good win rate 46.6% of 741
- Demon evidence reachable: 100.0% of games; good win rate 41.6% of 970
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, bot insight 1.0

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| confessor | 599 | 57.4% | 1178 | 72.2% | -14.7 (-19.4 to -10.0) **\*** |
| nightwatch | 700 | 74.3% | 1077 | 62.6% | +11.7 (+7.4 to +16.0) **\*** |
| martyr | 292 | 58.2% | 1485 | 69.0% | -10.7 (-16.9 to -4.6) **\*** |
| dowser | 621 | 72.5% | 1156 | 64.4% | +8.1 (+3.6 to +12.6) **\*** |
| monitor | 280 | 73.6% | 1497 | 66.0% | +7.6 (+1.9 to +13.3) **\*** |
| lamplighter | 708 | 71.3% | 1069 | 64.5% | +6.9 (+2.5 to +11.3) **\*** |
| chronicler | 248 | 61.7% | 1529 | 68.1% | -6.4 (-12.9 to +0.1) |
| psychologist | 267 | 62.9% | 1510 | 67.9% | -5.0 (-11.3 to +1.2) |
| gravedigger | 678 | 64.5% | 1099 | 68.9% | -4.4 (-9.0 to +0.1) |
| augur | 402 | 69.9% | 1375 | 66.4% | +3.5 (-1.6 to +8.6) |
| rumormonger | 1032 | 65.8% | 745 | 69.1% | -3.3 (-7.7 to +1.1) |
| executor | 306 | 64.7% | 1471 | 67.7% | -3.0 (-8.9 to +2.9) |
| warden | 681 | 65.3% | 1096 | 68.3% | -3.0 (-7.5 to +1.5) |
| veteran | 296 | 69.6% | 1481 | 66.7% | +2.9 (-2.9 to +8.6) |
| magistrate | 250 | 64.8% | 1527 | 67.6% | -2.8 (-9.2 to +3.6) |
| sexton | 281 | 69.0% | 1496 | 66.8% | +2.2 (-3.7 to +8.1) |
| seer | 409 | 65.5% | 1368 | 67.7% | -2.2 (-7.4 to +3.1) |
| surveyor | 1034 | 68.1% | 743 | 65.9% | +2.1 (-2.3 to +6.6) |
| registrar | 636 | 68.2% | 1141 | 66.6% | +1.6 (-2.9 to +6.2) |
| clerk | 1066 | 67.7% | 711 | 66.4% | +1.3 (-3.1 to +5.8) |
| archivist | 987 | 67.3% | 790 | 67.1% | +0.2 (-4.2 to +4.6) |
| medium | 666 | 67.3% | 1111 | 67.1% | +0.1 (-4.4 to +4.6) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer | 798 | 78.8% | 979 | 57.7% | +21.1 (+16.9 to +25.3) **\*** |
| scion | 808 | 61.5% | 969 | 71.9% | -10.4 (-14.8 to -6.0) **\*** |
| poisoner | 1116 | 64.3% | 661 | 72.0% | -7.7 (-12.1 to -3.2) **\*** |
| revenant | 832 | 65.4% | 945 | 68.8% | -3.4 (-7.8 to +1.0) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 456 | 66.0% | 1321 | 67.6% | -1.6 (-6.6 to +3.4) |
| unrequited | 462 | 68.0% | 1315 | 66.9% | +1.0 (-3.9 to +6.0) |
| ill_omened | 424 | 67.7% | 1353 | 67.0% | +0.7 (-4.5 to +5.8) |
| marked | 435 | 67.1% | 1342 | 67.2% | -0.1 (-5.2 to +5.0) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 3 night-walkers | 1009 | 69.0% | 768 | 64.8% | +4.1 (-0.3 to +8.6) |
| 5 night-walkers | 148 | 63.5% | 1629 | 67.5% | -4.0 (-12.1 to +4.1) |
| 4 night-walkers | 620 | 65.2% | 1157 | 68.3% | -3.1 (-7.7 to +1.5) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 1066 | 3.6 | 8.3% | 8.3% | 96.3% |
| surveyor | 1034 | 3.3 | 9.4% | 11.0% | 96.1% |
| rumormonger | 1032 | 3.4 | 9.3% | 11.6% | 96.2% |
| archivist | 987 | 2.7 | 19.5% | 12.8% | 94.3% |
| lamplighter | 708 | 2.6 | 21.5% | 9.6% | 88.8% |
| nightwatch | 700 | 2.0 | 48.1% | 7.0% | 89.3% |
| warden | 681 | 2.4 | 37.3% | 14.4% | 83.7% |
| gravedigger | 678 | 2.3 | 38.5% | 9.4% | 88.1% |
| medium | 666 | 2.6 | 26.4% | 11.9% | 86.9% |
| registrar | 636 | 2.5 | 31.8% | 3.8% | 87.7% |
| dowser | 621 | 2.0 | 53.5% | 5.3% | 90.5% |
| confessor | 599 | 2.0 | 33.9% | 44.9% | 85.8% |
| seer | 409 | 2.3 | 36.7% | 5.4% | 86.8% |
| augur | 402 | 2.2 | 38.1% | 4.5% | 82.6% |
| executor | 306 | 2.8 | 21.2% | 4.9% | 82.7% |
| veteran | 296 | 3.7 | 3.0% | 12.5% | 90.2% |
| martyr | 292 | 3.4 | 6.8% | 12.0% | 86.0% |
| sexton | 281 | 2.8 | 18.5% | 16.0% | 75.8% |
| monitor | 280 | 2.6 | 21.4% | 6.4% | 83.2% |
| psychologist | 267 | 2.8 | 19.5% | 7.5% | 83.9% |
| magistrate | 250 | 2.4 | 31.2% | 6.4% | 86.4% |
| chronicler | 248 | 3.1 | 14.9% | 10.5% | 77.0% |

**Evil bluffs claimed**

| Bluff | Times claimed | Contested | Bluffer executed |
|---|---|---|---|
| rumormonger | 360 | 4.4% | 68.6% |
| archivist | 358 | 4.2% | 66.2% |
| dowser | 357 | 0.8% | 61.6% |
| registrar | 354 | 1.1% | 52.3% |
| confessor | 340 | 0.9% | 87.4% |
| gravedigger | 338 | 2.7% | 67.5% |
| clerk | 330 | 4.5% | 62.7% |
| surveyor | 319 | 4.1% | 58.6% |
| medium | 304 | 1.3% | 67.4% |
| nightwatch | 289 | 1.7% | 69.9% |
| lamplighter | 279 | 0.7% | 75.3% |
| monitor | 207 | 0.5% | 60.9% |
| magistrate | 205 | 0.0% | 64.9% |
| chronicler | 198 | 0.0% | 69.2% |
| augur | 195 | 0.5% | 33.3% |
| seer | 190 | 0.5% | 62.6% |
| psychologist | 178 | 0.0% | 51.1% |
| executor | 176 | 0.0% | 49.4% |
| veteran | 48 | 0.0% | 54.2% |
| sexton | 48 | 4.2% | 54.2% |
| warden | 48 | 0.0% | 83.3% |
| martyr | 42 | 0.0% | 59.5% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer + demon | 798 | 78.8% | 979 | 57.7% | +21.1 (+16.9 to +25.3) |
| breathstealer + nightwatch | 346 | 84.1% | 1431 | 63.1% | +21.0 (+16.4 to +25.6) |
| breathstealer + dowser | 267 | 84.6% | 1510 | 64.1% | +20.5 (+15.6 to +25.5) |
| confessor + scion | 280 | 51.8% | 1497 | 70.1% | -18.3 (-24.6 to -12.0) |
| poisoner + scion | 350 | 53.1% | 1427 | 70.6% | -17.5 (-23.2 to -11.8) |
| breathstealer + lamplighter | 333 | 81.4% | 1444 | 63.9% | +17.5 (+12.6 to +22.3) |
| confessor + rumormonger | 335 | 53.1% | 1442 | 70.5% | -17.3 (-23.2 to -11.5) |
| breathstealer + clerk | 484 | 79.8% | 1293 | 62.5% | +17.3 (+12.8 to +21.7) |
| breathstealer + registrar | 262 | 81.7% | 1515 | 64.7% | +17.0 (+11.7 to +22.3) |
| confessor + revenant | 294 | 53.1% | 1483 | 70.0% | -16.9 (-23.1 to -10.8) |
| confessor + poisoner | 351 | 53.8% | 1426 | 70.5% | -16.6 (-22.4 to -10.9) |
| archivist + breathstealer | 433 | 79.4% | 1344 | 63.2% | +16.2 (+11.6 to +20.8) |
| dowser + nightwatch | 244 | 81.1% | 1533 | 65.0% | +16.2 (+10.7 to +21.6) |
| breathstealer + revenant | 203 | 81.3% | 1574 | 65.4% | +15.9 (+10.0 to +21.8) |
| breathstealer + surveyor | 467 | 78.8% | 1310 | 63.1% | +15.7 (+11.2 to +20.3) |
| confessor + demon | 599 | 57.4% | 1178 | 72.2% | -14.7 (-19.4 to -10.0) |
| breathstealer + poisoner | 378 | 78.3% | 1399 | 64.2% | +14.1 (+9.3 to +19.0) |
| breathstealer + rumormonger | 468 | 77.1% | 1309 | 63.6% | +13.5 (+8.9 to +18.1) |
| confessor + gravedigger | 210 | 55.7% | 1567 | 68.7% | -13.0 (-20.1 to -5.9) |
| archivist + confessor | 335 | 56.7% | 1442 | 69.6% | -12.9 (-18.7 to -7.1) |
| breathstealer + warden | 311 | 77.8% | 1466 | 64.9% | +12.9 (+7.7 to +18.1) |
| gravedigger + scion | 295 | 56.6% | 1482 | 69.3% | -12.7 (-18.8 to -6.6) |
| medium + nightwatch | 207 | 78.3% | 1570 | 65.7% | +12.5 (+6.4 to +18.6) |
| lamplighter + nightwatch | 212 | 77.8% | 1565 | 65.8% | +12.1 (+6.0 to +18.1) |
| demon + nightwatch | 700 | 74.3% | 1077 | 62.6% | +11.7 (+7.4 to +16.0) |
| breathstealer + scion | 217 | 77.4% | 1560 | 65.8% | +11.7 (+5.6 to +17.7) |
| martyr + poisoner | 212 | 57.5% | 1565 | 68.5% | -11.0 (-18.0 to -3.9) |
| demon + martyr | 292 | 58.2% | 1485 | 69.0% | -10.7 (-16.9 to -4.6) |
| clerk + nightwatch | 413 | 75.3% | 1364 | 64.7% | +10.6 (+5.7 to +15.4) |
| demon + scion | 808 | 61.5% | 969 | 71.9% | -10.4 (-14.8 to -6.0) |
| nightwatch + registrar | 234 | 76.1% | 1543 | 65.8% | +10.2 (+4.3 to +16.2) |
| breathstealer + medium | 322 | 75.5% | 1455 | 65.4% | +10.1 (+4.8 to +15.4) |

### 10 NPCs, passive

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 372 | 51.1% | 598 | 35.8% | +15.3 (+8.9 to +21.7) **\*** |
| confessor | 328 | 34.1% | 642 | 45.5% | -11.3 (-17.8 to -4.9) **\*** |
| dowser | 322 | 48.1% | 648 | 38.4% | +9.7 (+3.1 to +16.3) **\*** |
| sexton | 166 | 33.7% | 804 | 43.3% | -9.5 (-17.5 to -1.6) **\*** |
| surveyor | 576 | 45.0% | 394 | 36.8% | +8.2 (+1.9 to +14.4) **\*** |
| gravedigger | 379 | 36.9% | 591 | 44.7% | -7.7 (-14.0 to -1.4) **\*** |
| archivist | 547 | 38.8% | 423 | 45.4% | -6.6 (-12.9 to -0.4) **\*** |
| martyr | 141 | 36.2% | 829 | 42.6% | -6.4 (-15.0 to +2.2) |
| lamplighter | 383 | 44.9% | 587 | 39.5% | +5.4 (-1.0 to +11.7) |
| registrar | 339 | 44.5% | 631 | 40.1% | +4.4 (-2.1 to +11.0) |
| seer | 232 | 38.8% | 738 | 42.5% | -3.8 (-11.0 to +3.5) |
| rumormonger | 565 | 40.2% | 405 | 43.7% | -3.5 (-9.8 to +2.8) |
| medium | 359 | 43.5% | 611 | 40.6% | +2.9 (-3.6 to +9.3) |
| chronicler | 150 | 39.3% | 820 | 42.1% | -2.7 (-11.3 to +5.8) |
| veteran | 164 | 43.9% | 806 | 41.2% | +2.7 (-5.6 to +11.0) |
| psychologist | 139 | 39.6% | 831 | 42.0% | -2.4 (-11.2 to +6.4) |
| augur | 233 | 39.9% | 737 | 42.2% | -2.3 (-9.5 to +4.9) |
| executor | 162 | 40.1% | 808 | 42.0% | -1.8 (-10.1 to +6.4) |
| magistrate | 128 | 43.0% | 842 | 41.4% | +1.5 (-7.7 to +10.7) |
| clerk | 564 | 41.1% | 406 | 42.4% | -1.2 (-7.5 to +5.1) |
| monitor | 146 | 42.5% | 824 | 41.5% | +1.0 (-7.7 to +9.7) |
| warden | 395 | 41.5% | 575 | 41.7% | -0.2 (-6.5 to +6.1) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer | 433 | 57.5% | 537 | 28.9% | +28.6 (+22.6 to +34.7) **\*** |
| scion | 445 | 34.8% | 525 | 47.4% | -12.6 (-18.7 to -6.4) **\*** |
| poisoner | 600 | 37.5% | 370 | 48.4% | -10.9 (-17.3 to -4.5) **\*** |
| revenant | 462 | 38.7% | 508 | 44.3% | -5.5 (-11.7 to +0.6) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 258 | 37.6% | 712 | 43.1% | -5.5 (-12.5 to +1.4) |
| unrequited | 257 | 45.1% | 713 | 40.4% | +4.7 (-2.3 to +11.8) |
| ill_omened | 214 | 43.0% | 756 | 41.3% | +1.7 (-5.8 to +9.2) |
| marked | 241 | 41.1% | 729 | 41.8% | -0.8 (-7.9 to +6.4) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 5 night-walkers | 86 | 44.2% | 884 | 41.4% | +2.8 (-8.2 to +13.8) |
| 3 night-walkers | 559 | 41.3% | 411 | 42.1% | -0.8 (-7.0 to +5.5) |
| 4 night-walkers | 325 | 41.5% | 645 | 41.7% | -0.2 (-6.7 to +6.4) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| surveyor | 576 | 3.5 | 10.8% | 20.3% | 95.3% |
| rumormonger | 565 | 3.6 | 11.7% | 18.2% | 96.1% |
| clerk | 564 | 4.0 | 7.3% | 19.0% | 96.8% |
| archivist | 547 | 3.2 | 22.3% | 21.6% | 95.2% |
| warden | 395 | 2.6 | 33.2% | 18.0% | 89.1% |
| lamplighter | 383 | 2.9 | 23.5% | 12.8% | 90.1% |
| gravedigger | 379 | 2.4 | 42.2% | 9.5% | 91.0% |
| nightwatch | 372 | 2.1 | 53.2% | 8.1% | 92.2% |
| medium | 359 | 2.8 | 22.3% | 15.6% | 88.6% |
| registrar | 339 | 2.6 | 33.6% | 4.4% | 86.7% |
| confessor | 328 | 2.1 | 36.6% | 45.1% | 84.5% |
| dowser | 322 | 2.0 | 62.1% | 5.3% | 91.0% |
| augur | 233 | 2.4 | 41.2% | 7.7% | 84.1% |
| seer | 232 | 2.3 | 45.7% | 9.1% | 87.9% |
| sexton | 166 | 3.4 | 16.3% | 31.3% | 86.7% |
| veteran | 164 | 4.1 | 3.0% | 28.0% | 92.1% |
| executor | 162 | 3.0 | 25.3% | 11.7% | 88.9% |
| chronicler | 150 | 3.3 | 12.7% | 16.7% | 81.3% |
| monitor | 146 | 3.0 | 25.3% | 11.0% | 87.7% |
| martyr | 141 | 3.9 | 5.7% | 26.2% | 90.8% |
| psychologist | 139 | 3.2 | 18.0% | 13.7% | 87.1% |
| magistrate | 128 | 2.6 | 33.6% | 3.1% | 89.1% |

**Evil bluffs claimed**

| Bluff | Times claimed | Contested | Bluffer executed |
|---|---|---|---|
| rumormonger | 203 | 4.4% | 55.2% |
| archivist | 199 | 3.0% | 51.8% |
| registrar | 194 | 0.5% | 27.3% |
| dowser | 193 | 0.5% | 46.6% |
| clerk | 193 | 5.2% | 43.5% |
| confessor | 188 | 0.5% | 79.8% |
| surveyor | 172 | 4.7% | 40.7% |
| medium | 171 | 0.6% | 48.0% |
| nightwatch | 169 | 1.8% | 50.3% |
| gravedigger | 167 | 0.6% | 53.9% |
| lamplighter | 157 | 1.9% | 57.3% |
| magistrate | 128 | 0.0% | 44.5% |
| chronicler | 126 | 0.0% | 49.2% |
| monitor | 122 | 0.0% | 41.8% |
| psychologist | 103 | 0.0% | 39.8% |
| augur | 102 | 0.0% | 32.4% |
| seer | 98 | 1.0% | 45.9% |
| executor | 87 | 0.0% | 33.3% |
| warden | 29 | 0.0% | 55.2% |
| veteran | 24 | 0.0% | 37.5% |
| sexton | 24 | 4.2% | 20.8% |
| martyr | 20 | 0.0% | 55.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer + demon | 433 | 57.5% | 537 | 28.9% | +28.6 (+22.6 to +34.7) |
| breathstealer + surveyor | 251 | 60.6% | 719 | 35.0% | +25.5 (+18.5 to +32.5) |
| breathstealer + clerk | 253 | 56.5% | 717 | 36.4% | +20.1 (+13.1 to +27.2) |
| breathstealer + rumormonger | 257 | 56.4% | 713 | 36.3% | +20.1 (+13.1 to +27.1) |
| nightwatch + surveyor | 222 | 56.3% | 748 | 37.3% | +19.0 (+11.6 to +26.4) |
| breathstealer + poisoner | 207 | 55.6% | 763 | 37.9% | +17.7 (+10.1 to +25.3) |
| archivist + breathstealer | 243 | 53.9% | 727 | 37.6% | +16.4 (+9.2 to +23.5) |
| demon + nightwatch | 372 | 51.1% | 598 | 35.8% | +15.3 (+8.9 to +21.7) |
| archivist + scion | 254 | 30.7% | 716 | 45.5% | -14.8 (-21.6 to -8.1) |
| registrar + surveyor | 209 | 52.6% | 761 | 38.6% | +14.0 (+6.4 to +21.6) |
| archivist + gravedigger | 222 | 31.1% | 748 | 44.8% | -13.7 (-20.8 to -6.7) |
| rumormonger + scion | 253 | 32.0% | 717 | 45.0% | -13.0 (-19.8 to -6.2) |
| demon + scion | 445 | 34.8% | 525 | 47.4% | -12.6 (-18.7 to -6.4) |
| nightwatch + rumormonger | 213 | 51.2% | 757 | 39.0% | +12.2 (+4.6 to +19.8) |
| poisoner + revenant | 202 | 32.2% | 768 | 44.1% | -12.0 (-19.3 to -4.6) |
| confessor + demon | 328 | 34.1% | 642 | 45.5% | -11.3 (-17.8 to -4.9) |
| demon + poisoner | 600 | 37.5% | 370 | 48.4% | -10.9 (-17.3 to -4.5) |
| archivist + poisoner | 335 | 34.6% | 635 | 45.4% | -10.7 (-17.1 to -4.3) |

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|
| 10 | 10 NPCs, bot insight 1.0 | 872 | 280 (32.1%) | 67 (7.7%) | 307 | 218 |

## Marked watch

- Games with Marked dealt: 676; with an evil Marked claim: 182.
- (a) The real holder was never hanged: 154 of 182 games with an evil Marked claim; 587 of 676 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 4 | -0.034 | 2 | 2 | 2 |
| Minion | 18 | +0.019 | 9 | 9 | 14 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: 10 NPCs, bot insight 1.0: 4 (first 100463, 101004, 101042, 101043); 10 NPCs, passive: 949 (first 100047, 100048, 100049, 100050, 100051, 100052, 100053, 100054, 100055, 100056)
- Failed games (crash or timeout): 300 — seeds 100873 (timeout), 100874 (timeout), 100910 (timeout), 100919 (timeout), 100924 (timeout), 100894 (timeout), 100899 (timeout), 100135 (timeout), 100139 (timeout), 100140 (timeout), 100147 (timeout), 100155 (timeout), 100165 (timeout), 100170 (timeout), 100118 (timeout), 100124 (timeout), 100128 (timeout), 100130 (timeout), 100783 (timeout), 100794 (timeout), 100803 (timeout), 100759 (timeout), 101846 (timeout), 101853 (timeout), 101879 (timeout), 101755 (timeout), 101770 (timeout), 101772 (timeout), 101776 (timeout), 101786 (timeout)
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 506.4 | 1181.5 | 1797.2 |
| 10 NPCs, passive | 202.7 | 758.6 | 1795.6 |

Slowest seeds: 101747 (10 NPCs bot, 1797 s), 100932 (10 NPCs bot, 1797 s), 101421 (10 NPCs passive, 1796 s), 100437 (10 NPCs passive, 1795 s), 101184 (10 NPCs passive, 1791 s), 100581 (10 NPCs bot, 1790 s), 100066 (10 NPCs bot, 1784 s), 100347 (10 NPCs bot, 1783 s), 100457 (10 NPCs bot, 1783 s), 101855 (10 NPCs passive, 1776 s), 100673 (10 NPCs passive, 1775 s), 100898 (10 NPCs bot, 1774 s), 101692 (10 NPCs bot, 1764 s), 101590 (10 NPCs passive, 1763 s), 100597 (10 NPCs passive, 1763 s), 100027 (10 NPCs bot, 1757 s), 100163 (10 NPCs bot, 1757 s), 101351 (10 NPCs bot, 1752 s), 101467 (10 NPCs bot, 1741 s), 100603 (10 NPCs bot, 1740 s)

