# Balance sweep report

Records: 50 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `b68296c763`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 50 | 64.0% (50.1%–75.9%) | 4.56 | 0.64 | 1.86 | 2.77 | 2.0% | 0.10 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 8.02 | 8.5% | 26.7% | 3.68 | 9.8% | 8.8% | 7.1% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=50)

- The Demon's host was executed.: 32 (64.0%)
- Only two townsfolk remain and the Demon still walks among them.: 15 (30.0%)
- No good soul remains.: 3 (6.0%)
- Demon evidence on the board: 100.0% of games; good win rate 64.0% of 50
- Demon evidence reachable: 84.0% of games; good win rate 64.3% of 42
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
| rumormonger | 32 | 4.0 | 6.2% | 9.4% | 100.0% |
| surveyor | 30 | 4.5 | 3.3% | 13.3% | 100.0% |
| registrar | 27 | 2.7 | 25.9% | 14.8% | 96.3% |
| archivist | 25 | 3.2 | 20.0% | 12.0% | 96.0% |
| clerk | 24 | 2.8 | 16.7% | 8.3% | 91.7% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| dowser | 14 | 7 | 0.0% | 78.6% |
| archivist | 13 | 4 | 0.0% | 61.5% |
| confessor | 12 | 5 | 0.0% | 75.0% |
| registrar | 11 | 5 | 0.0% | 63.6% |
| seer | 10 | 2 | 0.0% | 60.0% |
| lamplighter | 10 | 7 | 0.0% | 40.0% |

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
| No kill night survived since the claim | 2 | 50.0% | – |
| One kill night survived | 13 | 38.5% | 36% |
| Two or more | 4 | 25.0% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 60 | 43 | 71.7% | 65% |
| Mid claim (worth 3) | 101 | 43 | 42.6% | 41% |
| Low claim (worth 2) | 52 | 14 | 26.9% | – |
| Claim worth nothing now (spent, Martyr, ...) | 347 | 50 | 14.4% | – |
| The Warden | 12 | 8 | 66.7% | 22% |
| Never claimed | 310 | 23 | 7.4% | 8% |

- Strong good claimants hanged: 6 of 59 (10.2%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.64 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 11, Minion 18, both 0, neither 3 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 43 (0.19 a day across the town; reference about 0.4). Good askers naming evil: 28 of 34 (82.4%) (reference 81%).
- Lookouts kept by the player (bot cells only): 145; saw someone 94; saw the Demon 44.
- Vouches for a claim: 0.40 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.40 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 1.
- Readings about others doubted: 0.44 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 29.14 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.02 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 15 of 35 (42.9%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=50 games, 1564 good votes)

- Yes: 653 (41.8%). Close: 189 (12.1%). Pivotal: 260 (16.6%); close and pivotal: 33 (2.1%).
- After a case about the nominee that day: 711 votes, 432 (60.8%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 633 | 119 |
| town_pressure | 105 | 20 |
| shared_execution_priority | 104 | 24 |
| player_votes_yes | 63 | 20 |
| prefers_block | 48 | 13 |
| revenant_curse | 38 | 3 |
| self_nomination | 14 | 0 |
| player_votes_no | 11 | 0 |
| trusts_nominee | 5 | 1 |
| gravedigger_wants_hanging | 5 | 1 |
| ill_omened_cost | 3 | 1 |
| resentment | 1 | 0 |
| distrusts_nominator | 1 | 0 |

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
| dowser | 410 | 0.39 | 2.98 | +0.37 (39) | +0.42 (81) | −0.37 (62) | 32.5% | 30.0% | 55 |
| archivist | 5088 | 0.30 | 2.73 | +0.59 (235) | +0.62 (477) | −0.19 (1014) | 33.0% | 35.0% | 1326 |
| monitor | 148 | 0.30 | 2.13 | +0.34 (4) | +0.49 (13) | −0.13 (21) | 23.5% | 31.5% | 39 |
| martyr | 550 | 0.27 | 2.09 | – | – | −0.19 (80) | – | – | 254 |
| secret_claim | 2127 | 0.24 | 5.63 | – | – | −0.14 (346) | – | – | 710 |
| chronicler | 674 | 0.24 | 2.27 | +0.26 (43) | +0.27 (71) | −0.15 (71) | 37.7% | 41.7% | 312 |
| rumormonger | 5673 | 0.23 | 4.61 | +0.13 (1107) | +0.13 (1646) | −0.36 (322) | 40.2% | 38.3% | 1461 |
| confessor | 1693 | 0.22 | 2.18 | +0.16 (232) | +0.15 (520) | −0.61 (126) | 30.9% | 34.1% | 460 |
| gravedigger | 537 | 0.21 | 2.29 | +0.14 (71) | +0.14 (101) | −0.17 (11) | 41.3% | 41.3% | 245 |
| magistrate | 539 | 0.21 | 2.36 | +0.37 (40) | +0.18 (68) | −0.19 (53) | 37.0% | 31.0% | 218 |
| surveyor | 4343 | 0.20 | 3.04 | +0.25 (525) | +0.18 (850) | −0.15 (579) | 38.2% | 35.9% | 1101 |
| veteran | 9 | 0.19 | 0.49 | +0.49 (1) | – | −0.10 (1) | 100.0% | 100.0% | 7 |
| nightwatch | 29 | 0.19 | 0.43 | +0.28 (10) | +0.34 (1) | −0.14 (1) | 90.9% | 36.0% | 0 |
| claim | 651 | 0.18 | 4.74 | – | – | −0.24 (18) | – | – | 36 |
| augur | 157 | 0.16 | 1.01 | +0.13 (23) | +0.18 (12) | −0.14 (10) | 65.7% | 37.7% | 68 |
| sighting | 59 | 0.14 | 0.94 | +0.30 (4) | +0.37 (4) | −0.11 (11) | 50.0% | 34.8% | 3 |
| gift_hint | 297 | 0.11 | 0.41 | +0.06 (69) | +0.06 (145) | – | 32.2% | 31.5% | 23 |
| clerk | 2516 | 0.11 | 1.31 | +0.07 (320) | +0.07 (676) | −0.19 (209) | 32.1% | 32.9% | 472 |
| seer | 291 | 0.10 | 0.47 | +0.08 (23) | +0.10 (90) | −0.09 (55) | 20.4% | 34.8% | 20 |
| psychologist | 145 | 0.10 | 0.56 | +0.34 (6) | +0.28 (5) | – | 54.5% | 19.4% | 15 |
| trace | 8 | 0.10 | 0.21 | +0.06 (5) | +0.16 (3) | – | 62.5% | 37.5% | 0 |
| registrar | 81 | 0.06 | 0.07 | – | – | – | – | – | 0 |
| executor | 45 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| refusal | 1 | 0.56 | 0.56 | – | – | – | – | – | 0 |
| dowser | 356 | 0.40 | 2.13 | +0.37 (39) | +0.40 (77) | −0.42 (51) | 33.6% | 29.9% | 41 |
| archivist | 1920 | 0.30 | 2.73 | +0.58 (68) | +0.58 (158) | −0.19 (324) | 30.1% | 33.6% | 662 |
| monitor | 148 | 0.30 | 2.13 | +0.34 (4) | +0.49 (13) | −0.13 (21) | 23.5% | 31.5% | 39 |
| chronicler | 354 | 0.25 | 2.19 | +0.25 (28) | +0.26 (34) | −0.14 (30) | 45.2% | 44.1% | 175 |
| martyr | 236 | 0.24 | 1.65 | – | – | −0.18 (22) | – | – | 132 |
| rumormonger | 1940 | 0.24 | 4.31 | +0.13 (291) | +0.12 (424) | −0.32 (97) | 40.7% | 38.0% | 731 |
| gravedigger | 331 | 0.24 | 2.29 | +0.15 (38) | +0.16 (49) | −0.18 (8) | 43.7% | 43.7% | 161 |
| secret_claim | 1053 | 0.22 | 5.47 | – | – | −0.13 (140) | – | – | 439 |
| confessor | 1012 | 0.22 | 2.18 | +0.16 (129) | +0.14 (347) | −0.67 (67) | 27.1% | 31.4% | 275 |
| magistrate | 466 | 0.22 | 2.36 | +0.40 (35) | +0.18 (66) | −0.20 (36) | 34.7% | 29.7% | 190 |
| surveyor | 1603 | 0.20 | 2.47 | +0.25 (150) | +0.17 (298) | −0.15 (174) | 33.5% | 34.3% | 576 |
| veteran | 9 | 0.19 | 0.49 | +0.49 (1) | – | −0.10 (1) | 100.0% | 100.0% | 7 |
| nightwatch | 29 | 0.19 | 0.43 | +0.28 (10) | +0.34 (1) | −0.14 (1) | 90.9% | 36.0% | 0 |
| augur | 86 | 0.17 | 1.01 | +0.15 (10) | +0.25 (6) | −0.15 (7) | 62.5% | 36.2% | 43 |
| claim | 258 | 0.15 | 2.87 | – | – | −0.18 (5) | – | – | 23 |
| sighting | 55 | 0.14 | 0.94 | +0.39 (3) | +0.37 (4) | −0.11 (10) | 42.9% | 34.4% | 3 |
| gift_hint | 84 | 0.12 | 0.41 | +0.05 (11) | +0.05 (38) | – | 22.4% | 22.4% | 13 |
| clerk | 846 | 0.12 | 1.31 | +0.07 (85) | +0.07 (212) | −0.21 (57) | 28.6% | 29.9% | 243 |
| psychologist | 97 | 0.11 | 0.56 | +0.34 (6) | +0.28 (5) | – | 54.5% | 19.4% | 15 |
| seer | 207 | 0.10 | 0.46 | +0.08 (21) | +0.09 (60) | −0.10 (37) | 25.9% | 34.3% | 16 |
| trace | 8 | 0.10 | 0.21 | +0.06 (5) | +0.16 (3) | – | 62.5% | 37.5% | 0 |
| registrar | 37 | 0.06 | 0.07 | – | – | – | – | – | 0 |
| executor | 18 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 42.4% / 39.8% (622) | – | 29.0% / 26.5% (93) | – | 31.6% of 228 | 27.5% of 91 | 105 (−0.56) / 37 (+0.37) | 11 (−0.29) / 22 (+1.83) |
| archivist | 50.0% / 40.7% (134) | 0.0% / 33.2% (6) | 1.2% / 22.6% (86) | – | 34.6% of 601 | 33.1% of 305 | 38 (−0.13) / 16 (+0.25) | 13 (−0.10) / 18 (+0.30) |
| surveyor | 40.9% / 37.9% (325) | – | 13.8% / 25.0% (123) | – | 34.6% of 396 | 42.0% of 88 | 73 (−0.06) / 2 (+0.06) | 17 (−0.07) / 3 (+0.08) |
| secret_claim | – | – | – | – | 28.9% of 38 | 28.1% of 459 | 0 / 13 (+0.64) | 0 / 104 (+1.02) |
| confessor | 44.2% / 41.2% (154) | – | 18.9% / 26.8% (322) | – | 24.1% of 108 | 67.2% of 61 | 26 (−0.12) / 9 (+0.24) | 54 (−0.12) / 3 (+0.35) |
| clerk | 45.5% / 33.8% (143) | 10.2% / 37.7% (49) | 14.3% / 20.9% (105) | – | 2.7% of 75 | 46.0% of 50 | 73 (−0.06) / 10 (+0.20) | 35 (−0.06) / 8 (+0.22) |
| magistrate | 51.2% / 30.4% (41) | 28.6% / 46.4% (7) | 22.6% / 26.9% (53) | – | 18.7% of 91 | 30.0% of 50 | 13 (−0.08) / 0 | 10 (−0.07) / 4 (+0.15) |
| dowser | 45.3% / 33.3% (53) | – | 23.8% / 27.0% (63) | – | 23.4% of 64 | 29.5% of 122 | 0 / 0 | 12 (−0.07) / 1 (+1.90) |
| chronicler | 41.5% / 45.7% (41) | – | 52.4% / 40.9% (21) | – | 43.5% of 46 | 28.6% of 35 | 17 (−0.35) / 5 (+0.48) | 10 (−0.39) / 4 (+0.71) |
| gravedigger | 46.5% / 46.5% (71) | – | 31.2% / 31.2% (16) | – | 23.1% of 26 | 8.0% of 25 | 18 (−0.06) / 0 | 14 (−0.07) / 0 |
| claim | – | – | – | – | 50.0% of 6 | 25.0% of 8 | 2 (−0.07) / 162 (+0.13) | 5 (−0.07) / 52 (+0.21) |
| martyr | – | – | – | – | 26.8% of 82 | – | 0 / 22 (+0.42) | – |
| seer | 30.4% / 36.7% (69) | – | 0.0% / 20.2% (12) | – | 40.7% of 91 | – | 11 (−0.18) / 7 (+0.16) | 0 / 1 (+0.08) |
| monitor | 23.5% / 31.5% (17) | – | – | – | 30.0% of 70 | 0.0% of 5 | 7 (−1.24) / 4 (+0.49) | 0 / 6 (+0.15) |
| psychologist | 54.5% / 19.4% (11) | – | – | – | 0.0% of 17 | – | 43 (−0.08) / 0 | 11 (−0.07) / 0 |
| augur | 42.9% / 40.0% (7) | – | 77.8% / 33.3% (9) | – | 77.8% of 9 | 0.0% of 12 | 1 (−0.51) / 1 (+0.21) | 2 (−0.07) / 2 (+0.21) |
| gift_hint | 42.9% / 42.9% (7) | – | 19.0% / 19.0% (42) | – | – | – | 10 (−0.29) / 0 | 12 (−0.33) / 0 |
| sighting | 50.0% / 35.4% (6) | – | 0.0% / 28.6% (1) | – | 29.6% of 27 | 33.3% of 6 | 0 / 10 (+0.09) | 0 / 2 (+0.08) |
| registrar | – | – | – | – | – | – | 28 (−0.06) / 0 | 3 (−0.07) / 0 |
| nightwatch | 90.9% / 36.0% (11) | – | – | – | 6.2% of 16 | – | 2 (−0.06) / 0 | – |
| executor | – | – | – | – | – | – | 14 (−0.06) / 0 | 4 (−0.06) / 0 |
| veteran | 100.0% / 100.0% (1) | – | – | – | 100.0% of 1 | – | 0 / 0 | – |
| trace | – | – | – | 62.5% / 37.5% (8) | – | – | – | – |
| refusal | – | – | – | – | – | – | 0 / 1 (+0.56) | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| core:alibix2+archivist+dowserx2+gravedigger+psychologist+registrarx2+rumormonger+sightingx4+surveyor+trace | 18 | 1.95 | 3.43 | – | – | – | – | – | 0 |
| item:alibix2+nightwatchx3+sightingx6+trace | 34 | 1.65 | 5.47 | +0.48 (3) | – | – | 100.0% | 100.0% | 11 |
| item:alibix4+lamplighter+nightwatchx2+sightingx5+tracex2 | 36 | 1.59 | 2.83 | – | – | – | – | – | 2 |
| item:alibix5+lamplighter+nightwatchx2+sightingx5+tracex2 | 18 | 1.52 | 2.52 | – | – | – | – | – | 1 |
| item:alibi+lamplighter+nightwatchx4+refusal+sightingx7+trace | 16 | 1.48 | 3.55 | – | – | – | – | – | 1 |
| item:alibix3+nightwatchx3+sightingx7+trace | 36 | 1.42 | 4.02 | – | – | −0.74 (4) | – | – | 8 |
| item:alibix4+lamplighterx3+sightingx11+trace | 17 | 1.39 | 5.45 | – | – | – | – | – | 2 |
| item:alibi+nightwatchx3+sightingx5+trace | 18 | 1.35 | 4.49 | – | – | −0.76 (2) | – | – | 7 |
| item:dowserx5 | 18 | 1.34 | 3.29 | +0.35 (1) | – | −2.24 (2) | 100.0% | 100.0% | 13 |
| item:alibi+coverage+lamplighterx3+nightwatchx3+sightingx4+trace | 18 | 1.28 | 4.82 | – | – | −0.31 (2) | – | – | 4 |
| item:alibix4+nightwatchx4+refusal+sightingx10 | 17 | 1.26 | 3.33 | – | – | −1.29 (2) | – | – | 3 |
| item:alibix3+lamplighter+nightwatchx2+sightingx4+tracex2 | 18 | 1.24 | 2.65 | – | – | – | – | – | 1 |
| core:chronicler+claim+clerk+dowserx3+surveyor | 26 | 1.19 | 2.53 | – | +0.73 (2) | −2.28 (3) | 0.0% | 41.7% | 11 |
| item:alibix4+nightwatchx3+sightingx7+trace | 18 | 1.14 | 3.53 | – | – | −0.36 (1) | – | – | 4 |
| item:alibix3+sightingx8+tracex2 | 16 | 1.13 | 3.03 | – | – | −1.02 (2) | – | – | 4 |
| item:alibix2+nightwatchx2+refusalx2+sightingx4+trace | 26 | 1.12 | 2.28 | – | – | – | – | – | 9 |
| item:alibix3+nightwatchx2+refusalx2+sightingx4+trace | 18 | 1.12 | 2.19 | – | – | – | – | – | 6 |
| item:alibix6+refusal+sightingx9+trace | 17 | 1.12 | 4.60 | – | – | – | – | – | 0 |
| item:alibix6+refusal+sightingx10+trace | 27 | 1.07 | 4.84 | – | – | – | – | – | 1 |
| item:alibix3+nightwatchx3+refusal+sightingx8 | 18 | 1.04 | 2.45 | – | – | −0.78 (2) | – | – | 2 |
| item:lamplighter+nightwatchx3+refusal+sightingx5+trace | 15 | 1.04 | 2.37 | – | – | −0.06 (1) | – | – | 0 |
| item:alibix3+lamplighterx2+nightwatch+sightingx4 | 44 | 1.03 | 2.28 | – | – | −0.65 (5) | – | – | 0 |
| item:alibix2+lamplighter+nightwatch+sightingx3 | 18 | 1.02 | 3.57 | – | – | −0.55 (2) | – | – | 0 |
| item:alibix4+lamplighterx3+nightwatch+sightingx6 | 27 | 1.01 | 2.34 | – | – | – | – | – | 3 |
| item:alibix4+lamplighter+nightwatch+sightingx3 | 18 | 0.99 | 2.17 | – | – | −0.56 (2) | – | – | 0 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:claimx2+clerk+confessor+lamplighterx2+registrarx2+seer+sighting+surveyor+trace | 56 | 0.22 | 0.63 | +0.10 (1) | – | −0.18 (7) | 100.0% | 66.7% | 3 |
| npc:archivist+chronicler+location+nightwatchx2+refusal+registrarx3+seer+sighting | 20 | 0.22 | 0.71 | +0.30 (3) | +0.07 (1) | – | 75.0% | 29.2% | 0 |
| npc:confessor+dowser+trace | 34 | 0.22 | 0.98 | +0.05 (1) | +0.11 (8) | −0.14 (4) | 11.1% | 50.0% | 9 |
| npc:archivist+dowser+magistrate+registrar | 40 | 0.21 | 0.76 | +0.15 (4) | – | −0.13 (1) | 100.0% | 41.7% | 10 |
| npc:claim+clerk+confessor+lamplighterx2+registrarx2+seer+sighting+surveyor+trace | 13 | 0.19 | 0.37 | – | – | −0.16 (2) | – | – | 0 |
| player:contextx5+dowser+sighting+trace | 10 | 0.19 | 0.47 | – | – | – | – | – | 9 |
| npc:archivist+nightwatchx2+registrarx3+rumormonger | 51 | 0.18 | 0.63 | – | +0.16 (2) | −0.22 (6) | 0.0% | 33.3% | 14 |
| player:archivist+nightwatch | 11 | 0.17 | 0.68 | – | +0.07 (4) | – | 0.0% | 33.3% | 3 |
| player:archivist+contextx2+dowser+trace | 19 | 0.16 | 0.84 | +0.22 (9) | – | −0.06 (1) | 100.0% | 46.2% | 1 |
| player:clerk+context+nightwatchx2 | 37 | 0.16 | 0.62 | +0.22 (5) | +0.12 (7) | −0.24 (3) | 41.7% | 48.9% | 11 |
| player:contextx2+seer+trace | 10 | 0.15 | 0.20 | – | +0.18 (7) | – | 0.0% | 36.3% | 3 |
| npc:archivist+chronicler+trace | 15 | 0.15 | 0.51 | +0.21 (4) | – | −0.23 (2) | 100.0% | 67.5% | 5 |
| player:contextx5+refusal+sighting+trace | 12 | 0.15 | 0.18 | – | – | – | – | – | 0 |
| npc:archivist+registrar | 36 | 0.14 | 0.73 | – | – | −0.08 (9) | – | – | 6 |
| npc:archivist+clerk+magistratex2+psychologistx3+registrarx2+rumormonger+trace | 16 | 0.14 | 0.45 | – | – | −0.11 (5) | – | – | 3 |
| player:archivist+registrar | 21 | 0.14 | 0.31 | – | +0.10 (2) | – | 0.0% | 18.3% | 15 |
| player:archivist+dowser+sighting | 16 | 0.14 | 0.54 | – | +0.25 (4) | −0.08 (7) | 0.0% | 33.3% | 2 |
| player:contextx3+sighting+trace | 18 | 0.13 | 0.17 | – | – | – | – | – | 18 |
| player:alibi+contextx5+sighting+trace | 15 | 0.13 | 0.17 | – | – | – | – | – | 0 |
| player:contextx3+refusal+sighting+trace | 20 | 0.13 | 0.17 | – | – | – | – | – | 0 |
| npc:archivist+dowserx3 | 36 | 0.13 | 0.35 | +0.05 (2) | +0.13 (2) | – | 50.0% | 25.8% | 23 |
| npc:alibi+confessorx2+dowser+seer+sighting | 19 | 0.13 | 0.32 | – | +0.06 (2) | – | 0.0% | 29.2% | 6 |
| npc:archivist+dowser+executor+magistrate+sighting+trace | 10 | 0.12 | 0.25 | – | +0.18 (1) | – | 0.0% | 0.0% | 3 |
| player:contextx4+sighting+trace | 18 | 0.12 | 0.17 | +0.06 (2) | – | – | 100.0% | 50.0% | 16 |
| player:contextx2+location+sighting+trace | 11 | 0.11 | 0.16 | +0.11 (11) | – | – | 100.0% | 24.7% | 0 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 318.5 | 821.7 | 1088.5 |

Slowest seeds: 100001 (10 NPCs bot, 1088 s), 100000 (10 NPCs bot, 937 s), 100041 (10 NPCs bot, 874 s), 100046 (10 NPCs bot, 860 s), 100011 (10 NPCs bot, 833 s), 100039 (10 NPCs bot, 822 s), 100004 (10 NPCs bot, 741 s), 100013 (10 NPCs bot, 718 s), 100010 (10 NPCs bot, 692 s), 100047 (10 NPCs bot, 684 s), 100002 (10 NPCs bot, 640 s), 100034 (10 NPCs bot, 639 s), 100049 (10 NPCs bot, 629 s), 100009 (10 NPCs bot, 624 s), 100028 (10 NPCs bot, 494 s), 100031 (10 NPCs bot, 438 s), 100005 (10 NPCs bot, 393 s), 100042 (10 NPCs bot, 390 s), 100045 (10 NPCs bot, 381 s), 100029 (10 NPCs bot, 373 s)

