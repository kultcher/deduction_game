# Balance sweep report

Records: 3546 games, 2 failed, 1 stuck (left out of the rates). Commit(s): `ce24b7e77e`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 1881 | 56.5% (54.2%–58.7%) | 4.39 | 0.91 | 1.90 | 2.42 | 8.9% | 0.21 |
| 10 NPCs, passive | 1665 | 32.4% (30.2%–34.7%) | 4.76 | 1.31 | 1.37 | 2.66 | 3.8% | 0.25 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 9.93 | 11.1% | 26.2% | 4.03 | 12.4% | 11.9% | 10.1% |
| 10 NPCs, passive | 11.32 | 9.5% | 36.4% | 5.11 | 23.0% | 22.8% | 19.8% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=1881)

- The Demon's host was executed.: 1062 (56.5%)
- Only two townsfolk remain and the Demon still walks among them.: 575 (30.6%)
- No good soul remains.: 244 (13.0%)
- Demon evidence on the board: 99.7% of games; good win rate 56.3% of 1875
- Demon evidence reachable: 77.9% of games; good win rate 55.9% of 1465
- Neither: 0.2% of games; good win rate 100.0% of 3
- Deal fallback (guarantees or night-walker band not met): 0 games

**10 NPCs, passive** (n=1665)

- No good soul remains.: 587 (35.3%)
- The Demon's host was executed.: 540 (32.4%)
- Only two townsfolk remain and the Demon still walks among them.: 537 (32.3%)
- Time ran out: the Demon survived 8 days.: 1 (0.1%)
- Demon evidence on the board: 77.7% of games; good win rate 36.1% of 1293
- Demon evidence reachable: 100.0% of games; good win rate 32.4% of 1665
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, bot insight 1.0

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| psychologist | 281 | 51.2% | 1600 | 57.4% | -6.1 (-12.5 to +0.2) |
| nightwatch | 695 | 60.0% | 1186 | 54.4% | +5.6 (+1.0 to +10.2) **\*** |
| veteran | 316 | 51.9% | 1565 | 57.4% | -5.5 (-11.5 to +0.5) |
| lamplighter | 665 | 59.5% | 1216 | 54.8% | +4.8 (+0.1 to +9.4) **\*** |
| monitor | 290 | 60.3% | 1591 | 55.8% | +4.6 (-1.5 to +10.7) |
| executor | 294 | 53.1% | 1587 | 57.1% | -4.0 (-10.2 to +2.2) |
| rumormonger | 1093 | 54.8% | 788 | 58.8% | -4.0 (-8.5 to +0.6) |
| martyr | 312 | 53.5% | 1569 | 57.0% | -3.5 (-9.6 to +2.5) |
| archivist | 1070 | 57.8% | 811 | 54.7% | +3.0 (-1.5 to +7.5) |
| augur | 399 | 58.6% | 1482 | 55.9% | +2.8 (-2.7 to +8.2) |
| clerk | 1078 | 57.5% | 803 | 55.0% | +2.5 (-2.1 to +7.0) |
| registrar | 717 | 55.4% | 1164 | 57.1% | -1.8 (-6.4 to +2.9) |
| warden | 694 | 55.6% | 1187 | 57.0% | -1.3 (-6.0 to +3.3) |
| surveyor | 1093 | 56.0% | 788 | 57.1% | -1.1 (-5.7 to +3.4) |
| gravedigger | 701 | 55.8% | 1180 | 56.9% | -1.1 (-5.7 to +3.6) |
| medium | 658 | 55.8% | 1223 | 56.8% | -1.1 (-5.8 to +3.6) |
| sexton | 302 | 57.0% | 1579 | 56.4% | +0.6 (-5.5 to +6.7) |
| chronicler | 297 | 56.9% | 1584 | 56.4% | +0.5 (-5.6 to +6.7) |
| magistrate | 301 | 56.1% | 1580 | 56.5% | -0.4 (-6.5 to +5.7) |
| confessor | 728 | 56.6% | 1153 | 56.4% | +0.2 (-4.4 to +4.8) |
| dowser | 748 | 56.6% | 1133 | 56.4% | +0.2 (-4.4 to +4.7) |
| seer | 435 | 56.6% | 1446 | 56.4% | +0.1 (-5.2 to +5.4) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| poisoner | 1462 | 57.3% | 419 | 53.5% | +3.9 (-1.5 to +9.3) |
| scion | 1126 | 55.6% | 755 | 57.7% | -2.2 (-6.7 to +2.4) |
| revenant | 1174 | 56.2% | 707 | 56.9% | -0.6 (-5.3 to +4.0) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 474 | 48.3% | 1407 | 59.2% | -10.9 (-16.1 to -5.7) **\*** |
| unrequited | 461 | 62.3% | 1420 | 54.6% | +7.7 (+2.6 to +12.8) **\*** |
| ill_omened | 466 | 58.8% | 1415 | 55.7% | +3.1 (-2.1 to +8.3) |
| marked | 480 | 56.7% | 1401 | 56.4% | +0.3 (-4.9 to +5.4) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 5 night-walkers | 200 | 67.5% | 1681 | 55.1% | +12.4 (+5.4 to +19.3) **\*** |
| 3 night-walkers | 941 | 53.7% | 940 | 59.3% | -5.6 (-10.1 to -1.1) **\*** |
| 4 night-walkers | 740 | 57.0% | 1141 | 56.1% | +0.9 (-3.6 to +5.5) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 1093 | 3.5 | 9.6% | 16.8% | 95.4% |
| surveyor | 1093 | 3.5 | 10.3% | 12.6% | 96.5% |
| clerk | 1078 | 3.5 | 7.6% | 17.5% | 96.7% |
| archivist | 1070 | 2.9 | 18.8% | 15.1% | 95.6% |
| dowser | 748 | 2.0 | 57.8% | 5.6% | 91.7% |
| confessor | 728 | 2.5 | 35.6% | 14.1% | 90.8% |
| registrar | 717 | 2.6 | 31.4% | 11.2% | 90.7% |
| gravedigger | 701 | 2.4 | 37.1% | 12.1% | 91.6% |
| nightwatch | 695 | 2.1 | 49.6% | 6.8% | 90.9% |
| warden | 694 | 2.6 | 32.6% | 14.0% | 88.9% |
| lamplighter | 665 | 2.8 | 19.8% | 9.8% | 92.0% |
| medium | 658 | 2.8 | 23.3% | 12.5% | 89.5% |
| seer | 435 | 2.4 | 40.2% | 6.4% | 90.1% |
| augur | 399 | 2.5 | 32.3% | 6.0% | 87.7% |
| veteran | 316 | 3.7 | 6.0% | 21.8% | 91.8% |
| martyr | 312 | 2.8 | 12.8% | 13.1% | 92.3% |
| sexton | 302 | 2.9 | 22.2% | 15.9% | 79.8% |
| magistrate | 301 | 2.6 | 32.2% | 8.3% | 88.7% |
| chronicler | 297 | 3.2 | 10.4% | 11.8% | 82.5% |
| executor | 294 | 2.9 | 23.8% | 12.9% | 90.1% |
| monitor | 290 | 2.9 | 19.3% | 10.3% | 90.0% |
| psychologist | 281 | 2.9 | 19.9% | 10.7% | 88.6% |

**Evil bluffs claimed**

| Bluff | Times claimed | Contested | Bluffer executed |
|---|---|---|---|
| surveyor | 393 | 6.4% | 63.9% |
| clerk | 365 | 4.7% | 66.8% |
| archivist | 360 | 2.2% | 63.3% |
| rumormonger | 356 | 3.7% | 66.0% |
| medium | 355 | 1.4% | 68.2% |
| gravedigger | 351 | 0.3% | 64.1% |
| nightwatch | 350 | 0.6% | 60.3% |
| lamplighter | 347 | 0.9% | 67.7% |
| registrar | 346 | 0.6% | 76.0% |
| dowser | 341 | 1.2% | 60.7% |
| confessor | 311 | 0.3% | 65.6% |
| augur | 228 | 0.9% | 34.6% |
| monitor | 226 | 0.0% | 51.8% |
| seer | 216 | 0.9% | 58.3% |
| psychologist | 212 | 1.4% | 56.1% |
| chronicler | 197 | 0.0% | 62.4% |
| executor | 192 | 0.5% | 59.4% |
| magistrate | 180 | 0.0% | 63.9% |
| warden | 67 | 0.0% | 64.2% |
| sexton | 53 | 1.9% | 50.9% |
| martyr | 49 | 6.1% | 71.4% |
| veteran | 42 | 2.4% | 61.9% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

### 10 NPCs, passive

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 617 | 43.3% | 1048 | 26.0% | +17.2 (+12.5 to +22.0) **\*** |
| dowser | 669 | 38.9% | 996 | 28.1% | +10.8 (+6.1 to +15.4) **\*** |
| psychologist | 242 | 25.2% | 1423 | 33.7% | -8.5 (-14.5 to -2.5) **\*** |
| registrar | 638 | 28.4% | 1027 | 35.0% | -6.6 (-11.1 to -2.0) **\*** |
| veteran | 278 | 27.0% | 1387 | 33.5% | -6.5 (-12.3 to -0.8) **\*** |
| archivist | 959 | 35.0% | 706 | 28.9% | +6.1 (+1.6 to +10.6) **\*** |
| warden | 602 | 28.7% | 1063 | 34.5% | -5.8 (-10.4 to -1.2) **\*** |
| martyr | 274 | 27.7% | 1391 | 33.4% | -5.6 (-11.5 to +0.2) |
| gravedigger | 626 | 29.4% | 1039 | 34.3% | -4.9 (-9.5 to -0.3) **\*** |
| lamplighter | 586 | 35.2% | 1079 | 31.0% | +4.2 (-0.6 to +8.9) |
| magistrate | 268 | 29.5% | 1397 | 33.0% | -3.5 (-9.5 to +2.5) |
| executor | 257 | 29.6% | 1408 | 33.0% | -3.4 (-9.5 to +2.7) |
| surveyor | 979 | 31.1% | 686 | 34.4% | -3.4 (-7.9 to +1.2) |
| rumormonger | 958 | 31.2% | 707 | 34.1% | -2.9 (-7.4 to +1.7) |
| augur | 349 | 34.4% | 1316 | 31.9% | +2.5 (-3.1 to +8.1) |
| medium | 582 | 30.9% | 1083 | 33.2% | -2.3 (-7.0 to +2.4) |
| sexton | 256 | 34.4% | 1409 | 32.1% | +2.3 (-4.0 to +8.6) |
| chronicler | 263 | 33.8% | 1402 | 32.2% | +1.7 (-4.5 to +7.9) |
| confessor | 648 | 31.6% | 1017 | 32.9% | -1.3 (-5.9 to +3.3) |
| monitor | 258 | 33.3% | 1407 | 32.3% | +1.1 (-5.2 to +7.3) |
| seer | 395 | 31.6% | 1270 | 32.7% | -1.0 (-6.3 to +4.2) |
| clerk | 951 | 32.6% | 714 | 32.2% | +0.4 (-4.2 to +4.9) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| scion | 1000 | 33.9% | 665 | 30.2% | +3.7 (-0.9 to +8.2) |
| revenant | 1038 | 31.4% | 627 | 34.1% | -2.7 (-7.4 to +1.9) |
| poisoner | 1292 | 32.1% | 373 | 33.5% | -1.4 (-6.8 to +4.0) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| unrequited | 408 | 36.8% | 1257 | 31.0% | +5.7 (+0.4 to +11.1) **\*** |
| marked | 417 | 29.7% | 1248 | 33.3% | -3.6 (-8.7 to +1.5) |
| delusional | 441 | 30.2% | 1224 | 33.3% | -3.1 (-8.1 to +1.9) |
| ill_omened | 399 | 33.3% | 1266 | 32.1% | +1.2 (-4.1 to +6.5) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 3 night-walkers | 838 | 28.2% | 827 | 36.8% | -8.6 (-13.1 to -4.1) **\*** |
| 4 night-walkers | 657 | 36.8% | 1008 | 29.6% | +7.3 (+2.6 to +11.9) **\*** |
| 5 night-walkers | 170 | 36.5% | 1495 | 32.0% | +4.5 (-3.1 to +12.1) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| surveyor | 979 | 4.0 | 9.4% | 22.9% | 97.3% |
| archivist | 959 | 3.3 | 19.1% | 22.8% | 96.4% |
| rumormonger | 958 | 3.8 | 10.1% | 24.7% | 96.6% |
| clerk | 951 | 3.8 | 9.3% | 28.3% | 97.3% |
| dowser | 669 | 2.0 | 64.0% | 5.4% | 92.2% |
| confessor | 648 | 2.5 | 39.0% | 17.7% | 93.4% |
| registrar | 638 | 2.7 | 34.0% | 14.7% | 91.2% |
| gravedigger | 626 | 2.5 | 40.3% | 15.8% | 91.2% |
| nightwatch | 617 | 2.1 | 56.7% | 4.4% | 92.7% |
| warden | 602 | 2.7 | 32.6% | 18.6% | 92.2% |
| lamplighter | 586 | 3.1 | 23.7% | 13.8% | 91.5% |
| medium | 582 | 3.0 | 24.2% | 15.3% | 91.8% |
| seer | 395 | 2.4 | 41.3% | 11.4% | 90.9% |
| augur | 349 | 2.6 | 35.2% | 8.3% | 90.5% |
| veteran | 278 | 4.2 | 4.3% | 33.1% | 94.2% |
| martyr | 274 | 3.4 | 9.9% | 20.4% | 93.4% |
| magistrate | 268 | 2.7 | 31.0% | 13.1% | 93.3% |
| chronicler | 263 | 3.4 | 11.8% | 15.6% | 86.3% |
| monitor | 258 | 2.9 | 27.5% | 14.3% | 91.5% |
| executor | 257 | 3.2 | 21.8% | 18.7% | 91.1% |
| sexton | 256 | 3.5 | 14.1% | 29.7% | 87.9% |
| psychologist | 242 | 3.3 | 18.6% | 18.2% | 89.3% |

**Evil bluffs claimed**

| Bluff | Times claimed | Contested | Bluffer executed |
|---|---|---|---|
| clerk | 331 | 4.8% | 44.7% |
| surveyor | 327 | 4.0% | 48.9% |
| gravedigger | 325 | 0.6% | 49.5% |
| archivist | 323 | 4.6% | 45.5% |
| nightwatch | 322 | 0.9% | 30.4% |
| rumormonger | 322 | 4.0% | 46.3% |
| medium | 319 | 0.3% | 49.8% |
| dowser | 313 | 0.3% | 38.3% |
| lamplighter | 304 | 0.7% | 53.9% |
| registrar | 303 | 0.7% | 60.4% |
| confessor | 271 | 0.7% | 41.3% |
| monitor | 209 | 1.0% | 35.4% |
| augur | 206 | 1.0% | 31.6% |
| psychologist | 196 | 0.0% | 38.8% |
| seer | 180 | 0.0% | 47.8% |
| executor | 172 | 0.6% | 39.0% |
| chronicler | 169 | 0.0% | 47.9% |
| magistrate | 164 | 1.2% | 47.0% |
| warden | 62 | 4.8% | 61.3% |
| martyr | 44 | 2.3% | 52.3% |
| sexton | 43 | 0.0% | 32.6% |
| veteran | 35 | 0.0% | 31.4% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| dowser + nightwatch | 243 | 48.6% | 1422 | 29.7% | +18.9 (+12.2 to +25.6) |
| archivist + nightwatch | 358 | 47.2% | 1307 | 28.4% | +18.8 (+13.1 to +24.5) |
| demon + nightwatch | 617 | 43.3% | 1048 | 26.0% | +17.2 (+12.5 to +22.0) |
| nightwatch + scion | 396 | 44.7% | 1269 | 28.6% | +16.1 (+10.6 to +21.6) |
| clerk + nightwatch | 357 | 44.3% | 1308 | 29.2% | +15.1 (+9.3 to +20.8) |
| nightwatch + revenant | 403 | 43.7% | 1262 | 28.8% | +14.8 (+9.4 to +20.3) |
| gravedigger + nightwatch | 206 | 45.1% | 1459 | 30.6% | +14.5 (+7.3 to +21.7) |
| dowser + scion | 389 | 43.4% | 1276 | 29.1% | +14.4 (+8.8 to +19.9) |
| nightwatch + rumormonger | 341 | 42.5% | 1324 | 29.8% | +12.7 (+6.9 to +18.5) |
| nightwatch + poisoner | 435 | 41.6% | 1230 | 29.2% | +12.4 (+7.1 to +17.7) |
| archivist + dowser | 380 | 41.1% | 1285 | 29.9% | +11.2 (+5.6 to +16.7) |
| demon + dowser | 669 | 38.9% | 996 | 28.1% | +10.8 (+6.1 to +15.4) |
| registrar + warden | 224 | 23.7% | 1441 | 33.8% | -10.1 (-16.2 to -4.1) |

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|
| 10 | 10 NPCs, bot insight 1.0 | 1546 | 507 (32.8%) | 143 (9.2%) | 361 | 535 |

## Marked watch

- Games with Marked dealt: 897; with an evil Marked claim: 298.
- (a) The real holder was never hanged: 261 of 298 games with an evil Marked claim; 762 of 897 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 7 | -0.014 | 3 | 4 | 5 |
| Minion | 19 | +0.093 | 7 | 12 | 16 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (3546 games recorded). Positive leans push toward evil; evil precision is the share of positive leans targeting true evil.

### Single-evidence kinds

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Evil precision (+ leans) |
|---|---|---|---|---|---|---|
| lamplighter | 9 | 0.47 | 2.03 | – | +2.03 (1) | 0.0% |
| warden | 1 | 0.44 | 0.44 | – | – | – |
| dowser | 81950 | 0.42 | 4.05 | +0.48 (17198) | +0.36 (19908) | 46.3% |
| martyr | 15896 | 0.41 | 5.46 | +1.12 (959) | +1.25 (1558) | 38.1% |
| gravedigger | 53764 | 0.40 | 5.48 | +0.70 (10066) | +0.26 (13336) | 43.0% |
| veteran | 5501 | 0.39 | 2.25 | +0.71 (876) | +0.56 (663) | 56.9% |
| archivist | 367158 | 0.35 | 8.07 | +0.69 (43305) | +0.56 (58432) | 42.6% |
| augur | 12643 | 0.27 | 5.74 | +0.30 (2312) | +0.23 (3751) | 38.1% |
| chronicler | 37839 | 0.25 | 3.99 | +0.31 (7098) | +0.24 (9637) | 42.4% |
| confessor | 77987 | 0.25 | 3.13 | +0.19 (16281) | +0.18 (32445) | 33.4% |
| surveyor | 332549 | 0.23 | 5.63 | +0.27 (56942) | +0.23 (95367) | 37.4% |
| secret_claim | 127384 | 0.23 | 5.96 | +1.11 (10887) | +0.73 (3880) | 73.7% |
| rumormonger | 362236 | 0.23 | 5.37 | +0.16 (93735) | +0.14 (155723) | 37.6% |
| monitor | 27264 | 0.23 | 5.01 | +0.23 (5269) | +0.16 (10434) | 33.6% |
| magistrate | 28427 | 0.22 | 3.07 | +0.34 (4524) | +0.19 (7922) | 36.3% |
| clerk | 258551 | 0.16 | 5.46 | +0.11 (58022) | +0.11 (111233) | 34.3% |
| sighting | 2854 | 0.16 | 4.20 | +0.14 (579) | +0.10 (1201) | 32.5% |
| claim | 49527 | 0.15 | 5.76 | +0.22 (13917) | +0.13 (25037) | 35.7% |
| registrar | 6784 | 0.12 | 4.40 | +0.24 (262) | +0.17 (573) | 31.4% |
| gift_hint | 34149 | 0.12 | 0.41 | +0.06 (9285) | +0.06 (19029) | 32.8% |
| trace | 15 | 0.11 | 0.26 | +0.12 (8) | +0.12 (5) | 61.5% |
| seer | 25919 | 0.11 | 1.18 | +0.11 (4100) | +0.12 (7041) | 36.8% |
| executor | 6715 | 0.10 | 4.25 | +1.04 (27) | +0.19 (22) | 55.1% |
| nightwatch | 533 | 0.10 | 0.79 | +0.08 (82) | +0.07 (136) | 37.6% |
| psychologist | 3383 | 0.08 | 4.20 | +1.44 (3) | – | 100.0% |
| refusal | 7 | 0.08 | 0.14 | +0.08 (6) | +0.11 (1) | 85.7% |
| sexton | 136 | 0.08 | 0.08 | – | – | – |
| alibi | 416 | 0.07 | 0.47 | +0.06 (91) | +0.05 (201) | 31.2% |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Evil precision (+ leans) |
|---|---|---|---|---|---|---|
| item:alibi+eveningx11+nightwatchx3+sightingx10 | 18 | 2.92 | 5.69 | +4.54 (2) | +3.66 (4) | 33.3% |
| item:alibi+eveningx12+nightwatchx4+sightingx8+trace | 18 | 2.61 | 4.67 | +2.65 (4) | +4.32 (2) | 66.7% |
| item:alibix4+eveningx6+refusalx2+sightingx8 | 14 | 2.42 | 4.14 | +2.40 (4) | +1.26 (1) | 80.0% |
| item:alibi+eveningx6+nightwatchx4+sightingx6+warden | 18 | 2.36 | 4.80 | +2.73 (4) | +2.43 (4) | 50.0% |
| item:eveningx13+lamplighterx2+nightwatchx4+sightingx3 | 27 | 2.32 | 8.23 | +1.89 (6) | +7.95 (3) | 66.7% |
| item:alibi+eveningx11+lamplighterx3+nightwatchx3+sightingx5 | 17 | 2.31 | 4.56 | +2.69 (5) | +3.49 (1) | 83.3% |
| item:alibix3+eveningx8+nightwatchx3+sightingx6+trace | 17 | 2.28 | 4.99 | +4.49 (3) | +3.17 (2) | 60.0% |
| core:archivist+dowserx2+magistratex2+registrarx3+rumormonger+secret_claimx2 | 17 | 2.21 | 3.76 | +2.49 (6) | +1.15 (4) | 60.0% |
| item:eveningx5+lamplighterx2+nightwatchx2+refusalx2+sightingx8 | 17 | 2.08 | 4.95 | +4.29 (4) | +0.94 (1) | 80.0% |
| item:alibix3+eveningx6+nightwatchx4+sightingx12+tracex2 | 18 | 2.05 | 5.02 | +4.93 (2) | +4.67 (2) | 50.0% |
| core:alibix2+archivist+chronicler+clerk+eveningx8+lamplighterx3+nightwatchx2+rumormonger+sexton+sightingx7+surveyor | 16 | 2.04 | 4.77 | +3.73 (4) | +0.83 (2) | 66.7% |
| item:eveningx9+lamplighterx2+nightwatchx3+sightingx5 | 18 | 2.04 | 8.01 | +1.16 (2) | +4.29 (4) | 33.3% |
| item:lamplighterx2+nightwatchx2+refusalx2+sightingx4 | 18 | 2.03 | 8.56 | +2.06 (3) | +5.13 (2) | 60.0% |
| item:alibi+eveningx5+lamplighterx2+nightwatchx4+sightingx8 | 18 | 2.01 | 4.96 | +3.05 (5) | +0.36 (1) | 83.3% |
| item:alibi+eveningx9+nightwatchx3+sightingx6 | 27 | 1.96 | 5.44 | +3.73 (6) | +1.00 (2) | 75.0% |
| core:claim+clerk+dowserx2+executor+gravediggerx2+psychologistx2+registrarx3+rumormonger+surveyor | 18 | 1.95 | 3.75 | +2.00 (4) | +1.36 (8) | 33.3% |
| item:alibix3+eveningx4+nightwatchx2+sightingx6 | 17 | 1.94 | 5.33 | +2.86 (3) | +5.33 (1) | 75.0% |
| item:alibi+eveningx7+nightwatchx4+refusalx3+sightingx15+tracex2 | 16 | 1.94 | 5.20 | +2.26 (6) | +0.18 (1) | 85.7% |
| item:alibi+eveningx3+lamplighterx3+nightwatchx2+sightingx9 | 15 | 1.90 | 4.73 | +4.00 (2) | +1.38 (4) | 33.3% |
| item:alibix2+eveningx6+lamplighterx3+nightwatchx3+sightingx9+trace | 18 | 1.88 | 5.38 | +2.81 (4) | +0.66 (6) | 40.0% |
| item:eveningx6+nightwatchx2+sightingx11 | 16 | 1.87 | 5.44 | +1.75 (2) | +3.81 (3) | 40.0% |
| item:eveningx2+lamplighterx2+nightwatchx2+refusalx2+sightingx4 | 18 | 1.84 | 7.88 | +1.92 (4) | +7.88 (1) | 80.0% |
| item:eveningx7+lamplighterx4+nightwatchx4+sightingx4 | 17 | 1.83 | 4.93 | +2.09 (3) | +1.37 (6) | 33.3% |
| item:alibix2+eveningx8+lamplighterx3+nightwatchx4+sightingx3 | 18 | 1.81 | 5.19 | +5.19 (1) | +1.82 (5) | 16.7% |
| item:alibix3+eveningx14+sightingx4+tracex2 | 18 | 1.81 | 5.13 | +2.54 (6) | – | 100.0% |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Evil precision (+ leans) |
|---|---|---|---|---|---|---|
| player:alibi+claim+evening+sighting | 28 | 0.81 | 1.59 | +1.46 (15) | – | 100.0% |
| player:alibi+claim+context+evening+refusal | 12 | 0.68 | 0.73 | +0.68 (12) | – | 100.0% |
| player:archivist+claim+contextx3+nightwatch+trace | 35 | 0.66 | 2.44 | +1.76 (12) | – | 100.0% |
| player:archivist+claim+refusal | 16 | 0.65 | 2.07 | +1.59 (6) | – | 100.0% |
| player:alibi+claim+contextx4+refusal+trace | 20 | 0.60 | 0.87 | +0.73 (16) | – | 100.0% |
| player:claim+context+dowser+nightwatch+sighting | 20 | 0.57 | 2.35 | +2.03 (5) | – | 100.0% |
| player:alibi+claim+context+refusal | 29 | 0.57 | 0.73 | +0.64 (25) | – | 100.0% |
| npc:dowserx4+registrarx2 | 17 | 0.57 | 2.73 | +1.25 (4) | +0.25 (4) | 50.0% |
| player:alibi+claim+contextx4+trace | 18 | 0.57 | 0.72 | +0.67 (15) | – | 100.0% |
| npc:archivist+confessorx3+executor+locationx2+secret_claimx2+sighting+surveyor | 16 | 0.56 | 2.17 | +0.31 (6) | +0.38 (8) | 42.9% |
| player:alibi+claim+coverage+refusal | 50 | 0.56 | 0.75 | +0.56 (50) | – | 100.0% |
| player:alibi+contextx2+evening+sightingx2 | 13 | 0.56 | 2.24 | +1.20 (4) | +0.13 (2) | 66.7% |
| player:alibi+claim+refusal | 200 | 0.55 | 0.81 | +0.57 (125) | +0.53 (74) | 62.8% |
| player:alibi+claim+context+sighting | 43 | 0.54 | 1.54 | +1.46 (15) | – | 100.0% |
| player:alibi+claim+location+refusal | 11 | 0.53 | 0.73 | – | +0.64 (9) | 0.0% |
| npc:chronicler+nightwatchx4 | 10 | 0.51 | 2.88 | +1.48 (2) | +0.23 (4) | 33.3% |
| player:claim+contextx7+nightwatch+sightingx2+trace | 25 | 0.51 | 0.90 | +0.77 (16) | – | 100.0% |
| npc:archivist+claim+rumormongerx2 | 20 | 0.51 | 3.16 | +0.08 (3) | +0.10 (11) | 21.4% |
| npc:confessor+monitorx2 | 29 | 0.49 | 3.31 | +0.15 (2) | +1.51 (7) | 22.2% |
| npc:clerk+dowser+evening+registrar | 12 | 0.48 | 1.00 | +0.36 (2) | +0.44 (4) | 33.3% |
| player:claim+contextx3+nightwatch+sighting+trace | 39 | 0.47 | 1.54 | +1.09 (15) | – | 100.0% |
| npc:chronicler+dowser+monitorx3+rumormonger | 24 | 0.47 | 2.70 | +0.14 (2) | +0.77 (9) | 18.2% |
| player:claim+contextx2+seer | 22 | 0.46 | 2.58 | +2.24 (4) | – | 100.0% |
| npc:confessorx2+nightwatchx2+seer | 21 | 0.46 | 2.12 | – | +1.14 (6) | 0.0% |
| player:claim+lamplighter+sighting | 14 | 0.45 | 1.07 | – | +0.52 (12) | 0.0% |

## Health

- Stuck games (guard exhausted): 1 — seeds 101391 (10 NPCs, bot)
- Seeds with no record: 10 NPCs, bot insight 1.0: 117 (first 100273, 100274, 100275, 100276, 100277, 100278, 100279, 100280, 100281, 100282); 10 NPCs, passive: 334 (first 100000, 100001, 100002, 100003, 100004, 100005, 100006, 100007, 100008, 100009)
- Failed games (crash or timeout): 2 — seeds 101645 (timeout), 100406 (timeout)
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 342.9 | 687.1 | 1716.8 |
| 10 NPCs, passive | 105.3 | 265.3 | 1262.4 |

Slowest seeds: 101915 (10 NPCs bot, 1717 s), 101891 (10 NPCs bot, 1638 s), 100970 (10 NPCs bot, 1615 s), 101852 (10 NPCs bot, 1608 s), 101182 (10 NPCs bot, 1592 s), 100943 (10 NPCs bot, 1565 s), 101640 (10 NPCs bot, 1494 s), 101438 (10 NPCs bot, 1436 s), 101129 (10 NPCs bot, 1409 s), 101942 (10 NPCs bot, 1342 s), 101026 (10 NPCs bot, 1335 s), 100435 (10 NPCs bot, 1333 s), 101604 (10 NPCs bot, 1292 s), 101182 (10 NPCs passive, 1262 s), 100623 (10 NPCs bot, 1240 s), 101809 (10 NPCs bot, 1237 s), 101098 (10 NPCs bot, 1232 s), 101657 (10 NPCs bot, 1229 s), 100998 (10 NPCs bot, 1220 s), 100099 (10 NPCs bot, 1211 s)

