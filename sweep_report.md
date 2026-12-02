# Balance sweep report

Records: 100 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `f721508057`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 50 | 54.0% (40.4%–67.0%) | 4.32 | 1.02 | 1.72 | 2.49 | 8.0% | 0.28 |
| 10 NPCs, passive | 50 | 34.0% (22.4%–47.8%) | 4.68 | 1.42 | 1.24 | 2.90 | 4.0% | 0.42 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 9.56 | 9.8% | 25.3% | 4.10 | 18.5% | 17.9% | 17.3% |
| 10 NPCs, passive | 11.20 | 8.8% | 33.4% | 5.50 | 24.7% | 25.1% | 23.1% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=50)

- The Demon's host was executed.: 27 (54.0%)
- Only two townsfolk remain and the Demon still walks among them.: 15 (30.0%)
- No good soul remains.: 8 (16.0%)
- Demon evidence on the board: 100.0% of games; good win rate 54.0% of 50
- Demon evidence reachable: 84.0% of games; good win rate 52.4% of 42
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

**10 NPCs, passive** (n=50)

- Only two townsfolk remain and the Demon still walks among them.: 20 (40.0%)
- The Demon's host was executed.: 17 (34.0%)
- No good soul remains.: 13 (26.0%)
- Demon evidence on the board: 82.0% of games; good win rate 34.1% of 41
- Demon evidence reachable: 100.0% of games; good win rate 34.0% of 50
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
| rumormonger | 33 | 3.2 | 6.1% | 18.2% | 97.0% |
| surveyor | 26 | 3.1 | 11.5% | 11.5% | 96.2% |
| archivist | 26 | 3.1 | 34.6% | 11.5% | 73.1% |
| clerk | 26 | 3.7 | 7.7% | 23.1% | 92.3% |
| registrar | 24 | 2.8 | 33.3% | 12.5% | 91.7% |
| confessor | 21 | 2.5 | 28.6% | 14.3% | 85.7% |
| warden | 20 | 2.6 | 35.0% | 20.0% | 85.0% |

**Evil bluffs claimed**

| Bluff | Times claimed | Contested | Bluffer executed |
|---|---|---|---|
| archivist | 13 | 0.0% | 69.2% |
| surveyor | 12 | 0.0% | 58.3% |
| dowser | 12 | 0.0% | 58.3% |
| confessor | 12 | 0.0% | 75.0% |
| rumormonger | 11 | 9.1% | 27.3% |
| clerk | 10 | 0.0% | 80.0% |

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
| rumormonger | 33 | 3.6 | 15.2% | 24.2% | 100.0% |
| clerk | 26 | 4.6 | 3.8% | 23.1% | 92.3% |
| archivist | 26 | 2.5 | 34.6% | 19.2% | 88.5% |
| surveyor | 26 | 3.2 | 15.4% | 23.1% | 88.5% |
| registrar | 24 | 3.1 | 33.3% | 20.8% | 87.5% |
| confessor | 21 | 2.5 | 23.8% | 33.3% | 85.7% |
| warden | 20 | 2.2 | 45.0% | 25.0% | 95.0% |

**Evil bluffs claimed**

| Bluff | Times claimed | Contested | Bluffer executed |
|---|---|---|---|
| archivist | 14 | 7.1% | 35.7% |
| confessor | 12 | 0.0% | 58.3% |
| surveyor | 12 | 0.0% | 33.3% |
| dowser | 11 | 0.0% | 36.4% |
| rumormonger | 10 | 0.0% | 50.0% |
| clerk | 10 | 0.0% | 40.0% |
| magistrate | 10 | 0.0% | 50.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|
| 10 | 10 NPCs, bot insight 1.0 | 50 | 15 (30.0%) | 5 (10.0%) | 12 | 18 |

## Marked watch

- Games with Marked dealt: 14; with an evil Marked claim: 3.
- (a) The real holder was never hanged: 2 of 3 games with an evil Marked claim; 9 of 14 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 0 | — | 0 | 0 | 0 |
| Minion | 1 | -0.116 | 0 | 1 | 1 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (100 games recorded). Positive leans push toward evil; evil precision is the share of positive leans targeting true evil.

### Single-evidence kinds

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Evil precision (+ leans) |
|---|---|---|---|---|---|---|
| dowser | 1838 | 0.48 | 2.95 | +0.50 (348) | +0.53 (410) | 45.9% |
| martyr | 234 | 0.43 | 2.43 | +0.95 (12) | +1.58 (22) | 35.3% |
| gravedigger | 1309 | 0.37 | 4.24 | +0.34 (299) | +0.25 (583) | 33.9% |
| archivist | 9455 | 0.36 | 5.35 | +0.71 (933) | +0.62 (1563) | 37.4% |
| monitor | 593 | 0.28 | 3.41 | +0.24 (111) | +0.20 (215) | 34.0% |
| chronicler | 1492 | 0.25 | 2.55 | +0.36 (287) | +0.23 (361) | 44.3% |
| surveyor | 9648 | 0.25 | 3.14 | +0.26 (1563) | +0.26 (2786) | 35.9% |
| rumormonger | 11398 | 0.24 | 4.79 | +0.18 (2958) | +0.14 (4741) | 38.4% |
| confessor | 2873 | 0.24 | 3.10 | +0.19 (562) | +0.17 (1361) | 29.2% |
| secret_claim | 3455 | 0.23 | 6.01 | +1.15 (263) | +0.64 (136) | 65.9% |
| augur | 165 | 0.22 | 1.20 | +0.19 (31) | +0.22 (62) | 33.3% |
| magistrate | 812 | 0.22 | 2.29 | +0.41 (112) | +0.18 (179) | 38.5% |
| veteran | 35 | 0.19 | 0.58 | +0.26 (7) | +0.17 (8) | 46.7% |
| clerk | 5779 | 0.16 | 2.11 | +0.12 (1182) | +0.11 (2466) | 32.4% |
| sighting | 73 | 0.14 | 0.75 | +0.10 (13) | +0.12 (26) | 33.3% |
| claim | 1480 | 0.14 | 5.35 | +0.17 (381) | +0.12 (837) | 31.3% |
| gift_hint | 873 | 0.12 | 0.41 | +0.06 (269) | +0.06 (441) | 37.9% |
| seer | 803 | 0.11 | 0.49 | +0.08 (103) | +0.11 (263) | 28.1% |
| nightwatch | 9 | 0.09 | 0.16 | – | +0.06 (4) | 0.0% |
| sexton | 5 | 0.08 | 0.08 | – | – | – |
| psychologist | 53 | 0.08 | 0.08 | – | – | – |
| registrar | 159 | 0.08 | 0.27 | +0.05 (2) | +0.05 (4) | 33.3% |
| executor | 170 | 0.08 | 0.08 | – | – | – |
| alibi | 12 | 0.08 | 0.12 | +0.05 (1) | +0.05 (5) | 16.7% |
| location | 46 | 0.08 | 0.17 | +0.06 (21) | – | 100.0% |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Evil precision (+ leans) |
|---|---|---|---|---|---|---|
| item:nightwatchx2+sightingx11 | 16 | 1.54 | 4.51 | +2.00 (4) | +1.37 (2) | 66.7% |
| item:alibix2+eveningx6+lamplighterx2+nightwatchx4+refusal+sightingx12+trace | 18 | 1.50 | 3.57 | +2.42 (4) | +2.47 (2) | 66.7% |
| item:eveningx8+lamplighterx3+nightwatchx2+sightingx3 | 18 | 1.43 | 3.71 | +3.17 (4) | – | 100.0% |
| item:eveningx12+lamplighterx2+nightwatchx2+sightingx2 | 17 | 1.25 | 5.35 | +2.80 (4) | – | 100.0% |
| item:eveningx8+lamplighterx3+nightwatchx3+refusal+sightingx11+trace | 16 | 1.19 | 4.32 | +1.44 (3) | +1.47 (2) | 60.0% |
| item:alibi+eveningx8+lamplighterx2+nightwatchx2+sighting | 18 | 1.16 | 4.45 | +2.56 (4) | – | 100.0% |
| item:eveningx16+lamplighterx2+nightwatchx2+sightingx2 | 17 | 1.11 | 5.10 | +3.46 (3) | +0.05 (1) | 75.0% |
| item:eveningx8+lamplighter+nightwatchx2+sightingx2 | 16 | 1.07 | 4.88 | +1.77 (4) | +0.23 (3) | 57.1% |
| item:alibix2+eveningx7+lamplighter+nightwatch+sightingx4 | 27 | 1.05 | 2.51 | +2.11 (6) | – | 100.0% |
| item:alibix2+eveningx13+nightwatchx2+sightingx7+trace | 16 | 1.01 | 5.37 | +0.52 (2) | +1.61 (4) | 33.3% |
| item:lamplighterx2+nightwatchx2+sightingx4 | 16 | 0.99 | 4.33 | +1.49 (3) | +0.14 (5) | 37.5% |
| item:eveningx7+nightwatchx2+sightingx7 | 18 | 0.98 | 3.98 | +0.71 (3) | +0.69 (8) | 27.3% |
| item:eveningx7+lamplighterx2+nightwatchx2+sightingx3 | 14 | 0.97 | 4.05 | +1.80 (3) | – | 100.0% |
| core:archivist+augur+chronicler+dowserx2+locationx2+rumormonger+secret_claim | 18 | 0.97 | 3.20 | +1.64 (4) | +0.62 (6) | 40.0% |
| item:eveningx9+lamplighterx3+sightingx7 | 15 | 0.97 | 3.25 | +1.07 (5) | +0.18 (1) | 83.3% |
| item:eveningx5+lamplighterx2+nightwatchx2+sighting | 16 | 0.96 | 3.28 | +1.95 (2) | +3.28 (1) | 66.7% |
| core:archivistx2+augur+claimx2+gravediggerx2+locationx2+rumormonger+secret_claim | 17 | 0.95 | 1.92 | +1.26 (5) | +0.72 (4) | 55.6% |
| item:eveningx4+nightwatchx3+sighting | 18 | 0.94 | 2.29 | +1.42 (1) | +1.58 (3) | 25.0% |
| item:alibix2+evening+sightingx3 | 11 | 0.93 | 2.98 | +0.64 (3) | +2.98 (1) | 75.0% |
| item:eveningx8+lamplighterx3+sightingx7 | 18 | 0.92 | 2.41 | +1.72 (3) | +0.97 (2) | 60.0% |
| item:eveningx8+lamplighterx2+nightwatchx2+sighting | 18 | 0.91 | 2.38 | +1.85 (4) | – | 100.0% |
| item:eveningx3+nightwatch+sightingx3 | 18 | 0.90 | 5.66 | +1.54 (4) | +0.49 (5) | 44.4% |
| item:eveningx9+lamplighterx2+nightwatchx2+sightingx4 | 17 | 0.86 | 3.97 | +2.12 (3) | – | 100.0% |
| item:eveningx7+lamplighterx2+nightwatchx2+sightingx2 | 18 | 0.86 | 4.82 | +2.18 (4) | – | 100.0% |
| item:alibix4+eveningx10+lamplighterx3+sightingx8 | 15 | 0.82 | 3.12 | +0.88 (3) | +0.22 (5) | 37.5% |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Evil precision (+ leans) |
|---|---|---|---|---|---|---|
| player:alibi+claim+refusal | 13 | 0.55 | 0.63 | – | +0.55 (13) | 0.0% |
| player:archivist+claim+contextx3+location+sightingx2+trace | 53 | 0.53 | 2.44 | +1.77 (14) | – | 100.0% |
| player:alibi+claim | 46 | 0.44 | 0.63 | – | +0.44 (46) | 0.0% |
| npc:confessor+dowser+nightwatchx2 | 66 | 0.26 | 1.69 | +0.64 (18) | +0.14 (1) | 94.7% |
| player:claim+contextx2+sighting+trace | 12 | 0.25 | 0.31 | +0.25 (12) | – | 100.0% |
| npc:archivist+confessor+nightwatch | 75 | 0.24 | 1.84 | +0.57 (23) | +0.07 (1) | 95.8% |
| npc:clerk+seer | 23 | 0.23 | 0.78 | +0.22 (6) | +0.23 (3) | 66.7% |
| npc:archivist+confessor+sightingx2 | 13 | 0.22 | 0.58 | +0.18 (4) | +0.06 (1) | 80.0% |
| npc:magistrate+nightwatch | 25 | 0.21 | 1.15 | +0.33 (7) | +0.19 (7) | 50.0% |
| npc:alibi+archivist+dowserx3+gravedigger+martyr+nightwatch+refusal+registrarx2+rumormonger | 31 | 0.21 | 0.93 | +0.40 (8) | +0.18 (7) | 53.3% |
| npc:archivist+dowser+seerx2 | 18 | 0.20 | 0.50 | +0.17 (4) | +0.13 (7) | 36.4% |
| npc:archivist+chronicler+dowserx2 | 19 | 0.20 | 0.50 | +0.28 (5) | +0.12 (5) | 50.0% |
| npc:archivist+augur+confessor+dowserx2 | 28 | 0.19 | 0.61 | +0.19 (5) | +0.21 (9) | 35.7% |
| npc:archivist+clerk+dowserx2 | 12 | 0.19 | 0.49 | +0.31 (1) | +0.10 (3) | 25.0% |
| npc:clerk+monitorx3 | 16 | 0.18 | 0.44 | +0.28 (2) | +0.11 (4) | 33.3% |
| npc:confessor+gravedigger+monitorx2 | 19 | 0.18 | 0.63 | +0.33 (5) | +0.06 (2) | 71.4% |
| player:archivist+contextx3+dowser+location+tracex2 | 35 | 0.18 | 0.60 | +0.26 (8) | +0.11 (11) | 42.1% |
| npc:nightwatch+rumormonger+surveyor | 24 | 0.18 | 0.71 | +0.38 (5) | +0.15 (4) | 55.6% |
| npc:claim+confessor+magistrate+monitorx2 | 25 | 0.18 | 0.82 | +0.30 (4) | +0.11 (11) | 26.7% |
| player:context+dowser+seer+sightingx2 | 29 | 0.18 | 0.59 | +0.28 (10) | – | 100.0% |
| npc:archivist+lamplighter+nightwatch | 51 | 0.17 | 1.15 | +0.09 (9) | +0.07 (16) | 36.0% |
| npc:archivist+registrar | 88 | 0.17 | 0.89 | +0.32 (17) | +0.22 (24) | 41.5% |
| npc:monitorx3+nightwatch+rumormonger+surveyor | 25 | 0.17 | 0.51 | +0.27 (7) | +0.06 (2) | 77.8% |
| npc:archivist+rumormonger | 23 | 0.17 | 0.80 | +0.24 (13) | +0.09 (3) | 81.2% |
| npc:archivist+sighting | 47 | 0.17 | 0.77 | +0.11 (7) | +0.11 (11) | 38.9% |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 347.2 | 663.1 | 1164.6 |
| 10 NPCs, passive | 88.8 | 227.9 | 276.6 |

Slowest seeds: 100019 (10 NPCs bot, 1165 s), 100011 (10 NPCs bot, 1078 s), 100047 (10 NPCs bot, 1032 s), 100046 (10 NPCs bot, 753 s), 100043 (10 NPCs bot, 708 s), 100013 (10 NPCs bot, 663 s), 100034 (10 NPCs bot, 607 s), 100026 (10 NPCs bot, 602 s), 100039 (10 NPCs bot, 599 s), 100020 (10 NPCs bot, 595 s), 100037 (10 NPCs bot, 556 s), 100044 (10 NPCs bot, 507 s), 100033 (10 NPCs bot, 506 s), 100029 (10 NPCs bot, 470 s), 100021 (10 NPCs bot, 451 s), 100009 (10 NPCs bot, 429 s), 100049 (10 NPCs bot, 400 s), 100027 (10 NPCs bot, 395 s), 100036 (10 NPCs bot, 387 s), 100041 (10 NPCs bot, 385 s)

