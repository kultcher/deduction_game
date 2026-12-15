# Balance sweep report

Records: 50 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `479bcf222d`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 50 | 62.0% (48.2%–74.1%) | 4.46 | 0.64 | 1.80 | 2.66 | 2.0% | 0.10 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 7.72 | 9.1% | 24.9% | 3.54 | 12.4% | 11.6% | 9.1% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=50)

- The Demon's host was executed.: 31 (62.0%)
- Only two townsfolk remain and the Demon still walks among them.: 16 (32.0%)
- No good soul remains.: 3 (6.0%)
- Demon evidence on the board: 100.0% of games; good win rate 62.0% of 50
- Demon evidence reachable: 84.0% of games; good win rate 61.9% of 42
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
| rumormonger | 32 | 3.8 | 6.2% | 3.1% | 100.0% |
| surveyor | 30 | 4.0 | 6.7% | 13.3% | 96.7% |
| registrar | 27 | 2.6 | 29.6% | 18.5% | 92.6% |
| archivist | 25 | 3.1 | 20.0% | 8.0% | 92.0% |
| clerk | 24 | 2.8 | 16.7% | 8.3% | 91.7% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| dowser | 14 | 7 | 0.0% | 78.6% |
| archivist | 13 | 4 | 0.0% | 46.2% |
| confessor | 12 | 5 | 0.0% | 75.0% |
| registrar | 11 | 5 | 0.0% | 72.7% |
| seer | 10 | 2 | 0.0% | 70.0% |
| lamplighter | 10 | 7 | 0.0% | 50.0% |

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
| No kill night survived since the claim | 1 | 0.0% | – |
| One kill night survived | 13 | 15.4% | 36% |
| Two or more | 6 | 0.0% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 60 | 41 | 68.3% | 65% |
| Mid claim (worth 3) | 98 | 41 | 41.8% | 41% |
| Low claim (worth 2) | 53 | 14 | 26.4% | – |
| Claim worth nothing now (spent, Martyr, ...) | 343 | 53 | 15.5% | – |
| The Warden | 10 | 6 | 60.0% | 22% |
| Never claimed | 314 | 26 | 8.3% | 8% |

- Strong good claimants hanged: 6 of 58 (10.3%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.64 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 11, Minion 16, both 0, neither 5 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 42 (0.19 a day across the town; reference about 0.4). Good askers naming evil: 26 of 33 (78.8%) (reference 81%).
- Lookouts kept by the player (bot cells only): 144; saw someone 96; saw the Demon 45.
- Vouches for a claim: 0.40 a game; window alibis for the nominee: 0.02 a game; other exonerations: 0.32 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 5.
- Readings about others doubted: 0.40 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 29.00 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.02 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 15 of 35 (42.9%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=50 games, 1546 good votes)

- Yes: 658 (42.6%). Close: 182 (11.8%). Pivotal: 256 (16.6%); close and pivotal: 33 (2.1%).
- After a case about the nominee that day: 710 votes, 420 (59.2%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 632 | 137 |
| shared_execution_priority | 102 | 25 |
| town_pressure | 97 | 20 |
| player_votes_yes | 54 | 17 |
| prefers_block | 45 | 15 |
| revenant_curse | 40 | 0 |
| self_nomination | 15 | 0 |
| player_votes_no | 10 | 2 |
| trusts_nominee | 6 | 1 |
| gravedigger_wants_hanging | 6 | 3 |
| ill_omened_cost | 2 | 1 |
| resentment | 1 | 0 |

## Marked watch

- Games with Marked dealt: 10; with an evil Marked claim: 3.
- (a) The real holder was never hanged: 3 of 3 games with an evil Marked claim; 9 of 10 Marked games in all.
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
| refusal | 1 | 0.56 | 0.56 | – | – | – | – | – | 0 |
| dowser | 403 | 0.38 | 2.98 | +0.37 (39) | +0.42 (80) | −0.37 (61) | 32.8% | 30.3% | 52 |
| secret_claim | 2568 | 0.31 | 5.63 | – | – | −0.17 (416) | – | – | 903 |
| archivist | 4991 | 0.30 | 2.73 | +0.62 (219) | +0.63 (463) | −0.18 (998) | 32.1% | 34.2% | 1284 |
| monitor | 148 | 0.30 | 2.13 | +0.34 (4) | +0.49 (13) | −0.13 (21) | 23.5% | 30.9% | 38 |
| gravedigger | 593 | 0.28 | 2.75 | +0.19 (48) | +0.21 (86) | −0.17 (32) | 35.8% | 33.7% | 270 |
| chronicler | 612 | 0.25 | 2.27 | +0.21 (52) | +0.24 (85) | −0.18 (41) | 38.0% | 38.8% | 281 |
| rumormonger | 5423 | 0.25 | 4.61 | +0.14 (1075) | +0.13 (1592) | −0.46 (281) | 40.3% | 38.1% | 1393 |
| martyr | 359 | 0.23 | 2.09 | – | – | −0.16 (66) | – | – | 158 |
| magistrate | 538 | 0.23 | 2.36 | +0.57 (35) | +0.23 (39) | −0.18 (59) | 47.3% | 34.0% | 228 |
| confessor | 1535 | 0.21 | 1.93 | +0.16 (205) | +0.14 (503) | −0.60 (125) | 29.0% | 32.4% | 377 |
| surveyor | 4185 | 0.21 | 3.04 | +0.25 (523) | +0.19 (846) | −0.17 (574) | 38.2% | 36.5% | 1008 |
| nightwatch | 29 | 0.19 | 0.43 | +0.28 (10) | +0.34 (1) | −0.14 (1) | 90.9% | 36.0% | 0 |
| claim | 578 | 0.16 | 4.61 | – | – | −0.23 (14) | – | – | 36 |
| augur | 114 | 0.15 | 1.01 | +0.10 (18) | +0.16 (7) | −0.16 (4) | 72.0% | 36.2% | 48 |
| sighting | 59 | 0.14 | 0.94 | +0.30 (4) | +0.37 (4) | −0.11 (11) | 50.0% | 34.8% | 3 |
| clerk | 2562 | 0.12 | 1.31 | +0.07 (333) | +0.07 (715) | −0.19 (199) | 31.8% | 32.1% | 468 |
| gift_hint | 414 | 0.11 | 0.41 | +0.06 (85) | +0.06 (191) | – | 30.8% | 30.2% | 64 |
| seer | 295 | 0.10 | 0.47 | +0.08 (22) | +0.10 (89) | −0.09 (55) | 19.8% | 34.8% | 25 |
| trace | 8 | 0.10 | 0.21 | +0.06 (5) | +0.16 (3) | – | 62.5% | 37.5% | 0 |
| psychologist | 154 | 0.10 | 0.56 | +0.34 (6) | +0.28 (5) | – | 54.5% | 19.4% | 15 |
| registrar | 79 | 0.06 | 0.07 | – | – | – | – | – | 0 |
| executor | 44 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| refusal | 1 | 0.56 | 0.56 | – | – | – | – | – | 0 |
| dowser | 349 | 0.40 | 2.13 | +0.37 (39) | +0.40 (76) | −0.42 (50) | 33.9% | 30.1% | 38 |
| monitor | 148 | 0.30 | 2.13 | +0.34 (4) | +0.49 (13) | −0.13 (21) | 23.5% | 30.9% | 38 |
| archivist | 1915 | 0.30 | 2.73 | +0.61 (64) | +0.60 (159) | −0.18 (329) | 28.7% | 32.6% | 651 |
| gravedigger | 390 | 0.29 | 2.75 | +0.19 (27) | +0.20 (52) | −0.17 (17) | 34.2% | 32.7% | 189 |
| chronicler | 343 | 0.26 | 1.99 | +0.21 (29) | +0.24 (43) | −0.19 (23) | 40.3% | 41.3% | 170 |
| rumormonger | 1912 | 0.25 | 3.12 | +0.15 (294) | +0.13 (440) | −0.46 (88) | 40.1% | 37.5% | 703 |
| secret_claim | 1173 | 0.24 | 5.15 | – | – | −0.13 (157) | – | – | 520 |
| magistrate | 503 | 0.24 | 2.36 | +0.59 (31) | +0.23 (39) | −0.19 (54) | 44.3% | 33.0% | 212 |
| confessor | 981 | 0.21 | 1.93 | +0.15 (123) | +0.14 (348) | −0.60 (76) | 26.1% | 30.6% | 243 |
| surveyor | 1567 | 0.21 | 2.44 | +0.25 (154) | +0.18 (297) | −0.16 (187) | 34.1% | 35.2% | 530 |
| martyr | 130 | 0.20 | 1.51 | – | – | −0.15 (15) | – | – | 75 |
| nightwatch | 29 | 0.19 | 0.43 | +0.28 (10) | +0.34 (1) | −0.14 (1) | 90.9% | 36.0% | 0 |
| augur | 58 | 0.17 | 1.01 | +0.13 (6) | +0.33 (2) | −0.18 (3) | 75.0% | 33.1% | 29 |
| sighting | 58 | 0.14 | 0.94 | +0.30 (4) | +0.37 (4) | −0.11 (10) | 50.0% | 34.8% | 3 |
| claim | 239 | 0.14 | 2.34 | – | – | −0.16 (3) | – | – | 20 |
| clerk | 836 | 0.12 | 1.31 | +0.07 (88) | +0.07 (207) | −0.22 (55) | 29.8% | 30.6% | 235 |
| psychologist | 100 | 0.11 | 0.56 | +0.34 (6) | +0.28 (5) | – | 54.5% | 19.4% | 15 |
| gift_hint | 173 | 0.11 | 0.41 | +0.06 (24) | +0.06 (72) | – | 25.0% | 25.0% | 45 |
| seer | 211 | 0.10 | 0.46 | +0.08 (20) | +0.09 (59) | −0.10 (37) | 25.3% | 34.3% | 21 |
| trace | 8 | 0.10 | 0.21 | +0.06 (5) | +0.16 (3) | – | 62.5% | 37.5% | 0 |
| registrar | 37 | 0.06 | 0.07 | – | – | – | – | – | 0 |
| executor | 20 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| archivist | 51.2% / 39.1% (123) | 0.0% / 33.2% (6) | 1.1% / 24.0% (94) | – | 33.4% of 598 | 35.2% of 324 | 34 (−0.16) / 17 (+0.23) | 17 (−0.09) / 10 (+0.41) |
| rumormonger | 43.0% / 40.2% (612) | – | 25.4% / 24.1% (122) | – | 29.3% of 232 | 27.8% of 72 | 105 (−0.58) / 34 (+0.40) | 15 (−0.55) / 17 (+1.09) |
| surveyor | 41.4% / 38.6% (326) | – | 15.2% / 26.4% (125) | – | 36.2% of 403 | 46.1% of 89 | 71 (−0.06) / 4 (+0.12) | 16 (−0.06) / 3 (+0.07) |
| secret_claim | – | – | – | – | 44.0% of 50 | 28.6% of 472 | 0 / 18 (+0.62) | 0 / 113 (+1.11) |
| confessor | 44.3% / 40.2% (140) | – | 18.4% / 26.6% (331) | – | 29.7% of 101 | 62.2% of 74 | 21 (−0.13) / 9 (+0.17) | 58 (−0.13) / 4 (+0.29) |
| clerk | 47.6% / 35.5% (145) | 9.4% / 36.8% (53) | 14.4% / 19.9% (97) | – | 3.8% of 79 | 41.9% of 43 | 76 (−0.06) / 10 (+0.20) | 34 (−0.06) / 8 (+0.32) |
| magistrate | 62.2% / 31.8% (37) | 0.0% / 37.5% (2) | 25.8% / 34.2% (31) | – | 23.4% of 137 | 34.0% of 47 | 12 (−0.08) / 0 | 9 (−0.07) / 4 (+0.17) |
| gravedigger | 34.4% / 32.5% (64) | – | 33.3% / 33.3% (15) | – | 23.8% of 21 | 21.1% of 57 | 21 (−0.20) / 0 | 19 (−0.12) / 4 (+1.14) |
| dowser | 45.3% / 33.3% (53) | – | 24.2% / 27.4% (62) | – | 23.4% of 64 | 29.4% of 119 | 0 / 0 | 12 (−0.07) / 1 (+1.90) |
| chronicler | 46.2% / 48.2% (39) | – | 33.3% / 33.2% (33) | – | 38.9% of 36 | 32.1% of 28 | 19 (−0.32) / 2 (+0.92) | 12 (−0.45) / 4 (+0.55) |
| claim | – | – | – | – | 50.0% of 6 | 0.0% of 1 | 2 (−0.07) / 154 (+0.13) | 6 (−0.07) / 50 (+0.14) |
| seer | 29.9% / 36.8% (67) | – | 0.0% / 20.2% (12) | – | 41.1% of 90 | – | 11 (−0.18) / 7 (+0.16) | 0 / 3 (+0.10) |
| gift_hint | 42.9% / 42.9% (7) | – | 23.6% / 23.6% (89) | – | – | – | 10 (−0.29) / 0 | 22 (−0.35) / 0 |
| monitor | 23.5% / 30.9% (17) | – | – | – | 29.6% of 71 | 0.0% of 5 | 7 (−1.24) / 4 (+0.49) | 0 / 6 (+0.15) |
| martyr | – | – | – | – | 29.2% of 24 | – | 1 (−0.07) / 6 (+0.31) | – |
| psychologist | 54.5% / 19.4% (11) | – | – | – | 0.0% of 17 | – | 46 (−0.08) / 0 | 11 (−0.07) / 0 |
| augur | 0.0% / 25.0% (1) | – | 85.7% / 34.3% (7) | – | 75.0% of 4 | 0.0% of 12 | 0 / 0 | 2 (−0.07) / 3 (+0.22) |
| sighting | 57.1% / 35.7% (7) | – | 0.0% / 28.6% (1) | – | 29.6% of 27 | 33.3% of 6 | 0 / 12 (+0.09) | 0 / 2 (+0.08) |
| registrar | – | – | – | – | – | – | 28 (−0.06) / 0 | 3 (−0.07) / 0 |
| nightwatch | 90.9% / 36.0% (11) | – | – | – | 6.2% of 16 | – | 2 (−0.06) / 0 | – |
| executor | – | – | – | – | – | – | 16 (−0.06) / 0 | 4 (−0.06) / 0 |
| trace | – | – | – | 62.5% / 37.5% (8) | – | – | – | – |
| refusal | – | – | – | – | – | – | 0 / 1 (+0.56) | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| core:alibix3+archivist+chronicler+clerk+dowserx3+nightwatchx2+refusal+registrarx4+rumormonger+sightingx3+surveyor+trace | 18 | 2.10 | 5.05 | – | +0.09 (1) | – | 0.0% | 0.0% | 3 |
| core:alibix2+archivist+dowserx2+gravedigger+psychologist+registrarx2+rumormonger+sightingx4+surveyor+trace | 18 | 1.95 | 3.43 | – | – | – | – | – | 0 |
| item:alibix4+lamplighter+nightwatchx2+sightingx5+tracex2 | 27 | 1.62 | 2.83 | – | – | – | – | – | 1 |
| item:alibix5+lamplighter+nightwatchx2+sightingx4+tracex2 | 18 | 1.56 | 2.65 | – | – | – | – | – | 1 |
| item:alibix5+lamplighter+nightwatchx2+sightingx5+tracex2 | 18 | 1.52 | 2.51 | – | – | – | – | – | 1 |
| item:alibix2+nightwatchx3+sightingx6+trace | 41 | 1.47 | 5.47 | +0.61 (4) | – | – | 100.0% | 100.0% | 13 |
| item:alibix3+nightwatchx3+sightingx7+trace | 36 | 1.42 | 4.01 | – | – | −0.74 (4) | – | – | 8 |
| item:alibix4+lamplighterx3+sightingx11+trace | 17 | 1.39 | 5.45 | – | – | – | – | – | 2 |
| item:alibi+nightwatchx3+sightingx5+trace | 18 | 1.35 | 4.49 | – | – | −0.76 (2) | – | – | 7 |
| item:dowserx5 | 18 | 1.34 | 3.28 | +0.35 (1) | – | −2.21 (2) | 100.0% | 100.0% | 13 |
| item:alibix2+lamplighterx3+nightwatchx3+sightingx4 | 18 | 1.29 | 4.56 | – | – | – | – | – | 2 |
| item:alibix6+refusalx2+sightingx11+trace | 13 | 1.28 | 3.64 | – | – | – | – | – | 0 |
| item:alibix3+nightwatchx2+refusal+sightingx3+trace | 18 | 1.25 | 2.33 | +1.54 (2) | – | −1.22 (2) | 100.0% | 83.3% | 7 |
| item:alibix3+lamplighterx2+nightwatchx2+refusal+sightingx5+trace | 27 | 1.20 | 3.97 | – | – | −0.46 (3) | – | – | 6 |
| item:alibix4+refusalx2+sightingx9+trace | 13 | 1.19 | 3.03 | – | – | – | – | – | 1 |
| item:alibix3+lamplighterx3+nightwatchx2+refusal+sightingx5+trace | 45 | 1.17 | 3.33 | – | – | −0.64 (5) | – | – | 10 |
| item:alibix4+nightwatchx3+sightingx7+trace | 18 | 1.14 | 3.53 | – | – | −0.36 (1) | – | – | 4 |
| item:alibix5+refusal+sightingx9+trace | 14 | 1.14 | 4.24 | – | – | – | – | – | 0 |
| item:alibix4+nightwatchx2+sightingx8 | 16 | 1.11 | 3.10 | – | – | – | – | – | 0 |
| item:alibi+lamplighter+nightwatchx4+refusal+sightingx7+trace | 18 | 1.08 | 2.77 | – | – | – | – | – | 2 |
| item:alibix2+nightwatchx2+refusal+sightingx2+trace | 27 | 1.06 | 2.58 | +0.86 (2) | – | −0.92 (3) | 100.0% | 50.0% | 6 |
| item:lamplighter+nightwatchx3+refusal+sightingx5+trace | 15 | 1.04 | 2.37 | – | – | −0.06 (1) | – | – | 0 |
| item:alibix2+lamplighter+nightwatch+sightingx3 | 18 | 1.02 | 3.57 | – | – | −0.55 (2) | – | – | 0 |
| item:alibix4+lamplighter+nightwatch+sightingx3 | 18 | 0.99 | 2.17 | – | – | −0.56 (2) | – | – | 0 |
| item:lamplighterx3+nightwatchx3+sightingx5 | 17 | 0.98 | 3.47 | +0.22 (2) | +0.23 (4) | −0.80 (2) | 33.3% | 45.0% | 3 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:archivist+chronicler+clerk | 43 | 0.28 | 1.31 | +0.06 (1) | +0.15 (6) | −0.10 (4) | 14.3% | 23.8% | 7 |
| npc:archivist+magistrate+registrar | 35 | 0.22 | 0.80 | +0.10 (2) | – | −0.12 (1) | 100.0% | 41.7% | 16 |
| npc:claimx2+clerk+confessor+lamplighterx2+registrarx2+seer+sighting+surveyor+trace | 56 | 0.22 | 0.63 | +0.10 (1) | – | −0.18 (7) | 100.0% | 66.7% | 3 |
| npc:archivist+dowser+magistrate | 16 | 0.21 | 0.55 | +0.36 (1) | +0.06 (1) | – | 50.0% | 33.3% | 6 |
| npc:claim+clerk+confessor+lamplighterx2+registrarx2+seer+sighting+surveyor+trace | 13 | 0.19 | 0.37 | – | – | −0.16 (2) | – | – | 0 |
| npc:archivist+chronicler+dowserx2+refusal | 22 | 0.19 | 0.56 | – | +0.09 (1) | – | 0.0% | 0.0% | 8 |
| npc:archivist+nightwatchx2+registrarx3+rumormonger | 48 | 0.18 | 0.63 | – | +0.18 (2) | −0.18 (6) | 0.0% | 33.3% | 12 |
| npc:alibi+chronicler+gravedigger+lamplighterx3+magistratex2+nightwatch+rumormonger+seerx3+sighting | 41 | 0.18 | 0.39 | – | – | – | – | – | 9 |
| player:archivist+nightwatch | 11 | 0.17 | 0.68 | – | +0.07 (4) | – | 0.0% | 33.3% | 3 |
| player:contextx5+dowser+sighting+trace | 18 | 0.17 | 0.47 | +0.06 (2) | +0.07 (1) | – | 66.7% | 50.0% | 13 |
| npc:archivist+clerk+gravedigger+location+magistratex2+psychologistx3+refusal+registrarx3+rumormonger | 25 | 0.16 | 0.51 | – | – | – | – | – | 5 |
| player:contextx2+seer+trace | 10 | 0.15 | 0.20 | – | +0.18 (7) | – | 0.0% | 36.3% | 3 |
| npc:archivist+chronicler+trace | 15 | 0.15 | 0.51 | +0.21 (4) | – | −0.23 (2) | 100.0% | 67.5% | 5 |
| player:archivist+contextx2+dowser+trace | 23 | 0.15 | 0.83 | +0.22 (9) | +0.08 (1) | −0.07 (2) | 90.0% | 44.9% | 3 |
| player:contextx5+refusal+sighting+trace | 12 | 0.15 | 0.18 | – | – | – | – | – | 0 |
| player:alibi+contextx2+sighting+trace | 21 | 0.15 | 0.19 | – | – | – | – | – | 0 |
| npc:archivist+registrar | 36 | 0.14 | 0.73 | – | – | −0.08 (9) | – | – | 6 |
| player:contextx3+refusal+sighting+trace | 24 | 0.14 | 0.26 | – | – | – | – | – | 0 |
| npc:chronicler+confessor+dowser+magistrate | 12 | 0.14 | 0.46 | +0.46 (1) | +0.08 (2) | −0.06 (1) | 33.3% | 25.0% | 1 |
| player:alibi+contextx5+sighting+trace | 15 | 0.13 | 0.17 | – | – | – | – | – | 0 |
| player:contextx3+sighting+trace | 18 | 0.13 | 0.17 | – | – | – | – | – | 18 |
| npc:archivist+confessor+nightwatch+sighting | 32 | 0.13 | 0.61 | +0.12 (1) | +0.08 (6) | −0.13 (5) | 14.3% | 29.5% | 2 |
| npc:alibi+confessorx2+dowser+seer+sighting | 19 | 0.13 | 0.32 | – | +0.06 (2) | – | 0.0% | 29.2% | 6 |
| npc:archivist+dowser+executor+magistrate+sighting+trace | 10 | 0.12 | 0.25 | – | +0.18 (1) | – | 0.0% | 0.0% | 3 |
| player:contextx4+sighting+trace | 19 | 0.12 | 0.17 | +0.06 (2) | – | – | 100.0% | 50.0% | 17 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 310.3 | 610.1 | 1124.8 |

Slowest seeds: 100042 (10 NPCs bot, 1125 s), 100046 (10 NPCs bot, 899 s), 100001 (10 NPCs bot, 800 s), 100047 (10 NPCs bot, 700 s), 100000 (10 NPCs bot, 696 s), 100013 (10 NPCs bot, 610 s), 100011 (10 NPCs bot, 581 s), 100004 (10 NPCs bot, 542 s), 100010 (10 NPCs bot, 505 s), 100041 (10 NPCs bot, 505 s), 100024 (10 NPCs bot, 493 s), 100039 (10 NPCs bot, 486 s), 100030 (10 NPCs bot, 477 s), 100049 (10 NPCs bot, 473 s), 100035 (10 NPCs bot, 465 s), 100009 (10 NPCs bot, 447 s), 100031 (10 NPCs bot, 424 s), 100028 (10 NPCs bot, 419 s), 100005 (10 NPCs bot, 384 s), 100048 (10 NPCs bot, 365 s)

