# Balance sweep report

Records: 80 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `9fdb20eefe`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 40 | 52.5% (37.5%–67.1%) | 4.60 | 1.18 | 1.70 | 2.76 | 5.0% | 0.17 |
| 10 NPCs, passive | 40 | 20.0% (10.5%–34.8%) | 4.90 | 1.60 | 1.02 | 2.89 | 0.0% | 0.25 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 8.95 | 13.1% | 24.6% | 4.05 | 14.8% | 13.4% | 12.1% |
| 10 NPCs, passive | 10.22 | 9.3% | 39.6% | 5.08 | 27.1% | 27.9% | 25.7% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=40)

- The Demon's host was executed.: 21 (52.5%)
- Only two townsfolk remain and the Demon still walks among them.: 11 (27.5%)
- No good soul remains.: 8 (20.0%)
- Demon evidence on the board: 100.0% of games; good win rate 52.5% of 40
- Demon evidence reachable: 80.0% of games; good win rate 53.1% of 32
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

**10 NPCs, passive** (n=40)

- No good soul remains.: 16 (40.0%)
- Only two townsfolk remain and the Demon still walks among them.: 16 (40.0%)
- The Demon's host was executed.: 8 (20.0%)
- Demon evidence on the board: 60.0% of games; good win rate 29.2% of 24
- Demon evidence reachable: 100.0% of games; good win rate 20.0% of 40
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
| rumormonger | 24 | 3.3 | 8.3% | 25.0% | 100.0% |
| surveyor | 22 | 3.1 | 18.2% | 27.3% | 95.5% |
| registrar | 21 | 2.6 | 28.6% | 19.0% | 95.2% |
| archivist | 21 | 2.5 | 23.8% | 9.5% | 100.0% |
| clerk | 20 | 2.3 | 25.0% | 30.0% | 85.0% |

**Evil bluffs claimed**

| Bluff | Times claimed | Contested | Bluffer executed |
|---|---|---|---|
| archivist | 11 | 0.0% | 54.5% |
| confessor | 11 | 0.0% | 54.5% |
| dowser | 10 | 0.0% | 60.0% |
| seer | 10 | 0.0% | 20.0% |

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
| rumormonger | 24 | 3.3 | 16.7% | 29.2% | 100.0% |
| surveyor | 22 | 4.5 | 0.0% | 40.9% | 100.0% |
| registrar | 21 | 2.8 | 28.6% | 9.5% | 85.7% |
| archivist | 21 | 2.8 | 42.9% | 14.3% | 85.7% |
| clerk | 20 | 3.0 | 25.0% | 35.0% | 85.0% |

**Evil bluffs claimed**

| Bluff | Times claimed | Contested | Bluffer executed |
|---|---|---|---|
| confessor | 11 | 0.0% | 27.3% |
| archivist | 11 | 0.0% | 27.3% |
| dowser | 10 | 0.0% | 50.0% |
| seer | 10 | 0.0% | 20.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|
| 10 | 10 NPCs, bot insight 1.0 | 40 | 16 (40.0%) | 3 (7.5%) | 5 | 16 |

## Marked watch

- Games with Marked dealt: 14; with an evil Marked claim: 6.
- (a) The real holder was never hanged: 5 of 6 games with an evil Marked claim; 10 of 14 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 1 | -0.065 | 0 | 1 | 1 |
| Minion | 0 | — | 0 | 0 | 0 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (80 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 1459 | 0.38 | 3.50 | +0.19 (327) | +0.17 (435) | −0.38 (92) | 42.9% | 34.7% | 185 |
| gift_hint | 247 | 0.36 | 0.41 | +0.05 (4) | +0.06 (9) | – | 30.8% | 26.9% | 21 |
| chronicler | 1156 | 0.32 | 3.86 | +0.28 (115) | +0.18 (139) | −0.21 (59) | 45.3% | 37.2% | 542 |
| martyr | 725 | 0.30 | 2.43 | – | – | −0.20 (140) | – | – | 299 |
| archivist | 8998 | 0.30 | 2.95 | +0.64 (374) | +0.59 (766) | −0.19 (1914) | 32.8% | 35.3% | 2217 |
| monitor | 413 | 0.29 | 2.44 | +0.22 (28) | +0.14 (70) | −0.24 (77) | 28.6% | 35.9% | 85 |
| rumormonger | 7142 | 0.26 | 3.85 | +0.10 (1593) | +0.10 (2002) | −0.49 (262) | 44.3% | 39.5% | 1752 |
| gravedigger | 974 | 0.25 | 2.81 | +0.10 (91) | +0.10 (121) | −0.20 (42) | 42.9% | 43.0% | 428 |
| veteran | 193 | 0.24 | 0.81 | +0.34 (29) | – | −0.16 (3) | 100.0% | 50.4% | 108 |
| surveyor | 6264 | 0.22 | 5.38 | +0.22 (682) | +0.17 (952) | −0.18 (972) | 41.7% | 38.1% | 1561 |
| confessor | 1630 | 0.22 | 2.62 | +0.10 (216) | +0.10 (557) | −0.59 (151) | 27.9% | 32.4% | 355 |
| augur | 96 | 0.21 | 1.38 | +0.17 (7) | +0.08 (8) | −0.20 (4) | 46.7% | 51.7% | 60 |
| secret_claim | 3679 | 0.20 | 5.25 | – | – | −0.12 (687) | – | – | 1165 |
| claim | 1089 | 0.19 | 5.48 | – | – | −0.21 (49) | – | – | 113 |
| magistrate | 837 | 0.19 | 2.41 | +0.13 (77) | +0.11 (102) | −0.27 (115) | 43.0% | 44.5% | 290 |
| sighting | 231 | 0.19 | 2.60 | +0.10 (8) | +0.18 (42) | −0.11 (53) | 16.0% | 35.6% | 11 |
| clerk | 2981 | 0.16 | 5.48 | +0.07 (222) | +0.07 (427) | −0.25 (373) | 34.2% | 37.4% | 575 |
| nightwatch | 88 | 0.15 | 0.67 | +0.25 (15) | +0.45 (4) | −0.07 (9) | 78.9% | 36.2% | 0 |
| seer | 416 | 0.12 | 0.90 | +0.17 (11) | +0.13 (106) | −0.09 (74) | 9.4% | 31.5% | 23 |
| registrar | 88 | 0.10 | 1.23 | – | – | – | – | – | 1 |
| sexton | 10 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| executor | 79 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| psychologist | 108 | 0.08 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 869 | 0.39 | 3.12 | +0.21 (158) | +0.19 (247) | −0.42 (75) | 39.0% | 32.8% | 116 |
| chronicler | 611 | 0.32 | 3.67 | +0.27 (52) | +0.18 (69) | −0.24 (29) | 43.0% | 36.9% | 298 |
| archivist | 3373 | 0.30 | 2.95 | +0.64 (114) | +0.59 (240) | −0.19 (643) | 32.2% | 35.4% | 1103 |
| gift_hint | 98 | 0.30 | 0.41 | +0.05 (3) | +0.06 (7) | – | 30.0% | 25.0% | 19 |
| martyr | 361 | 0.30 | 2.30 | – | – | −0.20 (67) | – | – | 168 |
| monitor | 336 | 0.28 | 2.44 | +0.24 (25) | +0.15 (60) | −0.24 (62) | 29.4% | 36.7% | 69 |
| rumormonger | 2762 | 0.27 | 3.73 | +0.10 (547) | +0.10 (649) | −0.47 (100) | 45.7% | 41.4% | 908 |
| gravedigger | 652 | 0.26 | 2.81 | +0.11 (62) | +0.10 (89) | −0.20 (19) | 41.1% | 41.2% | 309 |
| veteran | 88 | 0.24 | 0.81 | +0.34 (11) | – | −0.16 (3) | 100.0% | 68.9% | 58 |
| surveyor | 2430 | 0.23 | 4.54 | +0.24 (245) | +0.17 (328) | −0.18 (344) | 42.8% | 39.3% | 787 |
| confessor | 1348 | 0.22 | 2.62 | +0.10 (177) | +0.10 (495) | −0.64 (123) | 26.3% | 31.5% | 280 |
| augur | 62 | 0.22 | 1.38 | +0.20 (5) | +0.08 (5) | −0.17 (2) | 50.0% | 55.0% | 38 |
| secret_claim | 1450 | 0.21 | 5.25 | – | – | −0.13 (223) | – | – | 592 |
| magistrate | 586 | 0.19 | 2.41 | +0.13 (56) | +0.12 (65) | −0.22 (75) | 46.3% | 44.6% | 214 |
| sighting | 223 | 0.19 | 2.60 | +0.10 (8) | +0.18 (42) | −0.12 (50) | 16.0% | 35.6% | 10 |
| claim | 478 | 0.18 | 5.48 | – | – | −0.18 (22) | – | – | 79 |
| clerk | 1093 | 0.17 | 5.48 | +0.08 (73) | +0.07 (139) | −0.27 (102) | 34.4% | 37.3% | 286 |
| nightwatch | 88 | 0.15 | 0.67 | +0.25 (15) | +0.45 (4) | −0.07 (9) | 78.9% | 36.2% | 0 |
| seer | 362 | 0.12 | 0.90 | +0.17 (11) | +0.13 (78) | −0.09 (69) | 12.4% | 30.7% | 18 |
| registrar | 43 | 0.11 | 1.23 | – | – | – | – | – | 1 |
| sexton | 5 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| psychologist | 65 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| executor | 43 | 0.08 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| archivist | 52.1% / 42.0% (219) | 0.0% / 33.2% (6) | 0.0% / 24.4% (129) | – | 38.4% of 1009 | 34.4% of 666 | 102 (−0.22) / 7 (+0.41) | 43 (−0.10) / 14 (+0.34) |
| rumormonger | 46.6% / 41.7% (1071) | – | 38.4% / 38.5% (125) | – | 22.1% of 303 | 42.9% of 77 | 195 (−0.85) / 40 (+0.30) | 29 (−0.34) / 14 (+1.32) |
| surveyor | 52.1% / 42.4% (451) | – | 8.2% / 27.7% (122) | – | 36.7% of 703 | 48.9% of 176 | 139 (−0.07) / 6 (+0.14) | 44 (−0.07) / 2 (+3.28) |
| secret_claim | – | – | – | – | 42.7% of 157 | 29.5% of 529 | 0 / 47 (+0.65) | 0 / 125 (+0.96) |
| confessor | 39.4% / 38.1% (218) | – | 20.0% / 28.4% (454) | – | 35.0% of 143 | 71.6% of 102 | 45 (−0.19) / 13 (+0.48) | 89 (−0.18) / 4 (+0.59) |
| clerk | 48.1% / 36.6% (81) | 32.3% / 46.1% (65) | 19.7% / 29.7% (66) | – | 5.1% of 158 | 51.5% of 103 | 138 (−0.08) / 15 (+0.27) | 80 (−0.08) / 15 (+0.95) |
| dowser | 46.2% / 35.9% (273) | – | 24.2% / 26.5% (132) | – | 20.2% of 208 | 29.7% of 111 | 16 (−0.07) / 0 | 13 (−0.07) / 0 |
| gravedigger | 55.4% / 55.1% (83) | – | 23.5% / 24.3% (68) | – | 16.7% of 60 | 14.8% of 61 | 28 (−0.12) / 1 (+0.26) | 40 (−0.18) / 2 (+0.14) |
| chronicler | 61.4% / 51.7% (70) | – | 17.6% / 16.5% (51) | – | 41.9% of 62 | 4.3% of 69 | 25 (−0.61) / 3 (+1.15) | 20 (−0.39) / 13 (+0.64) |
| magistrate | 56.5% / 49.2% (62) | 53.3% / 61.2% (15) | 29.5% / 32.4% (44) | – | 32.3% of 130 | 42.9% of 63 | 20 (−0.09) / 7 (+0.25) | 15 (−0.28) / 6 (+0.61) |
| claim | – | – | – | – | 50.0% of 32 | 28.6% of 21 | 7 (−0.08) / 257 (+0.15) | 5 (−0.08) / 77 (+0.34) |
| seer | 18.0% / 34.4% (50) | – | 5.1% / 25.8% (39) | – | 31.4% of 172 | 31.2% of 48 | 12 (−0.21) / 8 (+0.62) | 5 (−0.18) / 10 (+0.10) |
| martyr | – | – | – | – | 33.6% of 128 | – | 0 / 25 (+0.89) | – |
| monitor | 32.8% / 38.6% (58) | – | 22.2% / 32.5% (27) | – | 44.5% of 128 | 27.8% of 18 | 13 (−0.95) / 11 (+1.30) | 3 (−0.34) / 9 (+0.21) |
| sighting | 17.8% / 36.8% (45) | – | 0.0% / 25.0% (5) | – | 42.3% of 78 | 28.6% of 28 | 1 (−1.48) / 22 (+0.28) | 0 / 9 (+0.69) |
| gift_hint | 20.0% / 20.0% (5) | – | 40.0% / 30.0% (5) | – | – | – | 42 (−0.41) / 0 | 27 (−0.41) / 0 |
| veteran | 100.0% / 68.9% (11) | – | – | – | 23.1% of 13 | – | 6 (−0.52) / 0 | – |
| nightwatch | 78.9% / 36.2% (19) | – | – | – | 15.0% of 60 | 0.0% of 2 | 4 (−0.06) / 3 (+0.06) | 0 / 0 |
| psychologist | – | – | – | – | – | – | 65 (−0.08) / 0 | – |
| augur | 50.0% / 56.2% (8) | – | 50.0% / 50.0% (2) | – | 40.0% of 5 | 0.0% of 1 | 3 (−0.41) / 3 (+0.42) | 2 (−0.40) / 0 |
| registrar | – | – | – | – | – | – | 29 (−0.08) / 0 | 7 (−0.08) / 0 |
| executor | – | – | – | – | – | – | 37 (−0.08) / 0 | 6 (−0.08) / 0 |
| sexton | – | – | – | – | – | – | 5 (−0.08) / 0 | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| core:alibix2+clerk+dowserx3+lamplighterx4+monitorx3+nightwatchx2+rumormonger+seerx3+sightingx9 | 16 | 1.99 | 4.88 | – | – | – | – | – | 0 |
| item:alibix2+nightwatchx3+sightingx5 | 16 | 1.81 | 4.31 | +2.24 (2) | – | −0.26 (1) | 100.0% | 36.7% | 0 |
| item:alibix3+lamplighterx3+nightwatchx4+sightingx11 | 18 | 1.65 | 2.40 | – | – | – | – | – | 1 |
| item:alibix3+lamplighterx3+nightwatchx4+sightingx8 | 18 | 1.65 | 4.65 | – | – | – | – | – | 0 |
| core:alibix3+archivist+confessorx3+lamplighterx3+nightwatchx4+rumormonger+seerx6+sightingx11 | 18 | 1.64 | 3.79 | – | – | – | – | – | 1 |
| item:alibix3+lamplighterx4+sightingx10+trace | 26 | 1.59 | 5.33 | – | – | – | – | – | 6 |
| item:alibix4+lamplighterx2+nightwatchx2+refusalx4+sightingx9 | 18 | 1.57 | 2.76 | – | – | – | – | – | 0 |
| item:alibix7+refusal+sightingx10+tracex2 | 18 | 1.52 | 5.55 | – | – | −2.28 (1) | – | – | 0 |
| core:clerk+dowserx2+gravediggerx2+lamplighterx2+magistrate+psychologistx3+seerx2+sightingx6+surveyor | 16 | 1.49 | 2.49 | – | – | – | – | – | 2 |
| core:alibi+confessorx2+lamplighterx3+nightwatchx3+rumormonger+seerx3+sightingx6 | 17 | 1.48 | 3.42 | – | – | −0.20 (1) | – | – | 2 |
| item:alibix9+refusal+sightingx14+trace | 18 | 1.46 | 3.23 | – | – | – | – | – | 2 |
| item:alibix5+nightwatchx2+sightingx4 | 36 | 1.46 | 3.44 | – | – | −0.76 (1) | – | – | 3 |
| item:alibix2+lamplighterx3+nightwatchx4+sightingx9 | 18 | 1.39 | 2.67 | – | – | – | – | – | 0 |
| item:alibix3+lamplighterx5+sightingx12+trace | 18 | 1.37 | 3.55 | – | – | – | – | – | 6 |
| item:alibix4+lamplighterx2+nightwatchx2+refusalx3+sightingx8 | 18 | 1.33 | 2.14 | – | – | – | – | – | 0 |
| item:alibix2+lamplighterx2+nightwatchx2+sightingx7 | 18 | 1.33 | 5.09 | – | +0.14 (1) | −1.24 (2) | 0.0% | 25.0% | 2 |
| core:chronicler+clerk+martyr+monitorx3+registrarx2+secret_claim+surveyor+veteran | 16 | 1.32 | 1.84 | – | – | −1.28 (2) | – | – | 2 |
| item:alibix4+lamplighterx2+nightwatchx2+refusal+sightingx6 | 25 | 1.32 | 3.17 | – | – | – | – | – | 0 |
| item:alibi+lamplighterx2+nightwatchx2+sightingx6+trace | 17 | 1.31 | 3.87 | – | +0.41 (1) | −1.25 (2) | 0.0% | 20.0% | 2 |
| item:alibix3+lamplighterx5+nightwatchx2+sightingx12 | 18 | 1.30 | 4.74 | – | – | – | – | – | 4 |
| item:alibix5+lamplighterx2+nightwatchx2+refusalx3+sightingx8 | 18 | 1.30 | 2.69 | – | – | – | – | – | 0 |
| item:alibix2+lamplighterx3+nightwatchx3+sightingx7+trace | 18 | 1.28 | 4.58 | – | – | −1.21 (2) | – | – | 1 |
| item:alibix2+nightwatchx2+sightingx3 | 25 | 1.26 | 2.73 | – | – | −0.77 (2) | – | – | 6 |
| item:alibix2+lamplighterx3+nightwatchx2+sightingx4 | 25 | 1.26 | 1.91 | – | – | – | – | – | 9 |
| item:alibi+lamplighterx3+nightwatchx3+sightingx9+trace | 26 | 1.26 | 3.83 | – | +0.09 (2) | −0.92 (3) | 0.0% | 29.2% | 1 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:archivist+claim+surveyor | 18 | 0.50 | 3.61 | +0.10 (5) | +0.09 (6) | – | 45.5% | 37.3% | 3 |
| npc:archivist+augur+magistrate | 12 | 0.36 | 1.29 | +0.46 (1) | +0.06 (2) | – | 33.3% | 27.8% | 3 |
| npc:dowserx3+registrarx2+rumormonger+seerx3 | 13 | 0.33 | 1.61 | +0.08 (1) | +0.07 (1) | – | 50.0% | 75.0% | 4 |
| npc:archivist+confessorx2 | 10 | 0.31 | 0.83 | +0.33 (3) | +0.41 (1) | – | 75.0% | 40.0% | 2 |
| npc:clerk+confessor+seerx2 | 29 | 0.31 | 1.28 | – | – | −0.12 (1) | – | – | 6 |
| npc:dowser+nightwatch+registrar | 24 | 0.30 | 1.14 | +0.59 (4) | – | −0.28 (2) | 100.0% | 66.7% | 10 |
| npc:clerk+dowser+psychologistx2+seerx4+surveyor | 14 | 0.29 | 0.89 | – | – | – | – | – | 6 |
| npc:confessor+dowserx3+magistratex4 | 15 | 0.28 | 1.66 | +0.07 (1) | – | – | 100.0% | 50.0% | 8 |
| npc:dowser+registrar+rumormonger | 19 | 0.27 | 0.74 | – | – | – | – | – | 6 |
| npc:confessor+nightwatch+refusal+seerx2+trace | 16 | 0.27 | 1.16 | – | – | −0.22 (2) | – | – | 6 |
| npc:archivist+lamplighterx2+magistrate+monitor+registrarx3 | 21 | 0.24 | 0.76 | +0.21 (6) | +0.09 (2) | – | 75.0% | 54.2% | 1 |
| npc:confessor+nightwatch+registrarx2 | 27 | 0.24 | 0.57 | +0.19 (2) | +0.19 (2) | −0.29 (4) | 50.0% | 50.0% | 5 |
| npc:archivist+augur+dowserx2+magistrate | 44 | 0.24 | 1.81 | – | +0.16 (4) | – | 0.0% | 0.0% | 11 |
| player:archivist+context+location+magistrate+refusal | 16 | 0.23 | 0.68 | – | +0.38 (1) | −0.12 (1) | 0.0% | 33.3% | 9 |
| npc:confessor+registrarx2+seer | 13 | 0.23 | 1.10 | – | +0.19 (2) | −0.19 (1) | 0.0% | 20.0% | 1 |
| npc:archivist+clerk+nightwatch | 13 | 0.23 | 0.76 | – | – | – | – | – | 0 |
| npc:chronicler+dowserx2+rumormonger | 38 | 0.22 | 1.52 | +0.36 (8) | +0.54 (1) | −0.19 (3) | 88.9% | 73.3% | 8 |
| npc:confessor+dowser+seerx3 | 24 | 0.20 | 0.94 | +0.07 (1) | +0.12 (4) | – | 20.0% | 50.0% | 5 |
| npc:archivist+dowserx3+gravedigger+seer | 30 | 0.20 | 0.72 | – | +0.30 (6) | – | 0.0% | 0.0% | 6 |
| player:contextx2+dowser+registrar+trace | 17 | 0.19 | 0.83 | +0.11 (2) | +0.09 (1) | – | 66.7% | 40.0% | 8 |
| npc:confessor+dowserx2 | 55 | 0.19 | 1.42 | +0.14 (8) | +0.13 (7) | −0.08 (2) | 53.3% | 20.9% | 8 |
| npc:dowserx3+gravedigger | 34 | 0.18 | 1.19 | +0.12 (2) | +0.09 (7) | – | 22.2% | 16.7% | 14 |
| npc:confessorx3+magistratex2+registrarx3+rumormonger+seer | 36 | 0.18 | 0.54 | – | +0.14 (2) | – | 0.0% | 0.0% | 15 |
| npc:archivist+gravedigger+seer | 20 | 0.18 | 0.64 | – | +0.44 (2) | – | 0.0% | 25.0% | 8 |
| npc:archivist+location+magistratex2+nightwatch+refusal+rumormonger | 10 | 0.18 | 0.68 | – | – | – | – | – | 4 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 359.4 | 661.8 | 991.9 |
| 10 NPCs, passive | 109.0 | 195.5 | 430.0 |

Slowest seeds: 100024 (10 NPCs bot, 992 s), 100011 (10 NPCs bot, 828 s), 100035 (10 NPCs bot, 702 s), 100032 (10 NPCs bot, 698 s), 100027 (10 NPCs bot, 662 s), 100013 (10 NPCs bot, 529 s), 100004 (10 NPCs bot, 496 s), 100031 (10 NPCs bot, 468 s), 100006 (10 NPCs bot, 456 s), 100021 (10 NPCs bot, 456 s), 100033 (10 NPCs bot, 451 s), 100000 (10 NPCs bot, 449 s), 100019 (10 NPCs bot, 443 s), 100003 (10 NPCs bot, 436 s), 100001 (10 NPCs passive, 430 s), 100037 (10 NPCs bot, 416 s), 100021 (10 NPCs passive, 411 s), 100030 (10 NPCs bot, 406 s), 100001 (10 NPCs bot, 387 s), 100018 (10 NPCs bot, 378 s)

