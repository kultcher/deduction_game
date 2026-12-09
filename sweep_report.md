# Balance sweep report

Records: 80 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `41e0535b65`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 40 | 55.0% (39.8%–69.3%) | 4.45 | 1.10 | 1.70 | 2.76 | 5.0% | 0.20 |
| 10 NPCs, passive | 40 | 22.5% (12.3%–37.5%) | 5.08 | 1.45 | 1.07 | 3.33 | 0.0% | 0.35 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 9.03 | 11.9% | 23.8% | 4.28 | 12.9% | 11.7% | 9.7% |
| 10 NPCs, passive | 11.75 | 9.6% | 36.2% | 5.53 | 25.8% | 26.2% | 22.1% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=40)

- The Demon's host was executed.: 22 (55.0%)
- Only two townsfolk remain and the Demon still walks among them.: 11 (27.5%)
- No good soul remains.: 7 (17.5%)
- Demon evidence on the board: 100.0% of games; good win rate 55.0% of 40
- Demon evidence reachable: 77.5% of games; good win rate 51.6% of 31
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

**10 NPCs, passive** (n=40)

- Only two townsfolk remain and the Demon still walks among them.: 16 (40.0%)
- No good soul remains.: 15 (37.5%)
- The Demon's host was executed.: 9 (22.5%)
- Demon evidence on the board: 67.5% of games; good win rate 25.9% of 27
- Demon evidence reachable: 100.0% of games; good win rate 22.5% of 40
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, bot insight 1.0

**Town gifts**

_Not enough games._

**Minions**

_Not enough games._

_One demon type in every game: no demon comparison._

**Secrets**

_Not enough games._

**Night-walkers dealt (including the Demon)**

_Not enough games._

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 24 | 3.4 | 8.3% | 29.2% | 100.0% |
| surveyor | 22 | 3.3 | 9.1% | 18.2% | 95.5% |
| registrar | 21 | 2.9 | 9.5% | 14.3% | 95.2% |
| archivist | 21 | 2.6 | 28.6% | 0.0% | 95.2% |
| clerk | 20 | 2.3 | 25.0% | 20.0% | 85.0% |

**Evil bluffs claimed**

| Bluff | Times claimed | Contested | Bluffer executed |
|---|---|---|---|
| archivist | 11 | 0.0% | 72.7% |
| confessor | 11 | 0.0% | 54.5% |
| dowser | 10 | 0.0% | 70.0% |
| seer | 10 | 0.0% | 40.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

### 10 NPCs, passive

**Town gifts**

_Not enough games._

**Minions**

_Not enough games._

_One demon type in every game: no demon comparison._

**Secrets**

_Not enough games._

**Night-walkers dealt (including the Demon)**

_Not enough games._

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 24 | 3.5 | 16.7% | 25.0% | 100.0% |
| surveyor | 22 | 4.3 | 9.1% | 13.6% | 100.0% |
| registrar | 21 | 3.0 | 28.6% | 9.5% | 81.0% |
| archivist | 21 | 2.5 | 47.6% | 14.3% | 90.5% |
| clerk | 20 | 3.2 | 10.0% | 35.0% | 90.0% |

**Evil bluffs claimed**

| Bluff | Times claimed | Contested | Bluffer executed |
|---|---|---|---|
| confessor | 11 | 0.0% | 45.5% |
| archivist | 11 | 0.0% | 36.4% |
| dowser | 10 | 0.0% | 10.0% |
| seer | 10 | 0.0% | 40.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|
| 10 | 10 NPCs, bot insight 1.0 | 40 | 15 (37.5%) | 2 (5.0%) | 7 | 16 |

## Marked watch

- Games with Marked dealt: 14; with an evil Marked claim: 6.
- (a) The real holder was never hanged: 5 of 6 games with an evil Marked claim; 11 of 14 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 1 | +0.127 | 0 | 1 | 1 |
| Minion | 0 | — | 0 | 0 | 0 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (80 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 1903 | 0.44 | 2.84 | +0.35 (404) | +0.29 (548) | −0.47 (144) | 42.4% | 35.1% | 262 |
| veteran | 169 | 0.38 | 1.20 | +0.65 (19) | – | −0.18 (7) | 100.0% | 44.3% | 90 |
| augur | 87 | 0.32 | 1.74 | +0.38 (12) | +0.43 (4) | −0.22 (3) | 75.0% | 51.1% | 44 |
| gravedigger | 955 | 0.32 | 2.96 | +0.21 (67) | +0.18 (96) | −0.19 (60) | 41.1% | 41.1% | 448 |
| chronicler | 1120 | 0.31 | 3.26 | +0.29 (90) | +0.21 (159) | −0.18 (80) | 36.1% | 29.9% | 464 |
| archivist | 9063 | 0.30 | 2.96 | +0.68 (370) | +0.58 (836) | −0.19 (1971) | 30.7% | 35.2% | 2131 |
| monitor | 714 | 0.30 | 3.85 | +0.31 (93) | +0.19 (161) | −0.21 (71) | 36.6% | 33.9% | 167 |
| rumormonger | 7765 | 0.29 | 3.77 | +0.17 (1826) | +0.16 (2254) | −0.51 (277) | 44.8% | 40.0% | 1810 |
| martyr | 944 | 0.29 | 2.93 | – | – | −0.20 (166) | – | – | 374 |
| surveyor | 6683 | 0.26 | 5.38 | +0.35 (670) | +0.31 (1055) | −0.19 (1075) | 38.8% | 38.4% | 1645 |
| confessor | 1999 | 0.24 | 2.68 | +0.18 (303) | +0.17 (694) | −0.50 (206) | 30.4% | 34.7% | 402 |
| claim | 1301 | 0.21 | 5.46 | – | – | −0.17 (92) | – | – | 194 |
| secret_claim | 3148 | 0.21 | 5.71 | – | – | −0.12 (576) | – | – | 1017 |
| magistrate | 968 | 0.19 | 2.64 | +0.18 (87) | +0.22 (107) | −0.19 (134) | 44.8% | 45.8% | 348 |
| sighting | 219 | 0.19 | 2.60 | +0.12 (9) | +0.20 (42) | −0.12 (48) | 17.6% | 35.4% | 10 |
| clerk | 5594 | 0.14 | 5.46 | +0.09 (903) | +0.08 (1763) | −0.25 (410) | 33.9% | 34.4% | 1073 |
| nightwatch | 130 | 0.13 | 0.67 | +0.18 (36) | +0.16 (16) | −0.07 (9) | 69.2% | 36.1% | 0 |
| gift_hint | 831 | 0.12 | 0.41 | +0.06 (160) | +0.06 (303) | – | 34.6% | 34.5% | 225 |
| seer | 391 | 0.11 | 0.90 | +0.09 (37) | +0.11 (104) | −0.09 (69) | 26.2% | 31.8% | 10 |
| registrar | 79 | 0.10 | 1.23 | – | – | – | – | – | 1 |
| trace | 1 | 0.08 | 0.08 | +0.08 (1) | – | – | 100.0% | 42.9% | 0 |
| sexton | 2 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| psychologist | 115 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| executor | 75 | 0.08 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 970 | 0.42 | 2.83 | +0.35 (179) | +0.28 (273) | −0.39 (84) | 39.6% | 33.4% | 152 |
| augur | 51 | 0.41 | 1.74 | +0.59 (6) | +1.25 (1) | −0.17 (2) | 85.7% | 61.8% | 28 |
| veteran | 95 | 0.35 | 1.20 | +0.59 (10) | – | −0.18 (7) | 100.0% | 59.8% | 56 |
| gravedigger | 626 | 0.33 | 2.96 | +0.21 (55) | +0.18 (88) | −0.20 (23) | 38.5% | 38.5% | 314 |
| chronicler | 640 | 0.32 | 3.26 | +0.36 (43) | +0.23 (81) | −0.21 (43) | 34.7% | 27.8% | 286 |
| monitor | 587 | 0.32 | 3.85 | +0.36 (78) | +0.21 (134) | −0.23 (62) | 36.8% | 34.3% | 129 |
| rumormonger | 2869 | 0.31 | 3.77 | +0.17 (598) | +0.17 (683) | −0.49 (101) | 46.7% | 41.7% | 919 |
| martyr | 449 | 0.30 | 2.93 | – | – | −0.21 (75) | – | – | 203 |
| archivist | 3438 | 0.30 | 2.68 | +0.77 (120) | +0.57 (271) | −0.19 (659) | 30.7% | 34.1% | 1089 |
| surveyor | 2534 | 0.29 | 4.13 | +0.37 (254) | +0.33 (387) | −0.22 (341) | 39.6% | 38.9% | 831 |
| confessor | 1617 | 0.25 | 2.68 | +0.17 (239) | +0.17 (606) | −0.58 (158) | 28.3% | 33.7% | 322 |
| secret_claim | 1278 | 0.21 | 5.52 | – | – | −0.12 (175) | – | – | 570 |
| magistrate | 626 | 0.21 | 2.64 | +0.19 (59) | +0.22 (77) | −0.22 (74) | 43.4% | 41.7% | 247 |
| claim | 551 | 0.20 | 5.46 | – | – | −0.13 (40) | – | – | 115 |
| sighting | 209 | 0.19 | 2.60 | +0.12 (8) | +0.20 (42) | −0.12 (45) | 16.0% | 35.4% | 8 |
| clerk | 1751 | 0.15 | 5.46 | +0.09 (256) | +0.09 (432) | −0.27 (111) | 37.2% | 35.9% | 472 |
| nightwatch | 130 | 0.13 | 0.67 | +0.18 (36) | +0.16 (16) | −0.07 (9) | 69.2% | 36.1% | 0 |
| gift_hint | 333 | 0.12 | 0.41 | +0.06 (56) | +0.06 (100) | – | 35.9% | 35.9% | 128 |
| seer | 373 | 0.11 | 0.90 | +0.09 (37) | +0.11 (100) | −0.10 (65) | 27.0% | 32.0% | 10 |
| registrar | 45 | 0.11 | 1.23 | – | – | – | – | – | 1 |
| trace | 1 | 0.08 | 0.08 | +0.08 (1) | – | – | 100.0% | 42.9% | 0 |
| sexton | 1 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| psychologist | 61 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| executor | 42 | 0.08 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| archivist | 53.1% / 41.5% (226) | 0.0% / 35.1% (7) | 0.0% / 23.4% (158) | – | 37.8% of 1103 | 33.3% of 618 | 87 (−0.22) / 11 (+0.33) | 48 (−0.07) / 12 (+0.32) |
| rumormonger | 47.4% / 41.9% (1158) | – | 39.8% / 40.2% (123) | – | 21.1% of 331 | 45.6% of 68 | 191 (−0.82) / 42 (+0.29) | 24 (−0.38) / 13 (+1.80) |
| surveyor | 49.0% / 41.4% (496) | – | 7.6% / 30.5% (145) | – | 36.4% of 682 | 50.5% of 184 | 146 (−0.07) / 3 (+0.15) | 45 (−0.07) / 2 (+3.42) |
| clerk | 49.1% / 37.5% (381) | 34.7% / 46.6% (124) | 14.2% / 25.4% (183) | – | 6.7% of 149 | 50.5% of 95 | 136 (−0.08) / 13 (+0.25) | 80 (−0.08) / 15 (+0.85) |
| confessor | 42.4% / 40.0% (288) | – | 21.0% / 30.5% (557) | – | 40.8% of 157 | 72.9% of 129 | 47 (−0.21) / 16 (+0.37) | 96 (−0.15) / 5 (+0.43) |
| secret_claim | – | – | – | – | 34.6% of 130 | 31.0% of 420 | 0 / 54 (+0.65) | 0 / 104 (+0.94) |
| dowser | 48.8% / 38.8% (289) | – | 23.3% / 23.8% (163) | – | 24.6% of 240 | 25.8% of 97 | 21 (−0.07) / 0 | 8 (−0.07) / 0 |
| chronicler | 41.3% / 33.6% (75) | – | 24.5% / 18.8% (49) | – | 35.2% of 91 | 14.5% of 76 | 28 (−0.71) / 4 (+0.96) | 19 (−0.40) / 12 (+0.70) |
| gravedigger | 46.4% / 46.4% (97) | – | 21.7% / 21.7% (46) | – | 19.0% of 63 | 25.6% of 43 | 34 (−0.14) / 0 | 27 (−0.16) / 2 (+0.15) |
| magistrate | 55.6% / 51.6% (54) | 57.1% / 59.9% (21) | 27.9% / 26.8% (61) | – | 37.7% of 77 | 36.8% of 95 | 18 (−0.08) / 5 (+0.31) | 24 (−0.25) / 7 (+0.55) |
| monitor | 37.4% / 36.5% (139) | – | 35.6% / 30.0% (73) | – | 43.0% of 135 | 9.5% of 42 | 28 (−1.22) / 17 (+0.26) | 9 (−0.73) / 15 (+0.70) |
| claim | – | – | – | – | 61.8% of 55 | 40.0% of 15 | 11 (−0.08) / 272 (+0.19) | 9 (−0.08) / 74 (+0.34) |
| martyr | – | – | – | – | 32.1% of 156 | 36.4% of 11 | 0 / 34 (+0.77) | 0 / 4 (+0.62) |
| seer | 33.3% / 33.7% (111) | – | 0.0% / 24.7% (26) | – | 31.8% of 170 | 34.4% of 32 | 11 (−0.20) / 8 (+0.62) | 0 / 5 (+0.09) |
| gift_hint | 45.3% / 45.3% (75) | – | 27.2% / 27.2% (81) | – | – | – | 28 (−0.41) / 0 | 21 (−0.41) / 0 |
| sighting | 17.8% / 36.5% (45) | – | 0.0% / 25.7% (5) | – | 41.2% of 80 | 30.0% of 20 | 3 (−0.54) / 21 (+0.29) | 0 / 8 (+0.66) |
| nightwatch | 69.2% / 36.1% (52) | – | – | – | 13.8% of 65 | 0.0% of 2 | 8 (−0.06) / 3 (+0.06) | 0 / 0 |
| veteran | 100.0% / 59.8% (10) | – | – | – | 30.4% of 23 | – | 6 (−0.65) / 0 | – |
| psychologist | – | – | – | – | – | – | 61 (−0.08) / 0 | – |
| augur | 75.0% / 58.2% (4) | – | 100.0% / 66.7% (3) | – | 22.2% of 9 | – | 4 (−1.19) / 1 (+0.59) | 2 (−1.02) / 0 |
| registrar | – | – | – | – | 0.0% of 1 | – | 24 (−0.08) / 0 | 18 (−0.08) / 0 |
| executor | – | – | – | – | – | – | 36 (−0.08) / 0 | 6 (−0.08) / 0 |
| trace | – | – | – | 100.0% / 42.9% (1) | – | – | – | – |
| sexton | – | – | – | – | – | – | 1 (−0.08) / 0 | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibi+coverage+lamplighterx2+nightwatch+refusalx4+sightingx7+tracex2 | 18 | 2.30 | 4.21 | – | – | – | – | – | 5 |
| item:alibix4+coverage+lamplighterx2+nightwatch+refusalx4+sightingx8+tracex2 | 18 | 2.10 | 4.98 | – | – | – | – | – | 5 |
| item:alibix3+nightwatchx3+sightingx9 | 23 | 1.77 | 6.10 | – | +0.33 (2) | – | 0.0% | 0.0% | 1 |
| item:alibix4+nightwatchx4+sightingx11 | 17 | 1.65 | 4.32 | – | +0.89 (1) | – | 0.0% | 0.0% | 2 |
| item:alibix3+nightwatchx3+refusal+sightingx7+trace | 16 | 1.63 | 5.00 | – | – | −1.36 (2) | – | – | 6 |
| item:alibix3+coverage+lamplighterx2+nightwatch+refusalx4+sightingx8+tracex2 | 26 | 1.53 | 3.68 | – | – | – | – | – | 7 |
| core:archivist+chronicler+dowserx3+gravedigger+rumormonger | 18 | 1.51 | 4.59 | – | +0.68 (1) | – | 0.0% | 0.0% | 6 |
| item:alibix2+lamplighterx5+nightwatchx2+sightingx11 | 18 | 1.47 | 4.78 | +0.58 (2) | – | – | 100.0% | 100.0% | 4 |
| item:alibix5+lamplighterx4+sightingx15+trace | 17 | 1.43 | 4.66 | – | – | – | – | – | 4 |
| core:chronicler+claim+clerk+confessorx2+dowserx2+executorx2+registrarx2+rumormonger+surveyor | 18 | 1.42 | 3.98 | +0.45 (2) | – | – | 100.0% | 100.0% | 2 |
| item:alibix3+lamplighterx2+nightwatchx3+sightingx4+trace | 18 | 1.35 | 3.38 | – | +0.15 (1) | −1.10 (3) | 0.0% | 33.3% | 2 |
| item:alibix4+nightwatchx2+sightingx9+trace | 27 | 1.31 | 3.60 | – | – | – | – | – | 0 |
| item:alibix2+lamplighterx5+sightingx11 | 18 | 1.31 | 3.90 | – | – | – | – | – | 8 |
| item:alibix3+lamplighterx2+nightwatchx2+sightingx4 | 18 | 1.29 | 3.57 | – | – | – | – | – | 4 |
| item:alibix5+nightwatchx3+sightingx6 | 26 | 1.25 | 2.70 | – | – | – | – | – | 3 |
| item:alibix3+lamplighterx5+sightingx8 | 18 | 1.22 | 3.22 | – | – | – | – | – | 9 |
| item:alibix3+lamplighterx2+nightwatchx3+sighting | 18 | 1.21 | 4.54 | – | +1.33 (2) | −1.18 (3) | 0.0% | 41.7% | 3 |
| item:alibix2+sightingx8 | 18 | 1.20 | 2.85 | – | +1.77 (1) | −1.08 (1) | 0.0% | 0.0% | 3 |
| item:alibix2+lamplighterx2+nightwatchx3+sighting | 25 | 1.19 | 4.80 | +0.24 (1) | +0.54 (2) | −0.98 (4) | 33.3% | 46.7% | 5 |
| item:alibi+lamplighterx2+nightwatchx2+sightingx4 | 27 | 1.19 | 5.05 | – | – | −0.97 (6) | – | – | 3 |
| item:alibix2+lamplighterx2+nightwatchx2+sightingx3 | 27 | 1.18 | 4.20 | – | – | −0.43 (3) | – | – | 3 |
| item:alibi+lamplighterx3+nightwatchx3+sightingx9+trace | 18 | 1.17 | 3.83 | – | +0.09 (2) | −1.03 (2) | 0.0% | 25.0% | 0 |
| item:alibix2+lamplighter+sightingx7 | 18 | 1.14 | 3.67 | – | – | – | – | – | 3 |
| item:alibix4+nightwatchx2+refusalx2+sightingx5 | 16 | 1.12 | 1.81 | – | – | −1.38 (2) | – | – | 0 |
| item:alibix2+lamplighterx3+nightwatchx2+sightingx8 | 17 | 1.12 | 4.24 | +1.37 (2) | – | – | 100.0% | 33.3% | 0 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:archivist+claim+surveyor | 20 | 0.58 | 3.60 | +0.10 (4) | +0.09 (8) | – | 33.3% | 33.9% | 2 |
| npc:archivist+dowser+magistratex2+registrar+rumormonger | 12 | 0.51 | 3.34 | +0.10 (1) | – | −0.07 (1) | 100.0% | 33.3% | 0 |
| npc:confessorx2+dowserx2 | 11 | 0.47 | 1.51 | +0.48 (1) | +0.07 (1) | – | 50.0% | 25.0% | 5 |
| npc:dowserx2+executorx2+rumormonger | 14 | 0.38 | 1.23 | +0.57 (4) | – | – | 100.0% | 100.0% | 5 |
| npc:chronicler+confessor+seer | 16 | 0.35 | 1.66 | +0.18 (1) | – | −0.18 (1) | 100.0% | 100.0% | 8 |
| npc:archivist+chronicler+dowser+executorx2+surveyor | 24 | 0.34 | 0.99 | – | +0.30 (2) | – | 0.0% | 0.0% | 6 |
| player:clerk+contextx2+dowser+location | 17 | 0.31 | 1.11 | +0.18 (2) | – | – | 100.0% | 20.0% | 2 |
| npc:dowser+nightwatch+registrar | 24 | 0.30 | 1.17 | +0.60 (4) | – | −0.28 (2) | 100.0% | 66.7% | 10 |
| npc:monitorx2+nightwatch+rumormonger+surveyor | 31 | 0.28 | 1.26 | +0.14 (2) | +0.06 (1) | −0.06 (1) | 66.7% | 30.6% | 8 |
| npc:dowser+registrar+rumormonger | 19 | 0.27 | 0.74 | – | – | – | – | – | 6 |
| npc:confessor+rumormonger | 14 | 0.27 | 1.36 | +1.12 (2) | – | −0.12 (1) | 100.0% | 33.3% | 2 |
| player:archivist+coverage | 10 | 0.25 | 0.46 | – | +0.05 (1) | – | 0.0% | 28.6% | 9 |
| npc:archivist+augur+dowserx2+magistrate | 42 | 0.25 | 2.20 | – | +0.16 (4) | – | 0.0% | 0.0% | 10 |
| npc:archivist+clerk+nightwatch | 13 | 0.23 | 0.76 | – | – | – | – | – | 0 |
| npc:chronicler+dowserx4+monitor | 10 | 0.21 | 0.71 | +0.68 (2) | – | −0.09 (3) | 100.0% | 87.5% | 2 |
| npc:nightwatchx2+seerx2 | 20 | 0.21 | 0.85 | +0.07 (2) | +0.25 (5) | – | 28.6% | 19.0% | 0 |
| npc:archivist+lamplighterx2+magistrate+monitor+registrarx3 | 21 | 0.21 | 0.84 | +0.15 (4) | +0.06 (2) | – | 66.7% | 55.6% | 5 |
| npc:nightwatchx2+registrar | 21 | 0.20 | 0.94 | – | – | −0.08 (3) | – | – | 8 |
| npc:martyr+surveyor | 14 | 0.19 | 0.72 | – | – | −0.08 (2) | – | – | 5 |
| npc:chronicler+rumormonger | 21 | 0.19 | 0.85 | – | – | −0.10 (6) | – | – | 10 |
| npc:clerk+dowser+sighting+surveyor | 24 | 0.19 | 0.84 | – | +0.25 (1) | −0.11 (2) | 0.0% | 33.3% | 6 |
| npc:dowserx3+gravedigger | 34 | 0.18 | 1.19 | +0.12 (2) | +0.09 (7) | – | 22.2% | 16.7% | 14 |
| npc:claim+magistratex2+registrar+rumormonger | 14 | 0.18 | 1.06 | – | – | −0.08 (1) | – | – | 4 |
| npc:chronicler+surveyor+trace | 20 | 0.18 | 0.87 | +0.12 (2) | +0.10 (3) | – | 40.0% | 33.3% | 9 |
| npc:clerk+rumormonger | 18 | 0.18 | 0.45 | +0.22 (4) | +0.10 (1) | −0.15 (2) | 80.0% | 62.7% | 4 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 371.5 | 629.7 | 1076.1 |
| 10 NPCs, passive | 106.8 | 273.7 | 438.9 |

Slowest seeds: 100021 (10 NPCs bot, 1076 s), 100024 (10 NPCs bot, 971 s), 100013 (10 NPCs bot, 818 s), 100012 (10 NPCs bot, 694 s), 100000 (10 NPCs bot, 630 s), 100010 (10 NPCs bot, 605 s), 100005 (10 NPCs bot, 554 s), 100027 (10 NPCs bot, 536 s), 100004 (10 NPCs bot, 482 s), 100006 (10 NPCs bot, 472 s), 100038 (10 NPCs bot, 447 s), 100001 (10 NPCs passive, 439 s), 100035 (10 NPCs bot, 433 s), 100032 (10 NPCs bot, 426 s), 100029 (10 NPCs bot, 421 s), 100025 (10 NPCs passive, 401 s), 100022 (10 NPCs bot, 399 s), 100014 (10 NPCs bot, 399 s), 100036 (10 NPCs bot, 391 s), 100003 (10 NPCs bot, 385 s)

