# Balance sweep report

Records: 50 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `87af3c7465`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 50 | 76.0% (62.6%–85.7%) | 3.94 | 0.54 | 1.78 | 2.38 | 2.0% | 0.08 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 8.88 | 7.4% | 27.5% | 3.78 | 13.2% | 11.9% | 8.5% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=50)

- The Demon's host was executed.: 38 (76.0%)
- Only two townsfolk remain and the Demon still walks among them.: 7 (14.0%)
- No good soul remains.: 5 (10.0%)
- Demon evidence on the board: 100.0% of games; good win rate 76.0% of 50
- Demon evidence reachable: 80.0% of games; good win rate 77.5% of 40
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
| rumormonger | 32 | 3.4 | 12.5% | 6.2% | 100.0% |
| surveyor | 30 | 3.5 | 6.7% | 13.3% | 96.7% |
| registrar | 27 | 2.5 | 25.9% | 3.7% | 85.2% |
| archivist | 25 | 2.6 | 20.0% | 8.0% | 88.0% |
| clerk | 24 | 2.2 | 8.3% | 12.5% | 95.8% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| dowser | 14 | 7 | 0.0% | 71.4% |
| archivist | 13 | 4 | 0.0% | 38.5% |
| confessor | 12 | 5 | 0.0% | 66.7% |
| lamplighter | 10 | 7 | 0.0% | 70.0% |
| registrar | 10 | 5 | 0.0% | 70.0% |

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
| No kill night survived since the claim | 4 | 25.0% | – |
| One kill night survived | 19 | 26.3% | 36% |
| Two or more | 7 | 42.9% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 61 | 35 | 57.4% | 65% |
| Mid claim (worth 3) | 83 | 36 | 43.4% | 41% |
| Low claim (worth 2) | 40 | 11 | 27.5% | – |
| Claim worth nothing now (spent, Martyr, ...) | 269 | 34 | 12.6% | – |
| The Warden | 11 | 6 | 54.5% | 22% |
| Never claimed | 295 | 25 | 8.5% | 8% |

- Strong good claimants hanged: 2 of 58 (3.4%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.54 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 10, Minion 12, both 0, neither 5 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 32 (0.16 a day across the town; reference about 0.4). Good askers naming evil: 20 of 22 (90.9%) (reference 81%).
- Lookouts kept by the player (bot cells only): 116; saw someone 74; saw the Demon 37.
- Vouches for a claim: 0.38 a game; window alibis for the nominee: 0.02 a game; other exonerations: 0.58 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 4.
- Readings about others doubted: 0.78 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 28.08 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.14 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 15 of 35 (42.9%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=50 games, 1862 good votes)

- Yes: 768 (41.2%). Close: 217 (11.7%). Pivotal: 344 (18.5%); close and pivotal: 27 (1.5%).
- After a case about the nominee that day: 792 votes, 469 (59.2%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 706 | 149 |
| shared_execution_priority | 131 | 22 |
| town_pressure | 94 | 24 |
| revenant_curse | 58 | 3 |
| player_votes_yes | 50 | 9 |
| prefers_block | 48 | 19 |
| self_nomination | 40 | 2 |
| player_votes_no | 21 | 1 |
| trusts_nominee | 8 | 1 |
| gravedigger_wants_hanging | 7 | 1 |
| resentment | 2 | 1 |
| ill_omened_cost | 2 | 1 |
| distrusts_nominator | 1 | 0 |

## Marked watch

- Games with Marked dealt: 10; with an evil Marked claim: 2.
- (a) The real holder was never hanged: 2 of 2 games with an evil Marked claim; 9 of 10 Marked games in all.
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
| dowser | 423 | 0.38 | 3.23 | +0.39 (55) | +0.45 (83) | −0.37 (66) | 39.9% | 31.6% | 27 |
| veteran | 99 | 0.32 | 1.60 | +0.41 (2) | +0.36 (12) | −0.17 (18) | 14.3% | 39.1% | 37 |
| monitor | 214 | 0.32 | 2.13 | +0.11 (21) | +0.36 (33) | −0.18 (22) | 38.9% | 39.5% | 48 |
| gravedigger | 502 | 0.32 | 3.21 | +0.16 (19) | +0.16 (61) | −0.20 (48) | 23.8% | 24.4% | 222 |
| rumormonger | 5081 | 0.27 | 5.24 | +0.16 (1009) | +0.15 (1585) | −0.44 (259) | 38.9% | 37.1% | 1245 |
| martyr | 108 | 0.27 | 1.80 | – | – | −0.18 (30) | – | – | 28 |
| archivist | 4502 | 0.27 | 2.68 | +0.55 (199) | +0.53 (472) | −0.17 (871) | 29.7% | 32.9% | 1039 |
| magistrate | 387 | 0.27 | 3.11 | +0.46 (29) | +0.26 (53) | −0.23 (34) | 35.4% | 31.8% | 144 |
| chronicler | 675 | 0.26 | 1.66 | +0.21 (37) | +0.31 (81) | −0.30 (47) | 31.4% | 31.0% | 318 |
| secret_claim | 2355 | 0.22 | 5.60 | – | – | −0.13 (450) | – | – | 647 |
| confessor | 1141 | 0.21 | 1.81 | +0.14 (155) | +0.13 (452) | −0.54 (61) | 25.5% | 27.0% | 268 |
| surveyor | 3908 | 0.21 | 3.09 | +0.22 (466) | +0.19 (818) | −0.17 (509) | 36.3% | 35.2% | 898 |
| nightwatch | 29 | 0.19 | 0.43 | +0.28 (10) | +0.34 (1) | −0.14 (1) | 90.9% | 36.0% | 0 |
| claim | 571 | 0.18 | 4.80 | – | – | −0.26 (13) | – | – | 28 |
| gift_hint | 762 | 0.14 | 0.41 | +0.06 (149) | +0.06 (279) | – | 34.8% | 32.8% | 101 |
| sighting | 40 | 0.13 | 0.94 | +0.30 (4) | +0.07 (2) | −0.11 (5) | 66.7% | 40.1% | 2 |
| augur | 26 | 0.12 | 0.26 | +0.14 (1) | +0.09 (2) | −0.13 (2) | 33.3% | 44.4% | 16 |
| trace | 1 | 0.12 | 0.12 | – | +0.12 (1) | – | 0.0% | 37.5% | 0 |
| clerk | 2658 | 0.11 | 1.65 | +0.07 (351) | +0.07 (752) | −0.19 (220) | 31.8% | 32.7% | 472 |
| seer | 251 | 0.10 | 0.47 | +0.10 (20) | +0.11 (76) | −0.08 (43) | 20.8% | 33.2% | 22 |
| psychologist | 71 | 0.07 | 0.08 | – | – | – | – | – | 0 |
| registrar | 80 | 0.06 | 0.07 | – | – | – | – | – | 0 |
| executor | 55 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 414 | 0.38 | 3.23 | +0.37 (53) | +0.44 (82) | −0.36 (65) | 39.3% | 31.5% | 27 |
| gravedigger | 314 | 0.35 | 3.21 | +0.17 (12) | +0.17 (36) | −0.23 (26) | 25.0% | 26.0% | 144 |
| veteran | 90 | 0.32 | 1.60 | +0.38 (1) | +0.34 (10) | −0.16 (16) | 9.1% | 39.6% | 36 |
| monitor | 214 | 0.32 | 2.13 | +0.11 (21) | +0.36 (33) | −0.18 (22) | 38.9% | 39.5% | 48 |
| rumormonger | 1930 | 0.28 | 4.64 | +0.17 (297) | +0.15 (494) | −0.36 (76) | 37.5% | 35.7% | 684 |
| archivist | 1867 | 0.27 | 2.68 | +0.53 (57) | +0.54 (174) | −0.16 (308) | 24.7% | 30.1% | 578 |
| magistrate | 332 | 0.25 | 3.11 | +0.49 (26) | +0.20 (45) | −0.18 (22) | 36.6% | 29.0% | 126 |
| martyr | 57 | 0.25 | 1.79 | – | – | −0.17 (15) | – | – | 16 |
| chronicler | 352 | 0.24 | 1.43 | +0.18 (14) | +0.29 (40) | −0.27 (24) | 25.9% | 28.3% | 180 |
| secret_claim | 1045 | 0.21 | 5.24 | – | – | −0.13 (169) | – | – | 366 |
| confessor | 942 | 0.21 | 1.81 | +0.14 (133) | +0.13 (362) | −0.50 (48) | 26.9% | 27.0% | 222 |
| surveyor | 1507 | 0.20 | 2.08 | +0.22 (152) | +0.17 (302) | −0.15 (158) | 33.5% | 33.8% | 473 |
| nightwatch | 29 | 0.19 | 0.43 | +0.28 (10) | +0.34 (1) | −0.14 (1) | 90.9% | 36.0% | 0 |
| gift_hint | 205 | 0.16 | 0.41 | +0.06 (31) | +0.06 (48) | – | 39.2% | 39.9% | 48 |
| claim | 252 | 0.15 | 3.41 | – | – | −0.18 (5) | – | – | 22 |
| augur | 18 | 0.13 | 0.26 | – | +0.09 (1) | −0.13 (2) | 0.0% | 33.3% | 12 |
| sighting | 40 | 0.13 | 0.94 | +0.30 (4) | +0.07 (2) | −0.11 (5) | 66.7% | 40.1% | 2 |
| clerk | 900 | 0.12 | 1.65 | +0.07 (90) | +0.08 (214) | −0.21 (54) | 29.6% | 30.3% | 263 |
| trace | 1 | 0.12 | 0.12 | – | +0.12 (1) | – | 0.0% | 37.5% | 0 |
| seer | 195 | 0.10 | 0.44 | +0.10 (17) | +0.11 (53) | −0.08 (35) | 24.3% | 33.0% | 18 |
| psychologist | 43 | 0.07 | 0.08 | – | – | – | – | – | 0 |
| registrar | 36 | 0.06 | 0.07 | – | – | – | – | – | 0 |
| executor | 25 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 40.7% / 38.8% (676) | – | 19.1% / 17.0% (115) | – | 29.1% of 230 | 16.1% of 56 | 107 (−0.67) / 31 (+0.36) | 19 (−0.50) / 12 (+0.94) |
| archivist | 40.5% / 34.6% (131) | 0.0% / 33.2% (6) | 4.3% / 23.6% (94) | – | 30.4% of 592 | 33.9% of 333 | 51 (−0.21) / 13 (+0.21) | 18 (−0.08) / 11 (+0.22) |
| surveyor | 42.0% / 38.0% (319) | – | 13.3% / 23.9% (135) | – | 32.1% of 389 | 36.7% of 90 | 73 (−0.06) / 2 (+0.08) | 24 (−0.07) / 2 (+0.05) |
| secret_claim | – | – | – | – | 46.4% of 140 | 24.7% of 421 | 0 / 26 (+1.09) | 0 / 92 (+0.88) |
| confessor | 38.0% / 32.8% (171) | – | 21.0% / 23.9% (324) | – | 27.4% of 84 | 44.6% of 56 | 24 (−0.20) / 6 (+0.13) | 48 (−0.13) / 7 (+0.38) |
| clerk | 47.7% / 37.6% (149) | 5.8% / 29.1% (52) | 15.5% / 20.2% (103) | – | 9.8% of 92 | 36.4% of 44 | 82 (−0.06) / 12 (+0.19) | 35 (−0.06) / 8 (+0.27) |
| dowser | 53.5% / 35.1% (71) | – | 23.4% / 27.5% (64) | – | 24.3% of 103 | 29.9% of 134 | 6 (−0.52) / 0 | 8 (−0.07) / 1 (+1.90) |
| chronicler | 24.4% / 28.0% (41) | – | 30.8% / 29.2% (13) | – | 30.2% of 43 | 26.8% of 41 | 16 (−0.37) / 4 (+0.46) | 4 (−0.47) / 10 (+0.34) |
| magistrate | 52.0% / 32.9% (50) | 0.0% / 37.5% (2) | 0.0% / 17.7% (19) | – | 17.1% of 76 | 25.0% of 16 | 19 (−0.21) / 3 (+0.98) | 4 (−0.06) / 5 (+0.11) |
| gravedigger | 38.5% / 38.5% (26) | – | 9.1% / 11.4% (22) | – | 24.3% of 74 | 53.3% of 15 | 17 (−0.07) / 5 (+2.96) | 11 (−0.16) / 0 |
| claim | – | – | – | – | 33.3% of 9 | 22.2% of 9 | 2 (−0.07) / 150 (+0.12) | 8 (−0.08) / 52 (+0.24) |
| monitor | 38.9% / 39.5% (54) | – | – | – | 26.8% of 82 | 0.0% of 5 | 16 (−1.10) / 3 (+0.27) | 0 / 6 (+0.15) |
| gift_hint | 48.6% / 50.3% (37) | – | 31.0% / 30.8% (42) | – | – | – | 34 (−0.33) / 0 | 44 (−0.30) / 0 |
| seer | 29.3% / 35.3% (58) | – | 0.0% / 22.1% (12) | – | 40.7% of 86 | – | 11 (−0.17) / 6 (+0.09) | 0 / 4 (+0.11) |
| veteran | 9.1% / 39.6% (11) | – | – | – | 45.7% of 35 | – | 8 (−0.57) / 0 | – |
| martyr | – | – | – | – | 50.0% of 6 | – | 6 (−0.07) / 1 (+0.67) | – |
| psychologist | – | – | – | – | – | – | 33 (−0.06) / 0 | 10 (−0.08) / 0 |
| sighting | 66.7% / 40.1% (6) | – | – | – | 27.8% of 18 | – | 0 / 12 (+0.09) | 0 / 2 (+0.08) |
| registrar | – | – | – | – | – | – | 28 (−0.06) / 0 | 3 (−0.07) / 0 |
| nightwatch | 90.9% / 36.0% (11) | – | – | – | 6.2% of 16 | – | 2 (−0.06) / 0 | – |
| executor | – | – | – | – | – | – | 17 (−0.06) / 0 | 8 (−0.05) / 0 |
| augur | 0.0% / 33.3% (1) | – | – | – | 50.0% of 2 | 100.0% of 1 | 1 (−0.26) / 0 | 0 / 1 (+0.06) |
| trace | – | – | – | 0.0% / 37.5% (1) | – | – | – | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibix3+lamplighterx3+nightwatchx4+sightingx19+trace | 17 | 3.01 | 5.02 | – | – | – | – | – | 0 |
| item:alibix3+lamplighterx2+nightwatchx2+sightingx7 | 18 | 1.85 | 4.04 | – | – | – | – | – | 2 |
| item:claimx2+gravediggerx2 | 27 | 1.80 | 4.31 | +0.91 (3) | – | – | 100.0% | 38.9% | 13 |
| item:alibix2+lamplighterx2+nightwatchx2+sightingx7 | 18 | 1.78 | 4.33 | – | – | – | – | – | 1 |
| item:alibix4+lamplighterx4+nightwatchx3+sightingx9+trace | 17 | 1.69 | 4.40 | – | – | – | – | – | 2 |
| item:alibix4+lamplighterx3+nightwatchx3+sightingx8+trace | 18 | 1.50 | 4.43 | – | – | – | – | – | 2 |
| item:alibix3+nightwatchx3+sightingx7+trace | 17 | 1.27 | 4.87 | +0.38 (3) | +0.11 (1) | – | 75.0% | 66.7% | 4 |
| item:alibi+coverage+lamplighterx3+nightwatchx3+sightingx3+trace | 18 | 1.26 | 3.25 | – | – | −1.14 (2) | – | – | 2 |
| item:alibix4+nightwatchx2+sightingx2+trace | 15 | 1.24 | 3.56 | – | – | −0.67 (2) | – | – | 2 |
| item:claimx2+gravedigger | 44 | 1.21 | 3.05 | +0.29 (4) | – | – | 100.0% | 27.1% | 17 |
| item:alibix4+coverage+nightwatch+refusal+sightingx7+trace | 18 | 1.19 | 2.18 | – | – | – | – | – | 2 |
| item:magistratex5 | 27 | 1.18 | 3.38 | +0.83 (1) | +0.47 (2) | −1.83 (1) | 33.3% | 33.3% | 20 |
| item:alibix2+coverage+nightwatchx2+sightingx3 | 27 | 1.15 | 5.67 | +0.41 (1) | – | −0.95 (7) | 100.0% | 60.0% | 0 |
| item:alibix5+coverage+nightwatch+refusal+sightingx8+trace | 18 | 1.15 | 1.92 | – | – | – | – | – | 4 |
| item:alibix5+sightingx11+trace | 17 | 1.12 | 3.33 | – | – | – | – | – | 0 |
| item:alibix5+nightwatchx2+sighting+trace | 21 | 1.09 | 2.80 | – | – | −0.26 (3) | – | – | 3 |
| item:alibix4+nightwatchx2+refusalx3+sightingx4+trace | 34 | 1.08 | 2.86 | – | – | −0.28 (2) | – | – | 8 |
| item:alibix4+nightwatchx2+sighting+trace | 21 | 1.08 | 2.71 | – | – | −0.35 (3) | – | – | 3 |
| item:alibi+nightwatchx2+sightingx4+tracex2 | 18 | 1.07 | 4.08 | +0.51 (2) | +0.90 (1) | −0.48 (2) | 66.7% | 38.9% | 2 |
| item:alibix5+nightwatchx2+refusalx3+sightingx6+trace | 18 | 1.06 | 2.49 | – | – | −0.26 (2) | – | – | 4 |
| item:alibix2+coverage+lamplighterx3+nightwatchx4+sightingx6+trace | 16 | 1.06 | 3.33 | – | – | – | – | – | 2 |
| item:alibix2+lamplighter+nightwatch+sightingx3 | 18 | 1.02 | 3.57 | – | – | −0.54 (2) | – | – | 0 |
| item:alibi+nightwatchx2+sightingx3+tracex2 | 18 | 1.02 | 3.80 | +0.58 (2) | +0.59 (2) | −0.62 (2) | 50.0% | 36.7% | 2 |
| item:alibi+lamplighterx2+nightwatchx2+sightingx5 | 24 | 1.01 | 5.08 | +0.16 (1) | +0.07 (2) | −0.14 (1) | 33.3% | 20.0% | 0 |
| item:alibix4+lamplighter+nightwatch+sightingx3 | 18 | 0.99 | 2.19 | – | – | −0.56 (2) | – | – | 0 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:chronicler+gravedigger+magistratex2+seer+trace | 43 | 0.35 | 0.93 | – | – | – | – | – | 18 |
| npc:alibi+chronicler+magistratex3+nightwatch+refusal+seer | 34 | 0.34 | 2.20 | – | +0.16 (5) | – | 0.0% | 0.0% | 14 |
| npc:clerk+dowserx4+executorx2+locationx2+magistratex3 | 11 | 0.32 | 1.48 | – | – | −0.13 (1) | – | – | 4 |
| npc:archivist+magistratex2 | 16 | 0.31 | 0.93 | +0.29 (2) | +0.17 (2) | −0.19 (1) | 50.0% | 47.5% | 4 |
| player:archivist+dowser+sightingx2 | 12 | 0.29 | 1.29 | +0.09 (4) | – | – | 100.0% | 31.2% | 3 |
| npc:archivist+confessor+nightwatch+seerx2+sighting | 48 | 0.29 | 2.02 | +0.07 (1) | +0.16 (8) | −0.09 (4) | 11.1% | 19.4% | 7 |
| npc:archivist+chronicler+dowser+nightwatch | 23 | 0.22 | 1.36 | – | +0.33 (4) | – | 0.0% | 0.0% | 9 |
| npc:alibi+augurx3+clerk+gravedigger+sighting | 22 | 0.21 | 1.32 | – | – | – | – | – | 7 |
| npc:chronicler+magistratex2+seer+trace | 11 | 0.20 | 0.50 | – | +0.36 (2) | −0.16 (1) | 0.0% | 16.7% | 4 |
| player:archivist+context+location+nightwatch+refusal+rumormonger | 14 | 0.19 | 0.53 | – | +0.10 (1) | – | 0.0% | 0.0% | 1 |
| npc:alibi+refusal+registrar+rumormonger+sighting+trace | 11 | 0.19 | 0.51 | +0.12 (1) | – | −0.11 (2) | 100.0% | 66.7% | 3 |
| npc:augurx3+registrar | 17 | 0.18 | 0.42 | +0.11 (1) | – | – | 100.0% | 50.0% | 13 |
| player:contextx3+dowser+sighting+trace | 20 | 0.18 | 0.43 | +0.05 (2) | +0.05 (4) | −0.05 (1) | 33.3% | 28.3% | 12 |
| npc:archivist+registrar+rumormonger+trace | 16 | 0.17 | 0.48 | – | – | −0.07 (4) | – | – | 5 |
| npc:archivist+magistrate | 18 | 0.17 | 0.35 | +0.13 (1) | +0.10 (1) | −0.16 (1) | 50.0% | 40.0% | 7 |
| npc:archivist+augur+coverage+executor+lamplighterx3+psychologist+rumormonger | 12 | 0.16 | 0.62 | +0.13 (1) | – | – | 100.0% | 50.0% | 4 |
| npc:archivist+dowser | 48 | 0.16 | 1.29 | +0.08 (3) | +0.07 (14) | −0.08 (6) | 17.6% | 29.6% | 11 |
| npc:archivist+dowser+surveyor | 11 | 0.16 | 0.36 | – | +0.06 (4) | – | 0.0% | 5.0% | 3 |
| npc:chronicler+dowser+rumormonger | 16 | 0.15 | 0.28 | – | – | −0.14 (9) | – | – | 3 |
| player:contextx4+sighting+trace | 10 | 0.15 | 0.24 | – | +0.15 (10) | – | 0.0% | 29.0% | 0 |
| npc:confessor+dowserx2+trace | 29 | 0.14 | 0.44 | – | +0.08 (3) | −0.17 (2) | 0.0% | 21.7% | 7 |
| player:alibi+contextx5+sighting+trace | 15 | 0.14 | 0.17 | – | – | – | – | – | 0 |
| player:archivist+context+nightwatch+refusal | 15 | 0.13 | 0.25 | – | – | – | – | – | 3 |
| npc:archivist+dowserx3+magistratex2 | 21 | 0.13 | 0.42 | – | +0.18 (5) | – | 0.0% | 0.0% | 3 |
| npc:archivist+surveyor | 18 | 0.13 | 0.54 | – | +0.10 (5) | −0.17 (1) | 0.0% | 20.0% | 6 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 308.8 | 820.7 | 1360.7 |

Slowest seeds: 100014 (10 NPCs bot, 1361 s), 100015 (10 NPCs bot, 1182 s), 100039 (10 NPCs bot, 1051 s), 100047 (10 NPCs bot, 938 s), 100049 (10 NPCs bot, 890 s), 100041 (10 NPCs bot, 821 s), 100001 (10 NPCs bot, 798 s), 100016 (10 NPCs bot, 772 s), 100028 (10 NPCs bot, 745 s), 100013 (10 NPCs bot, 640 s), 100043 (10 NPCs bot, 637 s), 100022 (10 NPCs bot, 592 s), 100034 (10 NPCs bot, 577 s), 100040 (10 NPCs bot, 570 s), 100010 (10 NPCs bot, 519 s), 100000 (10 NPCs bot, 449 s), 100011 (10 NPCs bot, 415 s), 100046 (10 NPCs bot, 414 s), 100032 (10 NPCs bot, 413 s), 100036 (10 NPCs bot, 395 s)

