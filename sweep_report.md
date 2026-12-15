# Balance sweep report

Records: 50 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `a9276ac21a`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 50 | 62.0% (48.2%–74.1%) | 4.50 | 0.76 | 1.92 | 2.50 | 6.0% | 0.10 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 9.48 | 11.8% | 27.0% | 4.40 | 15.0% | 13.4% | 10.4% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=50)

- The Demon's host was executed.: 31 (62.0%)
- Only two townsfolk remain and the Demon still walks among them.: 15 (30.0%)
- No good soul remains.: 4 (8.0%)
- Demon evidence on the board: 100.0% of games; good win rate 62.0% of 50
- Demon evidence reachable: 80.0% of games; good win rate 62.5% of 40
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
| rumormonger | 32 | 3.4 | 6.2% | 12.5% | 100.0% |
| surveyor | 30 | 3.6 | 13.3% | 16.7% | 93.3% |
| registrar | 27 | 3.2 | 18.5% | 11.1% | 92.6% |
| archivist | 25 | 3.3 | 20.0% | 16.0% | 96.0% |
| clerk | 24 | 3.3 | 12.5% | 25.0% | 95.8% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| dowser | 14 | 7 | 0.0% | 78.6% |
| archivist | 12 | 4 | 0.0% | 50.0% |
| confessor | 12 | 5 | 0.0% | 66.7% |
| registrar | 11 | 5 | 0.0% | 72.7% |
| seer | 10 | 2 | 0.0% | 50.0% |
| lamplighter | 10 | 7 | 0.0% | 60.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|

## Watch list (Michael, Dec 13)

The items under "Watch in the next sweeps" in docs/balance_sweep.md, with the reference figure where there is one. Claim worth is the public record's (Evil.public_claim_value), the Warden kept apart. Records from before the watch are skipped.

### 10 NPCs, bot insight 1.0 (n=50)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 2 | 0.0% | – |
| One kill night survived | 14 | 35.7% | 36% |
| Two or more | 7 | 28.6% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 69 | 48 | 69.6% | 65% |
| Mid claim (worth 3) | 108 | 36 | 33.3% | 41% |
| Low claim (worth 2) | 54 | 13 | 24.1% | – |
| Claim worth nothing now (spent, Martyr, ...) | 310 | 44 | 14.2% | – |
| The Warden | 13 | 6 | 46.2% | 22% |
| Never claimed | 300 | 28 | 9.3% | 8% |

- Strong good claimants hanged: 2 of 59 (3.4%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.76 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 14, Minion 14, both 0, neither 10 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 70 (0.31 a day across the town; reference about 0.4). Good askers naming evil: 45 of 54 (83.3%) (reference 81%).
- Lookouts kept by the player (bot cells only): 145; saw someone 89; saw the Demon 49.
- Vouches for a claim: 0.50 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.46 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 1.
- Readings about others doubted: 0.42 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 28.74 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.06 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 15 of 35 (42.9%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=50 games, 1856 good votes)

- Yes: 828 (44.6%). Close: 173 (9.3%). Pivotal: 323 (17.4%); close and pivotal: 25 (1.3%).
- After a case about the nominee that day: 792 votes, 515 (65.0%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 785 | 162 |
| shared_execution_priority | 114 | 16 |
| town_pressure | 102 | 26 |
| player_votes_yes | 56 | 13 |
| prefers_block | 51 | 22 |
| revenant_curse | 43 | 1 |
| player_votes_no | 22 | 1 |
| self_nomination | 20 | 0 |
| trusts_nominee | 7 | 1 |
| gravedigger_wants_hanging | 6 | 0 |
| distrusts_nominator | 2 | 0 |
| resentment | 2 | 1 |
| ill_omened_cost | 1 | 1 |

## Marked watch

- Games with Marked dealt: 10; with an evil Marked claim: 3.
- (a) The real holder was never hanged: 2 of 3 games with an evil Marked claim; 7 of 10 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 1 | +0.002 | 1 | 0 | 0 |
| Minion | 0 | — | 0 | 0 | 0 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (50 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| gravedigger | 1022 | 0.37 | 4.11 | +0.19 (56) | +0.14 (133) | −0.27 (92) | 29.6% | 27.4% | 424 |
| veteran | 53 | 0.34 | 1.03 | – | +0.71 (4) | −0.19 (12) | 0.0% | 51.7% | 27 |
| secret_claim | 2390 | 0.33 | 5.71 | – | – | −0.16 (410) | – | – | 746 |
| dowser | 704 | 0.33 | 2.12 | +0.32 (94) | +0.32 (157) | −0.26 (70) | 37.5% | 29.1% | 125 |
| monitor | 332 | 0.32 | 2.64 | +0.27 (37) | +0.18 (68) | −0.22 (39) | 35.2% | 31.1% | 71 |
| rumormonger | 5472 | 0.31 | 4.59 | +0.18 (1030) | +0.16 (1623) | −0.54 (274) | 38.8% | 36.7% | 1417 |
| chronicler | 556 | 0.30 | 3.02 | +0.17 (47) | +0.25 (63) | −0.19 (60) | 42.7% | 40.5% | 241 |
| archivist | 5279 | 0.30 | 2.97 | +0.59 (200) | +0.64 (534) | −0.19 (1044) | 27.2% | 33.1% | 1384 |
| confessor | 1326 | 0.25 | 3.95 | +0.16 (172) | +0.17 (439) | −0.65 (97) | 28.2% | 31.6% | 351 |
| augur | 40 | 0.24 | 1.63 | +0.21 (4) | – | – | 100.0% | 48.8% | 24 |
| martyr | 490 | 0.24 | 2.05 | – | – | −0.16 (113) | – | – | 156 |
| surveyor | 4263 | 0.24 | 3.03 | +0.25 (451) | +0.23 (872) | −0.19 (597) | 34.1% | 35.4% | 1017 |
| magistrate | 600 | 0.20 | 1.82 | +0.17 (34) | +0.20 (78) | −0.20 (52) | 30.4% | 31.1% | 235 |
| nightwatch | 55 | 0.17 | 0.54 | +0.33 (13) | – | −0.10 (3) | 100.0% | 36.5% | 0 |
| claim | 667 | 0.16 | 4.59 | – | – | −0.14 (23) | – | – | 56 |
| psychologist | 217 | 0.15 | 0.80 | +0.25 (21) | +0.24 (10) | −0.11 (10) | 67.7% | 47.7% | 53 |
| executor | 61 | 0.13 | 0.68 | – | – | – | – | – | 12 |
| gift_hint | 1406 | 0.13 | 0.41 | +0.06 (324) | +0.06 (522) | – | 38.3% | 37.3% | 281 |
| clerk | 3692 | 0.13 | 2.21 | +0.08 (584) | +0.08 (1187) | −0.24 (247) | 33.0% | 33.4% | 683 |
| sighting | 49 | 0.11 | 0.33 | +0.14 (5) | +0.08 (2) | −0.08 (4) | 71.4% | 33.9% | 0 |
| seer | 481 | 0.10 | 0.49 | +0.08 (53) | +0.10 (148) | −0.09 (68) | 26.4% | 34.8% | 54 |
| sexton | 2 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| registrar | 67 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| trace | 3 | 0.08 | 0.12 | – | – | – | – | – | 3 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 455 | 0.40 | 2.12 | +0.37 (57) | +0.40 (100) | −0.33 (39) | 36.3% | 25.6% | 82 |
| gravedigger | 602 | 0.36 | 4.11 | +0.14 (26) | +0.14 (72) | −0.26 (51) | 26.5% | 26.0% | 274 |
| chronicler | 268 | 0.35 | 3.02 | +0.20 (15) | +0.28 (29) | −0.20 (28) | 34.1% | 39.6% | 133 |
| veteran | 35 | 0.34 | 1.03 | – | +0.67 (3) | −0.18 (8) | 0.0% | 55.6% | 19 |
| rumormonger | 1974 | 0.32 | 4.26 | +0.20 (297) | +0.17 (454) | −0.50 (82) | 39.5% | 36.5% | 729 |
| monitor | 300 | 0.31 | 2.64 | +0.27 (37) | +0.18 (68) | −0.17 (31) | 35.2% | 31.1% | 63 |
| secret_claim | 1154 | 0.31 | 5.71 | – | – | −0.15 (177) | – | – | 437 |
| archivist | 1984 | 0.29 | 2.97 | +0.50 (60) | +0.62 (183) | −0.19 (314) | 24.7% | 31.0% | 716 |
| martyr | 185 | 0.25 | 2.01 | – | – | −0.18 (33) | – | – | 78 |
| confessor | 882 | 0.25 | 3.95 | +0.16 (112) | +0.17 (311) | −0.70 (66) | 26.5% | 31.3% | 230 |
| surveyor | 1704 | 0.24 | 2.73 | +0.24 (156) | +0.21 (353) | −0.20 (204) | 30.6% | 34.6% | 533 |
| magistrate | 445 | 0.20 | 1.82 | +0.18 (29) | +0.21 (65) | −0.26 (36) | 30.9% | 31.3% | 182 |
| augur | 24 | 0.20 | 0.71 | +0.21 (2) | – | – | 100.0% | 62.5% | 15 |
| nightwatch | 55 | 0.17 | 0.54 | +0.33 (13) | – | −0.10 (3) | 100.0% | 36.5% | 0 |
| claim | 281 | 0.17 | 4.26 | – | – | −0.17 (7) | – | – | 38 |
| psychologist | 128 | 0.16 | 0.80 | +0.28 (13) | +0.31 (6) | −0.12 (6) | 68.4% | 43.1% | 39 |
| clerk | 1135 | 0.14 | 2.21 | +0.09 (146) | +0.09 (305) | −0.27 (69) | 32.4% | 33.7% | 301 |
| gift_hint | 470 | 0.13 | 0.41 | +0.07 (93) | +0.06 (140) | – | 39.9% | 39.3% | 146 |
| executor | 40 | 0.12 | 0.66 | – | – | – | – | – | 8 |
| sighting | 49 | 0.11 | 0.33 | +0.14 (5) | +0.08 (2) | −0.08 (4) | 71.4% | 33.9% | 0 |
| seer | 325 | 0.10 | 0.49 | +0.09 (33) | +0.10 (100) | −0.09 (51) | 24.8% | 34.4% | 33 |
| sexton | 1 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| registrar | 38 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| trace | 3 | 0.08 | 0.12 | – | – | – | – | – | 3 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| archivist | 42.9% / 36.6% (140) | 0.0% / 40.6% (4) | 0.0% / 22.7% (99) | – | 33.0% of 566 | 32.2% of 335 | 46 (−0.18) / 13 (+0.22) | 25 (−0.09) / 6 (+0.23) |
| rumormonger | 42.1% / 38.8% (643) | – | 24.1% / 22.7% (108) | – | 25.2% of 222 | 26.8% of 97 | 102 (−0.82) / 36 (+0.48) | 21 (−0.31) / 16 (+1.90) |
| surveyor | 37.6% / 38.7% (346) | – | 16.0% / 25.7% (163) | – | 37.9% of 412 | 41.0% of 117 | 104 (−0.07) / 1 (+0.24) | 27 (−0.07) / 1 (+0.52) |
| secret_claim | – | – | – | – | 61.5% of 39 | 27.9% of 549 | 0 / 9 (+0.63) | 0 / 120 (+1.45) |
| clerk | 42.5% / 35.3% (259) | 18.3% / 36.8% (82) | 19.1% / 27.9% (110) | – | 7.7% of 104 | 55.6% of 54 | 100 (−0.08) / 13 (+0.22) | 41 (−0.08) / 7 (+0.45) |
| confessor | 36.8% / 36.8% (182) | – | 18.7% / 27.2% (241) | – | 32.6% of 92 | 67.9% of 53 | 34 (−0.14) / 5 (+0.36) | 43 (−0.11) / 2 (+0.83) |
| gravedigger | 25.6% / 26.0% (43) | – | 27.3% / 25.9% (55) | – | 27.7% of 119 | 36.7% of 49 | 29 (−0.23) / 5 (+3.40) | 14 (−0.25) / 14 (+0.99) |
| gift_hint | 43.5% / 44.0% (124) | – | 35.8% / 34.1% (109) | – | – | – | 57 (−0.41) / 0 | 34 (−0.41) / 0 |
| dowser | 49.3% / 34.2% (69) | – | 26.1% / 18.8% (88) | – | 20.5% of 78 | 19.0% of 121 | 3 (−0.07) / 0 | 11 (−0.07) / 3 (+0.70) |
| magistrate | 42.6% / 27.5% (47) | 40.0% / 50.0% (5) | 16.7% / 33.3% (42) | – | 15.1% of 86 | 52.4% of 42 | 22 (−0.14) / 1 (+0.39) | 11 (−0.08) / 6 (+0.23) |
| seer | 30.0% / 37.6% (110) | – | 0.0% / 19.0% (23) | – | 39.8% of 103 | 29.4% of 34 | 11 (−0.23) / 2 (+0.11) | 0 / 9 (+0.12) |
| monitor | 42.4% / 33.6% (59) | – | 26.1% / 27.9% (46) | – | 32.6% of 86 | 20.0% of 15 | 14 (−1.66) / 7 (+0.41) | 2 (−0.55) / 8 (+0.66) |
| claim | – | – | – | – | 33.3% of 18 | 25.0% of 4 | 8 (−0.08) / 147 (+0.18) | 10 (−0.08) / 56 (+0.20) |
| chronicler | 50.0% / 43.9% (30) | – | 0.0% / 30.2% (14) | – | 38.5% of 39 | 54.2% of 24 | 15 (−0.56) / 2 (+0.13) | 5 (−0.30) / 6 (+0.64) |
| martyr | – | – | – | – | 36.2% of 58 | – | 7 (−0.08) / 11 (+0.56) | – |
| psychologist | 68.4% / 43.1% (19) | – | – | – | 20.0% of 30 | – | 29 (−0.13) / 0 | 11 (−0.08) / 0 |
| nightwatch | 100.0% / 36.5% (13) | – | – | – | 13.0% of 23 | 0.0% of 9 | 6 (−0.06) / 1 (+0.43) | 0 / 3 (+0.06) |
| sighting | 71.4% / 33.9% (7) | – | – | – | 28.6% of 14 | 0.0% of 1 | 0 / 18 (+0.10) | 0 / 2 (+0.10) |
| executor | – | – | – | – | – | – | 20 (−0.08) / 0 | 12 (−0.08) / 0 |
| registrar | – | – | – | – | – | – | 28 (−0.08) / 0 | 10 (−0.08) / 0 |
| veteran | 0.0% / 55.6% (3) | – | – | – | 80.0% of 10 | – | 3 (−0.65) / 0 | – |
| augur | – | – | 100.0% / 62.5% (2) | – | – | 0.0% of 5 | – | 2 (−0.38) / 0 |
| trace | – | – | – | – | – | – | – | – |
| sexton | – | – | – | – | – | – | 1 (−0.08) / 0 | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| core:archivist+chronicler+claim+clerk+confessor+dowserx2+executorx2+registrarx2+rumormonger+surveyor | 18 | 2.11 | 4.12 | – | – | – | – | – | 2 |
| item:alibix4+nightwatchx2+sightingx6 | 18 | 1.74 | 3.48 | – | – | – | – | – | 2 |
| item:alibix7+nightwatchx2+sightingx11+trace | 18 | 1.74 | 4.13 | – | – | – | – | – | 2 |
| item:alibix8+nightwatchx2+sightingx10+trace | 17 | 1.45 | 3.07 | – | – | – | – | – | 1 |
| item:alibix2+lamplighterx2+nightwatchx2+sightingx4 | 18 | 1.43 | 5.41 | – | +0.06 (1) | −1.04 (1) | 0.0% | 0.0% | 2 |
| core:alibix2+archivist+dowserx2+psychologist+registrarx2+rumormonger+secret_claim+sightingx4+surveyor | 18 | 1.42 | 2.43 | +1.45 (2) | +0.07 (1) | – | 66.7% | 50.0% | 2 |
| item:alibix3+lamplighterx3+nightwatchx4+refusal+sightingx7+trace | 17 | 1.40 | 4.67 | – | – | −0.67 (1) | – | – | 3 |
| item:alibix7+nightwatchx2+sightingx6+trace | 17 | 1.39 | 3.18 | – | – | – | – | – | 0 |
| item:alibi+nightwatchx2+refusal+sightingx6+trace | 16 | 1.24 | 4.09 | – | – | – | – | – | 5 |
| item:alibix5+refusal+sightingx8+trace | 17 | 1.19 | 4.76 | – | – | – | – | – | 1 |
| item:alibix3+lamplighterx3+nightwatchx3+sightingx5+trace | 18 | 1.17 | 4.35 | +0.16 (2) | – | −0.61 (2) | 100.0% | 100.0% | 2 |
| item:alibix3+lamplighterx3+nightwatchx3+sightingx8 | 18 | 1.17 | 2.49 | – | – | – | – | – | 0 |
| core:magistrate+psychologistx3+registrarx4+rumormonger+seerx2 | 17 | 1.09 | 3.70 | – | +0.48 (2) | – | 0.0% | 0.0% | 6 |
| item:alibix5+nightwatchx2+refusal+sightingx7+tracex2 | 15 | 1.08 | 3.58 | – | – | −1.01 (2) | – | – | 6 |
| item:alibix6+refusal+sightingx8+trace | 18 | 1.05 | 4.78 | – | – | – | – | – | 3 |
| item:alibix3+nightwatchx2+refusal+sightingx2+trace | 18 | 1.04 | 3.14 | +2.00 (1) | – | −0.31 (2) | 100.0% | 50.0% | 2 |
| item:alibix2+lamplighterx3+sightingx8+trace | 17 | 1.04 | 4.51 | – | – | – | – | – | 4 |
| item:alibix5+lamplighterx5+sightingx10 | 16 | 1.01 | 1.91 | – | – | – | – | – | 4 |
| item:alibix2+lamplighterx2+nightwatchx2+sightingx3 | 18 | 1.01 | 2.60 | – | – | −0.48 (2) | – | – | 2 |
| item:alibi+nightwatchx2+refusal+sightingx4+trace | 18 | 1.00 | 3.51 | – | – | – | – | – | 7 |
| item:alibix5+nightwatch+refusal+sightingx4+trace | 17 | 0.99 | 2.51 | – | – | −0.75 (1) | – | – | 0 |
| item:alibix4+nightwatchx3+sightingx6+trace | 17 | 0.98 | 3.00 | – | – | – | – | – | 4 |
| item:alibix3+lamplighter+nightwatchx3+sightingx4+tracex2 | 15 | 0.98 | 2.55 | – | – | – | – | – | 4 |
| item:alibi+nightwatchx4+sightingx2+trace | 18 | 0.95 | 4.74 | – | – | −0.20 (4) | – | – | 4 |
| item:alibix2+lamplighterx2+nightwatchx2+sightingx7 | 32 | 0.95 | 1.98 | – | – | – | – | – | 0 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:rumormonger+surveyor | 16 | 0.74 | 1.86 | +0.74 (4) | – | – | 100.0% | 58.3% | 5 |
| npc:archivist+registrar+surveyor | 15 | 0.33 | 1.09 | – | – | – | – | – | 0 |
| npc:gravedigger+registrar+seer | 23 | 0.29 | 1.08 | – | +0.41 (4) | −0.18 (3) | 0.0% | 41.7% | 8 |
| npc:lamplighter+rumormonger | 15 | 0.29 | 1.23 | – | +0.10 (2) | −0.07 (3) | 0.0% | 50.0% | 1 |
| npc:clerk+confessor+dowser+location+magistratex2+nightwatchx2+seerx3 | 48 | 0.23 | 0.89 | +0.21 (6) | – | – | 100.0% | 52.8% | 7 |
| npc:archivist+clerk+dowserx3+locationx2+magistratex3+registrarx2 | 30 | 0.22 | 0.69 | – | +0.20 (2) | – | 0.0% | 0.0% | 8 |
| npc:clerk+confessorx2+dowser+gravedigger+seer+sighting+trace | 61 | 0.22 | 1.05 | – | +0.14 (6) | – | 0.0% | 0.0% | 16 |
| npc:archivist+claimx3+clerk+confessor+dowser+rumormonger+seer+tracex2 | 38 | 0.21 | 0.55 | – | +0.28 (5) | −0.18 (4) | 0.0% | 46.7% | 2 |
| npc:archivist+chronicler+clerk+dowserx2+executorx2+rumormonger | 16 | 0.21 | 1.06 | +0.62 (2) | – | – | 100.0% | 100.0% | 4 |
| npc:archivist+rumormonger+trace | 32 | 0.21 | 1.21 | – | – | −0.06 (3) | – | – | 15 |
| npc:archivist+claimx2+clerk+confessor+dowser+rumormonger+seer+tracex2 | 37 | 0.20 | 0.60 | – | +0.13 (5) | −0.34 (3) | 0.0% | 36.7% | 8 |
| npc:archivist+clerk+confessor+lamplighterx3+sighting | 11 | 0.18 | 0.59 | +0.12 (2) | – | – | 100.0% | 50.0% | 4 |
| npc:magistrate+registrar | 30 | 0.17 | 1.12 | – | – | – | – | – | 11 |
| npc:archivist+claim+clerk+confessor+dowser+rumormonger+seer+tracex2 | 21 | 0.17 | 0.34 | +0.11 (2) | +0.09 (3) | – | 40.0% | 40.0% | 2 |
| npc:archivist+magistratex2 | 12 | 0.17 | 0.60 | +0.13 (1) | – | −0.52 (2) | 100.0% | 100.0% | 8 |
| npc:clerk+psychologist+trace | 13 | 0.17 | 0.43 | +0.21 (1) | – | −0.24 (2) | 100.0% | 50.0% | 4 |
| player:contextx5+dowser+location+registrar+trace | 13 | 0.16 | 0.40 | – | – | – | – | – | 5 |
| player:contextx4+refusal+sighting+trace | 10 | 0.16 | 0.20 | – | – | – | – | – | 0 |
| npc:dowser+executor+locationx2+magistratex3 | 29 | 0.16 | 0.57 | +0.10 (2) | – | – | 100.0% | 33.3% | 12 |
| npc:archivist+dowser+registrar | 18 | 0.15 | 0.59 | +0.13 (1) | +0.06 (2) | – | 33.3% | 25.0% | 5 |
| player:alibi+dowser+sighting | 35 | 0.15 | 0.65 | +0.07 (6) | +0.08 (11) | – | 35.3% | 27.9% | 1 |
| player:alibi+contextx2+sighting+trace | 21 | 0.15 | 0.19 | – | – | – | – | – | 0 |
| npc:dowser+surveyor | 16 | 0.15 | 0.25 | +0.23 (2) | +0.15 (2) | – | 50.0% | 37.5% | 5 |
| npc:augur+dowser | 11 | 0.15 | 0.37 | – | – | – | – | – | 1 |
| npc:clerk+nightwatch+seerx2+sighting | 12 | 0.14 | 0.36 | +0.13 (1) | – | – | 100.0% | 20.0% | 3 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 377.8 | 726.9 | 1597.9 |

Slowest seeds: 100001 (10 NPCs bot, 1598 s), 100007 (10 NPCs bot, 1025 s), 100047 (10 NPCs bot, 993 s), 100004 (10 NPCs bot, 823 s), 100009 (10 NPCs bot, 790 s), 100011 (10 NPCs bot, 727 s), 100049 (10 NPCs bot, 713 s), 100010 (10 NPCs bot, 697 s), 100042 (10 NPCs bot, 646 s), 100039 (10 NPCs bot, 621 s), 100002 (10 NPCs bot, 619 s), 100035 (10 NPCs bot, 610 s), 100008 (10 NPCs bot, 600 s), 100021 (10 NPCs bot, 597 s), 100033 (10 NPCs bot, 591 s), 100024 (10 NPCs bot, 563 s), 100032 (10 NPCs bot, 560 s), 100015 (10 NPCs bot, 518 s), 100013 (10 NPCs bot, 508 s), 100046 (10 NPCs bot, 462 s)

