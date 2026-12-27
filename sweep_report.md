# Balance sweep report

Records: 1700 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `cf50c05411`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, passive, demon forced | 850 | 36.7% (33.5%–40.0%) | 4.87 | 1.15 | 1.41 | 2.80 | 2.5% | 0.20 |
| 10 NPCs, passive, vindictus alone on the script, forced | 850 | 33.8% (30.7%–37.0%) | 4.97 | 1.14 | 1.41 | 2.77 | 2.5% | 0.20 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, passive, demon forced | 10.96 | 9.9% | 35.6% | 5.06 | 21.3% | 20.5% | 17.8% |
| 10 NPCs, passive, vindictus alone on the script, forced | 11.22 | 9.7% | 35.8% | 5.18 | 20.9% | 20.0% | 17.3% |

### End reasons and solvability

**10 NPCs, passive, demon forced** (n=850)

- The Demon's host was executed.: 312 (36.7%)
- Only two townsfolk remain and the Demon still walks among them.: 276 (32.5%)
- No good soul remains.: 262 (30.8%)
- Demon evidence on the board: 82.0% of games; good win rate 38.9% of 697
- Demon evidence reachable: 99.9% of games; good win rate 36.6% of 849
- Neither: 0.1% of games; good win rate 100.0% of 1
- Deal fallback (guarantees or night-walker band not met): 0 games

**10 NPCs, passive, vindictus alone on the script, forced** (n=850)

- Only two townsfolk remain and the Demon still walks among them.: 316 (37.2%)
- The Demon's host was executed.: 287 (33.8%)
- No good soul remains.: 247 (29.1%)
- Demon evidence on the board: 79.4% of games; good win rate 35.3% of 675
- Demon evidence reachable: 99.9% of games; good win rate 33.7% of 849
- Neither: 0.1% of games; good win rate 100.0% of 1
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, passive, demon forced

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| dowser | 346 | 46.8% | 504 | 29.8% | +17.1 (+10.5 to +23.7) **\*** |
| martyr | 174 | 27.6% | 676 | 39.1% | -11.5 (-19.1 to -3.9) **\*** |
| nightwatch | 349 | 42.7% | 501 | 32.5% | +10.2 (+3.5 to +16.8) **\*** |
| gravedigger | 303 | 32.3% | 547 | 39.1% | -6.8 (-13.4 to -0.1) **\*** |
| registrar | 405 | 33.3% | 445 | 39.8% | -6.4 (-12.9 to +0.0) |
| sexton | 208 | 40.4% | 642 | 35.5% | +4.9 (-2.8 to +12.5) |
| veteran | 169 | 33.1% | 681 | 37.6% | -4.5 (-12.4 to +3.5) |
| lamplighter | 330 | 34.2% | 520 | 38.3% | -4.0 (-10.6 to +2.6) |
| seer | 370 | 35.1% | 480 | 37.9% | -2.8 (-9.3 to +3.7) |
| monitor | 232 | 35.3% | 618 | 37.2% | -1.9 (-9.1 to +5.4) |
| chronicler | 181 | 38.1% | 669 | 36.3% | +1.8 (-6.2 to +9.8) |
| rumormonger | 488 | 37.3% | 362 | 35.9% | +1.4 (-5.2 to +7.9) |
| archivist | 441 | 37.2% | 409 | 36.2% | +1.0 (-5.5 to +7.5) |
| medium | 329 | 36.2% | 521 | 37.0% | -0.9 (-7.5 to +5.8) |
| warden | 263 | 36.1% | 587 | 37.0% | -0.8 (-7.8 to +6.2) |
| magistrate | 209 | 37.3% | 641 | 36.5% | +0.8 (-6.7 to +8.4) |
| clerk | 502 | 36.5% | 348 | 37.1% | -0.6 (-7.2 to +6.0) |
| surveyor | 480 | 36.5% | 370 | 37.0% | -0.6 (-7.1 to +6.0) |
| psychologist | 171 | 36.3% | 679 | 36.8% | -0.6 (-8.6 to +7.5) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling | 442 | 41.0% | 408 | 32.1% | +8.8 (+2.4 to +15.3) **\*** |
| scion | 431 | 33.4% | 419 | 40.1% | -6.7 (-13.2 to -0.2) **\*** |
| poisoner | 408 | 33.8% | 442 | 39.4% | -5.5 (-12.0 to +0.9) |
| revenant | 419 | 38.4% | 431 | 35.0% | +3.4 (-3.1 to +9.9) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| ill_omened | 189 | 43.4% | 661 | 34.8% | +8.6 (+0.6 to +16.5) **\*** |
| delusional | 224 | 30.8% | 626 | 38.8% | -8.0 (-15.2 to -0.9) **\*** |
| marked | 207 | 31.9% | 643 | 38.3% | -6.4 (-13.8 to +1.0) |
| unrequited | 230 | 41.3% | 620 | 35.0% | +6.3 (-1.1 to +13.7) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 5 night-walkers | 156 | 43.6% | 694 | 35.2% | +8.4 (-0.1 to +17.0) |
| 3 night-walkers | 355 | 32.1% | 495 | 40.0% | -7.9 (-14.4 to -1.4) **\*** |
| 4 night-walkers | 339 | 38.3% | 511 | 35.6% | +2.7 (-3.9 to +9.4) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 502 | 4.0 | 6.8% | 23.9% | 94.8% |
| rumormonger | 488 | 4.0 | 6.1% | 16.0% | 95.1% |
| surveyor | 480 | 4.2 | 6.2% | 21.5% | 95.8% |
| archivist | 441 | 3.9 | 7.3% | 21.5% | 95.7% |
| registrar | 405 | 2.6 | 43.2% | 17.8% | 81.2% |
| seer | 370 | 2.8 | 39.5% | 11.4% | 81.1% |
| nightwatch | 349 | 2.4 | 49.3% | 10.6% | 87.7% |
| dowser | 346 | 2.3 | 44.5% | 12.4% | 83.5% |
| lamplighter | 330 | 2.7 | 33.6% | 11.5% | 82.1% |
| medium | 329 | 2.8 | 31.0% | 16.1% | 88.8% |
| gravedigger | 303 | 2.5 | 47.9% | 13.5% | 83.8% |
| warden | 263 | 2.7 | 37.6% | 16.3% | 82.5% |
| monitor | 232 | 3.1 | 22.0% | 11.2% | 82.8% |
| magistrate | 209 | 2.8 | 33.0% | 8.6% | 78.0% |
| sexton | 208 | 2.8 | 31.2% | 17.8% | 75.0% |
| chronicler | 181 | 3.2 | 27.1% | 12.2% | 70.2% |
| martyr | 174 | 3.3 | 22.4% | 13.8% | 81.6% |
| psychologist | 171 | 2.8 | 30.4% | 9.4% | 78.9% |
| veteran | 169 | 4.1 | 8.9% | 24.3% | 95.9% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| medium | 219 | 124 | 1.8% | 48.4% |
| nightwatch | 196 | 123 | 0.0% | 50.5% |
| archivist | 184 | 39 | 4.3% | 47.8% |
| seer | 179 | 42 | 0.0% | 35.8% |
| surveyor | 171 | 40 | 3.5% | 38.6% |
| registrar | 170 | 35 | 0.6% | 56.5% |
| rumormonger | 165 | 31 | 6.7% | 55.8% |
| warden | 161 | 140 | 0.0% | 50.9% |
| gravedigger | 145 | 35 | 1.4% | 48.3% |
| clerk | 145 | 33 | 6.2% | 44.8% |
| dowser | 137 | 30 | 0.0% | 44.5% |
| monitor | 124 | 25 | 0.0% | 45.2% |
| magistrate | 120 | 28 | 0.8% | 46.7% |
| lamplighter | 119 | 68 | 1.7% | 57.1% |
| psychologist | 117 | 29 | 0.0% | 38.5% |
| chronicler | 108 | 25 | 0.0% | 38.0% |
| martyr | 31 | 3 | 0.0% | 45.2% |
| sexton | 18 | 0 | 0.0% | 33.3% |
| veteran | 17 | 0 | 0.0% | 47.1% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| demon + dowser | 346 | 46.8% | 504 | 29.8% | +17.1 (+10.5 to +23.7) |
| dowser + rumormonger | 202 | 48.5% | 648 | 33.0% | +15.5 (+7.7 to +23.3) |
| clerk + dowser | 219 | 45.7% | 631 | 33.6% | +12.1 (+4.5 to +19.6) |
| demon + nightwatch | 349 | 42.7% | 501 | 32.5% | +10.2 (+3.5 to +16.8) |

### 10 NPCs, passive, vindictus alone on the script, forced

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| dowser | 346 | 42.5% | 504 | 27.8% | +14.7 (+8.2 to +21.2) **\*** |
| nightwatch | 349 | 40.1% | 501 | 29.3% | +10.8 (+4.3 to +17.3) **\*** |
| martyr | 174 | 25.9% | 676 | 35.8% | -9.9 (-17.4 to -2.5) **\*** |
| gravedigger | 303 | 28.1% | 547 | 36.9% | -8.9 (-15.4 to -2.4) **\*** |
| registrar | 405 | 30.9% | 445 | 36.4% | -5.5 (-11.9 to +0.8) |
| medium | 329 | 30.4% | 521 | 35.9% | -5.5 (-12.0 to +1.0) |
| veteran | 169 | 31.4% | 681 | 34.4% | -3.0 (-10.9 to +4.9) |
| chronicler | 181 | 35.4% | 669 | 33.3% | +2.0 (-5.8 to +9.9) |
| psychologist | 171 | 32.2% | 679 | 34.2% | -2.0 (-9.9 to +5.9) |
| sexton | 208 | 35.1% | 642 | 33.3% | +1.8 (-5.7 to +9.2) |
| warden | 263 | 35.0% | 587 | 33.2% | +1.8 (-5.1 to +8.7) |
| surveyor | 480 | 34.4% | 370 | 33.0% | +1.4 (-5.0 to +7.8) |
| clerk | 502 | 33.3% | 348 | 34.5% | -1.2 (-7.7 to +5.3) |
| lamplighter | 330 | 33.0% | 520 | 34.2% | -1.2 (-7.7 to +5.3) |
| seer | 370 | 34.3% | 480 | 33.3% | +1.0 (-5.4 to +7.4) |
| archivist | 441 | 34.2% | 409 | 33.3% | +1.0 (-5.4 to +7.3) |
| rumormonger | 488 | 33.4% | 362 | 34.3% | -0.9 (-7.3 to +5.6) |
| magistrate | 209 | 33.5% | 641 | 33.9% | -0.4 (-7.7 to +7.0) |
| monitor | 232 | 33.6% | 618 | 33.8% | -0.2 (-7.3 to +6.9) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling | 442 | 37.6% | 408 | 29.7% | +7.9 (+1.6 to +14.2) **\*** |
| poisoner | 408 | 30.1% | 442 | 37.1% | -7.0 (-13.3 to -0.6) **\*** |
| scion | 431 | 32.7% | 419 | 34.8% | -2.1 (-8.5 to +4.2) |
| revenant | 419 | 34.4% | 431 | 33.2% | +1.2 (-5.2 to +7.5) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| ill_omened | 189 | 41.8% | 661 | 31.5% | +10.3 (+2.5 to +18.2) **\*** |
| delusional | 224 | 28.1% | 626 | 35.8% | -7.7 (-14.6 to -0.7) **\*** |
| marked | 207 | 30.4% | 643 | 34.8% | -4.4 (-11.7 to +2.9) |
| unrequited | 230 | 35.7% | 620 | 33.1% | +2.6 (-4.6 to +9.8) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 3 night-walkers | 355 | 30.4% | 495 | 36.2% | -5.7 (-12.1 to +0.7) |
| 5 night-walkers | 156 | 37.8% | 694 | 32.9% | +5.0 (-3.4 to +13.3) |
| 4 night-walkers | 339 | 35.4% | 511 | 32.7% | +2.7 (-3.8 to +9.2) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 502 | 4.0 | 6.8% | 21.3% | 94.8% |
| rumormonger | 488 | 4.1 | 6.1% | 18.0% | 95.1% |
| surveyor | 480 | 4.2 | 6.2% | 21.0% | 96.0% |
| archivist | 441 | 4.0 | 7.3% | 19.3% | 95.9% |
| registrar | 405 | 2.6 | 43.2% | 17.5% | 80.5% |
| seer | 370 | 2.8 | 40.3% | 11.6% | 81.1% |
| nightwatch | 349 | 2.4 | 49.6% | 11.2% | 87.4% |
| dowser | 346 | 2.4 | 44.8% | 12.4% | 83.8% |
| lamplighter | 330 | 2.8 | 33.6% | 11.5% | 81.8% |
| medium | 329 | 2.9 | 31.0% | 15.8% | 88.8% |
| gravedigger | 303 | 2.5 | 46.5% | 14.9% | 84.2% |
| warden | 263 | 2.7 | 38.0% | 15.6% | 81.7% |
| monitor | 232 | 3.0 | 22.0% | 12.5% | 83.2% |
| magistrate | 209 | 2.9 | 33.0% | 10.5% | 79.4% |
| sexton | 208 | 2.8 | 30.8% | 19.2% | 74.5% |
| chronicler | 181 | 3.1 | 27.1% | 11.0% | 70.7% |
| martyr | 174 | 3.3 | 21.3% | 13.2% | 82.8% |
| psychologist | 171 | 2.8 | 30.4% | 8.8% | 77.2% |
| veteran | 169 | 4.2 | 8.9% | 20.7% | 95.9% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| medium | 219 | 124 | 1.8% | 50.7% |
| nightwatch | 196 | 123 | 0.0% | 51.5% |
| archivist | 184 | 39 | 4.3% | 48.4% |
| seer | 179 | 42 | 0.0% | 36.3% |
| surveyor | 171 | 40 | 3.5% | 36.8% |
| registrar | 170 | 35 | 0.6% | 59.4% |
| rumormonger | 165 | 31 | 6.7% | 52.1% |
| warden | 161 | 140 | 0.0% | 48.4% |
| clerk | 145 | 33 | 6.2% | 44.1% |
| gravedigger | 144 | 35 | 1.4% | 47.9% |
| dowser | 139 | 30 | 0.0% | 45.3% |
| monitor | 124 | 25 | 0.0% | 38.7% |
| magistrate | 120 | 28 | 0.8% | 47.5% |
| lamplighter | 119 | 68 | 1.7% | 52.9% |
| psychologist | 118 | 29 | 0.0% | 39.0% |
| chronicler | 108 | 25 | 0.0% | 39.8% |
| martyr | 30 | 3 | 0.0% | 46.7% |
| sexton | 18 | 0 | 0.0% | 44.4% |
| veteran | 17 | 0 | 0.0% | 58.8% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| dowser + vindictus | 346 | 42.5% | 504 | 27.8% | +14.7 (+8.2 to +21.2) |
| dowser + rumormonger | 202 | 44.1% | 648 | 30.6% | +13.5 (+5.8 to +21.2) |
| nightwatch + vindictus | 349 | 40.1% | 501 | 29.3% | +10.8 (+4.3 to +17.3) |
| clerk + dowser | 219 | 41.6% | 631 | 31.1% | +10.5 (+3.0 to +17.9) |

## Counters: evil's bluffs and Minions against the good roles dealt

Each size and player, with every Storyteller setting and build pooled. A deal played more than once counts once, as the average of its games. Pairs need 30 deals on each side. Listed: under a 1% chance of a gap this big if the pair did nothing, and for a bluff, as clearly apart from what the role does to evil's other bluffs. **\***: it holds up against the number of pairs compared (about 1 marked pair in 10 would be chance). An unmarked pair is a lead to check, not a finding. Every pair is in the summary JSON.

### 10 NPCs, passive, demon forced

850 games of 850 deals.

**Evil's public bluff against a good role dealt: the bluffer hanged**

259 pairs compared; 3 listed, where chance alone would list about 2.6 at most; 0 marked.

| Bluff | Good role | Hanged with it (deals) | Without it (deals) | Difference (95% CI) | The role's difference over other bluffs |
|---|---|---|---|---|---|
| nightwatch | seer | 62.0% (92) | 40.4% (104) | +21.6 (+7.8 to +35.3) | -3.3 |
| lamplighter | archivist | 68.2% (66) | 43.4% (53) | +24.8 (+7.3 to +42.3) | +0.4 |
| nightwatch | archivist | 42.2% (109) | 60.9% (87) | -18.7 (-32.6 to -4.8) | +3.3 |

**Evil's public bluff against a good role dealt: good won**

259 pairs compared; 2 listed, where chance alone would list about 2.6 at most; 2 marked.

| Bluff | Good role | Good won with it (deals) | Without it (deals) | Difference (95% CI) | The role's difference over other bluffs |
|---|---|---|---|---|---|
| dowser | nightwatch | 53.3% (60) | 20.8% (77) | +32.6 (+17.3 to +47.8) **\*** | +8.8 |
| nightwatch | archivist | 22.0% (109) | 41.4% (87) | -19.4 (-32.1 to -6.6) **\*** | +3.2 |

**Minion against a good role dealt: good won**

76 pairs compared; 2 listed, where chance alone would list about 0.8 at most; 2 marked.

| Minion | Good role | Both dealt (deals) | Expected from each apart | Difference (95% CI) | Role alone (deals) | Minion alone (deals) |
|---|---|---|---|---|---|---|
| changeling | magistrate | 49.6% (115) | 25.2% | +24.3 (+9.3 to +39.3) **\*** | 22.3% (94) | 37.9% (327) |
| poisoner | dowser | 37.6% (170) | 58.2% | -20.6 (-33.5 to -7.6) **\*** | 55.7% (176) | 31.1% (238) |

### 10 NPCs, passive, vindictus alone on the script, forced

850 games of 850 deals.

**Evil's public bluff against a good role dealt: the bluffer hanged**

259 pairs compared; 3 listed, where chance alone would list about 2.6 at most; 1 marked.

| Bluff | Good role | Hanged with it (deals) | Without it (deals) | Difference (95% CI) | The role's difference over other bluffs |
|---|---|---|---|---|---|
| magistrate | nightwatch | 69.6% (46) | 33.8% (74) | +35.8 (+18.4 to +53.2) **\*** | +10.9 |
| nightwatch | seer | 63.0% (92) | 41.3% (104) | +21.7 (+7.9 to +35.5) | -1.8 |
| lamplighter | archivist | 65.2% (66) | 37.7% (53) | +27.4 (+9.9 to +44.9) | +0.4 |

**Evil's public bluff against a good role dealt: good won**

259 pairs compared; 2 listed, where chance alone would list about 2.6 at most; 1 marked.

| Bluff | Good role | Good won with it (deals) | Without it (deals) | Difference (95% CI) | The role's difference over other bluffs |
|---|---|---|---|---|---|
| medium | registrar | 26.0% (100) | 49.2% (118) | -23.2 (-35.8 to -10.5) **\*** | -3.6 |
| nightwatch | archivist | 20.2% (109) | 39.1% (87) | -18.9 (-31.4 to -6.4) | +3.3 |

**Minion against a good role dealt: good won**

76 pairs compared; 0 listed, where chance alone would list about 0.8 at most; 0 marked.

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|

## Watch list (Michael, Dec 13)

The items under "Watch in the next sweeps" in docs/balance_sweep.md, with the reference figure where there is one. Claim worth is the public record's (Evil.public_claim_value), the Warden kept apart. Records from before the watch are skipped.

### 10 NPCs, passive, demon forced (n=850)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 41 | 26.8% | – |
| One kill night survived | 437 | 36.4% | 36% |
| Two or more | 326 | 39.6% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 1346 | 596 | 44.3% | 65% |
| Mid claim (worth 3) | 1300 | 550 | 42.3% | 41% |
| Low claim (worth 2) | 1580 | 569 | 36.0% | – |
| Claim worth nothing now (spent, Martyr, ...) | 6000 | 875 | 14.6% | – |
| The Warden | 302 | 128 | 42.4% | 22% |
| Never claimed | 5301 | 718 | 13.5% | 8% |

- Strong good claimants hanged: 122 of 895 (13.6%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 1.15 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 354, Minion 408, both 0, neither 214 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.55 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.44 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 79.
- Readings about others doubted: 0.79 a game.
- Confronting a secret: 2.32 a game (1280 honest answers, 691 evil denials, 0 admissions of the Mark). Lies: 22.15 a game, of which confrontation denials 0.81 a game.
- Evil alibi lies: 0.08 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 405 of 621 (65.2%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 3607 kill choices (65 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 327 of 3542 (9.2%), and to spare its Demon frame in 787 of 3542 (22.2%).
- Evil reworking a made-up reading: 108 of 6119 (1.8%) of the checked readings (6123 made up, 4 never checked). Of the rest: kept 5267, slipped through unnoticed 384, held back 345, told true instead 15. Lies that did little against the frame but were kept to shield a teammate: 29.
- "I lost the thread": no presented cases heard in this cell.
- Spare the Delusional (smarter evil 3.1): evil took 61 kill candidates to be Delusional, 35 of 61 (57.4%) of them rightly; it saw through 35 of 582 (6.0%) of the real Delusional's candidacies. The spare changed the pick 16 times; 25 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 80 claimants poisoned (64 after a wrong poisoned reading, 16 after only true clears), declined 90, broke off 2. Kept poisoned 161 nights; of the 141 readings shared from them, 126 of 141 (89.4%) misled. Killed all the same while kept: 12.
- A failed kill's penalty lifted once its protector was gone: 10 candidacies; the Demon went back for them 8 times.
- Reading an unclaimed walker (smarter evil 3.5): 121 kill candidacies carried the walker bonus. Really a walking gift: 80 of 121 (66.1%); the Unrequited: 20; anything else: 21. The bonus changed the pick 51 times; 56 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 149 opportunities in 850 games (0.18 a game, 0.06 per evil soul); evil took 73 of 149 (49.0%). Told by gossip 48 times, at the meeting 72. Listeners noticed the swap 0 times (and an honest relay clashed 0 times).
- Contesting a relayed dead reading (Michael, Dec 21) in 850 games: evil answered a true relay 1 times (the town sided with the teller 4, the answer 2, neither 0). Evil had 2 chances to answer a true relay and took 1.
- Backing the Demon's walking claim (Michael, Dec 22) in 850 games: the Demon told the town a walking story in 95; a Minion had 62 nights it could back one and backed 16, telling the town of 10. Good souls caught it lying 1 times. In games with a backing the Demon was hanged in 2 and the backer in 4.
- A faked quiet night (Michael, Dec 22) in 850 games: evil held a Warden or Veteran bluff in 193, had 113 nights it could fake, and faked 52 (Warden 46, Veteran 6; 38 the Demon's own bluff). The bluffer claimed the gift in 52, was hanged within two days in 10, and evil won 39. The good's mean suspicion of the bluffer went 0.15 -> 0.14 from the fake to the end, and their trust 0.52 -> 0.12.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.179, good 0.124, evil/good 1.45× (target about 1.5×, #1106). Of all accusations: evil 1982 of 6613 (30.0%), good 2372 of 9946 (23.8%). Evil borrowed the town's reason: 1892; held its tongue: 2719.
- The Revenant as evil's frame (#1107): dealt in 419 game(s); evil switched to it in 418 of 419 (99.8%); hanged in 223, with its curse ready in 212; evil won 258 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 963 of 38786 (2.5%) of good votes (6217 carried the preference); in 458 of 850 (53.9%) games.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 496 | 2295 | 4.63 |
| damning | 47 | 193 | 4.11 |
| moderate | 1264 | 4713 | 3.73 |
| weak | 2268 | 5679 | 2.50 |
| contradicts | 343 | 642 | 1.87 |
| none | 4902 | 10068 | 2.05 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| nightwatch | 865 | 13.1% | – |
| seer | 785 | 15.0% | 50.0% |
| dowser | 526 | 38.4% | 27.9% |
| lamplighter | 517 | 30.9% | 14.4% |
| gravedigger | 189 | 53.4% | – |
| archivist | 185 | 0.0% | – |
| surveyor | 173 | 24.3% | 50.0% |
| clerk | 148 | 3.4% | – |

### 10 NPCs, passive, vindictus alone on the script, forced (n=850)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 44 | 29.5% | – |
| One kill night survived | 438 | 36.8% | 36% |
| Two or more | 341 | 40.5% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 1357 | 592 | 43.6% | 65% |
| Mid claim (worth 3) | 1341 | 565 | 42.1% | 41% |
| Low claim (worth 2) | 1622 | 588 | 36.3% | – |
| Claim worth nothing now (spent, Martyr, ...) | 6189 | 945 | 15.3% | – |
| The Warden | 308 | 133 | 43.2% | 22% |
| Never claimed | 5305 | 717 | 13.5% | 8% |

- Strong good claimants hanged: 125 of 895 (14.0%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 1.14 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 337, Minion 411, both 0, neither 220 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.60 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.46 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 84.
- Readings about others doubted: 0.83 a game.
- Confronting a secret: 2.16 a game (1194 honest answers, 643 evil denials, 0 admissions of the Mark). Lies: 21.89 a game, of which confrontation denials 0.76 a game.
- Evil alibi lies: 0.07 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 405 of 621 (65.2%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 3719 kill choices (63 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 331 of 3656 (9.1%), and to spare its Demon frame in 795 of 3656 (21.7%).
- Evil reworking a made-up reading: 113 of 6220 (1.8%) of the checked readings (6223 made up, 3 never checked). Of the rest: kept 5345, slipped through unnoticed 393, held back 353, told true instead 16. Lies that did little against the frame but were kept to shield a teammate: 27.
- "I lost the thread": no presented cases heard in this cell.
- Spare the Delusional (smarter evil 3.1): evil took 65 kill candidates to be Delusional, 35 of 65 (53.8%) of them rightly; it saw through 35 of 577 (6.1%) of the real Delusional's candidacies. The spare changed the pick 15 times; 28 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 85 claimants poisoned (69 after a wrong poisoned reading, 16 after only true clears), declined 88, broke off 4. Kept poisoned 162 nights; of the 142 readings shared from them, 124 of 142 (87.3%) misled. Killed all the same while kept: 9.
- A failed kill's penalty lifted once its protector was gone: 13 candidacies; the Demon went back for them 9 times.
- Reading an unclaimed walker (smarter evil 3.5): 121 kill candidacies carried the walker bonus. Really a walking gift: 81 of 121 (66.9%); the Unrequited: 19; anything else: 21. The bonus changed the pick 53 times; 59 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 148 opportunities in 850 games (0.17 a game, 0.06 per evil soul); evil took 69 of 148 (46.6%). Told by gossip 45 times, at the meeting 67. Listeners noticed the swap 0 times (and an honest relay clashed 0 times).
- Contesting a relayed dead reading (Michael, Dec 21) in 850 games: evil answered a true relay 1 times (the town sided with the teller 4, the answer 2, neither 0). Evil had 1 chances to answer a true relay and took 1.
- Backing the Demon's walking claim (Michael, Dec 22) in 850 games: the Demon told the town a walking story in 96; a Minion had 59 nights it could back one and backed 12, telling the town of 8. Good souls caught it lying 1 times. In games with a backing the Demon was hanged in 1 and the backer in 4.
- A faked quiet night (Michael, Dec 22) in 850 games: evil held a Warden or Veteran bluff in 193, had 116 nights it could fake, and faked 49 (Warden 43, Veteran 6; 34 the Demon's own bluff). The bluffer claimed the gift in 49, was hanged within two days in 12, and evil won 40. The good's mean suspicion of the bluffer went 0.18 -> 0.10 from the fake to the end, and their trust 0.50 -> 0.17.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.178, good 0.124, evil/good 1.44× (target about 1.5×, #1106). Of all accusations: evil 1998 of 6656 (30.0%), good 2396 of 9990 (24.0%). Evil borrowed the town's reason: 2125; held its tongue: 2922.
- The Revenant as evil's frame (#1107): dealt in 419 game(s); evil switched to it in 418 of 419 (99.8%); hanged in 230, with its curse ready in 219; evil won 275 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 934 of 39302 (2.4%) of good votes (5971 carried the preference); in 439 of 850 (51.6%) games.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 489 | 2283 | 4.67 |
| damning | 43 | 184 | 4.28 |
| moderate | 1239 | 4583 | 3.70 |
| weak | 2413 | 6046 | 2.51 |
| contradicts | 324 | 625 | 1.93 |
| none | 5031 | 10222 | 2.03 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| nightwatch | 879 | 21.5% | – |
| seer | 795 | 14.8% | 50.0% |
| dowser | 532 | 38.7% | 28.1% |
| lamplighter | 522 | 30.7% | 14.5% |
| gravedigger | 195 | 51.3% | – |
| archivist | 185 | 0.0% | – |
| surveyor | 173 | 24.3% | 50.0% |
| clerk | 148 | 3.4% | – |

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, passive, demon forced (n=850 games, 34012 good votes)

- Yes: 14177 (41.7%). Close: 3378 (9.9%). Pivotal: 6078 (17.9%); close and pivotal: 613 (1.8%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 14095 | 3497 |
| shared_execution_priority | 2636 | 426 |
| town_pressure | 1660 | 419 |
| prefers_block | 963 | 254 |
| player_votes_no | 747 | 171 |
| self_nomination | 585 | 12 |
| revenant_curse | 232 | 27 |
| gravedigger_wants_hanging | 128 | 14 |
| ill_omened_cost | 62 | 19 |
| trusts_nominee | 43 | 20 |
| resentment | 24 | 4 |
| distrusts_nominator | 12 | 4 |

### 10 NPCs, passive, vindictus alone on the script, forced (n=850 games, 34405 good votes)

- Yes: 14379 (41.8%). Close: 3521 (10.2%). Pivotal: 6282 (18.3%); close and pivotal: 667 (1.9%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 14313 | 3637 |
| shared_execution_priority | 2686 | 450 |
| town_pressure | 1729 | 453 |
| prefers_block | 934 | 244 |
| player_votes_no | 790 | 193 |
| self_nomination | 622 | 7 |
| revenant_curse | 221 | 19 |
| gravedigger_wants_hanging | 128 | 13 |
| ill_omened_cost | 58 | 14 |
| trusts_nominee | 38 | 16 |
| resentment | 22 | 3 |
| distrusts_nominator | 14 | 6 |

## The belief model at the vote, and the killer's traces

For each good voter's ballot, the voter's chance that the nominee is evil as the judge weighs it and as the voter acts on it (after the acting squash, the badge lift and the player's words), from the refresh the vote read (tools/sweep_taps.gd). Killer traces: each searched kill scene's place-trace left by the killer, and whether the town could see that the killer fits it (their work, or a haunt the player had learned by the end; a passing walker's trace is left out).

### 10 NPCs, passive, demon forced (n=850 games, 33377 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.035, mean size 0.049. On opposite sides of even odds: 2120 (6.4%), the acting value the higher in 115.
- On evil nominees (18277 ballots): judge 0.681, acting 0.634.
- On good nominees (15100 ballots): judge 0.438, acting 0.417.

### 10 NPCs, passive, vindictus alone on the script, forced (n=850 games, 33774 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.036, mean size 0.049. On opposite sides of even odds: 2216 (6.6%), the acting value the higher in 116.
- On evil nominees (18429 ballots): judge 0.680, acting 0.632.
- On good nominees (15345 ballots): judge 0.439, acting 0.418.

## Where rapport, credibility and NPC trust come from

Every change to the three values, by the event that made it (sim/value_tally.gd). Share of movement is the source's absolute change over the value's total; a source at 40% or more is flagged dominant, under 1% near zero. Bot and passive cells are separate: a passive player does almost nothing, so its rapport and credibility rows show the town's own drift, not "no effect". Credibility moves only at dawn, toward the track record's target; "track record: <kind>" is each kind of claim's exact share of that move, beside the pull toward the middle, the declaration offset and the clamp.

### 10 NPCs, passive, demon forced (n=850 games)

**Rapport (NPCs' trust in the player):** per game, net +0.439, total movement 0.439.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| the Demonologist voted to spare me | 100.0% | 10.96 | +0.0400 | +0.4386 | dominant |

**Credibility (the player's track record):** no changes recorded.

**NPCs' trust in each other:** per game, net -3.434, total movement 11.438.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| voted to hang me | 19.7% | 23.46 | -0.0961 | -2.2539 |  |
| nominated me | 19.1% | 9.89 | -0.2214 | -2.1891 |  |
| agreement | 16.1% | 92.20 | +0.0200 | +1.8430 |  |
| accused me | 13.4% | 15.86 | -0.0964 | -1.5296 |  |
| voted to spare me | 9.3% | 35.65 | +0.0300 | +1.0685 |  |
| accused me (sighting) | 4.7% | 1.67 | -0.3205 | -0.5339 |  |
| accused me (reading) | 3.6% | 1.34 | -0.3082 | -0.4137 |  |
| private share (gossip bond) | 3.3% | 18.66 | +0.0181 | +0.3385 |  |
| reading confirmed (known) | 2.4% | 1.88 | +0.1476 | +0.2777 |  |
| reading about others clashed with mine | 1.9% | 0.77 | -0.2787 | -0.2151 |  |
| reading confirmed (moderate) | 1.8% | 2.60 | +0.0797 | +0.2069 |  |
| hid an unrequited love | 1.6% | 0.66 | -0.2685 | -0.1784 |  |
| reading confirmed (small) | 1.4% | 4.13 | +0.0400 | +0.1649 |  |
| caught lying about another | 0.7% | 0.17 | -0.4495 | -0.0751 | near zero |
| confided in (listener) | 0.4% | 0.63 | +0.0799 | +0.0504 | near zero |
| grief: nominated a friend | 0.3% | 0.28 | -0.1083 | -0.0299 | near zero |
| confided in (teller) | 0.2% | 0.63 | +0.0400 | +0.0252 | near zero |
| warden save (warden) | 0.0% | 0.06 | +0.0912 | +0.0055 | near zero |
| warden save (saved) | 0.0% | 0.04 | +0.0855 | +0.0038 | near zero |

### 10 NPCs, passive, vindictus alone on the script, forced (n=850 games)

**Rapport (NPCs' trust in the player):** per game, net +0.449, total movement 0.449.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| the Demonologist voted to spare me | 100.0% | 11.22 | +0.0400 | +0.4489 | dominant |

**Credibility (the player's track record):** no changes recorded.

**NPCs' trust in each other:** per game, net -3.453, total movement 11.521.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| voted to hang me | 19.9% | 23.84 | -0.0960 | -2.2881 |  |
| nominated me | 19.6% | 10.12 | -0.2226 | -2.2529 |  |
| agreement | 16.1% | 92.59 | +0.0200 | +1.8510 |  |
| accused me | 13.4% | 15.96 | -0.0965 | -1.5402 |  |
| voted to spare me | 9.4% | 35.99 | +0.0300 | +1.0787 |  |
| accused me (sighting) | 4.2% | 1.49 | -0.3226 | -0.4805 |  |
| accused me (reading) | 3.6% | 1.35 | -0.3097 | -0.4190 |  |
| private share (gossip bond) | 3.3% | 18.82 | +0.0183 | +0.3443 |  |
| reading confirmed (known) | 2.4% | 1.90 | +0.1478 | +0.2809 |  |
| reading about others clashed with mine | 2.0% | 0.81 | -0.2787 | -0.2262 |  |
| reading confirmed (moderate) | 1.8% | 2.63 | +0.0796 | +0.2095 |  |
| reading confirmed (small) | 1.5% | 4.21 | +0.0399 | +0.1681 |  |
| hid an unrequited love | 1.4% | 0.60 | -0.2690 | -0.1614 |  |
| caught lying about another | 0.6% | 0.17 | -0.4390 | -0.0739 | near zero |
| confided in (listener) | 0.4% | 0.63 | +0.0799 | +0.0504 | near zero |
| grief: nominated a friend | 0.3% | 0.27 | -0.1075 | -0.0288 | near zero |
| confided in (teller) | 0.2% | 0.63 | +0.0400 | +0.0252 | near zero |
| warden save (warden) | 0.1% | 0.07 | +0.0924 | +0.0063 | near zero |
| warden save (saved) | 0.0% | 0.05 | +0.0835 | +0.0039 | near zero |

## Marked watch

- Games with Marked dealt: 414; with an evil Marked claim: 113.
- (a) The real holder was never hanged: 93 of 113 games with an evil Marked claim; 325 of 414 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 3 | -0.184 | 0 | 3 | 3 |
| Minion | 14 | -0.007 | 1 | 13 | 14 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (1700 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 32903 | 0.49 | 4.68 | +0.49 (5581) | +0.38 (6113) | −0.38 (4075) | 47.7% | 36.8% | 5004 |
| chronicler | 27936 | 0.29 | 4.20 | +0.30 (3186) | +0.24 (3131) | −0.20 (2340) | 50.4% | 44.5% | 12002 |
| gravedigger | 19419 | 0.29 | 4.83 | +0.17 (1779) | +0.15 (2391) | −0.21 (1867) | 42.7% | 42.7% | 8490 |
| veteran | 9458 | 0.29 | 2.46 | +0.47 (986) | +0.40 (452) | −0.22 (1292) | 68.6% | 46.4% | 3391 |
| monitor | 19746 | 0.28 | 5.01 | +0.21 (2418) | +0.17 (4259) | −0.19 (2100) | 36.2% | 35.1% | 4188 |
| archivist | 166979 | 0.28 | 8.19 | +0.64 (8555) | +0.55 (15624) | −0.18 (35686) | 35.4% | 37.4% | 41418 |
| rumormonger | 174448 | 0.25 | 5.45 | +0.14 (35691) | +0.13 (52435) | −0.38 (9770) | 40.5% | 38.4% | 40035 |
| martyr | 4859 | 0.24 | 2.38 | – | – | −0.16 (1000) | – | – | 1872 |
| surveyor | 150041 | 0.23 | 5.38 | +0.24 (20108) | +0.21 (29053) | −0.20 (19262) | 40.9% | 37.9% | 36658 |
| magistrate | 17470 | 0.20 | 2.65 | +0.23 (1933) | +0.14 (2888) | −0.20 (2089) | 40.1% | 37.6% | 5783 |
| secret_claim | 56099 | 0.20 | 5.77 | +0.17 (1) | – | −0.11 (11561) | 100.0% | 100.0% | 19341 |
| warden | 93 | 0.20 | 1.53 | +0.10 (23) | +0.10 (36) | – | 39.0% | 33.3% | 11 |
| sighting | 2407 | 0.18 | 2.78 | +0.32 (135) | +0.21 (173) | −0.12 (433) | 43.8% | 35.5% | 149 |
| alibi | 1269 | 0.18 | 0.98 | +0.10 (132) | +0.09 (202) | −0.22 (258) | 39.5% | 38.0% | 119 |
| claim | 24759 | 0.17 | 5.61 | +0.16 (6) | – | −0.18 (1008) | 100.0% | 83.3% | 2107 |
| psychologist | 7516 | 0.15 | 1.47 | +0.34 (141) | +0.36 (416) | −0.11 (871) | 25.3% | 34.4% | 2365 |
| nightwatch | 1697 | 0.14 | 1.34 | +0.27 (122) | +0.18 (254) | −0.10 (355) | 32.4% | 33.9% | 14 |
| lamplighter | 82 | 0.13 | 1.77 | – | – | −0.24 (6) | – | – | 0 |
| registrar | 4936 | 0.13 | 3.23 | +0.24 (128) | +0.32 (149) | −0.14 (427) | 46.2% | 42.2% | 688 |
| clerk | 92477 | 0.12 | 5.46 | +0.08 (15065) | +0.07 (23531) | −0.21 (5943) | 39.0% | 35.8% | 17376 |
| seer | 13952 | 0.11 | 2.86 | +0.13 (1628) | +0.11 (3332) | −0.08 (1933) | 32.8% | 34.2% | 1444 |
| sexton | 125 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 21142 | 0.49 | 4.24 | +0.46 (3465) | +0.41 (4308) | −0.39 (2661) | 44.6% | 35.5% | 3008 |
| chronicler | 14751 | 0.30 | 4.17 | +0.30 (1545) | +0.25 (1420) | −0.21 (1166) | 52.1% | 46.7% | 7040 |
| veteran | 4620 | 0.29 | 2.46 | +0.49 (426) | +0.42 (187) | −0.22 (603) | 69.5% | 51.4% | 2011 |
| gravedigger | 12601 | 0.29 | 4.80 | +0.17 (1211) | +0.15 (1565) | −0.21 (1017) | 43.6% | 43.7% | 5930 |
| monitor | 15245 | 0.28 | 5.01 | +0.22 (1894) | +0.18 (3396) | −0.19 (1566) | 35.8% | 34.8% | 3204 |
| archivist | 64450 | 0.27 | 6.35 | +0.62 (2875) | +0.53 (5178) | −0.17 (12487) | 35.7% | 38.7% | 21407 |
| rumormonger | 65652 | 0.25 | 4.54 | +0.14 (11803) | +0.13 (16379) | −0.37 (3665) | 41.9% | 40.1% | 20371 |
| surveyor | 55049 | 0.23 | 4.67 | +0.24 (6489) | +0.21 (8844) | −0.21 (6452) | 42.3% | 39.9% | 18740 |
| martyr | 2448 | 0.23 | 2.38 | – | – | −0.16 (460) | – | – | 1064 |
| magistrate | 13571 | 0.20 | 2.65 | +0.24 (1441) | +0.15 (2145) | −0.20 (1620) | 40.2% | 37.4% | 4602 |
| secret_claim | 25664 | 0.19 | 5.63 | +0.17 (1) | – | −0.11 (4771) | 100.0% | 100.0% | 10908 |
| warden | 84 | 0.19 | 1.53 | +0.09 (21) | +0.10 (32) | – | 39.6% | 33.9% | 11 |
| alibi | 1110 | 0.18 | 0.98 | +0.09 (111) | +0.09 (175) | −0.22 (229) | 38.8% | 37.4% | 90 |
| sighting | 2274 | 0.18 | 2.78 | +0.34 (120) | +0.22 (148) | −0.13 (416) | 44.8% | 35.9% | 130 |
| claim | 10452 | 0.17 | 5.26 | +0.21 (4) | – | −0.17 (486) | 100.0% | 91.7% | 1343 |
| psychologist | 4330 | 0.15 | 1.32 | +0.32 (83) | +0.36 (219) | −0.11 (481) | 27.5% | 34.0% | 1549 |
| nightwatch | 1621 | 0.14 | 1.34 | +0.28 (117) | +0.18 (243) | −0.10 (330) | 32.5% | 33.7% | 14 |
| lamplighter | 78 | 0.14 | 1.77 | – | – | −0.24 (6) | – | – | 0 |
| registrar | 3228 | 0.13 | 3.23 | +0.24 (106) | +0.30 (99) | −0.15 (243) | 51.7% | 42.5% | 432 |
| clerk | 30150 | 0.13 | 5.26 | +0.08 (4228) | +0.08 (6425) | −0.22 (1845) | 39.7% | 36.9% | 7906 |
| seer | 10622 | 0.11 | 2.86 | +0.13 (1191) | +0.11 (2639) | −0.08 (1541) | 31.1% | 33.4% | 879 |
| sexton | 65 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 46.2% / 43.0% (21639) | – | 27.5% / 30.4% (6543) | – | 30.8% of 6915 | 36.6% of 4186 | 3253 (−0.64) / 873 (+0.43) | 1077 (−0.28) / 795 (+1.28) |
| archivist | 51.1% / 43.5% (5430) | 0.0% / 36.8% (237) | 4.2% / 27.8% (2386) | – | 39.8% of 20943 | 36.4% of 9805 | 1583 (−0.15) / 341 (+0.33) | 531 (−0.09) / 495 (+0.48) |
| surveyor | 51.0% / 43.3% (10865) | 35.6% / 47.9% (421) | 19.7% / 30.1% (4047) | – | 34.2% of 11960 | 38.8% of 4619 | 2202 (−0.06) / 58 (+0.24) | 967 (−0.07) / 77 (+0.72) |
| clerk | 48.2% / 40.0% (7236) | 30.5% / 43.3% (508) | 20.2% / 28.0% (2909) | – | 17.1% of 4129 | 51.0% of 1801 | 3220 (−0.06) / 497 (+0.24) | 1209 (−0.07) / 273 (+0.47) |
| secret_claim | 100.0% / 100.0% (1) | – | – | – | 47.9% of 3974 | 37.0% of 7747 | 0 / 1081 (+0.56) | 0 / 1953 (+0.92) |
| dowser | 49.5% / 37.3% (6181) | 28.7% / 38.5% (355) | 24.5% / 26.1% (1237) | – | 26.3% of 7828 | 27.5% of 1252 | 432 (−0.20) / 115 (+0.43) | 77 (−0.10) / 32 (+1.26) |
| monitor | 41.1% / 39.7% (3071) | 43.5% / 41.4% (138) | 27.5% / 27.1% (2081) | – | 37.9% of 3099 | 25.4% of 1213 | 811 (−0.84) / 509 (+0.38) | 571 (−0.62) / 264 (+1.26) |
| chronicler | 59.1% / 50.5% (1844) | – | 40.7% / 40.4% (1121) | – | 36.6% of 1588 | 36.2% of 1617 | 669 (−0.53) / 89 (+0.23) | 465 (−0.32) / 318 (+0.96) |
| magistrate | 53.1% / 44.6% (1669) | 41.3% / 47.6% (126) | 28.0% / 30.1% (1791) | – | 36.5% of 2845 | 34.5% of 1496 | 408 (−0.10) / 48 (+0.23) | 359 (−0.09) / 69 (+0.37) |
| gravedigger | 54.7% / 54.7% (1371) | 36.6% / 37.3% (93) | 32.5% / 32.6% (1312) | – | 39.9% of 1845 | 31.1% of 798 | 490 (−0.12) / 79 (+1.05) | 458 (−0.10) / 149 (+0.83) |
| seer | 42.0% / 36.0% (2662) | 37.1% / 39.4% (194) | 0.2% / 24.9% (974) | – | 30.8% of 4153 | 34.1% of 437 | 574 (−0.15) / 177 (+0.21) | 29 (−0.16) / 189 (+0.12) |
| claim | 100.0% / 100.0% (1) | – | 100.0% / 88.9% (3) | – | 55.8% of 516 | 35.2% of 563 | 44 (−0.07) / 4991 (+0.14) | 118 (−0.07) / 2865 (+0.21) |
| veteran | 71.2% / 51.6% (586) | – | 33.3% / 47.1% (27) | – | 36.7% of 1550 | 47.2% of 72 | 39 (−0.12) / 306 (+0.35) | 8 (−0.10) / 21 (+0.47) |
| psychologist | 37.5% / 40.8% (136) | 33.3% / 22.2% (6) | 18.8% / 28.7% (160) | – | 39.5% of 646 | 32.8% of 668 | 435 (−0.10) / 11 (+0.21) | 577 (−0.09) / 92 (+0.28) |
| registrar | 47.0% / 46.0% (164) | – | 70.7% / 28.3% (41) | – | 44.5% of 398 | 26.7% of 247 | 1347 (−0.07) / 64 (+0.39) | 451 (−0.07) / 56 (+0.48) |
| martyr | – | – | – | – | 39.4% of 845 | 37.1% of 124 | 30 (−0.06) / 166 (+0.68) | 0 / 32 (+0.57) |
| sighting | 47.8% / 36.9% (230) | 75.0% / 38.1% (8) | 13.3% / 27.3% (30) | – | 29.0% of 1166 | 25.0% of 248 | 18 (−0.65) / 274 (+0.23) | 6 (−0.54) / 98 (+0.42) |
| nightwatch | 32.8% / 34.7% (320) | 0.0% / 37.5% (2) | 31.6% / 25.0% (38) | – | 34.4% of 908 | 8.3% of 168 | 91 (−0.17) / 32 (+0.35) | 34 (−0.26) / 8 (+0.29) |
| alibi | 38.8% / 37.4% (286) | – | – | – | 31.4% of 704 | – | 0 / 0 | – |
| warden | 43.3% / 37.1% (30) | – | 34.8% / 29.6% (23) | – | 0.0% of 5 | 0.0% of 4 | 3 (−0.24) / 2 (+0.10) | 6 (−0.09) / 0 |
| lamplighter | – | – | – | – | – | – | 34 (−0.06) / 0 | 22 (−0.06) / 0 |
| sexton | – | – | – | – | – | – | 61 (−0.06) / 0 | 4 (−0.06) / 0 |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| core:alibix3+archivist+dowserx4+monitorx3+nightwatchx4+psychologist+rumormonger+sightingx5+surveyor | 36 | 3.58 | 7.22 | – | – | −2.70 (4) | – | – | 0 |
| core:archivist+claim+dowserx3+magistratex4+monitorx2+rumormonger+secret_claim | 18 | 3.51 | 5.60 | – | – | – | – | – | 6 |
| core:alibix2+dowserx3+lamplighterx3+nightwatchx3+own_face+rumormonger+secret_claim+seerx3+sightingx7+surveyor | 16 | 3.48 | 6.70 | – | – | – | – | – | 0 |
| item:alibix3+nightwatchx4+sightingx5+wardenx2 | 17 | 3.20 | 5.82 | – | – | −2.92 (2) | – | – | 1 |
| core:alibix5+archivist+chronicler+clerk+dowserx2+nightwatchx4+own_face+psychologistx2+registrarx3+secret_claim+sightingx4+surveyor | 18 | 3.16 | 7.03 | – | – | – | – | – | 2 |
| core:alibix4+dowserx3+lamplighterx3+nightwatchx3+own_face+rumormonger+seerx3+sightingx9+surveyor | 18 | 3.12 | 5.67 | – | – | – | – | – | 0 |
| core:alibix4+archivist+dowser+monitorx3+nightwatchx4+registrarx4+rumormonger+seerx4+sexton+sightingx5 | 18 | 3.09 | 6.76 | – | – | – | – | – | 4 |
| core:alibix4+archivist+lamplighterx4+nightwatchx4+own_facex2+psychologistx3+registrarx4+rumormonger+sexton+sightingx7 | 18 | 3.02 | 5.46 | – | – | – | – | – | 4 |
| core:alibix3+clerk+dowserx3+nightwatchx3+own_face+psychologistx2+sightingx4+surveyor+veteran+warden | 18 | 3.02 | 4.42 | +1.66 (2) | – | – | 100.0% | 100.0% | 4 |
| core:alibix5+archivist+chronicler+dowserx2+nightwatchx4+own_face+psychologistx3+registrarx3+secret_claim+sightingx4+surveyor | 18 | 3.00 | 6.99 | – | – | – | – | – | 2 |
| core:alibix2+dowserx3+lamplighterx3+nightwatchx3+own_face+rumormonger+seerx3+sightingx7+surveyor | 18 | 2.98 | 6.43 | – | – | – | – | – | 0 |
| core:alibix4+archivist+lamplighterx3+nightwatchx3+own_face+psychologistx2+registrarx3+rumormonger+sexton+sightingx5 | 18 | 2.96 | 5.43 | – | – | – | – | – | 2 |
| core:alibix3+clerk+dowserx2+nightwatchx2+rumormonger+sightingx3+surveyor | 18 | 2.91 | 5.10 | +5.10 (2) | – | – | 100.0% | 50.0% | 2 |
| core:alibix3+chronicler+claim+clerk+lamplighterx3+nightwatchx2+seerx4+sightingx4+surveyor | 16 | 2.91 | 6.85 | – | – | −3.53 (2) | – | – | 0 |
| core:alibix2+archivist+chronicler+claim+dowserx6+magistratex2+nightwatchx6+own_face+registrarx3+rumormonger+sightingx8+veteran | 18 | 2.90 | 6.77 | +1.42 (3) | – | −0.25 (1) | 100.0% | 100.0% | 0 |
| item:alibix2+nightwatchx4+sightingx9+wardenx2 | 17 | 2.90 | 5.82 | – | – | – | – | – | 1 |
| core:alibix2+archivist+dowserx3+lamplighter+magistratex3+monitorx2+sightingx5 | 18 | 2.89 | 7.13 | – | – | – | – | – | 4 |
| core:alibix6+archivist+chronicler+dowserx5+magistratex2+nightwatchx5+own_face+registrarx3+rumormonger+sightingx3+veteran | 18 | 2.83 | 6.63 | +0.63 (2) | – | – | 100.0% | 50.0% | 0 |
| item:alibix5+nightwatchx4+own_facex3+sightingx8 | 18 | 2.79 | 5.55 | – | – | – | – | – | 4 |
| item:alibix8+lamplighterx4+nightwatchx4+own_facex2+sightingx15 | 18 | 2.78 | 4.95 | – | – | – | – | – | 4 |
| core:alibix3+archivist+clerkx2+gravedigger+lamplighterx3+monitorx3+nightwatchx4+sightingx7+surveyor | 18 | 2.72 | 8.59 | – | – | – | – | – | 0 |
| core:archivist+clerk+dowserx3+lamplighterx3+monitorx2+own_face+psychologistx2+registrarx3+sightingx6+surveyor+veteran+warden | 18 | 2.71 | 4.87 | – | – | – | – | – | 0 |
| core:alibix2+archivist+clerk+dowserx3+lamplighterx3+monitorx2+nightwatchx2+psychologistx2+registrar+sightingx5+surveyor | 18 | 2.71 | 4.44 | – | – | – | – | – | 0 |
| core:alibix4+gravedigger+lamplighterx2+magistratex2+own_face+registrarx4+rumormonger+sightingx5+surveyor | 14 | 2.70 | 6.32 | – | +1.26 (2) | – | 0.0% | 50.0% | 0 |
| core:alibix3+archivist+dowserx4+lamplighterx4+nightwatchx3+own_facex2+seerx3+sightingx11+surveyor | 18 | 2.69 | 5.89 | – | – | – | – | – | 2 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:lamplighterx2+magistrate+monitorx3+psychologistx3+registrar+rumormonger+surveyor | 14 | 0.68 | 2.50 | – | – | – | – | – | 5 |
| npc:clerk+monitorx2 | 19 | 0.46 | 1.25 | +0.55 (1) | +0.05 (1) | – | 50.0% | 25.0% | 11 |
| npc:dowser+lamplighterx2+magistrate+nightwatchx2 | 62 | 0.44 | 1.83 | – | +0.24 (10) | – | 0.0% | 0.0% | 6 |
| npc:dowser+magistratex3+nightwatch+rumormonger | 14 | 0.43 | 1.24 | +0.93 (1) | – | – | 100.0% | 50.0% | 6 |
| npc:chronicler+dowser+rumormonger+seerx2 | 23 | 0.42 | 2.86 | +0.23 (2) | +0.28 (1) | −0.10 (1) | 66.7% | 55.6% | 7 |
| npc:chronicler+dowserx2+nightwatch+registrar | 46 | 0.42 | 1.58 | +0.10 (2) | – | – | 100.0% | 100.0% | 16 |
| npc:monitor+nightwatchx3 | 15 | 0.40 | 1.52 | +0.05 (1) | +0.09 (1) | – | 50.0% | 50.0% | 5 |
| npc:chronicler+dowser+registrar | 27 | 0.40 | 1.38 | +0.43 (4) | +0.08 (1) | – | 80.0% | 43.3% | 12 |
| npc:gravedigger+registrar+rumormonger+surveyor | 25 | 0.39 | 2.15 | – | – | – | – | – | 10 |
| npc:chronicler+registrar+surveyor | 10 | 0.38 | 0.78 | +0.62 (2) | – | −0.20 (2) | 100.0% | 100.0% | 0 |
| npc:clerk+gravedigger+registrar+rumormonger | 19 | 0.38 | 1.37 | – | – | −0.38 (1) | – | – | 5 |
| npc:archivist+dowserx3+magistratex2 | 50 | 0.37 | 1.48 | – | +0.14 (2) | – | 0.0% | 0.0% | 25 |
| npc:dowserx2+nightwatch+psychologistx3+registrar+seerx4 | 15 | 0.37 | 3.01 | +1.59 (2) | – | −0.06 (1) | 100.0% | 33.3% | 4 |
| npc:archivist+monitorx2+rumormonger | 48 | 0.37 | 1.91 | – | – | −0.11 (6) | – | – | 13 |
| npc:monitor+registrar | 40 | 0.37 | 1.99 | +0.09 (2) | +0.19 (2) | – | 50.0% | 25.0% | 12 |
| npc:nightwatchx3+registrar | 22 | 0.36 | 1.65 | – | – | −0.08 (5) | – | – | 5 |
| npc:clerk+dowser+registrar+seer+warden | 11 | 0.36 | 1.47 | – | +0.27 (1) | – | 0.0% | 0.0% | 4 |
| npc:chronicler+clerk+registrar+seerx2 | 12 | 0.35 | 1.23 | – | – | – | – | – | 3 |
| npc:archivist+dowserx2+nightwatch | 108 | 0.35 | 1.65 | – | +0.08 (4) | −0.18 (31) | 0.0% | 52.5% | 12 |
| npc:dowser+magistrate+rumormonger | 16 | 0.34 | 0.61 | – | – | −0.24 (3) | – | – | 6 |
| npc:dowser+gravedigger+surveyor | 49 | 0.33 | 2.24 | +0.21 (3) | +0.13 (1) | −0.36 (9) | 75.0% | 70.0% | 12 |
| npc:chronicler+dowser+psychologist | 14 | 0.33 | 1.26 | – | – | – | – | – | 9 |
| npc:chronicler+dowserx2+registrar+rumormonger | 79 | 0.33 | 1.96 | – | +0.21 (5) | – | 0.0% | 0.0% | 23 |
| npc:archivist+chronicler+claim+monitorx2+seerx2+surveyor | 28 | 0.33 | 0.86 | – | – | −0.41 (2) | – | – | 8 |
| npc:archivist+chronicler+magistrate+rumormonger | 38 | 0.33 | 1.10 | +0.16 (6) | +0.15 (4) | – | 60.0% | 33.3% | 6 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 1 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, passive, demon forced | 94.5 | 185.1 | 683.8 |
| 10 NPCs, passive, vindictus alone on the script, forced | 104.8 | 216.5 | 770.3 |

Slowest seeds: 330706 (10 NPCs passive_force_vindictus_only, 770 s), 330769 (10 NPCs passive_force_vindictus_only, 693 s), 330258 (10 NPCs passive_force_vindictus_only, 687 s), 330769 (10 NPCs passive_force_demon, 684 s), 330634 (10 NPCs passive_force_demon, 571 s), 330634 (10 NPCs passive_force_vindictus_only, 570 s), 330000 (10 NPCs passive_force_vindictus_only, 518 s), 330000 (10 NPCs passive_force_demon, 488 s), 330404 (10 NPCs passive_force_demon, 482 s), 330258 (10 NPCs passive_force_demon, 471 s), 330404 (10 NPCs passive_force_vindictus_only, 432 s), 330497 (10 NPCs passive_force_demon, 425 s), 330533 (10 NPCs passive_force_vindictus_only, 414 s), 330139 (10 NPCs passive_force_vindictus_only, 404 s), 330291 (10 NPCs passive_force_vindictus_only, 393 s), 330629 (10 NPCs passive_force_demon, 368 s), 330790 (10 NPCs passive_force_vindictus_only, 364 s), 330530 (10 NPCs passive_force_demon, 362 s), 330562 (10 NPCs passive_force_vindictus_only, 360 s), 330222 (10 NPCs passive_force_vindictus_only, 357 s)

