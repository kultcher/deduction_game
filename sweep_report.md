# Balance sweep report

Records: 50 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `f09a219c56`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 50 | 70.0% (56.2%–80.9%) | 4.18 | 0.64 | 1.84 | 2.43 | 2.0% | 0.16 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 7.64 | 9.7% | 20.4% | 3.46 | 12.7% | 12.3% | 9.8% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=50)

- The Demon's host was executed.: 35 (70.0%)
- Only two townsfolk remain and the Demon still walks among them.: 11 (22.0%)
- No good soul remains.: 4 (8.0%)
- Demon evidence on the board: 100.0% of games; good win rate 70.0% of 50
- Demon evidence reachable: 80.0% of games; good win rate 65.0% of 40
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
| rumormonger | 32 | 2.8 | 9.4% | 9.4% | 100.0% |
| surveyor | 30 | 3.8 | 10.0% | 13.3% | 96.7% |
| registrar | 27 | 2.9 | 25.9% | 11.1% | 96.3% |
| archivist | 25 | 2.9 | 20.0% | 12.0% | 88.0% |
| clerk | 24 | 2.3 | 12.5% | 12.5% | 91.7% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| dowser | 14 | 7 | 0.0% | 92.9% |
| archivist | 13 | 4 | 0.0% | 46.2% |
| confessor | 12 | 5 | 0.0% | 66.7% |
| registrar | 11 | 5 | 0.0% | 72.7% |
| seer | 10 | 2 | 0.0% | 70.0% |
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
| No kill night survived since the claim | 0 | – | – |
| One kill night survived | 17 | 29.4% | 36% |
| Two or more | 11 | 54.5% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 67 | 41 | 61.2% | 65% |
| Mid claim (worth 3) | 106 | 42 | 39.6% | 41% |
| Low claim (worth 2) | 45 | 12 | 26.7% | – |
| Claim worth nothing now (spent, Martyr, ...) | 287 | 32 | 11.1% | – |
| The Warden | 12 | 7 | 58.3% | 22% |
| Never claimed | 296 | 27 | 9.1% | 8% |

- Strong good claimants hanged: 2 of 58 (3.4%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.64 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 10, Minion 15, both 0, neither 7 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 35 (0.17 a day across the town; reference about 0.4). Good askers naming evil: 23 of 28 (82.1%) (reference 81%).
- Lookouts kept by the player (bot cells only): 125; saw someone 80; saw the Demon 43.
- Vouches for a claim: 0.30 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.44 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 9.
- Readings about others doubted: 0.54 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 28.24 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.06 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 15 of 35 (42.9%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=50 games, 1550 good votes)

- Yes: 709 (45.7%). Close: 159 (10.3%). Pivotal: 322 (20.8%); close and pivotal: 27 (1.7%).
- After a case about the nominee that day: 721 votes, 446 (61.9%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 677 | 168 |
| shared_execution_priority | 103 | 26 |
| town_pressure | 83 | 29 |
| player_votes_yes | 46 | 11 |
| prefers_block | 42 | 25 |
| revenant_curse | 38 | 3 |
| player_votes_no | 11 | 2 |
| self_nomination | 8 | 0 |
| trusts_nominee | 5 | 1 |
| gravedigger_wants_hanging | 3 | 1 |
| resentment | 1 | 0 |
| ill_omened_cost | 1 | 0 |

## Marked watch

- Games with Marked dealt: 10; with an evil Marked claim: 4.
- (a) The real holder was never hanged: 3 of 4 games with an evil Marked claim; 9 of 10 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 0 | — | 0 | 0 | 0 |
| Minion | 1 | +0.550 | 0 | 1 | 1 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (50 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 562 | 0.35 | 2.98 | +0.43 (63) | +0.44 (86) | −0.32 (83) | 42.3% | 31.4% | 73 |
| gravedigger | 633 | 0.31 | 3.54 | +0.14 (42) | +0.15 (114) | −0.22 (57) | 26.9% | 26.9% | 253 |
| archivist | 4352 | 0.28 | 2.52 | +0.58 (192) | +0.56 (421) | −0.17 (867) | 31.3% | 34.0% | 1066 |
| chronicler | 661 | 0.28 | 2.72 | +0.34 (40) | +0.26 (92) | −0.23 (46) | 30.3% | 31.3% | 311 |
| monitor | 170 | 0.26 | 2.13 | +0.17 (16) | +0.36 (19) | −0.13 (20) | 45.7% | 44.3% | 41 |
| martyr | 120 | 0.25 | 1.79 | – | – | −0.17 (21) | – | – | 53 |
| secret_claim | 2366 | 0.25 | 5.73 | – | – | −0.14 (409) | – | – | 692 |
| rumormonger | 5301 | 0.24 | 4.61 | +0.14 (1021) | +0.13 (1622) | −0.45 (248) | 38.6% | 36.5% | 1368 |
| magistrate | 471 | 0.23 | 2.28 | +0.59 (33) | +0.17 (36) | −0.17 (37) | 47.8% | 26.5% | 183 |
| augur | 44 | 0.23 | 0.86 | +0.09 (2) | +0.34 (3) | −0.17 (6) | 40.0% | 56.7% | 25 |
| veteran | 27 | 0.21 | 0.53 | +0.33 (3) | – | −0.12 (3) | 100.0% | 88.9% | 18 |
| surveyor | 4031 | 0.20 | 2.48 | +0.25 (491) | +0.19 (800) | −0.17 (532) | 38.0% | 35.8% | 973 |
| confessor | 1030 | 0.20 | 1.79 | +0.14 (132) | +0.14 (394) | −0.47 (81) | 25.1% | 28.2% | 222 |
| nightwatch | 29 | 0.19 | 0.43 | +0.28 (10) | +0.34 (1) | −0.14 (1) | 90.9% | 36.0% | 0 |
| claim | 637 | 0.19 | 4.80 | – | – | −0.24 (15) | – | – | 51 |
| psychologist | 157 | 0.17 | 2.27 | – | – | −0.16 (14) | – | – | 30 |
| sighting | 47 | 0.13 | 0.94 | +0.30 (4) | +0.25 (2) | −0.10 (7) | 66.7% | 34.8% | 3 |
| gift_hint | 632 | 0.12 | 0.41 | +0.06 (143) | +0.06 (269) | – | 34.7% | 33.5% | 87 |
| clerk | 2476 | 0.11 | 1.65 | +0.07 (340) | +0.07 (681) | −0.19 (171) | 33.3% | 32.3% | 437 |
| seer | 351 | 0.10 | 0.47 | +0.08 (43) | +0.10 (105) | −0.09 (53) | 29.1% | 38.0% | 33 |
| trace | 8 | 0.10 | 0.21 | +0.06 (5) | +0.16 (3) | – | 62.5% | 37.5% | 0 |
| registrar | 83 | 0.06 | 0.07 | – | – | – | – | – | 0 |
| sexton | 1 | 0.06 | 0.06 | – | – | – | – | – | 0 |
| executor | 35 | 0.06 | 0.07 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 405 | 0.37 | 2.98 | +0.42 (46) | +0.40 (74) | −0.37 (60) | 38.3% | 30.8% | 52 |
| gravedigger | 382 | 0.33 | 3.54 | +0.16 (27) | +0.15 (75) | −0.24 (25) | 26.5% | 26.5% | 163 |
| chronicler | 349 | 0.30 | 2.72 | +0.43 (17) | +0.30 (41) | −0.20 (19) | 29.3% | 28.0% | 181 |
| archivist | 1861 | 0.27 | 2.52 | +0.51 (62) | +0.51 (170) | −0.16 (323) | 26.7% | 32.4% | 601 |
| monitor | 170 | 0.26 | 2.13 | +0.17 (16) | +0.36 (19) | −0.13 (20) | 45.7% | 44.3% | 41 |
| martyr | 103 | 0.25 | 1.79 | – | – | −0.17 (17) | – | – | 47 |
| rumormonger | 1945 | 0.24 | 4.27 | +0.14 (290) | +0.14 (482) | −0.38 (71) | 37.6% | 35.4% | 731 |
| magistrate | 422 | 0.23 | 2.28 | +0.60 (28) | +0.16 (29) | −0.17 (37) | 49.1% | 27.3% | 170 |
| veteran | 18 | 0.21 | 0.47 | +0.31 (2) | – | −0.16 (2) | 100.0% | 83.3% | 12 |
| secret_claim | 1031 | 0.21 | 5.24 | – | – | −0.12 (147) | – | – | 391 |
| augur | 26 | 0.21 | 0.68 | – | +0.68 (1) | −0.16 (4) | 0.0% | 50.0% | 16 |
| psychologist | 121 | 0.21 | 2.27 | – | – | −0.16 (14) | – | – | 30 |
| surveyor | 1560 | 0.21 | 2.47 | +0.25 (168) | +0.17 (292) | −0.17 (167) | 36.5% | 34.9% | 523 |
| confessor | 908 | 0.20 | 1.79 | +0.14 (123) | +0.14 (351) | −0.51 (62) | 25.9% | 28.2% | 194 |
| nightwatch | 29 | 0.19 | 0.43 | +0.28 (10) | +0.34 (1) | −0.14 (1) | 90.9% | 36.0% | 0 |
| claim | 269 | 0.16 | 3.37 | – | – | −0.15 (5) | – | – | 36 |
| sighting | 47 | 0.13 | 0.94 | +0.30 (4) | +0.25 (2) | −0.10 (7) | 66.7% | 34.8% | 3 |
| clerk | 825 | 0.12 | 1.65 | +0.07 (97) | +0.07 (207) | −0.22 (39) | 31.9% | 29.9% | 228 |
| gift_hint | 265 | 0.11 | 0.41 | +0.06 (57) | +0.06 (101) | – | 36.1% | 36.0% | 51 |
| seer | 212 | 0.10 | 0.36 | +0.09 (29) | +0.10 (62) | −0.09 (31) | 31.9% | 36.7% | 21 |
| trace | 8 | 0.10 | 0.21 | +0.06 (5) | +0.16 (3) | – | 62.5% | 37.5% | 0 |
| registrar | 40 | 0.06 | 0.07 | – | – | – | – | – | 0 |
| sexton | 1 | 0.06 | 0.06 | – | – | – | – | – | 0 |
| executor | 17 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 39.9% / 37.7% (652) | – | 25.0% / 23.0% (120) | – | 27.3% of 205 | 22.4% of 67 | 108 (−0.61) / 26 (+0.39) | 18 (−0.54) / 18 (+0.61) |
| archivist | 45.2% / 37.5% (135) | 0.0% / 33.2% (6) | 1.1% / 24.7% (91) | – | 33.3% of 595 | 35.3% of 312 | 41 (−0.21) / 16 (+0.30) | 16 (−0.08) / 7 (+0.22) |
| surveyor | 45.3% / 38.6% (333) | – | 13.4% / 24.9% (127) | – | 32.1% of 418 | 46.5% of 71 | 71 (−0.06) / 2 (+0.06) | 15 (−0.07) / 0 |
| secret_claim | – | – | – | – | 46.9% of 32 | 26.9% of 491 | 0 / 6 (+0.54) | 0 / 111 (+0.92) |
| confessor | 42.5% / 36.9% (153) | – | 18.1% / 24.0% (321) | – | 27.9% of 104 | 63.5% of 52 | 23 (−0.20) / 6 (+0.21) | 52 (−0.13) / 3 (+0.38) |
| clerk | 51.1% / 37.4% (137) | 11.3% / 31.6% (53) | 18.4% / 20.0% (114) | – | 1.4% of 71 | 29.2% of 48 | 72 (−0.06) / 9 (+0.19) | 37 (−0.06) / 9 (+0.26) |
| magistrate | 76.9% / 27.1% (26) | 0.0% / 37.5% (2) | 27.6% / 26.7% (29) | – | 21.0% of 143 | 14.3% of 14 | 13 (−0.07) / 0 | 7 (−0.11) / 6 (+0.17) |
| dowser | 51.7% / 34.0% (60) | – | 25.0% / 27.5% (60) | – | 24.7% of 93 | 30.6% of 121 | 6 (−0.40) / 0 | 12 (−0.07) / 1 (+1.90) |
| gravedigger | 42.6% / 42.6% (47) | – | 12.7% / 12.7% (55) | – | 34.7% of 72 | 0.0% of 3 | 23 (−0.16) / 5 (+2.96) | 13 (−0.07) / 1 (+2.30) |
| chronicler | 35.6% / 29.1% (45) | – | 7.7% / 24.1% (13) | – | 17.1% of 41 | 35.3% of 34 | 14 (−0.33) / 6 (+0.64) | 11 (−0.29) / 4 (+0.81) |
| claim | – | – | – | – | 44.4% of 9 | 12.5% of 8 | 2 (−0.06) / 157 (+0.14) | 6 (−0.07) / 51 (+0.22) |
| gift_hint | 48.5% / 47.2% (68) | – | 26.7% / 27.5% (90) | – | – | – | 27 (−0.32) / 0 | 29 (−0.34) / 0 |
| seer | 36.7% / 39.0% (79) | – | 0.0% / 22.1% (12) | – | 37.8% of 82 | – | 11 (−0.19) / 6 (+0.08) | 0 / 1 (+0.08) |
| monitor | 45.7% / 44.3% (35) | – | – | – | 29.0% of 69 | 0.0% of 5 | 10 (−0.97) / 4 (+0.49) | 0 / 6 (+0.15) |
| psychologist | – | – | – | – | 31.1% of 45 | – | 32 (−0.08) / 3 (+0.66) | 11 (−0.06) / 0 |
| martyr | – | – | – | – | 26.3% of 19 | – | 2 (−0.06) / 7 (+0.89) | – |
| sighting | 80.0% / 36.1% (5) | – | 0.0% / 28.6% (1) | – | 27.8% of 18 | 33.3% of 6 | 0 / 12 (+0.09) | 0 / 2 (+0.08) |
| registrar | – | – | – | – | – | – | 30 (−0.06) / 0 | 5 (−0.06) / 0 |
| nightwatch | 90.9% / 36.0% (11) | – | – | – | 6.2% of 16 | – | 2 (−0.06) / 0 | – |
| augur | 0.0% / 50.0% (1) | – | – | – | 80.0% of 5 | – | 1 (−0.17) / 2 (+0.52) | 1 (−0.17) / 0 |
| veteran | 100.0% / 83.3% (2) | – | – | – | 66.7% of 3 | – | 1 (−0.47) / 0 | – |
| executor | – | – | – | – | – | – | 11 (−0.06) / 0 | 6 (−0.06) / 0 |
| trace | – | – | – | 62.5% / 37.5% (8) | – | – | – | – |
| sexton | – | – | – | – | – | – | 1 (−0.06) / 0 | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibix5+lamplighter+nightwatchx2+sightingx8+tracex2 | 18 | 1.84 | 4.09 | – | – | – | – | – | 2 |
| item:alibix6+lamplighter+nightwatchx2+sightingx7+tracex2 | 18 | 1.65 | 4.05 | – | – | – | – | – | 1 |
| item:claimx2+gravediggerx3 | 17 | 1.64 | 2.91 | – | – | – | – | – | 10 |
| item:alibix2+lamplighterx2+nightwatchx4+sightingx9 | 18 | 1.50 | 4.41 | – | +0.61 (1) | – | 0.0% | 0.0% | 2 |
| item:alibix4+coverage+lamplighterx4+nightwatchx3+sightingx3+tracex2 | 18 | 1.40 | 3.53 | – | – | −0.62 (2) | – | – | 4 |
| item:alibix4+nightwatchx2+refusal+sightingx4+trace | 18 | 1.40 | 2.43 | – | – | – | – | – | 7 |
| item:alibix2+lamplighter+nightwatchx4+refusal+sightingx8+tracex2 | 18 | 1.40 | 4.54 | – | – | −1.11 (2) | – | – | 2 |
| item:alibix5+nightwatchx2+refusal+sightingx4+trace | 18 | 1.35 | 2.39 | – | – | – | – | – | 9 |
| item:alibix2+lamplighterx2+nightwatchx3+sightingx9 | 17 | 1.31 | 4.33 | – | +0.38 (1) | – | 0.0% | 0.0% | 0 |
| item:alibix2+lamplighterx2+nightwatchx3+sightingx7 | 18 | 1.29 | 4.57 | – | +0.24 (2) | – | 0.0% | 0.0% | 0 |
| item:alibix2+coverage+lamplighterx3+nightwatchx3+sightingx4+trace | 18 | 1.29 | 5.31 | – | – | – | – | – | 2 |
| item:alibix3+nightwatchx3+sightingx5+trace | 18 | 1.27 | 4.70 | – | – | −0.37 (2) | – | – | 5 |
| item:alibix4+lamplighterx3+sightingx9 | 16 | 1.26 | 3.97 | +0.14 (2) | +0.22 (2) | – | 50.0% | 33.3% | 2 |
| item:alibix3+nightwatchx3+sightingx7+trace | 35 | 1.26 | 4.87 | +0.38 (3) | +0.11 (1) | −0.19 (1) | 75.0% | 66.7% | 9 |
| item:dowserx4 | 68 | 1.25 | 3.89 | – | +0.83 (9) | −1.75 (9) | 0.0% | 29.6% | 33 |
| item:claimx2+gravedigger | 54 | 1.24 | 3.47 | +0.29 (4) | – | −0.06 (2) | 100.0% | 25.0% | 18 |
| item:alibix4+lamplighterx4+sightingx10 | 18 | 1.21 | 3.75 | – | – | – | – | – | 2 |
| item:alibix3+coverage+lamplighterx3+nightwatchx3+sightingx5+trace | 18 | 1.20 | 4.66 | +0.08 (1) | – | −0.46 (1) | 100.0% | 33.3% | 4 |
| item:lamplighterx2+nightwatchx3+refusal+sightingx4+tracex2 | 18 | 1.18 | 2.88 | – | – | −0.98 (4) | – | – | 4 |
| item:alibix3+nightwatchx3+refusal+sightingx9+tracex2 | 27 | 1.16 | 5.32 | – | – | – | – | – | 3 |
| item:alibix2+lamplighterx2+nightwatchx4+sightingx11 | 16 | 1.08 | 4.23 | – | +0.57 (1) | – | 0.0% | 0.0% | 2 |
| item:monitorx4 | 18 | 1.05 | 2.59 | +0.94 (2) | +0.44 (1) | – | 66.7% | 66.7% | 14 |
| item:alibix2+lamplighter+nightwatch+sightingx3 | 18 | 1.02 | 3.57 | – | – | −0.55 (2) | – | – | 0 |
| item:alibix3+coverage+lamplighterx3+nightwatchx3+sightingx2+trace | 18 | 1.02 | 2.95 | – | – | −0.50 (2) | – | – | 4 |
| item:alibix4+nightwatchx3+sightingx5+trace | 18 | 1.02 | 3.79 | – | – | −0.35 (1) | – | – | 4 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:dowserx2+refusalx3+sighting+surveyor | 25 | 0.30 | 1.44 | – | +0.18 (2) | −0.63 (6) | 0.0% | 66.7% | 5 |
| npc:augurx3+gravedigger | 39 | 0.26 | 1.76 | +0.19 (3) | +0.67 (8) | – | 27.3% | 26.1% | 14 |
| npc:claimx2+clerk+confessor+lamplighterx2+registrarx2+seer+sighting+surveyor+trace | 54 | 0.23 | 1.06 | +0.08 (1) | – | −0.21 (7) | 100.0% | 50.0% | 2 |
| npc:archivist+confessorx3+executor+nightwatchx2+seer+trace | 11 | 0.22 | 0.80 | – | – | – | – | – | 3 |
| npc:clerk+confessor+dowserx2+location+registrar+sighting+surveyor | 19 | 0.20 | 0.46 | – | +0.25 (2) | −0.12 (2) | 0.0% | 50.0% | 5 |
| npc:alibi+refusal+registrar+rumormonger+sighting+trace | 11 | 0.19 | 0.51 | +0.12 (1) | – | −0.11 (2) | 100.0% | 66.7% | 3 |
| npc:archivist+chronicler+confessorx2+refusal | 11 | 0.19 | 0.51 | +0.06 (1) | – | – | 100.0% | 20.0% | 1 |
| npc:archivist+confessor+dowser | 16 | 0.19 | 0.95 | +0.16 (2) | – | – | 100.0% | 100.0% | 8 |
| player:archivist+dowser+location+sighting | 24 | 0.17 | 0.86 | +0.07 (9) | – | – | 100.0% | 37.0% | 8 |
| npc:archivist+dowser+registrarx2 | 16 | 0.17 | 0.57 | +0.19 (2) | – | – | 100.0% | 33.3% | 6 |
| player:clerk+dowser+nightwatchx2 | 45 | 0.17 | 0.60 | +0.10 (1) | +0.13 (3) | −0.15 (5) | 25.0% | 43.3% | 18 |
| player:contextx3+dowser+sighting+trace | 27 | 0.17 | 0.58 | – | +0.06 (11) | −0.05 (1) | 0.0% | 33.3% | 13 |
| player:contextx3+sighting+trace | 20 | 0.16 | 0.27 | – | – | – | – | – | 20 |
| player:contextx2+seer+trace | 10 | 0.16 | 0.20 | – | +0.16 (10) | – | 0.0% | 32.9% | 0 |
| npc:archivist+registrar | 31 | 0.15 | 0.69 | +0.13 (1) | +0.05 (1) | −0.07 (8) | 50.0% | 50.0% | 6 |
| npc:archivist+dowser | 88 | 0.13 | 0.85 | +0.13 (6) | +0.09 (23) | −0.09 (13) | 20.7% | 30.4% | 27 |
| player:contextx4+sighting+trace | 14 | 0.13 | 0.17 | – | – | – | – | – | 14 |
| player:contextx3+refusal+sighting+trace | 32 | 0.13 | 0.17 | – | – | – | – | – | 0 |
| player:alibi+contextx5+sighting+trace | 18 | 0.13 | 0.17 | – | – | – | – | – | 0 |
| player:context+dowserx2+sighting | 11 | 0.13 | 0.33 | – | +0.14 (2) | – | 0.0% | 33.3% | 7 |
| npc:archivist+confessor+nightwatchx3+refusal+registrar+rumormonger+seerx2+sighting | 11 | 0.12 | 0.26 | – | – | – | – | – | 0 |
| npc:archivist+magistrate | 16 | 0.12 | 0.42 | +0.20 (1) | – | −0.07 (1) | 100.0% | 40.0% | 4 |
| npc:dowser+seerx2 | 25 | 0.11 | 0.21 | – | +0.07 (1) | – | 0.0% | 25.0% | 4 |
| player:archivist+contextx2+dowser+trace | 25 | 0.10 | 0.26 | +0.06 (4) | – | – | 100.0% | 34.6% | 14 |
| player:contextx2+trace | 19 | 0.10 | 0.13 | +0.11 (2) | +0.10 (3) | – | 40.0% | 45.0% | 14 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 262.6 | 674.3 | 1305.1 |

Slowest seeds: 100004 (10 NPCs bot, 1305 s), 100010 (10 NPCs bot, 1071 s), 100049 (10 NPCs bot, 1011 s), 100047 (10 NPCs bot, 887 s), 100039 (10 NPCs bot, 773 s), 100043 (10 NPCs bot, 674 s), 100001 (10 NPCs bot, 653 s), 100042 (10 NPCs bot, 532 s), 100011 (10 NPCs bot, 517 s), 100041 (10 NPCs bot, 510 s), 100032 (10 NPCs bot, 432 s), 100023 (10 NPCs bot, 415 s), 100034 (10 NPCs bot, 390 s), 100013 (10 NPCs bot, 367 s), 100029 (10 NPCs bot, 365 s), 100009 (10 NPCs bot, 349 s), 100015 (10 NPCs bot, 343 s), 100000 (10 NPCs bot, 336 s), 100035 (10 NPCs bot, 328 s), 100003 (10 NPCs bot, 327 s)

