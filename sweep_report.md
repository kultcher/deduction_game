# Balance sweep report

Records: 1958 games, 3 failed, 0 stuck (left out of the rates). Commit(s): `8a1bf72cb3`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 958 | 70.4% (67.4%–73.2%) | 4.01 | 0.78 | 1.88 | 2.38 | 9.4% | 0.14 |
| 10 NPCs, passive | 1000 | 41.9% (38.9%–45.0%) | 4.55 | 1.24 | 1.35 | 2.67 | 3.9% | 0.19 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 8.60 | 11.6% | 24.2% | 3.76 | 11.8% | 11.6% | 9.8% |
| 10 NPCs, passive | 10.40 | 10.1% | 34.9% | 4.93 | 23.8% | 23.6% | 20.4% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=958)

- The Demon's host was executed.: 674 (70.4%)
- Only two townsfolk remain and the Demon still walks among them.: 214 (22.3%)
- No good soul remains.: 70 (7.3%)
- Demon evidence on the board: 99.8% of games; good win rate 70.3% of 956
- Demon evidence reachable: 76.4% of games; good win rate 70.1% of 732
- Neither: 0.1% of games; good win rate 100.0% of 1
- Deal fallback (guarantees or night-walker band not met): 0 games

**10 NPCs, passive** (n=1000)

- The Demon's host was executed.: 419 (41.9%)
- Only two townsfolk remain and the Demon still walks among them.: 302 (30.2%)
- No good soul remains.: 279 (27.9%)
- Demon evidence on the board: 75.6% of games; good win rate 45.2% of 756
- Demon evidence reachable: 99.8% of games; good win rate 41.8% of 998
- Neither: 0.2% of games; good win rate 100.0% of 2
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, bot insight 1.0

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| dowser | 357 | 75.4% | 601 | 67.4% | +8.0 (+2.1 to +13.8) **\*** |
| veteran | 192 | 64.1% | 766 | 71.9% | -7.9 (-15.4 to -0.4) **\*** |
| lamplighter | 289 | 74.4% | 669 | 68.6% | +5.8 (-0.4 to +11.9) |
| augur | 229 | 74.7% | 729 | 69.0% | +5.7 (-0.9 to +12.2) |
| psychologist | 175 | 66.3% | 783 | 71.3% | -5.0 (-12.7 to +2.7) |
| magistrate | 164 | 66.5% | 794 | 71.2% | -4.7 (-12.6 to +3.2) |
| nightwatch | 329 | 73.3% | 629 | 68.8% | +4.4 (-1.6 to +10.4) |
| registrar | 365 | 67.9% | 593 | 71.8% | -3.9 (-9.9 to +2.1) |
| martyr | 183 | 67.2% | 775 | 71.1% | -3.9 (-11.4 to +3.6) |
| sexton | 184 | 67.4% | 774 | 71.1% | -3.7 (-11.2 to +3.8) |
| surveyor | 590 | 71.7% | 368 | 68.2% | +3.5 (-2.5 to +9.5) |
| warden | 297 | 72.7% | 661 | 69.3% | +3.4 (-2.7 to +9.6) |
| gravedigger | 362 | 68.2% | 596 | 71.6% | -3.4 (-9.4 to +2.6) |
| rumormonger | 530 | 69.1% | 428 | 72.0% | -2.9 (-8.7 to +2.9) |
| medium | 300 | 68.7% | 658 | 71.1% | -2.5 (-8.7 to +3.8) |
| executor | 170 | 72.4% | 788 | 69.9% | +2.4 (-5.0 to +9.9) |
| archivist | 545 | 69.4% | 413 | 71.7% | -2.3 (-8.1 to +3.5) |
| chronicler | 184 | 71.7% | 774 | 70.0% | +1.7 (-5.5 to +9.0) |
| confessor | 298 | 69.5% | 660 | 70.8% | -1.3 (-7.6 to +5.0) |
| monitor | 166 | 71.1% | 792 | 70.2% | +0.9 (-6.7 to +8.5) |
| clerk | 572 | 70.6% | 386 | 69.9% | +0.7 (-5.2 to +6.6) |
| seer | 225 | 70.7% | 733 | 70.3% | +0.4 (-6.4 to +7.2) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer | 362 | 81.8% | 596 | 63.4% | +18.3 (+12.8 to +23.9) **\*** |
| scion | 320 | 61.6% | 638 | 74.8% | -13.2 (-19.5 to -6.9) **\*** |
| changeling | 429 | 69.2% | 529 | 71.3% | -2.0 (-7.9 to +3.8) |
| revenant | 356 | 69.1% | 602 | 71.1% | -2.0 (-8.0 to +4.0) |
| poisoner | 449 | 69.5% | 509 | 71.1% | -1.6 (-7.4 to +4.2) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| ill_omened | 253 | 77.5% | 705 | 67.8% | +9.7 (+3.5 to +15.9) **\*** |
| unrequited | 244 | 66.4% | 714 | 71.7% | -5.3 (-12.1 to +1.5) |
| delusional | 235 | 67.2% | 723 | 71.4% | -4.1 (-11.0 to +2.7) |
| marked | 226 | 69.9% | 732 | 70.5% | -0.6 (-7.4 to +6.3) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 5 night-walkers | 165 | 73.3% | 793 | 69.7% | +3.6 (-3.9 to +11.1) |
| 4 night-walkers | 389 | 68.4% | 569 | 71.7% | -3.3 (-9.2 to +2.6) |
| 3 night-walkers | 404 | 71.0% | 554 | 69.9% | +1.2 (-4.7 to +7.0) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| surveyor | 590 | 3.1 | 10.7% | 11.2% | 92.4% |
| clerk | 572 | 3.1 | 8.9% | 14.5% | 95.3% |
| archivist | 545 | 2.7 | 18.3% | 12.5% | 95.4% |
| rumormonger | 530 | 3.2 | 6.8% | 14.2% | 96.4% |
| registrar | 365 | 2.5 | 27.1% | 8.8% | 85.8% |
| gravedigger | 362 | 2.2 | 39.8% | 6.6% | 87.6% |
| dowser | 357 | 1.9 | 57.1% | 6.4% | 89.4% |
| nightwatch | 329 | 2.0 | 50.8% | 2.7% | 89.4% |
| medium | 300 | 2.5 | 28.3% | 9.3% | 84.7% |
| confessor | 298 | 2.4 | 37.2% | 8.7% | 87.6% |
| warden | 297 | 2.4 | 32.3% | 14.5% | 84.2% |
| lamplighter | 289 | 2.6 | 21.8% | 8.3% | 86.2% |
| augur | 229 | 2.3 | 34.1% | 8.7% | 83.0% |
| seer | 225 | 2.3 | 38.7% | 4.4% | 85.3% |
| veteran | 192 | 3.6 | 2.6% | 22.4% | 90.6% |
| sexton | 184 | 2.9 | 14.1% | 20.7% | 82.1% |
| chronicler | 184 | 2.7 | 13.6% | 12.5% | 70.7% |
| martyr | 183 | 2.6 | 14.2% | 12.0% | 88.0% |
| psychologist | 175 | 2.6 | 23.4% | 10.9% | 84.0% |
| executor | 170 | 2.8 | 18.2% | 10.6% | 87.1% |
| monitor | 166 | 2.6 | 23.5% | 6.0% | 90.4% |
| magistrate | 164 | 2.4 | 33.5% | 9.8% | 86.6% |

**Evil bluffs claimed**

| Bluff | Times claimed | Contested | Bluffer executed |
|---|---|---|---|
| rumormonger | 209 | 5.3% | 69.4% |
| gravedigger | 195 | 1.0% | 61.0% |
| dowser | 195 | 1.0% | 75.4% |
| archivist | 186 | 2.7% | 68.3% |
| registrar | 178 | 0.0% | 74.2% |
| clerk | 169 | 7.1% | 73.4% |
| surveyor | 163 | 5.5% | 58.9% |
| confessor | 152 | 2.0% | 71.1% |
| lamplighter | 148 | 0.7% | 60.1% |
| nightwatch | 147 | 0.7% | 61.9% |
| medium | 141 | 0.7% | 61.0% |
| psychologist | 123 | 0.8% | 54.5% |
| magistrate | 116 | 1.7% | 57.8% |
| monitor | 111 | 0.0% | 61.3% |
| augur | 110 | 0.9% | 30.9% |
| chronicler | 106 | 0.0% | 78.3% |
| executor | 102 | 0.0% | 60.8% |
| seer | 90 | 0.0% | 50.0% |
| warden | 56 | 1.8% | 60.7% |
| veteran | 31 | 0.0% | 54.8% |
| sexton | 27 | 3.7% | 63.0% |
| martyr | 24 | 4.2% | 54.2% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer + demon | 362 | 81.8% | 596 | 63.4% | +18.3 (+12.8 to +23.9) |
| breathstealer + clerk | 221 | 82.4% | 737 | 66.8% | +15.6 (+9.5 to +21.7) |
| demon + scion | 320 | 61.6% | 638 | 74.8% | -13.2 (-19.5 to -6.9) |
| breathstealer + surveyor | 225 | 80.4% | 733 | 67.3% | +13.2 (+7.0 to +19.4) |
| breathstealer + rumormonger | 202 | 80.2% | 756 | 67.7% | +12.5 (+6.0 to +18.9) |
| dowser + surveyor | 207 | 78.3% | 751 | 68.2% | +10.1 (+3.6 to +16.6) |

### 10 NPCs, passive

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 343 | 49.9% | 657 | 37.7% | +12.1 (+5.6 to +18.6) **\*** |
| dowser | 373 | 46.6% | 627 | 39.1% | +7.6 (+1.2 to +13.9) **\*** |
| psychologist | 184 | 35.9% | 816 | 43.3% | -7.4 (-15.1 to +0.3) |
| chronicler | 194 | 37.1% | 806 | 43.1% | -5.9 (-13.5 to +1.7) |
| warden | 312 | 45.8% | 688 | 40.1% | +5.7 (-0.9 to +12.3) |
| clerk | 600 | 39.7% | 400 | 45.2% | -5.6 (-11.8 to +0.7) |
| veteran | 194 | 38.1% | 806 | 42.8% | -4.7 (-12.3 to +3.0) |
| martyr | 191 | 38.7% | 809 | 42.6% | -3.9 (-11.6 to +3.8) |
| monitor | 178 | 38.8% | 822 | 42.6% | -3.8 (-11.7 to +4.1) |
| surveyor | 614 | 43.3% | 386 | 39.6% | +3.7 (-2.6 to +9.9) |
| executor | 177 | 39.0% | 823 | 42.5% | -3.5 (-11.5 to +4.4) |
| augur | 243 | 44.4% | 757 | 41.1% | +3.4 (-3.8 to +10.5) |
| registrar | 380 | 40.0% | 620 | 43.1% | -3.1 (-9.3 to +3.2) |
| medium | 308 | 43.8% | 692 | 41.0% | +2.8 (-3.9 to +9.4) |
| gravedigger | 376 | 40.2% | 624 | 42.9% | -2.8 (-9.1 to +3.5) |
| sexton | 191 | 39.8% | 809 | 42.4% | -2.6 (-10.3 to +5.1) |
| seer | 235 | 40.0% | 765 | 42.5% | -2.5 (-9.7 to +4.7) |
| magistrate | 172 | 42.4% | 828 | 41.8% | +0.7 (-7.5 to +8.8) |
| archivist | 569 | 42.2% | 431 | 41.5% | +0.6 (-5.5 to +6.8) |
| confessor | 310 | 42.3% | 690 | 41.7% | +0.5 (-6.1 to +7.1) |
| lamplighter | 305 | 41.6% | 695 | 42.0% | -0.4 (-7.0 to +6.3) |
| rumormonger | 551 | 41.7% | 449 | 42.1% | -0.4 (-6.5 to +5.8) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer | 373 | 59.8% | 627 | 31.3% | +28.5 (+22.4 to +34.7) **\*** |
| scion | 341 | 33.4% | 659 | 46.3% | -12.9 (-19.1 to -6.6) **\*** |
| poisoner | 471 | 36.9% | 529 | 46.3% | -9.4 (-15.5 to -3.3) **\*** |
| revenant | 371 | 39.6% | 629 | 43.2% | -3.6 (-9.9 to +2.7) |
| changeling | 444 | 40.5% | 556 | 43.0% | -2.4 (-8.6 to +3.7) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| ill_omened | 264 | 51.1% | 736 | 38.6% | +12.5 (+5.6 to +19.5) **\*** |
| delusional | 246 | 33.7% | 754 | 44.6% | -10.8 (-17.7 to -3.9) **\*** |
| unrequited | 257 | 38.9% | 743 | 42.9% | -4.0 (-11.0 to +2.9) |
| marked | 233 | 43.3% | 767 | 41.5% | +1.9 (-5.4 to +9.1) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 3 night-walkers | 421 | 39.9% | 579 | 43.4% | -3.4 (-9.6 to +2.7) |
| 4 night-walkers | 408 | 43.9% | 592 | 40.5% | +3.3 (-2.9 to +9.6) |
| 5 night-walkers | 171 | 42.1% | 829 | 41.9% | +0.2 (-7.9 to +8.4) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| surveyor | 614 | 3.7 | 10.7% | 22.3% | 95.1% |
| clerk | 600 | 3.6 | 11.3% | 25.0% | 96.5% |
| archivist | 569 | 3.1 | 22.3% | 19.3% | 95.8% |
| rumormonger | 551 | 3.8 | 9.3% | 22.0% | 95.6% |
| registrar | 380 | 2.7 | 28.9% | 16.3% | 90.3% |
| gravedigger | 376 | 2.4 | 40.4% | 11.2% | 90.2% |
| dowser | 373 | 1.9 | 61.7% | 8.6% | 90.6% |
| nightwatch | 343 | 2.1 | 55.4% | 3.5% | 90.4% |
| warden | 312 | 2.7 | 31.7% | 18.9% | 91.0% |
| confessor | 310 | 2.5 | 38.4% | 12.3% | 90.6% |
| medium | 308 | 2.7 | 31.8% | 12.7% | 87.7% |
| lamplighter | 305 | 3.0 | 24.9% | 12.5% | 88.9% |
| augur | 243 | 2.4 | 37.4% | 11.9% | 85.6% |
| seer | 235 | 2.3 | 43.0% | 9.8% | 88.9% |
| chronicler | 194 | 3.1 | 14.9% | 17.0% | 77.3% |
| veteran | 194 | 4.1 | 3.6% | 32.0% | 93.8% |
| sexton | 191 | 3.1 | 19.4% | 30.4% | 81.7% |
| martyr | 191 | 3.2 | 10.5% | 23.0% | 90.1% |
| psychologist | 184 | 3.1 | 20.1% | 13.0% | 90.8% |
| monitor | 178 | 2.9 | 23.0% | 14.6% | 83.7% |
| executor | 177 | 3.2 | 20.9% | 18.6% | 89.8% |
| magistrate | 172 | 2.6 | 30.2% | 10.5% | 89.5% |

**Evil bluffs claimed**

| Bluff | Times claimed | Contested | Bluffer executed |
|---|---|---|---|
| rumormonger | 213 | 3.8% | 49.3% |
| gravedigger | 207 | 1.4% | 47.3% |
| dowser | 207 | 0.0% | 48.8% |
| archivist | 204 | 6.9% | 47.1% |
| registrar | 192 | 2.1% | 58.3% |
| clerk | 174 | 6.9% | 52.9% |
| surveyor | 168 | 5.4% | 43.5% |
| confessor | 166 | 1.2% | 44.0% |
| lamplighter | 159 | 1.9% | 54.1% |
| nightwatch | 157 | 0.6% | 33.1% |
| medium | 153 | 0.7% | 43.8% |
| psychologist | 129 | 1.6% | 31.8% |
| magistrate | 128 | 0.0% | 46.1% |
| chronicler | 116 | 0.0% | 43.1% |
| monitor | 112 | 0.0% | 43.8% |
| executor | 111 | 0.0% | 39.6% |
| augur | 108 | 0.0% | 28.7% |
| seer | 97 | 0.0% | 40.2% |
| warden | 53 | 0.0% | 45.3% |
| sexton | 31 | 3.2% | 51.6% |
| veteran | 29 | 3.4% | 62.1% |
| martyr | 23 | 4.3% | 43.5% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| breathstealer + demon | 373 | 59.8% | 627 | 31.3% | +28.5 (+22.4 to +34.7) |
| breathstealer + surveyor | 231 | 63.2% | 769 | 35.5% | +27.7 (+20.6 to +34.8) |
| breathstealer + rumormonger | 206 | 59.2% | 794 | 37.4% | +21.8 (+14.3 to +29.3) |
| archivist + breathstealer | 203 | 59.1% | 797 | 37.5% | +21.6 (+14.0 to +29.1) |
| breathstealer + clerk | 229 | 56.8% | 771 | 37.5% | +19.3 (+12.0 to +26.6) |
| demon + scion | 341 | 33.4% | 659 | 46.3% | -12.9 (-19.1 to -6.6) |
| demon + nightwatch | 343 | 49.9% | 657 | 37.7% | +12.1 (+5.6 to +18.6) |
| dowser + surveyor | 216 | 50.9% | 784 | 39.4% | +11.5 (+4.0 to +19.0) |
| clerk + poisoner | 282 | 33.7% | 718 | 45.1% | -11.4 (-18.0 to -4.8) |
| scion + surveyor | 201 | 32.8% | 799 | 44.2% | -11.3 (-18.7 to -4.0) |
| nightwatch + surveyor | 213 | 50.2% | 787 | 39.6% | +10.6 (+3.1 to +18.1) |

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|
| 10 | 10 NPCs, bot insight 1.0 | 958 | 331 (34.6%) | 63 (6.6%) | 343 | 221 |

## Marked watch

- Games with Marked dealt: 459; with an evil Marked claim: 127.
- (a) The real holder was never hanged: 111 of 127 games with an evil Marked claim; 408 of 459 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 2 | -0.391 | 0 | 2 | 2 |
| Minion | 11 | -0.056 | 6 | 5 | 9 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (1958 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| lamplighter | 45 | 0.52 | 2.65 | – | – | −0.30 (15) | – | – | 0 |
| dowser | 44184 | 0.51 | 5.13 | +0.47 (7229) | +0.37 (9258) | −0.47 (4909) | 43.8% | 34.4% | 7018 |
| veteran | 3051 | 0.39 | 2.69 | +0.70 (255) | +0.65 (137) | −0.22 (359) | 65.1% | 41.6% | 1073 |
| gravedigger | 28647 | 0.36 | 4.86 | +0.21 (2356) | +0.19 (3236) | −0.24 (2483) | 42.1% | 41.7% | 12772 |
| chronicler | 22064 | 0.32 | 4.70 | +0.34 (1821) | +0.28 (2358) | −0.23 (1907) | 43.6% | 40.3% | 10193 |
| archivist | 190480 | 0.31 | 5.59 | +0.66 (11570) | +0.59 (15130) | −0.21 (37800) | 43.3% | 36.0% | 44298 |
| rumormonger | 193098 | 0.30 | 5.74 | +0.17 (37214) | +0.16 (58129) | −0.48 (9365) | 39.0% | 36.2% | 45763 |
| martyr | 6185 | 0.30 | 4.61 | – | – | −0.20 (1148) | – | – | 2277 |
| augur | 6087 | 0.27 | 5.65 | +0.25 (622) | +0.21 (853) | −0.18 (467) | 42.2% | 36.8% | 2460 |
| monitor | 16182 | 0.27 | 4.63 | +0.18 (1843) | +0.17 (3993) | −0.21 (1568) | 31.6% | 33.4% | 3937 |
| surveyor | 172901 | 0.26 | 5.93 | +0.28 (21652) | +0.24 (33301) | −0.24 (21926) | 39.4% | 36.6% | 41458 |
| confessor | 35774 | 0.26 | 4.34 | +0.19 (5333) | +0.17 (10430) | −0.42 (3011) | 33.8% | 33.8% | 8866 |
| magistrate | 19077 | 0.24 | 4.40 | +0.27 (1819) | +0.17 (3310) | −0.26 (2234) | 35.5% | 34.7% | 6089 |
| secret_claim | 58453 | 0.24 | 5.88 | – | – | −0.13 (10911) | – | – | 18939 |
| warden | 20 | 0.23 | 1.53 | +0.10 (6) | +0.10 (9) | – | 40.0% | 37.8% | 1 |
| sighting | 5610 | 0.19 | 3.96 | +0.30 (328) | +0.20 (730) | −0.12 (1011) | 31.0% | 33.8% | 417 |
| claim | 30892 | 0.17 | 5.71 | – | – | −0.18 (1046) | – | – | 2888 |
| nightwatch | 1636 | 0.15 | 1.79 | +0.18 (192) | +0.14 (299) | −0.12 (261) | 39.1% | 34.4% | 23 |
| clerk | 131758 | 0.14 | 5.62 | +0.09 (23245) | +0.09 (40365) | −0.27 (7519) | 36.5% | 34.8% | 24134 |
| coverage | 27 | 0.14 | 0.34 | +0.09 (6) | +0.12 (10) | −0.22 (3) | 37.5% | 37.5% | 3 |
| refusal | 18 | 0.13 | 0.18 | – | – | – | – | – | 0 |
| trace | 36 | 0.12 | 0.27 | +0.13 (12) | +0.07 (9) | −0.07 (1) | 57.1% | 37.5% | 13 |
| gift_hint | 17426 | 0.12 | 0.41 | +0.06 (3577) | +0.06 (7177) | – | 33.3% | 32.7% | 3912 |
| seer | 13396 | 0.11 | 0.98 | +0.09 (1870) | +0.10 (3751) | −0.10 (1630) | 33.3% | 36.1% | 1538 |
| registrar | 3236 | 0.11 | 2.59 | +0.19 (60) | +0.15 (88) | −0.44 (13) | 40.5% | 39.0% | 139 |
| location | 15642 | 0.10 | 0.85 | +0.11 (3717) | +0.09 (2750) | −0.07 (1941) | 57.5% | 36.3% | 5486 |
| evening | 45002 | 0.10 | 1.05 | +0.10 (13570) | +0.09 (14549) | −0.08 (3577) | 48.3% | 35.2% | 10804 |
| executor | 3517 | 0.09 | 3.64 | – | – | −0.24 (2) | – | – | 60 |
| sexton | 90 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| psychologist | 2085 | 0.08 | 0.09 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 26022 | 0.53 | 4.67 | +0.49 (3992) | +0.38 (5739) | −0.49 (2750) | 41.0% | 32.7% | 4397 |
| lamplighter | 45 | 0.52 | 2.65 | – | – | −0.30 (15) | – | – | 0 |
| veteran | 1777 | 0.39 | 2.69 | +0.71 (116) | +0.66 (74) | −0.22 (204) | 61.1% | 45.8% | 740 |
| gravedigger | 19683 | 0.37 | 4.85 | +0.22 (1526) | +0.19 (2208) | −0.24 (1481) | 40.9% | 40.5% | 9214 |
| chronicler | 12981 | 0.33 | 4.70 | +0.36 (974) | +0.28 (1278) | −0.24 (1019) | 43.3% | 39.8% | 6395 |
| rumormonger | 75903 | 0.31 | 5.41 | +0.17 (12332) | +0.16 (19148) | −0.45 (3447) | 39.2% | 36.7% | 24738 |
| archivist | 76407 | 0.31 | 5.31 | +0.67 (3951) | +0.59 (5171) | −0.21 (13184) | 43.3% | 35.9% | 24299 |
| martyr | 3332 | 0.30 | 4.61 | – | – | −0.20 (528) | – | – | 1414 |
| augur | 3343 | 0.28 | 5.65 | +0.27 (277) | +0.21 (382) | −0.21 (217) | 42.0% | 37.3% | 1611 |
| surveyor | 68721 | 0.27 | 5.93 | +0.28 (7269) | +0.24 (11275) | −0.25 (7658) | 39.2% | 37.0% | 22651 |
| monitor | 12821 | 0.27 | 4.63 | +0.17 (1381) | +0.16 (3183) | −0.21 (1256) | 30.3% | 32.4% | 3145 |
| confessor | 25085 | 0.26 | 4.34 | +0.19 (3604) | +0.17 (7711) | −0.45 (2010) | 31.9% | 32.4% | 6337 |
| magistrate | 13847 | 0.24 | 4.40 | +0.27 (1292) | +0.17 (2620) | −0.28 (1504) | 33.0% | 33.3% | 4517 |
| secret_claim | 29188 | 0.24 | 5.88 | – | – | −0.14 (4669) | – | – | 11654 |
| warden | 20 | 0.23 | 1.53 | +0.10 (6) | +0.10 (9) | – | 40.0% | 37.8% | 1 |
| sighting | 5079 | 0.18 | 3.96 | +0.30 (299) | +0.20 (681) | −0.12 (911) | 30.5% | 33.6% | 331 |
| claim | 14676 | 0.18 | 5.71 | – | – | −0.17 (630) | – | – | 2020 |
| clerk | 47020 | 0.16 | 5.62 | +0.10 (7064) | +0.09 (12278) | −0.28 (2381) | 36.5% | 34.7% | 11923 |
| nightwatch | 1525 | 0.14 | 1.79 | +0.18 (172) | +0.14 (267) | −0.12 (252) | 39.2% | 34.1% | 23 |
| coverage | 27 | 0.14 | 0.34 | +0.09 (6) | +0.12 (10) | −0.22 (3) | 37.5% | 37.5% | 3 |
| refusal | 18 | 0.13 | 0.18 | – | – | – | – | – | 0 |
| trace | 36 | 0.12 | 0.27 | +0.13 (12) | +0.07 (9) | −0.07 (1) | 57.1% | 37.5% | 13 |
| gift_hint | 7958 | 0.11 | 0.41 | +0.07 (1403) | +0.06 (3020) | – | 31.7% | 31.5% | 2412 |
| seer | 8785 | 0.11 | 0.98 | +0.10 (1056) | +0.11 (2384) | −0.10 (1173) | 30.7% | 34.5% | 963 |
| registrar | 2094 | 0.11 | 2.59 | +0.19 (44) | +0.15 (68) | −0.44 (13) | 39.3% | 37.0% | 108 |
| location | 8471 | 0.11 | 0.85 | +0.11 (1614) | +0.09 (1365) | −0.07 (903) | 54.2% | 36.3% | 3707 |
| executor | 1806 | 0.10 | 3.63 | – | – | −0.12 (1) | – | – | 46 |
| evening | 23397 | 0.10 | 1.05 | +0.10 (4941) | +0.09 (7419) | −0.08 (1990) | 40.0% | 35.0% | 7699 |
| sexton | 53 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| psychologist | 1281 | 0.08 | 0.09 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| archivist | 57.9% / 39.3% (6708) | 3.5% / 38.2% (314) | 2.6% / 25.0% (2100) | – | 32.8% of 26815 | 33.2% of 10831 | 2149 (−0.13) / 360 (+0.39) | 574 (−0.10) / 651 (+0.67) |
| rumormonger | 44.2% / 40.3% (23564) | – | 24.2% / 26.0% (7916) | – | 25.0% of 7375 | 31.1% of 5159 | 3832 (−0.81) / 1008 (+0.45) | 1392 (−0.33) / 919 (+1.81) |
| surveyor | 45.8% / 39.8% (13487) | 32.8% / 40.8% (1107) | 18.6% / 26.5% (3950) | – | 32.6% of 16831 | 33.5% of 4830 | 3437 (−0.07) / 71 (+0.34) | 1054 (−0.07) / 121 (+0.96) |
| clerk | 44.0% / 38.2% (13158) | 37.1% / 34.1% (587) | 18.8% / 26.4% (5597) | – | 21.0% of 5419 | 47.9% of 2429 | 4963 (−0.08) / 471 (+0.36) | 1645 (−0.08) / 347 (+0.67) |
| secret_claim | – | – | – | – | 45.0% of 3512 | 29.1% of 10628 | 0 / 952 (+0.76) | 0 / 2442 (+1.11) |
| dowser | 48.8% / 36.1% (6213) | 32.0% / 38.7% (181) | 27.0% / 26.0% (3337) | – | 24.7% of 7852 | 24.7% of 2567 | 610 (−0.12) / 85 (+0.59) | 271 (−0.07) / 69 (+0.30) |
| confessor | 43.7% / 37.2% (5557) | 37.6% / 37.1% (149) | 20.0% / 27.6% (5609) | – | 29.4% of 3816 | 66.0% of 1200 | 806 (−0.18) / 449 (+0.31) | 775 (−0.17) / 73 (+0.39) |
| evening | 38.7% / 34.9% (11464) | 37.6% / 32.8% (356) | 100.0% / 33.3% (3) | 69.3% / 39.2% (537) | 61.2% of 2816 | – | 0 / 7 (+0.06) | 10 (−0.13) / 71 (+0.10) |
| gravedigger | 50.0% / 49.3% (2148) | 47.9% / 47.9% (163) | 26.3% / 26.4% (1423) | – | 30.5% of 3089 | 26.4% of 1983 | 694 (−0.11) / 109 (+2.04) | 574 (−0.09) / 160 (+1.18) |
| claim | – | – | – | – | 51.5% of 701 | 30.7% of 843 | 421 (−0.08) / 5581 (+0.16) | 1600 (−0.08) / 3482 (+0.26) |
| magistrate | 47.1% / 41.0% (1778) | 32.5% / 39.7% (123) | 20.6% / 26.1% (2011) | – | 33.2% of 2833 | 33.8% of 1600 | 412 (−0.09) / 30 (+0.18) | 397 (−0.09) / 78 (+0.39) |
| chronicler | 51.3% / 44.6% (1535) | – | 25.9% / 29.4% (717) | – | 36.2% of 1648 | 30.4% of 1390 | 598 (−0.50) / 99 (+0.24) | 277 (−0.39) / 322 (+1.12) |
| monitor | 37.6% / 37.9% (2336) | 34.8% / 37.6% (66) | 22.2% / 26.3% (2162) | – | 37.0% of 2168 | 30.8% of 1340 | 544 (−1.09) / 247 (+0.29) | 370 (−0.71) / 312 (+0.54) |
| seer | 35.4% / 36.0% (2767) | 39.7% / 40.0% (136) | 4.1% / 25.7% (537) | – | 33.5% of 2908 | 25.1% of 633 | 457 (−0.19) / 84 (+0.23) | 28 (−0.19) / 131 (+0.13) |
| location | 48.5% / 36.5% (2143) | 57.8% / 34.2% (83) | – | 70.0% / 36.0% (753) | 51.0% of 1244 | – | 0 / 1 (+0.08) | 0 / 51 (+0.07) |
| gift_hint | 42.3% / 42.1% (1475) | 45.5% / 50.0% (11) | 26.4% / 26.1% (2937) | – | – | – | 446 (−0.41) / 0 | 673 (−0.41) / 0 |
| sighting | 33.6% / 35.5% (804) | 23.1% / 33.7% (13) | 13.1% / 24.1% (153) | 60.0% / 32.1% (10) | 32.1% of 2234 | 25.6% of 665 | 33 (−0.84) / 492 (+0.26) | 17 (−0.81) / 248 (+0.41) |
| augur | 47.9% / 41.2% (340) | 36.8% / 40.8% (19) | 35.7% / 32.8% (300) | – | 35.4% of 412 | 24.5% of 253 | 112 (−0.43) / 67 (+0.42) | 145 (−0.70) / 58 (+0.40) |
| martyr | – | – | – | – | 32.5% of 1149 | 38.9% of 208 | 58 (−0.08) / 255 (+0.91) | 4 (−0.08) / 53 (+0.51) |
| registrar | 49.2% / 43.8% (65) | 80.0% / 56.7% (5) | 19.0% / 24.2% (42) | – | 19.0% of 21 | 26.5% of 34 | 983 (−0.08) / 2 (+0.51) | 788 (−0.08) / 4 (+1.34) |
| executor | – | – | – | – | 33.3% of 3 | – | 1160 (−0.08) / 0 | 578 (−0.08) / 0 |
| veteran | 61.1% / 45.8% (190) | – | – | – | 29.0% of 704 | – | 135 (−0.65) / 8 (+0.26) | – |
| nightwatch | 40.5% / 35.6% (373) | 100.0% / 33.3% (2) | 29.7% / 25.0% (64) | – | 30.3% of 747 | 14.0% of 143 | 69 (−0.23) / 46 (+0.29) | 19 (−0.12) / 21 (+0.06) |
| psychologist | – | – | – | – | – | – | 538 (−0.08) / 0 | 715 (−0.08) / 0 |
| sexton | – | – | – | – | – | – | 48 (−0.08) / 0 | 5 (−0.08) / 0 |
| lamplighter | – | – | – | – | 37.5% of 40 | – | 0 / 5 (+2.32) | – |
| trace | – | – | – | 57.1% / 37.5% (21) | – | – | – | – |
| context | 100.0% / 28.6% (1) | – | – | 100.0% / 76.7% (4) | – | 100.0% of 1 | 0 / 0 | 0 / 0 |
| coverage | – | – | – | 37.5% / 37.5% (16) | – | – | – | – |
| warden | 40.0% / 37.8% (15) | – | – | – | 0.0% of 1 | – | 3 (−0.52) / 0 | – |
| refusal | – | – | – | – | – | – | 0 / 8 (+0.12) | 0 / 10 (+0.13) |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibix6+lamplighterx3+nightwatchx3+refusalx2+sightingx4+trace | 18 | 2.62 | 5.01 | – | – | – | – | – | 2 |
| core:alibix4+archivist+augurx2+chronicler+clerk+confessorx3+locationx2+registrarx4+rumormonger+sightingx9 | 18 | 2.60 | 6.45 | – | – | – | – | – | 6 |
| item:alibix5+lamplighterx2+nightwatchx3+sightingx7+trace | 18 | 2.49 | 4.15 | – | – | – | – | – | 0 |
| core:alibi+chronicler+dowserx3+gravedigger+monitorx2+sightingx4+surveyor+veteran | 18 | 2.38 | 4.10 | – | – | – | – | – | 2 |
| item:alibix3+lamplighterx2+nightwatchx4+sightingx6 | 17 | 2.36 | 8.00 | – | +0.42 (1) | −4.49 (1) | 0.0% | 0.0% | 2 |
| core:alibix2+augurx2+chronicler+dowserx3+lamplighterx3+locationx14+monitorx2+refusal+registrarx3+rumormonger+sightingx5+surveyor+trace | 18 | 2.32 | 4.29 | – | – | – | – | – | 2 |
| item:alibix4+lamplighterx2+nightwatchx3+sightingx7+trace | 18 | 2.30 | 4.57 | – | – | – | – | – | 1 |
| core:alibix4+archivist+augurx2+clerk+confessorx2+dowserx2+lamplighterx3+locationx5+nightwatchx2+sightingx7+trace | 18 | 2.24 | 6.49 | +1.57 (1) | – | – | 100.0% | 50.0% | 3 |
| item:alibix2+lamplighterx5+nightwatchx3+refusalx2+sightingx8+tracex2 | 17 | 2.23 | 5.49 | – | – | – | – | – | 3 |
| core:alibix2+archivist+augur+chronicler+clerk+dowserx3+executor+locationx2+nightwatchx2+psychologist+registrarx3+sightingx4 | 18 | 2.21 | 6.80 | – | – | – | – | – | 0 |
| core:alibi+archivist+clerk+confessorx2+dowser+nightwatchx3+rumormonger+seerx3+sightingx9+surveyor | 18 | 2.20 | 5.84 | – | +2.31 (1) | – | 0.0% | 0.0% | 0 |
| core:archivist+chronicler+claim+confessorx2+dowserx3+rumormonger+secret_claim | 18 | 2.13 | 4.26 | +1.94 (1) | – | – | 100.0% | 33.3% | 5 |
| item:alibix2+lamplighterx2+nightwatchx4+sightingx6 | 17 | 2.06 | 7.99 | – | +0.36 (1) | −3.70 (2) | 0.0% | 0.0% | 3 |
| core:alibix4+archivist+chronicler+monitorx2+nightwatchx2+registrarx4+rumormonger+sightingx6+surveyor | 18 | 2.06 | 5.78 | +0.43 (1) | – | −0.36 (1) | 100.0% | 100.0% | 0 |
| item:alibi+lamplighterx2+nightwatchx3+sightingx6 | 44 | 2.06 | 8.26 | – | +0.75 (2) | −1.34 (5) | 0.0% | 0.0% | 4 |
| core:archivist+confessor+dowserx3+martyr+rumormonger+surveyor | 17 | 2.05 | 4.31 | – | +1.27 (1) | – | 0.0% | 0.0% | 6 |
| core:alibix2+archivist+dowserx2+nightwatchx2+psychologist+rumormonger+sightingx8+surveyor | 18 | 2.03 | 5.01 | – | – | −2.02 (2) | – | – | 2 |
| item:alibix6+nightwatchx2+refusal+sightingx6 | 17 | 2.03 | 4.88 | – | – | – | – | – | 2 |
| item:alibix3+lamplighterx2+nightwatchx3+sightingx9+trace | 18 | 1.96 | 4.65 | +2.08 (1) | – | – | 100.0% | 25.0% | 2 |
| item:alibix4+lamplighterx4+nightwatchx5+sightingx7 | 18 | 1.95 | 4.79 | – | – | −1.92 (1) | – | – | 5 |
| core:chronicler+gravedigger+psychologist+surveyor | 17 | 1.95 | 4.61 | +2.07 (1) | +0.19 (1) | – | 50.0% | 12.5% | 6 |
| item:alibix2+nightwatchx2+sightingx8 | 34 | 1.94 | 4.49 | +3.20 (1) | – | −1.46 (4) | 100.0% | 50.0% | 4 |
| item:alibix6+nightwatchx2+refusalx2+sightingx7+trace | 18 | 1.92 | 4.52 | – | – | – | – | – | 2 |
| item:alibi+lamplighterx3+nightwatchx3+sightingx3+trace | 27 | 1.87 | 5.22 | – | – | −1.17 (3) | – | – | 3 |
| core:alibix3+clerk+confessorx3+dowserx2+magistrate+rumormonger+sightingx9+surveyor | 18 | 1.87 | 3.90 | – | – | – | – | – | 4 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:chronicler+confessor+rumormonger+trace | 42 | 0.72 | 3.54 | +1.09 (5) | – | – | 100.0% | 63.3% | 18 |
| player:archivist+claim+contextx5+trace | 21 | 0.67 | 2.61 | – | – | −0.09 (1) | – | – | 1 |
| npc:chronicler+confessor+dowser+nightwatch+rumormonger | 10 | 0.63 | 2.71 | – | – | – | – | – | 3 |
| npc:archivist+confessor+nightwatchx2+sighting | 37 | 0.62 | 3.10 | +0.08 (1) | – | −0.28 (7) | 100.0% | 66.7% | 7 |
| player:alibi+claim+contextx2+coverage+locationx4+refusal | 20 | 0.58 | 0.68 | – | – | – | – | – | 0 |
| npc:confessor+dowser+executor+gravedigger+nightwatchx3+refusal+rumormonger+trace | 22 | 0.57 | 4.21 | – | +0.29 (3) | – | 0.0% | 0.0% | 0 |
| npc:dowserx4+gravedigger+registrar | 12 | 0.53 | 2.39 | – | – | −0.54 (3) | – | – | 4 |
| player:archivist+claim | 38 | 0.52 | 2.34 | – | – | −0.07 (1) | – | – | 1 |
| npc:clerk+monitorx2+nightwatch | 21 | 0.51 | 2.33 | +0.13 (2) | +0.15 (1) | – | 66.7% | 44.4% | 5 |
| player:claim+clerk+dowser | 42 | 0.49 | 2.34 | – | – | −0.06 (1) | – | – | 0 |
| npc:clerk+confessorx2+gravedigger+nightwatchx3+trace | 60 | 0.49 | 1.68 | +1.22 (6) | – | – | 100.0% | 44.4% | 19 |
| npc:archivist+confessor+nightwatch+sighting | 28 | 0.49 | 3.67 | +0.11 (4) | +0.07 (3) | −0.10 (2) | 57.1% | 39.0% | 2 |
| player:claim+context+locationx2+nightwatch+sighting | 13 | 0.47 | 1.02 | – | – | – | – | – | 0 |
| npc:clerk+dowser+lamplighterx3+rumormonger+surveyor | 25 | 0.47 | 1.36 | +0.31 (2) | – | – | 100.0% | 50.0% | 5 |
| npc:confessor+dowser+rumormonger | 28 | 0.46 | 2.56 | +0.99 (1) | – | −0.19 (1) | 100.0% | 66.7% | 16 |
| npc:clerk+confessorx2+dowserx3+registrarx4+rumormonger | 11 | 0.45 | 1.38 | – | +0.50 (1) | −1.38 (1) | 0.0% | 50.0% | 2 |
| npc:augurx2+clerk+confessor+dowserx2+nightwatchx3 | 16 | 0.44 | 1.48 | – | +0.13 (1) | – | 0.0% | 0.0% | 6 |
| npc:archivist+confessorx3+magistrate+monitor+trace | 20 | 0.43 | 2.90 | +0.96 (1) | +0.09 (1) | – | 50.0% | 75.0% | 9 |
| npc:claim+surveyorx2 | 27 | 0.43 | 1.98 | – | – | −0.31 (1) | – | – | 8 |
| player:archivist+claim+contextx3+sighting+trace | 46 | 0.42 | 1.78 | – | +0.12 (4) | −0.08 (3) | 0.0% | 27.5% | 3 |
| player:alibi+archivist+claim+contextx3+trace | 10 | 0.42 | 0.67 | – | – | – | – | – | 0 |
| npc:confessorx4+gravedigger+registrar+surveyor | 16 | 0.42 | 0.65 | – | – | −0.15 (2) | – | – | 6 |
| player:claim+seer+sighting | 37 | 0.41 | 2.19 | – | +0.07 (6) | −0.05 (1) | 0.0% | 30.4% | 0 |
| npc:archivist+nightwatchx2+rumormonger+surveyor | 40 | 0.39 | 1.96 | +0.80 (10) | +0.06 (1) | −0.10 (4) | 90.9% | 64.5% | 5 |
| player:archivist+contextx4+evening+location+trace | 11 | 0.38 | 0.96 | +0.68 (3) | +0.19 (1) | – | 75.0% | 75.0% | 6 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: 10 NPCs, bot insight 1.0: 39 (first 100546, 100547, 100548, 100549, 100550, 100551, 100552, 100553, 100554, 100555)
- Failed games (crash or timeout): 3 — seeds 100637 (timeout), 100660 (timeout), 100349 (timeout)
- Games with engine errors: 0
- Unprepared refreshes: 27 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 318.0 | 689.3 | 1778.0 |
| 10 NPCs, passive | 113.3 | 271.4 | 907.5 |

Slowest seeds: 100352 (10 NPCs bot, 1778 s), 100309 (10 NPCs bot, 1427 s), 100896 (10 NPCs bot, 1386 s), 100863 (10 NPCs bot, 1318 s), 100257 (10 NPCs bot, 1309 s), 100650 (10 NPCs bot, 1277 s), 100635 (10 NPCs bot, 1250 s), 100005 (10 NPCs bot, 1200 s), 100137 (10 NPCs bot, 1187 s), 100962 (10 NPCs bot, 1147 s), 100716 (10 NPCs bot, 1130 s), 100414 (10 NPCs bot, 1105 s), 100321 (10 NPCs bot, 1088 s), 100297 (10 NPCs bot, 1079 s), 100158 (10 NPCs bot, 1069 s), 100854 (10 NPCs bot, 1063 s), 100292 (10 NPCs bot, 1058 s), 100490 (10 NPCs bot, 1031 s), 100102 (10 NPCs bot, 1023 s), 100947 (10 NPCs bot, 1007 s)

