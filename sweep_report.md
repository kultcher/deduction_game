# Balance sweep report

Records: 49 games, 1 failed, 0 stuck (left out of the rates). Commit(s): `05bc4de7cd`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 49 | 79.6% (66.4%–88.5%) | 3.90 | 0.69 | 1.84 | 2.32 | 2.0% | 0.14 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 7.90 | 8.5% | 25.1% | 3.61 | 9.6% | 9.9% | 7.6% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=49)

- The Demon's host was executed.: 39 (79.6%)
- Only two townsfolk remain and the Demon still walks among them.: 5 (10.2%)
- No good soul remains.: 5 (10.2%)
- Demon evidence on the board: 100.0% of games; good win rate 79.6% of 49
- Demon evidence reachable: 77.6% of games; good win rate 81.6% of 38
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
| rumormonger | 32 | 3.6 | 6.2% | 12.5% | 100.0% |
| surveyor | 29 | 2.9 | 6.9% | 10.3% | 96.6% |
| registrar | 26 | 2.3 | 30.8% | 3.8% | 80.8% |
| archivist | 25 | 2.9 | 12.0% | 20.0% | 92.0% |
| clerk | 23 | 2.9 | 4.3% | 13.0% | 100.0% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| dowser | 14 | 7 | 0.0% | 78.6% |
| archivist | 13 | 4 | 0.0% | 61.5% |
| confessor | 12 | 5 | 0.0% | 66.7% |
| registrar | 11 | 5 | 0.0% | 63.6% |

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
| No kill night survived since the claim | 5 | 0.0% | – |
| One kill night survived | 13 | 46.2% | 36% |
| Two or more | 2 | 100.0% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 50 | 35 | 70.0% | 65% |
| Mid claim (worth 3) | 77 | 33 | 42.9% | 41% |
| Low claim (worth 2) | 34 | 11 | 32.4% | – |
| Claim worth nothing now (spent, Martyr, ...) | 257 | 29 | 11.3% | – |
| The Warden | 8 | 5 | 62.5% | 22% |
| Never claimed | 287 | 23 | 8.0% | 8% |

- Strong good claimants hanged: 4 of 58 (6.9%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.69 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 12, Minion 15, both 0, neither 7 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 29 (0.15 a day across the town; reference about 0.4). Good askers naming evil: 24 of 24 (100.0%) (reference 81%).
- Lookouts kept by the player (bot cells only): 108; saw someone 76; saw the Demon 39.
- Vouches for a claim: 0.31 a game; window alibis for the nominee: 0.02 a game; other exonerations: 0.35 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 4.
- Readings about others doubted: 0.73 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 25.96 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.08 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 14 of 34 (41.2%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=49 games, 1608 good votes)

- Yes: 717 (44.6%). Close: 179 (11.1%). Pivotal: 282 (17.5%); close and pivotal: 34 (2.1%).
- After a case about the nominee that day: 623 votes, 438 (70.3%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 576 | 106 |
| shared_execution_priority | 87 | 19 |
| town_pressure | 72 | 16 |
| prefers_block | 51 | 29 |
| player_votes_yes | 44 | 9 |
| revenant_curse | 35 | 1 |
| self_nomination | 20 | 1 |
| player_votes_no | 16 | 2 |
| trusts_nominee | 6 | 0 |
| gravedigger_wants_hanging | 5 | 0 |
| ill_omened_cost | 3 | 1 |

## Marked watch

- Games with Marked dealt: 9; with an evil Marked claim: 2.
- (a) The real holder was never hanged: 1 of 2 games with an evil Marked claim; 8 of 9 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 1 | +0.049 | 0 | 1 | 1 |
| Minion | 0 | — | 0 | 0 | 0 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (49 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 640 | 0.36 | 3.06 | +0.46 (61) | +0.43 (111) | −0.33 (92) | 35.5% | 29.9% | 88 |
| gravedigger | 562 | 0.30 | 3.20 | +0.13 (45) | +0.15 (93) | −0.23 (40) | 32.6% | 32.6% | 243 |
| monitor | 135 | 0.29 | 2.13 | +0.09 (4) | +0.38 (14) | −0.13 (17) | 22.2% | 33.2% | 38 |
| martyr | 439 | 0.28 | 2.13 | – | – | −0.19 (58) | – | – | 202 |
| archivist | 4546 | 0.27 | 2.69 | +0.52 (213) | +0.56 (444) | −0.17 (866) | 32.4% | 33.4% | 1148 |
| chronicler | 653 | 0.26 | 2.27 | +0.33 (42) | +0.26 (64) | −0.18 (47) | 39.6% | 37.6% | 308 |
| rumormonger | 4800 | 0.25 | 4.61 | +0.15 (923) | +0.14 (1514) | −0.47 (226) | 37.9% | 35.9% | 1201 |
| secret_claim | 2398 | 0.25 | 5.67 | – | – | −0.13 (412) | – | – | 729 |
| veteran | 18 | 0.22 | 0.41 | +0.37 (2) | – | −0.13 (2) | 100.0% | 83.3% | 12 |
| surveyor | 3678 | 0.21 | 3.48 | +0.25 (386) | +0.20 (706) | −0.16 (499) | 35.3% | 34.4% | 909 |
| confessor | 1221 | 0.21 | 1.96 | +0.14 (164) | +0.13 (414) | −0.54 (75) | 28.4% | 30.6% | 299 |
| magistrate | 405 | 0.20 | 2.01 | +0.51 (18) | +0.17 (61) | −0.20 (41) | 22.8% | 27.8% | 149 |
| nightwatch | 48 | 0.18 | 0.44 | +0.31 (15) | +0.34 (1) | −0.13 (7) | 93.8% | 38.1% | 0 |
| claim | 513 | 0.18 | 4.80 | – | – | −0.28 (10) | – | – | 13 |
| gift_hint | 570 | 0.14 | 0.41 | +0.05 (131) | +0.05 (235) | – | 35.8% | 33.8% | 46 |
| augur | 32 | 0.13 | 0.49 | +0.11 (3) | +0.20 (4) | −0.15 (1) | 42.9% | 38.1% | 14 |
| sighting | 39 | 0.13 | 0.94 | +0.30 (4) | +0.05 (1) | −0.11 (5) | 80.0% | 41.4% | 2 |
| trace | 1 | 0.12 | 0.12 | – | +0.12 (1) | – | 0.0% | 37.5% | 0 |
| clerk | 2517 | 0.11 | 1.10 | +0.07 (332) | +0.07 (710) | −0.19 (202) | 31.9% | 32.2% | 460 |
| psychologist | 118 | 0.11 | 0.56 | +0.34 (6) | +0.28 (5) | – | 54.5% | 19.4% | 15 |
| seer | 233 | 0.10 | 0.47 | +0.09 (15) | +0.11 (72) | −0.08 (43) | 17.2% | 32.6% | 20 |
| registrar | 67 | 0.06 | 0.07 | – | – | – | – | – | 0 |
| executor | 50 | 0.06 | 0.08 | – | – | – | – | – | 0 |
| sexton | 1 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 444 | 0.37 | 2.46 | +0.35 (40) | +0.40 (95) | −0.38 (65) | 29.6% | 28.8% | 60 |
| gravedigger | 438 | 0.30 | 3.20 | +0.12 (35) | +0.15 (79) | −0.23 (26) | 30.7% | 30.7% | 190 |
| monitor | 135 | 0.29 | 2.13 | +0.09 (4) | +0.38 (14) | −0.13 (17) | 22.2% | 33.2% | 38 |
| martyr | 325 | 0.28 | 1.82 | – | – | −0.19 (40) | – | – | 157 |
| chronicler | 349 | 0.26 | 2.08 | +0.29 (14) | +0.24 (30) | −0.19 (21) | 31.8% | 36.5% | 189 |
| archivist | 1852 | 0.26 | 2.21 | +0.50 (59) | +0.55 (164) | −0.17 (301) | 26.5% | 30.6% | 615 |
| rumormonger | 1852 | 0.24 | 3.59 | +0.14 (264) | +0.12 (487) | −0.36 (67) | 35.2% | 32.8% | 667 |
| secret_claim | 1121 | 0.23 | 5.67 | – | – | −0.13 (146) | – | – | 442 |
| veteran | 18 | 0.22 | 0.41 | +0.37 (2) | – | −0.13 (2) | 100.0% | 83.3% | 12 |
| confessor | 915 | 0.21 | 1.96 | +0.14 (121) | +0.13 (323) | −0.58 (49) | 27.3% | 29.5% | 226 |
| surveyor | 1480 | 0.20 | 2.47 | +0.23 (130) | +0.19 (272) | −0.14 (157) | 32.3% | 32.6% | 495 |
| magistrate | 377 | 0.20 | 2.01 | +0.57 (14) | +0.17 (58) | −0.21 (38) | 19.4% | 26.7% | 140 |
| nightwatch | 48 | 0.18 | 0.44 | +0.31 (15) | +0.34 (1) | −0.13 (7) | 93.8% | 38.1% | 0 |
| gift_hint | 160 | 0.15 | 0.41 | +0.05 (37) | +0.05 (50) | – | 42.5% | 39.1% | 14 |
| claim | 218 | 0.14 | 3.22 | – | – | −0.23 (2) | – | – | 7 |
| augur | 20 | 0.14 | 0.49 | +0.11 (1) | +0.30 (2) | −0.15 (1) | 33.3% | 35.6% | 10 |
| sighting | 39 | 0.13 | 0.94 | +0.30 (4) | +0.05 (1) | −0.11 (5) | 80.0% | 41.4% | 2 |
| psychologist | 88 | 0.12 | 0.56 | +0.34 (6) | +0.28 (5) | – | 54.5% | 19.4% | 15 |
| clerk | 858 | 0.12 | 1.06 | +0.07 (91) | +0.08 (213) | −0.20 (45) | 29.9% | 28.4% | 253 |
| trace | 1 | 0.12 | 0.12 | – | +0.12 (1) | – | 0.0% | 37.5% | 0 |
| seer | 184 | 0.10 | 0.46 | +0.09 (15) | +0.10 (50) | −0.09 (35) | 23.1% | 32.4% | 16 |
| registrar | 30 | 0.06 | 0.07 | – | – | – | – | – | 0 |
| executor | 27 | 0.06 | 0.08 | – | – | – | – | – | 0 |
| sexton | 1 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| archivist | 47.2% / 38.1% (125) | 0.0% / 33.2% (6) | 0.0% / 20.2% (92) | – | 32.2% of 583 | 31.4% of 312 | 45 (−0.20) / 10 (+0.26) | 14 (−0.06) / 9 (+0.21) |
| rumormonger | 37.1% / 35.1% (652) | – | 22.2% / 18.0% (99) | – | 28.0% of 225 | 8.9% of 45 | 107 (−0.64) / 33 (+0.35) | 9 (−0.35) / 15 (+0.61) |
| surveyor | 38.6% / 36.0% (303) | – | 13.1% / 22.3% (99) | – | 30.9% of 408 | 34.8% of 89 | 68 (−0.06) / 2 (+0.08) | 16 (−0.06) / 0 |
| secret_claim | – | – | – | – | 37.1% of 35 | 25.6% of 519 | 0 / 6 (+0.52) | 0 / 119 (+1.04) |
| confessor | 41.3% / 36.9% (155) | – | 19.7% / 25.5% (289) | – | 14.8% of 88 | 50.7% of 71 | 24 (−0.18) / 5 (+0.50) | 47 (−0.12) / 10 (+0.92) |
| clerk | 48.7% / 36.5% (152) | 4.1% / 21.9% (49) | 14.6% / 19.6% (103) | – | 6.2% of 80 | 41.7% of 48 | 75 (−0.06) / 9 (+0.22) | 37 (−0.06) / 8 (+0.21) |
| dowser | 42.4% / 32.2% (59) | – | 19.7% / 26.1% (76) | – | 23.3% of 90 | 31.4% of 140 | 6 (−0.40) / 0 | 12 (−0.07) / 1 (+1.90) |
| gravedigger | 41.8% / 41.8% (55) | – | 20.3% / 20.3% (59) | – | 30.8% of 52 | 30.3% of 33 | 16 (−0.20) / 5 (+2.98) | 21 (−0.12) / 7 (+0.81) |
| magistrate | 39.3% / 25.5% (28) | 28.6% / 46.4% (7) | 2.7% / 23.7% (37) | – | 18.5% of 92 | 42.5% of 40 | 17 (−0.20) / 0 | 4 (−0.06) / 5 (+0.20) |
| chronicler | 46.7% / 48.8% (30) | – | 0.0% / 10.0% (14) | – | 35.0% of 40 | 19.4% of 36 | 16 (−0.35) / 5 (+0.50) | 11 (−0.35) / 8 (+0.36) |
| martyr | – | – | – | – | 26.9% of 104 | – | 3 (−0.06) / 24 (+0.88) | – |
| claim | – | – | – | – | – | 22.2% of 9 | 1 (−0.07) / 147 (+0.10) | 7 (−0.08) / 47 (+0.23) |
| seer | 28.3% / 35.1% (53) | – | 0.0% / 20.2% (12) | – | 41.7% of 84 | – | 11 (−0.17) / 7 (+0.14) | 0 / 1 (+0.08) |
| gift_hint | 51.5% / 47.0% (66) | – | 14.3% / 14.3% (21) | – | – | – | 33 (−0.32) / 0 | 26 (−0.31) / 0 |
| monitor | 22.2% / 33.2% (18) | – | – | – | 29.8% of 57 | 0.0% of 5 | 7 (−1.24) / 4 (+0.49) | 0 / 6 (+0.15) |
| psychologist | 54.5% / 19.4% (11) | – | – | – | 0.0% of 17 | – | 34 (−0.09) / 0 | 11 (−0.07) / 0 |
| nightwatch | 93.8% / 38.1% (16) | – | – | – | 23.3% of 30 | – | 2 (−0.06) / 0 | – |
| sighting | 80.0% / 41.4% (5) | – | – | – | 27.8% of 18 | – | 0 / 12 (+0.09) | 0 / 2 (+0.08) |
| registrar | – | – | – | – | – | – | 22 (−0.06) / 0 | 2 (−0.06) / 0 |
| executor | – | – | – | – | – | – | 16 (−0.06) / 0 | 11 (−0.05) / 0 |
| augur | 33.3% / 35.6% (3) | – | – | – | 50.0% of 2 | 0.0% of 2 | 2 (−0.12) / 0 | 0 / 1 (+0.16) |
| veteran | 100.0% / 83.3% (2) | – | – | – | 66.7% of 3 | – | 1 (−0.41) / 0 | – |
| trace | – | – | – | 0.0% / 37.5% (1) | – | – | – | – |
| sexton | – | – | – | – | – | – | 1 (−0.06) / 0 | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibix6+lamplighter+nightwatchx2+sightingx6 | 18 | 1.74 | 3.47 | – | – | – | – | – | 2 |
| item:alibix4+lamplighter+nightwatchx2+sightingx4 | 36 | 1.49 | 3.38 | – | – | −0.72 (4) | – | – | 0 |
| item:alibix5+lamplighter+nightwatchx2+sightingx4 | 27 | 1.46 | 3.72 | – | – | −0.74 (3) | – | – | 0 |
| item:alibix6+nightwatchx3+refusal+sightingx5+trace | 18 | 1.46 | 4.98 | – | – | −0.64 (2) | – | – | 3 |
| item:alibix3+nightwatchx2+refusal+sightingx4+trace | 18 | 1.36 | 3.69 | – | – | – | – | – | 4 |
| item:alibix3+lamplighter+nightwatchx2+sightingx3 | 18 | 1.34 | 2.95 | – | – | −0.58 (2) | – | – | 0 |
| item:alibix5+nightwatchx3+refusal+sightingx6+trace | 18 | 1.33 | 4.92 | +0.32 (3) | – | – | 100.0% | 83.3% | 4 |
| item:alibix5+lamplighter+nightwatchx2+sightingx3 | 18 | 1.32 | 3.01 | – | – | −0.57 (2) | – | – | 0 |
| item:alibix2+lamplighterx2+nightwatchx3+sightingx9 | 17 | 1.31 | 4.34 | – | +0.38 (1) | – | 0.0% | 0.0% | 0 |
| item:alibix2+lamplighterx3+nightwatchx3+sightingx4 | 18 | 1.29 | 4.56 | – | – | – | – | – | 2 |
| item:alibix2+lamplighterx2+nightwatchx3+sightingx7 | 18 | 1.27 | 4.29 | – | +0.35 (2) | – | 0.0% | 0.0% | 0 |
| item:alibix4+lamplighterx3+sightingx11+trace | 26 | 1.27 | 5.44 | – | – | – | – | – | 4 |
| item:alibi+lamplighterx2+nightwatchx3+sightingx5+trace | 35 | 1.24 | 3.15 | – | +0.07 (1) | −1.17 (4) | 0.0% | 25.0% | 4 |
| item:magistratex5 | 16 | 1.15 | 3.21 | +0.89 (1) | +1.08 (1) | – | 50.0% | 50.0% | 12 |
| item:alibix2+coverage+lamplighterx3+nightwatchx3+sightingx7+trace | 18 | 1.12 | 2.93 | +0.20 (1) | – | −0.41 (1) | 100.0% | 50.0% | 4 |
| core:chronicler+dowserx3+gravediggerx2+rumormonger+secret_claimx2 | 15 | 1.12 | 4.11 | – | – | −0.08 (1) | – | – | 6 |
| core:alibix2+confessorx2+lamplighterx2+martyr+nightwatchx3+registrarx3+rumormonger+sightingx7 | 16 | 1.12 | 5.34 | – | – | – | – | – | 0 |
| core:chronicler+dowserx3+gravedigger+rumormonger+secret_claimx2 | 26 | 1.12 | 3.20 | +0.58 (5) | +0.31 (1) | – | 83.3% | 77.8% | 9 |
| core:alibix3+claimx2+lamplighterx2+magistrate+nightwatch+rumormonger+sightingx4+surveyor | 18 | 1.11 | 1.97 | – | – | – | – | – | 0 |
| item:alibix5+lamplighterx4+sightingx12+trace | 35 | 1.10 | 4.49 | – | – | – | – | – | 10 |
| item:alibix2+coverage+nightwatch+refusal+sightingx7+trace | 36 | 1.07 | 2.07 | +0.44 (2) | – | −0.81 (2) | 100.0% | 50.0% | 8 |
| item:alibix3+lamplighterx2+nightwatch+sightingx4 | 43 | 1.06 | 2.28 | – | – | −0.65 (5) | – | – | 0 |
| core:magistratex2+rumormonger+surveyor | 21 | 1.05 | 2.18 | +1.63 (4) | – | – | 100.0% | 62.5% | 9 |
| item:alibix3+nightwatchx3+refusal+sightingx8 | 18 | 1.04 | 2.47 | – | – | −0.78 (2) | – | – | 2 |
| item:alibix2+nightwatchx2+sightingx3+trace | 17 | 1.03 | 3.42 | – | – | −0.25 (1) | – | – | 2 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:archivist+dowserx3+rumormongerx2 | 15 | 0.35 | 1.55 | – | – | – | – | – | 4 |
| npc:chronicler+nightwatch+registrar | 15 | 0.26 | 1.00 | +0.99 (2) | – | −0.06 (2) | 100.0% | 50.0% | 4 |
| npc:archivist+gravedigger | 10 | 0.22 | 0.51 | – | – | – | – | – | 4 |
| npc:archivist+chronicler+location+nightwatchx2+refusal+registrarx3+seer+sighting | 20 | 0.22 | 0.69 | +0.29 (3) | +0.07 (1) | – | 75.0% | 29.2% | 0 |
| npc:archivist+chronicler+confessorx2+dowserx2+registrarx2+rumormonger | 12 | 0.19 | 0.52 | – | – | – | – | – | 2 |
| player:clerk+context+evening+sighting | 10 | 0.19 | 0.93 | +0.05 (1) | +0.05 (2) | – | 33.3% | 33.3% | 6 |
| npc:dowserx2+magistrate | 19 | 0.19 | 0.50 | – | +0.09 (1) | −0.10 (3) | 0.0% | 25.0% | 6 |
| npc:dowserx2+rumormonger | 42 | 0.18 | 1.80 | +0.14 (4) | +0.06 (2) | −0.12 (4) | 66.7% | 29.2% | 8 |
| npc:confessor+dowserx2+trace | 36 | 0.18 | 0.95 | +0.14 (2) | +0.13 (4) | −0.10 (2) | 33.3% | 20.8% | 6 |
| npc:archivist+dowserx3+nightwatch+registrar | 18 | 0.18 | 0.52 | +0.06 (2) | +0.13 (1) | – | 66.7% | 33.3% | 4 |
| npc:nightwatch+registrar | 17 | 0.18 | 0.59 | +0.13 (5) | – | – | 100.0% | 50.0% | 3 |
| npc:dowser+magistrate | 20 | 0.17 | 0.58 | +0.33 (2) | +0.28 (1) | – | 66.7% | 33.3% | 10 |
| player:contextx3+dowser+sighting+trace | 21 | 0.16 | 0.43 | +0.05 (2) | +0.05 (5) | −0.05 (1) | 28.6% | 29.0% | 12 |
| npc:confessor+dowser+trace | 23 | 0.16 | 0.43 | – | +0.08 (4) | −0.10 (2) | 0.0% | 40.0% | 3 |
| npc:chronicler+confessor+dowserx2+registrarx2+rumormonger | 31 | 0.16 | 0.53 | – | +0.06 (1) | – | 0.0% | 0.0% | 6 |
| npc:archivist+registrar | 33 | 0.15 | 0.77 | – | – | −0.08 (9) | – | – | 4 |
| npc:gravedigger+registrarx3 | 16 | 0.15 | 0.32 | – | – | −0.10 (3) | – | – | 5 |
| npc:archivist+dowserx3+magistratex2 | 25 | 0.15 | 0.85 | – | +0.26 (6) | – | 0.0% | 0.0% | 5 |
| player:contextx3+refusal+sighting+trace | 17 | 0.14 | 0.17 | – | – | – | – | – | 0 |
| player:archivist+registrar | 16 | 0.14 | 0.34 | +0.25 (3) | – | – | 100.0% | 50.0% | 6 |
| player:archivist+clerk+contextx3+trace | 21 | 0.13 | 0.34 | +0.13 (5) | +0.11 (2) | – | 71.4% | 39.5% | 1 |
| player:alibi+contextx5+sighting+trace | 15 | 0.13 | 0.17 | – | – | – | – | – | 0 |
| player:alibi+contextx2+trace | 15 | 0.13 | 0.15 | – | – | – | – | – | 0 |
| player:archivist+contextx5+dowser+sightingx2+tracex2 | 18 | 0.13 | 0.37 | – | – | – | – | – | 8 |
| npc:archivist+confessor+dowser | 26 | 0.12 | 0.32 | +0.13 (3) | +0.06 (1) | – | 75.0% | 37.5% | 11 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 1 — seeds 100004 (timeout)
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 354.7 | 556.4 | 1198.2 |

Slowest seeds: 100015 (10 NPCs bot, 1198 s), 100010 (10 NPCs bot, 866 s), 100030 (10 NPCs bot, 827 s), 100009 (10 NPCs bot, 568 s), 100011 (10 NPCs bot, 557 s), 100012 (10 NPCs bot, 556 s), 100036 (10 NPCs bot, 544 s), 100000 (10 NPCs bot, 541 s), 100002 (10 NPCs bot, 536 s), 100005 (10 NPCs bot, 516 s), 100027 (10 NPCs bot, 516 s), 100025 (10 NPCs bot, 514 s), 100019 (10 NPCs bot, 503 s), 100024 (10 NPCs bot, 460 s), 100022 (10 NPCs bot, 447 s), 100031 (10 NPCs bot, 426 s), 100035 (10 NPCs bot, 413 s), 100016 (10 NPCs bot, 406 s), 100001 (10 NPCs bot, 399 s), 100014 (10 NPCs bot, 397 s)

