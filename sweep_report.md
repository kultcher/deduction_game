# Balance sweep report

Records: 49 games, 1 failed, 0 stuck (left out of the rates). Commit(s): `a9276ac21a`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 49 | 59.2% (45.2%–71.8%) | 4.73 | 0.88 | 2.00 | 2.67 | 2.0% | 0.20 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 8.31 | 12.5% | 26.8% | 3.45 | 13.0% | 11.9% | 11.3% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=49)

- The Demon's host was executed.: 29 (59.2%)
- Only two townsfolk remain and the Demon still walks among them.: 14 (28.6%)
- No good soul remains.: 6 (12.2%)
- Demon evidence on the board: 100.0% of games; good win rate 59.2% of 49
- Demon evidence reachable: 75.5% of games; good win rate 54.1% of 37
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
| rumormonger | 32 | 3.8 | 6.2% | 15.6% | 100.0% |
| surveyor | 30 | 3.3 | 10.0% | 16.7% | 96.7% |
| registrar | 27 | 2.9 | 25.9% | 14.8% | 92.6% |
| archivist | 24 | 3.7 | 16.7% | 8.3% | 100.0% |
| clerk | 23 | 3.2 | 17.4% | 8.7% | 91.3% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| dowser | 14 | 7 | 0.0% | 64.3% |
| archivist | 12 | 4 | 0.0% | 66.7% |
| seer | 11 | 2 | 0.0% | 63.6% |
| confessor | 11 | 5 | 0.0% | 72.7% |
| lamplighter | 10 | 7 | 0.0% | 60.0% |
| registrar | 10 | 4 | 0.0% | 80.0% |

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
| No kill night survived since the claim | 5 | 20.0% | – |
| One kill night survived | 13 | 61.5% | 36% |
| Two or more | 7 | 0.0% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 60 | 41 | 68.3% | 65% |
| Mid claim (worth 3) | 106 | 47 | 44.3% | 41% |
| Low claim (worth 2) | 65 | 16 | 24.6% | – |
| Claim worth nothing now (spent, Martyr, ...) | 348 | 49 | 14.1% | – |
| The Warden | 8 | 4 | 50.0% | 22% |
| Never claimed | 298 | 25 | 8.4% | 8% |

- Strong good claimants hanged: 6 of 56 (10.7%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.88 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 20, Minion 18, both 0, neither 5 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 50 (0.22 a day across the town; reference about 0.4). Good askers naming evil: 39 of 44 (88.6%) (reference 81%).
- Lookouts kept by the player (bot cells only): 153; saw someone 90; saw the Demon 44.
- Vouches for a claim: 0.63 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.45 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 4.
- Readings about others doubted: 0.57 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 29.12 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.06 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 15 of 34 (44.1%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=49 games, 1554 good votes)

- Yes: 686 (44.1%). Close: 178 (11.5%). Pivotal: 260 (16.7%); close and pivotal: 33 (2.1%).
- After a case about the nominee that day: 738 votes, 461 (62.5%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 651 | 127 |
| shared_execution_priority | 106 | 25 |
| town_pressure | 104 | 20 |
| player_votes_yes | 52 | 15 |
| prefers_block | 48 | 18 |
| revenant_curse | 37 | 3 |
| self_nomination | 15 | 0 |
| player_votes_no | 12 | 0 |
| gravedigger_wants_hanging | 7 | 1 |
| resentment | 5 | 3 |
| trusts_nominee | 4 | 0 |
| distrusts_nominator | 1 | 1 |
| ill_omened_cost | 1 | 1 |

## Marked watch

- Games with Marked dealt: 10; with an evil Marked claim: 4.
- (a) The real holder was never hanged: 4 of 4 games with an evil Marked claim; 8 of 10 Marked games in all.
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
| veteran | 109 | 0.40 | 1.11 | +0.43 (7) | +0.40 (3) | −0.16 (5) | 70.0% | 47.3% | 68 |
| dowser | 369 | 0.40 | 2.98 | +0.37 (39) | +0.49 (87) | −0.41 (57) | 31.0% | 29.9% | 22 |
| gravedigger | 653 | 0.33 | 3.93 | +0.18 (66) | +0.17 (76) | −0.24 (74) | 46.5% | 46.5% | 267 |
| archivist | 5387 | 0.32 | 2.94 | +0.66 (216) | +0.63 (484) | −0.20 (1059) | 30.9% | 34.7% | 1522 |
| chronicler | 699 | 0.30 | 3.68 | +0.39 (41) | +0.34 (95) | −0.24 (76) | 30.1% | 35.5% | 311 |
| rumormonger | 5708 | 0.29 | 4.61 | +0.17 (1074) | +0.16 (1706) | −0.45 (298) | 38.6% | 37.2% | 1535 |
| magistrate | 579 | 0.26 | 2.17 | +0.38 (36) | +0.21 (101) | −0.54 (57) | 26.3% | 34.3% | 248 |
| secret_claim | 1927 | 0.26 | 5.45 | – | – | −0.14 (297) | – | – | 764 |
| confessor | 1487 | 0.26 | 2.14 | +0.19 (215) | +0.16 (435) | −0.47 (113) | 33.1% | 33.1% | 349 |
| monitor | 515 | 0.26 | 3.97 | +0.12 (60) | +0.17 (97) | −0.22 (55) | 38.2% | 40.4% | 135 |
| augur | 51 | 0.24 | 0.90 | +0.30 (3) | +0.48 (5) | −0.14 (6) | 37.5% | 51.5% | 28 |
| martyr | 548 | 0.24 | 2.09 | – | – | −0.16 (105) | – | – | 210 |
| surveyor | 4581 | 0.24 | 2.51 | +0.26 (527) | +0.22 (880) | −0.20 (581) | 37.5% | 36.2% | 1205 |
| claim | 802 | 0.18 | 4.61 | – | – | −0.17 (31) | – | – | 123 |
| sighting | 64 | 0.16 | 1.12 | +0.20 (9) | +0.19 (9) | −0.14 (8) | 50.0% | 37.0% | 2 |
| nightwatch | 49 | 0.16 | 0.54 | +0.34 (10) | +0.21 (1) | −0.08 (3) | 90.9% | 36.0% | 0 |
| clerk | 3206 | 0.13 | 1.86 | +0.08 (506) | +0.08 (995) | −0.24 (211) | 33.7% | 34.2% | 643 |
| seer | 454 | 0.12 | 0.94 | +0.08 (38) | +0.12 (138) | −0.10 (75) | 21.6% | 33.7% | 54 |
| gift_hint | 394 | 0.11 | 0.41 | +0.07 (90) | +0.06 (138) | – | 39.5% | 40.1% | 114 |
| psychologist | 100 | 0.11 | 0.80 | +0.80 (1) | +0.67 (1) | −0.27 (1) | 50.0% | 28.6% | 2 |
| executor | 55 | 0.08 | 0.09 | – | – | – | – | – | 0 |
| sexton | 4 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| registrar | 56 | 0.08 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| refusal | 1 | 0.56 | 0.56 | – | – | – | – | – | 0 |
| dowser | 361 | 0.39 | 2.98 | +0.37 (39) | +0.47 (85) | −0.40 (55) | 31.5% | 29.9% | 21 |
| veteran | 72 | 0.38 | 1.11 | +0.41 (2) | +0.40 (3) | −0.16 (4) | 40.0% | 46.7% | 49 |
| chronicler | 388 | 0.34 | 3.68 | +0.48 (18) | +0.41 (44) | −0.25 (40) | 29.0% | 34.9% | 198 |
| gravedigger | 487 | 0.33 | 3.93 | +0.19 (51) | +0.18 (62) | −0.24 (45) | 45.1% | 45.1% | 214 |
| archivist | 1914 | 0.32 | 2.94 | +0.61 (63) | +0.58 (130) | −0.20 (313) | 32.6% | 35.0% | 740 |
| monitor | 319 | 0.31 | 3.97 | +0.14 (23) | +0.24 (46) | −0.18 (36) | 33.3% | 34.7% | 84 |
| rumormonger | 1962 | 0.29 | 4.01 | +0.17 (293) | +0.16 (468) | −0.42 (84) | 38.5% | 37.0% | 758 |
| confessor | 962 | 0.26 | 2.14 | +0.19 (133) | +0.17 (285) | −0.45 (75) | 31.8% | 32.6% | 237 |
| secret_claim | 878 | 0.26 | 5.08 | – | – | −0.15 (113) | – | – | 422 |
| magistrate | 448 | 0.26 | 2.17 | +0.56 (19) | +0.21 (69) | −0.37 (43) | 21.6% | 28.2% | 195 |
| martyr | 259 | 0.25 | 1.85 | – | – | −0.17 (42) | – | – | 118 |
| surveyor | 1661 | 0.24 | 2.48 | +0.29 (163) | +0.21 (254) | −0.17 (181) | 39.1% | 36.0% | 591 |
| augur | 51 | 0.24 | 0.90 | +0.30 (3) | +0.48 (5) | −0.14 (6) | 37.5% | 51.5% | 28 |
| claim | 330 | 0.18 | 3.86 | – | – | −0.17 (9) | – | – | 71 |
| sighting | 60 | 0.17 | 1.12 | +0.22 (8) | +0.19 (9) | −0.14 (7) | 47.1% | 37.0% | 2 |
| nightwatch | 49 | 0.16 | 0.54 | +0.34 (10) | +0.21 (1) | −0.08 (3) | 90.9% | 36.0% | 0 |
| clerk | 991 | 0.15 | 1.26 | +0.08 (120) | +0.09 (246) | −0.23 (53) | 32.8% | 32.5% | 305 |
| psychologist | 55 | 0.13 | 0.80 | +0.80 (1) | +0.67 (1) | −0.27 (1) | 50.0% | 28.6% | 2 |
| gift_hint | 114 | 0.12 | 0.41 | +0.07 (19) | +0.07 (33) | – | 36.5% | 38.0% | 46 |
| seer | 344 | 0.12 | 0.94 | +0.08 (28) | +0.11 (97) | −0.10 (59) | 22.4% | 33.0% | 45 |
| executor | 25 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| sexton | 3 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| registrar | 33 | 0.08 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 40.2% / 38.0% (640) | – | 29.8% / 31.4% (121) | – | 29.0% of 186 | 37.5% of 80 | 109 (−0.74) / 31 (+0.40) | 21 (−0.40) / 16 (+1.47) |
| archivist | 53.0% / 40.6% (117) | 0.0% / 33.2% (6) | 1.4% / 25.7% (70) | – | 36.1% of 554 | 32.3% of 303 | 38 (−0.13) / 13 (+0.26) | 17 (−0.08) / 15 (+0.42) |
| surveyor | 49.7% / 40.7% (292) | – | 14.4% / 25.0% (125) | – | 33.6% of 431 | 43.4% of 83 | 110 (−0.07) / 2 (+0.08) | 26 (−0.07) / 1 (+0.52) |
| clerk | 49.4% / 38.5% (180) | 13.8% / 31.2% (65) | 18.2% / 24.2% (121) | – | 13.0% of 77 | 46.5% of 43 | 90 (−0.08) / 11 (+0.30) | 45 (−0.08) / 7 (+0.32) |
| confessor | 46.5% / 39.7% (185) | – | 20.2% / 27.0% (233) | – | 29.7% of 148 | 57.4% of 54 | 34 (−0.12) / 19 (+0.29) | 44 (−0.14) / 8 (+0.36) |
| secret_claim | – | – | – | – | 51.2% of 43 | 29.2% of 312 | 0 / 19 (+0.66) | 0 / 82 (+1.21) |
| gravedigger | 55.3% / 55.3% (85) | – | 14.3% / 14.3% (28) | – | 45.0% of 60 | 36.0% of 50 | 27 (−0.09) / 3 (+3.16) | 15 (−0.07) / 5 (+1.25) |
| magistrate | 48.0% / 26.5% (25) | 31.2% / 35.7% (16) | 4.3% / 26.6% (47) | – | 20.5% of 83 | 50.0% of 48 | 16 (−0.19) / 0 | 15 (−0.08) / 0 |
| chronicler | 31.9% / 36.5% (47) | – | 20.0% / 29.9% (15) | – | 52.4% of 63 | 23.3% of 30 | 18 (−0.43) / 6 (+0.80) | 7 (−0.36) / 4 (+1.18) |
| dowser | 43.6% / 33.3% (55) | – | 21.7% / 27.2% (69) | – | 23.4% of 64 | 29.2% of 137 | 0 / 0 | 13 (−0.07) / 2 (+1.93) |
| seer | 24.8% / 34.4% (113) | – | 0.0% / 20.2% (12) | – | 42.1% of 114 | 28.2% of 39 | 14 (−0.23) / 2 (+0.37) | 0 / 5 (+0.38) |
| claim | – | – | – | – | 36.4% of 22 | 33.3% of 3 | 6 (−0.08) / 165 (+0.21) | 8 (−0.08) / 55 (+0.18) |
| monitor | 33.3% / 39.8% (45) | – | 33.3% / 25.0% (24) | – | 32.1% of 78 | 22.0% of 50 | 13 (−0.95) / 9 (+0.43) | 1 (−1.09) / 15 (+0.85) |
| martyr | – | – | – | – | 37.1% of 97 | – | 3 (−0.08) / 17 (+0.77) | – |
| gift_hint | 44.4% / 46.5% (36) | – | 18.8% / 18.8% (16) | – | – | – | 11 (−0.41) / 0 | 5 (−0.41) / 0 |
| veteran | 40.0% / 46.7% (5) | – | – | – | 33.3% of 12 | – | 6 (−0.77) / 0 | – |
| sighting | 47.1% / 37.0% (17) | – | – | – | 25.0% of 28 | – | 1 (−0.76) / 12 (+0.10) | – |
| psychologist | 50.0% / 28.6% (2) | – | – | – | 20.0% of 5 | – | 35 (−0.08) / 0 | 11 (−0.08) / 0 |
| augur | 42.9% / 55.2% (7) | – | 0.0% / 25.0% (1) | – | 55.6% of 9 | 33.3% of 3 | 1 (−0.64) / 2 (+0.51) | 0 / 0 |
| nightwatch | 90.9% / 36.0% (11) | – | – | – | 14.3% of 21 | 0.0% of 9 | 5 (−0.06) / 0 | 0 / 3 (+0.06) |
| registrar | – | – | – | – | – | – | 25 (−0.08) / 0 | 2 (−0.08) / 0 |
| executor | – | – | – | – | – | – | 24 (−0.08) / 0 | 1 (−0.08) / 0 |
| sexton | – | – | – | – | – | – | 3 (−0.08) / 0 | – |
| refusal | – | – | – | – | – | – | 0 / 1 (+0.56) | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibix2+nightwatchx3+sightingx6+trace | 25 | 1.64 | 5.47 | +0.42 (2) | – | – | 100.0% | 100.0% | 8 |
| core:archivist+claimx2+confessorx2+rumormongerx2 | 18 | 1.63 | 5.58 | – | – | −0.41 (2) | – | – | 5 |
| item:alibix4+lamplighter+nightwatchx2+sightingx5+tracex2 | 27 | 1.63 | 2.83 | – | – | – | – | – | 1 |
| item:alibix5+lamplighter+nightwatchx2+sightingx4+tracex2 | 18 | 1.56 | 2.65 | – | – | – | – | – | 1 |
| core:alibix2+archivist+coverage+dowserx3+gravedigger+martyr+nightwatch+refusalx2+registrarx3+rumormonger+secret_claim+seerx2+sightingx4+surveyor+trace | 17 | 1.53 | 5.46 | – | – | – | – | – | 0 |
| item:alibix5+lamplighter+nightwatchx2+sightingx5+tracex2 | 18 | 1.52 | 2.51 | – | – | – | – | – | 1 |
| item:alibix3+nightwatchx3+sightingx7+trace | 27 | 1.45 | 4.02 | – | – | −0.87 (3) | – | – | 6 |
| core:chronicler+claim+clerk+dowserx4+surveyor | 27 | 1.44 | 4.00 | – | +1.72 (2) | −3.86 (2) | 0.0% | 33.3% | 11 |
| item:alibix4+lamplighterx3+nightwatchx3+sightingx8 | 16 | 1.38 | 4.89 | +0.13 (1) | – | −0.19 (1) | 100.0% | 50.0% | 2 |
| item:alibi+nightwatchx3+sightingx5+trace | 18 | 1.36 | 4.49 | – | – | −0.76 (2) | – | – | 7 |
| item:alibix3+coverage+nightwatchx2+sightingx5+trace | 25 | 1.35 | 4.71 | +0.57 (2) | – | – | 100.0% | 33.3% | 4 |
| item:alibix4+coverage+nightwatchx2+sightingx4+trace | 18 | 1.28 | 4.86 | +1.06 (2) | – | – | 100.0% | 33.3% | 2 |
| item:alibix2+lamplighterx3+nightwatchx3+sightingx3 | 26 | 1.27 | 5.36 | – | +0.42 (3) | −0.44 (6) | 0.0% | 33.3% | 0 |
| item:alibix2+lamplighter+nightwatchx3+refusal+sightingx5+trace | 26 | 1.22 | 3.25 | – | – | −0.15 (3) | – | – | 0 |
| item:alibix5+nightwatchx3+sightingx3+trace | 36 | 1.19 | 3.51 | – | – | −0.88 (4) | – | – | 8 |
| item:alibix2+lamplighterx3+nightwatchx3+sightingx4 | 35 | 1.18 | 4.97 | – | +0.39 (2) | −0.58 (3) | 0.0% | 26.8% | 3 |
| item:alibix3+lamplighterx3+nightwatchx3+sightingx5 | 17 | 1.16 | 5.26 | – | +0.42 (1) | −0.47 (1) | 0.0% | 33.3% | 2 |
| item:alibix4+coverage+nightwatch+refusalx3+sightingx8+trace | 17 | 1.15 | 2.60 | – | – | – | – | – | 4 |
| item:alibix5+nightwatchx2+sightingx4+trace | 18 | 1.14 | 2.77 | – | – | – | – | – | 6 |
| core:alibi+archivist+lamplighterx2+monitor+refusal+rumormonger+sightingx5+surveyor | 17 | 1.12 | 3.46 | +2.02 (2) | – | – | 100.0% | 41.7% | 0 |
| item:alibix2+coverage+nightwatchx2+sightingx4+trace | 18 | 1.10 | 4.30 | +0.75 (2) | +0.12 (2) | −0.50 (2) | 50.0% | 45.0% | 2 |
| item:alibix2+lamplighter+nightwatch+sightingx3 | 18 | 1.02 | 3.57 | – | – | −0.55 (2) | – | – | 0 |
| item:alibix4+lamplighter+nightwatch+sightingx3 | 18 | 0.99 | 2.17 | – | – | −0.56 (2) | – | – | 0 |
| item:dowserx5 | 26 | 0.98 | 2.45 | – | – | −1.09 (3) | – | – | 18 |
| item:alibix2+refusalx3+sightingx9+trace | 27 | 0.97 | 3.17 | – | +0.13 (1) | −0.64 (3) | 0.0% | 50.0% | 6 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:clerk+executorx2+martyr+nightwatch+registrarx5+seerx4+surveyor | 19 | 0.31 | 0.84 | – | – | – | – | – | 6 |
| npc:nightwatchx2+registrar+surveyor | 25 | 0.26 | 1.64 | +0.08 (1) | +0.08 (1) | −0.10 (2) | 50.0% | 33.3% | 9 |
| npc:confessor+executor+nightwatchx3+psychologistx2+registrarx3+rumormonger+seerx3+sighting | 55 | 0.25 | 1.42 | – | +0.10 (5) | – | 0.0% | 0.0% | 7 |
| npc:archivist+chronicler+confessorx3+magistrate | 26 | 0.23 | 1.32 | – | +0.18 (2) | – | 0.0% | 0.0% | 9 |
| npc:archivist+chronicler+gravediggerx2+lamplighterx3+registrarx2+seer | 20 | 0.23 | 1.51 | – | – | – | – | – | 6 |
| npc:archivist+clerk+dowserx2+rumormonger+sighting | 15 | 0.23 | 0.92 | – | – | – | – | – | 9 |
| npc:claimx2+clerk+confessor+lamplighterx2+registrarx2+seer+sighting+surveyor+trace | 56 | 0.22 | 0.66 | +0.10 (1) | – | −0.18 (7) | 100.0% | 66.7% | 3 |
| npc:archivist+clerk+dowser+registrarx2+rumormonger | 49 | 0.22 | 0.88 | +0.29 (13) | +0.07 (3) | – | 81.2% | 58.3% | 5 |
| npc:claim+clerk+confessor+lamplighterx2+registrarx2+seer+sighting+surveyor+trace | 13 | 0.20 | 0.37 | – | – | −0.16 (2) | – | – | 0 |
| npc:archivist+chronicler+rumormonger | 23 | 0.19 | 0.65 | – | +0.13 (2) | – | 0.0% | 0.0% | 9 |
| npc:archivist+lamplighter+magistrate+psychologistx2+registrar | 18 | 0.19 | 0.95 | +0.21 (1) | – | −0.95 (1) | 100.0% | 100.0% | 4 |
| npc:archivist+nightwatchx2+registrarx3+rumormonger | 50 | 0.18 | 0.63 | – | +0.16 (2) | −0.22 (6) | 0.0% | 33.3% | 13 |
| player:contextx4+dowser+locationx2+registrar+trace | 12 | 0.17 | 0.47 | – | – | – | – | – | 5 |
| npc:nightwatch+seerx2 | 12 | 0.16 | 0.29 | – | – | – | – | – | 0 |
| npc:archivist+surveyor | 46 | 0.16 | 0.75 | +0.44 (2) | +0.15 (16) | −0.09 (4) | 11.1% | 16.3% | 7 |
| player:contextx3+refusal+sighting+trace | 18 | 0.15 | 0.20 | – | – | – | – | – | 0 |
| npc:magistratex2+surveyor | 24 | 0.14 | 0.79 | +0.08 (2) | +0.79 (1) | −0.16 (2) | 66.7% | 50.0% | 11 |
| npc:alibi+archivist+gravedigger+locationx2+registrarx2+sighting+surveyor | 22 | 0.14 | 0.26 | – | – | −0.26 (1) | – | – | 6 |
| player:contextx8+sighting+trace | 15 | 0.14 | 0.17 | +0.15 (9) | – | – | 100.0% | 72.8% | 6 |
| player:contextx3+sighting+trace | 18 | 0.14 | 0.18 | – | – | – | – | – | 18 |
| player:contextx2+psychologist+sighting+trace | 34 | 0.12 | 0.28 | +0.17 (9) | +0.08 (1) | – | 90.0% | 28.9% | 8 |
| player:archivist+contextx2+dowser+trace | 30 | 0.12 | 0.36 | +0.10 (10) | +0.07 (1) | −0.07 (2) | 90.9% | 44.5% | 9 |
| npc:magistratex2+registrar+trace | 13 | 0.11 | 0.27 | – | +0.18 (2) | −0.11 (1) | 0.0% | 33.3% | 6 |
| player:archivist+registrar | 14 | 0.11 | 0.20 | +0.15 (7) | – | – | 100.0% | 50.0% | 4 |
| player:contextx4+trace | 16 | 0.10 | 0.14 | – | – | – | – | – | 16 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 1 — seeds 100039 (timeout)
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 366.5 | 811.4 | 1032.1 |

Slowest seeds: 100048 (10 NPCs bot, 1032 s), 100014 (10 NPCs bot, 1008 s), 100040 (10 NPCs bot, 933 s), 100001 (10 NPCs bot, 907 s), 100042 (10 NPCs bot, 902 s), 100041 (10 NPCs bot, 811 s), 100046 (10 NPCs bot, 732 s), 100047 (10 NPCs bot, 728 s), 100031 (10 NPCs bot, 710 s), 100016 (10 NPCs bot, 672 s), 100035 (10 NPCs bot, 629 s), 100044 (10 NPCs bot, 628 s), 100024 (10 NPCs bot, 624 s), 100013 (10 NPCs bot, 613 s), 100004 (10 NPCs bot, 574 s), 100028 (10 NPCs bot, 541 s), 100015 (10 NPCs bot, 525 s), 100032 (10 NPCs bot, 522 s), 100009 (10 NPCs bot, 490 s), 100010 (10 NPCs bot, 485 s)

