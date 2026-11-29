# Balance sweep report

Records: 3995 games, 5 failed, 0 stuck (left out of the rates). Commit(s): `3e351da420`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 1995 | 64.0% (61.8%–66.0%) | 4.23 | 0.80 | 1.91 | 2.48 | 7.6% | 0.27 |
| 10 NPCs, passive | 2000 | 42.2% (40.1%–44.4%) | 4.60 | 1.13 | 1.49 | 2.66 | 4.0% | 0.29 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 9.48 | 11.4% | 25.9% | 3.93 | 11.6% | 11.0% | 9.7% |
| 10 NPCs, passive | 10.58 | 10.0% | 35.4% | 4.92 | 21.4% | 20.7% | 18.3% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=1995)

- The Demon's host was executed.: 1276 (64.0%)
- Only two townsfolk remain and the Demon still walks among them.: 534 (26.8%)
- No good soul remains.: 185 (9.3%)
- Demon evidence on the board: 99.5% of games; good win rate 63.8% of 1985
- Demon evidence reachable: 79.4% of games; good win rate 63.7% of 1585
- Neither: 0.4% of games; good win rate 100.0% of 8
- Deal fallback (guarantees or night-walker band not met): 0 games

**10 NPCs, passive** (n=2000)

- The Demon's host was executed.: 845 (42.2%)
- Only two townsfolk remain and the Demon still walks among them.: 656 (32.8%)
- No good soul remains.: 499 (24.9%)
- Demon evidence on the board: 78.0% of games; good win rate 45.9% of 1561
- Demon evidence reachable: 99.9% of games; good win rate 42.2% of 1997
- Neither: 0.1% of games; good win rate 100.0% of 3
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, bot insight 1.0

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 771 | 70.8% | 1224 | 59.6% | +11.2 (+7.0 to +15.4) **\*** |
| confessor | 784 | 58.5% | 1211 | 67.5% | -8.9 (-13.3 to -4.6) **\*** |
| dowser | 710 | 69.2% | 1285 | 61.1% | +8.1 (+3.7 to +12.4) **\*** |
| chronicler | 271 | 57.9% | 1724 | 64.9% | -7.0 (-13.3 to -0.7) **\*** |
| clerk | 1177 | 66.7% | 818 | 60.0% | +6.7 (+2.4 to +11.0) **\*** |
| augur | 453 | 68.2% | 1542 | 62.7% | +5.5 (+0.6 to +10.4) **\*** |
| sexton | 310 | 59.4% | 1685 | 64.8% | -5.5 (-11.4 to +0.5) |
| lamplighter | 773 | 67.1% | 1222 | 61.9% | +5.2 (+0.9 to +9.5) **\*** |
| psychologist | 293 | 59.7% | 1702 | 64.7% | -5.0 (-11.0 to +1.1) |
| monitor | 304 | 68.1% | 1691 | 63.2% | +4.9 (-0.8 to +10.6) |
| archivist | 1114 | 62.0% | 881 | 66.4% | -4.4 (-8.6 to -0.1) **\*** |
| medium | 719 | 61.6% | 1276 | 65.3% | -3.7 (-8.1 to +0.7) |
| registrar | 717 | 62.1% | 1278 | 65.0% | -3.0 (-7.4 to +1.5) |
| magistrate | 283 | 61.5% | 1712 | 64.4% | -2.9 (-9.0 to +3.2) |
| seer | 467 | 62.1% | 1528 | 64.5% | -2.4 (-7.4 to +2.6) |
| veteran | 324 | 62.0% | 1671 | 64.3% | -2.3 (-8.1 to +3.5) |
| warden | 770 | 62.9% | 1225 | 64.7% | -1.8 (-6.1 to +2.5) |
| rumormonger | 1156 | 63.2% | 839 | 65.0% | -1.7 (-6.0 to +2.5) |
| gravedigger | 757 | 63.1% | 1238 | 64.5% | -1.3 (-5.7 to +3.0) |
| surveyor | 1164 | 64.3% | 831 | 63.4% | +0.9 (-3.3 to +5.2) |
| executor | 328 | 63.7% | 1667 | 64.0% | -0.3 (-6.0 to +5.4) |
| martyr | 320 | 64.1% | 1675 | 63.9% | +0.1 (-5.6 to +5.9) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer | 892 | 73.8% | 1103 | 56.0% | +17.7 (+13.6 to +21.9) **\*** |
| scion | 911 | 59.1% | 1084 | 68.1% | -9.0 (-13.3 to -4.8) **\*** |
| revenant | 946 | 61.0% | 1049 | 66.6% | -5.6 (-9.9 to -1.4) **\*** |
| poisoner | 1241 | 62.8% | 754 | 65.9% | -3.1 (-7.5 to +1.2) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| ill_omened | 476 | 67.4% | 1519 | 62.9% | +4.6 (-0.3 to +9.4) |
| delusional | 516 | 61.0% | 1479 | 65.0% | -3.9 (-8.8 to +0.9) |
| marked | 487 | 62.8% | 1508 | 64.3% | -1.5 (-6.4 to +3.4) |
| unrequited | 516 | 64.7% | 1479 | 63.7% | +1.0 (-3.8 to +5.8) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 5 night-walkers | 176 | 61.4% | 1819 | 64.2% | -2.8 (-10.4 to +4.7) |
| 4 night-walkers | 716 | 64.5% | 1279 | 63.6% | +0.9 (-3.5 to +5.3) |
| 3 night-walkers | 1103 | 64.0% | 892 | 63.9% | +0.1 (-4.1 to +4.3) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 1177 | 3.6 | 8.6% | 10.2% | 96.0% |
| surveyor | 1164 | 3.3 | 11.4% | 12.6% | 94.2% |
| rumormonger | 1156 | 3.3 | 10.7% | 12.1% | 95.3% |
| archivist | 1114 | 2.8 | 19.8% | 14.8% | 94.8% |
| confessor | 784 | 2.3 | 33.4% | 20.4% | 87.1% |
| lamplighter | 773 | 2.7 | 21.3% | 8.8% | 88.2% |
| nightwatch | 771 | 2.2 | 39.0% | 12.5% | 89.6% |
| warden | 770 | 2.5 | 32.5% | 15.8% | 85.8% |
| gravedigger | 757 | 2.3 | 39.0% | 10.0% | 90.8% |
| medium | 719 | 2.7 | 24.6% | 13.2% | 84.4% |
| registrar | 717 | 2.6 | 30.8% | 2.6% | 85.6% |
| dowser | 710 | 1.9 | 58.5% | 4.9% | 90.8% |
| seer | 467 | 2.3 | 41.5% | 7.1% | 88.4% |
| augur | 453 | 2.4 | 35.1% | 6.2% | 88.7% |
| executor | 328 | 2.9 | 20.7% | 9.8% | 83.8% |
| veteran | 324 | 3.8 | 4.0% | 16.0% | 90.1% |
| martyr | 320 | 3.2 | 10.3% | 7.2% | 88.4% |
| sexton | 310 | 3.0 | 16.5% | 19.0% | 78.7% |
| monitor | 304 | 2.7 | 24.3% | 4.6% | 85.5% |
| psychologist | 293 | 3.0 | 21.5% | 12.3% | 86.7% |
| magistrate | 283 | 2.6 | 30.0% | 9.5% | 87.6% |
| chronicler | 271 | 2.6 | 24.7% | 12.5% | 83.8% |

**Evil bluffs claimed**

| Bluff | Times claimed | Contested | Bluffer executed |
|---|---|---|---|
| dowser | 412 | 1.0% | 72.1% |
| archivist | 402 | 3.5% | 69.9% |
| rumormonger | 398 | 4.3% | 64.3% |
| registrar | 396 | 0.5% | 51.0% |
| clerk | 383 | 5.7% | 62.9% |
| gravedigger | 377 | 1.9% | 66.6% |
| confessor | 359 | 0.8% | 75.2% |
| surveyor | 357 | 3.1% | 61.9% |
| nightwatch | 340 | 0.3% | 73.5% |
| medium | 335 | 0.0% | 71.3% |
| lamplighter | 324 | 0.9% | 75.9% |
| magistrate | 248 | 0.8% | 62.1% |
| chronicler | 233 | 0.0% | 73.0% |
| monitor | 232 | 1.3% | 34.9% |
| augur | 217 | 0.9% | 30.4% |
| executor | 211 | 0.0% | 53.1% |
| psychologist | 210 | 0.0% | 57.1% |
| seer | 208 | 0.5% | 62.5% |
| warden | 59 | 1.7% | 84.7% |
| sexton | 51 | 0.0% | 54.9% |
| veteran | 47 | 0.0% | 44.7% |
| martyr | 40 | 2.5% | 50.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer + nightwatch | 378 | 78.8% | 1617 | 60.5% | +18.4 (+13.6 to +23.1) |
| breathstealer + demon | 892 | 73.8% | 1103 | 56.0% | +17.7 (+13.6 to +21.9) |
| breathstealer + dowser | 304 | 78.9% | 1691 | 61.3% | +17.7 (+12.5 to +22.8) |
| breathstealer + clerk | 532 | 76.3% | 1463 | 59.5% | +16.8 (+12.4 to +21.3) |
| dowser + nightwatch | 266 | 77.4% | 1729 | 61.9% | +15.6 (+10.0 to +21.1) |
| breathstealer + lamplighter | 363 | 76.0% | 1632 | 61.3% | +14.8 (+9.8 to +19.7) |
| confessor + scion | 369 | 52.0% | 1626 | 66.7% | -14.6 (-20.2 to -9.0) |
| breathstealer + surveyor | 524 | 74.6% | 1471 | 60.2% | +14.5 (+10.0 to +18.9) |
| revenant + scion | 274 | 52.6% | 1721 | 65.8% | -13.2 (-19.5 to -6.9) |
| breathstealer + registrar | 294 | 75.2% | 1701 | 62.0% | +13.1 (+7.7 to +18.6) |
| breathstealer + poisoner | 412 | 74.0% | 1583 | 61.3% | +12.7 (+7.8 to +17.6) |
| breathstealer + revenant | 238 | 74.8% | 1757 | 62.5% | +12.3 (+6.3 to +18.3) |
| breathstealer + warden | 347 | 74.1% | 1648 | 61.8% | +12.2 (+7.1 to +17.4) |
| confessor + registrar | 272 | 53.7% | 1723 | 65.6% | -11.9 (-18.2 to -5.6) |
| breathstealer + rumormonger | 520 | 72.3% | 1475 | 61.0% | +11.3 (+6.7 to +15.9) |
| demon + nightwatch | 771 | 70.8% | 1224 | 59.6% | +11.2 (+7.0 to +15.4) |
| medium + nightwatch | 219 | 73.5% | 1776 | 62.8% | +10.7 (+4.5 to +17.0) |
| archivist + breathstealer | 490 | 72.0% | 1505 | 61.3% | +10.7 (+6.0 to +15.4) |
| poisoner + scion | 395 | 55.4% | 1600 | 66.1% | -10.6 (-16.0 to -5.2) |
| registrar + scion | 341 | 55.4% | 1654 | 65.7% | -10.3 (-16.0 to -4.5) |
| medium + scion | 351 | 55.6% | 1644 | 65.8% | -10.2 (-15.9 to -4.5) |

### 10 NPCs, passive

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 773 | 53.2% | 1227 | 35.4% | +17.8 (+13.4 to +22.2) **\*** |
| dowser | 711 | 47.1% | 1289 | 39.6% | +7.6 (+3.0 to +12.1) **\*** |
| chronicler | 273 | 35.9% | 1727 | 43.3% | -7.4 (-13.5 to -1.2) **\*** |
| medium | 720 | 37.6% | 1280 | 44.8% | -7.2 (-11.7 to -2.7) **\*** |
| psychologist | 293 | 36.5% | 1707 | 43.2% | -6.7 (-12.7 to -0.7) **\*** |
| gravedigger | 761 | 38.2% | 1239 | 44.7% | -6.5 (-10.9 to -2.0) **\*** |
| clerk | 1181 | 44.3% | 819 | 39.3% | +5.0 (+0.6 to +9.4) **\*** |
| sexton | 310 | 38.1% | 1690 | 43.0% | -5.0 (-10.9 to +0.9) |
| registrar | 718 | 45.1% | 1282 | 40.6% | +4.5 (-0.0 to +9.0) |
| magistrate | 286 | 38.5% | 1714 | 42.9% | -4.4 (-10.5 to +1.7) |
| seer | 468 | 39.1% | 1532 | 43.2% | -4.1 (-9.2 to +1.0) |
| monitor | 305 | 39.3% | 1695 | 42.8% | -3.4 (-9.4 to +2.5) |
| augur | 453 | 44.8% | 1547 | 41.5% | +3.3 (-1.9 to +8.5) |
| confessor | 785 | 40.3% | 1215 | 43.5% | -3.3 (-7.7 to +1.1) |
| lamplighter | 777 | 43.9% | 1223 | 41.2% | +2.7 (-1.8 to +7.1) |
| rumormonger | 1158 | 41.2% | 842 | 43.7% | -2.5 (-6.9 to +1.9) |
| warden | 773 | 41.0% | 1227 | 43.0% | -2.0 (-6.5 to +2.4) |
| veteran | 324 | 40.7% | 1676 | 42.5% | -1.8 (-7.7 to +4.0) |
| surveyor | 1166 | 41.6% | 834 | 43.2% | -1.6 (-6.0 to +2.8) |
| martyr | 320 | 43.1% | 1680 | 42.1% | +1.0 (-4.9 to +7.0) |
| archivist | 1117 | 42.5% | 883 | 41.9% | +0.6 (-3.7 to +5.0) |
| executor | 328 | 42.7% | 1672 | 42.2% | +0.5 (-5.3 to +6.4) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer | 893 | 54.9% | 1107 | 32.1% | +22.8 (+18.5 to +27.1) **\*** |
| revenant | 950 | 37.2% | 1050 | 46.9% | -9.7 (-14.0 to -5.4) **\*** |
| poisoner | 1244 | 39.4% | 756 | 47.0% | -7.6 (-12.0 to -3.1) **\*** |
| scion | 913 | 39.1% | 1087 | 44.9% | -5.8 (-10.1 to -1.5) **\*** |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 516 | 36.2% | 1484 | 44.3% | -8.1 (-13.0 to -3.2) **\*** |
| ill_omened | 478 | 46.0% | 1522 | 41.1% | +5.0 (-0.1 to +10.1) |
| marked | 487 | 44.6% | 1513 | 41.5% | +3.1 (-2.0 to +8.1) |
| unrequited | 519 | 42.6% | 1481 | 42.1% | +0.4 (-4.5 to +5.4) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 4 night-walkers | 718 | 42.9% | 1282 | 41.9% | +1.0 (-3.5 to +5.5) |
| 3 night-walkers | 1105 | 41.9% | 895 | 42.7% | -0.8 (-5.1 to +3.6) |
| 5 night-walkers | 177 | 41.8% | 1823 | 42.3% | -0.5 (-8.1 to +7.1) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 1181 | 3.8 | 10.9% | 17.3% | 95.7% |
| surveyor | 1166 | 3.7 | 11.8% | 21.5% | 95.9% |
| rumormonger | 1158 | 3.8 | 8.9% | 22.8% | 95.6% |
| archivist | 1117 | 3.2 | 19.1% | 20.5% | 95.6% |
| confessor | 785 | 2.4 | 40.0% | 15.4% | 88.9% |
| lamplighter | 777 | 2.9 | 20.7% | 14.9% | 90.5% |
| nightwatch | 773 | 2.3 | 41.9% | 12.9% | 90.0% |
| warden | 773 | 2.7 | 33.8% | 18.1% | 89.1% |
| gravedigger | 761 | 2.5 | 35.9% | 14.3% | 91.3% |
| medium | 720 | 2.8 | 27.6% | 14.3% | 86.2% |
| registrar | 718 | 2.6 | 35.1% | 5.6% | 87.0% |
| dowser | 711 | 2.0 | 63.0% | 5.8% | 92.1% |
| seer | 468 | 2.4 | 39.7% | 11.8% | 89.1% |
| augur | 453 | 2.4 | 40.2% | 10.2% | 87.4% |
| executor | 328 | 3.2 | 21.0% | 13.1% | 87.2% |
| veteran | 324 | 4.3 | 5.6% | 25.9% | 92.3% |
| martyr | 320 | 3.6 | 11.9% | 13.1% | 91.2% |
| sexton | 310 | 3.3 | 16.1% | 32.3% | 80.6% |
| monitor | 305 | 3.0 | 24.9% | 8.2% | 88.9% |
| psychologist | 293 | 3.1 | 21.5% | 14.3% | 89.8% |
| magistrate | 286 | 2.7 | 31.5% | 12.6% | 90.9% |
| chronicler | 273 | 2.9 | 25.6% | 16.8% | 89.7% |

**Evil bluffs claimed**

| Bluff | Times claimed | Contested | Bluffer executed |
|---|---|---|---|
| dowser | 417 | 1.4% | 55.2% |
| registrar | 404 | 1.2% | 33.9% |
| archivist | 402 | 4.0% | 55.2% |
| rumormonger | 398 | 4.5% | 54.5% |
| gravedigger | 381 | 2.1% | 52.2% |
| clerk | 381 | 5.5% | 47.2% |
| confessor | 364 | 0.8% | 54.9% |
| surveyor | 356 | 4.8% | 52.2% |
| medium | 344 | 0.3% | 58.7% |
| nightwatch | 344 | 1.2% | 50.3% |
| lamplighter | 328 | 0.0% | 57.3% |
| magistrate | 239 | 0.0% | 54.8% |
| chronicler | 238 | 0.0% | 56.7% |
| monitor | 228 | 0.4% | 25.0% |
| augur | 223 | 1.3% | 32.3% |
| psychologist | 215 | 0.0% | 51.2% |
| seer | 214 | 0.5% | 47.7% |
| executor | 211 | 0.0% | 39.3% |
| warden | 59 | 1.7% | 71.2% |
| sexton | 54 | 1.9% | 53.7% |
| veteran | 48 | 0.0% | 41.7% |
| martyr | 44 | 0.0% | 34.1% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer + nightwatch | 379 | 62.0% | 1621 | 37.6% | +24.4 (+18.9 to +29.8) |
| breathstealer + demon | 893 | 54.9% | 1107 | 32.1% | +22.8 (+18.5 to +27.1) |
| breathstealer + dowser | 304 | 59.2% | 1696 | 39.2% | +20.0 (+14.0 to +26.0) |
| breathstealer + registrar | 294 | 58.8% | 1706 | 39.4% | +19.5 (+13.4 to +25.5) |
| breathstealer + clerk | 532 | 56.2% | 1468 | 37.2% | +19.0 (+14.1 to +23.9) |
| demon + nightwatch | 773 | 53.2% | 1227 | 35.4% | +17.8 (+13.4 to +22.2) |
| breathstealer + rumormonger | 520 | 55.4% | 1480 | 37.6% | +17.7 (+12.8 to +22.7) |
| breathstealer + scion | 242 | 57.4% | 1758 | 40.2% | +17.3 (+10.6 to +23.9) |
| clerk + nightwatch | 445 | 55.5% | 1555 | 38.5% | +17.0 (+11.8 to +22.3) |
| dowser + nightwatch | 267 | 56.9% | 1733 | 40.0% | +16.9 (+10.6 to +23.3) |
| nightwatch + registrar | 259 | 56.8% | 1741 | 40.1% | +16.7 (+10.2 to +23.1) |
| breathstealer + surveyor | 525 | 54.5% | 1475 | 37.9% | +16.6 (+11.7 to +21.5) |
| archivist + nightwatch | 431 | 55.0% | 1569 | 38.8% | +16.2 (+11.0 to +21.5) |
| breathstealer + lamplighter | 364 | 55.5% | 1636 | 39.3% | +16.2 (+10.6 to +21.8) |
| archivist + breathstealer | 491 | 54.4% | 1509 | 38.3% | +16.1 (+11.0 to +21.1) |
| lamplighter + nightwatch | 229 | 55.9% | 1771 | 40.5% | +15.4 (+8.6 to +22.2) |
| breathstealer + poisoner | 412 | 54.4% | 1588 | 39.1% | +15.3 (+9.9 to +20.6) |
| breathstealer + seer | 207 | 55.6% | 1793 | 40.7% | +14.8 (+7.7 to +22.0) |
| breathstealer + warden | 347 | 54.2% | 1653 | 39.7% | +14.4 (+8.7 to +20.2) |
| confessor + nightwatch | 221 | 54.8% | 1779 | 40.7% | +14.1 (+7.1 to +21.0) |
| poisoner + revenant | 436 | 31.4% | 1564 | 45.3% | -13.8 (-18.9 to -8.8) |
| breathstealer + confessor | 353 | 53.5% | 1647 | 39.8% | +13.7 (+8.0 to +19.4) |
| gravedigger + medium | 245 | 30.6% | 1755 | 43.9% | -13.3 (-19.5 to -7.0) |
| nightwatch + surveyor | 441 | 52.4% | 1559 | 39.4% | +13.0 (+7.7 to +18.3) |
| medium + revenant | 361 | 31.9% | 1639 | 44.5% | -12.7 (-18.1 to -7.3) |
| nightwatch + warden | 237 | 53.2% | 1763 | 40.8% | +12.4 (+5.6 to +19.1) |
| breathstealer + revenant | 239 | 53.1% | 1761 | 40.8% | +12.4 (+5.6 to +19.1) |
| poisoner + scion | 396 | 32.6% | 1604 | 44.6% | -12.1 (-17.3 to -6.8) |
| revenant + seer | 227 | 31.7% | 1773 | 43.6% | -11.9 (-18.4 to -5.4) |
| gravedigger + nightwatch | 295 | 52.2% | 1705 | 40.5% | +11.7 (+5.5 to +17.8) |
| revenant + scion | 275 | 32.4% | 1725 | 43.8% | -11.5 (-17.5 to -5.5) |
| revenant + warden | 382 | 33.0% | 1618 | 44.4% | -11.5 (-16.8 to -6.2) |
| nightwatch + scion | 366 | 51.4% | 1634 | 40.2% | +11.2 (+5.5 to +16.8) |
| gravedigger + warden | 282 | 33.3% | 1718 | 43.7% | -10.4 (-16.4 to -4.4) |
| nightwatch + rumormonger | 444 | 50.2% | 1556 | 40.0% | +10.3 (+5.0 to +15.5) |
| revenant + rumormonger | 551 | 34.8% | 1449 | 45.1% | -10.2 (-15.0 to -5.5) |
| gravedigger + poisoner | 482 | 34.6% | 1518 | 44.7% | -10.0 (-14.9 to -5.1) |

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|
| 10 | 10 NPCs, bot insight 1.0 | 1995 | 615 (30.8%) | 184 (9.2%) | 661 | 535 |

## Marked watch

- Games with Marked dealt: 974; with an evil Marked claim: 279.
- (a) The real holder was never hanged: 247 of 279 games with an evil Marked claim; 836 of 974 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 8 | -0.098 | 2 | 6 | 7 |
| Minion | 13 | +0.070 | 4 | 9 | 12 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 5 — seeds 100498 (timeout), 100659 (timeout), 100994 (timeout), 101818 (timeout), 100527 (timeout)
- Games with engine errors: 0
- Unprepared refreshes: 8 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 348.3 | 740.9 | 1788.4 |
| 10 NPCs, passive | 121.6 | 298.6 | 1287.4 |

Slowest seeds: 100742 (10 NPCs bot, 1788 s), 100793 (10 NPCs bot, 1776 s), 101284 (10 NPCs bot, 1755 s), 100619 (10 NPCs bot, 1660 s), 100137 (10 NPCs bot, 1609 s), 100784 (10 NPCs bot, 1558 s), 100828 (10 NPCs bot, 1524 s), 100454 (10 NPCs bot, 1523 s), 100640 (10 NPCs bot, 1482 s), 100979 (10 NPCs bot, 1475 s), 100417 (10 NPCs bot, 1464 s), 101248 (10 NPCs bot, 1461 s), 100714 (10 NPCs bot, 1460 s), 100494 (10 NPCs bot, 1455 s), 100083 (10 NPCs bot, 1433 s), 101927 (10 NPCs bot, 1412 s), 101084 (10 NPCs bot, 1377 s), 101777 (10 NPCs bot, 1367 s), 100794 (10 NPCs bot, 1366 s), 101594 (10 NPCs bot, 1359 s)

