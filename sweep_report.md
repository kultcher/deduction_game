# Balance sweep report

Records: 49 games, 1 failed, 0 stuck (left out of the rates). Commit(s): `f20d9a3bd2`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 49 | 59.2% (45.2%–71.8%) | 4.33 | 0.84 | 1.82 | 2.47 | 2.0% | 0.12 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 8.67 | 11.3% | 24.5% | 3.55 | 13.2% | 12.5% | 10.6% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=49)

- The Demon's host was executed.: 29 (59.2%)
- Only two townsfolk remain and the Demon still walks among them.: 15 (30.6%)
- No good soul remains.: 5 (10.2%)
- Demon evidence on the board: 100.0% of games; good win rate 59.2% of 49
- Demon evidence reachable: 69.4% of games; good win rate 64.7% of 34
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
| rumormonger | 32 | 3.8 | 6.2% | 25.0% | 96.9% |
| surveyor | 30 | 3.6 | 10.0% | 16.7% | 93.3% |
| registrar | 27 | 2.4 | 33.3% | 14.8% | 85.2% |
| archivist | 24 | 3.1 | 20.8% | 8.3% | 91.7% |
| clerk | 23 | 3.5 | 4.3% | 17.4% | 100.0% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| dowser | 14 | 7 | 0.0% | 64.3% |
| archivist | 13 | 4 | 0.0% | 53.8% |
| confessor | 11 | 5 | 0.0% | 54.5% |
| seer | 10 | 2 | 0.0% | 70.0% |
| lamplighter | 10 | 7 | 0.0% | 40.0% |
| registrar | 10 | 4 | 0.0% | 70.0% |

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
| One kill night survived | 16 | 50.0% | 36% |
| Two or more | 5 | 60.0% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 57 | 36 | 63.2% | 65% |
| Mid claim (worth 3) | 87 | 40 | 46.0% | 41% |
| Low claim (worth 2) | 47 | 14 | 29.8% | – |
| Claim worth nothing now (spent, Martyr, ...) | 309 | 40 | 12.9% | – |
| The Warden | 8 | 6 | 75.0% | 22% |
| Never claimed | 304 | 28 | 9.2% | 8% |

- Strong good claimants hanged: 7 of 55 (12.7%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.84 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 11, Minion 21, both 0, neither 9 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 34 (0.16 a day across the town; reference about 0.4). Good askers naming evil: 20 of 24 (83.3%) (reference 81%).
- Lookouts kept by the player (bot cells only): 130; saw someone 80; saw the Demon 38.
- Vouches for a claim: 0.39 a game; window alibis for the nominee: 0.02 a game; other exonerations: 0.41 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 3.
- Readings about others doubted: 0.82 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 28.27 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.08 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 15 of 34 (44.1%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=49 games, 1672 good votes)

- Yes: 767 (45.9%). Close: 189 (11.3%). Pivotal: 337 (20.2%); close and pivotal: 36 (2.2%).
- After a case about the nominee that day: 703 votes, 451 (64.2%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 677 | 150 |
| shared_execution_priority | 102 | 17 |
| town_pressure | 82 | 22 |
| prefers_block | 52 | 25 |
| player_votes_yes | 50 | 11 |
| revenant_curse | 42 | 4 |
| self_nomination | 20 | 0 |
| player_votes_no | 16 | 3 |
| trusts_nominee | 9 | 2 |
| gravedigger_wants_hanging | 4 | 0 |
| ill_omened_cost | 3 | 3 |
| resentment | 2 | 0 |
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
| dowser | 411 | 0.38 | 3.11 | +0.37 (50) | +0.42 (86) | −0.39 (60) | 36.8% | 30.8% | 29 |
| monitor | 167 | 0.35 | 2.13 | +0.17 (3) | +0.57 (17) | −0.15 (23) | 15.0% | 30.6% | 51 |
| augur | 18 | 0.33 | 0.75 | – | +0.42 (2) | −0.21 (1) | 0.0% | 12.5% | 12 |
| secret_claim | 2479 | 0.29 | 5.57 | – | – | −0.16 (449) | – | – | 741 |
| gravedigger | 688 | 0.28 | 3.20 | +0.13 (72) | +0.13 (138) | −0.21 (30) | 34.3% | 33.8% | 276 |
| archivist | 4656 | 0.28 | 2.71 | +0.59 (197) | +0.59 (469) | −0.18 (914) | 29.6% | 34.2% | 1216 |
| chronicler | 587 | 0.24 | 2.31 | +0.33 (52) | +0.20 (63) | −0.16 (35) | 45.2% | 38.5% | 273 |
| rumormonger | 5092 | 0.24 | 4.61 | +0.14 (1013) | +0.13 (1510) | −0.37 (238) | 40.2% | 37.7% | 1336 |
| magistrate | 313 | 0.23 | 2.28 | +0.51 (14) | +0.20 (32) | −0.21 (27) | 30.4% | 30.3% | 133 |
| martyr | 485 | 0.22 | 1.93 | – | – | −0.15 (99) | – | – | 190 |
| confessor | 910 | 0.21 | 1.77 | +0.14 (130) | +0.13 (336) | −0.55 (55) | 27.9% | 30.2% | 209 |
| surveyor | 3999 | 0.20 | 2.98 | +0.22 (477) | +0.19 (804) | −0.17 (557) | 37.2% | 36.5% | 971 |
| nightwatch | 29 | 0.19 | 0.43 | +0.28 (10) | +0.34 (1) | −0.14 (1) | 90.9% | 36.0% | 0 |
| veteran | 13 | 0.16 | 0.30 | +0.18 (2) | – | – | 100.0% | 75.0% | 9 |
| claim | 543 | 0.15 | 4.61 | – | – | −0.20 (12) | – | – | 33 |
| trace | 3 | 0.13 | 0.21 | +0.07 (1) | +0.16 (2) | – | 33.3% | 37.5% | 0 |
| sighting | 41 | 0.13 | 0.94 | +0.30 (4) | +0.07 (2) | −0.11 (5) | 66.7% | 40.1% | 2 |
| gift_hint | 401 | 0.12 | 0.41 | +0.06 (97) | +0.06 (168) | – | 36.6% | 36.1% | 45 |
| clerk | 2625 | 0.12 | 1.34 | +0.07 (330) | +0.07 (743) | −0.20 (215) | 30.8% | 31.8% | 503 |
| psychologist | 119 | 0.10 | 0.56 | +0.34 (6) | +0.28 (5) | – | 54.5% | 19.4% | 15 |
| seer | 330 | 0.10 | 0.47 | +0.08 (25) | +0.10 (98) | −0.09 (59) | 20.3% | 33.6% | 33 |
| registrar | 84 | 0.07 | 0.41 | – | – | −0.06 (1) | – | – | 2 |
| executor | 52 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| refusal | 1 | 0.56 | 0.56 | – | – | – | – | – | 0 |
| dowser | 411 | 0.38 | 3.11 | +0.37 (50) | +0.42 (86) | −0.39 (60) | 36.8% | 30.8% | 29 |
| augur | 9 | 0.37 | 0.75 | – | +0.45 (1) | – | 0.0% | 0.0% | 7 |
| monitor | 163 | 0.36 | 2.13 | +0.17 (3) | +0.57 (17) | −0.15 (23) | 15.0% | 30.6% | 47 |
| gravedigger | 477 | 0.30 | 3.20 | +0.15 (45) | +0.14 (99) | −0.24 (15) | 31.2% | 30.8% | 205 |
| archivist | 1878 | 0.28 | 2.65 | +0.57 (57) | +0.58 (168) | −0.18 (323) | 25.3% | 32.0% | 641 |
| secret_claim | 1077 | 0.25 | 5.16 | – | – | −0.14 (160) | – | – | 416 |
| rumormonger | 1915 | 0.25 | 4.34 | +0.15 (297) | +0.13 (452) | −0.33 (74) | 39.7% | 36.7% | 715 |
| chronicler | 344 | 0.24 | 2.31 | +0.31 (24) | +0.23 (29) | −0.17 (22) | 45.3% | 40.3% | 177 |
| magistrate | 313 | 0.23 | 2.28 | +0.51 (14) | +0.20 (32) | −0.21 (27) | 30.4% | 30.3% | 133 |
| martyr | 270 | 0.21 | 1.79 | – | – | −0.14 (49) | – | – | 120 |
| confessor | 703 | 0.21 | 1.77 | +0.15 (96) | +0.14 (252) | −0.52 (44) | 27.6% | 29.1% | 166 |
| surveyor | 1545 | 0.20 | 2.46 | +0.22 (156) | +0.17 (285) | −0.17 (176) | 35.4% | 35.0% | 518 |
| nightwatch | 29 | 0.19 | 0.43 | +0.28 (10) | +0.34 (1) | −0.14 (1) | 90.9% | 36.0% | 0 |
| veteran | 13 | 0.16 | 0.30 | +0.18 (2) | – | – | 100.0% | 75.0% | 9 |
| claim | 242 | 0.16 | 3.81 | – | – | −0.20 (7) | – | – | 22 |
| gift_hint | 121 | 0.13 | 0.41 | +0.06 (25) | +0.05 (39) | – | 39.1% | 40.7% | 22 |
| trace | 3 | 0.13 | 0.21 | +0.07 (1) | +0.16 (2) | – | 33.3% | 37.5% | 0 |
| sighting | 41 | 0.13 | 0.94 | +0.30 (4) | +0.07 (2) | −0.11 (5) | 66.7% | 40.1% | 2 |
| clerk | 788 | 0.12 | 1.11 | +0.07 (73) | +0.07 (183) | −0.22 (53) | 28.5% | 29.7% | 244 |
| psychologist | 84 | 0.12 | 0.56 | +0.34 (6) | +0.28 (5) | – | 54.5% | 19.4% | 15 |
| seer | 206 | 0.10 | 0.46 | +0.09 (16) | +0.10 (56) | −0.09 (36) | 22.2% | 32.4% | 26 |
| registrar | 52 | 0.08 | 0.41 | – | – | −0.06 (1) | – | – | 2 |
| executor | 23 | 0.06 | 0.07 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 42.9% / 39.9% (611) | – | 25.4% / 22.1% (138) | – | 28.3% of 226 | 15.4% of 65 | 94 (−0.73) / 33 (+0.40) | 13 (−0.33) / 20 (+0.60) |
| archivist | 43.2% / 37.6% (132) | 0.0% / 42.5% (5) | 0.0% / 23.0% (88) | – | 34.5% of 557 | 32.9% of 346 | 41 (−0.18) / 11 (+0.29) | 18 (−0.07) / 7 (+0.25) |
| surveyor | 42.4% / 36.8% (321) | – | 16.7% / 30.3% (120) | – | 31.7% of 410 | 52.3% of 88 | 70 (−0.06) / 4 (+0.06) | 14 (−0.07) / 0 |
| secret_claim | – | – | – | – | 51.4% of 37 | 28.0% of 503 | 0 / 9 (+0.56) | 0 / 112 (+1.20) |
| clerk | 48.4% / 36.4% (122) | 5.8% / 30.1% (52) | 13.4% / 19.3% (82) | – | 0.0% of 54 | 43.8% of 48 | 72 (−0.06) / 8 (+0.19) | 35 (−0.06) / 8 (+0.33) |
| confessor | 43.1% / 36.9% (102) | – | 21.1% / 25.9% (246) | – | 26.0% of 73 | 52.1% of 48 | 8 (−0.17) / 13 (+0.18) | 41 (−0.13) / 6 (+0.33) |
| gravedigger | 41.1% / 40.4% (95) | – | 12.2% / 12.2% (49) | – | 20.0% of 25 | 20.0% of 50 | 22 (−0.30) / 5 (+2.98) | 21 (−0.12) / 5 (+0.87) |
| dowser | 50.7% / 34.3% (69) | – | 22.4% / 27.1% (67) | – | 22.1% of 95 | 29.8% of 131 | 6 (−0.52) / 0 | 13 (−0.07) / 1 (+1.90) |
| chronicler | 53.7% / 46.1% (41) | – | 16.7% / 20.8% (12) | – | 26.2% of 42 | 27.5% of 40 | 17 (−0.38) / 4 (+0.58) | 6 (−0.13) / 5 (+0.61) |
| magistrate | 52.4% / 22.9% (21) | 28.6% / 46.4% (7) | 5.6% / 32.7% (18) | – | 16.1% of 87 | 42.9% of 21 | 15 (−0.23) / 0 | 4 (−0.07) / 0 |
| martyr | – | – | – | – | 36.8% of 76 | – | 3 (−0.06) / 18 (+0.67) | – |
| claim | – | – | – | – | 71.4% of 7 | 28.6% of 7 | 3 (−0.07) / 150 (+0.14) | 3 (−0.08) / 50 (+0.19) |
| seer | 26.7% / 34.9% (60) | – | 0.0% / 20.2% (12) | – | 41.4% of 87 | – | 11 (−0.15) / 7 (+0.14) | 0 / 3 (+0.10) |
| monitor | 15.0% / 30.6% (20) | – | – | – | 31.1% of 74 | 0.0% of 5 | 11 (−1.35) / 0 | 0 / 6 (+0.15) |
| gift_hint | 50.0% / 51.6% (36) | – | 25.0% / 26.8% (28) | – | – | – | 16 (−0.32) / 0 | 19 (−0.31) / 0 |
| psychologist | 54.5% / 19.4% (11) | – | – | – | 0.0% of 17 | – | 31 (−0.09) / 0 | 10 (−0.07) / 0 |
| registrar | – | – | – | – | – | 9.1% of 11 | 26 (−0.07) / 0 | 7 (−0.07) / 1 (+0.41) |
| sighting | 66.7% / 40.1% (6) | – | – | – | 26.3% of 19 | – | 0 / 14 (+0.09) | – |
| nightwatch | 90.9% / 36.0% (11) | – | – | – | 6.2% of 16 | – | 2 (−0.06) / 0 | – |
| executor | – | – | – | – | – | – | 16 (−0.06) / 0 | 7 (−0.06) / 0 |
| veteran | 100.0% / 75.0% (2) | – | – | – | 0.0% of 1 | – | 1 (−0.14) / 0 | – |
| augur | 0.0% / 0.0% (1) | – | – | – | 0.0% of 1 | – | 0 / 0 | – |
| trace | – | – | – | 33.3% / 37.5% (3) | – | – | – | – |
| refusal | – | – | – | – | – | – | 0 / 1 (+0.56) | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibix2+nightwatchx3+sightingx6+trace | 34 | 1.65 | 5.47 | +0.48 (3) | – | – | 100.0% | 100.0% | 11 |
| core:archivist+claimx2+confessorx2+rumormongerx2 | 18 | 1.63 | 5.58 | – | – | −0.41 (2) | – | – | 5 |
| item:alibix3+nightwatchx3+sightingx7+trace | 27 | 1.46 | 4.01 | – | – | −0.87 (3) | – | – | 6 |
| core:augur+chronicler+dowserx4+gravedigger+location+rumormonger+secret_claimx2 | 18 | 1.44 | 4.87 | – | +0.08 (1) | – | 0.0% | 0.0% | 6 |
| item:alibix4+lamplighterx3+sightingx11+trace | 17 | 1.39 | 5.45 | – | – | – | – | – | 2 |
| item:alibix2+lamplighter+nightwatchx2+refusal+sightingx3 | 18 | 1.36 | 2.92 | – | – | −0.66 (2) | – | – | 0 |
| item:alibi+nightwatchx3+sightingx5+trace | 18 | 1.35 | 4.49 | – | – | −0.76 (2) | – | – | 7 |
| item:alibix4+lamplighter+nightwatchx2+refusalx2+sightingx6 | 18 | 1.32 | 2.95 | – | – | −0.68 (1) | – | – | 2 |
| item:alibix3+lamplighter+nightwatchx2+refusal+sightingx3 | 18 | 1.30 | 3.69 | – | – | −0.60 (2) | – | – | 0 |
| item:alibix2+lamplighterx3+nightwatchx3+sightingx4 | 18 | 1.29 | 4.56 | – | – | – | – | – | 2 |
| item:alibix2+nightwatchx2+sightingx5+trace | 27 | 1.27 | 2.89 | +0.62 (3) | – | – | 100.0% | 58.3% | 8 |
| item:alibix7+sightingx10+trace | 17 | 1.16 | 2.77 | – | – | – | – | – | 2 |
| item:alibix3+nightwatchx2+sightingx4+trace | 18 | 1.16 | 3.99 | – | – | −0.50 (2) | – | – | 2 |
| core:chronicler+dowserx3+gravedigger+rumormonger+secret_claimx2 | 30 | 1.14 | 4.87 | +0.75 (4) | +0.22 (2) | – | 66.7% | 50.0% | 8 |
| item:magistratex5 | 16 | 1.13 | 3.21 | +0.89 (1) | +1.08 (1) | – | 50.0% | 50.0% | 12 |
| item:alibix2+nightwatchx2+sightingx3+trace | 17 | 1.05 | 4.32 | +0.86 (1) | – | −0.49 (1) | 100.0% | 33.3% | 2 |
| item:alibix4+lamplighterx2+nightwatchx3+sightingx5+trace | 16 | 1.04 | 2.37 | +0.38 (1) | +0.43 (1) | −0.42 (1) | 50.0% | 33.3% | 2 |
| item:alibix2+lamplighter+nightwatch+sightingx3 | 18 | 1.02 | 3.57 | – | – | −0.54 (2) | – | – | 0 |
| item:alibix3+nightwatchx2+sightingx3+trace | 72 | 1.00 | 3.84 | – | – | −0.43 (8) | – | – | 12 |
| core:alibix2+archivist+chronicler+clerk+dowserx4+nightwatchx2+registrarx4+rumormonger+sightingx5+surveyor+trace | 17 | 1.00 | 2.10 | – | – | – | – | – | 4 |
| item:alibix4+lamplighter+nightwatch+sightingx3 | 18 | 0.99 | 2.19 | – | – | −0.56 (2) | – | – | 0 |
| item:alibix3+nightwatchx3+sightingx5+trace | 17 | 0.99 | 4.35 | +0.12 (1) | +0.14 (1) | −0.38 (1) | 50.0% | 50.0% | 3 |
| item:alibix2+lamplighterx2+nightwatchx2+refusal+sightingx5+trace | 27 | 0.90 | 2.88 | – | – | −0.25 (3) | – | – | 6 |
| item:alibi+lamplighter+nightwatch+sighting | 18 | 0.88 | 4.37 | – | – | −0.53 (4) | – | – | 0 |
| item:alibix4+nightwatchx3+refusal+sightingx7+trace | 15 | 0.87 | 2.27 | – | – | −0.08 (1) | – | – | 4 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:claimx2+clerk+confessor+lamplighterx2+registrarx2+seer+sighting+surveyor+trace | 53 | 0.32 | 1.58 | +0.25 (2) | – | −0.19 (9) | 100.0% | 83.3% | 3 |
| npc:archivist+chronicler+clerk+dowser | 17 | 0.25 | 1.19 | – | +0.29 (2) | – | 0.0% | 0.0% | 5 |
| npc:archivist+chronicler+clerk | 22 | 0.23 | 0.96 | – | +0.12 (4) | −0.11 (2) | 0.0% | 20.0% | 2 |
| npc:archivist+clerk+dowser+registrarx2+rumormonger | 46 | 0.23 | 0.88 | +0.29 (12) | +0.07 (3) | – | 80.0% | 58.9% | 5 |
| npc:dowser+magistrate | 20 | 0.22 | 0.58 | +0.33 (2) | +0.23 (2) | −0.05 (1) | 50.0% | 37.5% | 9 |
| npc:chronicler+dowserx3 | 24 | 0.20 | 0.62 | – | +0.21 (2) | −0.14 (2) | 0.0% | 25.0% | 7 |
| npc:archivist+chronicler+dowserx2+refusal | 26 | 0.19 | 0.76 | – | +0.09 (1) | −0.12 (4) | 0.0% | 25.0% | 6 |
| npc:dowserx2+magistrate | 19 | 0.19 | 0.50 | – | +0.09 (1) | −0.10 (3) | 0.0% | 25.0% | 6 |
| player:contextx3+dowser+sighting+trace | 19 | 0.18 | 0.43 | +0.05 (2) | +0.05 (4) | −0.05 (1) | 33.3% | 28.3% | 11 |
| npc:archivist+dowser+registrarx2 | 23 | 0.18 | 0.58 | +0.19 (2) | – | – | 100.0% | 33.3% | 11 |
| npc:archivist+dowser+registrar | 30 | 0.16 | 0.39 | – | – | −0.18 (10) | – | – | 5 |
| npc:archivist+chronicler+trace | 15 | 0.15 | 0.51 | +0.21 (4) | – | −0.23 (2) | 100.0% | 67.5% | 5 |
| npc:chronicler+gravedigger+lamplighterx3+magistratex2+nightwatchx2+rumormonger+seerx3+sighting | 34 | 0.15 | 0.30 | – | – | – | – | – | 8 |
| npc:dowserx2+rumormonger+seerx2+sighting | 18 | 0.15 | 0.29 | – | +0.11 (3) | – | 0.0% | 0.0% | 3 |
| player:alibi+contextx2+sighting+trace | 21 | 0.15 | 0.19 | – | – | – | – | – | 0 |
| player:archivist+contextx2+dowser | 10 | 0.15 | 0.41 | – | +0.08 (2) | −0.09 (1) | 0.0% | 33.3% | 5 |
| npc:archivist+dowserx3+magistratex2 | 25 | 0.15 | 0.84 | – | +0.25 (6) | – | 0.0% | 0.0% | 5 |
| npc:archivist+confessorx2+nightwatchx3+refusal+registrar+rumormonger+seer | 12 | 0.14 | 0.25 | – | +0.11 (3) | – | 0.0% | 0.0% | 2 |
| npc:archivist+registrar | 43 | 0.14 | 0.73 | +0.07 (1) | – | −0.08 (11) | 100.0% | 100.0% | 6 |
| npc:augurx4+location+refusal+sighting+surveyor | 10 | 0.14 | 0.24 | – | – | – | – | – | 7 |
| player:archivist+clerk+contextx3+trace | 21 | 0.14 | 0.34 | +0.13 (5) | +0.11 (2) | – | 71.4% | 39.5% | 1 |
| player:alibi+contextx5+sighting+trace | 15 | 0.13 | 0.17 | – | – | – | – | – | 0 |
| player:contextx3+sighting+trace | 18 | 0.13 | 0.17 | – | – | – | – | – | 18 |
| npc:archivist+dowser | 88 | 0.13 | 1.28 | +0.11 (8) | +0.09 (15) | −0.11 (8) | 34.8% | 34.9% | 32 |
| npc:sighting+surveyor | 10 | 0.13 | 0.38 | – | +0.05 (1) | −0.34 (2) | 0.0% | 33.3% | 5 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 1 — seeds 100039 (timeout)
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 384.1 | 769.5 | 1130.2 |

Slowest seeds: 100036 (10 NPCs bot, 1130 s), 100015 (10 NPCs bot, 1116 s), 100028 (10 NPCs bot, 1102 s), 100030 (10 NPCs bot, 993 s), 100004 (10 NPCs bot, 910 s), 100010 (10 NPCs bot, 770 s), 100034 (10 NPCs bot, 738 s), 100016 (10 NPCs bot, 736 s), 100042 (10 NPCs bot, 709 s), 100047 (10 NPCs bot, 692 s), 100029 (10 NPCs bot, 662 s), 100044 (10 NPCs bot, 631 s), 100037 (10 NPCs bot, 619 s), 100035 (10 NPCs bot, 595 s), 100048 (10 NPCs bot, 550 s), 100031 (10 NPCs bot, 521 s), 100041 (10 NPCs bot, 516 s), 100032 (10 NPCs bot, 499 s), 100021 (10 NPCs bot, 459 s), 100023 (10 NPCs bot, 419 s)

