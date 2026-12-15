# Balance sweep report

Records: 49 games, 1 failed, 0 stuck (left out of the rates). Commit(s): `139547b86a`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 49 | 61.2% (47.2%–73.6%) | 4.33 | 0.78 | 1.84 | 2.44 | 2.0% | 0.12 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 8.80 | 10.7% | 26.0% | 3.59 | 11.4% | 10.9% | 9.7% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=49)

- The Demon's host was executed.: 30 (61.2%)
- Only two townsfolk remain and the Demon still walks among them.: 14 (28.6%)
- No good soul remains.: 5 (10.2%)
- Demon evidence on the board: 100.0% of games; good win rate 61.2% of 49
- Demon evidence reachable: 71.4% of games; good win rate 65.7% of 35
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
| rumormonger | 32 | 3.9 | 6.2% | 25.0% | 100.0% |
| surveyor | 30 | 3.6 | 10.0% | 16.7% | 93.3% |
| registrar | 27 | 2.4 | 25.9% | 11.1% | 85.2% |
| archivist | 24 | 3.0 | 16.7% | 4.2% | 91.7% |
| clerk | 23 | 3.5 | 4.3% | 17.4% | 100.0% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| dowser | 14 | 7 | 0.0% | 64.3% |
| archivist | 13 | 4 | 0.0% | 53.8% |
| confessor | 11 | 5 | 0.0% | 54.5% |
| seer | 10 | 2 | 0.0% | 80.0% |
| registrar | 10 | 4 | 0.0% | 70.0% |
| lamplighter | 10 | 7 | 0.0% | 40.0% |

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
| No kill night survived since the claim | 3 | 33.3% | – |
| One kill night survived | 15 | 46.7% | 36% |
| Two or more | 5 | 60.0% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 56 | 36 | 64.3% | 65% |
| Mid claim (worth 3) | 86 | 42 | 48.8% | 41% |
| Low claim (worth 2) | 50 | 16 | 32.0% | – |
| Claim worth nothing now (spent, Martyr, ...) | 307 | 37 | 12.1% | – |
| The Warden | 6 | 5 | 83.3% | 22% |
| Never claimed | 304 | 26 | 8.6% | 8% |

- Strong good claimants hanged: 6 of 54 (11.1%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.78 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 11, Minion 18, both 0, neither 9 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 38 (0.18 a day across the town; reference about 0.4). Good askers naming evil: 24 of 28 (85.7%) (reference 81%).
- Lookouts kept by the player (bot cells only): 130; saw someone 84; saw the Demon 40.
- Vouches for a claim: 0.43 a game; window alibis for the nominee: 0.02 a game; other exonerations: 0.45 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 5.
- Readings about others doubted: 0.80 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 28.22 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.10 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 15 of 34 (44.1%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=49 games, 1697 good votes)

- Yes: 755 (44.5%). Close: 188 (11.1%). Pivotal: 323 (19.0%); close and pivotal: 33 (1.9%).
- After a case about the nominee that day: 699 votes, 445 (63.7%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 663 | 134 |
| shared_execution_priority | 101 | 14 |
| town_pressure | 84 | 19 |
| prefers_block | 53 | 25 |
| player_votes_yes | 48 | 8 |
| revenant_curse | 43 | 4 |
| self_nomination | 22 | 0 |
| player_votes_no | 18 | 5 |
| trusts_nominee | 6 | 2 |
| gravedigger_wants_hanging | 5 | 0 |
| resentment | 4 | 0 |
| ill_omened_cost | 3 | 3 |
| distrusts_nominator | 1 | 1 |

## Marked watch

- Games with Marked dealt: 10; with an evil Marked claim: 3.
- (a) The real holder was never hanged: 3 of 3 games with an evil Marked claim; 10 of 10 Marked games in all.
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
| dowser | 411 | 0.38 | 3.11 | +0.37 (50) | +0.42 (86) | −0.38 (60) | 36.8% | 30.8% | 29 |
| monitor | 167 | 0.35 | 2.13 | +0.17 (3) | +0.57 (17) | −0.15 (23) | 15.0% | 30.6% | 51 |
| augur | 18 | 0.33 | 0.75 | – | +0.42 (2) | −0.21 (1) | 0.0% | 12.5% | 12 |
| gravedigger | 677 | 0.29 | 3.19 | +0.13 (63) | +0.13 (141) | −0.21 (29) | 30.9% | 30.4% | 276 |
| secret_claim | 2570 | 0.29 | 5.57 | – | – | −0.16 (454) | – | – | 784 |
| archivist | 4693 | 0.28 | 2.71 | +0.61 (181) | +0.57 (491) | −0.18 (930) | 26.9% | 33.9% | 1220 |
| chronicler | 636 | 0.27 | 3.70 | +0.32 (57) | +0.24 (70) | −0.18 (41) | 44.9% | 40.8% | 293 |
| rumormonger | 5187 | 0.24 | 4.61 | +0.13 (1029) | +0.13 (1549) | −0.37 (244) | 39.9% | 37.5% | 1350 |
| martyr | 361 | 0.23 | 2.13 | – | – | −0.15 (74) | – | – | 148 |
| magistrate | 313 | 0.23 | 2.28 | +0.51 (14) | +0.20 (32) | −0.21 (27) | 30.4% | 30.3% | 133 |
| confessor | 1120 | 0.21 | 1.96 | +0.14 (170) | +0.13 (406) | −0.58 (59) | 29.5% | 31.1% | 265 |
| surveyor | 4029 | 0.20 | 2.98 | +0.22 (476) | +0.19 (804) | −0.17 (572) | 37.2% | 36.7% | 986 |
| nightwatch | 29 | 0.19 | 0.43 | +0.28 (10) | +0.34 (1) | −0.14 (1) | 90.9% | 36.0% | 0 |
| veteran | 13 | 0.16 | 0.30 | +0.18 (2) | – | – | 100.0% | 75.0% | 9 |
| claim | 556 | 0.15 | 4.61 | – | – | −0.20 (12) | – | – | 33 |
| trace | 3 | 0.13 | 0.21 | +0.07 (1) | +0.16 (2) | – | 33.3% | 37.5% | 0 |
| sighting | 38 | 0.13 | 0.94 | +0.30 (4) | +0.07 (2) | −0.11 (5) | 66.7% | 40.1% | 2 |
| gift_hint | 417 | 0.12 | 0.41 | +0.06 (105) | +0.06 (174) | – | 37.6% | 36.4% | 46 |
| clerk | 2634 | 0.12 | 1.34 | +0.07 (340) | +0.07 (743) | −0.20 (207) | 31.4% | 31.7% | 512 |
| psychologist | 119 | 0.10 | 0.56 | +0.34 (6) | +0.28 (5) | – | 54.5% | 19.4% | 15 |
| seer | 330 | 0.10 | 0.47 | +0.08 (25) | +0.10 (98) | −0.09 (59) | 20.3% | 33.6% | 33 |
| registrar | 98 | 0.07 | 0.41 | – | – | −0.06 (1) | – | – | 2 |
| executor | 53 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| refusal | 1 | 0.56 | 0.56 | – | – | – | – | – | 0 |
| dowser | 411 | 0.38 | 3.11 | +0.37 (50) | +0.42 (86) | −0.38 (60) | 36.8% | 30.8% | 29 |
| augur | 9 | 0.37 | 0.75 | – | +0.45 (1) | – | 0.0% | 0.0% | 7 |
| monitor | 163 | 0.36 | 2.13 | +0.17 (3) | +0.57 (17) | −0.15 (23) | 15.0% | 30.6% | 47 |
| gravedigger | 477 | 0.30 | 3.19 | +0.14 (40) | +0.14 (103) | −0.25 (15) | 28.0% | 27.5% | 204 |
| chronicler | 349 | 0.29 | 3.70 | +0.31 (24) | +0.29 (31) | −0.18 (23) | 43.6% | 40.2% | 178 |
| archivist | 1872 | 0.27 | 2.65 | +0.57 (52) | +0.55 (174) | −0.18 (326) | 23.0% | 32.3% | 642 |
| rumormonger | 1950 | 0.25 | 4.32 | +0.15 (301) | +0.13 (472) | −0.33 (78) | 38.9% | 36.5% | 719 |
| secret_claim | 1145 | 0.25 | 5.16 | – | – | −0.14 (159) | – | – | 454 |
| martyr | 198 | 0.23 | 2.13 | – | – | −0.16 (36) | – | – | 96 |
| magistrate | 313 | 0.23 | 2.28 | +0.51 (14) | +0.20 (32) | −0.21 (27) | 30.4% | 30.3% | 133 |
| confessor | 838 | 0.21 | 1.96 | +0.14 (122) | +0.13 (293) | −0.56 (42) | 29.4% | 30.2% | 206 |
| surveyor | 1516 | 0.21 | 2.46 | +0.22 (150) | +0.17 (281) | −0.17 (178) | 34.8% | 35.2% | 515 |
| nightwatch | 29 | 0.19 | 0.43 | +0.28 (10) | +0.34 (1) | −0.14 (1) | 90.9% | 36.0% | 0 |
| veteran | 13 | 0.16 | 0.30 | +0.18 (2) | – | – | 100.0% | 75.0% | 9 |
| claim | 242 | 0.16 | 3.80 | – | – | −0.20 (7) | – | – | 22 |
| trace | 3 | 0.13 | 0.21 | +0.07 (1) | +0.16 (2) | – | 33.3% | 37.5% | 0 |
| sighting | 38 | 0.13 | 0.94 | +0.30 (4) | +0.07 (2) | −0.11 (5) | 66.7% | 40.1% | 2 |
| gift_hint | 132 | 0.13 | 0.41 | +0.06 (30) | +0.05 (44) | – | 40.5% | 40.6% | 23 |
| clerk | 841 | 0.12 | 1.11 | +0.07 (85) | +0.07 (207) | −0.21 (51) | 29.1% | 29.3% | 258 |
| psychologist | 84 | 0.12 | 0.56 | +0.34 (6) | +0.28 (5) | – | 54.5% | 19.4% | 15 |
| seer | 206 | 0.10 | 0.46 | +0.09 (16) | +0.10 (56) | −0.09 (36) | 22.2% | 32.4% | 26 |
| registrar | 55 | 0.08 | 0.41 | – | – | −0.06 (1) | – | – | 2 |
| executor | 21 | 0.06 | 0.07 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 41.5% / 39.2% (641) | – | 26.5% / 23.1% (132) | – | 29.3% of 232 | 16.4% of 61 | 100 (−0.72) / 33 (+0.39) | 15 (−0.30) / 17 (+0.69) |
| archivist | 40.6% / 38.2% (128) | 0.0% / 33.2% (6) | 0.0% / 24.0% (92) | – | 35.6% of 551 | 34.1% of 337 | 41 (−0.18) / 11 (+0.26) | 16 (−0.07) / 7 (+0.25) |
| surveyor | 41.8% / 37.1% (311) | – | 16.7% / 30.3% (120) | – | 33.4% of 395 | 52.3% of 88 | 69 (−0.07) / 4 (+0.06) | 14 (−0.07) / 0 |
| secret_claim | – | – | – | – | 51.4% of 37 | 26.7% of 525 | 0 / 9 (+0.56) | 0 / 120 (+1.15) |
| clerk | 47.4% / 36.4% (137) | 5.8% / 30.1% (52) | 16.5% / 19.5% (103) | – | 3.3% of 61 | 37.0% of 46 | 72 (−0.06) / 8 (+0.19) | 33 (−0.06) / 8 (+0.33) |
| confessor | 43.5% / 37.6% (154) | – | 21.1% / 25.8% (261) | – | 16.4% of 73 | 45.5% of 66 | 20 (−0.17) / 6 (+0.19) | 42 (−0.12) / 10 (+0.91) |
| gravedigger | 36.2% / 35.5% (94) | – | 12.2% / 12.2% (49) | – | 20.0% of 25 | 19.2% of 52 | 22 (−0.30) / 5 (+2.99) | 22 (−0.11) / 4 (+1.07) |
| dowser | 50.7% / 34.3% (69) | – | 22.4% / 27.1% (67) | – | 22.1% of 95 | 29.8% of 131 | 6 (−0.52) / 0 | 13 (−0.07) / 1 (+1.90) |
| chronicler | 51.2% / 45.6% (43) | – | 16.7% / 20.8% (12) | – | 27.9% of 43 | 27.5% of 40 | 18 (−0.45) / 4 (+0.58) | 6 (−0.13) / 5 (+0.61) |
| magistrate | 52.4% / 22.9% (21) | 28.6% / 46.4% (7) | 5.6% / 32.7% (18) | – | 16.1% of 87 | 42.9% of 21 | 15 (−0.23) / 0 | 4 (−0.07) / 0 |
| claim | – | – | – | – | 71.4% of 7 | 28.6% of 7 | 2 (−0.06) / 152 (+0.14) | 3 (−0.08) / 49 (+0.19) |
| seer | 26.7% / 34.9% (60) | – | 0.0% / 20.2% (12) | – | 41.4% of 87 | – | 11 (−0.15) / 7 (+0.14) | 0 / 3 (+0.10) |
| martyr | – | – | – | – | 42.9% of 35 | – | 3 (−0.06) / 11 (+0.81) | – |
| monitor | 15.0% / 30.6% (20) | – | – | – | 31.1% of 74 | 0.0% of 5 | 11 (−1.35) / 0 | 0 / 6 (+0.15) |
| gift_hint | 50.0% / 49.1% (46) | – | 25.0% / 26.8% (28) | – | – | – | 16 (−0.32) / 0 | 19 (−0.31) / 0 |
| psychologist | 54.5% / 19.4% (11) | – | – | – | 0.0% of 17 | – | 31 (−0.09) / 0 | 10 (−0.07) / 0 |
| registrar | – | – | – | – | – | 9.1% of 11 | 29 (−0.06) / 0 | 7 (−0.07) / 1 (+0.41) |
| sighting | 66.7% / 40.1% (6) | – | – | – | 27.8% of 18 | – | 0 / 12 (+0.09) | – |
| nightwatch | 90.9% / 36.0% (11) | – | – | – | 6.2% of 16 | – | 2 (−0.06) / 0 | – |
| executor | – | – | – | – | – | – | 14 (−0.06) / 0 | 7 (−0.06) / 0 |
| veteran | 100.0% / 75.0% (2) | – | – | – | 0.0% of 1 | – | 1 (−0.14) / 0 | – |
| augur | 0.0% / 0.0% (1) | – | – | – | 0.0% of 1 | – | 0 / 0 | – |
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
| item:alibix2+lamplighterx2+nightwatchx3+sightingx7 | 18 | 1.27 | 4.29 | – | +0.35 (2) | – | 0.0% | 0.0% | 0 |
| item:alibix2+nightwatchx2+sightingx5+trace | 27 | 1.27 | 2.89 | +0.62 (3) | – | – | 100.0% | 58.3% | 8 |
| item:alibix3+lamplighterx2+nightwatchx4+sightingx9 | 17 | 1.19 | 4.25 | – | +0.29 (1) | – | 0.0% | 0.0% | 2 |
| item:alibix7+sightingx10+trace | 17 | 1.16 | 2.77 | – | – | – | – | – | 2 |
| item:alibix3+nightwatchx2+sightingx4+trace | 18 | 1.16 | 3.99 | – | – | −0.50 (2) | – | – | 2 |
| item:magistratex5 | 16 | 1.13 | 3.21 | +0.89 (1) | +1.08 (1) | – | 50.0% | 50.0% | 12 |
| core:chronicler+dowserx3+gravedigger+rumormonger+secret_claimx2 | 30 | 1.13 | 4.87 | +0.76 (4) | +0.23 (2) | – | 66.7% | 41.7% | 7 |
| item:alibix2+nightwatchx2+sightingx3+trace | 17 | 1.05 | 4.32 | +0.86 (1) | – | −0.49 (1) | 100.0% | 33.3% | 2 |
| item:alibix4+lamplighterx2+nightwatchx3+sightingx5+trace | 16 | 1.04 | 2.37 | +0.38 (1) | +0.43 (1) | −0.42 (1) | 50.0% | 33.3% | 2 |
| item:alibix2+lamplighter+nightwatch+sightingx3 | 18 | 1.02 | 3.57 | – | – | −0.54 (2) | – | – | 0 |
| item:alibix3+nightwatchx2+sightingx3+trace | 72 | 1.00 | 3.84 | – | – | −0.43 (8) | – | – | 12 |
| core:alibix2+archivist+chronicler+clerk+dowserx4+nightwatchx2+registrarx4+rumormonger+sightingx5+surveyor+trace | 17 | 1.00 | 2.10 | – | – | – | – | – | 4 |
| item:alibix4+lamplighter+nightwatch+sightingx3 | 18 | 0.99 | 2.19 | – | – | −0.56 (2) | – | – | 0 |
| item:alibix3+nightwatchx3+sightingx5+trace | 17 | 0.99 | 4.35 | +0.12 (1) | +0.14 (1) | −0.38 (1) | 50.0% | 50.0% | 3 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:archivist+dowserx3+rumormongerx2 | 15 | 0.35 | 1.55 | – | – | – | – | – | 4 |
| npc:claimx2+clerk+confessor+lamplighterx2+registrarx2+seer+sighting+surveyor+trace | 53 | 0.32 | 1.58 | +0.25 (2) | – | −0.19 (9) | 100.0% | 83.3% | 3 |
| npc:archivist+chronicler+clerk+dowser | 17 | 0.25 | 1.19 | – | +0.29 (2) | – | 0.0% | 0.0% | 5 |
| npc:archivist+chronicler+clerk | 22 | 0.23 | 0.96 | – | +0.12 (4) | −0.11 (2) | 0.0% | 20.0% | 2 |
| npc:dowser+magistrate | 20 | 0.22 | 0.58 | +0.33 (2) | +0.23 (2) | −0.05 (1) | 50.0% | 37.5% | 9 |
| npc:chronicler+dowserx3 | 24 | 0.20 | 0.62 | – | +0.21 (2) | −0.14 (2) | 0.0% | 25.0% | 7 |
| player:clerk+context+evening+sighting | 10 | 0.19 | 0.93 | +0.05 (1) | +0.05 (2) | – | 33.3% | 33.3% | 6 |
| npc:archivist+chronicler+dowserx2+refusal | 26 | 0.19 | 0.76 | – | +0.09 (1) | −0.12 (4) | 0.0% | 25.0% | 6 |
| npc:dowserx2+magistrate | 19 | 0.19 | 0.50 | – | +0.09 (1) | −0.10 (3) | 0.0% | 25.0% | 6 |
| npc:archivist+dowser+registrarx2 | 23 | 0.18 | 0.58 | +0.19 (2) | – | – | 100.0% | 33.3% | 11 |
| player:contextx3+dowser+sighting+trace | 20 | 0.18 | 0.43 | +0.05 (2) | +0.05 (4) | −0.05 (1) | 33.3% | 28.3% | 12 |
| npc:archivist+chronicler+trace | 15 | 0.15 | 0.51 | +0.21 (4) | – | −0.23 (2) | 100.0% | 67.5% | 5 |
| npc:chronicler+gravedigger+lamplighterx3+magistratex2+nightwatchx2+rumormonger+seerx3+sighting | 34 | 0.15 | 0.30 | – | – | – | – | – | 8 |
| player:alibi+contextx2+sighting+trace | 21 | 0.15 | 0.19 | – | – | – | – | – | 0 |
| player:archivist+contextx2+dowser | 10 | 0.15 | 0.41 | – | +0.08 (2) | −0.09 (1) | 0.0% | 33.3% | 5 |
| npc:archivist+dowserx3+magistratex2 | 25 | 0.15 | 0.84 | – | +0.25 (6) | – | 0.0% | 0.0% | 5 |
| npc:archivist+dowser | 74 | 0.14 | 1.28 | +0.11 (5) | +0.09 (14) | −0.07 (6) | 26.3% | 33.8% | 27 |
| npc:archivist+registrar | 43 | 0.14 | 0.73 | +0.07 (1) | – | −0.08 (11) | 100.0% | 100.0% | 6 |
| npc:augurx4+location+refusal+sighting+surveyor | 10 | 0.14 | 0.24 | – | – | – | – | – | 7 |
| npc:archivist+registrarx2+seerx3 | 11 | 0.14 | 0.30 | – | – | −0.11 (4) | – | – | 1 |
| player:archivist+clerk+contextx3+trace | 21 | 0.14 | 0.34 | +0.13 (5) | +0.11 (2) | – | 71.4% | 39.5% | 1 |
| player:alibi+contextx5+sighting+trace | 15 | 0.13 | 0.17 | – | – | – | – | – | 0 |
| player:contextx3+sighting+trace | 18 | 0.13 | 0.17 | – | – | – | – | – | 18 |
| npc:sighting+surveyor | 10 | 0.13 | 0.38 | – | +0.05 (1) | −0.34 (2) | 0.0% | 33.3% | 5 |
| player:contextx4+sighting+trace | 14 | 0.13 | 0.17 | +0.06 (2) | – | – | 100.0% | 50.0% | 12 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 1 — seeds 100039 (timeout)
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 346.9 | 811.3 | 1150.3 |

Slowest seeds: 100004 (10 NPCs bot, 1150 s), 100010 (10 NPCs bot, 1002 s), 100028 (10 NPCs bot, 840 s), 100036 (10 NPCs bot, 833 s), 100047 (10 NPCs bot, 816 s), 100015 (10 NPCs bot, 811 s), 100042 (10 NPCs bot, 808 s), 100001 (10 NPCs bot, 786 s), 100041 (10 NPCs bot, 734 s), 100030 (10 NPCs bot, 718 s), 100013 (10 NPCs bot, 648 s), 100048 (10 NPCs bot, 607 s), 100024 (10 NPCs bot, 553 s), 100034 (10 NPCs bot, 550 s), 100016 (10 NPCs bot, 545 s), 100029 (10 NPCs bot, 511 s), 100009 (10 NPCs bot, 476 s), 100037 (10 NPCs bot, 472 s), 100049 (10 NPCs bot, 455 s), 100035 (10 NPCs bot, 448 s)

