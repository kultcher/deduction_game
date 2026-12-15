# Balance sweep report

Records: 50 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `87af3c7465`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 50 | 64.0% (50.1%–75.9%) | 4.04 | 1.00 | 1.70 | 2.62 | 2.0% | 0.20 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 9.44 | 11.4% | 25.6% | 4.18 | 15.8% | 15.4% | 13.2% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=50)

- The Demon's host was executed.: 32 (64.0%)
- Only two townsfolk remain and the Demon still walks among them.: 11 (22.0%)
- No good soul remains.: 7 (14.0%)
- Demon evidence on the board: 100.0% of games; good win rate 64.0% of 50
- Demon evidence reachable: 78.0% of games; good win rate 69.2% of 39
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
| rumormonger | 32 | 2.9 | 6.2% | 18.8% | 100.0% |
| surveyor | 30 | 3.5 | 3.3% | 20.0% | 100.0% |
| registrar | 27 | 2.6 | 29.6% | 7.4% | 92.6% |
| archivist | 25 | 3.1 | 4.0% | 12.0% | 100.0% |
| clerk | 24 | 2.5 | 20.8% | 20.8% | 91.7% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| dowser | 14 | 7 | 0.0% | 64.3% |
| archivist | 13 | 4 | 0.0% | 46.2% |
| confessor | 12 | 5 | 0.0% | 66.7% |
| seer | 11 | 2 | 0.0% | 45.5% |
| lamplighter | 10 | 7 | 0.0% | 40.0% |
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
| No kill night survived since the claim | 7 | 42.9% | – |
| One kill night survived | 21 | 38.1% | 36% |
| Two or more | 5 | 20.0% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 61 | 36 | 59.0% | 65% |
| Mid claim (worth 3) | 82 | 41 | 50.0% | 41% |
| Low claim (worth 2) | 44 | 11 | 25.0% | – |
| Claim worth nothing now (spent, Martyr, ...) | 248 | 33 | 13.3% | – |
| The Warden | 11 | 6 | 54.5% | 22% |
| Never claimed | 276 | 19 | 6.9% | 8% |

- Strong good claimants hanged: 9 of 63 (14.3%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 1.00 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 12, Minion 27, both 0, neither 11 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 21 (0.10 a day across the town; reference about 0.4). Good askers naming evil: 13 of 15 (86.7%) (reference 81%).
- Lookouts kept by the player (bot cells only): 117; saw someone 82; saw the Demon 40.
- Vouches for a claim: 0.52 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.44 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 1.
- Readings about others doubted: 0.68 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 27.20 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.02 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 15 of 35 (42.9%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=50 games, 1980 good votes)

- Yes: 853 (43.1%). Close: 214 (10.8%). Pivotal: 318 (16.1%); close and pivotal: 35 (1.8%).
- After a case about the nominee that day: 737 votes, 469 (63.6%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 584 | 122 |
| prefers_block | 125 | 35 |
| shared_execution_priority | 90 | 20 |
| town_pressure | 54 | 13 |
| player_votes_yes | 51 | 15 |
| revenant_curse | 45 | 0 |
| player_votes_no | 35 | 1 |
| self_nomination | 30 | 1 |
| trusts_nominee | 11 | 1 |
| gravedigger_wants_hanging | 7 | 2 |
| resentment | 1 | 0 |
| ill_omened_cost | 1 | 0 |

## Marked watch

- Games with Marked dealt: 10; with an evil Marked claim: 2.
- (a) The real holder was never hanged: 2 of 2 games with an evil Marked claim; 8 of 10 Marked games in all.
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
| dowser | 877 | 0.36 | 2.16 | +0.38 (90) | +0.30 (177) | −0.40 (92) | 33.7% | 28.8% | 189 |
| gravedigger | 568 | 0.29 | 2.93 | +0.15 (41) | +0.16 (55) | −0.17 (75) | 42.7% | 42.7% | 212 |
| martyr | 348 | 0.28 | 2.30 | – | – | −0.19 (69) | – | – | 142 |
| veteran | 176 | 0.25 | 1.54 | +0.54 (17) | +0.36 (18) | −0.15 (34) | 48.6% | 46.8% | 44 |
| archivist | 4628 | 0.25 | 2.67 | +0.57 (212) | +0.49 (489) | −0.16 (915) | 30.2% | 33.5% | 1168 |
| chronicler | 429 | 0.25 | 2.70 | +0.21 (45) | +0.13 (56) | −0.18 (35) | 44.6% | 39.7% | 200 |
| rumormonger | 4728 | 0.24 | 3.78 | +0.15 (939) | +0.13 (1438) | −0.46 (230) | 39.5% | 37.0% | 1193 |
| monitor | 239 | 0.22 | 1.86 | +0.12 (28) | +0.16 (54) | −0.24 (33) | 34.1% | 37.2% | 54 |
| magistrate | 538 | 0.21 | 1.89 | +0.13 (42) | +0.21 (84) | −0.18 (49) | 33.3% | 33.1% | 177 |
| secret_claim | 1975 | 0.20 | 5.76 | – | – | −0.11 (450) | – | – | 527 |
| surveyor | 3531 | 0.20 | 3.52 | +0.23 (427) | +0.19 (679) | −0.16 (475) | 38.6% | 36.4% | 897 |
| nightwatch | 28 | 0.18 | 0.38 | +0.26 (10) | +0.31 (1) | −0.13 (1) | 90.9% | 36.0% | 0 |
| confessor | 1172 | 0.18 | 1.71 | +0.15 (176) | +0.12 (388) | −0.47 (69) | 31.2% | 30.4% | 277 |
| augur | 15 | 0.17 | 0.67 | – | +0.06 (1) | −0.10 (2) | 0.0% | 20.0% | 8 |
| gift_hint | 763 | 0.15 | 0.41 | +0.06 (147) | +0.05 (275) | – | 34.8% | 34.2% | 78 |
| trace | 11 | 0.13 | 0.26 | +0.17 (3) | +0.06 (4) | – | 42.9% | 34.7% | 4 |
| psychologist | 105 | 0.12 | 0.55 | – | +0.27 (13) | −0.08 (11) | 0.0% | 27.1% | 21 |
| claim | 485 | 0.12 | 4.82 | – | – | −0.35 (2) | – | – | 0 |
| clerk | 2270 | 0.11 | 1.44 | +0.07 (319) | +0.07 (586) | −0.18 (174) | 35.2% | 34.0% | 477 |
| sighting | 21 | 0.10 | 0.15 | +0.13 (1) | +0.08 (1) | −0.09 (3) | 50.0% | 33.3% | 0 |
| seer | 406 | 0.09 | 0.35 | +0.10 (30) | +0.11 (115) | −0.08 (70) | 20.7% | 35.3% | 56 |
| registrar | 77 | 0.08 | 0.91 | +0.12 (1) | +0.12 (2) | – | 33.3% | 25.0% | 4 |
| executor | 22 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 617 | 0.35 | 2.16 | +0.32 (62) | +0.28 (130) | −0.40 (67) | 32.3% | 29.3% | 132 |
| gravedigger | 416 | 0.31 | 2.93 | +0.15 (35) | +0.16 (51) | −0.18 (43) | 40.7% | 40.7% | 169 |
| martyr | 248 | 0.30 | 2.30 | – | – | −0.21 (46) | – | – | 105 |
| archivist | 1818 | 0.25 | 2.67 | +0.56 (69) | +0.50 (159) | −0.16 (290) | 30.3% | 30.4% | 623 |
| rumormonger | 1921 | 0.24 | 3.08 | +0.16 (304) | +0.14 (512) | −0.45 (79) | 37.3% | 34.7% | 656 |
| veteran | 102 | 0.23 | 1.21 | +0.55 (7) | +0.31 (10) | −0.16 (20) | 41.2% | 47.0% | 31 |
| monitor | 205 | 0.23 | 1.86 | +0.13 (25) | +0.19 (42) | −0.21 (28) | 37.3% | 38.0% | 47 |
| chronicler | 311 | 0.23 | 2.01 | +0.24 (34) | +0.13 (43) | −0.16 (21) | 44.2% | 37.4% | 146 |
| magistrate | 376 | 0.23 | 1.89 | +0.13 (27) | +0.17 (60) | −0.22 (32) | 31.0% | 32.5% | 130 |
| secret_claim | 862 | 0.21 | 5.76 | – | – | −0.12 (169) | – | – | 301 |
| surveyor | 1409 | 0.19 | 3.52 | +0.22 (131) | +0.17 (234) | −0.13 (158) | 35.9% | 35.4% | 505 |
| confessor | 824 | 0.18 | 1.71 | +0.15 (116) | +0.12 (279) | −0.44 (44) | 29.4% | 28.2% | 193 |
| nightwatch | 28 | 0.18 | 0.38 | +0.26 (10) | +0.31 (1) | −0.13 (1) | 90.9% | 36.0% | 0 |
| augur | 15 | 0.17 | 0.67 | – | +0.06 (1) | −0.10 (2) | 0.0% | 20.0% | 8 |
| gift_hint | 273 | 0.14 | 0.41 | +0.06 (42) | +0.05 (88) | – | 32.3% | 33.7% | 42 |
| psychologist | 89 | 0.13 | 0.55 | – | +0.27 (13) | −0.08 (11) | 0.0% | 27.1% | 21 |
| trace | 11 | 0.13 | 0.26 | +0.17 (3) | +0.06 (4) | – | 42.9% | 34.7% | 4 |
| claim | 220 | 0.13 | 4.82 | – | – | −0.35 (2) | – | – | 0 |
| clerk | 770 | 0.12 | 1.21 | +0.08 (90) | +0.08 (176) | −0.23 (44) | 33.8% | 32.7% | 238 |
| sighting | 21 | 0.10 | 0.15 | +0.13 (1) | +0.08 (1) | −0.09 (3) | 50.0% | 33.3% | 0 |
| seer | 218 | 0.09 | 0.22 | +0.10 (16) | +0.11 (50) | −0.08 (40) | 24.2% | 36.6% | 34 |
| registrar | 47 | 0.09 | 0.91 | +0.12 (1) | +0.12 (2) | – | 33.3% | 25.0% | 4 |
| executor | 12 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 39.2% / 36.6% (661) | – | 29.0% / 26.6% (155) | – | 27.9% of 226 | 22.2% of 72 | 93 (−0.77) / 24 (+0.31) | 23 (−0.52) / 11 (+0.50) |
| archivist | 48.6% / 33.7% (138) | 0.0% / 29.0% (7) | 2.4% / 25.1% (83) | – | 32.2% of 550 | 36.1% of 285 | 60 (−0.16) / 8 (+0.17) | 24 (−0.12) / 9 (+0.18) |
| surveyor | 46.2% / 41.5% (264) | – | 8.9% / 19.3% (101) | – | 33.8% of 391 | 29.5% of 88 | 48 (−0.06) / 1 (+0.06) | 11 (−0.06) / 0 |
| secret_claim | – | – | – | – | 46.8% of 124 | 33.6% of 330 | 0 / 32 (+0.45) | 0 / 75 (+1.05) |
| confessor | 45.7% / 33.9% (116) | – | 22.6% / 25.8% (279) | – | 17.6% of 85 | 40.8% of 71 | 18 (−0.16) / 7 (+0.15) | 49 (−0.16) / 6 (+0.36) |
| clerk | 47.9% / 38.3% (146) | 8.1% / 22.2% (37) | 20.5% / 27.5% (83) | – | 5.5% of 91 | 45.3% of 53 | 52 (−0.07) / 8 (+0.21) | 20 (−0.06) / 9 (+0.21) |
| dowser | 46.5% / 34.6% (71) | – | 24.0% / 26.3% (121) | – | 23.1% of 134 | 26.5% of 136 | 10 (−0.27) / 1 (+0.05) | 11 (−0.07) / 1 (+1.82) |
| gravedigger | 40.7% / 40.7% (86) | – | – | – | 31.9% of 47 | 35.0% of 80 | 16 (−0.21) / 7 (+1.98) | 2 (−0.05) / 9 (+1.51) |
| magistrate | 38.1% / 29.6% (21) | 41.7% / 45.8% (12) | 25.9% / 30.7% (54) | – | 23.9% of 92 | 28.1% of 32 | 9 (−0.27) / 4 (+0.37) | 14 (−0.13) / 7 (+0.20) |
| chronicler | 51.0% / 41.0% (49) | – | 32.1% / 31.0% (28) | – | 38.6% of 44 | 26.7% of 15 | 16 (−0.56) / 2 (+0.10) | 9 (−0.30) / 2 (+1.21) |
| gift_hint | 42.4% / 44.3% (66) | – | 21.9% / 22.8% (64) | – | – | – | 60 (−0.28) / 0 | 41 (−0.30) / 0 |
| martyr | – | – | – | – | 35.3% of 85 | 66.7% of 3 | 0 / 19 (+1.08) | 0 / 2 (+0.84) |
| claim | – | – | – | – | – | 25.0% of 8 | 8 (−0.07) / 143 (+0.10) | 4 (−0.07) / 57 (+0.19) |
| seer | 28.1% / 38.4% (57) | – | 0.0% / 24.8% (9) | – | 40.8% of 98 | – | 10 (−0.12) / 8 (+0.09) | 0 / 2 (+0.08) |
| monitor | 37.8% / 41.9% (37) | – | 36.7% / 33.3% (30) | – | 38.3% of 60 | 55.6% of 9 | 11 (−0.82) / 3 (+0.26) | 1 (−0.37) / 7 (+0.16) |
| veteran | 41.2% / 47.0% (17) | – | – | – | 44.4% of 45 | – | 9 (−0.37) / 0 | – |
| psychologist | 0.0% / 23.8% (4) | – | 0.0% / 28.6% (9) | – | 33.3% of 9 | 40.0% of 20 | 14 (−0.10) / 0 | 12 (−0.09) / 0 |
| registrar | 33.3% / 25.0% (3) | – | – | – | 0.0% of 1 | – | 22 (−0.06) / 0 | 11 (−0.06) / 0 |
| nightwatch | 90.9% / 36.0% (11) | – | – | – | 6.2% of 16 | – | 1 (−0.06) / 0 | – |
| sighting | 50.0% / 33.3% (2) | – | – | – | 23.1% of 13 | – | 0 / 4 (+0.09) | 0 / 2 (+0.07) |
| augur | 0.0% / 20.0% (1) | – | – | – | 33.3% of 3 | 100.0% of 1 | 1 (−0.63) / 0 | 0 / 1 (+0.07) |
| executor | – | – | – | – | – | – | 10 (−0.06) / 0 | 2 (−0.07) / 0 |
| trace | – | – | – | 42.9% / 34.7% (7) | – | – | – | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibix2+lamplighterx2+nightwatchx3+sightingx3+trace | 34 | 1.81 | 4.89 | – | +0.25 (2) | −0.70 (3) | 0.0% | 22.5% | 8 |
| item:alibix4+lamplighterx2+nightwatchx2+sightingx6 | 18 | 1.64 | 4.40 | – | – | −0.72 (2) | – | – | 2 |
| core:archivist+dowserx2+magistratex2+surveyor | 18 | 1.49 | 2.95 | – | – | −1.07 (2) | – | – | 8 |
| item:alibix4+lamplighter+nightwatchx4+refusalx2+sightingx9+tracex2 | 17 | 1.35 | 3.92 | – | – | – | – | – | 6 |
| item:alibix4+coverage+refusalx2+sightingx10+trace | 18 | 1.30 | 2.36 | – | – | – | – | – | 2 |
| item:alibi+lamplighterx3+nightwatchx3+sightingx7 | 17 | 1.26 | 3.05 | – | +0.25 (1) | – | 0.0% | 0.0% | 0 |
| item:alibix3+nightwatchx3+sightingx5+trace | 18 | 1.20 | 3.66 | – | – | – | – | – | 2 |
| item:alibix4+nightwatchx2+sightingx5+tracex2 | 43 | 1.19 | 3.08 | +0.09 (1) | – | −0.14 (3) | 100.0% | 33.3% | 4 |
| item:alibix2+lamplighterx3+nightwatchx2+refusal+sightingx8+trace | 18 | 1.19 | 3.29 | – | – | – | – | – | 2 |
| item:alibix2+nightwatchx2+sightingx3 | 18 | 1.18 | 3.50 | – | +0.63 (2) | −0.87 (2) | 0.0% | 22.5% | 2 |
| core:alibi+archivist+coverage+lamplighterx2+monitor+refusal+rumormonger+sightingx5+surveyor | 16 | 1.17 | 3.62 | +2.42 (2) | – | – | 100.0% | 41.7% | 0 |
| item:alibix4+nightwatchx2+sightingx7+tracex2 | 27 | 1.16 | 2.24 | – | – | – | – | – | 3 |
| item:alibi+lamplighterx2+nightwatchx2+sightingx2+trace | 17 | 1.12 | 4.96 | – | +0.41 (1) | −0.46 (4) | 0.0% | 33.3% | 2 |
| item:alibi+lamplighterx2+nightwatchx2+sightingx6 | 27 | 1.11 | 3.16 | – | +0.17 (3) | – | 0.0% | 0.0% | 0 |
| item:alibix3+lamplighterx3+sightingx16+trace | 18 | 1.11 | 4.06 | – | – | – | – | – | 2 |
| item:alibi+lamplighterx2+nightwatchx2+trace | 15 | 1.10 | 4.70 | – | +0.35 (1) | −0.44 (3) | 0.0% | 33.3% | 2 |
| item:alibix6+lamplighterx4+sightingx19+trace | 18 | 1.07 | 3.74 | – | – | – | – | – | 4 |
| item:alibix2+lamplighterx3+nightwatchx2+refusal+sightingx7+trace | 18 | 1.06 | 3.51 | – | – | – | – | – | 2 |
| item:alibi+coverage+lamplighterx2+refusal+sightingx5 | 17 | 1.01 | 4.39 | – | +0.32 (2) | −0.84 (2) | 0.0% | 20.0% | 0 |
| item:alibix3+lamplighter+nightwatchx3+refusalx2+sightingx8+tracex2 | 26 | 1.01 | 2.76 | – | – | – | – | – | 3 |
| item:alibix3+lamplighterx2+nightwatchx2+sightingx5 | 17 | 0.97 | 3.48 | – | +0.61 (1) | −0.16 (1) | 0.0% | 33.3% | 1 |
| item:alibix3+lamplighterx4+refusal+sightingx10 | 18 | 0.96 | 1.75 | – | – | – | – | – | 4 |
| item:alibix3+nightwatchx2+sightingx2+tracex2 | 17 | 0.93 | 2.23 | – | – | −0.46 (2) | – | – | 2 |
| item:alibix2+lamplighterx3+refusal+sightingx8 | 18 | 0.90 | 3.10 | – | – | −0.43 (2) | – | – | 2 |
| item:alibix5+lamplighterx3+nightwatchx2+sightingx4+trace | 18 | 0.90 | 2.78 | – | – | −0.52 (2) | – | – | 2 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:archivist+claim+lamplighterx2+location+magistrate+nightwatchx2+refusal+rumormonger+trace | 28 | 0.30 | 2.04 | +0.10 (2) | +0.16 (2) | −0.16 (1) | 50.0% | 33.3% | 4 |
| npc:archivist+nightwatch+trace | 11 | 0.25 | 1.04 | – | – | – | – | – | 4 |
| npc:archivist+chronicler+nightwatchx4+registrarx2+seerx2+sighting | 16 | 0.20 | 0.49 | +0.13 (1) | – | – | 100.0% | 100.0% | 3 |
| npc:alibi+dowser+nightwatch+registrarx3+tracex2 | 14 | 0.18 | 0.72 | +0.13 (3) | +0.14 (3) | – | 50.0% | 50.0% | 3 |
| player:contextx5+sighting+trace | 17 | 0.18 | 0.25 | – | – | – | – | – | 17 |
| npc:archivist+dowser+gravedigger+refusalx2+registrarx3+rumormonger+trace | 23 | 0.18 | 0.57 | +0.11 (2) | +0.11 (1) | – | 66.7% | 30.6% | 2 |
| npc:clerk+confessor+dowserx2+registrar | 42 | 0.17 | 0.86 | – | +0.11 (3) | −0.12 (4) | 0.0% | 27.8% | 12 |
| npc:archivist+chronicler+monitor+registrar | 30 | 0.16 | 0.67 | +0.09 (2) | – | −0.11 (4) | 100.0% | 58.3% | 4 |
| player:contextx3+dowser+sighting+trace | 20 | 0.14 | 0.43 | – | +0.05 (4) | −0.05 (1) | 0.0% | 18.8% | 11 |
| npc:registrar+seerx2+sighting+surveyor | 13 | 0.14 | 0.33 | – | +0.08 (2) | −0.07 (2) | 0.0% | 50.0% | 2 |
| npc:alibi+archivist+clerk+magistratex2+rumormonger+sighting | 18 | 0.14 | 0.30 | – | +0.17 (1) | – | 0.0% | 0.0% | 3 |
| npc:archivist+clerk+nightwatchx2+rumormonger | 43 | 0.14 | 0.36 | +0.23 (2) | +0.07 (4) | – | 33.3% | 41.4% | 7 |
| npc:archivist+seerx2+sighting | 16 | 0.13 | 0.23 | +0.16 (2) | – | −0.06 (4) | 100.0% | 30.9% | 0 |
| npc:dowser+surveyor | 32 | 0.13 | 0.38 | – | +0.14 (6) | −0.12 (2) | 0.0% | 16.7% | 11 |
| player:archivist+contextx2+dowser+trace | 18 | 0.13 | 0.43 | +0.06 (2) | +0.05 (1) | −0.13 (3) | 66.7% | 46.7% | 8 |
| npc:dowser+seerx2 | 24 | 0.12 | 0.26 | +0.07 (1) | +0.06 (1) | – | 50.0% | 40.0% | 3 |
| npc:claim+clerk+dowserx2+location+nightwatch+refusalx2+seer | 23 | 0.11 | 0.45 | – | +0.06 (6) | −0.13 (3) | 0.0% | 21.7% | 1 |
| player:contextx2+trace | 29 | 0.10 | 0.13 | +0.11 (17) | +0.05 (1) | – | 94.4% | 41.0% | 11 |
| npc:archivist+dowser | 37 | 0.10 | 0.32 | +0.06 (4) | +0.07 (4) | −0.10 (5) | 50.0% | 24.2% | 9 |
| npc:archivist+seer | 32 | 0.10 | 0.21 | – | +0.06 (2) | – | 0.0% | 28.6% | 13 |
| player:archivist+dowser+refusal+sighting | 12 | 0.08 | 0.18 | – | +0.11 (2) | −0.05 (1) | 0.0% | 29.2% | 4 |
| player:contextx2+nightwatch+trace | 10 | 0.07 | 0.09 | – | – | – | – | – | 10 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 279.2 | 780.1 | 953.3 |

Slowest seeds: 100046 (10 NPCs bot, 953 s), 100001 (10 NPCs bot, 868 s), 100013 (10 NPCs bot, 785 s), 100035 (10 NPCs bot, 782 s), 100043 (10 NPCs bot, 781 s), 100047 (10 NPCs bot, 780 s), 100042 (10 NPCs bot, 760 s), 100008 (10 NPCs bot, 685 s), 100041 (10 NPCs bot, 677 s), 100011 (10 NPCs bot, 609 s), 100032 (10 NPCs bot, 587 s), 100034 (10 NPCs bot, 568 s), 100005 (10 NPCs bot, 449 s), 100049 (10 NPCs bot, 442 s), 100027 (10 NPCs bot, 441 s), 100004 (10 NPCs bot, 436 s), 100039 (10 NPCs bot, 420 s), 100040 (10 NPCs bot, 408 s), 100022 (10 NPCs bot, 394 s), 100012 (10 NPCs bot, 384 s)

