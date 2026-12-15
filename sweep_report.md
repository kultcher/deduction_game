# Balance sweep report

Records: 49 games, 1 failed, 0 stuck (left out of the rates). Commit(s): `139547b86a`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 49 | 65.3% (51.3%–77.1%) | 4.33 | 0.69 | 1.86 | 2.52 | 2.0% | 0.10 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 8.73 | 8.2% | 26.2% | 3.57 | 9.7% | 9.6% | 8.4% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=49)

- The Demon's host was executed.: 32 (65.3%)
- Only two townsfolk remain and the Demon still walks among them.: 13 (26.5%)
- No good soul remains.: 4 (8.2%)
- Demon evidence on the board: 100.0% of games; good win rate 65.3% of 49
- Demon evidence reachable: 75.5% of games; good win rate 70.3% of 37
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
| rumormonger | 32 | 3.8 | 6.2% | 18.8% | 100.0% |
| surveyor | 30 | 3.6 | 10.0% | 20.0% | 93.3% |
| registrar | 27 | 2.5 | 33.3% | 14.8% | 85.2% |
| archivist | 24 | 3.2 | 16.7% | 8.3% | 91.7% |
| clerk | 23 | 3.5 | 4.3% | 8.7% | 100.0% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| dowser | 14 | 7 | 0.0% | 64.3% |
| archivist | 13 | 4 | 0.0% | 46.2% |
| confessor | 11 | 5 | 0.0% | 72.7% |
| seer | 10 | 2 | 0.0% | 80.0% |
| registrar | 10 | 4 | 0.0% | 70.0% |
| lamplighter | 10 | 7 | 0.0% | 30.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|

## Watch list (Michael, Dec 13)

The items under "Watch in the next sweeps" in docs/balance_sweep.md, with the reference figure where there is one. Claim worth is the public record's (Evil.public_claim_value), the Warden kept apart. Records from before the watch are skipped.

### 10 NPCs, bot insight 1.0 (n=49)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 2 | 50.0% | – |
| One kill night survived | 16 | 31.2% | 36% |
| Two or more | 4 | 25.0% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 60 | 40 | 66.7% | 65% |
| Mid claim (worth 3) | 84 | 41 | 48.8% | 41% |
| Low claim (worth 2) | 51 | 15 | 29.4% | – |
| Claim worth nothing now (spent, Martyr, ...) | 318 | 37 | 11.6% | – |
| The Warden | 9 | 6 | 66.7% | 22% |
| Never claimed | 304 | 26 | 8.6% | 8% |

- Strong good claimants hanged: 3 of 54 (5.6%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.69 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 9, Minion 19, both 0, neither 6 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 37 (0.17 a day across the town; reference about 0.4). Good askers naming evil: 22 of 26 (84.6%) (reference 81%).
- Lookouts kept by the player (bot cells only): 131; saw someone 83; saw the Demon 39.
- Vouches for a claim: 0.43 a game; window alibis for the nominee: 0.02 a game; other exonerations: 0.45 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 5.
- Readings about others doubted: 0.69 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 28.65 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.10 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 15 of 34 (44.1%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=49 games, 1709 good votes)

- Yes: 714 (41.8%). Close: 196 (11.5%). Pivotal: 300 (17.6%); close and pivotal: 34 (2.0%).
- After a case about the nominee that day: 701 votes, 422 (60.2%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 660 | 138 |
| shared_execution_priority | 112 | 22 |
| town_pressure | 92 | 21 |
| player_votes_yes | 52 | 12 |
| prefers_block | 45 | 13 |
| revenant_curse | 39 | 3 |
| self_nomination | 29 | 0 |
| player_votes_no | 20 | 8 |
| gravedigger_wants_hanging | 11 | 6 |
| trusts_nominee | 6 | 1 |
| resentment | 4 | 1 |
| distrusts_nominator | 1 | 1 |

## Marked watch

- Games with Marked dealt: 10; with an evil Marked claim: 3.
- (a) The real holder was never hanged: 3 of 3 games with an evil Marked claim; 9 of 10 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 0 | — | 0 | 0 | 0 |
| Minion | 0 | — | 0 | 0 | 0 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (49 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| refusal | 1 | 0.56 | 0.56 | – | – | – | – | – | 0 |
| dowser | 488 | 0.36 | 3.02 | +0.37 (50) | +0.42 (92) | −0.35 (71) | 35.2% | 30.5% | 58 |
| monitor | 167 | 0.35 | 2.13 | +0.17 (3) | +0.57 (17) | −0.15 (23) | 15.0% | 30.6% | 51 |
| gravedigger | 688 | 0.29 | 3.20 | +0.13 (67) | +0.13 (139) | −0.21 (35) | 32.5% | 32.0% | 280 |
| secret_claim | 2668 | 0.29 | 5.57 | – | – | −0.16 (448) | – | – | 820 |
| archivist | 4821 | 0.28 | 2.71 | +0.59 (179) | +0.57 (488) | −0.17 (947) | 26.8% | 33.3% | 1276 |
| augur | 26 | 0.27 | 0.66 | +0.46 (3) | +0.05 (1) | −0.23 (1) | 75.0% | 41.7% | 17 |
| chronicler | 632 | 0.26 | 3.69 | +0.31 (55) | +0.23 (71) | −0.18 (41) | 43.7% | 39.3% | 291 |
| martyr | 341 | 0.24 | 2.13 | – | – | −0.16 (61) | – | – | 153 |
| rumormonger | 5276 | 0.24 | 4.61 | +0.14 (1031) | +0.13 (1570) | −0.41 (259) | 39.6% | 37.5% | 1376 |
| magistrate | 313 | 0.23 | 2.28 | +0.50 (14) | +0.20 (32) | −0.21 (27) | 30.4% | 30.3% | 133 |
| confessor | 1126 | 0.21 | 1.96 | +0.13 (169) | +0.13 (406) | −0.59 (59) | 29.4% | 31.1% | 271 |
| surveyor | 4056 | 0.20 | 2.98 | +0.23 (461) | +0.19 (813) | −0.16 (575) | 36.2% | 36.0% | 992 |
| nightwatch | 29 | 0.19 | 0.43 | +0.28 (10) | +0.34 (1) | −0.14 (1) | 90.9% | 36.0% | 0 |
| claim | 559 | 0.15 | 4.61 | – | – | −0.21 (13) | – | – | 32 |
| trace | 3 | 0.13 | 0.21 | +0.07 (1) | +0.16 (2) | – | 33.3% | 37.5% | 0 |
| sighting | 38 | 0.13 | 0.94 | +0.30 (4) | +0.07 (2) | −0.11 (5) | 66.7% | 40.1% | 2 |
| gift_hint | 416 | 0.12 | 0.41 | +0.06 (105) | +0.06 (173) | – | 37.8% | 36.3% | 46 |
| clerk | 2624 | 0.12 | 1.34 | +0.07 (340) | +0.07 (742) | −0.19 (204) | 31.4% | 31.7% | 510 |
| psychologist | 120 | 0.10 | 0.56 | +0.34 (6) | +0.28 (5) | – | 54.5% | 19.4% | 15 |
| seer | 285 | 0.10 | 0.47 | +0.08 (22) | +0.10 (89) | −0.09 (51) | 19.8% | 33.6% | 25 |
| registrar | 99 | 0.07 | 0.41 | – | – | −0.06 (1) | – | – | 2 |
| executor | 51 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| refusal | 1 | 0.56 | 0.56 | – | – | – | – | – | 0 |
| dowser | 407 | 0.37 | 2.15 | +0.37 (50) | +0.40 (86) | −0.40 (55) | 36.8% | 30.6% | 40 |
| monitor | 163 | 0.36 | 2.13 | +0.17 (3) | +0.57 (17) | −0.15 (23) | 15.0% | 30.6% | 47 |
| gravedigger | 468 | 0.31 | 3.20 | +0.15 (41) | +0.14 (92) | −0.23 (19) | 30.8% | 30.3% | 202 |
| chronicler | 342 | 0.28 | 3.69 | +0.31 (21) | +0.29 (31) | −0.18 (22) | 40.4% | 37.9% | 176 |
| archivist | 1869 | 0.27 | 2.65 | +0.52 (49) | +0.55 (167) | −0.17 (319) | 22.7% | 31.4% | 653 |
| martyr | 190 | 0.25 | 2.13 | – | – | −0.18 (29) | – | – | 97 |
| rumormonger | 1944 | 0.25 | 4.32 | +0.15 (284) | +0.13 (460) | −0.37 (88) | 38.2% | 36.1% | 723 |
| secret_claim | 1203 | 0.24 | 5.17 | – | – | −0.14 (154) | – | – | 492 |
| magistrate | 313 | 0.23 | 2.28 | +0.50 (14) | +0.20 (32) | −0.21 (27) | 30.4% | 30.3% | 133 |
| augur | 17 | 0.23 | 0.61 | +0.36 (2) | +0.05 (1) | – | 66.7% | 38.9% | 12 |
| confessor | 799 | 0.21 | 1.96 | +0.14 (111) | +0.13 (273) | −0.56 (42) | 28.9% | 30.2% | 207 |
| surveyor | 1516 | 0.21 | 2.46 | +0.22 (146) | +0.17 (284) | −0.17 (176) | 34.0% | 34.6% | 522 |
| nightwatch | 29 | 0.19 | 0.43 | +0.28 (10) | +0.34 (1) | −0.14 (1) | 90.9% | 36.0% | 0 |
| claim | 242 | 0.16 | 3.80 | – | – | −0.22 (8) | – | – | 21 |
| trace | 3 | 0.13 | 0.21 | +0.07 (1) | +0.16 (2) | – | 33.3% | 37.5% | 0 |
| sighting | 38 | 0.13 | 0.94 | +0.30 (4) | +0.07 (2) | −0.11 (5) | 66.7% | 40.1% | 2 |
| gift_hint | 132 | 0.13 | 0.41 | +0.06 (30) | +0.05 (44) | – | 40.5% | 40.6% | 23 |
| psychologist | 82 | 0.12 | 0.56 | +0.34 (6) | +0.28 (5) | – | 54.5% | 19.4% | 15 |
| clerk | 843 | 0.12 | 1.11 | +0.07 (85) | +0.07 (208) | −0.20 (52) | 29.0% | 29.4% | 259 |
| seer | 213 | 0.10 | 0.46 | +0.08 (20) | +0.09 (63) | −0.10 (37) | 24.1% | 33.5% | 21 |
| registrar | 55 | 0.08 | 0.41 | – | – | −0.06 (1) | – | – | 2 |
| executor | 23 | 0.06 | 0.07 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 40.7% / 38.8% (626) | – | 24.6% / 22.1% (118) | – | 30.6% of 232 | 21.8% of 78 | 103 (−0.68) / 31 (+0.40) | 11 (−0.31) / 22 (+0.95) |
| archivist | 39.8% / 36.9% (123) | 0.0% / 33.2% (6) | 0.0% / 23.5% (87) | – | 34.6% of 543 | 34.1% of 340 | 40 (−0.18) / 11 (+0.24) | 14 (−0.07) / 11 (+0.23) |
| surveyor | 41.1% / 36.9% (309) | – | 15.7% / 28.9% (121) | – | 34.8% of 388 | 47.1% of 87 | 71 (−0.06) / 4 (+0.06) | 14 (−0.07) / 0 |
| secret_claim | – | – | – | – | 51.4% of 37 | 25.0% of 539 | 0 / 9 (+0.56) | 0 / 126 (+1.13) |
| clerk | 47.8% / 36.3% (136) | 5.7% / 30.8% (53) | 16.3% / 19.5% (104) | – | 3.3% of 61 | 37.0% of 46 | 71 (−0.06) / 8 (+0.19) | 33 (−0.06) / 8 (+0.33) |
| confessor | 45.3% / 39.3% (159) | – | 17.3% / 23.7% (225) | – | 16.4% of 73 | 49.2% of 61 | 20 (−0.17) / 6 (+0.19) | 38 (−0.13) / 10 (+0.91) |
| gravedigger | 36.2% / 35.5% (94) | – | 17.9% / 17.9% (39) | – | 20.0% of 25 | 25.0% of 56 | 22 (−0.30) / 5 (+2.98) | 21 (−0.12) / 4 (+1.16) |
| dowser | 50.7% / 34.3% (69) | – | 22.4% / 26.7% (67) | – | 22.1% of 95 | 29.1% of 117 | 6 (−0.52) / 0 | 11 (−0.07) / 2 (+1.00) |
| chronicler | 46.3% / 43.1% (41) | – | 18.2% / 18.2% (11) | – | 31.0% of 42 | 23.1% of 39 | 20 (−0.43) / 3 (+0.71) | 6 (−0.13) / 4 (+0.60) |
| magistrate | 52.4% / 22.9% (21) | 28.6% / 46.4% (7) | 5.6% / 32.7% (18) | – | 16.1% of 87 | 42.9% of 21 | 15 (−0.23) / 0 | 4 (−0.07) / 0 |
| claim | – | – | – | – | 75.0% of 8 | 28.6% of 7 | 2 (−0.07) / 152 (+0.13) | 3 (−0.08) / 49 (+0.19) |
| seer | 28.2% / 35.7% (71) | – | 0.0% / 20.2% (12) | – | 42.0% of 88 | – | 11 (−0.18) / 7 (+0.14) | 0 / 3 (+0.10) |
| martyr | – | – | – | – | 38.1% of 21 | 42.9% of 7 | 3 (−0.06) / 8 (+1.02) | 0 / 3 (+0.55) |
| monitor | 15.0% / 30.6% (20) | – | – | – | 31.1% of 74 | 0.0% of 5 | 11 (−1.35) / 0 | 0 / 6 (+0.15) |
| gift_hint | 50.0% / 49.1% (46) | – | 25.0% / 26.8% (28) | – | – | – | 16 (−0.32) / 0 | 19 (−0.31) / 0 |
| psychologist | 54.5% / 19.4% (11) | – | – | – | 0.0% of 17 | – | 29 (−0.09) / 0 | 10 (−0.07) / 0 |
| registrar | – | – | – | – | – | 9.1% of 11 | 29 (−0.06) / 0 | 7 (−0.07) / 1 (+0.41) |
| sighting | 66.7% / 40.1% (6) | – | – | – | 27.8% of 18 | – | 0 / 12 (+0.09) | – |
| nightwatch | 90.9% / 36.0% (11) | – | – | – | 6.2% of 16 | – | 2 (−0.06) / 0 | – |
| executor | – | – | – | – | – | – | 17 (−0.06) / 0 | 6 (−0.06) / 0 |
| augur | 100.0% / 50.0% (1) | – | 50.0% / 33.3% (2) | – | 0.0% of 1 | – | 0 / 0 | 1 (−0.11) / 0 |
| trace | – | – | – | 33.3% / 37.5% (3) | – | – | – | – |
| refusal | – | – | – | – | – | – | 0 / 1 (+0.56) | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibix2+nightwatchx3+sightingx6+trace | 34 | 1.65 | 5.47 | +0.48 (3) | – | – | 100.0% | 100.0% | 11 |
| item:alibix3+lamplighterx2+nightwatchx4+sightingx7 | 18 | 1.52 | 4.26 | – | +0.35 (1) | – | 0.0% | 0.0% | 2 |
| item:alibix3+nightwatchx3+sightingx7+trace | 27 | 1.46 | 4.01 | – | – | −0.87 (3) | – | – | 6 |
| core:augur+chronicler+dowserx4+gravedigger+location+rumormonger+secret_claimx2 | 18 | 1.44 | 4.87 | – | +0.08 (1) | – | 0.0% | 0.0% | 6 |
| item:alibix4+lamplighterx3+sightingx11+trace | 17 | 1.39 | 5.45 | – | – | – | – | – | 2 |
| item:alibix2+lamplighter+nightwatchx2+refusal+sightingx3 | 18 | 1.36 | 2.92 | – | – | −0.66 (2) | – | – | 0 |
| item:alibi+nightwatchx3+sightingx5+trace | 18 | 1.35 | 4.49 | – | – | −0.76 (2) | – | – | 7 |
| item:alibix4+lamplighter+nightwatchx2+refusalx2+sightingx6 | 18 | 1.32 | 2.95 | – | – | −0.68 (1) | – | – | 2 |
| item:alibix2+lamplighterx2+nightwatchx3+sightingx9 | 17 | 1.31 | 4.34 | – | +0.37 (1) | – | 0.0% | 0.0% | 0 |
| item:alibix3+lamplighter+nightwatchx2+refusal+sightingx3 | 18 | 1.30 | 3.69 | – | – | −0.60 (2) | – | – | 0 |
| item:alibix2+lamplighterx3+nightwatchx3+sightingx4 | 18 | 1.29 | 4.56 | – | – | – | – | – | 2 |
| core:chronicler+dowserx3+gravedigger+rumormonger+secret_claimx2 | 23 | 1.29 | 4.87 | +0.98 (3) | +0.23 (2) | – | 60.0% | 40.0% | 4 |
| item:alibix2+lamplighterx2+nightwatchx3+sightingx7 | 18 | 1.27 | 4.29 | – | +0.35 (2) | – | 0.0% | 0.0% | 0 |
| item:alibix4+lamplighterx3+nightwatchx2+refusal+sightingx6+tracex2 | 17 | 1.26 | 3.30 | – | – | – | – | – | 4 |
| item:alibix2+nightwatchx2+sightingx5+trace | 18 | 1.23 | 2.74 | +0.61 (2) | – | – | 100.0% | 37.5% | 4 |
| item:alibix3+lamplighterx2+nightwatchx2+refusal+sightingx5+trace | 27 | 1.20 | 3.97 | – | – | −0.46 (3) | – | – | 6 |
| item:alibix3+lamplighterx2+nightwatchx4+sightingx9 | 17 | 1.19 | 4.25 | – | +0.29 (1) | – | 0.0% | 0.0% | 2 |
| item:alibix3+lamplighterx3+nightwatchx2+refusal+sightingx5+trace | 27 | 1.16 | 3.33 | – | – | −0.60 (3) | – | – | 6 |
| item:alibix7+sightingx10+trace | 17 | 1.16 | 2.77 | – | – | – | – | – | 2 |
| item:alibix3+nightwatchx2+sightingx4+trace | 18 | 1.16 | 3.99 | – | – | −0.50 (2) | – | – | 2 |
| item:alibix4+nightwatchx2+sightingx3+trace | 18 | 1.15 | 3.76 | – | – | −0.53 (2) | – | – | 6 |
| item:magistratex5 | 16 | 1.13 | 3.21 | +0.89 (1) | +1.08 (1) | – | 50.0% | 50.0% | 12 |
| item:monitorx5 | 18 | 1.06 | 5.17 | – | – | −0.31 (2) | – | – | 14 |
| item:alibix2+nightwatchx2+sightingx3+trace | 17 | 1.05 | 4.32 | +0.86 (1) | – | −0.49 (1) | 100.0% | 33.3% | 2 |
| item:alibix4+lamplighterx2+nightwatchx3+sightingx5+trace | 16 | 1.04 | 2.37 | +0.38 (1) | +0.43 (1) | −0.42 (1) | 50.0% | 33.3% | 2 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:archivist+dowserx3+rumormongerx2 | 15 | 0.37 | 1.83 | – | – | – | – | – | 4 |
| npc:archivist+chronicler+clerk+dowser | 17 | 0.25 | 1.19 | – | +0.29 (2) | – | 0.0% | 0.0% | 5 |
| npc:archivist+chronicler+clerk | 22 | 0.23 | 0.96 | – | +0.12 (4) | −0.11 (2) | 0.0% | 20.0% | 2 |
| npc:dowser+magistrate | 19 | 0.22 | 0.56 | +0.31 (2) | +0.23 (2) | −0.05 (1) | 50.0% | 37.5% | 8 |
| npc:alibi+chronicler+gravedigger+lamplighterx3+magistratex2+nightwatch+rumormonger+seerx3+sighting | 41 | 0.22 | 0.48 | – | – | – | – | – | 9 |
| npc:claimx2+clerk+confessor+lamplighterx2+registrarx2+seer+sighting+surveyor+trace | 56 | 0.22 | 0.63 | +0.10 (1) | – | −0.18 (7) | 100.0% | 66.7% | 3 |
| npc:claim+clerk+confessor+lamplighterx2+registrarx2+seer+sighting+surveyor+trace | 13 | 0.19 | 0.37 | – | – | −0.16 (2) | – | – | 0 |
| npc:chronicler+dowserx3 | 21 | 0.19 | 0.58 | – | +0.21 (2) | −0.12 (2) | 0.0% | 25.0% | 5 |
| player:clerk+context+evening+sighting | 10 | 0.19 | 0.93 | +0.05 (1) | +0.05 (2) | – | 33.3% | 33.3% | 6 |
| npc:archivist+chronicler+dowserx2+refusal | 26 | 0.19 | 0.76 | – | +0.09 (1) | −0.12 (4) | 0.0% | 25.0% | 6 |
| npc:dowserx2+magistrate | 19 | 0.19 | 0.50 | – | +0.09 (1) | −0.10 (3) | 0.0% | 25.0% | 6 |
| player:contextx3+dowser+sighting+trace | 19 | 0.18 | 0.43 | +0.05 (2) | +0.05 (4) | −0.05 (1) | 33.3% | 28.3% | 11 |
| npc:archivist+dowser+registrarx2 | 23 | 0.18 | 0.57 | +0.19 (2) | – | – | 100.0% | 33.3% | 11 |
| npc:archivist+chronicler+trace | 15 | 0.15 | 0.51 | +0.21 (4) | – | −0.23 (2) | 100.0% | 67.5% | 5 |
| player:alibi+contextx2+sighting+trace | 21 | 0.15 | 0.19 | – | – | – | – | – | 0 |
| npc:augurx4 | 10 | 0.15 | 0.22 | – | – | – | – | – | 4 |
| npc:archivist+dowserx3+magistratex2 | 25 | 0.15 | 0.84 | – | +0.25 (6) | – | 0.0% | 0.0% | 5 |
| npc:archivist+dowser | 58 | 0.14 | 1.28 | +0.14 (3) | +0.09 (13) | −0.08 (5) | 18.8% | 27.6% | 20 |
| npc:augurx3+sighting | 15 | 0.14 | 0.49 | +0.09 (3) | +0.30 (1) | −0.08 (2) | 75.0% | 66.7% | 6 |
| player:contextx5+refusal+sighting+trace | 14 | 0.14 | 0.19 | – | – | – | – | – | 0 |
| player:archivist+clerk+contextx3+trace | 21 | 0.14 | 0.34 | +0.13 (5) | +0.11 (2) | – | 71.4% | 39.5% | 1 |
| player:alibi+contextx5+sighting+trace | 15 | 0.13 | 0.17 | – | – | – | – | – | 0 |
| npc:archivist+registrar | 46 | 0.13 | 0.73 | +0.09 (3) | – | −0.07 (10) | 100.0% | 75.0% | 6 |
| player:contextx3+sighting+trace | 18 | 0.13 | 0.17 | – | – | – | – | – | 18 |
| npc:sighting+surveyor | 10 | 0.13 | 0.38 | – | +0.05 (1) | −0.34 (2) | 0.0% | 33.3% | 5 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 1 — seeds 100039 (timeout)
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 308.0 | 615.7 | 1172.7 |

Slowest seeds: 100047 (10 NPCs bot, 1173 s), 100042 (10 NPCs bot, 854 s), 100015 (10 NPCs bot, 743 s), 100028 (10 NPCs bot, 661 s), 100004 (10 NPCs bot, 661 s), 100030 (10 NPCs bot, 616 s), 100013 (10 NPCs bot, 605 s), 100010 (10 NPCs bot, 603 s), 100048 (10 NPCs bot, 590 s), 100001 (10 NPCs bot, 566 s), 100041 (10 NPCs bot, 545 s), 100024 (10 NPCs bot, 495 s), 100009 (10 NPCs bot, 480 s), 100049 (10 NPCs bot, 459 s), 100034 (10 NPCs bot, 443 s), 100037 (10 NPCs bot, 438 s), 100029 (10 NPCs bot, 417 s), 100016 (10 NPCs bot, 405 s), 100036 (10 NPCs bot, 388 s), 100019 (10 NPCs bot, 366 s)

