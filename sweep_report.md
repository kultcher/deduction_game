# Balance sweep report

Records: 3994 games, 6 failed, 0 stuck (left out of the rates). Commit(s): `8b4020029c`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 1994 | 66.7% (64.6%–68.7%) | 4.18 | 0.76 | 1.99 | 2.38 | 9.0% | 0.17 |
| 10 NPCs, passive | 2000 | 43.9% (41.7%–46.0%) | 4.60 | 1.09 | 1.52 | 2.64 | 3.9% | 0.24 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 9.07 | 12.6% | 24.5% | 3.94 | 11.4% | 11.0% | 9.6% |
| 10 NPCs, passive | 10.75 | 9.4% | 36.1% | 5.11 | 21.0% | 20.5% | 17.8% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=1994)

- The Demon's host was executed.: 1330 (66.7%)
- Only two townsfolk remain and the Demon still walks among them.: 501 (25.1%)
- No good soul remains.: 162 (8.1%)
- Time ran out: the Demon survived 8 days.: 1 (0.1%)
- Demon evidence on the board: 99.5% of games; good win rate 66.5% of 1984
- Demon evidence reachable: 78.0% of games; good win rate 66.4% of 1556
- Neither: 0.4% of games; good win rate 100.0% of 7
- Deal fallback (guarantees or night-walker band not met): 0 games

**10 NPCs, passive** (n=2000)

- The Demon's host was executed.: 877 (43.9%)
- Only two townsfolk remain and the Demon still walks among them.: 623 (31.1%)
- No good soul remains.: 498 (24.9%)
- Time ran out: the Demon survived 8 days.: 2 (0.1%)
- Demon evidence on the board: 79.8% of games; good win rate 47.8% of 1595
- Demon evidence reachable: 99.9% of games; good win rate 43.8% of 1998
- Neither: 0.1% of games; good win rate 100.0% of 2
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, bot insight 1.0

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 803 | 73.0% | 1191 | 62.5% | +10.5 (+6.4 to +14.6) **\*** |
| psychologist | 287 | 59.6% | 1707 | 67.9% | -8.3 (-14.4 to -2.2) **\*** |
| dowser | 692 | 71.7% | 1302 | 64.1% | +7.6 (+3.4 to +11.9) **\*** |
| confessor | 697 | 63.0% | 1297 | 68.7% | -5.7 (-10.1 to -1.3) **\*** |
| medium | 860 | 63.5% | 1134 | 69.1% | -5.6 (-9.8 to -1.5) **\*** |
| lamplighter | 822 | 69.8% | 1172 | 64.5% | +5.3 (+1.2 to +9.5) **\*** |
| martyr | 332 | 62.3% | 1662 | 67.6% | -5.2 (-10.9 to +0.5) |
| surveyor | 1025 | 68.2% | 969 | 65.1% | +3.1 (-1.1 to +7.2) |
| gravedigger | 680 | 64.9% | 1314 | 67.7% | -2.8 (-7.2 to +1.6) |
| clerk | 1181 | 65.6% | 813 | 68.3% | -2.6 (-6.8 to +1.5) |
| magistrate | 316 | 68.7% | 1678 | 66.3% | +2.3 (-3.2 to +7.9) |
| seer | 440 | 65.2% | 1554 | 67.1% | -1.9 (-6.9 to +3.1) |
| registrar | 834 | 65.7% | 1160 | 67.4% | -1.7 (-5.9 to +2.5) |
| sexton | 324 | 65.4% | 1670 | 66.9% | -1.5 (-7.2 to +4.1) |
| archivist | 1062 | 67.2% | 932 | 66.1% | +1.1 (-3.0 to +5.3) |
| chronicler | 289 | 65.7% | 1705 | 66.9% | -1.1 (-7.0 to +4.8) |
| monitor | 352 | 67.3% | 1642 | 66.6% | +0.8 (-4.6 to +6.2) |
| warden | 696 | 66.4% | 1298 | 66.9% | -0.5 (-4.8 to +3.9) |
| rumormonger | 1234 | 66.5% | 760 | 67.0% | -0.4 (-4.7 to +3.8) |
| veteran | 291 | 66.3% | 1703 | 66.8% | -0.4 (-6.3 to +5.4) |
| augur | 458 | 67.0% | 1536 | 66.6% | +0.4 (-4.5 to +5.3) |
| executor | 283 | 66.4% | 1711 | 66.7% | -0.3 (-6.3 to +5.6) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer | 1020 | 76.1% | 974 | 56.9% | +19.2 (+15.1 to +23.3) **\*** |
| revenant | 999 | 62.5% | 995 | 71.0% | -8.5 (-12.6 to -4.4) **\*** |
| poisoner | 1028 | 64.0% | 966 | 69.6% | -5.6 (-9.7 to -1.4) **\*** |
| scion | 941 | 64.0% | 1053 | 69.1% | -5.2 (-9.3 to -1.0) **\*** |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 495 | 60.0% | 1499 | 68.9% | -8.9 (-13.8 to -4.0) **\*** |
| ill_omened | 524 | 72.3% | 1470 | 64.7% | +7.6 (+3.1 to +12.2) **\*** |
| unrequited | 464 | 68.1% | 1530 | 66.3% | +1.8 (-3.0 to +6.7) |
| marked | 511 | 66.1% | 1483 | 66.9% | -0.7 (-5.5 to +4.0) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 4 night-walkers | 794 | 68.9% | 1200 | 65.2% | +3.6 (-0.6 to +7.8) |
| 5 night-walkers | 294 | 63.6% | 1700 | 67.2% | -3.6 (-9.6 to +2.3) |
| 3 night-walkers | 906 | 65.8% | 1088 | 67.5% | -1.7 (-5.8 to +2.5) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 1234 | 3.2 | 10.1% | 12.7% | 96.5% |
| clerk | 1181 | 3.3 | 7.9% | 16.1% | 95.3% |
| archivist | 1062 | 2.8 | 18.5% | 14.2% | 95.6% |
| surveyor | 1025 | 3.2 | 10.3% | 12.7% | 93.9% |
| medium | 860 | 2.7 | 24.4% | 10.6% | 86.2% |
| registrar | 834 | 2.5 | 32.9% | 8.3% | 85.7% |
| lamplighter | 822 | 2.7 | 20.0% | 8.9% | 89.8% |
| nightwatch | 803 | 2.2 | 45.2% | 5.4% | 89.4% |
| confessor | 697 | 2.4 | 36.7% | 7.9% | 88.4% |
| warden | 696 | 2.6 | 30.9% | 12.4% | 85.3% |
| dowser | 692 | 1.9 | 55.2% | 5.2% | 89.2% |
| gravedigger | 680 | 2.4 | 37.4% | 9.0% | 91.9% |
| augur | 458 | 2.3 | 39.5% | 5.2% | 85.2% |
| seer | 440 | 2.3 | 41.1% | 6.8% | 86.4% |
| monitor | 352 | 2.7 | 23.3% | 7.1% | 89.2% |
| martyr | 332 | 3.0 | 14.8% | 13.9% | 87.3% |
| sexton | 324 | 2.9 | 18.2% | 14.2% | 75.6% |
| magistrate | 316 | 2.6 | 29.7% | 5.4% | 85.1% |
| veteran | 291 | 3.7 | 2.4% | 18.9% | 90.7% |
| chronicler | 289 | 2.9 | 12.8% | 11.4% | 77.9% |
| psychologist | 287 | 2.8 | 20.2% | 10.1% | 80.8% |
| executor | 283 | 2.7 | 21.2% | 11.3% | 88.0% |

**Evil bluffs claimed**

| Bluff | Times claimed | Contested | Bluffer executed |
|---|---|---|---|
| confessor | 423 | 0.5% | 71.6% |
| surveyor | 420 | 2.9% | 64.0% |
| archivist | 419 | 4.8% | 72.3% |
| gravedigger | 411 | 1.2% | 68.1% |
| dowser | 394 | 0.8% | 72.1% |
| clerk | 381 | 6.8% | 71.4% |
| nightwatch | 356 | 0.6% | 59.6% |
| rumormonger | 335 | 8.1% | 63.6% |
| registrar | 328 | 0.3% | 74.4% |
| lamplighter | 320 | 0.6% | 73.8% |
| medium | 319 | 0.9% | 64.6% |
| executor | 238 | 0.4% | 63.9% |
| psychologist | 224 | 0.4% | 63.4% |
| magistrate | 220 | 0.5% | 65.5% |
| augur | 219 | 0.5% | 35.6% |
| monitor | 215 | 0.5% | 61.9% |
| seer | 212 | 0.0% | 59.0% |
| chronicler | 205 | 0.0% | 73.7% |
| martyr | 62 | 4.8% | 61.3% |
| warden | 54 | 3.7% | 63.0% |
| veteran | 28 | 3.6% | 60.7% |
| sexton | 26 | 0.0% | 57.7% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer + nightwatch | 424 | 82.8% | 1570 | 62.4% | +20.4 (+16.1 to +24.7) |
| breathstealer + demon | 1020 | 76.1% | 974 | 56.9% | +19.2 (+15.1 to +23.3) |
| breathstealer + dowser | 355 | 79.7% | 1639 | 63.9% | +15.8 (+11.1 to +20.6) |
| breathstealer + surveyor | 544 | 77.6% | 1450 | 62.6% | +15.0 (+10.7 to +19.3) |
| lamplighter + nightwatch | 257 | 79.4% | 1737 | 64.8% | +14.6 (+9.1 to +20.0) |
| breathstealer + registrar | 399 | 78.2% | 1595 | 63.8% | +14.4 (+9.7 to +19.1) |
| breathstealer + lamplighter | 429 | 77.9% | 1565 | 63.6% | +14.2 (+9.6 to +18.8) |
| breathstealer + rumormonger | 619 | 76.4% | 1375 | 62.3% | +14.1 (+9.9 to +18.3) |
| revenant + scion | 294 | 54.8% | 1700 | 68.8% | -14.0 (-20.1 to -7.9) |
| poisoner + revenant | 356 | 55.9% | 1638 | 69.0% | -13.1 (-18.8 to -7.5) |
| augur + breathstealer | 213 | 78.4% | 1781 | 65.3% | +13.1 (+7.2 to +19.1) |
| archivist + breathstealer | 533 | 76.0% | 1461 | 63.3% | +12.7 (+8.3 to +17.1) |
| breathstealer + scion | 323 | 76.5% | 1671 | 64.8% | +11.7 (+6.5 to +16.8) |
| breathstealer + poisoner | 348 | 76.1% | 1646 | 64.7% | +11.4 (+6.4 to +16.5) |
| revenant + seer | 208 | 56.7% | 1786 | 67.9% | -11.1 (-18.2 to -4.1) |
| archivist + nightwatch | 444 | 75.2% | 1550 | 64.3% | +11.0 (+6.3 to +15.6) |
| breathstealer + revenant | 349 | 75.6% | 1645 | 64.8% | +10.8 (+5.8 to +15.9) |
| dowser + nightwatch | 274 | 75.9% | 1720 | 65.2% | +10.7 (+5.1 to +16.2) |
| demon + nightwatch | 803 | 73.0% | 1191 | 62.5% | +10.5 (+6.4 to +14.6) |
| dowser + lamplighter | 248 | 75.8% | 1746 | 65.4% | +10.4 (+4.6 to +16.2) |
| breathstealer + seer | 230 | 75.7% | 1764 | 65.5% | +10.1 (+4.1 to +16.1) |

### 10 NPCs, passive

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 805 | 55.4% | 1195 | 36.1% | +19.3 (+15.0 to +23.7) **\*** |
| medium | 862 | 38.7% | 1138 | 47.7% | -9.0 (-13.3 to -4.6) **\*** |
| dowser | 694 | 49.3% | 1306 | 41.0% | +8.3 (+3.7 to +12.9) **\*** |
| sexton | 324 | 37.0% | 1676 | 45.2% | -8.1 (-13.9 to -2.4) **\*** |
| psychologist | 288 | 37.5% | 1712 | 44.9% | -7.4 (-13.5 to -1.4) **\*** |
| martyr | 332 | 38.3% | 1668 | 45.0% | -6.7 (-12.5 to -1.0) **\*** |
| registrar | 836 | 40.8% | 1164 | 46.0% | -5.3 (-9.7 to -0.9) **\*** |
| clerk | 1184 | 42.0% | 816 | 46.6% | -4.6 (-9.0 to -0.2) **\*** |
| archivist | 1068 | 46.0% | 932 | 41.4% | +4.6 (+0.2 to +8.9) **\*** |
| seer | 441 | 41.3% | 1559 | 44.6% | -3.3 (-8.5 to +1.9) |
| chronicler | 290 | 46.6% | 1710 | 43.4% | +3.2 (-3.0 to +9.4) |
| executor | 284 | 41.9% | 1716 | 44.2% | -2.3 (-8.5 to +3.9) |
| monitor | 352 | 45.5% | 1648 | 43.5% | +1.9 (-3.8 to +7.7) |
| magistrate | 317 | 45.4% | 1683 | 43.6% | +1.9 (-4.1 to +7.8) |
| rumormonger | 1236 | 43.3% | 764 | 44.8% | -1.5 (-6.0 to +3.0) |
| augur | 460 | 42.8% | 1540 | 44.2% | -1.3 (-6.5 to +3.8) |
| surveyor | 1028 | 44.5% | 972 | 43.2% | +1.2 (-3.1 to +5.6) |
| confessor | 700 | 43.1% | 1300 | 44.2% | -1.1 (-5.6 to +3.5) |
| gravedigger | 683 | 44.4% | 1317 | 43.6% | +0.8 (-3.8 to +5.4) |
| veteran | 292 | 44.2% | 1708 | 43.8% | +0.4 (-5.8 to +6.5) |
| lamplighter | 825 | 44.0% | 1175 | 43.7% | +0.3 (-4.2 to +4.7) |
| warden | 699 | 43.9% | 1301 | 43.8% | +0.1 (-4.5 to +4.7) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer | 1024 | 55.0% | 976 | 32.2% | +22.8 (+18.6 to +27.0) **\*** |
| poisoner | 1030 | 38.2% | 970 | 49.9% | -11.7 (-16.1 to -7.4) **\*** |
| revenant | 1001 | 39.6% | 999 | 48.1% | -8.6 (-12.9 to -4.3) **\*** |
| scion | 945 | 42.5% | 1055 | 45.0% | -2.5 (-6.8 to +1.9) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 497 | 34.2% | 1503 | 47.0% | -12.8 (-17.7 to -8.0) **\*** |
| unrequited | 466 | 50.4% | 1534 | 41.9% | +8.6 (+3.4 to +13.7) **\*** |
| ill_omened | 525 | 48.0% | 1475 | 42.4% | +5.6 (+0.7 to +10.6) **\*** |
| marked | 512 | 43.0% | 1488 | 44.2% | -1.2 (-6.2 to +3.8) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 5 night-walkers | 294 | 46.9% | 1706 | 43.3% | +3.6 (-2.5 to +9.8) |
| 3 night-walkers | 907 | 42.9% | 1093 | 44.6% | -1.8 (-6.1 to +2.6) |
| 4 night-walkers | 799 | 43.8% | 1201 | 43.9% | -0.1 (-4.5 to +4.4) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 1236 | 3.7 | 11.2% | 20.4% | 96.6% |
| clerk | 1184 | 3.7 | 10.8% | 22.6% | 96.1% |
| archivist | 1068 | 3.1 | 21.3% | 17.5% | 97.0% |
| surveyor | 1028 | 3.8 | 10.3% | 20.2% | 96.6% |
| medium | 862 | 2.9 | 23.0% | 15.0% | 88.9% |
| registrar | 836 | 2.7 | 31.8% | 12.2% | 89.0% |
| lamplighter | 825 | 3.0 | 22.3% | 13.5% | 92.5% |
| nightwatch | 805 | 2.2 | 48.9% | 5.1% | 91.4% |
| confessor | 700 | 2.4 | 41.7% | 12.7% | 91.4% |
| warden | 699 | 2.5 | 37.5% | 14.9% | 88.0% |
| dowser | 694 | 2.0 | 59.2% | 5.9% | 89.9% |
| gravedigger | 683 | 2.4 | 39.1% | 10.2% | 90.5% |
| augur | 460 | 2.4 | 39.8% | 8.7% | 87.8% |
| seer | 441 | 2.4 | 43.1% | 9.8% | 90.2% |
| monitor | 352 | 2.9 | 25.0% | 13.1% | 88.9% |
| martyr | 332 | 3.3 | 11.1% | 19.0% | 88.9% |
| sexton | 324 | 3.3 | 19.1% | 24.4% | 82.4% |
| magistrate | 317 | 2.7 | 31.5% | 8.2% | 90.5% |
| veteran | 292 | 4.1 | 4.5% | 28.1% | 93.8% |
| chronicler | 290 | 3.3 | 8.6% | 14.1% | 86.2% |
| psychologist | 288 | 3.2 | 17.0% | 15.3% | 89.2% |
| executor | 284 | 3.2 | 19.4% | 18.7% | 89.4% |

**Evil bluffs claimed**

| Bluff | Times claimed | Contested | Bluffer executed |
|---|---|---|---|
| confessor | 426 | 0.5% | 49.3% |
| surveyor | 426 | 3.3% | 47.2% |
| archivist | 420 | 5.7% | 56.7% |
| gravedigger | 417 | 1.2% | 54.7% |
| dowser | 396 | 0.0% | 48.7% |
| clerk | 377 | 6.1% | 58.9% |
| nightwatch | 366 | 0.8% | 35.2% |
| registrar | 343 | 0.6% | 62.7% |
| rumormonger | 341 | 8.5% | 56.6% |
| lamplighter | 328 | 0.9% | 57.0% |
| medium | 317 | 0.0% | 54.9% |
| executor | 239 | 0.0% | 46.9% |
| psychologist | 235 | 0.4% | 44.7% |
| augur | 228 | 0.4% | 36.8% |
| monitor | 221 | 0.0% | 44.8% |
| magistrate | 220 | 0.0% | 41.4% |
| chronicler | 217 | 0.0% | 55.3% |
| seer | 216 | 0.9% | 52.8% |
| warden | 52 | 1.9% | 59.6% |
| martyr | 51 | 0.0% | 35.3% |
| sexton | 28 | 0.0% | 50.0% |
| veteran | 26 | 0.0% | 53.8% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer + nightwatch | 426 | 65.7% | 1574 | 37.9% | +27.8 (+22.7 to +32.9) |
| breathstealer + demon | 1024 | 55.0% | 976 | 32.2% | +22.8 (+18.6 to +27.0) |
| breathstealer + scion | 325 | 60.3% | 1675 | 40.7% | +19.7 (+13.8 to +25.5) |
| dowser + nightwatch | 274 | 60.6% | 1726 | 41.2% | +19.4 (+13.2 to +25.6) |
| demon + nightwatch | 805 | 55.4% | 1195 | 36.1% | +19.3 (+15.0 to +23.7) |
| breathstealer + dowser | 356 | 59.6% | 1644 | 40.5% | +19.1 (+13.5 to +24.7) |
| nightwatch + warden | 216 | 60.6% | 1784 | 41.8% | +18.8 (+11.9 to +25.7) |
| archivist + breathstealer | 537 | 57.5% | 1463 | 38.8% | +18.7 (+13.8 to +23.6) |
| archivist + nightwatch | 446 | 56.7% | 1554 | 40.2% | +16.6 (+11.4 to +21.8) |
| poisoner + revenant | 356 | 30.3% | 1644 | 46.8% | -16.4 (-21.8 to -11.1) |
| breathstealer + rumormonger | 621 | 54.9% | 1379 | 38.9% | +16.0 (+11.4 to +20.7) |
| confessor + nightwatch | 204 | 57.8% | 1796 | 42.3% | +15.6 (+8.4 to +22.7) |
| lamplighter + nightwatch | 259 | 57.1% | 1741 | 41.9% | +15.3 (+8.8 to +21.7) |
| clerk + nightwatch | 453 | 55.6% | 1547 | 40.4% | +15.2 (+10.0 to +20.4) |
| breathstealer + surveyor | 545 | 54.9% | 1455 | 39.7% | +15.1 (+10.3 to +20.0) |
| nightwatch + surveyor | 417 | 55.6% | 1583 | 40.7% | +14.9 (+9.5 to +20.2) |
| nightwatch + rumormonger | 486 | 54.9% | 1514 | 40.3% | +14.6 (+9.6 to +19.7) |
| poisoner + scion | 325 | 32.0% | 1675 | 46.1% | -14.1 (-19.8 to -8.5) |
| breathstealer + lamplighter | 432 | 54.9% | 1568 | 40.8% | +14.0 (+8.8 to +19.3) |
| breathstealer + confessor | 377 | 55.2% | 1623 | 41.2% | +14.0 (+8.4 to +19.5) |
| breathstealer + gravedigger | 336 | 55.4% | 1664 | 41.5% | +13.8 (+8.0 to +19.6) |
| breathstealer + warden | 379 | 54.9% | 1621 | 41.3% | +13.6 (+8.1 to +19.2) |
| breathstealer + clerk | 605 | 53.1% | 1395 | 39.9% | +13.2 (+8.5 to +17.9) |
| medium + poisoner | 413 | 33.4% | 1587 | 46.6% | -13.2 (-18.3 to -8.0) |
| medium + revenant | 442 | 33.7% | 1558 | 46.7% | -13.0 (-18.1 to -8.0) |
| breathstealer + registrar | 400 | 54.2% | 1600 | 41.2% | +13.0 (+7.6 to +18.4) |
| breathstealer + seer | 231 | 55.0% | 1769 | 42.4% | +12.6 (+5.8 to +19.4) |
| poisoner + warden | 303 | 33.3% | 1697 | 45.7% | -12.4 (-18.2 to -6.6) |
| nightwatch + revenant | 410 | 53.4% | 1590 | 41.4% | +12.0 (+6.6 to +17.4) |
| demon + poisoner | 1030 | 38.2% | 970 | 49.9% | -11.7 (-16.1 to -7.4) |
| poisoner + registrar | 457 | 35.0% | 1543 | 46.5% | -11.5 (-16.5 to -6.4) |
| augur + breathstealer | 215 | 54.0% | 1785 | 42.6% | +11.3 (+4.3 to +18.4) |
| breathstealer + revenant | 350 | 53.1% | 1650 | 41.9% | +11.3 (+5.5 to +17.0) |
| revenant + scion | 295 | 34.6% | 1705 | 45.5% | -10.9 (-16.8 to -5.0) |
| gravedigger + nightwatch | 284 | 53.2% | 1716 | 42.3% | +10.9 (+4.6 to +17.1) |
| revenant + seer | 208 | 34.1% | 1792 | 45.0% | -10.8 (-17.7 to -4.0) |
| medium + nightwatch | 240 | 53.3% | 1760 | 42.6% | +10.8 (+4.1 to +17.5) |
| nightwatch + registrar | 310 | 52.9% | 1690 | 42.2% | +10.7 (+4.7 to +16.7) |
| nightwatch + scion | 406 | 52.0% | 1594 | 41.8% | +10.2 (+4.8 to +15.6) |

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|
| 10 | 10 NPCs, bot insight 1.0 | 1994 | 634 (31.8%) | 177 (8.9%) | 696 | 487 |

## Marked watch

- Games with Marked dealt: 1023; with an evil Marked claim: 305.
- (a) The real holder was never hanged: 274 of 305 games with an evil Marked claim; 895 of 1023 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 8 | +0.044 | 3 | 5 | 6 |
| Minion | 16 | +0.045 | 3 | 11 | 16 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (3994 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| lamplighter | 81 | 0.51 | 2.24 | – | +2.23 (5) | −0.29 (27) | 0.0% | 33.3% | 4 |
| dowser | 82294 | 0.43 | 4.03 | +0.43 (13362) | +0.34 (17417) | −0.36 (9833) | 43.4% | 34.5% | 14945 |
| martyr | 17732 | 0.43 | 5.31 | +1.46 (219) | +1.68 (1221) | −0.27 (3155) | 15.2% | 32.5% | 7253 |
| veteran | 3986 | 0.40 | 2.15 | +0.58 (319) | +0.66 (290) | −0.24 (505) | 52.4% | 39.9% | 1524 |
| gravedigger | 54764 | 0.39 | 5.52 | +0.26 (5222) | +0.20 (7163) | −0.25 (4843) | 42.2% | 40.1% | 26256 |
| archivist | 405203 | 0.33 | 7.29 | +0.56 (31457) | +0.46 (45926) | −0.24 (75601) | 40.7% | 34.8% | 98545 |
| augur | 11707 | 0.28 | 5.95 | +0.28 (1244) | +0.25 (1819) | −0.33 (1419) | 40.6% | 38.6% | 5097 |
| warden | 48 | 0.26 | 1.53 | +0.10 (11) | +0.09 (21) | – | 34.4% | 29.8% | 4 |
| chronicler | 39896 | 0.26 | 3.31 | +0.31 (3821) | +0.23 (4836) | −0.21 (3584) | 44.1% | 37.1% | 19149 |
| confessor | 88829 | 0.25 | 4.03 | +0.19 (13373) | +0.17 (27716) | −0.36 (8794) | 32.5% | 35.3% | 25062 |
| rumormonger | 410462 | 0.24 | 5.68 | +0.16 (82055) | +0.14 (128864) | −0.35 (25658) | 38.9% | 35.1% | 102098 |
| surveyor | 340540 | 0.24 | 5.60 | +0.25 (42008) | +0.22 (68110) | −0.20 (46628) | 38.1% | 35.1% | 85488 |
| monitor | 32145 | 0.24 | 4.06 | +0.20 (4431) | +0.14 (8954) | −0.24 (3575) | 33.1% | 35.2% | 8758 |
| secret_claim | 136793 | 0.23 | 5.93 | +1.05 (3152) | +0.70 (2486) | −0.13 (25215) | 55.9% | 39.4% | 53596 |
| magistrate | 31266 | 0.22 | 4.60 | +0.22 (3044) | +0.16 (5415) | −0.20 (3869) | 36.0% | 36.3% | 11521 |
| sighting | 10132 | 0.20 | 4.79 | +0.26 (1277) | +0.16 (2753) | −0.19 (1412) | 31.7% | 34.0% | 1013 |
| clerk | 282421 | 0.17 | 5.94 | +0.11 (51166) | +0.11 (93228) | −0.26 (22308) | 35.4% | 34.1% | 58729 |
| claim | 53295 | 0.16 | 5.94 | +0.18 (9279) | +0.13 (24080) | −0.17 (2079) | 27.8% | 35.3% | 15270 |
| refusal | 73 | 0.16 | 0.18 | +0.15 (33) | +0.17 (37) | – | 47.1% | 33.3% | 3 |
| nightwatch | 1442 | 0.15 | 1.94 | +0.16 (145) | +0.14 (324) | −0.15 (246) | 30.9% | 33.9% | 51 |
| coverage | 2 | 0.13 | 0.14 | – | – | −0.13 (2) | – | – | 0 |
| gift_hint | 37938 | 0.12 | 0.41 | +0.06 (7694) | +0.06 (15439) | −0.41 (2107) | 33.3% | 34.7% | 10900 |
| seer | 28781 | 0.12 | 2.04 | +0.11 (3703) | +0.12 (7199) | −0.10 (4221) | 34.0% | 34.3% | 4155 |
| registrar | 7625 | 0.11 | 3.33 | +0.14 (193) | +0.13 (398) | −0.10 (1510) | 32.7% | 33.7% | 2978 |
| trace | 104 | 0.11 | 0.46 | +0.11 (14) | +0.09 (33) | −0.05 (3) | 29.8% | 35.2% | 49 |
| executor | 7104 | 0.11 | 4.24 | +0.33 (19) | +0.13 (33) | −0.09 (1967) | 36.5% | 43.1% | 2227 |
| location | 44761 | 0.10 | 0.78 | +0.11 (10682) | +0.09 (7197) | −0.07 (5515) | 59.7% | 37.3% | 16353 |
| evening | 136482 | 0.10 | 1.15 | +0.10 (40426) | +0.09 (42046) | −0.08 (10865) | 49.0% | 35.7% | 36096 |
| alibi | 1 | 0.08 | 0.08 | – | – | −0.08 (1) | – | – | 0 |
| sexton | 146 | 0.08 | 0.08 | – | – | −0.08 (12) | – | – | 38 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| lamplighter | 81 | 0.51 | 2.24 | – | +2.23 (5) | −0.29 (27) | 0.0% | 33.3% | 4 |
| dowser | 49502 | 0.44 | 4.03 | +0.43 (7650) | +0.34 (11574) | −0.37 (5793) | 39.8% | 34.1% | 9195 |
| martyr | 8881 | 0.40 | 4.52 | +1.24 (101) | +1.52 (534) | −0.27 (1291) | 15.9% | 30.7% | 4300 |
| gravedigger | 38141 | 0.40 | 5.43 | +0.26 (3587) | +0.20 (4875) | −0.25 (2972) | 42.4% | 40.0% | 19056 |
| veteran | 2328 | 0.39 | 2.15 | +0.49 (161) | +0.65 (147) | −0.25 (255) | 52.3% | 44.6% | 1094 |
| archivist | 156580 | 0.33 | 7.29 | +0.57 (10325) | +0.46 (14856) | −0.24 (25665) | 41.0% | 34.7% | 53437 |
| augur | 6653 | 0.29 | 5.95 | +0.31 (621) | +0.26 (878) | −0.38 (740) | 41.4% | 39.6% | 3371 |
| chronicler | 22811 | 0.27 | 3.28 | +0.34 (1851) | +0.23 (2505) | −0.22 (1836) | 42.5% | 36.4% | 12099 |
| warden | 48 | 0.26 | 1.53 | +0.10 (11) | +0.09 (21) | – | 34.4% | 29.8% | 4 |
| confessor | 62137 | 0.25 | 4.03 | +0.19 (8897) | +0.17 (20363) | −0.37 (6299) | 30.4% | 35.1% | 17454 |
| rumormonger | 157584 | 0.25 | 5.60 | +0.16 (26518) | +0.14 (41568) | −0.34 (8900) | 38.9% | 35.1% | 55402 |
| surveyor | 130886 | 0.24 | 5.36 | +0.26 (13526) | +0.22 (21735) | −0.20 (15749) | 38.4% | 35.4% | 46233 |
| secret_claim | 66900 | 0.24 | 5.91 | +1.00 (1283) | +0.72 (1011) | −0.13 (10546) | 55.9% | 41.8% | 31774 |
| monitor | 24705 | 0.23 | 4.06 | +0.19 (3473) | +0.14 (7210) | −0.26 (2718) | 32.5% | 35.0% | 6458 |
| magistrate | 23150 | 0.22 | 4.60 | +0.23 (2165) | +0.16 (4213) | −0.21 (2845) | 33.9% | 36.1% | 8598 |
| sighting | 9593 | 0.20 | 4.79 | +0.26 (1206) | +0.15 (2603) | −0.19 (1327) | 31.7% | 34.0% | 954 |
| clerk | 99029 | 0.18 | 5.93 | +0.12 (15147) | +0.11 (28133) | −0.27 (7179) | 35.0% | 33.7% | 29234 |
| claim | 22665 | 0.17 | 5.93 | +0.20 (3214) | +0.13 (8920) | −0.19 (788) | 26.5% | 35.0% | 8580 |
| refusal | 73 | 0.16 | 0.18 | +0.15 (33) | +0.17 (37) | – | 47.1% | 33.3% | 3 |
| nightwatch | 1361 | 0.14 | 1.94 | +0.15 (134) | +0.13 (296) | −0.14 (226) | 31.2% | 34.0% | 49 |
| coverage | 2 | 0.13 | 0.14 | – | – | −0.13 (2) | – | – | 0 |
| executor | 3516 | 0.12 | 4.24 | +0.36 (17) | +0.14 (23) | −0.09 (982) | 42.5% | 46.4% | 1263 |
| registrar | 4856 | 0.12 | 3.33 | +0.15 (141) | +0.13 (281) | −0.09 (1320) | 33.4% | 34.1% | 1677 |
| gift_hint | 15885 | 0.12 | 0.41 | +0.07 (2699) | +0.06 (5857) | −0.41 (686) | 31.5% | 33.7% | 6131 |
| seer | 21028 | 0.11 | 2.04 | +0.12 (2650) | +0.12 (5087) | −0.10 (3308) | 34.3% | 34.0% | 2650 |
| trace | 99 | 0.11 | 0.46 | +0.11 (13) | +0.09 (32) | −0.05 (3) | 28.9% | 34.9% | 46 |
| location | 23666 | 0.11 | 0.78 | +0.11 (4538) | +0.09 (3490) | −0.07 (2603) | 56.5% | 38.0% | 10623 |
| evening | 68643 | 0.10 | 1.15 | +0.11 (14162) | +0.09 (20510) | −0.08 (5842) | 40.8% | 36.2% | 24717 |
| alibi | 1 | 0.08 | 0.08 | – | – | −0.08 (1) | – | – | 0 |
| sexton | 92 | 0.08 | 0.08 | – | – | −0.08 (8) | – | – | 32 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil |
|---|---|---|---|---|---|---|
| rumormonger | 41.3% / 35.0% (55034) | – | 29.0% / 35.5% (13052) | – | 19.1% of 24417 | 43.8% of 9679 |
| archivist | 44.1% / 34.2% (16882) | 1.2% / 38.1% (742) | 37.9% / 35.6% (7557) | – | 31.0% of 52680 | 35.0% of 22856 |
| surveyor | 47.6% / 36.0% (22933) | 24.4% / 33.3% (1099) | 20.8% / 34.3% (11229) | – | 26.9% of 33951 | 42.4% of 14281 |
| clerk | 41.6% / 33.9% (27948) | 40.0% / 33.7% (1294) | 21.5% / 33.4% (14038) | – | 14.4% of 18376 | 59.6% of 7362 |
| evening | 38.7% / 35.8% (31470) | 41.2% / 38.2% (1135) | 96.6% / 53.9% (59) | 72.4% / 40.6% (2008) | 62.5% of 7856 | 100.0% of 15 |
| secret_claim | 0.0% / 28.0% (1008) | – | 99.8% / 52.6% (1286) | – | 41.8% of 7536 | 29.2% of 25296 |
| confessor | 41.9% / 34.9% (13120) | 36.1% / 36.1% (634) | 20.4% / 35.2% (15506) | – | 25.4% of 9615 | 72.6% of 4835 |
| dowser | 48.4% / 34.3% (12095) | 28.0% / 35.6% (715) | 25.0% / 33.7% (6414) | – | 23.0% of 14802 | 37.1% of 5194 |
| gravedigger | 43.4% / 44.4% (3785) | 29.2% / 29.9% (411) | 42.8% / 37.1% (4266) | – | 28.6% of 5976 | 26.8% of 4517 |
| monitor | 37.6% / 35.1% (5513) | 43.0% / 39.2% (200) | 26.4% / 34.6% (4970) | – | 29.7% of 4228 | 44.6% of 3165 |
| location | 50.4% / 37.1% (5592) | 51.0% / 39.4% (194) | 100.0% / 54.3% (32) | 71.9% / 39.8% (2210) | 49.8% of 3564 | – |
| magistrate | 45.3% / 37.3% (2858) | 31.7% / 38.3% (199) | 24.3% / 35.0% (3321) | – | 28.3% of 5331 | 46.7% of 2720 |
| chronicler | 45.3% / 35.8% (2830) | – | 37.2% / 37.4% (1526) | – | 24.2% of 3751 | 35.7% of 2605 |
| claim | 0.0% / 31.7% (8921) | – | 100.0% / 44.0% (3213) | – | 5.2% of 347 | 48.0% of 1603 |
| seer | 34.0% / 34.4% (5406) | 29.2% / 33.4% (240) | 35.4% / 33.1% (2091) | – | 31.0% of 5856 | 31.0% of 4452 |
| gift_hint | 40.8% / 36.7% (2834) | 52.2% / 43.1% (69) | 26.6% / 32.0% (5653) | – | 0.0% of 490 | 100.0% of 686 |
| sighting | 23.0% / 33.7% (2982) | 14.3% / 34.7% (56) | 66.4% / 34.9% (766) | 60.0% / 38.8% (5) | 26.6% of 3242 | 28.7% of 1500 |
| martyr | 0.0% / 26.7% (503) | 0.0% / 32.7% (31) | 100.0% / 49.7% (101) | – | 31.9% of 3238 | 34.9% of 562 |
| augur | 42.3% / 38.2% (743) | 40.0% / 42.4% (25) | 40.6% / 41.0% (731) | – | 35.0% of 868 | 47.8% of 872 |
| registrar | 39.9% / 32.6% (208) | 51.7% / 41.7% (29) | 23.2% / 34.6% (185) | – | 0.7% of 1338 | 97.5% of 1343 |
| executor | 52.6% / 55.3% (19) | 100.0% / 100.0% (1) | 30.0% / 35.2% (20) | – | 0.8% of 1163 | 98.3% of 990 |
| veteran | 52.1% / 44.4% (307) | – | 100.0% / 100.0% (1) | – | 27.5% of 926 | – |
| psychologist | – | – | – | – | 0.0% of 591 | 100.0% of 997 |
| nightwatch | 33.8% / 34.1% (373) | 5.6% / 32.9% (18) | 17.9% / 33.2% (39) | – | 21.0% of 705 | 66.7% of 90 |
| context | 80.0% / 37.3% (5) | 100.0% / 40.0% (1) | 100.0% / 50.0% (2) | 87.5% / 35.8% (8) | 100.0% of 9 | 100.0% of 1 |
| trace | – | – | – | 28.9% / 34.9% (45) | – | – |
| sexton | – | – | – | – | 0.0% of 52 | 100.0% of 8 |
| lamplighter | 0.0% / 33.3% (5) | – | – | – | 37.5% of 40 | – |
| refusal | 0.0% / 33.3% (37) | – | 100.0% / 33.3% (33) | – | – | – |
| warden | 34.4% / 29.8% (32) | – | – | – | 0.0% of 12 | – |
| coverage | – | – | – | – | – | – |
| alibi | – | – | – | – | 100.0% of 1 | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibi+lamplighterx3+nightwatchx6+sightingx9 | 18 | 3.12 | 7.55 | – | – | −3.32 (4) | – | – | 13 |
| item:alibix4+lamplighterx2+nightwatchx3+refusal+sightingx13+trace | 18 | 2.84 | 4.64 | – | – | −3.58 (2) | – | – | 13 |
| core:alibi+chronicler+confessorx4+monitorx4+nightwatchx3+rumormonger+sightingx7+surveyor | 17 | 2.80 | 6.89 | +3.80 (2) | +1.18 (1) | – | 66.7% | 77.8% | 14 |
| item:alibix2+nightwatchx4+sightingx9+warden | 18 | 2.72 | 5.14 | +3.97 (3) | – | −3.07 (2) | 100.0% | 46.7% | 7 |
| item:alibi+lamplighterx3+nightwatchx4+sightingx10 | 18 | 2.59 | 5.08 | +3.40 (3) | +2.52 (1) | −3.06 (1) | 75.0% | 42.5% | 7 |
| item:alibix4+nightwatchx4+refusalx6+sightingx8 | 16 | 2.58 | 4.33 | +4.07 (2) | – | – | 100.0% | 33.3% | 10 |
| item:alibix4+coverage+lamplighterx6+nightwatchx3+sightingx7+trace | 18 | 2.56 | 5.33 | – | – | – | – | – | 16 |
| core:archivist+clerk+confessorx2+dowserx2+executorx2+gravedigger+lamplighterx5+nightwatchx4+rumormonger+sightingx7 | 18 | 2.40 | 7.62 | +2.84 (2) | +2.69 (1) | −4.10 (2) | 66.7% | 77.8% | 13 |
| item:alibix5+lamplighterx3+nightwatchx3+sightingx3 | 18 | 2.34 | 4.94 | – | – | – | – | – | 10 |
| item:alibix3+lamplighterx3+nightwatchx4+sightingx3 | 18 | 2.29 | 5.01 | – | – | −1.31 (6) | – | – | 10 |
| core:archivist+chronicler+clerk+confessorx3+magistratex2+rumormonger+secret_claimx2+seerx3 | 18 | 2.28 | 4.88 | +1.61 (1) | – | −0.19 (1) | 100.0% | 20.0% | 8 |
| item:alibix7+lamplighterx4+sightingx10+trace | 18 | 2.26 | 4.17 | +3.46 (2) | – | – | 100.0% | 33.3% | 12 |
| item:nightwatchx3+sightingx12 | 45 | 2.25 | 5.22 | +3.26 (2) | +0.14 (1) | −2.54 (5) | 66.7% | 40.0% | 28 |
| item:alibi+lamplighterx4+nightwatchx4+refusalx2+sightingx8+trace | 18 | 2.21 | 5.25 | – | +2.30 (3) | −3.74 (2) | 0.0% | 25.0% | 10 |
| item:alibi+lamplighterx3+nightwatchx4+sightingx5 | 27 | 2.20 | 5.27 | +3.62 (1) | +0.77 (1) | −0.53 (1) | 50.0% | 50.0% | 17 |
| item:coverage+nightwatchx4+refusal+sightingx3+tracex2 | 17 | 2.19 | 4.77 | – | +2.06 (2) | −2.92 (2) | 0.0% | 33.3% | 11 |
| item:alibi+lamplighterx5+nightwatchx5+refusalx2+sightingx9+trace | 18 | 2.19 | 5.02 | – | +1.05 (2) | −3.97 (2) | 0.0% | 33.3% | 12 |
| item:alibix2+lamplighterx2+nightwatchx3+refusalx2+sightingx9+trace | 18 | 2.18 | 4.51 | – | – | – | – | – | 12 |
| item:alibix4+lamplighterx4+nightwatchx3+refusalx2+sightingx13+trace | 17 | 2.15 | 4.77 | – | +1.89 (1) | −1.50 (1) | 0.0% | 33.3% | 10 |
| item:alibi+lamplighterx2+nightwatchx3+refusalx2+sightingx5+trace | 18 | 2.15 | 4.68 | +3.87 (2) | – | – | 100.0% | 20.0% | 8 |
| item:alibix3+lamplighterx3+nightwatchx3+refusalx2+sightingx11+trace | 18 | 2.15 | 5.00 | +3.79 (1) | +1.67 (2) | −0.83 (3) | 33.3% | 40.0% | 8 |
| item:alibi+lamplighterx2+nightwatchx4+sightingx3+trace | 18 | 2.13 | 7.66 | +2.02 (1) | – | −1.65 (5) | 100.0% | 75.0% | 10 |
| item:alibix4+coverage+lamplighterx5+nightwatchx3+sightingx5+trace | 18 | 2.13 | 4.72 | +4.45 (2) | +1.29 (1) | – | 66.7% | 33.3% | 12 |
| item:alibix2+lamplighterx2+nightwatchx4+sightingx11+trace | 16 | 2.11 | 4.77 | – | +0.25 (2) | −2.37 (4) | 0.0% | 50.0% | 8 |
| core:archivist+confessorx2+dowserx5+psychologistx2+registrar+rumormonger+surveyor | 18 | 2.10 | 4.83 | – | – | – | – | – | 10 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| player:archivist+claim+location | 14 | 0.87 | 1.89 | – | – | – | – | – | 8 |
| player:alibi+claim+contextx2+locationx2+refusal | 20 | 0.66 | 1.19 | – | – | −0.05 (2) | – | – | 11 |
| npc:archivist+confessor+lamplighterx2+monitor+nightwatchx2+surveyor | 25 | 0.63 | 1.52 | +0.64 (2) | +0.51 (8) | −0.90 (3) | 20.0% | 29.4% | 9 |
| player:alibi+claim+coverage+refusal | 14 | 0.60 | 0.66 | – | – | – | – | – | 14 |
| npc:archivist+augur+monitorx2 | 21 | 0.59 | 3.07 | – | +0.26 (2) | −0.10 (1) | 0.0% | 16.7% | 11 |
| npc:magistrate+monitorx2+registrar | 25 | 0.57 | 3.23 | – | +0.49 (8) | −0.26 (3) | 0.0% | 25.0% | 13 |
| player:alibi+claim+sighting | 19 | 0.57 | 1.36 | +0.06 (3) | – | – | 100.0% | 61.1% | 16 |
| player:alibi+archivist+claim+contextx3+eveningx2+location+refusal+trace | 19 | 0.56 | 2.06 | – | +0.06 (1) | – | 0.0% | 0.0% | 15 |
| player:archivist+claim | 101 | 0.56 | 2.29 | +0.13 (4) | +0.26 (1) | −0.07 (17) | 80.0% | 31.3% | 51 |
| player:alibi+claim+context+coverage+location+refusalx2 | 15 | 0.52 | 0.64 | – | – | – | – | – | 15 |
| player:alibi+claim+contextx3+location+trace | 20 | 0.52 | 0.86 | – | – | −0.05 (1) | – | – | 18 |
| player:archivist+contextx7+coverage+eveningx2+locationx8+refusal | 10 | 0.47 | 1.51 | +0.18 (4) | – | – | 100.0% | 41.7% | 6 |
| player:claim+nightwatch+sightingx2 | 12 | 0.47 | 1.23 | – | – | −0.05 (1) | – | – | 8 |
| npc:confessor+monitor+rumormonger | 18 | 0.46 | 1.34 | +0.87 (4) | +0.18 (1) | −0.19 (2) | 80.0% | 60.0% | 8 |
| npc:confessor+magistratex2+registrarx4+sighting | 12 | 0.46 | 1.69 | – | +0.19 (2) | −0.82 (4) | 0.0% | 75.0% | 6 |
| npc:chronicler+dowser+registrar+trace | 13 | 0.46 | 1.93 | +1.91 (2) | – | −0.09 (2) | 100.0% | 87.5% | 8 |
| npc:claim+dowser+magistratex2+registrar | 22 | 0.45 | 2.75 | +1.35 (4) | – | −0.35 (2) | 100.0% | 62.5% | 12 |
| npc:archivist+chronicler+clerk+confessor+evening+nightwatch+registrar | 14 | 0.45 | 1.18 | +0.90 (3) | – | – | 100.0% | 50.0% | 8 |
| npc:archivist+confessor+gravedigger+registrar | 14 | 0.44 | 2.29 | +0.89 (4) | – | −0.34 (1) | 100.0% | 63.3% | 7 |
| npc:alibi+claim+clerk+location+refusal+trace | 10 | 0.44 | 2.85 | – | +0.07 (1) | – | 0.0% | 0.0% | 7 |
| npc:archivist+confessor+nightwatchx2 | 59 | 0.44 | 1.88 | +0.78 (18) | +0.06 (1) | −0.18 (1) | 94.7% | 60.0% | 24 |
| player:archivist+claim+contextx5+evening+locationx6 | 20 | 0.44 | 1.60 | +0.09 (3) | +0.08 (4) | – | 42.9% | 38.1% | 11 |
| npc:claimx2+clerk+confessor+lamplighterx2+nightwatchx2+registrar+seer+sightingx2 | 51 | 0.44 | 2.40 | +0.55 (2) | +0.60 (9) | −0.32 (14) | 18.2% | 45.5% | 13 |
| npc:augurx2+confessor+nightwatchx2+registrar+surveyor | 108 | 0.44 | 2.53 | +1.32 (14) | +0.11 (14) | −0.32 (13) | 50.0% | 33.8% | 33 |
| npc:chronicler+confessorx3+dowser+registrarx4+rumormonger+surveyor | 19 | 0.43 | 1.59 | +0.52 (4) | – | −1.17 (2) | 100.0% | 80.0% | 11 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 6 — seeds 100588 (timeout), 100411 (timeout), 101668 (timeout), 101197 (timeout), 100183 (timeout), 100190 (timeout)
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 321.6 | 675.8 | 1690.8 |
| 10 NPCs, passive | 103.1 | 248.0 | 1141.4 |

Slowest seeds: 101836 (10 NPCs bot, 1691 s), 100741 (10 NPCs bot, 1665 s), 100724 (10 NPCs bot, 1644 s), 100548 (10 NPCs bot, 1637 s), 100194 (10 NPCs bot, 1637 s), 100437 (10 NPCs bot, 1566 s), 101797 (10 NPCs bot, 1546 s), 101822 (10 NPCs bot, 1520 s), 101956 (10 NPCs bot, 1467 s), 100795 (10 NPCs bot, 1393 s), 101175 (10 NPCs bot, 1386 s), 101586 (10 NPCs bot, 1373 s), 101800 (10 NPCs bot, 1368 s), 101209 (10 NPCs bot, 1340 s), 101366 (10 NPCs bot, 1319 s), 101770 (10 NPCs bot, 1311 s), 101691 (10 NPCs bot, 1304 s), 101182 (10 NPCs bot, 1293 s), 100814 (10 NPCs bot, 1289 s), 101124 (10 NPCs bot, 1263 s)

