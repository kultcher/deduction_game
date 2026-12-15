# Balance sweep report

Records: 50 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `a9276ac21a`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 50 | 56.0% (42.3%–68.8%) | 4.74 | 0.68 | 1.72 | 2.93 | 0.0% | 0.06 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 8.20 | 11.7% | 23.7% | 3.38 | 11.2% | 9.6% | 7.6% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=50)

- The Demon's host was executed.: 28 (56.0%)
- Only two townsfolk remain and the Demon still walks among them.: 12 (24.0%)
- No good soul remains.: 10 (20.0%)
- Demon evidence on the board: 100.0% of games; good win rate 56.0% of 50
- Demon evidence reachable: 74.0% of games; good win rate 56.8% of 37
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
| rumormonger | 32 | 3.2 | 15.6% | 9.4% | 100.0% |
| surveyor | 30 | 4.3 | 3.3% | 13.3% | 100.0% |
| registrar | 27 | 3.2 | 22.2% | 18.5% | 100.0% |
| archivist | 25 | 2.7 | 28.0% | 12.0% | 92.0% |
| clerk | 24 | 3.6 | 12.5% | 16.7% | 95.8% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| dowser | 14 | 7 | 0.0% | 78.6% |
| archivist | 13 | 4 | 0.0% | 30.8% |
| confessor | 12 | 5 | 0.0% | 66.7% |
| lamplighter | 10 | 7 | 0.0% | 60.0% |
| registrar | 10 | 5 | 0.0% | 60.0% |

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
| No kill night survived since the claim | 1 | 100.0% | – |
| One kill night survived | 19 | 52.6% | 36% |
| Two or more | 10 | 70.0% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 73 | 45 | 61.6% | 65% |
| Mid claim (worth 3) | 129 | 50 | 38.8% | 41% |
| Low claim (worth 2) | 59 | 16 | 27.1% | – |
| Claim worth nothing now (spent, Martyr, ...) | 342 | 51 | 14.9% | – |
| The Warden | 15 | 9 | 60.0% | 22% |
| Never claimed | 317 | 21 | 6.6% | 8% |

- Strong good claimants hanged: 4 of 61 (6.6%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.68 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 9, Minion 20, both 0, neither 5 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 28 (0.12 a day across the town; reference about 0.4). Good askers naming evil: 21 of 22 (95.5%) (reference 81%).
- Lookouts kept by the player (bot cells only): 154; saw someone 104; saw the Demon 50.
- Vouches for a claim: 0.72 a game; window alibis for the nominee: 0.06 a game; other exonerations: 0.44 a game.
- Vouches caught (someone saw the subject out): 1, in 1 catches; lies about another rebutted at the meeting: 4.
- Readings about others doubted: 0.90 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 31.28 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.04 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 15 of 35 (42.9%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=50 games, 1508 good votes)

- Yes: 601 (39.9%). Close: 166 (11.0%). Pivotal: 309 (20.5%); close and pivotal: 42 (2.8%).
- After a case about the nominee that day: 741 votes, 414 (55.9%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 589 | 137 |
| shared_execution_priority | 116 | 24 |
| town_pressure | 115 | 29 |
| player_votes_yes | 70 | 20 |
| prefers_block | 32 | 17 |
| self_nomination | 16 | 4 |
| revenant_curse | 13 | 0 |
| gravedigger_wants_hanging | 8 | 0 |
| trusts_nominee | 7 | 0 |
| ill_omened_cost | 5 | 2 |
| player_votes_no | 4 | 1 |
| resentment | 1 | 0 |

## Marked watch

- Games with Marked dealt: 10; with an evil Marked claim: 3.
- (a) The real holder was never hanged: 3 of 3 games with an evil Marked claim; 8 of 10 Marked games in all.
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
| gravedigger | 294 | 0.38 | 3.93 | +0.23 (21) | +0.18 (31) | −0.30 (33) | 40.4% | 40.4% | 143 |
| archivist | 5123 | 0.33 | 2.88 | +0.61 (271) | +0.65 (487) | −0.21 (1062) | 35.8% | 36.0% | 1250 |
| rumormonger | 5736 | 0.32 | 5.17 | +0.18 (1177) | +0.18 (1729) | −0.54 (345) | 40.5% | 38.9% | 1309 |
| monitor | 142 | 0.31 | 3.05 | +0.25 (13) | +0.27 (31) | −0.13 (20) | 29.5% | 33.5% | 30 |
| martyr | 467 | 0.29 | 2.22 | – | – | −0.19 (83) | – | – | 178 |
| chronicler | 804 | 0.28 | 2.93 | +0.24 (74) | +0.29 (96) | −0.21 (79) | 43.5% | 42.4% | 331 |
| magistrate | 673 | 0.28 | 3.18 | +0.34 (55) | +0.18 (84) | −0.43 (70) | 39.6% | 36.9% | 286 |
| dowser | 798 | 0.28 | 3.51 | +0.30 (89) | +0.35 (153) | −0.26 (105) | 36.8% | 32.6% | 151 |
| augur | 88 | 0.25 | 2.17 | +0.62 (7) | +0.23 (15) | −0.13 (8) | 31.8% | 33.8% | 37 |
| secret_claim | 2579 | 0.25 | 5.58 | – | – | −0.14 (431) | – | – | 950 |
| sighting | 79 | 0.25 | 2.14 | +0.30 (5) | +0.53 (4) | −0.20 (16) | 55.6% | 35.2% | 6 |
| confessor | 1347 | 0.24 | 2.08 | +0.16 (199) | +0.16 (426) | −0.46 (92) | 31.8% | 32.1% | 288 |
| veteran | 8 | 0.23 | 0.51 | +0.20 (2) | – | – | 100.0% | 100.0% | 6 |
| surveyor | 4779 | 0.23 | 4.76 | +0.29 (534) | +0.22 (911) | −0.19 (680) | 37.0% | 36.5% | 1108 |
| claim | 775 | 0.20 | 5.17 | +0.06 (1) | – | −0.22 (25) | 100.0% | 100.0% | 80 |
| nightwatch | 39 | 0.18 | 0.54 | +0.34 (10) | +0.40 (1) | −0.09 (3) | 90.9% | 36.0% | 0 |
| psychologist | 177 | 0.17 | 1.82 | +0.45 (6) | +0.60 (9) | −0.16 (16) | 40.0% | 34.0% | 27 |
| trace | 9 | 0.14 | 0.21 | +0.07 (2) | +0.15 (7) | – | 22.2% | 37.5% | 0 |
| clerk | 3543 | 0.13 | 1.31 | +0.08 (543) | +0.08 (1161) | −0.26 (244) | 31.9% | 33.3% | 660 |
| gift_hint | 285 | 0.11 | 0.41 | +0.06 (78) | +0.06 (112) | – | 41.1% | 41.3% | 56 |
| seer | 455 | 0.10 | 0.74 | +0.07 (54) | +0.09 (148) | −0.10 (85) | 26.7% | 38.2% | 30 |
| registrar | 113 | 0.09 | 0.64 | +0.05 (1) | +0.05 (6) | −0.10 (1) | 14.3% | 20.0% | 6 |
| executor | 40 | 0.08 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| gravedigger | 249 | 0.39 | 3.93 | +0.28 (16) | +0.19 (30) | −0.30 (25) | 34.8% | 34.8% | 122 |
| rumormonger | 1956 | 0.34 | 5.17 | +0.20 (320) | +0.19 (453) | −0.51 (119) | 41.4% | 40.2% | 659 |
| archivist | 1907 | 0.32 | 2.81 | +0.57 (84) | +0.63 (153) | −0.21 (329) | 35.4% | 35.0% | 649 |
| augur | 51 | 0.32 | 2.17 | +0.81 (5) | +0.24 (7) | −0.14 (6) | 41.7% | 40.0% | 22 |
| monitor | 142 | 0.31 | 3.05 | +0.25 (13) | +0.27 (31) | −0.13 (20) | 29.5% | 33.5% | 30 |
| dowser | 468 | 0.30 | 2.13 | +0.35 (58) | +0.33 (106) | −0.33 (57) | 35.4% | 30.5% | 74 |
| chronicler | 419 | 0.29 | 2.93 | +0.27 (36) | +0.34 (44) | −0.25 (41) | 45.0% | 46.1% | 194 |
| martyr | 205 | 0.29 | 2.22 | – | – | −0.17 (28) | – | – | 95 |
| magistrate | 445 | 0.27 | 2.79 | +0.31 (36) | +0.19 (67) | −0.55 (38) | 35.0% | 34.1% | 201 |
| confessor | 911 | 0.24 | 2.08 | +0.15 (125) | +0.16 (328) | −0.61 (59) | 27.6% | 29.6% | 194 |
| surveyor | 1745 | 0.24 | 4.76 | +0.30 (180) | +0.21 (291) | −0.18 (194) | 38.2% | 37.7% | 582 |
| veteran | 8 | 0.23 | 0.51 | +0.20 (2) | – | – | 100.0% | 100.0% | 6 |
| secret_claim | 1310 | 0.22 | 5.15 | – | – | −0.12 (188) | – | – | 578 |
| sighting | 70 | 0.22 | 2.08 | +0.30 (5) | +0.53 (4) | −0.18 (13) | 55.6% | 35.2% | 5 |
| claim | 362 | 0.21 | 5.17 | +0.06 (1) | – | −0.19 (15) | 100.0% | 100.0% | 61 |
| psychologist | 142 | 0.20 | 1.82 | +0.45 (6) | +0.60 (9) | −0.16 (16) | 40.0% | 34.0% | 27 |
| nightwatch | 39 | 0.18 | 0.54 | +0.34 (10) | +0.40 (1) | −0.09 (3) | 90.9% | 36.0% | 0 |
| clerk | 1039 | 0.15 | 1.31 | +0.08 (122) | +0.09 (270) | −0.29 (54) | 31.1% | 31.8% | 305 |
| trace | 9 | 0.14 | 0.21 | +0.07 (2) | +0.15 (7) | – | 22.2% | 37.5% | 0 |
| gift_hint | 114 | 0.11 | 0.41 | +0.07 (24) | +0.06 (43) | – | 35.8% | 36.4% | 31 |
| seer | 294 | 0.10 | 0.74 | +0.08 (30) | +0.10 (84) | −0.09 (59) | 26.3% | 36.9% | 24 |
| registrar | 70 | 0.09 | 0.64 | +0.05 (1) | +0.05 (6) | −0.10 (1) | 14.3% | 20.0% | 6 |
| executor | 24 | 0.08 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 42.0% / 41.2% (690) | – | 36.1% / 31.8% (83) | – | 36.4% of 247 | 30.9% of 94 | 107 (−0.80) / 43 (+0.36) | 11 (−0.43) / 22 (+2.00) |
| archivist | 57.9% / 42.8% (145) | 0.0% / 33.2% (6) | 0.0% / 22.0% (86) | – | 35.8% of 586 | 34.0% of 306 | 44 (−0.14) / 18 (+0.27) | 18 (−0.11) / 8 (+0.33) |
| surveyor | 45.6% / 41.6% (333) | – | 20.3% / 28.3% (138) | – | 34.3% of 429 | 41.2% of 114 | 109 (−0.07) / 3 (+0.08) | 31 (−0.07) / 6 (+0.92) |
| secret_claim | – | – | – | – | 40.2% of 82 | 30.8% of 504 | 0 / 16 (+0.65) | 0 / 130 (+0.99) |
| clerk | 47.6% / 36.5% (170) | 20.6% / 40.0% (63) | 17.6% / 23.6% (159) | – | 2.8% of 71 | 43.4% of 53 | 98 (−0.08) / 9 (+0.27) | 46 (−0.08) / 12 (+0.39) |
| confessor | 43.0% / 36.6% (158) | – | 19.3% / 25.8% (295) | – | 22.9% of 109 | 57.6% of 59 | 30 (−0.14) / 11 (+0.39) | 51 (−0.14) / 4 (+0.52) |
| dowser | 48.3% / 36.0% (87) | – | 20.8% / 24.3% (77) | – | 27.8% of 115 | 26.6% of 94 | 5 (−0.07) / 0 | 15 (−0.07) / 1 (+0.15) |
| magistrate | 26.1% / 28.4% (46) | 70.0% / 70.8% (10) | 36.2% / 31.8% (47) | – | 30.6% of 72 | 42.3% of 26 | 21 (−0.15) / 0 | 13 (−0.07) / 0 |
| chronicler | 47.3% / 51.1% (55) | – | 40.0% / 35.1% (25) | – | 43.5% of 62 | 37.8% of 37 | 22 (−0.38) / 6 (+0.63) | 9 (−0.55) / 9 (+0.65) |
| claim | – | – | 100.0% / 100.0% (1) | – | 35.7% of 14 | 23.8% of 42 | 4 (−0.08) / 169 (+0.16) | 12 (−0.08) / 59 (+0.45) |
| seer | 28.3% / 37.9% (106) | – | 0.0% / 22.9% (8) | – | 43.3% of 120 | 31.8% of 22 | 11 (−0.23) / 3 (+0.32) | 0 / 0 |
| gravedigger | 85.7% / 85.7% (14) | – | 12.5% / 12.5% (32) | – | 44.2% of 52 | 50.0% of 4 | 12 (−0.11) / 4 (+2.50) | 8 (−0.08) / 1 (+1.25) |
| martyr | – | – | – | – | 34.8% of 69 | – | 5 (−0.08) / 11 (+0.71) | – |
| monitor | 29.5% / 33.5% (44) | – | – | – | 36.4% of 55 | – | 8 (−2.16) / 5 (+0.52) | – |
| psychologist | 40.0% / 34.0% (15) | – | – | – | 33.3% of 48 | – | 44 (−0.09) / 2 (+0.53) | 6 (−0.08) / 0 |
| gift_hint | 48.6% / 49.7% (35) | – | 21.9% / 21.9% (32) | – | – | – | 10 (−0.41) / 0 | 6 (−0.41) / 0 |
| sighting | 55.6% / 35.2% (9) | – | – | – | 33.3% of 39 | 0.0% of 2 | 0 / 12 (+0.27) | 0 / 3 (+0.11) |
| registrar | – | – | 14.3% / 20.0% (7) | – | – | 11.1% of 9 | 34 (−0.08) / 0 | 7 (−0.08) / 1 (+0.64) |
| augur | 33.3% / 50.0% (3) | – | 44.4% / 36.7% (9) | – | 57.1% of 7 | 50.0% of 4 | 1 (−0.18) / 0 | 4 (−1.18) / 1 (+0.37) |
| nightwatch | 90.9% / 36.0% (11) | – | – | – | 13.0% of 23 | – | 5 (−0.06) / 0 | – |
| executor | – | – | – | – | – | – | 24 (−0.08) / 0 | – |
| trace | – | – | – | 22.2% / 37.5% (9) | – | – | – | – |
| veteran | 100.0% / 100.0% (2) | – | – | – | – | – | 0 / 0 | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibi+nightwatchx2+refusalx2+sightingx9+trace | 21 | 1.66 | 4.19 | – | – | – | – | – | 4 |
| item:alibi+nightwatchx2+refusalx2+sightingx11+trace | 27 | 1.39 | 4.16 | – | – | – | – | – | 4 |
| item:claimx2+gravedigger | 98 | 1.34 | 4.61 | +0.69 (1) | – | −0.36 (7) | 100.0% | 25.0% | 38 |
| core:alibix2+chronicler+clerk+dowserx2+magistrate+nightwatchx3+refusalx2+sightingx6+tracex2 | 16 | 1.33 | 2.49 | – | +1.81 (2) | – | 0.0% | 0.0% | 2 |
| item:alibix2+nightwatchx2+refusalx2+sightingx9+trace | 18 | 1.21 | 3.07 | – | – | – | – | – | 2 |
| item:alibix6+nightwatchx2+sightingx2+trace | 18 | 1.19 | 2.68 | – | – | −0.62 (2) | – | – | 2 |
| item:alibix4+nightwatchx3+sightingx7 | 15 | 1.19 | 2.80 | +0.97 (1) | – | −0.94 (1) | 100.0% | 50.0% | 2 |
| item:alibix3+coverage+nightwatchx2+sightingx2 | 18 | 1.14 | 4.85 | – | – | −0.79 (6) | – | – | 0 |
| item:alibix4+lamplighterx3+sightingx9+trace | 17 | 1.13 | 2.96 | – | – | – | – | – | 3 |
| item:alibix4+nightwatch+refusalx2+sightingx4+tracex2 | 18 | 1.10 | 2.45 | – | – | – | – | – | 5 |
| item:alibix2+refusal+sightingx6+trace | 17 | 1.10 | 3.64 | – | – | – | – | – | 6 |
| item:alibix5+lamplighterx4+refusal+sightingx14+trace | 17 | 1.06 | 3.86 | – | – | – | – | – | 4 |
| item:alibix2+lamplighter+nightwatchx2+sightingx4+tracex2 | 27 | 1.04 | 3.22 | +1.25 (2) | – | – | 100.0% | 22.5% | 1 |
| item:alibi+lamplighter+nightwatch+sighting | 18 | 1.04 | 5.57 | – | – | −0.62 (4) | – | – | 0 |
| item:claimx2+surveyorx2 | 139 | 1.02 | 3.26 | – | +0.82 (7) | −1.21 (30) | 0.0% | 33.3% | 24 |
| item:confessor+psychologist+registrar | 59 | 1.02 | 2.42 | +0.86 (8) | +0.75 (13) | – | 38.1% | 38.1% | 22 |
| item:alibix2+lamplighterx2+nightwatchx2+refusalx3+sightingx3+trace | 27 | 1.01 | 2.60 | – | – | −0.99 (3) | – | – | 0 |
| item:alibix3+lamplighterx3+sightingx15+trace | 17 | 0.99 | 3.96 | +1.01 (2) | +0.25 (2) | – | 50.0% | 33.3% | 2 |
| item:alibix4+lamplighter+nightwatchx2+sightingx7+tracex2 | 18 | 0.98 | 2.33 | – | – | – | – | – | 4 |
| item:alibi+nightwatchx2+sightingx4 | 36 | 0.97 | 3.70 | +1.16 (3) | – | −0.33 (4) | 100.0% | 41.1% | 4 |
| item:alibix2+lamplighterx4+sightingx10+tracex2 | 18 | 0.92 | 1.84 | – | +0.10 (1) | – | 0.0% | 0.0% | 6 |
| item:alibi+nightwatchx2+sightingx7 | 27 | 0.87 | 3.17 | – | – | −0.43 (3) | – | – | 3 |
| item:alibix2+nightwatchx2+sightingx2+trace | 18 | 0.86 | 2.93 | – | – | −0.70 (2) | – | – | 5 |
| item:alibix2+lamplighterx2+nightwatchx2+sighting | 18 | 0.85 | 5.59 | – | – | −0.35 (4) | – | – | 2 |
| item:alibix3+lamplighterx2+nightwatchx2+refusalx3+sightingx4+trace | 18 | 0.84 | 1.78 | – | – | – | – | – | 0 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:confessor+rumormonger | 11 | 0.22 | 0.58 | +0.15 (1) | +0.20 (1) | −0.40 (1) | 50.0% | 22.5% | 3 |
| npc:dowserx2+nightwatchx2 | 32 | 0.22 | 1.41 | +0.17 (5) | +0.11 (5) | −0.39 (6) | 50.0% | 51.6% | 7 |
| npc:magistrate+registrar | 22 | 0.20 | 0.82 | – | – | −0.07 (1) | – | – | 6 |
| player:contextx3+dowser+registrar+trace | 22 | 0.19 | 0.57 | +0.36 (7) | +0.12 (1) | −0.14 (2) | 87.5% | 49.1% | 1 |
| player:contextx3+dowser+sighting+trace | 18 | 0.19 | 0.43 | – | +0.05 (5) | −0.29 (10) | 0.0% | 37.1% | 0 |
| npc:coverage+dowser+rumormonger+seerx2 | 12 | 0.18 | 0.52 | +0.20 (4) | +0.10 (1) | – | 80.0% | 50.0% | 3 |
| player:contextx2+seerx2+trace | 13 | 0.17 | 0.27 | – | – | – | – | – | 13 |
| player:confessor+dowser | 17 | 0.15 | 0.30 | – | – | −0.14 (1) | – | – | 5 |
| npc:archivist+registrar | 44 | 0.15 | 0.79 | – | – | −0.08 (12) | – | – | 7 |
| player:contextx8+locationx2+seer+trace | 10 | 0.15 | 0.37 | +0.20 (6) | – | – | 100.0% | 52.8% | 1 |
| npc:chronicler+dowserx3 | 12 | 0.14 | 0.35 | +0.25 (1) | – | – | 100.0% | 50.0% | 3 |
| npc:dowser+registrarx5 | 12 | 0.13 | 0.37 | – | – | −0.09 (1) | – | – | 4 |
| npc:dowserx4 | 21 | 0.13 | 0.34 | +0.06 (1) | +0.23 (3) | −0.10 (2) | 25.0% | 50.0% | 11 |
| npc:psychologistx4+trace | 15 | 0.13 | 0.50 | +0.48 (2) | – | – | 100.0% | 66.7% | 10 |
| player:contextx5+sighting+trace | 21 | 0.12 | 0.16 | – | – | – | – | – | 21 |
| npc:archivist+dowserx3 | 18 | 0.12 | 0.33 | +0.09 (2) | +0.12 (1) | −0.09 (2) | 66.7% | 46.7% | 4 |
| npc:chronicler+dowser | 13 | 0.12 | 0.37 | – | +0.14 (5) | −0.07 (1) | 0.0% | 31.7% | 1 |
| player:archivist+dowser+sighting | 10 | 0.11 | 0.21 | – | +0.16 (4) | −0.09 (4) | 0.0% | 33.3% | 0 |
| player:contextx2+location+sighting+trace | 11 | 0.11 | 0.16 | +0.11 (11) | – | – | 100.0% | 24.7% | 0 |
| player:alibi+contextx6+location+sighting+trace | 15 | 0.11 | 0.15 | – | – | – | – | – | 0 |
| npc:archivist+dowser | 66 | 0.10 | 0.32 | +0.12 (9) | +0.06 (6) | −0.11 (3) | 60.0% | 30.8% | 10 |
| npc:alibi+clerk+evening+magistrate+seer+trace | 17 | 0.10 | 0.21 | +0.07 (1) | – | – | 100.0% | 25.0% | 5 |
| player:contextx6+psychologist+sighting+trace | 10 | 0.10 | 0.26 | – | – | – | – | – | 7 |
| player:contextx2+trace | 31 | 0.10 | 0.14 | +0.10 (23) | – | – | 100.0% | 40.9% | 8 |
| player:contextx3+psychologist+trace | 10 | 0.10 | 0.14 | – | +0.10 (9) | – | 0.0% | 35.0% | 1 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 418.0 | 861.3 | 1081.8 |

Slowest seeds: 100046 (10 NPCs bot, 1082 s), 100043 (10 NPCs bot, 1025 s), 100000 (10 NPCs bot, 991 s), 100034 (10 NPCs bot, 961 s), 100039 (10 NPCs bot, 931 s), 100010 (10 NPCs bot, 861 s), 100004 (10 NPCs bot, 824 s), 100045 (10 NPCs bot, 821 s), 100041 (10 NPCs bot, 762 s), 100042 (10 NPCs bot, 714 s), 100032 (10 NPCs bot, 708 s), 100001 (10 NPCs bot, 627 s), 100036 (10 NPCs bot, 565 s), 100031 (10 NPCs bot, 559 s), 100035 (10 NPCs bot, 529 s), 100028 (10 NPCs bot, 528 s), 100049 (10 NPCs bot, 519 s), 100029 (10 NPCs bot, 502 s), 100040 (10 NPCs bot, 493 s), 100027 (10 NPCs bot, 492 s)

