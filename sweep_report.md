# Balance sweep report

Records: 50 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `2463d50ed0`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 50 | 72.0% (58.3%–82.5%) | 4.20 | 0.68 | 2.00 | 2.35 | 2.0% | 0.08 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 8.20 | 11.2% | 22.7% | 3.66 | 12.6% | 11.8% | 10.0% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=50)

- The Demon's host was executed.: 36 (72.0%)
- Only two townsfolk remain and the Demon still walks among them.: 10 (20.0%)
- No good soul remains.: 4 (8.0%)
- Demon evidence on the board: 100.0% of games; good win rate 72.0% of 50
- Demon evidence reachable: 82.0% of games; good win rate 70.7% of 41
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
| rumormonger | 32 | 3.3 | 6.2% | 18.8% | 96.9% |
| surveyor | 30 | 3.6 | 6.7% | 10.0% | 96.7% |
| registrar | 27 | 2.8 | 22.2% | 11.1% | 92.6% |
| archivist | 25 | 2.5 | 16.0% | 12.0% | 92.0% |
| clerk | 24 | 2.6 | 8.3% | 16.7% | 95.8% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| dowser | 14 | 7 | 0.0% | 71.4% |
| archivist | 13 | 4 | 0.0% | 53.8% |
| confessor | 12 | 5 | 0.0% | 66.7% |
| registrar | 11 | 5 | 0.0% | 81.8% |
| seer | 10 | 2 | 0.0% | 50.0% |
| lamplighter | 10 | 7 | 0.0% | 60.0% |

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
| No kill night survived since the claim | 3 | 0.0% | – |
| One kill night survived | 21 | 38.1% | 36% |
| Two or more | 7 | 57.1% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 67 | 39 | 58.2% | 65% |
| Mid claim (worth 3) | 97 | 38 | 39.2% | 41% |
| Low claim (worth 2) | 54 | 15 | 27.8% | – |
| Claim worth nothing now (spent, Martyr, ...) | 294 | 36 | 12.2% | – |
| The Warden | 11 | 6 | 54.5% | 22% |
| Never claimed | 289 | 23 | 8.0% | 8% |

- Strong good claimants hanged: 2 of 62 (3.2%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.68 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 8, Minion 17, both 0, neither 9 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 32 (0.15 a day across the town; reference about 0.4). Good askers naming evil: 15 of 20 (75.0%) (reference 81%).
- Lookouts kept by the player (bot cells only): 124; saw someone 78; saw the Demon 39.
- Vouches for a claim: 0.56 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.32 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 7.
- Readings about others doubted: 0.82 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 29.08 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.08 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 15 of 35 (42.9%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=50 games, 1705 good votes)

- Yes: 789 (46.3%). Close: 171 (10.0%). Pivotal: 322 (18.9%); close and pivotal: 27 (1.6%).
- After a case about the nominee that day: 733 votes, 486 (66.3%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 692 | 152 |
| shared_execution_priority | 90 | 16 |
| town_pressure | 79 | 10 |
| prefers_block | 66 | 29 |
| player_votes_yes | 49 | 6 |
| revenant_curse | 43 | 3 |
| self_nomination | 19 | 0 |
| player_votes_no | 18 | 4 |
| trusts_nominee | 10 | 4 |
| gravedigger_wants_hanging | 5 | 0 |
| ill_omened_cost | 3 | 0 |
| resentment | 1 | 0 |

## Marked watch

- Games with Marked dealt: 10; with an evil Marked claim: 3.
- (a) The real holder was never hanged: 3 of 3 games with an evil Marked claim; 10 of 10 Marked games in all.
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
| dowser | 820 | 0.42 | 3.17 | +0.46 (110) | +0.38 (150) | −0.33 (85) | 42.3% | 32.0% | 162 |
| monitor | 189 | 0.32 | 2.12 | +0.12 (15) | +0.44 (23) | −0.15 (23) | 39.5% | 43.2% | 52 |
| gravedigger | 564 | 0.29 | 3.19 | +0.12 (51) | +0.13 (102) | −0.18 (29) | 33.3% | 32.2% | 226 |
| secret_claim | 2451 | 0.28 | 5.60 | – | – | −0.16 (444) | – | – | 675 |
| martyr | 378 | 0.27 | 2.13 | – | – | −0.18 (66) | – | – | 146 |
| archivist | 4710 | 0.27 | 2.66 | +0.55 (232) | +0.58 (472) | −0.17 (870) | 33.0% | 33.6% | 1193 |
| rumormonger | 5318 | 0.23 | 4.61 | +0.14 (1000) | +0.13 (1617) | −0.38 (229) | 38.2% | 35.5% | 1407 |
| chronicler | 679 | 0.23 | 2.30 | +0.30 (44) | +0.24 (84) | −0.15 (35) | 34.4% | 33.0% | 319 |
| confessor | 1145 | 0.22 | 2.15 | +0.15 (152) | +0.14 (439) | −0.60 (60) | 25.7% | 27.7% | 277 |
| magistrate | 427 | 0.21 | 2.28 | +0.46 (18) | +0.19 (43) | −0.13 (35) | 29.5% | 26.5% | 186 |
| veteran | 31 | 0.21 | 0.61 | +0.39 (4) | – | −0.10 (2) | 100.0% | 79.2% | 21 |
| surveyor | 4069 | 0.20 | 3.11 | +0.23 (443) | +0.20 (781) | −0.16 (535) | 36.2% | 34.4% | 1038 |
| nightwatch | 29 | 0.19 | 0.43 | +0.28 (10) | +0.34 (1) | −0.14 (1) | 90.9% | 36.0% | 0 |
| claim | 607 | 0.16 | 4.78 | – | – | −0.27 (10) | – | – | 22 |
| augur | 20 | 0.15 | 0.51 | +0.11 (3) | +0.21 (4) | −0.12 (2) | 42.9% | 39.5% | 7 |
| trace | 3 | 0.13 | 0.21 | +0.07 (1) | +0.16 (2) | – | 33.3% | 37.5% | 0 |
| sighting | 42 | 0.13 | 0.94 | +0.30 (4) | +0.09 (1) | −0.11 (5) | 80.0% | 36.1% | 2 |
| gift_hint | 461 | 0.13 | 0.41 | +0.06 (104) | +0.06 (185) | – | 36.0% | 35.1% | 60 |
| psychologist | 157 | 0.12 | 0.64 | +0.41 (6) | +0.29 (7) | −0.08 (2) | 46.2% | 22.8% | 34 |
| clerk | 2684 | 0.12 | 1.65 | +0.07 (340) | +0.07 (768) | −0.19 (185) | 30.7% | 30.3% | 505 |
| seer | 349 | 0.10 | 0.51 | +0.08 (28) | +0.10 (92) | −0.09 (62) | 23.3% | 35.4% | 39 |
| registrar | 59 | 0.07 | 0.07 | – | – | – | – | – | 0 |
| executor | 42 | 0.06 | 0.07 | – | – | – | – | – | 0 |
| sexton | 1 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 492 | 0.40 | 2.75 | +0.37 (59) | +0.37 (106) | −0.40 (55) | 35.8% | 30.7% | 93 |
| monitor | 185 | 0.32 | 2.12 | +0.12 (15) | +0.44 (23) | −0.15 (23) | 39.5% | 43.2% | 48 |
| gravedigger | 420 | 0.31 | 3.19 | +0.14 (35) | +0.15 (76) | −0.21 (20) | 31.5% | 30.9% | 177 |
| martyr | 266 | 0.27 | 2.13 | – | – | −0.19 (44) | – | – | 106 |
| archivist | 1935 | 0.26 | 2.66 | +0.50 (72) | +0.56 (177) | −0.17 (296) | 28.9% | 32.0% | 642 |
| secret_claim | 1053 | 0.25 | 5.24 | – | – | −0.15 (151) | – | – | 394 |
| rumormonger | 1961 | 0.23 | 3.59 | +0.14 (270) | +0.13 (489) | −0.30 (65) | 35.6% | 33.3% | 753 |
| chronicler | 391 | 0.23 | 2.30 | +0.28 (18) | +0.27 (38) | −0.16 (19) | 32.1% | 32.1% | 209 |
| magistrate | 325 | 0.23 | 2.28 | +0.42 (9) | +0.20 (40) | −0.13 (25) | 18.4% | 23.4% | 143 |
| confessor | 858 | 0.22 | 2.15 | +0.15 (107) | +0.14 (329) | −0.59 (47) | 24.5% | 26.3% | 212 |
| veteran | 31 | 0.21 | 0.61 | +0.39 (4) | – | −0.10 (2) | 100.0% | 79.2% | 21 |
| surveyor | 1575 | 0.21 | 3.11 | +0.22 (144) | +0.19 (266) | −0.14 (156) | 35.1% | 32.6% | 579 |
| nightwatch | 29 | 0.19 | 0.43 | +0.28 (10) | +0.34 (1) | −0.14 (1) | 90.9% | 36.0% | 0 |
| augur | 13 | 0.16 | 0.51 | +0.11 (1) | +0.31 (2) | −0.12 (2) | 33.3% | 38.9% | 5 |
| claim | 265 | 0.15 | 3.46 | – | – | −0.23 (4) | – | – | 21 |
| psychologist | 118 | 0.13 | 0.64 | +0.41 (6) | +0.29 (7) | −0.08 (2) | 46.2% | 22.8% | 34 |
| gift_hint | 147 | 0.13 | 0.41 | +0.06 (32) | +0.05 (44) | – | 42.1% | 43.1% | 29 |
| trace | 3 | 0.13 | 0.21 | +0.07 (1) | +0.16 (2) | – | 33.3% | 37.5% | 0 |
| clerk | 804 | 0.13 | 1.65 | +0.08 (78) | +0.08 (189) | −0.21 (32) | 29.2% | 26.5% | 246 |
| sighting | 42 | 0.13 | 0.94 | +0.30 (4) | +0.09 (1) | −0.11 (5) | 80.0% | 36.1% | 2 |
| seer | 218 | 0.10 | 0.45 | +0.08 (21) | +0.10 (53) | −0.09 (36) | 28.4% | 35.4% | 27 |
| registrar | 33 | 0.07 | 0.07 | – | – | – | – | – | 0 |
| sexton | 1 | 0.06 | 0.06 | – | – | – | – | – | 0 |
| executor | 23 | 0.06 | 0.07 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 38.0% / 36.4% (626) | – | 24.1% / 19.1% (133) | – | 27.0% of 222 | 8.9% of 56 | 104 (−0.66) / 33 (+0.38) | 15 (−0.30) / 19 (+0.58) |
| archivist | 47.1% / 37.3% (153) | 0.0% / 36.9% (3) | 0.0% / 23.2% (93) | – | 30.2% of 592 | 32.3% of 337 | 49 (−0.18) / 13 (+0.25) | 16 (−0.07) / 10 (+0.20) |
| surveyor | 41.1% / 35.6% (321) | – | 13.5% / 21.8% (89) | – | 30.7% of 411 | 34.5% of 87 | 72 (−0.06) / 2 (+0.08) | 14 (−0.06) / 0 |
| secret_claim | – | – | – | – | 41.4% of 29 | 27.2% of 511 | 0 / 8 (+0.58) | 0 / 111 (+1.19) |
| confessor | 38.1% / 32.9% (160) | – | 16.7% / 22.5% (276) | – | 22.8% of 79 | 55.8% of 52 | 19 (−0.18) / 7 (+0.26) | 47 (−0.13) / 6 (+0.34) |
| clerk | 50.9% / 37.0% (116) | 8.3% / 24.3% (48) | 14.6% / 15.8% (103) | – | 0.0% of 62 | 31.9% of 47 | 75 (−0.06) / 10 (+0.20) | 42 (−0.06) / 9 (+0.37) |
| dowser | 45.8% / 34.6% (96) | – | 21.7% / 25.2% (69) | – | 20.0% of 95 | 30.0% of 120 | 6 (−0.41) / 0 | 12 (−0.07) / 1 (+1.90) |
| gravedigger | 46.8% / 45.7% (62) | – | 12.2% / 12.2% (49) | – | 29.4% of 51 | 14.7% of 34 | 20 (−0.25) / 5 (+2.99) | 22 (−0.12) / 0 |
| chronicler | 43.6% / 37.9% (39) | – | 5.9% / 18.8% (17) | – | 17.9% of 39 | 26.1% of 46 | 19 (−0.35) / 4 (+0.68) | 13 (−0.29) / 5 (+0.47) |
| magistrate | 38.9% / 25.6% (18) | 28.6% / 46.4% (7) | 0.0% / 15.1% (24) | – | 15.6% of 77 | 33.3% of 27 | 14 (−0.24) / 0 | 3 (−0.07) / 5 (+0.20) |
| martyr | – | – | – | – | 31.1% of 103 | – | 4 (−0.07) / 21 (+0.85) | – |
| claim | – | – | – | – | 0.0% of 6 | 30.8% of 13 | 3 (−0.07) / 159 (+0.13) | 7 (−0.07) / 56 (+0.23) |
| seer | 31.3% / 36.9% (67) | – | 0.0% / 20.7% (7) | – | 39.5% of 86 | 25.0% of 8 | 11 (−0.16) / 7 (+0.08) | 0 / 5 (+0.17) |
| monitor | 39.5% / 43.2% (38) | – | – | – | 31.1% of 74 | 0.0% of 5 | 14 (−1.11) / 0 | 0 / 6 (+0.15) |
| gift_hint | 54.8% / 56.6% (42) | – | 26.5% / 26.5% (34) | – | – | – | 16 (−0.33) / 0 | 26 (−0.31) / 0 |
| psychologist | 46.2% / 22.8% (13) | – | – | – | 8.7% of 23 | – | 37 (−0.10) / 0 | 11 (−0.06) / 0 |
| sighting | 80.0% / 36.1% (5) | – | – | – | 26.3% of 19 | – | 0 / 14 (+0.09) | 0 / 2 (+0.08) |
| registrar | – | – | – | – | – | – | 24 (−0.07) / 0 | 3 (−0.07) / 0 |
| veteran | 100.0% / 79.2% (4) | – | – | – | 50.0% of 4 | – | 2 (−0.28) / 0 | – |
| nightwatch | 90.9% / 36.0% (11) | – | – | – | 6.2% of 16 | – | 2 (−0.06) / 0 | – |
| executor | – | – | – | – | – | – | 18 (−0.06) / 0 | 5 (−0.05) / 0 |
| augur | 33.3% / 38.9% (3) | – | – | – | 66.7% of 3 | – | 2 (−0.12) / 0 | – |
| trace | – | – | – | 33.3% / 37.5% (3) | – | – | – | – |
| sexton | – | – | – | – | – | – | 1 (−0.06) / 0 | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| core:alibix3+chronicler+claimx2+lamplighterx3+magistratex2+nightwatch+rumormonger+sightingx6+surveyor | 17 | 2.31 | 4.58 | – | – | – | – | – | 0 |
| item:alibix3+lamplighterx3+sightingx12+trace | 16 | 1.70 | 4.59 | – | – | – | – | – | 3 |
| item:alibix3+nightwatchx2+sightingx3+trace | 26 | 1.42 | 4.51 | – | – | – | – | – | 6 |
| item:alibix3+coverage+lamplighterx4+nightwatchx3+sightingx3+tracex2 | 18 | 1.41 | 3.52 | – | – | −0.62 (2) | – | – | 4 |
| item:alibix4+lamplighterx3+sightingx11+trace | 17 | 1.38 | 5.44 | – | – | – | – | – | 2 |
| item:alibix3+lamplighter+nightwatchx2+sightingx3 | 18 | 1.36 | 2.89 | – | – | −0.66 (2) | – | – | 0 |
| item:alibix4+lamplighter+nightwatchx2+sightingx3 | 18 | 1.31 | 3.66 | – | – | −0.62 (2) | – | – | 0 |
| item:alibix5+lamplighterx4+sightingx10+trace | 16 | 1.29 | 4.65 | – | – | – | – | – | 6 |
| item:alibix2+coverage+lamplighterx3+nightwatchx3+sightingx4+trace | 18 | 1.28 | 5.31 | – | – | – | – | – | 2 |
| core:augur+chronicler+dowserx3+gravedigger+location+rumormonger+secret_claimx2 | 18 | 1.22 | 4.29 | +0.40 (1) | +0.68 (1) | – | 50.0% | 33.3% | 5 |
| item:alibix2+nightwatchx2+sightingx3+trace | 35 | 1.21 | 4.55 | – | – | −0.80 (3) | – | – | 4 |
| item:alibix6+lamplighterx3+nightwatch+sightingx8+trace | 27 | 1.13 | 2.45 | – | – | – | – | – | 6 |
| core:chronicler+dowserx3+gravedigger+rumormonger+secret_claimx2 | 31 | 1.09 | 4.85 | +0.76 (4) | +0.23 (2) | – | 66.7% | 50.0% | 9 |
| item:alibix4+lamplighter+nightwatchx3+refusal+sightingx7+trace | 18 | 1.08 | 2.88 | – | – | – | – | – | 0 |
| item:alibix2+coverage+lamplighterx3+nightwatchx3+sightingx5+trace | 26 | 1.07 | 4.67 | +0.09 (1) | – | −0.46 (1) | 100.0% | 33.3% | 5 |
| item:alibix3+lamplighterx2+nightwatch+sightingx4 | 43 | 1.06 | 2.30 | – | – | −0.65 (5) | – | – | 0 |
| item:alibix3+nightwatchx3+refusal+sightingx8 | 18 | 1.04 | 2.47 | – | – | −0.78 (2) | – | – | 2 |
| item:alibix2+nightwatchx2+sightingx2+trace | 72 | 1.02 | 4.61 | +0.09 (1) | – | −0.91 (7) | 100.0% | 25.0% | 7 |
| item:alibix6+coverage+nightwatchx2+sightingx8+tracex2 | 16 | 1.01 | 3.22 | – | – | – | – | – | 4 |
| item:alibix2+coverage+lamplighterx3+nightwatchx3+sightingx2+trace | 18 | 1.01 | 2.96 | – | – | −0.49 (2) | – | – | 4 |
| item:alibix4+nightwatchx3+sightingx6+trace | 16 | 0.99 | 2.29 | – | – | – | – | – | 4 |
| item:nightwatchx2+refusal+sightingx3+trace | 18 | 0.99 | 2.65 | +1.57 (2) | – | −0.27 (2) | 100.0% | 45.0% | 2 |
| item:alibi+coverage+lamplighterx3+nightwatchx3+sightingx5+trace | 17 | 0.99 | 3.19 | – | – | – | – | – | 2 |
| item:alibix4+sightingx9+trace | 15 | 0.98 | 1.97 | – | – | – | – | – | 1 |
| item:alibix4+lamplighterx3+sightingx9+trace | 17 | 0.96 | 4.50 | – | – | −1.28 (1) | – | – | 3 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:claimx2+clerk+confessor+lamplighterx2+registrarx2+seer+sighting+surveyor+trace | 44 | 0.28 | 1.47 | +0.10 (1) | – | −0.17 (10) | 100.0% | 100.0% | 2 |
| npc:archivist+clerk+dowser | 17 | 0.25 | 1.19 | – | +0.23 (3) | – | 0.0% | 0.0% | 5 |
| npc:archivist+chronicler+clerk | 22 | 0.23 | 0.96 | – | +0.12 (4) | −0.11 (2) | 0.0% | 20.0% | 2 |
| npc:augur+psychologistx4 | 22 | 0.22 | 0.91 | +0.91 (1) | – | – | 100.0% | 50.0% | 17 |
| npc:archivist+chronicler+location+nightwatchx2+refusal+registrarx3+seer+sighting | 20 | 0.21 | 0.69 | +0.28 (3) | +0.07 (1) | – | 75.0% | 29.2% | 0 |
| player:archivist+contextx2+dowser+refusal+trace | 13 | 0.19 | 0.61 | – | – | – | – | – | 0 |
| npc:archivist+clerk+dowserx4+executorx2+locationx2+magistrate+sighting | 15 | 0.19 | 0.63 | – | +0.10 (1) | – | 0.0% | 0.0% | 6 |
| npc:archivist+chronicler+dowserx2+refusal | 25 | 0.19 | 0.71 | – | +0.09 (1) | −0.12 (4) | 0.0% | 25.0% | 5 |
| player:contextx3+dowser+sighting+trace | 19 | 0.18 | 0.43 | +0.05 (2) | +0.05 (4) | −0.05 (1) | 33.3% | 28.3% | 11 |
| npc:archivist+dowser+registrarx2 | 23 | 0.18 | 0.57 | +0.19 (2) | – | – | 100.0% | 33.3% | 11 |
| npc:dowserx2+magistrate+seer+trace | 26 | 0.17 | 0.66 | – | +0.07 (4) | −0.08 (3) | 0.0% | 20.8% | 4 |
| player:archivist+dowser+sightingx2 | 10 | 0.17 | 0.84 | +0.05 (2) | +0.05 (2) | −0.06 (1) | 50.0% | 33.3% | 2 |
| npc:archivist+chronicler+trace | 15 | 0.15 | 0.51 | +0.21 (4) | – | −0.23 (2) | 100.0% | 67.5% | 5 |
| npc:dowserx2+rumormonger | 34 | 0.15 | 1.09 | +0.14 (4) | +0.06 (1) | −0.13 (3) | 80.0% | 30.0% | 6 |
| player:alibi+contextx2+sighting+trace | 21 | 0.15 | 0.19 | – | – | – | – | – | 0 |
| npc:confessor+dowser+trace | 32 | 0.14 | 0.58 | – | +0.08 (4) | −0.09 (6) | 0.0% | 40.0% | 3 |
| npc:archivist+dowserx3+magistratex2 | 30 | 0.14 | 0.59 | – | +0.14 (7) | – | 0.0% | 0.0% | 6 |
| npc:archivist+nightwatch | 15 | 0.14 | 0.27 | – | +0.15 (5) | – | 0.0% | 22.0% | 2 |
| player:contextx3+refusal+sighting+trace | 15 | 0.14 | 0.17 | – | – | – | – | – | 0 |
| player:alibi+contextx5+sighting+trace | 15 | 0.14 | 0.17 | – | – | – | – | – | 0 |
| npc:archivist+registrar | 43 | 0.14 | 0.73 | +0.08 (2) | – | −0.07 (10) | 100.0% | 100.0% | 6 |
| npc:archivist+claim+registrar+rumormonger+seer | 18 | 0.13 | 0.64 | – | – | −0.05 (1) | – | – | 5 |
| npc:archivist+dowser | 80 | 0.13 | 0.70 | +0.12 (3) | +0.09 (19) | −0.11 (13) | 13.6% | 28.2% | 27 |
| player:contextx4+sighting+trace | 14 | 0.13 | 0.17 | – | – | – | – | – | 14 |
| player:alibi+contextx2+trace | 15 | 0.13 | 0.16 | – | – | – | – | – | 0 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 367.2 | 588.8 | 1134.3 |

Slowest seeds: 100004 (10 NPCs bot, 1134 s), 100010 (10 NPCs bot, 724 s), 100001 (10 NPCs bot, 723 s), 100023 (10 NPCs bot, 633 s), 100028 (10 NPCs bot, 612 s), 100030 (10 NPCs bot, 589 s), 100015 (10 NPCs bot, 587 s), 100042 (10 NPCs bot, 585 s), 100043 (10 NPCs bot, 572 s), 100012 (10 NPCs bot, 519 s), 100025 (10 NPCs bot, 511 s), 100009 (10 NPCs bot, 498 s), 100027 (10 NPCs bot, 479 s), 100021 (10 NPCs bot, 469 s), 100022 (10 NPCs bot, 455 s), 100034 (10 NPCs bot, 437 s), 100005 (10 NPCs bot, 434 s), 100000 (10 NPCs bot, 406 s), 100013 (10 NPCs bot, 399 s), 100019 (10 NPCs bot, 394 s)

