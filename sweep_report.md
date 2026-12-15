# Balance sweep report

Records: 50 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `05bc4de7cd`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 50 | 80.0% (67.0%–88.8%) | 4.04 | 0.74 | 2.02 | 2.33 | 2.0% | 0.20 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 9.24 | 12.8% | 25.1% | 4.02 | 8.5% | 9.1% | 9.1% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=50)

- The Demon's host was executed.: 40 (80.0%)
- Only two townsfolk remain and the Demon still walks among them.: 8 (16.0%)
- No good soul remains.: 2 (4.0%)
- Demon evidence on the board: 100.0% of games; good win rate 80.0% of 50
- Demon evidence reachable: 68.0% of games; good win rate 82.4% of 34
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
| rumormonger | 32 | 3.2 | 9.4% | 18.8% | 100.0% |
| surveyor | 30 | 3.2 | 6.7% | 6.7% | 93.3% |
| registrar | 27 | 2.6 | 22.2% | 3.7% | 85.2% |
| archivist | 25 | 2.6 | 16.0% | 12.0% | 92.0% |
| clerk | 24 | 3.9 | 0.0% | 12.5% | 100.0% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| dowser | 14 | 7 | 0.0% | 71.4% |
| archivist | 13 | 4 | 0.0% | 53.8% |
| confessor | 12 | 5 | 0.0% | 75.0% |
| registrar | 11 | 5 | 0.0% | 63.6% |
| seer | 10 | 2 | 0.0% | 60.0% |
| lamplighter | 10 | 7 | 0.0% | 80.0% |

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
| No kill night survived since the claim | 5 | 40.0% | – |
| One kill night survived | 15 | 40.0% | 36% |
| Two or more | 7 | 71.4% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 60 | 38 | 63.3% | 65% |
| Mid claim (worth 3) | 76 | 40 | 52.6% | 41% |
| Low claim (worth 2) | 41 | 14 | 34.1% | – |
| Claim worth nothing now (spent, Martyr, ...) | 267 | 26 | 9.7% | – |
| The Warden | 10 | 3 | 30.0% | 22% |
| Never claimed | 274 | 22 | 8.0% | 8% |

- Strong good claimants hanged: 5 of 61 (8.2%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.74 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 12, Minion 21, both 0, neither 4 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 23 (0.11 a day across the town; reference about 0.4). Good askers naming evil: 13 of 15 (86.7%) (reference 81%).
- Lookouts kept by the player (bot cells only): 117; saw someone 79; saw the Demon 34.
- Vouches for a claim: 0.52 a game; window alibis for the nominee: 0.04 a game; other exonerations: 0.50 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 5.
- Readings about others doubted: 0.80 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 27.76 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.04 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 15 of 35 (42.9%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=50 games, 1999 good votes)

- Yes: 870 (43.5%). Close: 198 (9.9%). Pivotal: 330 (16.5%); close and pivotal: 30 (1.5%).
- After a case about the nominee that day: 783 votes, 507 (64.8%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 583 | 87 |
| prefers_block | 137 | 74 |
| shared_execution_priority | 80 | 11 |
| town_pressure | 66 | 9 |
| player_votes_yes | 38 | 9 |
| self_nomination | 32 | 0 |
| revenant_curse | 32 | 0 |
| player_votes_no | 18 | 3 |
| gravedigger_wants_hanging | 10 | 0 |
| trusts_nominee | 8 | 1 |
| ill_omened_cost | 3 | 2 |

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
| dowser | 643 | 0.39 | 2.85 | +0.38 (88) | +0.31 (134) | −0.43 (76) | 39.6% | 31.5% | 94 |
| veteran | 54 | 0.38 | 0.86 | – | +0.54 (10) | −0.22 (12) | 0.0% | 32.4% | 12 |
| gravedigger | 633 | 0.33 | 3.55 | +0.17 (36) | +0.17 (82) | −0.21 (63) | 30.5% | 30.5% | 258 |
| archivist | 4709 | 0.27 | 2.66 | +0.58 (248) | +0.56 (473) | −0.17 (878) | 34.4% | 34.3% | 1196 |
| rumormonger | 4865 | 0.27 | 4.64 | +0.15 (929) | +0.15 (1516) | −0.45 (241) | 38.0% | 36.2% | 1233 |
| monitor | 175 | 0.26 | 2.12 | +0.14 (6) | +0.32 (20) | −0.12 (21) | 23.1% | 31.5% | 42 |
| martyr | 665 | 0.25 | 2.30 | – | – | −0.16 (113) | – | – | 254 |
| chronicler | 542 | 0.23 | 2.16 | +0.26 (40) | +0.24 (62) | −0.14 (40) | 39.2% | 37.3% | 246 |
| confessor | 1337 | 0.21 | 1.96 | +0.14 (195) | +0.13 (413) | −0.44 (84) | 32.1% | 32.5% | 373 |
| surveyor | 3723 | 0.21 | 3.01 | +0.22 (416) | +0.19 (752) | −0.16 (456) | 35.6% | 33.9% | 943 |
| magistrate | 614 | 0.20 | 2.01 | +0.27 (45) | +0.21 (83) | −0.15 (70) | 35.2% | 33.3% | 194 |
| secret_claim | 2228 | 0.20 | 5.67 | – | – | −0.11 (393) | – | – | 684 |
| nightwatch | 29 | 0.19 | 0.43 | +0.28 (10) | +0.34 (1) | −0.14 (1) | 90.9% | 36.0% | 0 |
| augur | 45 | 0.18 | 1.15 | +0.11 (5) | +0.13 (7) | – | 41.7% | 31.4% | 25 |
| gift_hint | 804 | 0.17 | 0.41 | +0.05 (106) | +0.05 (272) | – | 28.0% | 27.3% | 102 |
| claim | 510 | 0.13 | 4.60 | – | – | −0.28 (4) | – | – | 1 |
| trace | 5 | 0.13 | 0.26 | +0.13 (5) | – | – | 100.0% | 42.9% | 0 |
| psychologist | 95 | 0.12 | 0.73 | – | – | −0.14 (2) | – | – | 20 |
| clerk | 2826 | 0.11 | 1.10 | +0.07 (400) | +0.07 (801) | −0.20 (242) | 33.3% | 34.1% | 546 |
| seer | 350 | 0.10 | 0.47 | +0.09 (14) | +0.12 (102) | −0.08 (67) | 12.1% | 32.5% | 43 |
| sighting | 30 | 0.10 | 0.16 | +0.09 (3) | +0.09 (1) | −0.09 (3) | 75.0% | 34.4% | 0 |
| registrar | 75 | 0.06 | 0.07 | – | – | – | – | – | 0 |
| executor | 61 | 0.06 | 0.08 | – | – | – | – | – | 0 |
| sexton | 1 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| veteran | 54 | 0.38 | 0.86 | – | +0.54 (10) | −0.22 (12) | 0.0% | 32.4% | 12 |
| dowser | 469 | 0.37 | 2.46 | +0.29 (61) | +0.28 (114) | −0.45 (56) | 34.9% | 30.8% | 70 |
| gravedigger | 430 | 0.35 | 3.55 | +0.17 (18) | +0.16 (57) | −0.23 (37) | 24.0% | 24.0% | 188 |
| rumormonger | 1955 | 0.28 | 4.64 | +0.16 (293) | +0.15 (509) | −0.34 (84) | 36.5% | 34.3% | 681 |
| monitor | 149 | 0.28 | 2.12 | +0.15 (5) | +0.35 (17) | −0.12 (20) | 22.7% | 31.1% | 40 |
| archivist | 1889 | 0.26 | 2.66 | +0.56 (85) | +0.52 (175) | −0.17 (284) | 32.7% | 32.2% | 641 |
| martyr | 375 | 0.25 | 2.30 | – | – | −0.17 (52) | – | – | 163 |
| chronicler | 295 | 0.23 | 1.89 | +0.20 (14) | +0.27 (31) | −0.13 (21) | 31.1% | 32.1% | 153 |
| confessor | 962 | 0.21 | 1.95 | +0.14 (141) | +0.13 (331) | −0.52 (49) | 29.9% | 30.2% | 256 |
| surveyor | 1474 | 0.20 | 2.50 | +0.21 (131) | +0.18 (278) | −0.15 (145) | 32.0% | 32.4% | 509 |
| magistrate | 519 | 0.20 | 2.01 | +0.29 (39) | +0.21 (70) | −0.16 (54) | 35.8% | 33.6% | 170 |
| secret_claim | 1024 | 0.20 | 5.67 | – | – | −0.10 (138) | – | – | 414 |
| nightwatch | 29 | 0.19 | 0.43 | +0.28 (10) | +0.34 (1) | −0.14 (1) | 90.9% | 36.0% | 0 |
| gift_hint | 242 | 0.17 | 0.41 | +0.05 (18) | +0.06 (59) | – | 23.4% | 23.9% | 55 |
| augur | 29 | 0.16 | 0.86 | +0.11 (3) | +0.11 (4) | – | 42.9% | 31.0% | 17 |
| psychologist | 72 | 0.13 | 0.73 | – | – | −0.14 (2) | – | – | 20 |
| trace | 5 | 0.13 | 0.26 | +0.13 (5) | – | – | 100.0% | 42.9% | 0 |
| claim | 224 | 0.13 | 3.85 | – | – | −0.26 (2) | – | – | 1 |
| clerk | 971 | 0.11 | 1.06 | +0.07 (102) | +0.07 (223) | −0.20 (68) | 31.4% | 31.8% | 297 |
| seer | 234 | 0.10 | 0.46 | +0.09 (14) | +0.11 (62) | −0.08 (44) | 18.4% | 31.4% | 28 |
| sighting | 30 | 0.10 | 0.16 | +0.09 (3) | +0.09 (1) | −0.09 (3) | 75.0% | 34.4% | 0 |
| registrar | 41 | 0.07 | 0.07 | – | – | – | – | – | 0 |
| executor | 29 | 0.06 | 0.08 | – | – | – | – | – | 0 |
| sexton | 1 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 37.9% / 35.8% (681) | – | 28.9% / 26.3% (121) | – | 30.3% of 234 | 18.8% of 69 | 110 (−0.86) / 24 (+0.41) | 19 (−0.27) / 16 (+0.76) |
| archivist | 50.0% / 38.4% (162) | 0.0% / 33.2% (6) | 4.3% / 21.2% (92) | – | 32.5% of 542 | 29.1% of 320 | 56 (−0.21) / 10 (+0.31) | 13 (−0.08) / 7 (+0.20) |
| surveyor | 37.9% / 34.4% (298) | – | 16.2% / 27.1% (111) | – | 30.4% of 381 | 34.9% of 83 | 67 (−0.07) / 2 (+0.08) | 23 (−0.07) / 0 |
| secret_claim | – | – | – | – | 38.0% of 108 | 25.0% of 388 | 0 / 22 (+0.53) | 0 / 92 (+0.91) |
| clerk | 47.0% / 36.3% (149) | 13.8% / 31.3% (65) | 20.7% / 26.1% (111) | – | 12.5% of 104 | 51.9% of 54 | 81 (−0.07) / 13 (+0.20) | 31 (−0.06) / 8 (+0.22) |
| confessor | 43.9% / 38.6% (157) | – | 22.9% / 26.1% (315) | – | 18.8% of 64 | 45.1% of 82 | 21 (−0.18) / 4 (+0.50) | 47 (−0.13) / 16 (+0.54) |
| magistrate | 36.4% / 30.8% (44) | 42.1% / 54.1% (19) | 32.6% / 27.8% (46) | – | 25.4% of 118 | 22.2% of 81 | 9 (−0.07) / 4 (+0.36) | 13 (−0.08) / 6 (+0.24) |
| dowser | 47.1% / 33.5% (70) | – | 26.7% / 29.0% (105) | – | 23.3% of 103 | 30.8% of 104 | 6 (−0.37) / 0 | 10 (−0.07) / 1 (+1.90) |
| gravedigger | 35.9% / 35.9% (39) | – | 11.1% / 11.1% (36) | – | 26.1% of 92 | 34.2% of 38 | 16 (−0.25) / 5 (+3.00) | 12 (−0.07) / 4 (+1.09) |
| martyr | – | – | – | – | 28.4% of 134 | – | 3 (−0.06) / 27 (+0.96) | – |
| chronicler | 25.0% / 26.2% (28) | – | 41.2% / 42.0% (17) | – | 20.5% of 39 | 56.5% of 23 | 16 (−0.33) / 4 (+0.72) | 12 (−0.38) / 3 (+0.39) |
| gift_hint | 34.6% / 30.8% (26) | – | 17.6% / 20.4% (51) | – | – | – | 48 (−0.32) / 0 | 62 (−0.31) / 0 |
| seer | 23.3% / 34.5% (60) | – | 0.0% / 19.7% (16) | – | 42.9% of 98 | 22.2% of 9 | 11 (−0.16) / 8 (+0.16) | 0 / 4 (+0.25) |
| claim | – | – | – | – | – | 28.6% of 7 | 2 (−0.07) / 145 (+0.10) | 11 (−0.08) / 58 (+0.17) |
| monitor | 22.7% / 31.1% (22) | – | – | – | 31.2% of 64 | 0.0% of 5 | 8 (−1.12) / 4 (+0.49) | 0 / 6 (+0.14) |
| psychologist | – | – | – | – | 22.2% of 9 | – | 33 (−0.10) / 0 | 10 (−0.07) / 0 |
| veteran | 0.0% / 32.4% (10) | – | – | – | 44.4% of 27 | – | 5 (−0.79) / 0 | – |
| registrar | – | – | – | – | – | – | 32 (−0.06) / 0 | 3 (−0.07) / 0 |
| sighting | 75.0% / 34.4% (4) | – | – | – | 25.0% of 12 | – | 0 / 12 (+0.09) | 0 / 2 (+0.08) |
| nightwatch | 90.9% / 36.0% (11) | – | – | – | 6.2% of 16 | – | 2 (−0.06) / 0 | – |
| augur | 50.0% / 41.7% (4) | – | 33.3% / 16.7% (3) | – | – | 0.0% of 1 | 2 (−0.20) / 0 | 2 (−0.30) / 0 |
| executor | – | – | – | – | – | – | 20 (−0.07) / 0 | 9 (−0.06) / 0 |
| trace | – | – | – | 100.0% / 42.9% (5) | – | – | – | – |
| sexton | – | – | – | – | – | – | 1 (−0.06) / 0 | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| core:alibix2+archivist+chronicler+lamplighterx3+monitorx3+refusal+sightingx10+tracex2 | 18 | 1.40 | 3.62 | – | – | – | – | – | 2 |
| item:alibi+lamplighterx3+nightwatchx3+refusal+sightingx9+trace | 24 | 1.35 | 4.98 | – | – | – | – | – | 0 |
| item:alibix7+lamplighter+nightwatchx2+refusalx2+sightingx6 | 18 | 1.32 | 2.30 | – | – | −1.05 (2) | – | – | 2 |
| item:alibix4+lamplighter+nightwatchx2+refusalx2+sightingx5 | 17 | 1.25 | 3.15 | – | – | −0.47 (2) | – | – | 2 |
| item:alibi+lamplighterx2+nightwatchx3+sightingx5+trace | 35 | 1.24 | 3.15 | – | +0.07 (1) | −1.17 (4) | 0.0% | 25.0% | 4 |
| item:alibix5+lamplighterx4+refusal+sightingx9 | 16 | 1.21 | 3.59 | – | – | −0.52 (2) | – | – | 1 |
| item:alibix4+coverage+lamplighterx3+nightwatchx3+refusal+sightingx5+trace | 24 | 1.20 | 3.30 | – | – | −0.50 (3) | – | – | 3 |
| item:alibi+nightwatchx2+sightingx4+tracex2 | 18 | 1.07 | 4.07 | +0.51 (2) | +0.91 (1) | −0.48 (2) | 66.7% | 38.9% | 2 |
| item:alibi+lamplighterx4+sightingx6 | 18 | 1.06 | 2.72 | +0.91 (1) | +0.36 (1) | – | 50.0% | 50.0% | 7 |
| item:alibix2+lamplighter+nightwatch+sightingx3 | 18 | 1.02 | 3.57 | – | – | −0.54 (2) | – | – | 0 |
| item:alibi+nightwatchx2+sightingx3+tracex2 | 18 | 1.02 | 3.80 | +0.58 (2) | +0.59 (2) | −0.62 (2) | 50.0% | 36.7% | 2 |
| core:alibi+lamplighterx2+magistratex2+nightwatchx3+rumormonger+sightingx5+surveyor+trace | 17 | 1.01 | 2.05 | +0.63 (2) | – | – | 100.0% | 50.0% | 2 |
| item:dowserx4 | 120 | 1.00 | 4.54 | – | +0.63 (10) | −1.80 (13) | 0.0% | 38.3% | 74 |
| item:alibix3+lamplighterx3+refusalx2+sightingx8+trace | 15 | 1.00 | 2.98 | – | – | – | – | – | 0 |
| item:alibix4+lamplighter+nightwatch+sightingx3 | 18 | 0.99 | 2.18 | – | – | −0.56 (2) | – | – | 0 |
| item:alibix4+lamplighterx4+sightingx11+trace | 27 | 0.98 | 3.35 | – | – | – | – | – | 9 |
| item:alibi+lamplighterx2+nightwatchx2+sightingx5 | 25 | 0.98 | 5.08 | +0.19 (1) | +0.11 (2) | −0.14 (1) | 33.3% | 20.0% | 0 |
| item:alibix2+coveragex2+nightwatch+sightingx4+tracex2 | 18 | 0.96 | 3.92 | – | +0.41 (2) | −1.04 (2) | 0.0% | 33.3% | 6 |
| item:alibix4+nightwatchx2+sightingx3+trace | 18 | 0.95 | 2.78 | – | – | −0.44 (2) | – | – | 2 |
| item:alibix3+coveragex2+nightwatch+sightingx4+tracex2 | 33 | 0.93 | 3.19 | – | +0.26 (1) | −1.06 (4) | 0.0% | 33.3% | 14 |
| item:alibix2+lamplighterx2+nightwatchx2+sightingx3+trace | 18 | 0.91 | 2.92 | – | – | −0.38 (2) | – | – | 2 |
| item:alibix4+nightwatchx2+sighting+trace | 18 | 0.91 | 2.07 | – | – | −0.16 (2) | – | – | 2 |
| item:alibix5+refusal+sightingx5+trace | 16 | 0.89 | 3.31 | – | – | −0.13 (1) | – | – | 4 |
| item:alibix5+nightwatchx2+refusal+sightingx7 | 18 | 0.88 | 1.99 | – | – | −0.19 (2) | – | – | 2 |
| core:alibix3+archivist+claimx2+confessor+dowserx2+gravedigger+refusalx2+rumormongerx2+seerx3+sightingx7+surveyor | 18 | 0.86 | 1.96 | – | – | – | – | – | 2 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:archivist+dowserx3+rumormongerx2 | 22 | 0.41 | 1.83 | – | – | – | – | – | 6 |
| npc:alibi+augurx3+clerk+gravedigger+sighting | 22 | 0.35 | 1.43 | – | – | – | – | – | 9 |
| npc:clerk+dowser+executorx2+registrar+rumormonger | 24 | 0.28 | 1.11 | +0.60 (4) | – | – | 100.0% | 100.0% | 10 |
| npc:archivist+confessor+nightwatch+seerx2+sighting | 23 | 0.24 | 1.44 | – | +0.13 (3) | −0.08 (3) | 0.0% | 25.0% | 2 |
| npc:clerk+dowser+registrarx2+rumormonger+trace | 21 | 0.22 | 0.74 | +0.40 (4) | – | −0.49 (1) | 100.0% | 75.0% | 6 |
| npc:chronicler+nightwatch+registrar | 10 | 0.22 | 1.00 | +0.56 (2) | – | −0.06 (1) | 100.0% | 50.0% | 2 |
| npc:clerk+dowser+magistratex2 | 13 | 0.21 | 0.81 | – | +0.09 (1) | −0.10 (2) | 0.0% | 33.3% | 5 |
| npc:nightwatch+registrar | 10 | 0.21 | 0.61 | +0.15 (3) | – | – | 100.0% | 50.0% | 2 |
| player:contextx3+dowser+sighting+trace | 22 | 0.20 | 0.49 | +0.05 (1) | +0.05 (4) | −0.05 (1) | 20.0% | 18.0% | 12 |
| player:clerk+context+evening+sighting | 10 | 0.19 | 0.93 | +0.05 (1) | +0.05 (2) | −0.51 (3) | 33.3% | 50.0% | 3 |
| player:archivist+dowser+sightingx2 | 10 | 0.17 | 0.84 | +0.06 (1) | +0.05 (2) | −0.05 (1) | 33.3% | 33.3% | 3 |
| npc:archivist+confessorx2+dowserx2+executor+refusal+rumormonger+seerx2+trace | 45 | 0.17 | 0.55 | +0.16 (4) | – | – | 100.0% | 75.0% | 10 |
| npc:dowserx2+rumormonger | 35 | 0.16 | 1.18 | +0.16 (3) | +0.06 (1) | −0.13 (3) | 75.0% | 31.2% | 7 |
| npc:dowserx2+nightwatchx2+seerx2+sighting | 32 | 0.16 | 0.58 | +0.17 (5) | +0.11 (3) | −0.25 (1) | 62.5% | 34.8% | 7 |
| player:archivist+context+refusalx2+registrar | 15 | 0.16 | 0.45 | – | – | – | – | – | 5 |
| npc:archivist+dowser+registrar+rumormonger | 26 | 0.15 | 0.37 | +0.20 (4) | – | −0.08 (1) | 100.0% | 62.5% | 8 |
| npc:dowserx2+magistrate+registrar | 51 | 0.15 | 0.97 | +0.27 (1) | +0.27 (9) | −0.06 (4) | 10.0% | 20.7% | 4 |
| npc:lamplighter+rumormonger+surveyor | 44 | 0.15 | 0.63 | +0.11 (10) | +0.08 (8) | −0.10 (1) | 55.6% | 47.3% | 7 |
| player:archivist+context+refusal+sighting | 11 | 0.15 | 0.27 | – | – | – | – | – | 0 |
| player:contextx3+refusal+sighting+trace | 15 | 0.14 | 0.17 | – | – | – | – | – | 0 |
| npc:chronicler+dowser+rumormonger | 19 | 0.14 | 0.27 | +0.11 (2) | +0.19 (3) | – | 40.0% | 25.0% | 4 |
| player:alibi+contextx5+sighting+trace | 15 | 0.13 | 0.17 | – | – | – | – | – | 0 |
| npc:archivist+registrar+surveyor | 11 | 0.13 | 0.25 | – | – | – | – | – | 5 |
| npc:clerk+registrar | 13 | 0.13 | 0.39 | – | – | −0.19 (3) | – | – | 4 |
| npc:nightwatch+seerx2 | 13 | 0.12 | 0.31 | – | +0.07 (2) | – | 0.0% | 33.3% | 6 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 328.4 | 584.7 | 1239.6 |

Slowest seeds: 100039 (10 NPCs bot, 1240 s), 100008 (10 NPCs bot, 806 s), 100030 (10 NPCs bot, 759 s), 100022 (10 NPCs bot, 638 s), 100000 (10 NPCs bot, 622 s), 100010 (10 NPCs bot, 585 s), 100011 (10 NPCs bot, 501 s), 100015 (10 NPCs bot, 451 s), 100041 (10 NPCs bot, 451 s), 100044 (10 NPCs bot, 450 s), 100043 (10 NPCs bot, 448 s), 100013 (10 NPCs bot, 436 s), 100042 (10 NPCs bot, 433 s), 100027 (10 NPCs bot, 418 s), 100014 (10 NPCs bot, 407 s), 100035 (10 NPCs bot, 404 s), 100032 (10 NPCs bot, 389 s), 100016 (10 NPCs bot, 389 s), 100047 (10 NPCs bot, 388 s), 100019 (10 NPCs bot, 382 s)

