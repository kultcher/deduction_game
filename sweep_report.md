# Balance sweep report

Records: 3970 games, 9 failed, 0 stuck (left out of the rates). Commit(s): `97a8728aa5`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 7 NPCs, bot insight 1.0 | 1000 | 63.5% (60.5%–66.4%) | 3.20 | 0.52 | 1.20 | 2.44 | 4.6% | 0.08 |
| 7 NPCs, passive | 1000 | 30.8% (28.0%–33.7%) | 3.83 | 0.80 | 0.74 | 2.71 | 1.6% | 0.08 |
| 10 NPCs, bot insight 1.0 | 991 | 63.8% (60.7%–66.7%) | 4.36 | 0.82 | 1.97 | 2.51 | 4.9% | 0.15 |
| 10 NPCs, passive | 979 | 33.5% (30.6%–36.5%) | 4.90 | 1.25 | 1.40 | 2.83 | 2.3% | 0.19 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 7 NPCs, bot insight 1.0 | 4.50 | 19.2% | 26.6% | 1.84 | 14.0% | 13.5% | 12.1% |
| 7 NPCs, passive | 6.35 | 16.3% | 41.9% | 3.02 | 23.4% | 23.2% | 21.7% |
| 10 NPCs, bot insight 1.0 | 8.57 | 14.1% | 22.8% | 3.54 | 12.6% | 11.9% | 9.9% |
| 10 NPCs, passive | 10.84 | 11.2% | 34.9% | 5.05 | 23.3% | 23.0% | 19.6% |

### End reasons and solvability

**7 NPCs, bot insight 1.0** (n=1000)

- The Demon's host was executed.: 635 (63.5%)
- Only two townsfolk remain and the Demon still walks among them.: 364 (36.4%)
- Time ran out: the Demon survived 6 days.: 1 (0.1%)
- Demon evidence on the board: 99.0% of games; good win rate 63.2% of 990
- Demon evidence reachable: 65.5% of games; good win rate 55.9% of 655
- Neither: 0.7% of games; good win rate 100.0% of 7
- Deal fallback (guarantees or night-walker band not met): 0 games

**7 NPCs, passive** (n=1000)

- Only two townsfolk remain and the Demon still walks among them.: 690 (69.0%)
- The Demon's host was executed.: 308 (30.8%)
- Time ran out: the Demon survived 6 days.: 2 (0.2%)
- Demon evidence on the board: 53.9% of games; good win rate 37.8% of 539
- Demon evidence reachable: 99.4% of games; good win rate 30.4% of 994
- Neither: 0.5% of games; good win rate 100.0% of 5
- Deal fallback (guarantees or night-walker band not met): 0 games

**10 NPCs, bot insight 1.0** (n=991)

- The Demon's host was executed.: 632 (63.8%)
- Only two townsfolk remain and the Demon still walks among them.: 253 (25.5%)
- No good soul remains.: 106 (10.7%)
- Demon evidence on the board: 99.9% of games; good win rate 63.7% of 990
- Demon evidence reachable: 75.8% of games; good win rate 63.1% of 751
- Neither: 0.1% of games; good win rate 100.0% of 1
- Deal fallback (guarantees or night-walker band not met): 0 games

**10 NPCs, passive** (n=979)

- Only two townsfolk remain and the Demon still walks among them.: 331 (33.8%)
- The Demon's host was executed.: 328 (33.5%)
- No good soul remains.: 317 (32.4%)
- Time ran out: the Demon survived 8 days.: 3 (0.3%)
- Demon evidence on the board: 75.8% of games; good win rate 37.1% of 742
- Demon evidence reachable: 99.9% of games; good win rate 33.4% of 978
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 7 NPCs, bot insight 1.0

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 206 | 74.3% | 794 | 60.7% | +13.6 (+6.7 to +20.4) **\*** |
| martyr | 103 | 55.3% | 897 | 64.4% | -9.1 (-19.2 to +1.0) |
| chronicler | 97 | 55.7% | 903 | 64.3% | -8.7 (-19.0 to +1.7) |
| archivist | 445 | 58.9% | 555 | 67.2% | -8.3 (-14.3 to -2.3) **\*** |
| executor | 86 | 70.9% | 914 | 62.8% | +8.1 (-2.0 to +18.2) |
| dowser | 275 | 69.1% | 725 | 61.4% | +7.7 (+1.2 to +14.2) **\*** |
| augur | 184 | 69.6% | 816 | 62.1% | +7.4 (-0.0 to +14.9) |
| veteran | 110 | 70.0% | 890 | 62.7% | +7.3 (-1.8 to +16.4) |
| monitor | 126 | 69.8% | 874 | 62.6% | +7.3 (-1.4 to +15.9) |
| warden | 134 | 57.5% | 866 | 64.4% | -7.0 (-15.9 to +2.0) |
| magistrate | 80 | 57.5% | 920 | 64.0% | -6.5 (-17.8 to +4.7) |
| psychologist | 83 | 57.8% | 917 | 64.0% | -6.2 (-17.3 to +4.9) |
| registrar | 390 | 59.7% | 610 | 65.9% | -6.2 (-12.3 to -0.0) **\*** |
| sexton | 86 | 58.1% | 914 | 64.0% | -5.9 (-16.7 to +5.0) |
| lamplighter | 198 | 59.1% | 802 | 64.6% | -5.5 (-13.1 to +2.1) |
| rumormonger | 584 | 65.8% | 416 | 60.3% | +5.4 (-0.7 to +11.5) |
| confessor | 146 | 67.8% | 854 | 62.8% | +5.0 (-3.2 to +13.3) |
| medium | 182 | 59.9% | 818 | 64.3% | -4.4 (-12.3 to +3.4) |
| gravedigger | 257 | 61.1% | 743 | 64.3% | -3.2 (-10.1 to +3.6) |
| surveyor | 484 | 64.9% | 516 | 62.2% | +2.7 (-3.3 to +8.6) |
| seer | 164 | 64.6% | 836 | 63.3% | +1.4 (-6.7 to +9.4) |
| clerk | 580 | 62.9% | 420 | 64.3% | -1.4 (-7.4 to +4.7) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| poisoner | 229 | 55.9% | 771 | 65.8% | -9.9 (-17.1 to -2.6) **\*** |
| changeling | 270 | 69.6% | 730 | 61.2% | +8.4 (+1.9 to +14.9) **\*** |
| scion | 260 | 65.0% | 740 | 63.0% | +2.0 (-4.7 to +8.8) |
| revenant | 241 | 62.2% | 759 | 63.9% | -1.7 (-8.7 to +5.4) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 232 | 55.2% | 768 | 66.0% | -10.8 (-18.1 to -3.6) **\*** |
| marked | 266 | 68.4% | 734 | 61.7% | +6.7 (+0.1 to +13.3) **\*** |
| ill_omened | 266 | 67.7% | 734 | 62.0% | +5.7 (-0.9 to +12.3) |
| unrequited | 236 | 61.4% | 764 | 64.1% | -2.7 (-9.8 to +4.4) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 4 night-walkers | 102 | 62.7% | 898 | 63.6% | -0.8 (-10.7 to +9.1) |
| 3 night-walkers | 397 | 63.7% | 603 | 63.3% | +0.4 (-5.7 to +6.5) |
| 2 night-walkers | 501 | 63.5% | 499 | 63.5% | -0.1 (-6.0 to +5.9) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 584 | 2.3 | 17.3% | 12.0% | 92.8% |
| clerk | 580 | 2.4 | 15.0% | 13.8% | 95.0% |
| surveyor | 484 | 2.4 | 18.6% | 12.8% | 94.6% |
| archivist | 445 | 2.2 | 27.4% | 13.0% | 93.5% |
| registrar | 390 | 1.8 | 49.5% | 9.0% | 77.4% |
| dowser | 275 | 1.7 | 53.1% | 8.4% | 82.2% |
| gravedigger | 257 | 2.0 | 42.8% | 6.6% | 87.5% |
| nightwatch | 206 | 1.6 | 51.5% | 7.8% | 86.4% |
| lamplighter | 198 | 2.2 | 32.8% | 8.6% | 85.9% |
| augur | 184 | 2.0 | 48.4% | 4.3% | 84.8% |
| medium | 182 | 2.1 | 36.3% | 9.3% | 83.0% |
| seer | 164 | 1.9 | 52.4% | 5.5% | 86.6% |
| confessor | 146 | 1.8 | 46.6% | 10.3% | 87.0% |
| warden | 134 | 2.1 | 45.5% | 9.0% | 76.9% |
| monitor | 126 | 2.1 | 32.5% | 5.6% | 82.5% |
| veteran | 110 | 2.8 | 9.1% | 11.8% | 88.2% |
| martyr | 103 | 2.3 | 19.4% | 10.7% | 85.4% |
| chronicler | 97 | 2.4 | 27.8% | 13.4% | 62.9% |
| executor | 86 | 1.8 | 47.7% | 5.8% | 73.3% |
| sexton | 86 | 2.3 | 24.4% | 15.1% | 74.4% |
| psychologist | 83 | 2.1 | 31.3% | 10.8% | 80.7% |
| magistrate | 80 | 2.0 | 43.8% | 5.0% | 82.5% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 194 | 125 | 0.0% | 68.6% |
| nightwatch | 169 | 125 | 0.0% | 58.0% |
| lamplighter | 165 | 128 | 0.0% | 59.4% |
| medium | 162 | 101 | 0.0% | 66.0% |
| gravedigger | 113 | 45 | 2.7% | 59.3% |
| surveyor | 111 | 38 | 1.8% | 60.4% |
| dowser | 103 | 36 | 0.0% | 61.2% |
| warden | 93 | 88 | 0.0% | 60.2% |
| archivist | 90 | 42 | 5.6% | 68.9% |
| executor | 81 | 35 | 0.0% | 55.6% |
| clerk | 81 | 27 | 1.2% | 74.1% |
| psychologist | 77 | 28 | 0.0% | 59.7% |
| registrar | 77 | 34 | 0.0% | 66.2% |
| rumormonger | 76 | 26 | 9.2% | 60.5% |
| monitor | 73 | 27 | 0.0% | 61.6% |
| chronicler | 65 | 29 | 0.0% | 70.8% |
| magistrate | 60 | 18 | 0.0% | 50.0% |
| augur | 57 | 25 | 0.0% | 35.1% |
| seer | 51 | 18 | 0.0% | 37.3% |
| martyr | 19 | 3 | 0.0% | 63.2% |
| veteran | 16 | 0 | 0.0% | 62.5% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| demon + nightwatch | 206 | 74.3% | 794 | 60.7% | +13.6 (+6.7 to +20.4) |

### 7 NPCs, passive

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 206 | 44.7% | 794 | 27.2% | +17.5 (+10.0 to +24.9) **\*** |
| martyr | 103 | 16.5% | 897 | 32.4% | -15.9 (-23.7 to -8.1) **\*** |
| executor | 86 | 18.6% | 914 | 31.9% | -13.3 (-22.1 to -4.6) **\*** |
| dowser | 275 | 40.4% | 725 | 27.2% | +13.2 (+6.5 to +19.8) **\*** |
| medium | 182 | 23.1% | 818 | 32.5% | -9.4 (-16.4 to -2.5) **\*** |
| magistrate | 80 | 22.5% | 920 | 31.5% | -9.0 (-18.7 to +0.6) |
| sexton | 86 | 37.2% | 914 | 30.2% | +7.0 (-3.6 to +17.7) |
| monitor | 126 | 36.5% | 874 | 30.0% | +6.5 (-2.4 to +15.5) |
| lamplighter | 198 | 25.8% | 802 | 32.0% | -6.3 (-13.2 to +0.6) |
| veteran | 110 | 36.4% | 890 | 30.1% | +6.3 (-3.2 to +15.7) |
| psychologist | 83 | 25.3% | 917 | 31.3% | -6.0 (-15.8 to +3.8) |
| rumormonger | 584 | 28.4% | 416 | 34.1% | -5.7 (-11.6 to +0.1) |
| registrar | 390 | 27.9% | 610 | 32.6% | -4.7 (-10.5 to +1.1) |
| surveyor | 484 | 32.6% | 516 | 29.1% | +3.6 (-2.2 to +9.3) |
| chronicler | 97 | 27.8% | 903 | 31.1% | -3.3 (-12.7 to +6.1) |
| clerk | 580 | 31.7% | 420 | 29.5% | +2.2 (-3.6 to +8.0) |
| warden | 134 | 29.1% | 866 | 31.1% | -2.0 (-10.2 to +6.3) |
| augur | 184 | 29.9% | 816 | 31.0% | -1.1 (-8.5 to +6.2) |
| gravedigger | 257 | 31.5% | 743 | 30.6% | +1.0 (-5.6 to +7.5) |
| confessor | 146 | 31.5% | 854 | 30.7% | +0.8 (-7.3 to +9.0) |
| archivist | 445 | 31.0% | 555 | 30.6% | +0.4 (-5.4 to +6.1) |
| seer | 164 | 31.1% | 836 | 30.7% | +0.4 (-7.4 to +8.1) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| poisoner | 229 | 21.8% | 771 | 33.5% | -11.6 (-17.9 to -5.3) **\*** |
| changeling | 270 | 38.9% | 730 | 27.8% | +11.1 (+4.4 to +17.7) **\*** |
| revenant | 241 | 23.2% | 759 | 33.2% | -10.0 (-16.3 to -3.7) **\*** |
| scion | 260 | 37.3% | 740 | 28.5% | +8.8 (+2.1 to +15.5) **\*** |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 232 | 23.7% | 768 | 32.9% | -9.2 (-15.6 to -2.8) **\*** |
| ill_omened | 266 | 35.3% | 734 | 29.2% | +6.2 (-0.4 to +12.8) |
| unrequited | 236 | 34.3% | 764 | 29.7% | +4.6 (-2.3 to +11.5) |
| marked | 266 | 29.3% | 734 | 31.3% | -2.0 (-8.4 to +4.4) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 4 night-walkers | 102 | 36.3% | 898 | 30.2% | +6.1 (-3.7 to +15.9) |
| 2 night-walkers | 501 | 29.3% | 499 | 32.3% | -2.9 (-8.6 to +2.8) |
| 3 night-walkers | 397 | 31.2% | 603 | 30.5% | +0.7 (-5.1 to +6.6) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 584 | 2.9 | 19.0% | 21.9% | 95.0% |
| clerk | 580 | 3.0 | 18.3% | 23.4% | 95.3% |
| surveyor | 484 | 3.0 | 18.8% | 22.5% | 94.8% |
| archivist | 445 | 2.6 | 32.8% | 19.8% | 95.3% |
| registrar | 390 | 2.1 | 54.4% | 11.3% | 79.7% |
| dowser | 275 | 1.8 | 68.7% | 5.5% | 84.7% |
| gravedigger | 257 | 2.2 | 49.4% | 12.8% | 87.5% |
| nightwatch | 206 | 1.8 | 61.7% | 1.9% | 86.4% |
| lamplighter | 198 | 2.4 | 38.4% | 12.6% | 88.4% |
| augur | 184 | 2.1 | 56.5% | 9.8% | 80.4% |
| medium | 182 | 2.2 | 48.4% | 11.5% | 83.0% |
| seer | 164 | 1.9 | 65.9% | 3.7% | 82.9% |
| confessor | 146 | 2.2 | 52.1% | 9.6% | 89.0% |
| warden | 134 | 2.5 | 38.1% | 9.0% | 82.8% |
| monitor | 126 | 2.2 | 44.4% | 7.9% | 85.7% |
| veteran | 110 | 3.8 | 7.3% | 21.8% | 91.8% |
| martyr | 103 | 2.8 | 27.2% | 24.3% | 76.7% |
| chronicler | 97 | 2.6 | 24.7% | 22.7% | 70.1% |
| sexton | 86 | 2.5 | 31.4% | 20.9% | 73.3% |
| executor | 86 | 2.5 | 40.7% | 10.5% | 87.2% |
| psychologist | 83 | 2.5 | 33.7% | 16.9% | 80.7% |
| magistrate | 80 | 2.4 | 43.8% | 15.0% | 82.5% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 194 | 126 | 0.0% | 32.0% |
| nightwatch | 171 | 125 | 0.0% | 28.1% |
| lamplighter | 165 | 127 | 0.0% | 47.3% |
| medium | 163 | 101 | 0.6% | 36.2% |
| gravedigger | 118 | 45 | 1.7% | 26.3% |
| surveyor | 111 | 38 | 0.9% | 36.9% |
| dowser | 104 | 36 | 0.0% | 41.3% |
| warden | 94 | 87 | 0.0% | 39.4% |
| archivist | 89 | 42 | 3.4% | 27.0% |
| clerk | 86 | 27 | 8.1% | 52.3% |
| registrar | 80 | 34 | 1.2% | 42.5% |
| executor | 80 | 35 | 0.0% | 31.2% |
| psychologist | 78 | 28 | 0.0% | 39.7% |
| monitor | 75 | 27 | 0.0% | 38.7% |
| rumormonger | 75 | 26 | 4.0% | 48.0% |
| chronicler | 69 | 29 | 0.0% | 50.7% |
| magistrate | 64 | 18 | 0.0% | 32.8% |
| augur | 55 | 25 | 0.0% | 43.6% |
| seer | 51 | 18 | 0.0% | 21.6% |
| veteran | 16 | 0 | 0.0% | 31.2% |
| martyr | 16 | 2 | 0.0% | 56.2% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| demon + nightwatch | 206 | 44.7% | 794 | 27.2% | +17.5 (+10.0 to +24.9) |
| demon + dowser | 275 | 40.4% | 725 | 27.2% | +13.2 (+6.5 to +19.8) |
| demon + poisoner | 229 | 21.8% | 771 | 33.5% | -11.6 (-17.9 to -5.3) |
| changeling + demon | 270 | 38.9% | 730 | 27.8% | +11.1 (+4.4 to +17.7) |

### 10 NPCs, bot insight 1.0

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| dowser | 383 | 70.0% | 608 | 59.9% | +10.1 (+4.1 to +16.1) **\*** |
| chronicler | 216 | 56.5% | 775 | 65.8% | -9.3 (-16.7 to -1.9) **\*** |
| warden | 238 | 70.6% | 753 | 61.6% | +9.0 (+2.2 to +15.7) **\*** |
| surveyor | 519 | 59.7% | 472 | 68.2% | -8.5 (-14.4 to -2.5) **\*** |
| martyr | 227 | 58.1% | 764 | 65.4% | -7.3 (-14.5 to -0.0) **\*** |
| archivist | 527 | 66.0% | 464 | 61.2% | +4.8 (-1.2 to +10.8) |
| augur | 237 | 60.3% | 754 | 64.9% | -4.5 (-11.6 to +2.6) |
| psychologist | 177 | 67.2% | 814 | 63.0% | +4.2 (-3.5 to +11.9) |
| monitor | 238 | 66.8% | 753 | 62.8% | +4.0 (-2.9 to +10.9) |
| confessor | 262 | 61.5% | 729 | 64.6% | -3.2 (-10.0 to +3.7) |
| medium | 337 | 61.7% | 654 | 64.8% | -3.1 (-9.5 to +3.2) |
| lamplighter | 284 | 65.8% | 707 | 62.9% | +2.9 (-3.7 to +9.5) |
| sexton | 206 | 66.0% | 785 | 63.2% | +2.8 (-4.5 to +10.1) |
| executor | 161 | 61.5% | 830 | 64.2% | -2.7 (-10.9 to +5.5) |
| registrar | 464 | 62.5% | 527 | 64.9% | -2.4 (-8.4 to +3.6) |
| rumormonger | 591 | 64.6% | 400 | 62.5% | +2.1 (-4.0 to +8.2) |
| magistrate | 191 | 65.4% | 800 | 63.4% | +2.1 (-5.5 to +9.6) |
| veteran | 207 | 62.3% | 784 | 64.2% | -1.8 (-9.2 to +5.6) |
| nightwatch | 306 | 65.0% | 685 | 63.2% | +1.8 (-4.6 to +8.3) |
| gravedigger | 362 | 62.7% | 629 | 64.4% | -1.7 (-7.9 to +4.5) |
| seer | 209 | 62.7% | 782 | 64.1% | -1.4 (-8.8 to +6.0) |
| clerk | 595 | 64.0% | 396 | 63.4% | +0.6 (-5.5 to +6.8) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling | 502 | 66.1% | 489 | 61.3% | +4.8 (-1.2 to +10.8) |
| poisoner | 510 | 61.6% | 481 | 66.1% | -4.5 (-10.5 to +1.4) |
| revenant | 493 | 63.3% | 498 | 64.3% | -1.0 (-7.0 to +5.0) |
| scion | 477 | 64.2% | 514 | 63.4% | +0.7 (-5.3 to +6.7) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 242 | 59.5% | 749 | 65.2% | -5.6 (-12.7 to +1.4) |
| ill_omened | 256 | 67.2% | 735 | 62.6% | +4.6 (-2.1 to +11.3) |
| marked | 250 | 64.8% | 741 | 63.4% | +1.4 (-5.5 to +8.2) |
| unrequited | 243 | 63.4% | 748 | 63.9% | -0.5 (-7.5 to +6.4) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 3 night-walkers | 463 | 62.0% | 528 | 65.3% | -3.4 (-9.4 to +2.6) |
| 5 night-walkers | 172 | 66.3% | 819 | 63.2% | +3.0 (-4.8 to +10.8) |
| 4 night-walkers | 356 | 64.9% | 635 | 63.1% | +1.7 (-4.5 to +8.0) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 595 | 3.3 | 10.4% | 11.9% | 95.3% |
| rumormonger | 591 | 3.3 | 10.0% | 13.9% | 95.9% |
| archivist | 527 | 3.0 | 17.5% | 13.9% | 95.3% |
| surveyor | 519 | 3.4 | 9.4% | 14.5% | 96.5% |
| registrar | 464 | 2.7 | 28.2% | 11.4% | 90.1% |
| dowser | 383 | 2.1 | 54.0% | 6.3% | 88.0% |
| gravedigger | 362 | 2.3 | 41.2% | 9.9% | 92.0% |
| medium | 337 | 2.7 | 27.3% | 13.1% | 89.3% |
| nightwatch | 306 | 2.0 | 58.5% | 5.2% | 90.5% |
| lamplighter | 284 | 2.4 | 32.0% | 9.2% | 89.1% |
| confessor | 262 | 2.5 | 32.1% | 11.8% | 93.1% |
| monitor | 238 | 2.6 | 27.3% | 6.7% | 87.4% |
| warden | 238 | 2.6 | 32.8% | 12.6% | 89.1% |
| augur | 237 | 2.5 | 31.6% | 7.2% | 87.8% |
| martyr | 227 | 2.9 | 11.5% | 10.1% | 93.0% |
| chronicler | 216 | 3.3 | 11.6% | 13.9% | 82.9% |
| seer | 209 | 2.4 | 37.8% | 7.7% | 90.9% |
| veteran | 207 | 3.7 | 6.3% | 15.5% | 95.2% |
| sexton | 206 | 2.8 | 20.4% | 15.0% | 82.0% |
| magistrate | 191 | 2.5 | 31.4% | 7.9% | 86.9% |
| psychologist | 177 | 2.7 | 22.0% | 9.0% | 89.3% |
| executor | 161 | 2.6 | 27.3% | 7.5% | 88.2% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 228 | 137 | 0.0% | 68.9% |
| archivist | 196 | 48 | 4.1% | 67.9% |
| surveyor | 195 | 34 | 4.6% | 64.6% |
| dowser | 191 | 50 | 0.0% | 71.2% |
| gravedigger | 188 | 43 | 1.6% | 64.9% |
| rumormonger | 173 | 32 | 6.9% | 65.3% |
| lamplighter | 165 | 109 | 0.6% | 67.3% |
| clerk | 155 | 33 | 4.5% | 65.2% |
| nightwatch | 151 | 78 | 0.7% | 47.7% |
| medium | 144 | 95 | 0.7% | 70.8% |
| registrar | 143 | 36 | 2.8% | 80.4% |
| executor | 130 | 32 | 0.8% | 57.7% |
| magistrate | 126 | 27 | 0.8% | 57.9% |
| psychologist | 125 | 23 | 0.8% | 59.2% |
| seer | 115 | 35 | 0.0% | 57.4% |
| chronicler | 114 | 29 | 0.0% | 69.3% |
| warden | 110 | 98 | 0.9% | 69.1% |
| augur | 108 | 26 | 0.9% | 53.7% |
| monitor | 95 | 24 | 0.0% | 68.4% |
| martyr | 40 | 1 | 2.5% | 55.0% |
| veteran | 18 | 0 | 0.0% | 83.3% |
| sexton | 17 | 1 | 0.0% | 76.5% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| demon + dowser | 383 | 70.0% | 608 | 59.9% | +10.1 (+4.1 to +16.1) |

### 10 NPCs, passive

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| dowser | 376 | 43.1% | 603 | 27.5% | +15.6 (+9.4 to +21.7) **\*** |
| nightwatch | 304 | 43.4% | 675 | 29.0% | +14.4 (+7.8 to +20.9) **\*** |
| chronicler | 214 | 26.6% | 765 | 35.4% | -8.8 (-15.6 to -2.0) **\*** |
| monitor | 237 | 39.7% | 742 | 31.5% | +8.1 (+1.1 to +15.2) **\*** |
| warden | 238 | 38.7% | 741 | 31.8% | +6.8 (-0.2 to +13.8) |
| registrar | 457 | 30.2% | 522 | 36.4% | -6.2 (-12.1 to -0.3) **\*** |
| gravedigger | 359 | 29.8% | 620 | 35.6% | -5.8 (-11.9 to +0.2) |
| augur | 236 | 29.2% | 743 | 34.9% | -5.6 (-12.4 to +1.1) |
| medium | 332 | 29.8% | 647 | 35.4% | -5.6 (-11.7 to +0.6) |
| clerk | 588 | 31.3% | 391 | 36.8% | -5.5 (-11.6 to +0.5) |
| veteran | 204 | 29.4% | 775 | 34.6% | -5.2 (-12.3 to +1.9) |
| sexton | 197 | 37.6% | 782 | 32.5% | +5.1 (-2.4 to +12.6) |
| confessor | 257 | 30.0% | 722 | 34.8% | -4.8 (-11.4 to +1.8) |
| magistrate | 187 | 30.5% | 792 | 34.2% | -3.7 (-11.1 to +3.6) |
| executor | 158 | 31.0% | 821 | 34.0% | -3.0 (-10.9 to +4.9) |
| archivist | 522 | 34.9% | 457 | 31.9% | +2.9 (-3.0 to +8.8) |
| psychologist | 176 | 31.8% | 803 | 33.9% | -2.1 (-9.7 to +5.6) |
| lamplighter | 279 | 34.4% | 700 | 33.1% | +1.3 (-5.3 to +7.8) |
| martyr | 227 | 32.6% | 752 | 33.8% | -1.2 (-8.1 to +5.8) |
| seer | 208 | 34.1% | 771 | 33.3% | +0.8 (-6.5 to +8.1) |
| rumormonger | 582 | 33.3% | 397 | 33.8% | -0.4 (-6.4 to +5.6) |
| surveyor | 515 | 33.4% | 464 | 33.6% | -0.2 (-6.1 to +5.7) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| poisoner | 497 | 31.0% | 482 | 36.1% | -5.1 (-11.0 to +0.8) |
| scion | 475 | 36.0% | 504 | 31.2% | +4.8 (-1.1 to +10.8) |
| changeling | 499 | 35.3% | 480 | 31.7% | +3.6 (-2.3 to +9.5) |
| revenant | 487 | 31.8% | 492 | 35.2% | -3.3 (-9.2 to +2.6) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 238 | 22.3% | 741 | 37.1% | -14.8 (-21.2 to -8.5) **\*** |
| ill_omened | 254 | 41.7% | 725 | 30.6% | +11.1 (+4.2 to +18.0) **\*** |
| unrequited | 238 | 38.7% | 741 | 31.8% | +6.8 (-0.2 to +13.8) |
| marked | 249 | 30.9% | 730 | 34.4% | -3.5 (-10.2 to +3.2) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 5 night-walkers | 168 | 42.3% | 811 | 31.7% | +10.6 (+2.4 to +18.7) **\*** |
| 3 night-walkers | 461 | 29.7% | 518 | 36.9% | -7.2 (-13.0 to -1.3) **\*** |
| 4 night-walkers | 350 | 34.3% | 629 | 33.1% | +1.2 (-5.0 to +7.4) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 588 | 3.8 | 13.1% | 21.3% | 95.9% |
| rumormonger | 582 | 3.8 | 10.8% | 24.7% | 97.1% |
| archivist | 522 | 3.4 | 18.4% | 18.8% | 94.3% |
| surveyor | 515 | 3.9 | 9.3% | 23.9% | 96.7% |
| registrar | 457 | 2.7 | 37.0% | 14.0% | 92.1% |
| dowser | 376 | 2.1 | 57.4% | 10.9% | 91.5% |
| gravedigger | 359 | 2.5 | 43.7% | 13.9% | 91.4% |
| medium | 332 | 3.1 | 22.9% | 20.5% | 91.0% |
| nightwatch | 304 | 2.1 | 60.2% | 5.3% | 88.5% |
| lamplighter | 279 | 2.7 | 30.5% | 9.7% | 87.8% |
| confessor | 257 | 2.6 | 35.4% | 17.9% | 92.6% |
| warden | 238 | 2.8 | 33.2% | 13.9% | 89.1% |
| monitor | 237 | 3.1 | 25.7% | 10.5% | 89.9% |
| augur | 236 | 2.8 | 38.1% | 7.2% | 85.6% |
| martyr | 227 | 3.3 | 14.5% | 17.6% | 91.2% |
| chronicler | 214 | 3.4 | 8.9% | 22.9% | 90.2% |
| seer | 208 | 2.5 | 45.2% | 10.1% | 90.9% |
| veteran | 204 | 4.3 | 4.9% | 28.9% | 98.5% |
| sexton | 197 | 3.1 | 24.4% | 20.3% | 85.3% |
| magistrate | 187 | 2.7 | 35.3% | 11.2% | 88.8% |
| psychologist | 176 | 3.2 | 21.0% | 22.2% | 90.9% |
| executor | 158 | 3.3 | 23.4% | 17.7% | 89.2% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 231 | 133 | 0.9% | 39.0% |
| dowser | 195 | 49 | 2.6% | 48.2% |
| surveyor | 195 | 35 | 7.2% | 46.2% |
| archivist | 187 | 48 | 1.6% | 45.5% |
| gravedigger | 187 | 43 | 0.5% | 41.7% |
| rumormonger | 168 | 31 | 4.8% | 51.2% |
| lamplighter | 166 | 110 | 1.8% | 47.6% |
| clerk | 158 | 33 | 7.0% | 48.7% |
| nightwatch | 152 | 75 | 2.0% | 30.9% |
| medium | 144 | 95 | 0.0% | 47.9% |
| registrar | 140 | 34 | 0.7% | 60.7% |
| executor | 134 | 32 | 0.7% | 40.3% |
| magistrate | 124 | 28 | 0.0% | 47.6% |
| psychologist | 123 | 22 | 0.0% | 39.8% |
| chronicler | 118 | 29 | 0.0% | 51.7% |
| seer | 117 | 36 | 0.0% | 53.8% |
| warden | 106 | 94 | 0.0% | 42.5% |
| augur | 102 | 26 | 0.0% | 41.2% |
| monitor | 94 | 25 | 0.0% | 48.9% |
| martyr | 39 | 0 | 5.1% | 43.6% |
| veteran | 18 | 0 | 0.0% | 44.4% |
| sexton | 17 | 1 | 0.0% | 58.8% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| demon + dowser | 376 | 43.1% | 603 | 27.5% | +15.6 (+9.4 to +21.7) |
| demon + nightwatch | 304 | 43.4% | 675 | 29.0% | +14.4 (+7.8 to +20.9) |
| clerk + registrar | 286 | 25.2% | 693 | 36.9% | -11.8 (-17.9 to -5.6) |
| dowser + poisoner | 207 | 41.5% | 772 | 31.3% | +10.2 (+2.7 to +17.7) |

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|
| 7 | 7 NPCs, bot insight 1.0 | 1000 | 411 (41.1%) | 84 (8.4%) | 224 | 281 |
| 10 | 10 NPCs, bot insight 1.0 | 970 | 368 (37.9%) | 73 (7.5%) | 252 | 277 |

## Watch list (Michael, Dec 13)

The items under "Watch in the next sweeps" in docs/balance_sweep.md, with the reference figure where there is one. Claim worth is the public record's (Evil.public_claim_value), the Warden kept apart. Records from before the watch are skipped.

### 7 NPCs, bot insight 1.0 (n=1000)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 50 | 26.0% | – |
| One kill night survived | 152 | 45.4% | 36% |
| Two or more | 21 | 47.6% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 661 | 499 | 75.5% | 65% |
| Mid claim (worth 3) | 862 | 495 | 57.4% | 41% |
| Low claim (worth 2) | 295 | 132 | 44.7% | – |
| Claim worth nothing now (spent, Martyr, ...) | 3276 | 590 | 18.0% | – |
| The Warden | 83 | 59 | 71.1% | 22% |
| Never claimed | 3320 | 454 | 13.7% | 8% |

- Strong good claimants hanged: 71 of 829 (8.6%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.52 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 245, Minion 200, both 4, neither 75 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 333 (0.10 a day across the town; reference about 0.4). Good askers naming evil: 220 of 241 (91.3%) (reference 81%).
- Lookouts kept by the player (bot cells only): 1735; saw someone 1044; saw the Demon 628.
- Vouches for a claim: 0.16 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.18 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 24.
- Readings about others doubted: 0.18 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 15.66 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.00 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 474 of 726 (65.3%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 2456 kill choices (46 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 262 of 2410 (10.9%), and to spare its Demon frame in 502 of 2410 (20.8%).
- Evil reworking a made-up reading: 33 of 3391 (1.0%) of the checked readings (3455 made up, 64 never checked). Of the rest: kept 2973, slipped through unnoticed 181, held back 202, told true instead 2.
- "I lost the thread" in answer to a presented case: 310 of 14282 (2.2%) of fresh hearings ("that doesn't square with what I know": 101, apart).
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.188, good 0.112, evil/good 1.68× (target about 1.5×, #1106). Of all accusations: evil 1110 of 3052 (36.4%), good 1343 of 4769 (28.2%). Evil borrowed the town's reason: 1329; held its tongue: 864.
- The Revenant as evil's frame (#1107): dealt in 241 game(s); evil switched to it in 239 of 241 (99.2%); hanged in 87, with its curse ready in 85; evil won 91 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 271 of 14978 (1.8%) of good votes (2113 carried the preference); in 198 of 1000 (19.8%) games.

**Case reach by badge** (each listener's first hearing of a presented case)

| Badge | Hearings | Accept / partial / reject | Mean move toward the claim | Moved against | Cards push against | Voted on the target that day | Voted yes | Of those votes, near the line |
|---|---|---|---|---|---|---|---|---|
| strong | 615 | 478 / 77 / 60 | +0.155 | 1.1% | 11.5% | 556 | 94.2% | 2.7% |
| damning | 30 | 19 / 7 / 4 | +0.086 | 6.7% | 0.0% | 25 | 100.0% | 0.0% |
| moderate | 1659 | 1115 / 297 / 247 | +0.120 | 1.6% | 11.0% | 1452 | 82.1% | 7.4% |
| weak | 4740 | 1407 / 1650 / 1683 | +0.048 | 1.9% | 4.3% | 2874 | 64.4% | 12.9% |
| contradicts | 31 | 0 / 12 / 19 | +0.008 | 25.8% | 3.2% | 23 | 69.6% | 8.7% |
| ungraded | 2071 | 531 / 169 / 1371 | +0.016 | 9.5% | 0.0% | 2043 | 82.5% | 7.0% |
| none | 1250 | 145 / 352 / 753 | +0.022 | 5.0% | 1.4% | 961 | 73.2% | 10.1% |

Near-the-line carry is a stand-in (no dry votes): of the listeners who voted on the case's target the same day, how many voted yes and how many sat within 0.05 of the line. It shows who was carried, not a before and after.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 114 | 436 | 3.82 |
| damning | 3 | 11 | 3.67 |
| moderate | 310 | 1014 | 3.27 |
| weak | 950 | 2164 | 2.28 |
| contradicts | 218 | 366 | 1.68 |
| none | 1673 | 2715 | 1.62 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| nightwatch | 554 | 25.5% | – |
| lamplighter | 541 | 40.3% | 18.5% |
| dowser | 236 | 34.3% | 29.6% |
| seer | 153 | 4.6% | 50.0% |
| surveyor | 112 | 20.5% | 50.0% |
| archivist | 93 | 0.0% | – |
| clerk | 81 | 6.2% | – |
| gravedigger | 68 | 41.2% | – |

### 7 NPCs, passive (n=1000)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 15 | 33.3% | – |
| One kill night survived | 182 | 48.4% | 36% |
| Two or more | 31 | 61.3% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 847 | 635 | 75.0% | 65% |
| Mid claim (worth 3) | 1216 | 676 | 55.6% | 41% |
| Low claim (worth 2) | 424 | 193 | 45.5% | – |
| Claim worth nothing now (spent, Martyr, ...) | 4573 | 951 | 20.8% | – |
| The Warden | 121 | 81 | 66.9% | 22% |
| Never claimed | 3584 | 507 | 14.1% | 8% |

- Strong good claimants hanged: 57 of 825 (6.9%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.80 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 275, Minion 437, both 0, neither 85 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.19 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.23 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 29.
- Readings about others doubted: 0.20 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 11.35 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.01 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 474 of 726 (65.3%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 3148 kill choices (45 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 409 of 3103 (13.2%), and to spare its Demon frame in 556 of 3103 (17.9%).
- Evil reworking a made-up reading: 57 of 4264 (1.3%) of the checked readings (4336 made up, 72 never checked). Of the rest: kept 3685, slipped through unnoticed 247, held back 268, told true instead 7.
- "I lost the thread": no presented cases heard in this cell.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.194, good 0.117, evil/good 1.66× (target about 1.5×, #1106). Of all accusations: evil 1416 of 4040 (35.0%), good 1524 of 5610 (27.2%). Evil borrowed the town's reason: 1606; held its tongue: 985.
- The Revenant as evil's frame (#1107): dealt in 241 game(s); evil switched to it in 241 of 241 (100.0%); hanged in 112, with its curse ready in 111; evil won 185 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 217 of 18789 (1.2%) of good votes (1783 carried the preference); in 162 of 1000 (16.2%) games.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 291 | 865 | 2.97 |
| damning | 19 | 53 | 2.79 |
| moderate | 819 | 1985 | 2.42 |
| weak | 1860 | 3616 | 1.94 |
| contradicts | 253 | 396 | 1.57 |
| none | 3104 | 5253 | 1.69 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| nightwatch | 676 | 18.5% | – |
| lamplighter | 625 | 42.2% | 19.1% |
| dowser | 266 | 35.0% | 30.0% |
| seer | 164 | 1.2% | 50.0% |
| surveyor | 111 | 19.8% | 50.0% |
| archivist | 91 | 0.0% | – |
| clerk | 87 | 2.3% | – |
| gravedigger | 84 | 47.6% | – |

### 10 NPCs, bot insight 1.0 (n=991)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 77 | 19.5% | – |
| One kill night survived | 395 | 39.7% | 36% |
| Two or more | 195 | 44.6% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 1400 | 830 | 59.3% | 65% |
| Mid claim (worth 3) | 2067 | 888 | 43.0% | 41% |
| Low claim (worth 2) | 820 | 269 | 32.8% | – |
| Claim worth nothing now (spent, Martyr, ...) | 5741 | 779 | 13.6% | – |
| The Warden | 235 | 113 | 48.1% | 22% |
| Never claimed | 6102 | 442 | 7.2% | 8% |

- Strong good claimants hanged: 104 of 1256 (8.3%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.82 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 292, Minion 281, both 1, neither 241 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 662 (0.15 a day across the town; reference about 0.4). Good askers naming evil: 491 of 569 (86.3%) (reference 81%).
- Lookouts kept by the player (bot cells only): 2685; saw someone 1873; saw the Demon 941.
- Vouches for a claim: 0.41 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.42 a game.
- Vouches caught (someone saw the subject out): 2, in 4 catches; lies about another rebutted at the meeting: 163.
- Readings about others doubted: 0.61 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 27.82 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.05 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 434 of 672 (64.6%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 3555 kill choices (77 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 275 of 3478 (7.9%), and to spare its Demon frame in 756 of 3478 (21.7%).
- Evil reworking a made-up reading: 83 of 6209 (1.3%) of the checked readings (6317 made up, 108 never checked). Of the rest: kept 5285, slipped through unnoticed 395, held back 431, told true instead 15.
- "I lost the thread" in answer to a presented case: 1440 of 30554 (4.7%) of fresh hearings ("that doesn't square with what I know": 216, apart).
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.212, good 0.109, evil/good 1.94× (target about 1.5×, #1106). Of all accusations: evil 2352 of 5963 (39.4%), good 2309 of 8917 (25.9%). Evil borrowed the town's reason: 1965; held its tongue: 1654.
- The Revenant as evil's frame (#1107): dealt in 493 game(s); evil switched to it in 493 of 493 (100.0%); hanged in 233, with its curse ready in 218; evil won 181 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 1599 of 37754 (4.2%) of good votes (7827 carried the preference); in 612 of 991 (61.8%) games.

**Case reach by badge** (each listener's first hearing of a presented case)

| Badge | Hearings | Accept / partial / reject | Mean move toward the claim | Moved against | Cards push against | Voted on the target that day | Voted yes | Of those votes, near the line |
|---|---|---|---|---|---|---|---|---|
| strong | 1203 | 921 / 192 / 90 | +0.129 | 1.7% | 18.1% | 1142 | 93.9% | 2.8% |
| damning | 68 | 24 / 38 / 6 | +0.046 | 7.4% | 4.4% | 68 | 97.1% | 0.0% |
| moderate | 3489 | 2090 / 860 / 539 | +0.098 | 2.3% | 12.4% | 3078 | 81.4% | 7.8% |
| weak | 8199 | 1872 / 3079 / 3248 | +0.041 | 1.9% | 4.3% | 5162 | 60.2% | 11.4% |
| contradicts | 94 | 7 / 28 / 59 | +0.013 | 19.1% | 0.0% | 77 | 71.4% | 9.1% |
| ungraded | 4860 | 1230 / 481 / 3149 | +0.023 | 11.0% | 0.0% | 4817 | 78.8% | 7.0% |
| none | 3409 | 354 / 1142 / 1913 | +0.021 | 6.8% | 2.4% | 2806 | 74.8% | 8.1% |

Near-the-line carry is a stand-in (no dry votes): of the listeners who voted on the case's target the same day, how many voted yes and how many sat within 0.05 of the line. It shows who was carried, not a before and after.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 178 | 893 | 5.02 |
| damning | 15 | 72 | 4.80 |
| moderate | 628 | 2619 | 4.17 |
| weak | 1610 | 4744 | 2.95 |
| contradicts | 332 | 651 | 1.96 |
| none | 3721 | 7605 | 2.04 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| lamplighter | 672 | 37.5% | 14.5% |
| nightwatch | 657 | 11.1% | – |
| dowser | 612 | 37.9% | 27.5% |
| seer | 435 | 20.5% | 50.0% |
| gravedigger | 269 | 44.2% | – |
| surveyor | 199 | 29.1% | 50.0% |
| archivist | 199 | 0.0% | – |
| clerk | 157 | 3.2% | – |

### 10 NPCs, passive (n=979)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 73 | 13.7% | – |
| One kill night survived | 425 | 40.0% | 36% |
| Two or more | 229 | 49.3% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 1564 | 921 | 58.9% | 65% |
| Mid claim (worth 3) | 2460 | 1031 | 41.9% | 41% |
| Low claim (worth 2) | 989 | 340 | 34.4% | – |
| Claim worth nothing now (spent, Martyr, ...) | 6930 | 1154 | 16.7% | – |
| The Warden | 292 | 130 | 44.5% | 22% |
| Never claimed | 6256 | 473 | 7.6% | 8% |

- Strong good claimants hanged: 141 of 1242 (11.4%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 1.25 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 452, Minion 464, both 0, neither 312 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.51 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.46 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 210.
- Readings about others doubted: 0.63 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 21.12 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.08 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 423 of 662 (63.9%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 4216 kill choices (99 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 375 of 4117 (9.1%), and to spare its Demon frame in 920 of 4117 (22.3%).
- Evil reworking a made-up reading: 122 of 7372 (1.7%) of the checked readings (7475 made up, 103 never checked). Of the rest: kept 6220, slipped through unnoticed 493, held back 514, told true instead 23.
- "I lost the thread": no presented cases heard in this cell.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.209, good 0.111, evil/good 1.88× (target about 1.5×, #1106). Of all accusations: evil 2683 of 7162 (37.5%), good 2455 of 9654 (25.4%). Evil borrowed the town's reason: 2364; held its tongue: 1785.
- The Revenant as evil's frame (#1107): dealt in 487 game(s); evil switched to it in 487 of 487 (100.0%); hanged in 247, with its curse ready in 237; evil won 332 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 1183 of 43782 (2.7%) of good votes (7292 carried the preference); in 522 of 979 (53.3%) games.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 451 | 2118 | 4.70 |
| damning | 70 | 273 | 3.90 |
| moderate | 1279 | 4912 | 3.84 |
| weak | 2622 | 6900 | 2.63 |
| contradicts | 404 | 772 | 1.91 |
| none | 5788 | 12153 | 2.10 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| lamplighter | 799 | 35.4% | 15.3% |
| nightwatch | 751 | 11.5% | – |
| dowser | 694 | 36.5% | 27.6% |
| seer | 467 | 18.0% | 50.0% |
| gravedigger | 301 | 50.2% | – |
| surveyor | 198 | 28.3% | 50.0% |
| archivist | 190 | 0.0% | – |
| clerk | 160 | 3.1% | – |

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 7 NPCs, bot insight 1.0 (n=1000 games, 12812 good votes)

- Yes: 6574 (51.3%). Close: 1304 (10.2%). Pivotal: 2955 (23.1%); close and pivotal: 328 (2.6%).
- After a case about the nominee that day: 6562 votes, 4722 (72.0%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 6276 | 1432 |
| shared_execution_priority | 930 | 181 |
| town_pressure | 871 | 204 |
| player_votes_yes | 412 | 119 |
| prefers_block | 271 | 152 |
| self_nomination | 233 | 13 |
| revenant_curse | 163 | 36 |
| player_votes_no | 96 | 22 |
| gravedigger_wants_hanging | 57 | 10 |
| ill_omened_cost | 30 | 9 |
| trusts_nominee | 27 | 10 |
| resentment | 9 | 4 |
| distrusts_nominator | 3 | 2 |

### 7 NPCs, passive (n=1000 games, 15345 good votes)

- Yes: 6951 (45.3%). Close: 2035 (13.3%). Pivotal: 4394 (28.6%); close and pivotal: 491 (3.2%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 6934 | 2403 |
| town_pressure | 1516 | 470 |
| shared_execution_priority | 1516 | 291 |
| self_nomination | 473 | 22 |
| player_votes_no | 371 | 126 |
| prefers_block | 217 | 78 |
| revenant_curse | 177 | 24 |
| gravedigger_wants_hanging | 100 | 17 |
| ill_omened_cost | 32 | 11 |
| trusts_nominee | 28 | 15 |
| resentment | 16 | 5 |
| distrusts_nominator | 2 | 2 |

### 10 NPCs, bot insight 1.0 (n=991 games, 33774 good votes)

- Yes: 16216 (48.0%). Close: 2932 (8.7%). Pivotal: 5822 (17.2%); close and pivotal: 622 (1.8%).
- After a case about the nominee that day: 14469 votes, 10197 (70.5%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 14062 | 2679 |
| shared_execution_priority | 1954 | 346 |
| town_pressure | 1904 | 417 |
| prefers_block | 1599 | 597 |
| player_votes_yes | 974 | 228 |
| self_nomination | 398 | 14 |
| revenant_curse | 219 | 38 |
| player_votes_no | 207 | 50 |
| gravedigger_wants_hanging | 112 | 23 |
| trusts_nominee | 93 | 22 |
| ill_omened_cost | 70 | 20 |
| resentment | 27 | 9 |
| distrusts_nominator | 12 | 6 |

### 10 NPCs, passive (n=979 games, 38304 good votes)

- Yes: 16004 (41.8%). Close: 4071 (10.6%). Pivotal: 6844 (17.9%); close and pivotal: 780 (2.0%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 15635 | 3893 |
| town_pressure | 2959 | 726 |
| shared_execution_priority | 2782 | 481 |
| prefers_block | 1183 | 272 |
| player_votes_no | 914 | 237 |
| self_nomination | 733 | 17 |
| revenant_curse | 261 | 36 |
| gravedigger_wants_hanging | 153 | 22 |
| trusts_nominee | 85 | 26 |
| ill_omened_cost | 73 | 17 |
| resentment | 35 | 10 |
| distrusts_nominator | 9 | 1 |

## The belief model at the vote, and the killer's traces

For each good voter's ballot, the voter's chance that the nominee is evil as the judge weighs it and as the voter acts on it (after the acting squash, the badge lift and the player's words), from the refresh the vote read (tools/sweep_taps.gd). Killer traces: each searched kill scene's place-trace left by the killer, and whether the town could see that the killer fits it (their work, or a haunt the player had learned by the end; a passing walker's trace is left out).

### 7 NPCs, bot insight 1.0 (n=1000 games, 12632 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.037, mean size 0.047. On opposite sides of even odds: 788 (6.2%), the acting value the higher in 39.
- On evil nominees (7541 ballots): judge 0.706, acting 0.660.
- On good nominees (5091 ballots): judge 0.456, acting 0.431.
- Searched killer place-traces: 1863. The killer's match visible to the town: 1233 (66.2%); only through a haunt no card shows: 630 (33.8%); no match at all: 0 (0.0%).

### 7 NPCs, passive (n=1000 games, 15140 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.043, mean size 0.053. On opposite sides of even odds: 1142 (7.5%), the acting value the higher in 32.
- On evil nominees (8382 ballots): judge 0.704, acting 0.648.
- On good nominees (6758 ballots): judge 0.448, acting 0.421.

### 10 NPCs, bot insight 1.0 (n=991 games, 33045 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.036, mean size 0.047. On opposite sides of even odds: 2163 (6.5%), the acting value the higher in 88.
- On evil nominees (19293 ballots): judge 0.684, acting 0.639.
- On good nominees (13752 ballots): judge 0.456, acting 0.432.
- Searched killer place-traces: 2932. The killer's match visible to the town: 1801 (61.4%); only through a haunt no card shows: 1131 (38.6%); no match at all: 0 (0.0%).

### 10 NPCs, passive (n=979 games, 37495 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.038, mean size 0.050. On opposite sides of even odds: 2813 (7.5%), the acting value the higher in 92.
- On evil nominees (20227 ballots): judge 0.670, acting 0.621.
- On good nominees (17268 ballots): judge 0.444, acting 0.420.

## Where rapport, credibility and NPC trust come from

Every change to the three values, by the event that made it (sim/value_tally.gd). Share of movement is the source's absolute change over the value's total; a source at 40% or more is flagged dominant, under 1% near zero. Bot and passive cells are separate: a passive player does almost nothing, so its rapport and credibility rows show the town's own drift, not "no effect". Credibility moves only at dawn, toward the track record's target; "track record: <kind>" is each kind of claim's exact share of that move, beside the pull toward the middle, the declaration offset and the clamp.

### 7 NPCs, bot insight 1.0 (n=1000 games)

**Rapport (NPCs' trust in the player):** per game, net +0.305, total movement 1.107.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| a civil conversation with the Demonologist | 23.2% | 6.42 | +0.0400 | +0.2568 |  |
| the Demonologist nominated me | 21.0% | 1.55 | -0.1499 | -0.2321 |  |
| the Demonologist voted to hang me | 7.3% | 1.01 | -0.0800 | -0.0810 |  |
| the Demonologist voted to spare me | 7.0% | 1.94 | +0.0400 | +0.0774 |  |
| the Demonologist spared me | 4.3% | 0.32 | +0.1492 | +0.0476 |  |
| time softens past slights | 3.9% | 2.04 | +0.0213 | +0.0434 |  |
| shared their gift with the Demonologist | 3.6% | 1.33 | +0.0300 | +0.0400 |  |
| the Demonologist kept their word | 3.4% | 0.76 | +0.0502 | +0.0380 |  |
| the Demonologist spared <someone>, whom I trust | 3.0% | 0.55 | +0.0598 | +0.0330 |  |
| the Demonologist's ward stopped the Demon at my door | 2.9% | 0.16 | +0.1979 | +0.0321 |  |
| the Demonologist warded their door | 2.4% | 0.54 | +0.0500 | +0.0269 |  |
| the presented reports support the argument | 2.3% | 1.30 | +0.0200 | +0.0260 |  |
| the Demonologist overruled my nomination | 2.3% | 0.32 | -0.0804 | -0.0256 |  |
| the Demonologist offered to watch over me tonight | 2.2% | 0.80 | +0.0300 | +0.0239 |  |
| the Demonologist disagreed with me | 1.4% | 0.52 | -0.0300 | -0.0156 |  |
| the Demonologist agreed with me | 1.3% | 0.74 | +0.0200 | +0.0149 |  |
| pressed with # questions today | 1.3% | 0.37 | -0.0385 | -0.0141 |  |
| the Demonologist was proven right about <someone> | 1.2% | 0.12 | +0.1138 | +0.0131 |  |
| the Demonologist offered to keep watch for me tonight | 0.9% | 0.32 | +0.0300 | +0.0096 | near zero |
| grief: the Demonologist voted to hang <someone> | 0.8% | 0.08 | -0.1121 | -0.0090 | near zero |
| grief: the Demonologist nominated <someone> | 0.7% | 0.04 | -0.1829 | -0.0080 | near zero |
| apology: the Demonologist voted to hang me | 0.5% | 0.15 | +0.0395 | +0.0060 | near zero |
| the Demonologist padded a case with thin circumstantial smears | 0.5% | 0.71 | -0.0081 | -0.0057 | near zero |
| apology: the Demonologist disagreed with me | 0.4% | 0.31 | +0.0150 | +0.0047 | near zero |
| apology: the Demonologist nominated me | 0.4% | 0.11 | +0.0375 | +0.0041 | near zero |
| the Demonologist broke my confidence at the meeting | 0.3% | 0.02 | -0.1763 | -0.0035 | near zero |
| apology: pressed with # questions today | 0.2% | 0.09 | +0.0210 | +0.0020 | near zero |
| apology: the Demonologist overruled my nomination | 0.2% | 0.05 | +0.0400 | +0.0018 | near zero |
| pressed again before the town about night #, when they were home | 0.1% | 0.04 | -0.0423 | -0.0015 | near zero |
| apology: grief: the Demonologist voted to hang <someone> | 0.1% | 0.03 | +0.0407 | +0.0012 | near zero |
| the Demonologist broke their word | 0.1% | 0.01 | -0.0800 | -0.0011 | near zero |
| the Demonologist kept my secret today | 0.1% | 0.04 | +0.0316 | +0.0011 | near zero |
| the Demonologist took stock of <someone> as I do | 0.1% | 0.05 | +0.0200 | +0.0011 | near zero |
| the Demonologist took stock of <someone> otherwise | 0.1% | 0.04 | -0.0300 | -0.0011 | near zero |
| the Demonologist pressed me with evidence | 0.1% | 0.01 | -0.0536 | -0.0007 | near zero |
| the Demonologist backed hanging <someone>, an innocent friend | 0.1% | 0.01 | -0.0600 | -0.0006 | near zero |
| apology: grief: the Demonologist nominated <someone> | 0.0% | 0.01 | +0.0481 | +0.0005 | near zero |
| the Demonologist pressed me before the town without cause | 0.0% | 0.01 | -0.0300 | -0.0005 | near zero |
| the presented reports argue against the claim | 0.0% | 0.02 | -0.0200 | -0.0004 | near zero |
| apology: the Demonologist broke their word | 0.0% | 0.01 | +0.0400 | +0.0003 | near zero |
| apology: the Demonologist pressed me with evidence | 0.0% | 0.01 | +0.0226 | +0.0003 | near zero |
| the Demonologist spared <someone>, whom I suspect | 0.0% | 0.00 | -0.1000 | -0.0002 | near zero |
| apology: the Demonologist broke my confidence at the meeting | 0.0% | 0.00 | +0.0482 | +0.0001 | near zero |
| apology: the Demonologist spared <someone>, whom I suspect | 0.0% | 0.00 | +0.0500 | +0.0001 | near zero |
| apology: the Demonologist backed hanging <someone>, an innocent friend | 0.0% | 0.00 | +0.0300 | +0.0000 | near zero |
| apology: the Demonologist pressed me before the town without cause | 0.0% | 0.00 | +0.0150 | +0.0000 | near zero |
| apology: pressed again before the town about night #, when they were home | 0.0% | 0.00 | +0.0266 | +0.0000 | near zero |
| apology: the Demonologist took stock of <someone> otherwise | 0.0% | 0.00 | +0.0150 | +0.0000 | near zero |

**Credibility (the player's track record):** per game, net +0.094, total movement 0.253.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| track record: presented case | 26.8% | 2.81 | +0.0010 | +0.0029 |  |
| track record: voted to hang | 21.3% | 2.65 | +0.0114 | +0.0301 |  |
| track record: nomination | 20.1% | 1.74 | +0.0231 | +0.0402 |  |
| pull toward the middle | 13.4% | 2.40 | -0.0062 | -0.0148 |  |
| track record: direct claim (accuse or defend) | 7.4% | 0.80 | +0.0174 | +0.0139 |  |
| track record: scorched sigil | 6.6% | 0.33 | +0.0501 | +0.0166 |  |
| track record: bare nomination | 3.0% | 0.30 | +0.0132 | +0.0040 |  |
| track record: answered a question | 1.0% | 0.20 | +0.0043 | +0.0008 |  |
| track record: said in conversation | 0.3% | 0.04 | +0.0165 | +0.0007 | near zero |
| track record: took stock at the meeting | 0.1% | 0.01 | +0.0103 | +0.0001 | near zero |

**NPCs' trust in each other:** per game, net -1.494, total movement 4.348.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| voted to hang me | 20.0% | 8.96 | -0.0968 | -0.8681 |  |
| accused me | 16.7% | 7.38 | -0.0981 | -0.7245 |  |
| nominated me | 16.0% | 3.11 | -0.2235 | -0.6949 |  |
| agreement | 10.8% | 23.42 | +0.0200 | +0.4681 |  |
| accused me (sighting) | 7.6% | 0.95 | -0.3457 | -0.3284 |  |
| reading confirmed (known) | 6.1% | 1.35 | +0.1968 | +0.2662 |  |
| voted to spare me | 6.0% | 8.78 | +0.0300 | +0.2630 |  |
| reading confirmed (moderate) | 3.3% | 1.23 | +0.1182 | +0.1453 |  |
| accused me (reading) | 3.3% | 0.43 | -0.3376 | -0.1452 |  |
| private share (gossip bond) | 2.9% | 6.21 | +0.0188 | +0.1165 |  |
| reading confirmed (small) | 2.5% | 1.84 | +0.0598 | +0.1104 |  |
| hid an unrequited love | 1.8% | 0.29 | -0.2774 | -0.0796 |  |
| reading about others clashed with mine | 1.2% | 0.18 | -0.2963 | -0.0527 |  |
| confided in (listener) | 0.7% | 0.39 | +0.0793 | +0.0310 | near zero |
| confided in (teller) | 0.4% | 0.39 | +0.0399 | +0.0156 | near zero |
| caught lying about another | 0.3% | 0.06 | -0.2341 | -0.0133 | near zero |
| grief: nominated a friend | 0.2% | 0.09 | -0.1103 | -0.0095 | near zero |
| warden save (warden) | 0.1% | 0.05 | +0.0969 | +0.0047 | near zero |
| warden save (saved) | 0.1% | 0.03 | +0.0738 | +0.0025 | near zero |
| warden save (withdrawn) | 0.0% | 0.01 | -0.1000 | -0.0008 | near zero |
| warden save (doubted) | 0.0% | 0.01 | -0.0500 | -0.0004 | near zero |

### 7 NPCs, passive (n=1000 games)

**Rapport (NPCs' trust in the player):** per game, net +0.254, total movement 0.254.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| the Demonologist voted to spare me | 100.0% | 6.35 | +0.0400 | +0.2538 | dominant |

**Credibility (the player's track record):** no changes recorded.

**NPCs' trust in each other:** per game, net -2.183, total movement 5.319.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| nominated me | 24.1% | 5.77 | -0.2221 | -1.2806 |  |
| voted to hang me | 17.7% | 9.90 | -0.0952 | -0.9431 |  |
| accused me | 16.6% | 9.10 | -0.0972 | -0.8848 |  |
| agreement | 8.9% | 23.60 | +0.0200 | +0.4716 |  |
| voted to spare me | 6.9% | 12.24 | +0.0300 | +0.3667 |  |
| accused me (sighting) | 6.1% | 1.00 | -0.3260 | -0.3254 |  |
| reading confirmed (known) | 5.0% | 1.37 | +0.1964 | +0.2683 |  |
| reading confirmed (moderate) | 3.0% | 1.36 | +0.1187 | +0.1616 |  |
| accused me (reading) | 3.0% | 0.46 | -0.3393 | -0.1575 |  |
| private share (gossip bond) | 2.6% | 6.82 | +0.0184 | +0.1257 |  |
| reading confirmed (small) | 2.0% | 1.82 | +0.0597 | +0.1085 |  |
| hid an unrequited love | 1.3% | 0.25 | -0.2737 | -0.0673 |  |
| reading about others clashed with mine | 1.2% | 0.19 | -0.3181 | -0.0617 |  |
| confided in (listener) | 0.7% | 0.44 | +0.0796 | +0.0348 | near zero |
| confided in (teller) | 0.3% | 0.43 | +0.0400 | +0.0174 | near zero |
| caught lying about another | 0.3% | 0.07 | -0.2368 | -0.0159 | near zero |
| grief: nominated a friend | 0.2% | 0.08 | -0.1159 | -0.0097 | near zero |
| warden save (warden) | 0.1% | 0.06 | +0.0962 | +0.0056 | near zero |
| warden save (saved) | 0.1% | 0.04 | +0.0776 | +0.0030 | near zero |

### 10 NPCs, bot insight 1.0 (n=991 games)

**Rapport (NPCs' trust in the player):** per game, net +0.463, total movement 1.931.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| the Demonologist nominated me | 20.3% | 2.62 | -0.1500 | -0.3924 |  |
| a civil conversation with the Demonologist | 17.5% | 8.46 | +0.0400 | +0.3380 |  |
| the Demonologist voted to hang me | 9.1% | 2.20 | -0.0800 | -0.1762 |  |
| the Demonologist voted to spare me | 7.7% | 3.74 | +0.0400 | +0.1494 |  |
| time softens past slights | 5.7% | 4.95 | +0.0221 | +0.1095 |  |
| the Demonologist spared <someone>, whom I trust | 5.3% | 1.70 | +0.0599 | +0.1020 |  |
| the Demonologist spared me | 4.6% | 0.59 | +0.1492 | +0.0882 |  |
| the Demonologist was proven right about <someone> | 4.2% | 0.72 | +0.1134 | +0.0817 |  |
| the Demonologist kept their word | 2.7% | 1.13 | +0.0453 | +0.0514 |  |
| the Demonologist overruled my nomination | 2.5% | 0.59 | -0.0802 | -0.0474 |  |
| shared their gift with the Demonologist | 2.3% | 1.50 | +0.0300 | +0.0451 |  |
| the presented reports support the argument | 2.1% | 2.07 | +0.0200 | +0.0413 |  |
| the Demonologist warded their door | 2.0% | 0.76 | +0.0500 | +0.0379 |  |
| the Demonologist agreed with me | 1.3% | 1.26 | +0.0200 | +0.0251 |  |
| the Demonologist's ward stopped the Demon at my door | 1.2% | 0.12 | +0.1987 | +0.0237 |  |
| the Demonologist offered to watch over me tonight | 1.2% | 0.78 | +0.0300 | +0.0233 |  |
| the Demonologist disagreed with me | 1.1% | 0.73 | -0.0300 | -0.0218 |  |
| the Demonologist took stock of <someone> as I do | 1.1% | 1.05 | +0.0200 | +0.0210 |  |
| pressed with # questions today | 1.0% | 0.50 | -0.0394 | -0.0199 |  |
| the Demonologist offered to keep watch for me tonight | 1.0% | 0.66 | +0.0300 | +0.0197 |  |
| grief: the Demonologist nominated <someone> | 1.0% | 0.11 | -0.1696 | -0.0192 | near zero |
| grief: the Demonologist voted to hang <someone> | 0.9% | 0.15 | -0.1154 | -0.0170 | near zero |
| the Demonologist took stock of <someone> otherwise | 0.7% | 0.48 | -0.0300 | -0.0144 | near zero |
| apology: the Demonologist voted to hang me | 0.7% | 0.35 | +0.0397 | +0.0137 | near zero |
| the Demonologist padded a case with thin circumstantial smears | 0.5% | 1.33 | -0.0077 | -0.0102 | near zero |
| apology: the Demonologist disagreed with me | 0.4% | 0.45 | +0.0150 | +0.0068 | near zero |
| apology: the Demonologist nominated me | 0.3% | 0.16 | +0.0375 | +0.0061 | near zero |
| apology: the Demonologist overruled my nomination | 0.2% | 0.10 | +0.0397 | +0.0038 | near zero |
| the Demonologist backed hanging <someone>, an innocent friend | 0.2% | 0.06 | -0.0600 | -0.0038 | near zero |
| apology: pressed with # questions today | 0.2% | 0.15 | +0.0209 | +0.0031 | near zero |
| pressed again before the town about night #, when they were home | 0.2% | 0.07 | -0.0395 | -0.0029 | near zero |
| the Demonologist broke my confidence at the meeting | 0.1% | 0.02 | -0.1546 | -0.0025 | near zero |
| the Demonologist broke their word | 0.1% | 0.03 | -0.0800 | -0.0023 | near zero |
| apology: grief: the Demonologist voted to hang <someone> | 0.1% | 0.05 | +0.0412 | +0.0019 | near zero |
| apology: grief: the Demonologist nominated <someone> | 0.1% | 0.03 | +0.0475 | +0.0013 | near zero |
| the Demonologist spared <someone>, whom I suspect | 0.1% | 0.01 | -0.1000 | -0.0013 | near zero |
| the Demonologist pressed me with evidence | 0.1% | 0.02 | -0.0585 | -0.0010 | near zero |
| the Demonologist kept my secret today | 0.0% | 0.03 | +0.0363 | +0.0010 | near zero |
| the presented reports argue against the claim | 0.0% | 0.05 | -0.0200 | -0.0009 | near zero |
| apology: the Demonologist took stock of <someone> otherwise | 0.0% | 0.05 | +0.0150 | +0.0007 | near zero |
| the Demonologist pressed me before the town without cause | 0.0% | 0.02 | -0.0300 | -0.0007 | near zero |
| apology: the Demonologist pressed me with evidence | 0.0% | 0.02 | +0.0259 | +0.0004 | near zero |
| apology: the Demonologist backed hanging <someone>, an innocent friend | 0.0% | 0.01 | +0.0300 | +0.0004 | near zero |
| apology: the Demonologist broke their word | 0.0% | 0.00 | +0.0400 | +0.0002 | near zero |
| apology: the Demonologist spared <someone>, whom I suspect | 0.0% | 0.00 | +0.0500 | +0.0001 | near zero |
| apology: pressed again before the town about night #, when they were home | 0.0% | 0.00 | +0.0204 | +0.0001 | near zero |
| apology: the Demonologist pressed me before the town without cause | 0.0% | 0.00 | +0.0150 | +0.0000 | near zero |
| apology: the Demonologist broke my confidence at the meeting | 0.0% | 0.00 | +0.0260 | +0.0000 | near zero |

**Credibility (the player's track record):** per game, net +0.251, total movement 0.827.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| track record: nomination | 22.2% | 6.60 | +0.0229 | +0.1510 |  |
| track record: voted to hang | 20.7% | 10.05 | +0.0084 | +0.0848 |  |
| pull toward the middle | 19.5% | 9.63 | -0.0099 | -0.0958 |  |
| track record: presented case | 18.9% | 6.96 | -0.0008 | -0.0056 |  |
| track record: direct claim (accuse or defend) | 7.1% | 2.81 | +0.0136 | +0.0381 |  |
| track record: scorched sigil | 5.6% | 1.05 | +0.0442 | +0.0466 |  |
| track record: bare nomination | 3.8% | 1.48 | +0.0136 | +0.0202 |  |
| track record: took stock at the meeting | 1.1% | 0.56 | +0.0121 | +0.0068 |  |
| track record: answered a question | 0.9% | 0.53 | +0.0072 | +0.0038 | near zero |
| track record: said in conversation | 0.2% | 0.15 | +0.0075 | +0.0012 | near zero |

**NPCs' trust in each other:** per game, net -1.901, total movement 10.855.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| voted to hang me | 20.5% | 22.91 | -0.0973 | -2.2295 |  |
| agreement | 16.6% | 90.12 | +0.0200 | +1.8013 |  |
| nominated me | 12.9% | 6.18 | -0.2265 | -1.3990 |  |
| accused me | 12.4% | 13.77 | -0.0978 | -1.3470 |  |
| voted to spare me | 7.2% | 26.10 | +0.0300 | +0.7821 |  |
| reading confirmed (moderate) | 6.6% | 6.11 | +0.1176 | +0.7188 |  |
| accused me (sighting) | 5.7% | 1.91 | -0.3249 | -0.6212 |  |
| reading confirmed (known) | 4.2% | 2.36 | +0.1945 | +0.4586 |  |
| private share (gossip bond) | 3.1% | 17.07 | +0.0182 | +0.3100 |  |
| accused me (reading) | 2.9% | 0.94 | -0.3296 | -0.3103 |  |
| reading confirmed (small) | 2.8% | 5.06 | +0.0598 | +0.3025 |  |
| reading about others clashed with mine | 1.7% | 0.61 | -0.3054 | -0.1849 |  |
| hid an unrequited love | 1.6% | 0.62 | -0.2814 | -0.1732 |  |
| caught lying about another | 0.7% | 0.27 | -0.2721 | -0.0744 | near zero |
| confided in (listener) | 0.5% | 0.62 | +0.0796 | +0.0495 | near zero |
| confided in (teller) | 0.2% | 0.62 | +0.0399 | +0.0248 | near zero |
| grief: nominated a friend | 0.2% | 0.19 | -0.1120 | -0.0209 | near zero |
| warden save (warden) | 0.1% | 0.09 | +0.0949 | +0.0087 | near zero |
| warden save (saved) | 0.0% | 0.07 | +0.0768 | +0.0053 | near zero |
| warden save (doubted) | 0.0% | 0.03 | -0.0500 | -0.0013 | near zero |
| warden save (withdrawn) | 0.0% | 0.01 | -0.0909 | -0.0010 | near zero |

### 10 NPCs, passive (n=979 games)

**Rapport (NPCs' trust in the player):** per game, net +0.434, total movement 0.434.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| the Demonologist voted to spare me | 100.0% | 10.84 | +0.0400 | +0.4337 | dominant |

**Credibility (the player's track record):** no changes recorded.

**NPCs' trust in each other:** per game, net -2.700, total movement 12.215.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| voted to hang me | 19.0% | 24.01 | -0.0964 | -2.3157 |  |
| nominated me | 18.4% | 9.97 | -0.2255 | -2.2480 |  |
| agreement | 14.9% | 91.10 | +0.0200 | +1.8206 |  |
| accused me | 12.6% | 15.82 | -0.0972 | -1.5375 |  |
| voted to spare me | 8.4% | 34.43 | +0.0300 | +1.0319 |  |
| reading confirmed (moderate) | 5.9% | 6.11 | +0.1176 | +0.7188 |  |
| accused me (sighting) | 4.5% | 1.80 | -0.3051 | -0.5478 |  |
| reading confirmed (known) | 3.8% | 2.40 | +0.1927 | +0.4626 |  |
| private share (gossip bond) | 3.0% | 18.19 | +0.0181 | +0.3290 |  |
| accused me (reading) | 2.8% | 1.01 | -0.3368 | -0.3388 |  |
| reading confirmed (small) | 2.4% | 4.80 | +0.0598 | +0.2870 |  |
| reading about others clashed with mine | 1.6% | 0.62 | -0.3139 | -0.1946 |  |
| hid an unrequited love | 1.1% | 0.50 | -0.2769 | -0.1380 |  |
| caught lying about another | 0.7% | 0.32 | -0.2633 | -0.0831 | near zero |
| confided in (listener) | 0.4% | 0.63 | +0.0798 | +0.0505 | near zero |
| grief: nominated a friend | 0.3% | 0.32 | -0.1154 | -0.0367 | near zero |
| confided in (teller) | 0.2% | 0.63 | +0.0399 | +0.0252 | near zero |
| warden save (warden) | 0.1% | 0.11 | +0.0919 | +0.0097 | near zero |
| warden save (saved) | 0.0% | 0.06 | +0.0734 | +0.0046 | near zero |

## Marked watch

- Games with Marked dealt: 1031; with an evil Marked claim: 203.
- (a) The real holder was never hanged: 185 of 203 games with an evil Marked claim; 882 of 1031 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 2 | -0.005 | 0 | 2 | 2 |
| Minion | 10 | +0.096 | 1 | 9 | 10 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (3970 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 53485 | 0.53 | 4.90 | +0.55 (8063) | +0.40 (9730) | −0.43 (6318) | 45.3% | 34.6% | 8702 |
| lamplighter | 36 | 0.44 | 1.97 | – | – | −0.25 (12) | – | – | 0 |
| veteran | 5242 | 0.43 | 3.07 | +0.71 (488) | +0.61 (185) | −0.27 (588) | 72.5% | 49.0% | 1955 |
| gravedigger | 31155 | 0.32 | 5.43 | +0.21 (2109) | +0.17 (2895) | −0.22 (3058) | 42.1% | 41.6% | 14129 |
| monitor | 24048 | 0.32 | 5.20 | +0.24 (2747) | +0.19 (4711) | −0.23 (2445) | 36.8% | 34.5% | 5646 |
| archivist | 238719 | 0.32 | 5.61 | +0.63 (14398) | +0.55 (23281) | −0.22 (47502) | 38.2% | 36.6% | 58878 |
| chronicler | 35008 | 0.30 | 4.57 | +0.34 (3374) | +0.26 (3471) | −0.23 (3151) | 49.3% | 43.6% | 15443 |
| rumormonger | 268166 | 0.27 | 5.64 | +0.16 (53138) | +0.15 (77485) | −0.40 (14952) | 40.7% | 38.0% | 61818 |
| martyr | 11851 | 0.26 | 3.08 | +0.08 (1) | – | −0.17 (2109) | 100.0% | 100.0% | 4467 |
| surveyor | 213638 | 0.25 | 5.65 | +0.26 (29061) | +0.22 (41858) | −0.23 (26520) | 41.0% | 36.8% | 51001 |
| medium | 9 | 0.25 | 0.42 | – | – | – | – | – | 0 |
| augur | 5467 | 0.25 | 3.48 | +0.26 (477) | +0.23 (646) | −0.19 (490) | 42.5% | 39.2% | 2301 |
| confessor | 51404 | 0.25 | 2.89 | +0.17 (6838) | +0.17 (16210) | −0.48 (4216) | 29.7% | 31.6% | 12237 |
| magistrate | 19945 | 0.23 | 5.11 | +0.24 (1902) | +0.17 (3300) | −0.23 (2156) | 36.6% | 35.5% | 7375 |
| coverage | 18 | 0.23 | 0.54 | – | +0.14 (7) | −0.31 (3) | 0.0% | 25.0% | 6 |
| secret_claim | 78594 | 0.21 | 5.85 | +0.12 (5) | – | −0.12 (14807) | 100.0% | 63.3% | 25706 |
| sighting | 9524 | 0.20 | 4.55 | +0.21 (926) | +0.13 (1303) | −0.17 (1409) | 41.5% | 34.9% | 1011 |
| warden | 179 | 0.20 | 1.26 | +0.09 (49) | +0.08 (86) | −1.13 (1) | 36.3% | 34.5% | 9 |
| psychologist | 7196 | 0.15 | 2.38 | +0.43 (145) | +0.38 (315) | −0.12 (615) | 31.5% | 34.0% | 2042 |
| refusal | 74 | 0.15 | 0.56 | – | – | −0.06 (2) | – | – | 0 |
| claim | 50124 | 0.14 | 5.67 | +0.08 (4) | +0.25 (2) | −0.08 (5127) | 66.7% | 83.3% | 5558 |
| gift_hint | 14301 | 0.14 | 0.41 | +0.07 (2607) | +0.07 (5595) | – | 31.8% | 31.4% | 2368 |
| nightwatch | 2323 | 0.13 | 1.91 | +0.20 (230) | +0.16 (310) | −0.11 (415) | 42.6% | 33.2% | 39 |
| clerk | 150611 | 0.12 | 5.67 | +0.08 (25007) | +0.08 (37050) | −0.21 (8669) | 40.3% | 35.3% | 26665 |
| seer | 15558 | 0.12 | 1.21 | +0.12 (1878) | +0.12 (3862) | −0.10 (2250) | 32.7% | 35.7% | 1503 |
| registrar | 5259 | 0.09 | 3.61 | +0.18 (114) | +0.16 (137) | −0.53 (33) | 45.4% | 43.5% | 250 |
| trace | 629 | 0.09 | 0.50 | +0.11 (112) | +0.09 (116) | −0.08 (64) | 49.1% | 38.2% | 174 |
| executor | 4561 | 0.09 | 2.45 | +0.14 (36) | +0.20 (28) | −0.21 (14) | 56.2% | 52.9% | 177 |
| alibi | 7 | 0.09 | 0.28 | +0.05 (6) | – | – | 100.0% | 44.4% | 0 |
| sexton | 124 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 32873 | 0.55 | 4.90 | +0.55 (4538) | +0.42 (6443) | −0.46 (3793) | 41.3% | 33.0% | 5758 |
| veteran | 3301 | 0.44 | 3.07 | +0.71 (258) | +0.61 (97) | −0.28 (332) | 72.7% | 55.6% | 1472 |
| lamplighter | 36 | 0.44 | 1.97 | – | – | −0.25 (12) | – | – | 0 |
| gravedigger | 21967 | 0.33 | 5.43 | +0.22 (1493) | +0.17 (2137) | −0.23 (1829) | 41.1% | 40.9% | 10560 |
| monitor | 18823 | 0.32 | 4.66 | +0.26 (2188) | +0.20 (3788) | −0.22 (1826) | 36.6% | 34.0% | 4515 |
| archivist | 95856 | 0.32 | 5.61 | +0.65 (4961) | +0.55 (7515) | −0.21 (16597) | 39.8% | 37.2% | 32669 |
| chronicler | 20184 | 0.31 | 4.51 | +0.35 (1758) | +0.25 (1771) | −0.24 (1661) | 49.8% | 44.4% | 9752 |
| rumormonger | 107471 | 0.28 | 5.50 | +0.17 (18115) | +0.16 (25288) | −0.38 (5680) | 41.7% | 39.4% | 34855 |
| surveyor | 83679 | 0.26 | 5.35 | +0.27 (9826) | +0.22 (13341) | −0.24 (9193) | 42.4% | 38.5% | 28726 |
| martyr | 5735 | 0.26 | 3.08 | +0.08 (1) | – | −0.17 (821) | 100.0% | 100.0% | 2589 |
| augur | 2983 | 0.25 | 3.48 | +0.25 (219) | +0.23 (297) | −0.20 (226) | 42.4% | 40.0% | 1468 |
| confessor | 38687 | 0.25 | 2.89 | +0.17 (4984) | +0.17 (12468) | −0.50 (3098) | 28.6% | 30.9% | 9389 |
| magistrate | 14781 | 0.24 | 5.11 | +0.24 (1367) | +0.17 (2511) | −0.25 (1516) | 35.3% | 34.6% | 5624 |
| coverage | 18 | 0.23 | 0.54 | – | +0.14 (7) | −0.31 (3) | 0.0% | 25.0% | 6 |
| secret_claim | 38182 | 0.21 | 5.70 | +0.12 (5) | – | −0.12 (6137) | 100.0% | 63.3% | 15609 |
| medium | 3 | 0.20 | 0.31 | – | – | – | – | – | 0 |
| sighting | 8448 | 0.20 | 4.39 | +0.20 (816) | +0.13 (1174) | −0.17 (1244) | 41.0% | 34.8% | 861 |
| warden | 160 | 0.20 | 1.26 | +0.09 (44) | +0.09 (79) | −1.13 (1) | 35.8% | 33.9% | 7 |
| psychologist | 4396 | 0.16 | 2.38 | +0.41 (94) | +0.36 (196) | −0.12 (332) | 32.4% | 34.0% | 1429 |
| refusal | 74 | 0.15 | 0.56 | – | – | −0.06 (2) | – | – | 0 |
| claim | 24312 | 0.15 | 5.67 | +0.07 (3) | +0.24 (1) | −0.09 (2586) | 75.0% | 87.5% | 4176 |
| clerk | 53242 | 0.14 | 5.67 | +0.09 (7334) | +0.09 (11087) | −0.22 (2866) | 39.8% | 35.5% | 13503 |
| gift_hint | 5581 | 0.13 | 0.41 | +0.07 (847) | +0.07 (1914) | – | 30.7% | 30.5% | 1397 |
| nightwatch | 2223 | 0.13 | 1.91 | +0.20 (217) | +0.16 (308) | −0.11 (394) | 41.3% | 33.0% | 34 |
| seer | 10701 | 0.12 | 1.21 | +0.12 (1132) | +0.12 (2618) | −0.10 (1644) | 30.2% | 34.0% | 1035 |
| registrar | 3106 | 0.10 | 3.61 | +0.18 (76) | +0.17 (96) | −0.60 (28) | 44.2% | 42.4% | 190 |
| executor | 2176 | 0.10 | 2.45 | +0.14 (32) | +0.21 (21) | −0.22 (8) | 60.4% | 57.7% | 129 |
| trace | 549 | 0.09 | 0.50 | +0.11 (96) | +0.10 (103) | −0.08 (56) | 48.2% | 38.5% | 156 |
| alibi | 7 | 0.09 | 0.28 | +0.05 (6) | – | – | 100.0% | 44.4% | 0 |
| sexton | 77 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 45.3% / 41.7% (36308) | – | 23.5% / 27.6% (7095) | – | 29.4% of 13156 | 35.4% of 5104 | 6878 (−0.67) / 1619 (+0.40) | 1414 (−0.30) / 1042 (+1.36) |
| archivist | 52.8% / 41.0% (9213) | 0.0% / 38.0% (376) | 3.3% / 24.9% (2887) | – | 36.1% of 32351 | 33.9% of 11717 | 2727 (−0.16) / 659 (+0.30) | 627 (−0.10) / 735 (+0.45) |
| surveyor | 51.4% / 42.3% (16590) | 20.2% / 39.5% (672) | 19.8% / 27.5% (5905) | – | 32.3% of 19318 | 35.3% of 6536 | 3080 (−0.07) / 128 (+0.29) | 1281 (−0.07) / 147 (+0.93) |
| clerk | 48.9% / 38.8% (13016) | 29.6% / 40.1% (1174) | 14.7% / 24.0% (4231) | – | 15.2% of 7465 | 46.3% of 2808 | 6553 (−0.07) / 1059 (+0.23) | 1865 (−0.07) / 472 (+0.53) |
| confessor | 45.5% / 38.6% (6405) | 31.8% / 42.6% (289) | 18.4% / 26.0% (10758) | – | 28.7% of 4356 | 54.2% of 3053 | 991 (−0.18) / 576 (+0.30) | 2115 (−0.16) / 267 (+0.42) |
| secret_claim | 100.0% / 54.2% (4) | – | 100.0% / 100.0% (1) | – | 47.4% of 5006 | 30.0% of 12528 | 0 / 1609 (+0.50) | 0 / 3425 (+0.91) |
| dowser | 50.3% / 35.7% (7697) | 25.3% / 37.3% (462) | 19.5% / 24.9% (2822) | – | 23.1% of 10700 | 29.2% of 3250 | 740 (−0.22) / 106 (+0.43) | 305 (−0.08) / 143 (+0.97) |
| claim | – | – | 75.0% / 87.5% (4) | – | 50.8% of 3761 | 28.0% of 2405 | 171 (−0.07) / 9370 (+0.15) | 362 (−0.08) / 4061 (+0.27) |
| gravedigger | 53.2% / 52.7% (1816) | 38.2% / 37.3% (123) | 28.3% / 28.5% (1691) | – | 33.3% of 3449 | 28.3% of 2127 | 799 (−0.12) / 137 (+1.99) | 854 (−0.09) / 183 (+1.45) |
| chronicler | 57.6% / 50.6% (2387) | – | 33.5% / 31.3% (1142) | – | 40.0% of 2700 | 28.5% of 2034 | 981 (−0.46) / 162 (+0.30) | 559 (−0.34) / 467 (+1.18) |
| monitor | 41.3% / 38.2% (3630) | 44.9% / 40.9% (118) | 28.5% / 26.9% (2228) | – | 34.9% of 3601 | 26.1% of 1930 | 1058 (−0.87) / 452 (+0.32) | 527 (−0.60) / 509 (+1.31) |
| magistrate | 48.0% / 42.3% (1833) | 47.4% / 51.1% (76) | 23.0% / 26.8% (1969) | – | 34.8% of 2615 | 33.9% of 1652 | 401 (−0.11) / 46 (+0.31) | 396 (−0.10) / 87 (+0.33) |
| seer | 37.7% / 36.6% (2859) | 23.2% / 35.5% (224) | 0.3% / 22.5% (667) | – | 34.8% of 4014 | 31.5% of 336 | 746 (−0.19) / 204 (+0.22) | 136 (−0.22) / 98 (+0.14) |
| sighting | 43.8% / 36.4% (1640) | 45.8% / 34.4% (59) | 20.2% / 22.3% (218) | 35.6% / 36.3% (73) | 32.2% of 3149 | 22.3% of 870 | 92 (−0.54) / 855 (+0.25) | 41 (−0.85) / 435 (+0.47) |
| martyr | 100.0% / 100.0% (1) | – | – | – | 31.7% of 2122 | 33.8% of 157 | 47 (−0.06) / 488 (+0.66) | 2 (−0.06) / 42 (+0.58) |
| gift_hint | 43.4% / 42.9% (813) | 38.2% / 39.1% (34) | 25.1% / 25.2% (1914) | – | – | – | 619 (−0.32) / 0 | 778 (−0.33) / 0 |
| psychologist | 61.5% / 51.9% (122) | 33.3% / 54.3% (9) | 10.1% / 19.1% (159) | – | 38.2% of 526 | 23.5% of 447 | 643 (−0.09) / 20 (+0.25) | 907 (−0.08) / 60 (+0.32) |
| veteran | 72.7% / 55.6% (355) | – | – | – | 28.3% of 1175 | – | 295 (−0.65) / 4 (+0.17) | – |
| registrar | 45.0% / 41.9% (131) | 57.1% / 54.8% (7) | 38.2% / 41.8% (34) | – | 29.4% of 51 | 34.3% of 35 | 2011 (−0.06) / 0 | 554 (−0.07) / 4 (+1.32) |
| augur | 45.8% / 44.6% (284) | 53.3% / 53.9% (15) | 37.3% / 33.0% (217) | – | 41.0% of 368 | 26.2% of 229 | 107 (−0.39) / 66 (+0.40) | 123 (−0.52) / 67 (+0.33) |
| nightwatch | 45.1% / 35.4% (412) | 0.0% / 35.4% (4) | 28.4% / 23.8% (109) | – | 30.2% of 1157 | 10.2% of 322 | 50 (−0.13) / 44 (+0.30) | 18 (−0.47) / 36 (+0.06) |
| executor | 67.6% / 65.7% (34) | – | 47.4% / 43.4% (19) | – | 50.0% of 14 | 33.3% of 3 | 1128 (−0.06) / 0 | 808 (−0.06) / 1 (+0.10) |
| trace | – | – | – | 48.2% / 38.5% (199) | – | – | – | – |
| warden | 35.8% / 33.9% (123) | – | – | – | 8.3% of 12 | – | 18 (−0.41) / 0 | – |
| sexton | – | – | – | – | – | – | 73 (−0.06) / 0 | 4 (−0.06) / 0 |
| refusal | – | – | – | – | – | 33.3% of 6 | 0 / 26 (+0.18) | 0 / 42 (+0.14) |
| lamplighter | – | – | – | – | – | – | – | – |
| coverage | – | – | – | 0.0% / 25.0% (7) | – | – | – | – |
| alibi | 100.0% / 44.4% (6) | – | – | – | – | – | 1 (−0.28) / 0 | – |
| medium | – | – | – | – | – | – | 0 / 3 (+0.20) | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibi+nightwatchx3+refusalx2+sightingx6 | 12 | 2.61 | 5.04 | – | – | – | – | – | 2 |
| core:archivist+clerk+dowserx3+gravedigger+magistrate+psychologistx2+rumormonger+secret_claim | 18 | 2.51 | 5.59 | – | – | – | – | – | 2 |
| core:archivist+chronicler+confessor+dowserx2+rumormonger | 18 | 2.50 | 3.86 | +3.66 (2) | +2.41 (3) | – | 40.0% | 28.3% | 3 |
| core:alibix2+archivist+chronicler+confessorx2+dowserx2+lamplighterx3+magistratex2+rumormonger+sightingx7 | 18 | 2.43 | 4.97 | – | – | – | – | – | 4 |
| core:alibix3+archivist+clerk+dowserx2+lamplighter+nightwatchx2+psychologist+rumormonger+seerx2+sightingx6 | 18 | 2.43 | 4.49 | – | – | – | – | – | 0 |
| item:alibix2+nightwatchx3+sightingx4+trace+warden | 18 | 2.37 | 4.27 | – | – | – | – | – | 0 |
| core:alibix2+archivist+monitorx2+refusal+registrarx2+rumormonger+sightingx5+surveyor | 12 | 2.32 | 4.22 | – | – | – | – | – | 4 |
| item:alibix7+lamplighterx4+nightwatchx2+sightingx16+trace | 18 | 2.28 | 4.29 | – | – | – | – | – | 2 |
| core:archivist+chronicler+clerk+confessorx3+dowserx3+rumormonger+seerx2+surveyor | 18 | 2.18 | 5.21 | – | – | – | – | – | 4 |
| item:alibix6+coverage+lamplighterx3+nightwatchx3+sightingx5+trace | 18 | 2.03 | 5.03 | – | – | −1.69 (2) | – | – | 4 |
| item:alibi+nightwatchx3+refusalx4+sightingx4+tracex2 | 12 | 2.03 | 3.69 | – | – | – | – | – | 4 |
| core:augur+chronicler+confessorx2+dowserx3+locationx2+rumormonger+surveyor | 18 | 2.00 | 4.10 | +3.83 (2) | – | – | 100.0% | 50.0% | 4 |
| item:alibix4+lamplighterx2+nightwatchx4+sightingx10 | 17 | 1.98 | 4.51 | – | – | – | – | – | 2 |
| core:alibix2+archivist+chronicler+gravediggerx2+lamplighterx4+monitorx3+nightwatchx2+registrarx4+sightingx5 | 16 | 1.98 | 5.73 | – | – | – | – | – | 4 |
| item:dowserx7 | 36 | 1.98 | 4.29 | – | +0.64 (4) | −3.70 (4) | 0.0% | 33.3% | 22 |
| core:alibix4+confessorx3+executor+magistratex2+monitorx3+psychologistx3+registrarx3+rumormonger+sightingx7+surveyor | 18 | 1.97 | 4.70 | – | – | – | – | – | 2 |
| item:alibix5+nightwatchx4+sightingx9+trace | 25 | 1.95 | 4.56 | – | – | – | – | – | 5 |
| item:alibix6+nightwatchx5+sightingx9 | 18 | 1.94 | 5.86 | – | – | −2.09 (2) | – | – | 2 |
| core:archivist+chronicler+claimx2+clerk+gravedigger+monitor | 12 | 1.93 | 3.82 | – | – | −2.47 (1) | – | – | 1 |
| item:alibix6+lamplighterx3+nightwatchx2+sightingx12 | 18 | 1.93 | 4.28 | – | – | – | – | – | 0 |
| item:alibix4+lamplighter+nightwatchx3+sightingx8 | 18 | 1.91 | 4.88 | – | – | – | – | – | 4 |
| item:alibix2+lamplighterx3+nightwatchx2+refusal+sightingx6+trace | 15 | 1.90 | 5.22 | – | – | – | – | – | 3 |
| item:alibix5+nightwatchx2+refusalx2+sightingx8+warden | 18 | 1.90 | 3.57 | – | – | −1.72 (2) | – | – | 4 |
| item:coverage+lamplighterx3+nightwatchx3+sightingx3+trace | 12 | 1.87 | 4.81 | – | – | – | – | – | 6 |
| item:alibix3+lamplighter+nightwatchx4+sightingx10 | 17 | 1.86 | 4.14 | – | – | – | – | – | 4 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:archivist+nightwatch+registrarx4+rumormonger+surveyor | 15 | 0.76 | 4.16 | +2.64 (2) | – | – | 100.0% | 75.0% | 4 |
| npc:chronicler+dowserx2+surveyor | 18 | 0.73 | 2.32 | +0.80 (4) | – | – | 100.0% | 66.7% | 6 |
| npc:archivist+dowserx2+gravedigger+lamplighter+monitorx3+nightwatchx3+rumormonger+surveyor | 37 | 0.70 | 3.25 | +0.43 (2) | – | −3.11 (3) | 100.0% | 100.0% | 3 |
| npc:augurx3+surveyor | 11 | 0.62 | 3.30 | +0.32 (1) | – | −0.09 (1) | 100.0% | 50.0% | 6 |
| npc:confessorx2+nightwatchx3+registrar+rumormonger+surveyor | 11 | 0.58 | 2.02 | – | – | – | – | – | 3 |
| npc:clerk+dowserx3+executor+lamplighterx3+nightwatch | 10 | 0.55 | 1.39 | – | – | – | – | – | 2 |
| npc:chronicler+gravedigger+nightwatchx2 | 24 | 0.52 | 1.27 | – | – | −0.53 (4) | – | – | 11 |
| npc:confessor+dowserx4+gravedigger+nightwatch+registrar+seer | 24 | 0.51 | 1.74 | – | – | – | – | – | 6 |
| npc:archivist+augur+dowser+magistratex2+registrar | 19 | 0.47 | 2.45 | +2.23 (2) | – | −0.35 (1) | 100.0% | 58.3% | 5 |
| npc:clerk+dowserx2+rumormonger+seer+surveyor | 10 | 0.46 | 1.82 | – | +0.10 (1) | – | 0.0% | 0.0% | 0 |
| npc:augurx2+confessorx2+monitorx2+surveyor | 35 | 0.45 | 1.82 | +0.60 (10) | +0.12 (2) | – | 83.3% | 85.4% | 9 |
| player:archivist+claim+refusalx2+sighting | 13 | 0.45 | 1.70 | – | – | −0.07 (1) | – | – | 3 |
| npc:confessorx2+dowser+gravedigger+surveyor | 13 | 0.45 | 3.42 | +0.54 (1) | – | – | 100.0% | 33.3% | 0 |
| npc:dowserx3+magistrate+rumormonger | 20 | 0.43 | 1.57 | +0.54 (3) | – | – | 100.0% | 66.7% | 9 |
| npc:augurx3+confessor+gravedigger+rumormonger | 16 | 0.43 | 1.91 | – | – | – | – | – | 6 |
| npc:archivist+dowser+nightwatch+registrar | 15 | 0.43 | 1.90 | +0.32 (1) | +0.49 (1) | −0.27 (1) | 50.0% | 50.0% | 4 |
| npc:chronicler+registrarx3+seer | 11 | 0.42 | 2.43 | – | +0.07 (1) | −0.09 (1) | 0.0% | 33.3% | 3 |
| npc:chronicler+dowser+registrar+rumormonger | 22 | 0.42 | 0.91 | – | – | −0.41 (6) | – | – | 4 |
| npc:archivist+chronicler+executorx2+lamplighterx3+monitorx2+registrarx2+surveyor | 25 | 0.41 | 1.69 | +0.42 (4) | +0.50 (3) | – | 57.1% | 57.1% | 0 |
| npc:claimx2+clerk+surveyor | 12 | 0.40 | 2.35 | – | +0.06 (1) | −0.62 (1) | 0.0% | 50.0% | 3 |
| npc:dowserx3+registrar | 11 | 0.40 | 1.52 | +0.08 (1) | – | −0.60 (1) | 100.0% | 40.0% | 4 |
| npc:lamplighterx2+nightwatchx2+registrar | 13 | 0.39 | 2.26 | +0.09 (1) | +0.34 (1) | −0.11 (2) | 50.0% | 50.0% | 2 |
| npc:clerk+dowserx2+magistrate+rumormonger | 37 | 0.39 | 1.44 | +1.16 (2) | +0.11 (1) | −0.06 (1) | 66.7% | 50.0% | 17 |
| npc:clerk+confessorx2+nightwatch+sightingx2 | 11 | 0.39 | 1.68 | – | +0.06 (1) | – | 0.0% | 0.0% | 4 |
| player:contextx4+dowserx2+evening+rumormonger+sighting+trace | 11 | 0.39 | 1.60 | +0.94 (2) | +0.27 (2) | −0.70 (1) | 50.0% | 42.5% | 2 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: 10 NPCs, passive: 21 (first 100073, 100074, 100075, 100076, 100077, 100078, 100079, 100080, 100081, 100082)
- Failed games (crash or timeout): 9 — seeds 100814 (timeout), 100887 (timeout), 100889 (timeout), 100943 (timeout), 100718 (timeout), 100301 (timeout), 100306 (timeout), 100897 (timeout), 100498 (timeout)
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 7 NPCs, bot insight 1.0 | 78.7 | 166.5 | 589.0 |
| 7 NPCs, passive | 27.1 | 52.1 | 228.3 |
| 10 NPCs, bot insight 1.0 | 418.1 | 868.6 | 1783.2 |
| 10 NPCs, passive | 144.1 | 325.7 | 1267.2 |

Slowest seeds: 100935 (10 NPCs bot, 1783 s), 100386 (10 NPCs bot, 1761 s), 100218 (10 NPCs bot, 1609 s), 100419 (10 NPCs bot, 1601 s), 100621 (10 NPCs bot, 1572 s), 100701 (10 NPCs bot, 1541 s), 100189 (10 NPCs bot, 1536 s), 100274 (10 NPCs bot, 1535 s), 100295 (10 NPCs bot, 1535 s), 100888 (10 NPCs bot, 1496 s), 100875 (10 NPCs bot, 1493 s), 100899 (10 NPCs bot, 1447 s), 100927 (10 NPCs bot, 1445 s), 100737 (10 NPCs bot, 1412 s), 100013 (10 NPCs bot, 1407 s), 100259 (10 NPCs bot, 1400 s), 100251 (10 NPCs bot, 1388 s), 100811 (10 NPCs bot, 1375 s), 100804 (10 NPCs bot, 1372 s), 100001 (10 NPCs bot, 1353 s)

