# Balance sweep report

Records: 1954 games, 7 failed, 0 stuck (left out of the rates). Commit(s): `db0462f757`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 954 | 66.0% (63.0%–69.0%) | 4.17 | 0.78 | 1.97 | 2.37 | 8.6% | 0.17 |
| 10 NPCs, passive | 1000 | 42.6% (39.6%–45.7%) | 4.55 | 1.13 | 1.52 | 2.58 | 3.3% | 0.23 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 9.15 | 11.9% | 24.4% | 3.97 | 11.5% | 11.2% | 9.5% |
| 10 NPCs, passive | 10.53 | 10.2% | 35.1% | 4.93 | 22.4% | 21.8% | 18.6% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=954)

- The Demon's host was executed.: 630 (66.0%)
- Only two townsfolk remain and the Demon still walks among them.: 253 (26.5%)
- No good soul remains.: 71 (7.4%)
- Demon evidence on the board: 99.9% of games; good win rate 66.0% of 953
- Demon evidence reachable: 75.2% of games; good win rate 66.8% of 717
- Neither: 0.1% of games; good win rate 100.0% of 1
- Deal fallback (guarantees or night-walker band not met): 0 games

**10 NPCs, passive** (n=1000)

- The Demon's host was executed.: 426 (42.6%)
- Only two townsfolk remain and the Demon still walks among them.: 320 (32.0%)
- No good soul remains.: 254 (25.4%)
- Demon evidence on the board: 76.0% of games; good win rate 45.5% of 760
- Demon evidence reachable: 99.8% of games; good win rate 42.5% of 998
- Neither: 0.2% of games; good win rate 100.0% of 2
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, bot insight 1.0

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 374 | 74.6% | 580 | 60.5% | +14.1 (+8.1 to +20.0) **\*** |
| magistrate | 130 | 58.5% | 824 | 67.2% | -8.8 (-17.8 to +0.3) |
| registrar | 364 | 61.3% | 590 | 69.0% | -7.7 (-14.0 to -1.5) **\*** |
| seer | 217 | 71.9% | 737 | 64.3% | +7.6 (+0.7 to +14.5) **\*** |
| psychologist | 144 | 59.7% | 810 | 67.2% | -7.4 (-16.1 to +1.2) |
| lamplighter | 362 | 70.4% | 592 | 63.3% | +7.1 (+1.0 to +13.2) **\*** |
| medium | 353 | 61.8% | 601 | 68.6% | -6.8 (-13.1 to -0.5) **\*** |
| sexton | 142 | 60.6% | 812 | 67.0% | -6.4 (-15.1 to +2.2) |
| martyr | 153 | 71.2% | 801 | 65.0% | +6.2 (-1.7 to +14.1) |
| surveyor | 566 | 68.4% | 388 | 62.6% | +5.7 (-0.4 to +11.9) |
| rumormonger | 564 | 64.0% | 390 | 69.0% | -5.0 (-11.0 to +1.1) |
| chronicler | 135 | 63.0% | 819 | 66.5% | -3.6 (-12.3 to +5.2) |
| dowser | 351 | 68.1% | 603 | 64.8% | +3.2 (-2.9 to +9.4) |
| veteran | 168 | 63.7% | 786 | 66.5% | -2.8 (-10.8 to +5.1) |
| executor | 142 | 68.3% | 812 | 65.6% | +2.7 (-5.7 to +11.0) |
| confessor | 368 | 64.4% | 586 | 67.1% | -2.7 (-8.9 to +3.5) |
| warden | 348 | 64.9% | 606 | 66.7% | -1.7 (-8.0 to +4.5) |
| monitor | 139 | 64.7% | 815 | 66.3% | -1.5 (-10.1 to +7.1) |
| augur | 220 | 65.0% | 734 | 66.3% | -1.3 (-8.5 to +5.8) |
| gravedigger | 343 | 66.5% | 611 | 65.8% | +0.7 (-5.6 to +6.9) |
| archivist | 536 | 65.9% | 418 | 66.3% | -0.4 (-6.5 to +5.6) |
| clerk | 559 | 66.0% | 395 | 66.1% | -0.1 (-6.2 to +6.0) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer | 432 | 77.8% | 522 | 56.3% | +21.5 (+15.7 to +27.2) **\*** |
| poisoner | 585 | 62.6% | 369 | 71.5% | -9.0 (-15.0 to -2.9) **\*** |
| revenant | 450 | 61.3% | 504 | 70.2% | -8.9 (-14.9 to -2.9) **\*** |
| scion | 441 | 63.9% | 513 | 67.8% | -3.9 (-9.9 to +2.1) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| ill_omened | 231 | 71.9% | 723 | 64.2% | +7.7 (+0.9 to +14.5) **\*** |
| marked | 228 | 63.2% | 726 | 66.9% | -3.8 (-10.9 to +3.4) |
| delusional | 247 | 64.4% | 707 | 66.6% | -2.2 (-9.2 to +4.7) |
| unrequited | 248 | 64.9% | 706 | 66.4% | -1.5 (-8.4 to +5.4) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 4 night-walkers | 396 | 64.6% | 558 | 67.0% | -2.4 (-8.5 to +3.7) |
| 5 night-walkers | 167 | 67.7% | 787 | 65.7% | +2.0 (-5.9 to +9.8) |
| 3 night-walkers | 391 | 66.8% | 563 | 65.5% | +1.2 (-4.9 to +7.3) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| surveyor | 566 | 3.3 | 8.5% | 14.5% | 94.5% |
| rumormonger | 564 | 3.2 | 9.8% | 13.5% | 95.2% |
| clerk | 559 | 3.4 | 8.4% | 12.5% | 96.1% |
| archivist | 536 | 2.7 | 20.3% | 13.4% | 94.4% |
| nightwatch | 374 | 2.1 | 47.9% | 4.8% | 89.3% |
| confessor | 368 | 2.4 | 35.3% | 8.2% | 87.2% |
| registrar | 364 | 2.5 | 34.1% | 8.8% | 85.7% |
| lamplighter | 362 | 2.9 | 18.8% | 9.4% | 87.6% |
| medium | 353 | 2.5 | 26.3% | 12.5% | 87.0% |
| dowser | 351 | 2.0 | 49.0% | 8.0% | 90.6% |
| warden | 348 | 2.4 | 33.9% | 11.2% | 84.2% |
| gravedigger | 343 | 2.1 | 39.7% | 8.2% | 88.6% |
| augur | 220 | 2.4 | 35.0% | 5.0% | 89.1% |
| seer | 217 | 2.4 | 36.9% | 3.7% | 89.9% |
| veteran | 168 | 3.8 | 4.2% | 17.3% | 91.7% |
| martyr | 153 | 2.7 | 11.8% | 6.5% | 92.2% |
| psychologist | 144 | 2.9 | 21.5% | 13.9% | 86.1% |
| executor | 142 | 2.8 | 20.4% | 11.3% | 88.7% |
| sexton | 142 | 3.1 | 16.2% | 20.4% | 80.3% |
| monitor | 139 | 2.6 | 21.6% | 6.5% | 90.6% |
| chronicler | 135 | 3.0 | 9.6% | 15.6% | 81.5% |
| magistrate | 130 | 2.4 | 33.1% | 7.7% | 88.5% |

**Evil bluffs claimed**

| Bluff | Times claimed | Contested | Bluffer executed |
|---|---|---|---|
| registrar | 197 | 0.0% | 75.6% |
| dowser | 195 | 0.0% | 73.8% |
| archivist | 195 | 4.6% | 65.1% |
| clerk | 184 | 4.9% | 76.6% |
| gravedigger | 183 | 1.6% | 66.1% |
| rumormonger | 178 | 3.4% | 74.7% |
| confessor | 173 | 0.6% | 72.8% |
| surveyor | 170 | 4.1% | 62.9% |
| medium | 164 | 0.6% | 62.8% |
| nightwatch | 160 | 0.6% | 59.4% |
| lamplighter | 158 | 0.6% | 69.0% |
| magistrate | 123 | 0.0% | 57.7% |
| augur | 118 | 0.0% | 37.3% |
| monitor | 102 | 2.0% | 58.8% |
| psychologist | 99 | 1.0% | 57.6% |
| seer | 97 | 0.0% | 52.6% |
| chronicler | 95 | 0.0% | 74.7% |
| executor | 91 | 0.0% | 64.8% |
| sexton | 30 | 3.3% | 63.3% |
| veteran | 27 | 0.0% | 66.7% |
| warden | 21 | 4.8% | 81.0% |
| martyr | 16 | 6.2% | 68.8% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer + demon | 432 | 77.8% | 522 | 56.3% | +21.5 (+15.7 to +27.2) |
| breathstealer + clerk | 252 | 78.6% | 702 | 61.5% | +17.0 (+10.8 to +23.2) |
| archivist + breathstealer | 236 | 78.8% | 718 | 61.8% | +17.0 (+10.7 to +23.3) |
| breathstealer + surveyor | 257 | 77.8% | 697 | 61.7% | +16.1 (+9.9 to +22.4) |
| poisoner + revenant | 201 | 54.2% | 753 | 69.2% | -15.0 (-22.6 to -7.3) |
| demon + nightwatch | 374 | 74.6% | 580 | 60.5% | +14.1 (+8.1 to +20.0) |
| archivist + nightwatch | 211 | 76.8% | 743 | 63.0% | +13.8 (+7.1 to +20.5) |
| breathstealer + rumormonger | 257 | 75.5% | 697 | 62.6% | +12.9 (+6.6 to +19.3) |
| clerk + nightwatch | 216 | 75.5% | 738 | 63.3% | +12.2 (+5.5 to +18.9) |
| nightwatch + surveyor | 226 | 74.3% | 728 | 63.5% | +10.9 (+4.2 to +17.6) |
| lamplighter + surveyor | 215 | 74.0% | 739 | 63.7% | +10.2 (+3.4 to +17.0) |

### 10 NPCs, passive

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 391 | 54.2% | 609 | 35.1% | +19.1 (+12.9 to +25.3) **\*** |
| dowser | 371 | 48.8% | 629 | 39.0% | +9.8 (+3.5 to +16.2) **\*** |
| chronicler | 138 | 34.8% | 862 | 43.9% | -9.1 (-17.7 to -0.5) **\*** |
| confessor | 385 | 38.2% | 615 | 45.4% | -7.2 (-13.4 to -0.9) **\*** |
| magistrate | 138 | 37.0% | 862 | 43.5% | -6.5 (-15.3 to +2.2) |
| surveyor | 589 | 40.1% | 411 | 46.2% | -6.2 (-12.4 to +0.1) |
| veteran | 174 | 38.5% | 826 | 43.5% | -5.0 (-12.9 to +3.0) |
| warden | 368 | 45.7% | 632 | 40.8% | +4.8 (-1.5 to +11.2) |
| martyr | 157 | 46.5% | 843 | 41.9% | +4.6 (-3.9 to +13.1) |
| registrar | 384 | 39.8% | 616 | 44.3% | -4.5 (-10.7 to +1.8) |
| medium | 371 | 40.2% | 629 | 44.0% | -3.9 (-10.2 to +2.4) |
| clerk | 588 | 41.3% | 412 | 44.4% | -3.1 (-9.3 to +3.1) |
| lamplighter | 383 | 44.1% | 617 | 41.7% | +2.5 (-3.8 to +8.8) |
| seer | 226 | 40.7% | 774 | 43.2% | -2.4 (-9.7 to +4.8) |
| gravedigger | 357 | 41.2% | 643 | 43.4% | -2.2 (-8.6 to +4.2) |
| rumormonger | 587 | 43.4% | 413 | 41.4% | +2.0 (-4.2 to +8.3) |
| archivist | 564 | 43.3% | 436 | 41.7% | +1.5 (-4.7 to +7.7) |
| psychologist | 152 | 41.4% | 848 | 42.8% | -1.4 (-9.9 to +7.2) |
| monitor | 144 | 41.7% | 856 | 42.8% | -1.1 (-9.8 to +7.6) |
| executor | 151 | 41.7% | 849 | 42.8% | -1.0 (-9.6 to +7.5) |
| augur | 233 | 42.1% | 767 | 42.8% | -0.7 (-7.9 to +6.5) |
| sexton | 149 | 42.3% | 851 | 42.7% | -0.4 (-9.0 to +8.2) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer | 449 | 57.5% | 551 | 30.5% | +27.0 (+21.0 to +32.9) **\*** |
| poisoner | 610 | 37.5% | 390 | 50.5% | -13.0 (-19.2 to -6.7) **\*** |
| revenant | 472 | 37.7% | 528 | 47.0% | -9.3 (-15.4 to -3.2) **\*** |
| scion | 469 | 39.9% | 531 | 45.0% | -5.1 (-11.3 to +1.0) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 258 | 35.3% | 742 | 45.1% | -9.9 (-16.7 to -3.0) **\*** |
| ill_omened | 243 | 49.8% | 757 | 40.3% | +9.5 (+2.3 to +16.7) **\*** |
| marked | 237 | 43.0% | 763 | 42.5% | +0.6 (-6.6 to +7.8) |
| unrequited | 262 | 42.7% | 738 | 42.5% | +0.2 (-6.8 to +7.2) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 4 night-walkers | 416 | 44.7% | 584 | 41.1% | +3.6 (-2.6 to +9.8) |
| 3 night-walkers | 407 | 40.8% | 593 | 43.8% | -3.1 (-9.3 to +3.2) |
| 5 night-walkers | 177 | 41.8% | 823 | 42.8% | -1.0 (-9.0 to +7.1) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| surveyor | 589 | 3.8 | 9.7% | 23.3% | 96.3% |
| clerk | 588 | 3.7 | 7.8% | 21.8% | 96.4% |
| rumormonger | 587 | 3.6 | 11.2% | 21.6% | 96.4% |
| archivist | 564 | 3.0 | 24.1% | 17.0% | 96.6% |
| nightwatch | 391 | 2.2 | 47.3% | 5.1% | 92.1% |
| confessor | 385 | 2.5 | 37.1% | 14.3% | 93.5% |
| registrar | 384 | 2.7 | 32.3% | 12.2% | 88.8% |
| lamplighter | 383 | 2.9 | 24.8% | 11.7% | 90.3% |
| medium | 371 | 2.8 | 29.1% | 13.2% | 87.3% |
| dowser | 371 | 2.0 | 55.8% | 12.1% | 92.7% |
| warden | 368 | 2.6 | 32.9% | 15.8% | 89.4% |
| gravedigger | 357 | 2.3 | 40.3% | 10.6% | 90.8% |
| augur | 233 | 2.5 | 36.5% | 10.7% | 87.6% |
| seer | 226 | 2.4 | 43.8% | 9.3% | 90.3% |
| veteran | 174 | 4.4 | 4.0% | 27.0% | 95.4% |
| martyr | 157 | 3.1 | 15.9% | 17.2% | 90.4% |
| psychologist | 152 | 3.3 | 16.4% | 13.8% | 92.8% |
| executor | 151 | 3.1 | 23.2% | 19.2% | 89.4% |
| sexton | 149 | 3.2 | 14.1% | 28.2% | 81.2% |
| monitor | 144 | 2.9 | 21.5% | 9.7% | 88.9% |
| chronicler | 138 | 3.2 | 10.9% | 18.8% | 87.0% |
| magistrate | 138 | 2.8 | 29.7% | 5.1% | 89.1% |

**Evil bluffs claimed**

| Bluff | Times claimed | Contested | Bluffer executed |
|---|---|---|---|
| registrar | 209 | 1.9% | 58.9% |
| archivist | 205 | 5.4% | 47.8% |
| dowser | 201 | 0.0% | 46.8% |
| gravedigger | 195 | 1.5% | 52.8% |
| clerk | 193 | 4.7% | 58.0% |
| rumormonger | 187 | 2.1% | 50.3% |
| confessor | 187 | 0.5% | 57.8% |
| surveyor | 183 | 4.9% | 53.0% |
| medium | 174 | 0.0% | 54.0% |
| lamplighter | 170 | 1.8% | 58.8% |
| nightwatch | 168 | 0.6% | 39.9% |
| magistrate | 127 | 0.0% | 41.7% |
| augur | 120 | 0.0% | 35.8% |
| chronicler | 106 | 0.0% | 58.5% |
| psychologist | 106 | 0.0% | 45.3% |
| monitor | 104 | 1.0% | 51.0% |
| seer | 100 | 1.0% | 39.0% |
| executor | 96 | 0.0% | 41.7% |
| sexton | 34 | 2.9% | 52.9% |
| veteran | 27 | 0.0% | 59.3% |
| warden | 24 | 0.0% | 50.0% |
| martyr | 19 | 0.0% | 52.6% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer + demon | 449 | 57.5% | 551 | 30.5% | +27.0 (+21.0 to +32.9) |
| breathstealer + nightwatch | 200 | 63.5% | 800 | 37.4% | +26.1 (+18.7 to +33.6) |
| breathstealer + rumormonger | 266 | 59.0% | 734 | 36.6% | +22.4 (+15.5 to +29.2) |
| archivist + breathstealer | 246 | 59.3% | 754 | 37.1% | +22.2 (+15.2 to +29.3) |
| demon + nightwatch | 391 | 54.2% | 609 | 35.1% | +19.1 (+12.9 to +25.3) |
| breathstealer + clerk | 263 | 56.3% | 737 | 37.7% | +18.6 (+11.6 to +25.5) |
| archivist + nightwatch | 222 | 56.3% | 778 | 38.7% | +17.6 (+10.2 to +25.0) |
| poisoner + scion | 209 | 29.7% | 791 | 46.0% | -16.4 (-23.5 to -9.3) |
| clerk + nightwatch | 227 | 54.6% | 773 | 39.1% | +15.6 (+8.2 to +22.9) |
| nightwatch + rumormonger | 225 | 53.8% | 775 | 39.4% | +14.4 (+7.1 to +21.8) |
| breathstealer + surveyor | 266 | 53.0% | 734 | 38.8% | +14.2 (+7.2 to +21.1) |
| demon + poisoner | 610 | 37.5% | 390 | 50.5% | -13.0 (-19.2 to -6.7) |
| poisoner + revenant | 209 | 32.5% | 791 | 45.3% | -12.7 (-20.0 to -5.5) |
| confessor + poisoner | 214 | 32.7% | 786 | 45.3% | -12.6 (-19.8 to -5.4) |
| gravedigger + poisoner | 216 | 33.3% | 784 | 45.2% | -11.8 (-19.0 to -4.6) |
| confessor + surveyor | 215 | 33.5% | 785 | 45.1% | -11.6 (-18.8 to -4.4) |
| poisoner + registrar | 242 | 34.3% | 758 | 45.3% | -11.0 (-17.9 to -4.0) |
| archivist + dowser | 208 | 51.0% | 792 | 40.4% | +10.6 (+3.0 to +18.2) |
| poisoner + surveyor | 374 | 36.1% | 626 | 46.5% | -10.4 (-16.6 to -4.1) |
| nightwatch + surveyor | 232 | 50.4% | 768 | 40.2% | +10.2 (+2.9 to +17.5) |

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|
| 10 | 10 NPCs, bot insight 1.0 | 954 | 319 (33.4%) | 91 (9.5%) | 311 | 233 |

## Marked watch

- Games with Marked dealt: 465; with an evil Marked claim: 143.
- (a) The real holder was never hanged: 121 of 143 games with an evil Marked claim; 397 of 465 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 3 | -0.181 | 1 | 2 | 3 |
| Minion | 17 | -0.018 | 6 | 9 | 14 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (1954 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 42453 | 0.51 | 4.96 | +0.47 (6292) | +0.39 (9019) | −0.49 (5204) | 41.1% | 33.4% | 6565 |
| lamplighter | 162 | 0.51 | 2.65 | – | – | −0.29 (54) | – | – | 0 |
| veteran | 3047 | 0.38 | 2.32 | +0.64 (220) | +0.64 (183) | −0.21 (334) | 54.6% | 40.6% | 1151 |
| gravedigger | 26721 | 0.36 | 5.06 | +0.20 (2015) | +0.19 (2886) | −0.24 (2268) | 41.1% | 40.4% | 11783 |
| chronicler | 19395 | 0.33 | 4.82 | +0.35 (1604) | +0.27 (2039) | −0.21 (1630) | 44.0% | 39.2% | 8758 |
| archivist | 194769 | 0.31 | 5.55 | +0.66 (11272) | +0.60 (15878) | −0.21 (38009) | 41.5% | 34.6% | 45097 |
| rumormonger | 204791 | 0.30 | 5.42 | +0.17 (39196) | +0.16 (62288) | −0.49 (10182) | 38.6% | 36.2% | 48473 |
| martyr | 6824 | 0.28 | 2.93 | – | – | −0.18 (1173) | – | – | 2610 |
| augur | 6497 | 0.28 | 5.82 | +0.27 (593) | +0.24 (840) | −0.18 (536) | 41.4% | 36.0% | 2631 |
| surveyor | 179329 | 0.27 | 5.29 | +0.28 (21604) | +0.25 (35600) | −0.26 (22605) | 37.8% | 35.8% | 43353 |
| warden | 26 | 0.26 | 1.31 | +0.09 (7) | +0.10 (10) | – | 41.2% | 29.9% | 2 |
| confessor | 46729 | 0.26 | 4.26 | +0.19 (7046) | +0.17 (13868) | −0.42 (3764) | 33.7% | 33.2% | 11672 |
| monitor | 13560 | 0.25 | 4.63 | +0.16 (1495) | +0.15 (3119) | −0.19 (1288) | 32.4% | 32.5% | 3249 |
| secret_claim | 62018 | 0.23 | 5.98 | – | +0.06 (1) | −0.13 (11525) | 0.0% | 66.7% | 19969 |
| magistrate | 17727 | 0.23 | 3.54 | +0.24 (1505) | +0.16 (3174) | −0.25 (2208) | 32.2% | 33.6% | 5597 |
| sighting | 3744 | 0.22 | 7.25 | +0.27 (286) | +0.13 (522) | −0.22 (454) | 35.4% | 34.6% | 257 |
| claim | 30408 | 0.16 | 5.71 | – | – | −0.18 (907) | – | – | 2537 |
| nightwatch | 604 | 0.16 | 1.74 | +0.20 (67) | +0.12 (113) | −0.16 (81) | 37.2% | 36.4% | 4 |
| clerk | 134888 | 0.14 | 5.62 | +0.09 (22431) | +0.09 (41951) | −0.27 (8131) | 34.8% | 33.8% | 24660 |
| refusal | 39 | 0.12 | 0.18 | – | – | – | – | – | 0 |
| gift_hint | 19129 | 0.12 | 0.41 | +0.06 (3832) | +0.06 (7849) | – | 32.8% | 32.1% | 4305 |
| seer | 12593 | 0.11 | 0.98 | +0.08 (1934) | +0.10 (3662) | −0.10 (1353) | 34.6% | 35.0% | 1208 |
| executor | 3522 | 0.11 | 3.84 | – | – | −0.24 (46) | – | – | 131 |
| registrar | 3505 | 0.11 | 3.43 | +0.16 (55) | +0.15 (134) | −0.40 (20) | 29.1% | 28.6% | 181 |
| trace | 30 | 0.11 | 0.29 | +0.16 (8) | +0.08 (12) | – | 40.0% | 38.9% | 6 |
| location | 19100 | 0.11 | 0.85 | +0.11 (4039) | +0.09 (3184) | −0.07 (2277) | 55.9% | 35.8% | 7499 |
| evening | 56959 | 0.10 | 1.13 | +0.10 (16515) | +0.09 (18150) | −0.08 (4473) | 47.6% | 35.1% | 14848 |
| psychologist | 1801 | 0.08 | 0.09 | – | – | – | – | – | 0 |
| sexton | 93 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| context | 59 | 0.08 | 0.13 | +0.08 (6) | +0.06 (1) | −0.06 (8) | 85.7% | 44.4% | 44 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 25954 | 0.52 | 4.67 | +0.47 (3644) | +0.40 (5947) | −0.51 (2975) | 38.0% | 31.8% | 4270 |
| lamplighter | 162 | 0.51 | 2.65 | – | – | −0.29 (54) | – | – | 0 |
| veteran | 1855 | 0.37 | 2.32 | +0.58 (118) | +0.64 (92) | −0.21 (167) | 56.2% | 43.4% | 827 |
| gravedigger | 18605 | 0.36 | 4.85 | +0.21 (1305) | +0.19 (1989) | −0.24 (1377) | 39.6% | 39.1% | 8595 |
| chronicler | 11025 | 0.34 | 4.82 | +0.37 (783) | +0.28 (1052) | −0.22 (859) | 42.7% | 38.9% | 5401 |
| archivist | 75455 | 0.31 | 5.06 | +0.67 (3609) | +0.59 (5148) | −0.21 (12679) | 41.2% | 34.2% | 24564 |
| rumormonger | 79085 | 0.31 | 5.41 | +0.17 (12719) | +0.16 (19941) | −0.47 (3664) | 38.9% | 36.7% | 26154 |
| augur | 3693 | 0.28 | 5.82 | +0.27 (291) | +0.24 (405) | −0.19 (247) | 41.8% | 36.5% | 1754 |
| martyr | 3476 | 0.28 | 2.63 | – | – | −0.19 (456) | – | – | 1601 |
| surveyor | 69071 | 0.27 | 4.81 | +0.28 (6994) | +0.25 (11420) | −0.27 (7513) | 38.0% | 36.4% | 23407 |
| warden | 26 | 0.26 | 1.31 | +0.09 (7) | +0.10 (10) | – | 41.2% | 29.9% | 2 |
| confessor | 32669 | 0.26 | 4.26 | +0.19 (4718) | +0.17 (10095) | −0.45 (2540) | 31.9% | 32.0% | 8354 |
| monitor | 10550 | 0.25 | 4.63 | +0.16 (1177) | +0.14 (2532) | −0.19 (960) | 31.7% | 31.9% | 2545 |
| magistrate | 12976 | 0.23 | 3.27 | +0.23 (1051) | +0.17 (2465) | −0.27 (1527) | 29.9% | 32.1% | 4273 |
| secret_claim | 31060 | 0.23 | 5.98 | – | – | −0.13 (4952) | – | – | 12375 |
| sighting | 3543 | 0.22 | 7.02 | +0.27 (268) | +0.12 (499) | −0.21 (435) | 34.9% | 34.6% | 227 |
| claim | 14015 | 0.17 | 5.71 | – | – | −0.17 (530) | – | – | 1829 |
| nightwatch | 596 | 0.16 | 1.74 | +0.21 (65) | +0.12 (113) | −0.16 (81) | 36.5% | 36.4% | 4 |
| clerk | 47388 | 0.15 | 5.62 | +0.09 (6677) | +0.09 (12550) | −0.27 (2549) | 34.7% | 33.6% | 12033 |
| refusal | 39 | 0.12 | 0.18 | – | – | – | – | – | 0 |
| gift_hint | 7883 | 0.12 | 0.41 | +0.07 (1292) | +0.06 (2919) | – | 30.7% | 30.3% | 2472 |
| executor | 1680 | 0.12 | 3.84 | – | – | −0.27 (17) | – | – | 73 |
| registrar | 2327 | 0.12 | 3.43 | +0.16 (43) | +0.16 (98) | −0.35 (18) | 30.5% | 28.5% | 143 |
| seer | 8794 | 0.11 | 0.98 | +0.09 (1187) | +0.11 (2502) | −0.10 (1063) | 32.2% | 34.0% | 837 |
| location | 10137 | 0.11 | 0.85 | +0.11 (1682) | +0.09 (1565) | −0.08 (992) | 51.8% | 35.8% | 4875 |
| trace | 30 | 0.11 | 0.29 | +0.16 (8) | +0.08 (12) | – | 40.0% | 38.9% | 6 |
| evening | 28446 | 0.10 | 1.13 | +0.10 (5701) | +0.09 (8746) | −0.08 (2398) | 39.5% | 35.3% | 10092 |
| psychologist | 1093 | 0.08 | 0.09 | – | – | – | – | – | 0 |
| sexton | 59 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| context | 38 | 0.07 | 0.13 | +0.06 (2) | – | −0.06 (4) | 100.0% | 55.0% | 32 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 42.6% / 39.4% (25568) | – | 25.7% / 27.0% (7092) | – | 27.6% of 8426 | 29.8% of 4480 | 4126 (−0.75) / 1078 (+0.52) | 1292 (−0.35) / 869 (+1.68) |
| archivist | 57.9% / 38.1% (6142) | 2.8% / 38.8% (211) | 2.0% / 24.0% (2404) | – | 32.4% of 26161 | 32.9% of 10962 | 2170 (−0.12) / 367 (+0.39) | 523 (−0.09) / 720 (+0.64) |
| surveyor | 45.0% / 39.2% (12851) | 30.1% / 40.1% (1078) | 19.9% / 27.4% (4485) | – | 32.5% of 16037 | 33.4% of 5303 | 3345 (−0.07) / 97 (+0.28) | 1189 (−0.07) / 124 (+0.81) |
| clerk | 42.8% / 37.3% (12279) | 38.3% / 36.7% (590) | 18.9% / 26.1% (6358) | – | 22.0% of 5381 | 47.7% of 2667 | 4860 (−0.08) / 462 (+0.36) | 1887 (−0.08) / 389 (+0.57) |
| confessor | 45.4% / 38.3% (7196) | 36.1% / 37.6% (169) | 18.7% / 25.8% (7448) | – | 29.0% of 5027 | 60.9% of 1603 | 995 (−0.22) / 550 (+0.29) | 834 (−0.19) / 134 (+0.35) |
| secret_claim | – | – | – | – | 44.3% of 3661 | 29.1% of 11429 | 0 / 975 (+0.72) | 0 / 2620 (+1.05) |
| evening | 38.1% / 35.1% (13370) | 34.7% / 35.1% (472) | 100.0% / 33.3% (3) | 73.6% / 40.5% (602) | 63.0% of 3260 | 100.0% of 3 | 0 / 19 (+0.13) | 6 (−0.15) / 89 (+0.11) |
| dowser | 46.6% / 35.3% (5910) | 21.8% / 35.5% (280) | 24.3% / 25.3% (3401) | – | 26.0% of 7624 | 26.5% of 2767 | 542 (−0.13) / 129 (+0.79) | 328 (−0.07) / 68 (+0.24) |
| gravedigger | 53.1% / 52.2% (1597) | 54.9% / 54.9% (113) | 24.9% / 24.6% (1584) | – | 28.8% of 3335 | 23.4% of 1737 | 637 (−0.12) / 116 (+2.18) | 683 (−0.10) / 145 (+0.82) |
| claim | – | – | – | – | 47.7% of 596 | 29.7% of 727 | 361 (−0.08) / 5745 (+0.15) | 1398 (−0.08) / 3243 (+0.24) |
| magistrate | 45.9% / 43.2% (1202) | 33.1% / 36.6% (154) | 20.7% / 25.5% (2160) | – | 35.7% of 2487 | 34.9% of 1670 | 392 (−0.08) / 18 (+0.34) | 394 (−0.07) / 79 (+0.38) |
| chronicler | 52.1% / 44.1% (1209) | – | 24.4% / 29.0% (626) | – | 33.2% of 1306 | 31.8% of 1338 | 494 (−0.51) / 73 (+0.23) | 261 (−0.36) / 317 (+1.46) |
| monitor | 39.4% / 36.5% (2019) | 32.1% / 41.3% (78) | 22.1% / 25.7% (1612) | – | 33.2% of 1632 | 28.2% of 1406 | 349 (−1.11) / 246 (+0.28) | 340 (−0.44) / 264 (+0.71) |
| location | 47.6% / 35.7% (2419) | 53.1% / 37.7% (81) | – | 65.2% / 35.7% (747) | 48.7% of 1384 | 100.0% of 1 | 0 / 0 | 0 / 68 (+0.09) |
| seer | 36.5% / 35.4% (3027) | 41.6% / 36.1% (190) | 0.4% / 24.4% (472) | – | 30.8% of 2740 | 28.2% of 635 | 466 (−0.19) / 109 (+0.28) | 10 (−0.20) / 107 (+0.15) |
| gift_hint | 39.0% / 38.7% (1495) | 30.4% / 28.6% (23) | 26.1% / 25.7% (2693) | – | – | – | 538 (−0.41) / 0 | 656 (−0.41) / 0 |
| augur | 46.0% / 41.0% (341) | 37.5% / 39.7% (16) | 37.8% / 31.7% (339) | – | 33.6% of 458 | 25.5% of 322 | 116 (−0.58) / 68 (+0.35) | 198 (−0.60) / 56 (+0.36) |
| sighting | 36.7% / 35.5% (675) | 50.0% / 44.7% (6) | 15.9% / 26.7% (82) | 100.0% / 37.5% (4) | 27.0% of 1276 | 18.4% of 430 | 42 (−0.80) / 464 (+0.20) | 9 (−0.99) / 291 (+0.34) |
| martyr | – | – | – | – | 30.4% of 1356 | 38.5% of 78 | 53 (−0.08) / 307 (+0.69) | 0 / 21 (+0.40) |
| registrar | 32.6% / 28.4% (95) | 40.0% / 33.3% (20) | 15.4% / 25.3% (26) | – | 21.1% of 38 | 25.6% of 39 | 1041 (−0.08) / 2 (+1.00) | 872 (−0.08) / 6 (+0.96) |
| veteran | 56.2% / 43.4% (210) | – | – | – | 25.1% of 666 | – | 143 (−0.61) / 9 (+0.14) | – |
| executor | – | – | – | – | 56.7% of 30 | – | 1014 (−0.08) / 4 (+0.44) | 532 (−0.08) / 0 |
| psychologist | – | – | – | – | – | – | 444 (−0.08) / 0 | 633 (−0.08) / 0 |
| nightwatch | 38.5% / 36.8% (169) | 0.0% / 34.7% (6) | 0.0% / 21.4% (3) | – | 30.1% of 246 | 0.0% of 18 | 91 (−0.25) / 4 (+0.43) | 26 (−0.09) / 0 |
| lamplighter | – | – | – | – | 37.5% of 40 | – | 0 / 5 (+2.32) | – |
| sexton | – | – | – | – | – | – | 46 (−0.08) / 0 | 13 (−0.07) / 0 |
| refusal | – | – | – | – | – | – | 0 / 14 (+0.14) | 0 / 25 (+0.11) |
| context | 100.0% / 50.0% (1) | – | – | 100.0% / 60.0% (1) | – | – | 0 / 0 | 0 / 0 |
| trace | – | – | – | 40.0% / 38.9% (20) | – | – | – | – |
| warden | 41.2% / 29.9% (17) | – | – | – | 0.0% of 2 | – | 5 (−0.52) / 0 | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibix3+nightwatchx2+sightingx9 | 18 | 2.95 | 4.36 | – | – | – | – | – | 3 |
| item:alibix5+nightwatchx3+sightingx6+trace | 18 | 2.85 | 5.44 | – | – | −2.57 (2) | – | – | 2 |
| item:alibix5+nightwatchx5+sightingx9+trace | 16 | 2.76 | 4.85 | – | – | – | – | – | 4 |
| core:archivist+confessor+dowserx4+lamplighterx5+nightwatchx5+psychologist+rumormonger+seerx3+sightingx6 | 18 | 2.66 | 5.87 | – | – | – | – | – | 2 |
| item:alibix2+lamplighterx3+nightwatchx3+sightingx7+tracex3 | 18 | 2.55 | 5.46 | – | – | −3.10 (2) | – | – | 2 |
| core:alibix6+archivist+clerk+confessorx3+monitorx3+sightingx13+surveyor+tracex3 | 18 | 2.29 | 6.73 | – | – | – | – | – | 0 |
| core:alibi+clerk+confessorx3+dowserx2+lamplighterx4+nightwatchx2+rumormonger+sightingx8+surveyor | 17 | 2.26 | 4.52 | – | – | – | – | – | 2 |
| item:lamplighterx2+nightwatchx3+sightingx2 | 17 | 2.26 | 5.53 | – | – | −0.89 (1) | – | – | 5 |
| item:alibix2+lamplighterx5+nightwatchx3+refusalx2+sightingx8+tracex2 | 17 | 2.23 | 5.49 | – | – | – | – | – | 3 |
| item:alibix2+lamplighterx4+nightwatchx4+sightingx11 | 17 | 2.21 | 5.27 | – | – | −0.79 (1) | – | – | 4 |
| item:alibix4+lamplighter+nightwatch+sightingx5+trace | 14 | 2.20 | 3.46 | – | – | – | – | – | 0 |
| core:alibi+archivist+clerk+confessorx2+dowser+nightwatchx3+rumormonger+seerx3+sightingx9+surveyor | 18 | 2.20 | 5.84 | – | +2.31 (1) | – | 0.0% | 0.0% | 0 |
| item:alibix6+lamplighterx5+nightwatchx5+refusalx2+sightingx9+trace | 18 | 2.14 | 5.35 | – | – | – | – | – | 4 |
| item:alibi+lamplighterx2+nightwatchx2+sightingx6+tracex2 | 18 | 2.09 | 5.11 | – | – | −1.69 (2) | – | – | 2 |
| item:alibix3+coverage+lamplighterx4+nightwatchx2+sightingx11+trace | 18 | 2.08 | 4.99 | – | – | – | – | – | 2 |
| core:archivist+dowserx3+psychologistx2+registrarx4+rumormonger+surveyor | 17 | 2.05 | 6.25 | +6.24 (2) | – | – | 100.0% | 50.0% | 3 |
| core:archivist+confessor+dowserx3+martyr+rumormonger+surveyor | 17 | 2.05 | 4.31 | – | +1.27 (1) | – | 0.0% | 0.0% | 6 |
| item:alibix5+lamplighterx2+nightwatchx3+sightingx5+tracex2 | 18 | 2.04 | 5.47 | – | – | – | – | – | 4 |
| item:alibi+lamplighterx4+refusal+sightingx7+tracex2+warden | 45 | 2.03 | 8.35 | – | – | −1.01 (3) | – | – | 10 |
| item:alibix6+nightwatchx2+refusal+sightingx6 | 17 | 2.03 | 4.88 | – | – | – | – | – | 2 |
| item:alibix5+nightwatchx4+sightingx8 | 17 | 2.00 | 5.00 | – | – | – | – | – | 3 |
| item:alibi+lamplighterx4+nightwatchx4+sightingx11 | 17 | 2.00 | 5.06 | – | – | – | – | – | 5 |
| item:alibix2+nightwatchx2+refusal+sightingx5+trace | 18 | 1.99 | 6.78 | – | – | – | – | – | 4 |
| item:alibix5+coverage+lamplighterx5+nightwatchx2+sightingx12+trace | 27 | 1.99 | 4.90 | – | – | – | – | – | 1 |
| item:alibix5+nightwatchx4+sightingx7+trace | 26 | 1.97 | 5.15 | – | – | −3.74 (1) | – | – | 5 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| player:alibi+archivist+claim+refusal+sightingx2 | 13 | 1.20 | 1.51 | – | – | – | – | – | 0 |
| npc:clerk+dowserx3+magistratex2+nightwatch+rumormonger | 17 | 0.73 | 2.12 | – | – | – | – | – | 8 |
| npc:chronicler+confessor+dowser+nightwatch+rumormonger | 10 | 0.63 | 2.71 | – | – | – | – | – | 3 |
| npc:archivist+clerk+magistratex2+nightwatchx2+registrar | 17 | 0.60 | 1.43 | – | – | – | – | – | 5 |
| player:archivist+claim | 59 | 0.60 | 2.23 | – | – | −0.06 (4) | – | – | 2 |
| player:alibi+claim+contextx2+coverage+locationx4+refusal | 20 | 0.58 | 0.68 | – | – | – | – | – | 0 |
| npc:augurx4+confessorx2+dowserx2+gravedigger+registrarx2+rumormonger | 40 | 0.54 | 1.98 | – | +1.98 (1) | – | 0.0% | 0.0% | 7 |
| player:claim+contextx7+eveningx2+locationx10 | 14 | 0.54 | 1.32 | +0.46 (3) | +0.08 (2) | – | 60.0% | 33.3% | 4 |
| npc:archivist+confessor+nightwatch+sighting | 27 | 0.50 | 3.75 | +0.10 (4) | +0.07 (3) | −0.11 (2) | 57.1% | 39.0% | 2 |
| player:claim+context+locationx2+nightwatch+sighting | 12 | 0.50 | 1.02 | – | – | – | – | – | 0 |
| npc:alibi+claim+dowserx2+magistrate+sighting | 27 | 0.49 | 1.98 | – | +0.08 (2) | – | 0.0% | 0.0% | 7 |
| npc:augurx4+surveyor | 17 | 0.49 | 2.20 | +0.42 (2) | – | – | 100.0% | 50.0% | 9 |
| npc:clerk+confessor+gravediggerx2+rumormonger+sighting | 22 | 0.47 | 2.45 | – | – | – | – | – | 8 |
| npc:dowserx3+gravediggerx2+registrar | 16 | 0.47 | 2.27 | +0.18 (3) | +0.23 (2) | −0.31 (3) | 60.0% | 75.0% | 2 |
| npc:dowser+rumormonger+surveyor+warden | 11 | 0.46 | 1.83 | – | +0.12 (1) | – | 0.0% | 25.0% | 2 |
| npc:archivist+chronicler+dowser+nightwatch+registrarx3+rumormonger | 14 | 0.46 | 1.79 | +0.33 (2) | – | – | 100.0% | 100.0% | 4 |
| npc:archivist+dowser+gravediggerx2+registrar | 14 | 0.46 | 1.81 | – | – | – | – | – | 4 |
| player:archivist+claim+refusal+sighting | 29 | 0.46 | 1.74 | +0.06 (1) | +0.05 (2) | −0.05 (1) | 33.3% | 15.0% | 2 |
| npc:dowserx4+rumormonger | 21 | 0.45 | 2.37 | +0.31 (3) | +0.50 (1) | −0.31 (1) | 75.0% | 75.0% | 9 |
| npc:archivist+dowserx3+magistrate+rumormonger+surveyor | 42 | 0.45 | 2.76 | – | +0.43 (6) | – | 0.0% | 0.0% | 12 |
| player:contextx5+eveningx4+locationx6 | 10 | 0.44 | 0.80 | +0.13 (3) | – | – | 100.0% | 33.3% | 2 |
| npc:confessor+nightwatchx3+rumormonger | 18 | 0.44 | 1.14 | – | +0.24 (4) | −0.32 (2) | 0.0% | 25.0% | 4 |
| npc:archivist+rumormonger+secret_claim | 18 | 0.43 | 2.18 | – | +0.15 (1) | −0.06 (2) | 0.0% | 50.0% | 4 |
| player:alibi+claim+contextx3+location+sighting+trace | 10 | 0.43 | 0.83 | – | – | – | – | – | 5 |
| player:alibi+claim+clerk+contextx2+nightwatch+sighting+trace | 15 | 0.42 | 0.62 | – | – | – | – | – | 0 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: 10 NPCs, bot insight 1.0: 39 (first 100468, 100469, 100470, 100471, 100472, 100473, 100474, 100475, 100476, 100477)
- Failed games (crash or timeout): 7 — seeds 100214 (timeout), 100994 (timeout), 100349 (timeout), 100069 (timeout), 100027 (timeout), 100352 (timeout), 100518 (timeout)
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 352.8 | 761.8 | 1772.6 |
| 10 NPCs, passive | 106.5 | 250.3 | 1436.9 |

Slowest seeds: 100086 (10 NPCs bot, 1773 s), 100130 (10 NPCs bot, 1592 s), 100096 (10 NPCs bot, 1574 s), 100089 (10 NPCs bot, 1512 s), 100716 (10 NPCs bot, 1500 s), 100414 (10 NPCs bot, 1473 s), 100903 (10 NPCs passive, 1437 s), 100545 (10 NPCs bot, 1378 s), 100530 (10 NPCs bot, 1367 s), 100043 (10 NPCs bot, 1347 s), 100170 (10 NPCs bot, 1334 s), 100206 (10 NPCs bot, 1322 s), 100198 (10 NPCs bot, 1289 s), 100863 (10 NPCs bot, 1287 s), 100876 (10 NPCs bot, 1272 s), 100511 (10 NPCs bot, 1262 s), 100180 (10 NPCs bot, 1261 s), 100078 (10 NPCs bot, 1241 s), 100696 (10 NPCs bot, 1227 s), 100847 (10 NPCs bot, 1218 s)

