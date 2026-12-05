# Balance sweep report

Records: 3989 games, 11 failed, 0 stuck (left out of the rates). Commit(s): `6361072863`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 1990 | 66.4% (64.3%–68.5%) | 4.18 | 0.76 | 1.98 | 2.39 | 7.9% | 0.17 |
| 10 NPCs, passive | 1999 | 42.5% (40.4%–44.7%) | 4.63 | 1.13 | 1.51 | 2.66 | 2.6% | 0.23 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 9.13 | 12.1% | 25.2% | 3.94 | 11.3% | 10.8% | 9.1% |
| 10 NPCs, passive | 10.82 | 9.9% | 36.2% | 5.03 | 22.0% | 21.3% | 18.3% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=1990)

- The Demon's host was executed.: 1322 (66.4%)
- Only two townsfolk remain and the Demon still walks among them.: 512 (25.7%)
- No good soul remains.: 156 (7.8%)
- Demon evidence on the board: 99.4% of games; good win rate 66.2% of 1979
- Demon evidence reachable: 78.2% of games; good win rate 66.5% of 1556
- Neither: 0.3% of games; good win rate 100.0% of 6
- Deal fallback (guarantees or night-walker band not met): 0 games

**10 NPCs, passive** (n=1999)

- The Demon's host was executed.: 850 (42.5%)
- Only two townsfolk remain and the Demon still walks among them.: 633 (31.7%)
- No good soul remains.: 515 (25.8%)
- Time ran out: the Demon survived 8 days.: 1 (0.1%)
- Demon evidence on the board: 77.7% of games; good win rate 45.6% of 1554
- Demon evidence reachable: 99.9% of games; good win rate 42.5% of 1998
- Neither: 0.1% of games; good win rate 100.0% of 1
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, bot insight 1.0

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 763 | 72.0% | 1227 | 63.0% | +9.0 (+4.8 to +13.1) **\*** |
| dowser | 707 | 71.6% | 1283 | 63.6% | +8.0 (+3.7 to +12.2) **\*** |
| augur | 456 | 72.4% | 1534 | 64.7% | +7.7 (+3.0 to +12.5) **\*** |
| psychologist | 299 | 60.9% | 1691 | 67.4% | -6.5 (-12.5 to -0.6) **\*** |
| monitor | 307 | 71.7% | 1683 | 65.5% | +6.2 (+0.7 to +11.7) **\*** |
| medium | 698 | 62.9% | 1292 | 68.3% | -5.4 (-9.8 to -1.1) **\*** |
| gravedigger | 756 | 63.4% | 1234 | 68.3% | -5.0 (-9.3 to -0.6) **\*** |
| sexton | 310 | 62.3% | 1680 | 67.2% | -4.9 (-10.8 to +0.9) |
| chronicler | 274 | 62.4% | 1716 | 67.1% | -4.7 (-10.8 to +1.5) |
| magistrate | 289 | 63.3% | 1701 | 67.0% | -3.6 (-9.6 to +2.4) |
| martyr | 324 | 69.4% | 1666 | 65.8% | +3.6 (-1.9 to +9.1) |
| executor | 332 | 63.6% | 1658 | 67.0% | -3.5 (-9.1 to +2.2) |
| lamplighter | 766 | 68.5% | 1224 | 65.1% | +3.4 (-0.8 to +7.7) |
| registrar | 723 | 64.3% | 1267 | 67.6% | -3.3 (-7.7 to +1.0) |
| confessor | 771 | 65.2% | 1219 | 67.2% | -1.9 (-6.2 to +2.3) |
| veteran | 327 | 64.8% | 1663 | 66.7% | -1.9 (-7.6 to +3.7) |
| surveyor | 1167 | 66.8% | 823 | 65.9% | +1.0 (-3.2 to +5.2) |
| rumormonger | 1144 | 66.1% | 846 | 66.9% | -0.8 (-5.0 to +3.4) |
| archivist | 1115 | 66.1% | 875 | 66.9% | -0.8 (-4.9 to +3.4) |
| seer | 467 | 66.0% | 1523 | 66.6% | -0.6 (-5.5 to +4.3) |
| warden | 748 | 66.0% | 1242 | 66.7% | -0.6 (-4.9 to +3.7) |
| clerk | 1187 | 66.2% | 803 | 66.7% | -0.5 (-4.8 to +3.7) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer | 901 | 76.9% | 1089 | 57.8% | +19.2 (+15.1 to +23.2) **\*** |
| scion | 916 | 62.1% | 1074 | 70.1% | -8.0 (-12.2 to -3.8) **\*** |
| revenant | 943 | 62.8% | 1047 | 69.7% | -6.9 (-11.1 to -2.8) **\*** |
| poisoner | 1220 | 64.8% | 770 | 69.1% | -4.3 (-8.6 to -0.1) **\*** |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 513 | 61.2% | 1477 | 68.2% | -7.0 (-11.9 to -2.2) **\*** |
| ill_omened | 475 | 70.7% | 1515 | 65.1% | +5.7 (+0.9 to +10.4) **\*** |
| unrequited | 516 | 68.0% | 1474 | 65.9% | +2.1 (-2.5 to +6.8) |
| marked | 486 | 66.0% | 1504 | 66.6% | -0.5 (-5.3 to +4.3) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 5 night-walkers | 345 | 69.3% | 1645 | 65.8% | +3.4 (-1.9 to +8.8) |
| 4 night-walkers | 812 | 65.1% | 1178 | 67.3% | -2.2 (-6.4 to +2.1) |
| 3 night-walkers | 833 | 66.5% | 1157 | 66.4% | +0.1 (-4.1 to +4.3) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 1187 | 3.2 | 8.4% | 16.3% | 96.2% |
| surveyor | 1167 | 3.3 | 10.3% | 10.7% | 95.2% |
| rumormonger | 1144 | 3.3 | 10.1% | 11.7% | 95.1% |
| archivist | 1115 | 2.8 | 19.1% | 13.2% | 94.8% |
| confessor | 771 | 2.4 | 35.0% | 8.0% | 88.5% |
| lamplighter | 766 | 2.8 | 20.5% | 8.4% | 88.9% |
| nightwatch | 763 | 2.1 | 48.5% | 4.6% | 88.5% |
| gravedigger | 756 | 2.3 | 34.5% | 10.2% | 88.6% |
| warden | 748 | 2.5 | 33.3% | 13.2% | 86.1% |
| registrar | 723 | 2.5 | 34.7% | 8.6% | 87.8% |
| dowser | 707 | 1.9 | 53.6% | 5.5% | 88.5% |
| medium | 698 | 2.7 | 23.8% | 10.7% | 86.7% |
| seer | 467 | 2.3 | 37.0% | 6.9% | 86.9% |
| augur | 456 | 2.3 | 36.6% | 5.7% | 87.3% |
| executor | 332 | 2.8 | 19.6% | 12.3% | 88.6% |
| veteran | 327 | 3.9 | 3.4% | 14.4% | 91.7% |
| martyr | 324 | 2.9 | 10.8% | 9.3% | 89.5% |
| sexton | 310 | 3.0 | 18.4% | 18.4% | 80.0% |
| monitor | 307 | 2.6 | 21.8% | 6.2% | 87.0% |
| psychologist | 299 | 3.0 | 22.7% | 11.4% | 86.3% |
| magistrate | 289 | 2.6 | 30.1% | 7.6% | 85.5% |
| chronicler | 274 | 3.2 | 9.9% | 10.6% | 79.2% |

**Evil bluffs claimed**

| Bluff | Times claimed | Contested | Bluffer executed |
|---|---|---|---|
| dowser | 410 | 0.7% | 70.0% |
| archivist | 401 | 3.7% | 73.3% |
| rumormonger | 399 | 3.5% | 69.7% |
| registrar | 385 | 0.5% | 77.4% |
| clerk | 378 | 5.8% | 73.0% |
| gravedigger | 374 | 1.6% | 70.9% |
| surveyor | 357 | 3.4% | 64.4% |
| confessor | 357 | 0.3% | 73.7% |
| medium | 339 | 0.6% | 67.6% |
| nightwatch | 335 | 1.2% | 57.0% |
| lamplighter | 322 | 0.9% | 69.6% |
| magistrate | 235 | 0.4% | 63.0% |
| chronicler | 225 | 0.0% | 66.7% |
| monitor | 218 | 0.9% | 56.0% |
| augur | 216 | 0.9% | 35.6% |
| seer | 210 | 0.0% | 60.5% |
| psychologist | 208 | 0.5% | 58.2% |
| executor | 206 | 0.5% | 62.6% |
| warden | 57 | 0.0% | 75.4% |
| sexton | 53 | 1.9% | 47.2% |
| martyr | 50 | 4.0% | 58.0% |
| veteran | 49 | 2.0% | 55.1% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer + demon | 901 | 76.9% | 1089 | 57.8% | +19.2 (+15.1 to +23.2) |
| breathstealer + nightwatch | 377 | 80.9% | 1613 | 63.1% | +17.9 (+13.2 to +22.5) |
| breathstealer + dowser | 301 | 80.1% | 1689 | 64.0% | +16.1 (+11.0 to +21.1) |
| breathstealer + confessor | 353 | 78.8% | 1637 | 63.8% | +15.0 (+10.1 to +19.8) |
| archivist + breathstealer | 496 | 77.4% | 1494 | 62.8% | +14.6 (+10.2 to +19.1) |
| breathstealer + surveyor | 533 | 77.1% | 1457 | 62.5% | +14.6 (+10.2 to +18.9) |
| breathstealer + clerk | 543 | 77.0% | 1447 | 62.5% | +14.5 (+10.2 to +18.8) |
| dowser + nightwatch | 264 | 78.8% | 1726 | 64.5% | +14.2 (+8.8 to +19.7) |
| breathstealer + scion | 251 | 78.5% | 1739 | 64.7% | +13.8 (+8.2 to +19.4) |
| breathstealer + rumormonger | 517 | 76.6% | 1473 | 62.9% | +13.7 (+9.3 to +18.1) |
| breathstealer + poisoner | 409 | 77.3% | 1581 | 63.6% | +13.6 (+8.9 to +18.3) |
| breathstealer + seer | 212 | 78.3% | 1778 | 65.0% | +13.3 (+7.3 to +19.3) |
| poisoner + scion | 387 | 56.1% | 1603 | 68.9% | -12.9 (-18.3 to -7.4) |
| revenant + scion | 278 | 55.8% | 1712 | 68.2% | -12.4 (-18.7 to -6.2) |
| breathstealer + lamplighter | 367 | 76.3% | 1623 | 64.2% | +12.1 (+7.2 to +17.0) |
| medium + revenant | 352 | 56.8% | 1638 | 68.5% | -11.7 (-17.3 to -6.0) |
| scion + seer | 203 | 56.7% | 1787 | 67.5% | -10.9 (-18.0 to -3.7) |
| breathstealer + warden | 343 | 74.9% | 1647 | 64.7% | +10.3 (+5.1 to +15.4) |

### 10 NPCs, passive

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 766 | 54.6% | 1233 | 35.0% | +19.5 (+15.1 to +24.0) **\*** |
| dowser | 711 | 48.1% | 1288 | 39.4% | +8.7 (+4.1 to +13.2) **\*** |
| chronicler | 277 | 36.1% | 1722 | 43.6% | -7.5 (-13.6 to -1.3) **\*** |
| sexton | 310 | 37.4% | 1689 | 43.5% | -6.0 (-11.9 to -0.2) **\*** |
| lamplighter | 773 | 45.9% | 1226 | 40.4% | +5.5 (+1.1 to +10.0) **\*** |
| monitor | 308 | 46.8% | 1691 | 41.8% | +5.0 (-1.0 to +11.1) |
| registrar | 728 | 39.4% | 1271 | 44.3% | -4.9 (-9.4 to -0.4) **\*** |
| executor | 332 | 38.6% | 1667 | 43.3% | -4.8 (-10.5 to +1.0) |
| magistrate | 290 | 38.6% | 1709 | 43.2% | -4.6 (-10.6 to +1.5) |
| medium | 700 | 39.9% | 1299 | 44.0% | -4.1 (-8.6 to +0.4) |
| seer | 468 | 39.5% | 1531 | 43.4% | -3.9 (-9.0 to +1.2) |
| clerk | 1193 | 41.0% | 806 | 44.8% | -3.8 (-8.2 to +0.6) |
| archivist | 1118 | 44.0% | 881 | 40.6% | +3.4 (-1.0 to +7.7) |
| martyr | 324 | 40.1% | 1675 | 43.0% | -2.9 (-8.7 to +3.0) |
| rumormonger | 1149 | 41.3% | 850 | 44.1% | -2.8 (-7.2 to +1.6) |
| confessor | 774 | 40.8% | 1225 | 43.6% | -2.8 (-7.2 to +1.7) |
| veteran | 328 | 40.2% | 1671 | 43.0% | -2.7 (-8.5 to +3.1) |
| psychologist | 300 | 40.3% | 1699 | 42.9% | -2.6 (-8.6 to +3.5) |
| gravedigger | 759 | 41.0% | 1240 | 43.5% | -2.5 (-6.9 to +2.0) |
| augur | 459 | 43.8% | 1540 | 42.1% | +1.6 (-3.5 to +6.8) |
| warden | 754 | 41.8% | 1245 | 43.0% | -1.2 (-5.7 to +3.3) |
| surveyor | 1172 | 42.8% | 827 | 42.1% | +0.8 (-3.6 to +5.2) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer | 908 | 55.6% | 1091 | 31.6% | +24.0 (+19.7 to +28.2) **\*** |
| revenant | 947 | 37.4% | 1052 | 47.1% | -9.8 (-14.1 to -5.5) **\*** |
| poisoner | 1225 | 39.2% | 774 | 47.8% | -8.6 (-13.1 to -4.2) **\*** |
| scion | 918 | 39.3% | 1081 | 45.2% | -5.9 (-10.2 to -1.6) **\*** |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 516 | 37.4% | 1483 | 44.3% | -6.9 (-11.8 to -2.0) **\*** |
| ill_omened | 477 | 45.9% | 1522 | 41.5% | +4.5 (-0.7 to +9.6) |
| unrequited | 519 | 44.1% | 1480 | 42.0% | +2.2 (-2.8 to +7.1) |
| marked | 487 | 42.9% | 1512 | 42.4% | +0.5 (-4.5 to +5.6) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 3 night-walkers | 834 | 38.4% | 1165 | 45.5% | -7.1 (-11.5 to -2.8) **\*** |
| 5 night-walkers | 348 | 46.6% | 1651 | 41.7% | +4.9 (-0.9 to +10.6) |
| 4 night-walkers | 817 | 45.0% | 1182 | 40.8% | +4.3 (-0.2 to +8.7) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 1193 | 3.8 | 8.4% | 24.7% | 96.9% |
| surveyor | 1172 | 3.7 | 10.2% | 20.1% | 96.1% |
| rumormonger | 1149 | 3.7 | 11.6% | 20.7% | 96.7% |
| archivist | 1118 | 3.1 | 22.9% | 19.9% | 95.2% |
| confessor | 774 | 2.5 | 39.1% | 14.3% | 93.2% |
| lamplighter | 773 | 3.0 | 21.3% | 12.4% | 90.6% |
| nightwatch | 766 | 2.2 | 50.8% | 4.3% | 90.9% |
| gravedigger | 759 | 2.5 | 38.5% | 12.9% | 88.4% |
| warden | 754 | 2.6 | 33.0% | 15.9% | 91.1% |
| registrar | 728 | 2.7 | 33.9% | 11.7% | 88.2% |
| dowser | 711 | 2.0 | 61.7% | 4.8% | 92.3% |
| medium | 700 | 2.9 | 24.9% | 13.1% | 88.4% |
| seer | 468 | 2.4 | 40.2% | 11.8% | 91.5% |
| augur | 459 | 2.6 | 37.3% | 10.0% | 86.7% |
| executor | 332 | 3.0 | 22.0% | 16.3% | 91.3% |
| veteran | 328 | 4.2 | 5.5% | 26.2% | 93.6% |
| martyr | 324 | 3.2 | 13.6% | 13.0% | 90.7% |
| sexton | 310 | 3.5 | 15.8% | 25.5% | 82.3% |
| monitor | 308 | 3.1 | 22.1% | 11.0% | 90.6% |
| psychologist | 300 | 3.2 | 20.3% | 16.0% | 90.0% |
| magistrate | 290 | 2.8 | 28.3% | 11.0% | 90.7% |
| chronicler | 277 | 3.3 | 11.2% | 17.3% | 83.0% |

**Evil bluffs claimed**

| Bluff | Times claimed | Contested | Bluffer executed |
|---|---|---|---|
| dowser | 416 | 0.5% | 48.3% |
| rumormonger | 407 | 4.7% | 54.3% |
| archivist | 396 | 3.0% | 52.8% |
| registrar | 390 | 1.3% | 57.9% |
| clerk | 384 | 7.3% | 60.4% |
| gravedigger | 383 | 1.6% | 55.6% |
| confessor | 367 | 0.3% | 48.5% |
| medium | 357 | 0.3% | 55.2% |
| surveyor | 356 | 4.2% | 46.9% |
| nightwatch | 343 | 0.9% | 34.7% |
| lamplighter | 334 | 1.2% | 55.4% |
| magistrate | 243 | 0.4% | 48.6% |
| monitor | 228 | 0.4% | 40.8% |
| chronicler | 227 | 0.0% | 50.7% |
| augur | 217 | 0.0% | 33.6% |
| seer | 215 | 0.9% | 51.2% |
| executor | 213 | 0.0% | 46.9% |
| psychologist | 212 | 0.0% | 42.5% |
| warden | 64 | 0.0% | 56.2% |
| sexton | 52 | 3.8% | 53.8% |
| veteran | 52 | 1.9% | 42.3% |
| martyr | 41 | 2.4% | 48.8% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer + nightwatch | 381 | 66.4% | 1618 | 36.9% | +29.5 (+24.2 to +34.8) |
| dowser + nightwatch | 265 | 64.2% | 1734 | 39.2% | +24.9 (+18.7 to +31.1) |
| breathstealer + demon | 908 | 55.6% | 1091 | 31.6% | +24.0 (+19.7 to +28.2) |
| breathstealer + scion | 251 | 61.8% | 1748 | 39.8% | +22.0 (+15.6 to +28.4) |
| breathstealer + dowser | 305 | 61.0% | 1694 | 39.2% | +21.8 (+15.8 to +27.7) |
| archivist + nightwatch | 425 | 59.3% | 1574 | 38.0% | +21.3 (+16.1 to +26.6) |
| archivist + breathstealer | 498 | 57.8% | 1501 | 37.4% | +20.4 (+15.4 to +25.4) |
| demon + nightwatch | 766 | 54.6% | 1233 | 35.0% | +19.5 (+15.1 to +24.0) |
| breathstealer + surveyor | 536 | 56.7% | 1463 | 37.3% | +19.4 (+14.5 to +24.3) |
| breathstealer + lamplighter | 372 | 58.1% | 1627 | 39.0% | +19.1 (+13.6 to +24.6) |
| medium + nightwatch | 203 | 59.6% | 1796 | 40.6% | +19.0 (+11.9 to +26.1) |
| lamplighter + nightwatch | 227 | 59.0% | 1772 | 40.4% | +18.6 (+11.8 to +25.4) |
| breathstealer + confessor | 355 | 56.9% | 1644 | 39.4% | +17.5 (+11.8 to +23.2) |
| breathstealer + rumormonger | 522 | 54.8% | 1477 | 38.2% | +16.6 (+11.7 to +21.5) |
| breathstealer + gravedigger | 357 | 55.7% | 1642 | 39.6% | +16.1 (+10.4 to +21.8) |
| nightwatch + surveyor | 441 | 54.9% | 1558 | 39.0% | +15.9 (+10.6 to +21.1) |
| poisoner + scion | 387 | 30.2% | 1612 | 45.5% | -15.2 (-20.4 to -10.1) |
| nightwatch + warden | 227 | 55.9% | 1772 | 40.8% | +15.1 (+8.3 to +22.0) |
| breathstealer + poisoner | 414 | 54.1% | 1585 | 39.5% | +14.6 (+9.2 to +20.0) |
| confessor + nightwatch | 215 | 55.3% | 1784 | 41.0% | +14.4 (+7.3 to +21.4) |
| nightwatch + rumormonger | 441 | 53.5% | 1558 | 39.4% | +14.1 (+8.9 to +19.4) |
| registrar + revenant | 346 | 31.5% | 1653 | 44.8% | -13.3 (-18.8 to -7.9) |
| breathstealer + clerk | 547 | 52.1% | 1452 | 38.9% | +13.2 (+8.3 to +18.1) |
| breathstealer + warden | 348 | 53.2% | 1651 | 40.3% | +12.9 (+7.1 to +18.6) |
| breathstealer + seer | 213 | 54.0% | 1786 | 41.2% | +12.8 (+5.8 to +19.9) |
| gravedigger + nightwatch | 293 | 53.2% | 1706 | 40.7% | +12.6 (+6.4 to +18.7) |
| revenant + scion | 280 | 31.8% | 1719 | 44.3% | -12.5 (-18.4 to -6.5) |
| poisoner + revenant | 424 | 32.8% | 1575 | 45.1% | -12.4 (-17.5 to -7.3) |
| nightwatch + registrar | 261 | 53.3% | 1738 | 40.9% | +12.3 (+5.9 to +18.8) |
| archivist + dowser | 395 | 52.2% | 1604 | 40.1% | +12.0 (+6.5 to +17.5) |
| nightwatch + scion | 364 | 51.6% | 1635 | 40.5% | +11.2 (+5.5 to +16.8) |
| clerk + nightwatch | 447 | 51.0% | 1552 | 40.1% | +10.9 (+5.7 to +16.2) |
| revenant + seer | 225 | 32.9% | 1774 | 43.7% | -10.9 (-17.4 to -4.3) |
| breathstealer + revenant | 243 | 51.9% | 1756 | 41.2% | +10.6 (+3.9 to +17.3) |

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|
| 10 | 10 NPCs, bot insight 1.0 | 1989 | 640 (32.2%) | 166 (8.3%) | 682 | 501 |

## Marked watch

- Games with Marked dealt: 973; with an evil Marked claim: 274.
- (a) The real holder was never hanged: 244 of 274 games with an evil Marked claim; 835 of 973 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 5 | -0.077 | 0 | 5 | 5 |
| Minion | 18 | -0.063 | 5 | 12 | 15 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (3989 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| lamplighter | 145 | 0.48 | 2.65 | +0.05 (10) | +2.30 (6) | −0.29 (45) | 62.5% | 33.3% | 9 |
| martyr | 14491 | 0.44 | 5.03 | +1.43 (158) | +1.72 (1083) | −0.28 (2406) | 12.7% | 29.7% | 6018 |
| veteran | 6051 | 0.43 | 2.73 | +0.68 (614) | +0.64 (427) | −0.24 (677) | 59.0% | 38.4% | 2207 |
| dowser | 83962 | 0.42 | 4.42 | +0.44 (12884) | +0.35 (17204) | −0.34 (10494) | 42.8% | 34.1% | 15100 |
| gravedigger | 55829 | 0.40 | 5.79 | +0.27 (5327) | +0.20 (6774) | −0.25 (5041) | 44.0% | 42.4% | 26943 |
| archivist | 414514 | 0.33 | 5.35 | +0.57 (30811) | +0.47 (47404) | −0.24 (78524) | 39.4% | 34.7% | 100912 |
| warden | 29 | 0.28 | 1.38 | +0.10 (9) | +0.11 (13) | – | 40.9% | 33.9% | 0 |
| augur | 12118 | 0.28 | 6.52 | +0.26 (1232) | +0.26 (1940) | −0.36 (1435) | 38.8% | 38.7% | 5276 |
| chronicler | 39123 | 0.25 | 4.34 | +0.32 (3958) | +0.23 (4553) | −0.21 (3971) | 46.5% | 40.9% | 18763 |
| confessor | 94308 | 0.25 | 3.73 | +0.19 (14208) | +0.17 (28505) | −0.34 (9331) | 33.3% | 35.1% | 26928 |
| surveyor | 362009 | 0.24 | 5.40 | +0.25 (46624) | +0.22 (72033) | −0.21 (47915) | 39.3% | 35.0% | 91253 |
| rumormonger | 410406 | 0.24 | 5.62 | +0.16 (80622) | +0.14 (128124) | −0.34 (26929) | 38.6% | 35.1% | 102895 |
| monitor | 31436 | 0.24 | 4.61 | +0.18 (4562) | +0.15 (8454) | −0.25 (3276) | 35.0% | 35.0% | 8573 |
| secret_claim | 134349 | 0.23 | 5.98 | +1.04 (3056) | +0.71 (2712) | −0.13 (25458) | 53.0% | 39.4% | 52768 |
| magistrate | 32243 | 0.22 | 4.68 | +0.24 (2796) | +0.16 (5471) | −0.20 (4513) | 33.8% | 36.2% | 11451 |
| sighting | 10416 | 0.20 | 4.60 | +0.27 (1336) | +0.16 (2831) | −0.19 (1586) | 32.1% | 33.9% | 902 |
| clerk | 287512 | 0.17 | 5.83 | +0.11 (52189) | +0.11 (94962) | −0.27 (22106) | 35.5% | 34.1% | 60194 |
| claim | 54336 | 0.15 | 5.83 | +0.18 (10905) | +0.13 (22715) | −0.16 (1848) | 32.4% | 35.8% | 16456 |
| nightwatch | 1538 | 0.15 | 1.76 | +0.24 (168) | +0.14 (238) | −0.12 (307) | 41.4% | 33.7% | 88 |
| refusal | 65 | 0.13 | 0.18 | +0.13 (32) | +0.17 (16) | – | 66.7% | 34.6% | 17 |
| registrar | 7384 | 0.12 | 4.09 | +0.15 (194) | +0.16 (308) | −0.10 (1618) | 38.6% | 37.9% | 2961 |
| gift_hint | 40312 | 0.12 | 0.41 | +0.06 (7998) | +0.06 (16725) | −0.41 (2293) | 32.4% | 34.2% | 11504 |
| seer | 29818 | 0.11 | 1.06 | +0.10 (4064) | +0.11 (7391) | −0.10 (4229) | 35.5% | 34.3% | 4651 |
| location | 40385 | 0.11 | 0.97 | +0.11 (9567) | +0.09 (6403) | −0.07 (4795) | 59.9% | 36.6% | 15187 |
| executor | 7471 | 0.10 | 4.81 | +0.19 (23) | +0.33 (27) | −0.08 (1655) | 46.0% | 40.5% | 2336 |
| evening | 119484 | 0.10 | 1.47 | +0.10 (34099) | +0.09 (37199) | −0.08 (9614) | 47.8% | 35.2% | 32414 |
| trace | 55 | 0.09 | 0.29 | +0.12 (15) | +0.08 (13) | – | 53.6% | 39.2% | 19 |
| psychologist | 3700 | 0.08 | 0.09 | – | – | −0.08 (1385) | – | – | 1004 |
| sexton | 177 | 0.08 | 0.08 | – | – | −0.08 (15) | – | – | 55 |
| context | 156 | 0.07 | 0.17 | +0.06 (28) | +0.06 (4) | −0.07 (20) | 87.5% | 48.6% | 104 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| lamplighter | 145 | 0.48 | 2.65 | +0.05 (10) | +2.30 (6) | −0.29 (45) | 62.5% | 33.3% | 9 |
| dowser | 49535 | 0.44 | 4.42 | +0.45 (7154) | +0.36 (11134) | −0.37 (6081) | 39.1% | 33.8% | 9126 |
| martyr | 7413 | 0.41 | 4.52 | +1.30 (68) | +1.55 (498) | −0.27 (953) | 12.0% | 25.8% | 3654 |
| gravedigger | 39194 | 0.41 | 5.79 | +0.27 (3701) | +0.20 (4773) | −0.25 (3082) | 43.7% | 41.8% | 19632 |
| veteran | 3343 | 0.41 | 2.73 | +0.57 (266) | +0.64 (206) | −0.23 (309) | 56.4% | 41.3% | 1552 |
| archivist | 159089 | 0.34 | 5.32 | +0.59 (9924) | +0.47 (15431) | −0.24 (26437) | 39.1% | 34.6% | 54399 |
| augur | 7069 | 0.29 | 6.52 | +0.27 (622) | +0.27 (932) | −0.41 (768) | 40.0% | 40.3% | 3627 |
| warden | 29 | 0.28 | 1.38 | +0.10 (9) | +0.11 (13) | – | 40.9% | 33.9% | 0 |
| chronicler | 22054 | 0.26 | 4.34 | +0.33 (1957) | +0.23 (2306) | −0.21 (2036) | 45.9% | 41.3% | 11691 |
| confessor | 65729 | 0.25 | 3.73 | +0.19 (9692) | +0.17 (20704) | −0.36 (6434) | 31.9% | 34.9% | 18657 |
| surveyor | 138782 | 0.25 | 5.29 | +0.25 (15052) | +0.22 (23119) | −0.21 (15946) | 39.4% | 35.1% | 49448 |
| rumormonger | 156462 | 0.24 | 5.45 | +0.16 (25967) | +0.14 (40905) | −0.33 (9143) | 38.8% | 35.1% | 55246 |
| monitor | 24131 | 0.24 | 4.61 | +0.18 (3474) | +0.15 (6731) | −0.26 (2568) | 34.0% | 34.8% | 6419 |
| secret_claim | 65512 | 0.24 | 5.98 | +1.00 (1194) | +0.71 (1098) | −0.13 (10647) | 52.1% | 41.3% | 31230 |
| magistrate | 23952 | 0.22 | 4.68 | +0.24 (2014) | +0.16 (4246) | −0.21 (3321) | 32.2% | 36.1% | 8590 |
| sighting | 9904 | 0.20 | 4.60 | +0.27 (1279) | +0.16 (2705) | −0.19 (1499) | 32.1% | 33.9% | 839 |
| clerk | 99930 | 0.18 | 5.62 | +0.12 (15499) | +0.11 (28089) | −0.28 (6805) | 35.6% | 33.8% | 29785 |
| claim | 22966 | 0.16 | 5.71 | +0.20 (3678) | +0.13 (8406) | −0.18 (687) | 30.4% | 35.8% | 9090 |
| nightwatch | 1449 | 0.15 | 1.76 | +0.23 (157) | +0.14 (233) | −0.12 (289) | 40.3% | 33.6% | 77 |
| refusal | 65 | 0.13 | 0.18 | +0.13 (32) | +0.17 (16) | – | 66.7% | 34.6% | 17 |
| registrar | 4681 | 0.13 | 4.09 | +0.15 (134) | +0.16 (218) | −0.10 (1376) | 38.1% | 38.0% | 1661 |
| gift_hint | 16498 | 0.12 | 0.41 | +0.07 (2757) | +0.06 (6049) | −0.41 (644) | 31.3% | 33.2% | 6526 |
| seer | 21424 | 0.11 | 1.06 | +0.11 (2749) | +0.12 (5038) | −0.09 (3365) | 35.3% | 34.0% | 2842 |
| executor | 3642 | 0.11 | 4.81 | +0.19 (23) | +0.27 (26) | −0.09 (764) | 46.9% | 40.6% | 1322 |
| location | 21417 | 0.11 | 0.95 | +0.11 (3978) | +0.09 (3058) | −0.08 (2221) | 56.5% | 37.0% | 10075 |
| evening | 59815 | 0.10 | 1.47 | +0.11 (11784) | +0.09 (17988) | −0.08 (5070) | 39.6% | 35.4% | 22031 |
| trace | 55 | 0.09 | 0.29 | +0.12 (15) | +0.08 (13) | – | 53.6% | 39.2% | 19 |
| psychologist | 2266 | 0.08 | 0.09 | – | – | −0.08 (940) | – | – | 612 |
| sexton | 115 | 0.08 | 0.08 | – | – | −0.08 (7) | – | – | 41 |
| context | 106 | 0.07 | 0.17 | +0.06 (18) | +0.06 (2) | −0.08 (8) | 90.0% | 49.1% | 78 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil |
|---|---|---|---|---|---|---|
| archivist | 41.5% / 34.0% (17129) | 0.1% / 36.6% (809) | 38.0% / 35.7% (7417) | – | 31.8% of 54204 | 34.7% of 22324 |
| rumormonger | 42.0% / 35.2% (51499) | – | 28.1% / 34.5% (15373) | – | 18.6% of 23246 | 43.4% of 11098 |
| surveyor | 46.3% / 35.4% (27031) | 31.7% / 35.9% (1911) | 20.8% / 34.1% (9229) | – | 26.7% of 36997 | 42.4% of 12210 |
| clerk | 42.1% / 33.8% (28357) | 38.2% / 33.7% (1528) | 21.6% / 33.7% (13703) | – | 13.0% of 18543 | 58.7% of 7149 |
| confessor | 42.6% / 35.4% (15588) | 36.8% / 35.2% (391) | 20.1% / 34.3% (14417) | – | 26.2% of 11567 | 72.1% of 4354 |
| secret_claim | 0.0% / 28.5% (1098) | – | 100.0% / 53.1% (1194) | – | 42.7% of 8553 | 29.8% of 23437 |
| evening | 38.1% / 35.1% (27416) | 40.2% / 36.9% (1057) | 87.1% / 57.3% (62) | 70.3% / 39.5% (1237) | 63.5% of 6849 | 100.0% of 20 |
| dowser | 47.3% / 34.0% (11075) | 25.0% / 34.0% (601) | 26.7% / 33.6% (6612) | – | 24.2% of 14983 | 32.8% of 6076 |
| gravedigger | 44.3% / 45.3% (4297) | 32.3% / 34.3% (279) | 43.8% / 38.5% (3898) | – | 27.0% of 6691 | 28.1% of 4192 |
| monitor | 38.8% / 35.0% (5279) | 37.8% / 38.8% (127) | 28.7% / 34.5% (4799) | – | 27.3% of 4090 | 42.7% of 3339 |
| magistrate | 45.2% / 37.9% (2429) | 34.3% / 36.3% (350) | 22.9% / 34.9% (3481) | – | 30.8% of 5486 | 45.1% of 3478 |
| claim | 0.0% / 32.3% (8406) | – | 100.0% / 43.9% (3678) | – | 3.8% of 338 | 46.5% of 1448 |
| chronicler | 51.8% / 42.9% (2565) | – | 37.0% / 38.7% (1698) | – | 28.9% of 3199 | 38.3% of 2901 |
| seer | 35.2% / 34.2% (5548) | 35.5% / 35.2% (307) | 35.6% / 33.2% (1932) | – | 30.5% of 6320 | 32.2% of 4140 |
| location | 50.1% / 36.8% (4972) | 51.8% / 38.0% (191) | 90.0% / 37.7% (30) | 73.9% / 37.4% (1843) | 49.2% of 3042 | – |
| gift_hint | 41.0% / 36.8% (2801) | 35.0% / 28.1% (40) | 26.7% / 31.6% (5965) | – | 0.0% of 510 | 100.0% of 644 |
| sighting | 21.6% / 33.8% (3043) | 23.8% / 34.1% (80) | 71.0% / 34.2% (832) | 37.9% / 33.6% (29) | 30.2% of 3520 | 26.8% of 1441 |
| martyr | 0.0% / 21.9% (470) | 0.0% / 33.7% (28) | 100.0% / 49.9% (68) | – | 28.6% of 2606 | 34.0% of 406 |
| augur | 37.5% / 35.0% (797) | 40.5% / 43.8% (42) | 42.8% / 45.9% (715) | – | 30.0% of 1031 | 53.6% of 824 |
| registrar | 43.0% / 39.1% (263) | 0.0% / 20.0% (1) | 23.9% / 34.7% (88) | – | 1.3% of 1232 | 96.5% of 1408 |
| executor | 47.4% / 45.5% (38) | – | 45.5% / 23.6% (11) | – | 0.5% of 1440 | 99.7% of 759 |
| veteran | 57.5% / 41.7% (461) | – | 9.1% / 24.8% (11) | – | 23.3% of 1297 | 31.8% of 22 |
| psychologist | – | – | – | – | 0.0% of 686 | 100.0% of 940 |
| nightwatch | 41.4% / 33.7% (336) | 35.1% / 33.7% (37) | 29.4% / 33.1% (17) | – | 23.8% of 825 | 74.5% of 94 |
| lamplighter | 0.0% / 33.3% (5) | 0.0% / 33.3% (1) | 100.0% / 33.3% (10) | – | 37.5% of 40 | – |
| sexton | – | – | – | – | 0.0% of 67 | 100.0% of 7 |
| context | 88.9% / 45.2% (9) | – | 100.0% / 100.0% (1) | 90.0% / 47.5% (10) | 100.0% of 5 | 100.0% of 1 |
| refusal | 0.0% / 33.3% (16) | – | 100.0% / 35.3% (32) | – | – | – |
| trace | – | – | – | 53.6% / 39.2% (28) | – | – |
| warden | 40.9% / 33.9% (22) | – | – | – | 0.0% of 7 | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibix3+lamplighterx5+nightwatchx4+sightingx8 | 18 | 2.66 | 6.11 | +1.74 (2) | – | −2.59 (2) | 100.0% | 83.3% | 13 |
| core:alibi+archivist+confessorx3+lamplighterx4+martyr+nightwatchx4+rumormonger+seerx3+sightingx6 | 18 | 2.58 | 7.70 | +3.72 (2) | – | −4.48 (2) | 100.0% | 50.0% | 10 |
| core:archivistx2+claimx2+gravediggerx2+magistratex2+registrarx3+rumormonger+seerx3+surveyor | 17 | 2.46 | 5.51 | – | +0.23 (1) | – | 0.0% | 0.0% | 7 |
| item:alibix2+lamplighterx4+nightwatchx3+refusal+sightingx10+trace | 18 | 2.46 | 5.97 | – | +2.66 (3) | – | 0.0% | 0.0% | 12 |
| item:alibix2+lamplighterx2+refusalx3+sightingx10+trace | 17 | 2.39 | 5.01 | – | – | −1.22 (1) | – | – | 12 |
| core:alibi+archivist+chronicler+dowser+lamplighterx3+monitor+psychologistx2+rumormonger+sightingx5+surveyor | 18 | 2.39 | 4.65 | +3.03 (6) | – | – | 100.0% | 42.9% | 4 |
| item:alibix3+lamplighterx3+nightwatchx4+sightingx12+trace | 18 | 2.32 | 3.46 | +2.22 (2) | – | – | 100.0% | 41.7% | 13 |
| core:alibix2+archivist+gravedigger+lamplighterx4+martyr+monitorx3+nightwatchx3+refusal+rumormonger+sightingx10+trace | 18 | 2.31 | 7.07 | – | +0.62 (2) | – | 0.0% | 0.0% | 12 |
| item:alibi+nightwatchx3+refusal+sightingx11 | 18 | 2.30 | 5.13 | – | +0.28 (4) | −1.55 (2) | 0.0% | 16.7% | 6 |
| core:alibi+archivist+claimx2+clerkx2+confessorx2+dowserx3+gravedigger+lamplighterx3+sightingx6+surveyor | 18 | 2.28 | 4.02 | +3.45 (2) | – | – | 100.0% | 20.0% | 8 |
| item:alibix6+nightwatch+sightingx10+tracex2+warden | 18 | 2.27 | 8.31 | – | +2.94 (2) | −0.93 (3) | 0.0% | 36.7% | 10 |
| item:alibix3+nightwatchx4+sightingx10+trace | 18 | 2.27 | 5.34 | – | +2.04 (1) | −1.46 (3) | 0.0% | 25.0% | 11 |
| item:alibi+lamplighterx3+nightwatchx3+sightingx8+tracex2 | 18 | 2.27 | 5.39 | +4.75 (1) | +0.74 (2) | −3.29 (3) | 33.3% | 40.0% | 8 |
| item:alibix2+lamplighterx3+nightwatchx3+sightingx7+wardenx2 | 15 | 2.22 | 5.06 | +2.58 (2) | +0.33 (1) | −2.38 (1) | 66.7% | 24.4% | 6 |
| item:alibix7+sightingx9+trace | 17 | 2.20 | 5.22 | +3.19 (1) | +4.17 (1) | −2.77 (2) | 50.0% | 40.0% | 10 |
| item:alibix2+coverage+lamplighterx4+nightwatchx4+refusal+sightingx6+trace | 17 | 2.19 | 4.90 | +4.18 (1) | +0.62 (1) | −4.64 (1) | 50.0% | 33.3% | 11 |
| item:alibix4+nightwatchx4+sightingx8+trace | 18 | 2.19 | 4.82 | +2.31 (1) | +1.45 (1) | −0.40 (2) | 50.0% | 45.8% | 11 |
| item:alibix5+lamplighterx2+nightwatchx3+sightingx7 | 18 | 2.14 | 4.10 | +2.35 (2) | – | – | 100.0% | 16.7% | 6 |
| item:alibi+nightwatchx4+refusalx2+sightingx7+trace | 18 | 2.12 | 4.44 | – | +2.56 (2) | – | 0.0% | 0.0% | 12 |
| core:archivist+clerk+confessorx2+dowserx2+lamplighterx3+nightwatchx3+psychologist+registrarx3+rumormonger+sightingx6 | 16 | 2.12 | 4.35 | +3.72 (2) | +1.22 (2) | – | 50.0% | 20.0% | 6 |
| item:alibix2+lamplighterx4+nightwatchx4+sightingx11 | 26 | 2.07 | 5.76 | +4.84 (1) | – | −1.01 (3) | 100.0% | 40.0% | 13 |
| core:alibi+dowserx3+lamplighterx3+magistrate+monitorx2+nightwatchx3+registrarx3+rumormonger+sightingx5+surveyor+tracex2 | 18 | 2.07 | 4.64 | +1.87 (3) | +4.64 (1) | −2.54 (1) | 75.0% | 33.3% | 6 |
| item:alibix3+lamplighterx3+nightwatchx4+sightingx11+tracex3 | 18 | 2.06 | 4.78 | – | +1.19 (1) | – | 0.0% | 0.0% | 14 |
| item:alibix2+nightwatchx2+sightingx11+trace | 16 | 2.04 | 7.46 | – | – | – | – | – | 14 |
| item:alibix2+lamplighter+nightwatchx4+sightingx4+tracex3 | 18 | 2.03 | 4.93 | – | – | −1.76 (6) | – | – | 10 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| player:claim+context+registrar | 14 | 0.74 | 2.11 | – | – | −0.05 (1) | – | – | 9 |
| player:archivist+claim+contextx8+location+trace | 10 | 0.68 | 1.72 | – | – | −0.08 (4) | – | – | 6 |
| npc:archivist+confessorx2+executorx2+nightwatchx2+rumormonger+warden | 44 | 0.57 | 2.49 | +0.61 (8) | – | – | 100.0% | 31.2% | 18 |
| npc:augur+dowserx4+veteran | 43 | 0.57 | 3.86 | +1.01 (15) | +0.11 (4) | – | 78.9% | 71.8% | 23 |
| player:archivist+claim | 103 | 0.55 | 2.24 | +0.09 (3) | +0.06 (1) | −0.06 (7) | 75.0% | 23.8% | 52 |
| player:claim+clerk | 11 | 0.53 | 0.99 | – | +0.87 (5) | −0.29 (5) | 0.0% | 41.3% | 1 |
| npc:archivist+lamplighterx3+registrar | 12 | 0.52 | 2.49 | +0.85 (4) | – | −0.22 (2) | 100.0% | 70.0% | 4 |
| player:archivist+claim+contextx2+refusal+sighting+trace | 28 | 0.52 | 1.97 | +0.06 (1) | – | – | 100.0% | 40.0% | 23 |
| npc:chronicler+clerk+secret_claim+surveyor | 13 | 0.51 | 2.84 | +0.16 (1) | – | −1.06 (1) | 100.0% | 33.3% | 5 |
| npc:archivist+dowser+gravedigger+registrar | 10 | 0.50 | 2.09 | – | – | – | – | – | 6 |
| player:claim+confessor+contextx5+locationx2+nightwatch+refusal+trace | 15 | 0.50 | 1.80 | – | – | – | – | – | 10 |
| npc:archivist+magistratex2+martyr+psychologist | 29 | 0.49 | 2.70 | – | +0.99 (5) | −0.23 (11) | 0.0% | 55.0% | 10 |
| player:claim+contextx2+evening+locationx4+nightwatch | 14 | 0.48 | 0.58 | – | – | – | – | – | 14 |
| player:archivist+claim+contextx2+evening+locationx4 | 27 | 0.47 | 1.49 | – | +0.06 (6) | −0.06 (1) | 0.0% | 11.7% | 20 |
| npc:augur+dowser+gravedigger | 15 | 0.46 | 3.54 | +1.02 (4) | +0.21 (2) | −0.27 (2) | 66.7% | 75.0% | 7 |
| player:claim+contextx3+coverage+nightwatch+sighting+trace | 14 | 0.46 | 0.86 | – | – | – | – | – | 11 |
| player:alibi+claim+sighting | 67 | 0.44 | 1.56 | – | +0.44 (4) | −0.06 (9) | 0.0% | 37.5% | 40 |
| npc:clerk+dowser+monitorx2 | 10 | 0.43 | 1.28 | +0.56 (4) | +0.57 (1) | −0.06 (1) | 80.0% | 60.0% | 3 |
| npc:augurx2+dowser+nightwatch | 25 | 0.43 | 1.09 | +0.69 (2) | +0.27 (5) | – | 28.6% | 20.0% | 12 |
| npc:dowserx3+magistrate+rumormonger | 10 | 0.42 | 1.34 | +0.64 (4) | – | – | 100.0% | 36.7% | 2 |
| npc:archivist+augurx2+clerk+dowserx3 | 84 | 0.42 | 2.24 | – | +0.26 (16) | −0.95 (19) | 0.0% | 36.2% | 35 |
| npc:archivist+clerk+magistrate+nightwatch+registrar | 17 | 0.42 | 1.70 | – | +0.86 (6) | −0.36 (3) | 0.0% | 33.3% | 3 |
| npc:claim+dowser+registrar | 11 | 0.42 | 1.73 | +0.84 (4) | – | −0.17 (2) | 100.0% | 42.1% | 3 |
| npc:chronicler+confessorx3+dowser+surveyor | 13 | 0.41 | 1.52 | +0.34 (2) | +0.28 (1) | −0.83 (4) | 66.7% | 83.3% | 6 |
| player:archivist+claim+sightingx2 | 102 | 0.41 | 2.73 | – | +0.05 (1) | −0.08 (10) | 0.0% | 20.0% | 73 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 11 — seeds 101415 (timeout), 100207 (timeout), 101989 (timeout), 101548 (timeout), 101786 (timeout), 101013 (timeout), 100349 (timeout), 101746 (timeout), 101155 (timeout), 100388 (timeout), 100846 (timeout)
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 322.8 | 677.7 | 1725.9 |
| 10 NPCs, passive | 97.9 | 235.1 | 941.9 |

Slowest seeds: 100839 (10 NPCs bot, 1726 s), 100332 (10 NPCs bot, 1606 s), 101934 (10 NPCs bot, 1557 s), 101454 (10 NPCs bot, 1540 s), 100290 (10 NPCs bot, 1539 s), 101770 (10 NPCs bot, 1507 s), 101842 (10 NPCs bot, 1506 s), 100954 (10 NPCs bot, 1505 s), 101437 (10 NPCs bot, 1470 s), 101021 (10 NPCs bot, 1456 s), 100986 (10 NPCs bot, 1438 s), 100359 (10 NPCs bot, 1432 s), 101760 (10 NPCs bot, 1428 s), 101270 (10 NPCs bot, 1406 s), 101882 (10 NPCs bot, 1374 s), 101288 (10 NPCs bot, 1368 s), 101888 (10 NPCs bot, 1357 s), 100518 (10 NPCs bot, 1342 s), 101146 (10 NPCs bot, 1317 s), 101883 (10 NPCs bot, 1286 s)

