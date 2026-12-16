# Balance sweep report

Records: 50 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `a00725f862`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 50 | 58.0% (44.2%–70.6%) | 4.42 | 0.80 | 1.88 | 2.50 | 6.0% | 0.10 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 9.08 | 12.8% | 25.6% | 4.12 | 17.0% | 15.0% | 11.8% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=50)

- The Demon's host was executed.: 29 (58.0%)
- Only two townsfolk remain and the Demon still walks among them.: 16 (32.0%)
- No good soul remains.: 5 (10.0%)
- Demon evidence on the board: 100.0% of games; good win rate 58.0% of 50
- Demon evidence reachable: 78.0% of games; good win rate 61.5% of 39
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
| rumormonger | 32 | 3.4 | 6.2% | 15.6% | 100.0% |
| surveyor | 30 | 3.7 | 13.3% | 16.7% | 93.3% |
| registrar | 27 | 3.1 | 18.5% | 11.1% | 92.6% |
| archivist | 25 | 3.3 | 16.0% | 8.0% | 96.0% |
| clerk | 24 | 3.2 | 12.5% | 16.7% | 95.8% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| dowser | 14 | 7 | 0.0% | 71.4% |
| confessor | 12 | 5 | 0.0% | 66.7% |
| archivist | 12 | 4 | 0.0% | 50.0% |
| registrar | 11 | 5 | 0.0% | 63.6% |
| seer | 10 | 2 | 0.0% | 50.0% |
| lamplighter | 10 | 7 | 0.0% | 70.0% |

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
| One kill night survived | 14 | 42.9% | 36% |
| Two or more | 6 | 33.3% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 69 | 49 | 71.0% | 65% |
| Mid claim (worth 3) | 99 | 35 | 35.4% | 41% |
| Low claim (worth 2) | 54 | 13 | 24.1% | – |
| Claim worth nothing now (spent, Martyr, ...) | 300 | 39 | 13.0% | – |
| The Warden | 13 | 6 | 46.2% | 22% |
| Never claimed | 298 | 29 | 9.7% | 8% |

- Strong good claimants hanged: 2 of 59 (3.4%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.80 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 11, Minion 18, both 0, neither 11 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 72 (0.33 a day across the town; reference about 0.4). Good askers naming evil: 44 of 55 (80.0%) (reference 81%).
- Lookouts kept by the player (bot cells only): 141; saw someone 87; saw the Demon 50.
- Vouches for a claim: 0.34 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.40 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 2.
- Readings about others doubted: 0.42 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 29.04 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.10 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 15 of 35 (42.9%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=50 games, 1795 good votes)

- Yes: 801 (44.6%). Close: 167 (9.3%). Pivotal: 288 (16.0%); close and pivotal: 24 (1.3%).
- After a case about the nominee that day: 756 votes, 486 (64.3%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 764 | 151 |
| shared_execution_priority | 105 | 17 |
| town_pressure | 99 | 24 |
| prefers_block | 55 | 27 |
| player_votes_yes | 52 | 15 |
| revenant_curse | 43 | 1 |
| player_votes_no | 25 | 2 |
| self_nomination | 15 | 0 |
| trusts_nominee | 9 | 1 |
| gravedigger_wants_hanging | 7 | 1 |
| distrusts_nominator | 2 | 0 |
| resentment | 2 | 1 |

## Marked watch

- Games with Marked dealt: 10; with an evil Marked claim: 3.
- (a) The real holder was never hanged: 3 of 3 games with an evil Marked claim; 8 of 10 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 0 | — | 0 | 0 | 0 |
| Minion | 0 | — | 0 | 0 | 0 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (50 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| gravedigger | 997 | 0.37 | 4.11 | +0.19 (54) | +0.15 (140) | −0.28 (109) | 27.8% | 25.2% | 403 |
| veteran | 53 | 0.34 | 1.03 | – | +0.71 (4) | −0.19 (12) | 0.0% | 51.7% | 27 |
| chronicler | 446 | 0.32 | 3.02 | +0.26 (35) | +0.27 (55) | −0.18 (53) | 38.9% | 37.7% | 185 |
| dowser | 705 | 0.32 | 2.12 | +0.32 (94) | +0.32 (148) | −0.25 (75) | 38.8% | 30.8% | 136 |
| monitor | 332 | 0.32 | 2.64 | +0.27 (37) | +0.18 (68) | −0.22 (39) | 35.2% | 31.1% | 71 |
| rumormonger | 5425 | 0.30 | 4.59 | +0.18 (1032) | +0.16 (1612) | −0.52 (275) | 39.0% | 37.0% | 1388 |
| archivist | 5066 | 0.30 | 2.97 | +0.59 (199) | +0.62 (504) | −0.19 (1009) | 28.3% | 33.5% | 1298 |
| augur | 34 | 0.27 | 1.63 | +0.21 (4) | +0.14 (1) | – | 80.0% | 43.0% | 19 |
| secret_claim | 2053 | 0.26 | 5.70 | – | – | −0.14 (376) | – | – | 652 |
| confessor | 1343 | 0.25 | 3.95 | +0.16 (170) | +0.17 (446) | −0.66 (97) | 27.6% | 31.0% | 359 |
| surveyor | 4192 | 0.24 | 3.03 | +0.25 (454) | +0.23 (861) | −0.20 (571) | 34.5% | 35.3% | 989 |
| martyr | 506 | 0.23 | 2.05 | – | – | −0.16 (113) | – | – | 163 |
| psychologist | 288 | 0.18 | 1.87 | +0.44 (29) | +0.24 (10) | −0.16 (22) | 74.4% | 50.7% | 82 |
| magistrate | 545 | 0.18 | 1.82 | +0.18 (30) | +0.19 (66) | −0.21 (49) | 31.2% | 31.1% | 219 |
| nightwatch | 55 | 0.17 | 0.54 | +0.33 (13) | – | −0.10 (3) | 100.0% | 36.5% | 0 |
| claim | 664 | 0.16 | 4.59 | – | – | −0.13 (25) | – | – | 58 |
| executor | 62 | 0.13 | 0.68 | – | – | – | – | – | 12 |
| gift_hint | 1379 | 0.13 | 0.41 | +0.06 (321) | +0.06 (516) | – | 38.4% | 37.3% | 266 |
| clerk | 3635 | 0.13 | 2.21 | +0.09 (584) | +0.08 (1170) | −0.24 (250) | 33.3% | 33.7% | 675 |
| sighting | 49 | 0.11 | 0.33 | +0.14 (5) | +0.08 (2) | −0.08 (4) | 71.4% | 33.9% | 0 |
| seer | 477 | 0.10 | 0.49 | +0.08 (53) | +0.10 (151) | −0.09 (68) | 26.0% | 34.3% | 46 |
| sexton | 2 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| registrar | 62 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| trace | 2 | 0.08 | 0.09 | – | – | – | – | – | 2 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 451 | 0.39 | 2.12 | +0.37 (57) | +0.38 (97) | −0.32 (41) | 37.0% | 26.6% | 84 |
| chronicler | 234 | 0.36 | 3.02 | +0.32 (11) | +0.30 (27) | −0.20 (24) | 28.9% | 36.4% | 115 |
| gravedigger | 605 | 0.36 | 4.11 | +0.18 (25) | +0.15 (79) | −0.27 (66) | 24.0% | 22.1% | 260 |
| veteran | 35 | 0.34 | 1.03 | – | +0.67 (3) | −0.18 (8) | 0.0% | 55.6% | 19 |
| rumormonger | 2001 | 0.32 | 4.26 | +0.20 (310) | +0.17 (457) | −0.45 (82) | 40.4% | 37.4% | 735 |
| monitor | 300 | 0.31 | 2.64 | +0.27 (37) | +0.18 (68) | −0.17 (31) | 35.2% | 31.1% | 63 |
| archivist | 1985 | 0.29 | 2.97 | +0.49 (59) | +0.59 (175) | −0.18 (327) | 25.2% | 31.8% | 697 |
| secret_claim | 1080 | 0.28 | 5.70 | – | – | −0.15 (180) | – | – | 399 |
| confessor | 883 | 0.26 | 3.95 | +0.16 (107) | +0.17 (306) | −0.71 (65) | 25.9% | 30.5% | 239 |
| martyr | 201 | 0.24 | 2.01 | – | – | −0.18 (33) | – | – | 85 |
| surveyor | 1706 | 0.24 | 2.73 | +0.25 (161) | +0.21 (354) | −0.20 (194) | 31.3% | 33.9% | 529 |
| psychologist | 184 | 0.22 | 1.87 | +0.54 (20) | +0.31 (6) | −0.18 (16) | 76.9% | 47.8% | 64 |
| augur | 25 | 0.21 | 0.71 | +0.19 (3) | +0.14 (1) | – | 75.0% | 41.2% | 13 |
| magistrate | 400 | 0.19 | 1.82 | +0.19 (23) | +0.21 (51) | −0.25 (36) | 31.1% | 31.0% | 168 |
| nightwatch | 55 | 0.17 | 0.54 | +0.33 (13) | – | −0.10 (3) | 100.0% | 36.5% | 0 |
| claim | 289 | 0.15 | 4.26 | – | – | −0.14 (9) | – | – | 42 |
| clerk | 1190 | 0.14 | 2.21 | +0.10 (154) | +0.09 (326) | −0.26 (70) | 32.1% | 33.3% | 323 |
| gift_hint | 438 | 0.14 | 0.41 | +0.07 (88) | +0.06 (131) | – | 40.2% | 39.6% | 128 |
| executor | 40 | 0.12 | 0.66 | – | – | – | – | – | 8 |
| sighting | 49 | 0.11 | 0.33 | +0.14 (5) | +0.08 (2) | −0.08 (4) | 71.4% | 33.9% | 0 |
| seer | 328 | 0.10 | 0.49 | +0.09 (33) | +0.10 (103) | −0.09 (51) | 24.3% | 33.7% | 31 |
| sexton | 1 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| registrar | 38 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| trace | 2 | 0.08 | 0.09 | – | – | – | – | – | 2 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 43.3% / 39.9% (658) | – | 22.9% / 21.8% (109) | – | 25.6% of 223 | 25.5% of 98 | 105 (−0.82) / 36 (+0.42) | 21 (−0.31) / 16 (+1.89) |
| archivist | 45.0% / 39.1% (131) | 0.0% / 40.6% (4) | 0.0% / 21.8% (99) | – | 34.3% of 595 | 31.0% of 336 | 46 (−0.18) / 13 (+0.23) | 25 (−0.09) / 5 (+0.26) |
| surveyor | 38.4% / 37.7% (352) | – | 16.0% / 25.7% (163) | – | 35.4% of 412 | 41.0% of 117 | 103 (−0.07) / 2 (+0.15) | 27 (−0.07) / 1 (+0.52) |
| clerk | 43.0% / 35.2% (272) | 17.6% / 38.4% (85) | 17.9% / 25.5% (123) | – | 7.5% of 107 | 54.9% of 51 | 100 (−0.08) / 13 (+0.22) | 42 (−0.08) / 7 (+0.31) |
| secret_claim | – | – | – | – | 61.5% of 39 | 29.9% of 521 | 0 / 9 (+0.63) | 0 / 112 (+1.30) |
| confessor | 35.0% / 35.2% (177) | – | 19.1% / 26.9% (236) | – | 32.6% of 92 | 64.8% of 54 | 34 (−0.14) / 5 (+0.36) | 40 (−0.12) / 6 (+0.62) |
| gravedigger | 34.5% / 30.1% (29) | – | 20.0% / 19.0% (75) | – | 35.6% of 135 | 40.0% of 45 | 23 (−0.14) / 8 (+2.74) | 16 (−0.23) / 14 (+1.00) |
| dowser | 49.3% / 34.2% (69) | – | 27.1% / 20.5% (85) | – | 20.5% of 78 | 20.8% of 120 | 3 (−0.07) / 0 | 10 (−0.06) / 2 (+0.98) |
| gift_hint | 44.5% / 45.0% (110) | – | 35.8% / 34.1% (109) | – | – | – | 57 (−0.41) / 0 | 34 (−0.41) / 0 |
| magistrate | 51.9% / 23.8% (27) | 40.0% / 50.0% (5) | 16.7% / 33.3% (42) | – | 17.1% of 76 | 52.4% of 42 | 21 (−0.15) / 1 (+0.39) | 11 (−0.08) / 6 (+0.23) |
| seer | 29.2% / 36.6% (113) | – | 0.0% / 19.0% (23) | – | 39.8% of 103 | 29.4% of 34 | 11 (−0.23) / 4 (+0.09) | 0 / 9 (+0.12) |
| monitor | 42.4% / 33.6% (59) | – | 26.1% / 27.9% (46) | – | 32.6% of 86 | 20.0% of 15 | 14 (−1.66) / 7 (+0.41) | 2 (−0.55) / 8 (+0.66) |
| claim | – | – | – | – | 36.4% of 22 | 25.0% of 4 | 8 (−0.08) / 147 (+0.16) | 10 (−0.08) / 56 (+0.20) |
| chronicler | 45.8% / 40.1% (24) | – | 0.0% / 30.2% (14) | – | 35.5% of 31 | 54.2% of 24 | 13 (−0.60) / 2 (+0.13) | 5 (−0.30) / 6 (+0.64) |
| martyr | – | – | – | – | 33.3% of 63 | – | 7 (−0.08) / 15 (+0.49) | – |
| psychologist | 76.9% / 47.8% (26) | – | – | – | 32.7% of 49 | – | 34 (−0.15) / 0 | 11 (−0.08) / 0 |
| nightwatch | 100.0% / 36.5% (13) | – | – | – | 13.0% of 23 | 0.0% of 9 | 6 (−0.06) / 1 (+0.43) | 0 / 3 (+0.06) |
| sighting | 71.4% / 33.9% (7) | – | – | – | 28.6% of 14 | 0.0% of 1 | 0 / 18 (+0.10) | 0 / 2 (+0.10) |
| executor | – | – | – | – | – | – | 20 (−0.08) / 0 | 12 (−0.08) / 0 |
| registrar | – | – | – | – | – | – | 28 (−0.08) / 0 | 10 (−0.08) / 0 |
| veteran | 0.0% / 55.6% (3) | – | – | – | 80.0% of 10 | – | 3 (−0.65) / 0 | – |
| augur | – | – | 75.0% / 41.2% (4) | – | – | 0.0% of 5 | – | 2 (−0.41) / 1 (+0.08) |
| trace | – | – | – | – | – | – | – | – |
| sexton | – | – | – | – | – | – | 1 (−0.08) / 0 | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| core:archivist+chronicler+claim+clerk+confessor+dowserx2+executorx2+registrarx2+rumormonger+surveyor | 18 | 2.11 | 4.12 | – | – | – | – | – | 2 |
| item:alibix4+nightwatchx2+sightingx6 | 18 | 1.74 | 3.48 | – | – | – | – | – | 2 |
| item:alibix7+nightwatchx2+sightingx11+trace | 18 | 1.73 | 4.13 | – | – | – | – | – | 2 |
| item:alibix8+nightwatchx2+sightingx10+trace | 17 | 1.44 | 3.05 | – | – | – | – | – | 1 |
| item:alibix2+lamplighterx2+nightwatchx2+sightingx4 | 18 | 1.43 | 5.41 | – | +0.06 (1) | −1.04 (1) | 0.0% | 0.0% | 2 |
| core:alibix2+archivist+dowserx2+psychologist+registrarx2+rumormonger+secret_claim+sightingx4+surveyor | 18 | 1.42 | 2.43 | +1.45 (2) | +0.07 (1) | – | 66.7% | 50.0% | 2 |
| item:alibix3+lamplighterx3+nightwatchx4+refusal+sightingx7+trace | 17 | 1.40 | 4.62 | – | – | −0.67 (1) | – | – | 3 |
| item:alibix7+nightwatchx2+sightingx6+trace | 17 | 1.35 | 3.04 | – | – | – | – | – | 0 |
| item:alibi+nightwatchx2+refusal+sightingx6+trace | 16 | 1.25 | 4.10 | – | – | – | – | – | 5 |
| item:alibix3+lamplighterx3+nightwatchx3+sightingx5+trace | 17 | 1.23 | 4.32 | +0.18 (2) | – | −0.60 (2) | 100.0% | 100.0% | 2 |
| item:alibix3+lamplighterx3+nightwatchx3+sightingx8 | 18 | 1.17 | 2.49 | – | – | – | – | – | 0 |
| item:alibix5+refusalx2+sightingx10+trace | 14 | 1.12 | 3.79 | – | – | – | – | – | 3 |
| core:magistrate+psychologistx3+registrarx4+rumormonger+seerx2 | 17 | 1.09 | 3.70 | – | +0.48 (2) | – | 0.0% | 0.0% | 6 |
| item:alibix5+nightwatchx2+refusal+sightingx7+tracex2 | 15 | 1.07 | 3.58 | – | – | −1.01 (2) | – | – | 6 |
| item:alibix2+lamplighterx3+sightingx8+trace | 17 | 1.03 | 4.51 | – | – | – | – | – | 4 |
| item:alibix5+lamplighterx5+sightingx10 | 16 | 1.01 | 1.91 | – | – | – | – | – | 4 |
| item:alibix2+lamplighterx2+nightwatchx2+sightingx3 | 18 | 1.01 | 2.60 | – | – | −0.48 (2) | – | – | 2 |
| item:alibix3+nightwatchx2+refusal+sightingx2+trace | 18 | 1.00 | 3.00 | +1.80 (1) | – | −0.30 (2) | 100.0% | 50.0% | 2 |
| item:alibi+nightwatchx2+refusal+sightingx4+trace | 18 | 1.00 | 3.42 | – | – | – | – | – | 7 |
| item:alibix4+refusalx2+sightingx10+trace | 14 | 0.99 | 3.22 | – | – | – | – | – | 2 |
| item:alibi+lamplighter+sightingx10+trace | 27 | 0.97 | 1.66 | – | – | −0.97 (3) | – | – | 1 |
| core:archivist+confessor+gravedigger+psychologistx4+registrarx4+surveyor | 14 | 0.96 | 1.92 | – | +0.87 (2) | −1.53 (2) | 0.0% | 50.0% | 2 |
| item:alibix5+nightwatch+refusal+sightingx4+trace | 17 | 0.96 | 2.52 | – | – | −0.76 (1) | – | – | 0 |
| item:alibix3+nightwatchx3+sightingx4+trace | 17 | 0.95 | 1.69 | +1.24 (1) | – | – | 100.0% | 50.0% | 4 |
| item:alibix2+lamplighterx2+nightwatchx2+sightingx7 | 32 | 0.95 | 1.98 | – | – | – | – | – | 0 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:rumormonger+surveyor | 16 | 0.74 | 1.86 | +0.74 (4) | – | – | 100.0% | 58.3% | 5 |
| npc:gravedigger+registrar+seer | 22 | 0.30 | 1.09 | – | +0.42 (4) | −0.18 (3) | 0.0% | 41.7% | 8 |
| npc:lamplighter+rumormonger | 15 | 0.29 | 1.23 | – | +0.10 (2) | −0.07 (3) | 0.0% | 50.0% | 1 |
| npc:clerk+confessor+dowser+location+magistratex2+nightwatchx2+seerx3 | 48 | 0.24 | 0.86 | +0.22 (6) | – | – | 100.0% | 52.8% | 7 |
| npc:archivist+registrar | 39 | 0.22 | 0.95 | – | +0.06 (1) | −0.12 (7) | 0.0% | 25.0% | 4 |
| npc:archivist+chronicler+clerk+dowserx2+executorx2+rumormonger | 16 | 0.21 | 1.06 | +0.62 (2) | – | – | 100.0% | 100.0% | 4 |
| npc:archivist+rumormonger+trace | 32 | 0.21 | 1.21 | – | – | −0.06 (3) | – | – | 15 |
| npc:archivist+claimx3+clerk+confessor+dowser+rumormonger+seer+tracex2 | 39 | 0.21 | 0.55 | – | +0.28 (5) | −0.18 (4) | 0.0% | 46.7% | 3 |
| player:clerk+contextx6+psychologist+trace | 10 | 0.21 | 0.53 | – | +0.11 (2) | −0.14 (2) | 0.0% | 50.0% | 2 |
| npc:archivist+claimx2+clerk+confessor+dowser+rumormonger+seer+tracex2 | 37 | 0.20 | 0.61 | – | +0.13 (5) | −0.34 (3) | 0.0% | 36.7% | 8 |
| npc:magistrate+registrar | 21 | 0.19 | 1.03 | – | – | – | – | – | 8 |
| npc:archivist+clerk+confessor+lamplighterx3+sighting | 11 | 0.18 | 0.59 | +0.12 (2) | – | – | 100.0% | 50.0% | 4 |
| npc:archivist+claim+clerk+confessor+dowser+rumormonger+seer+tracex2 | 21 | 0.17 | 0.34 | +0.11 (2) | +0.09 (3) | – | 40.0% | 40.0% | 2 |
| npc:clerk+confessorx2+dowser+gravedigger+seer+sighting+trace | 53 | 0.17 | 0.68 | +0.16 (1) | +0.11 (4) | – | 20.0% | 26.7% | 17 |
| npc:archivist+magistratex2 | 12 | 0.17 | 0.59 | +0.13 (1) | – | −0.52 (2) | 100.0% | 100.0% | 8 |
| player:contextx5+dowser+location+registrar+trace | 13 | 0.16 | 0.40 | – | – | – | – | – | 5 |
| npc:claim+clerk+confessor+registrarx2+rumormonger+seer+sightingx2+surveyor | 55 | 0.16 | 0.46 | – | +0.09 (7) | – | 0.0% | 0.0% | 3 |
| player:contextx8+sighting+trace | 15 | 0.16 | 0.17 | +0.15 (6) | – | – | 100.0% | 55.0% | 9 |
| player:alibi+dowser+sighting | 35 | 0.15 | 0.65 | +0.07 (6) | +0.08 (11) | – | 35.3% | 27.9% | 1 |
| npc:dowser+surveyor | 16 | 0.15 | 0.25 | +0.23 (2) | +0.15 (2) | – | 50.0% | 37.5% | 5 |
| npc:clerk+nightwatch+seerx2+sighting | 12 | 0.14 | 0.36 | +0.13 (1) | – | – | 100.0% | 20.0% | 3 |
| npc:archivist+clerk+dowserx2+rumormonger | 10 | 0.14 | 0.42 | +0.42 (1) | – | −0.08 (1) | 100.0% | 100.0% | 4 |
| npc:augurx4+registrarx2 | 10 | 0.14 | 0.20 | – | – | – | – | – | 5 |
| npc:archivist+dowser | 33 | 0.14 | 0.63 | +0.06 (1) | +0.09 (4) | −0.10 (4) | 20.0% | 36.7% | 12 |
| npc:dowser+magistratex2 | 11 | 0.13 | 0.35 | – | +0.19 (3) | – | 0.0% | 20.0% | 3 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 416.3 | 746.4 | 1547.2 |

Slowest seeds: 100001 (10 NPCs bot, 1547 s), 100007 (10 NPCs bot, 963 s), 100021 (10 NPCs bot, 907 s), 100013 (10 NPCs bot, 807 s), 100004 (10 NPCs bot, 800 s), 100009 (10 NPCs bot, 746 s), 100010 (10 NPCs bot, 720 s), 100011 (10 NPCs bot, 692 s), 100015 (10 NPCs bot, 683 s), 100014 (10 NPCs bot, 683 s), 100016 (10 NPCs bot, 681 s), 100049 (10 NPCs bot, 657 s), 100035 (10 NPCs bot, 638 s), 100023 (10 NPCs bot, 619 s), 100042 (10 NPCs bot, 616 s), 100008 (10 NPCs bot, 595 s), 100002 (10 NPCs bot, 594 s), 100032 (10 NPCs bot, 587 s), 100030 (10 NPCs bot, 574 s), 100033 (10 NPCs bot, 574 s)

