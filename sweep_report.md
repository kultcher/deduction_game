# Balance sweep report

Records: 49 games, 1 failed, 0 stuck (left out of the rates). Commit(s): `139547b86a`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 49 | 63.3% (49.3%–75.3%) | 4.24 | 0.76 | 1.71 | 2.59 | 2.0% | 0.12 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 9.12 | 8.7% | 24.6% | 3.78 | 10.8% | 11.0% | 11.0% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=49)

- The Demon's host was executed.: 31 (63.3%)
- Only two townsfolk remain and the Demon still walks among them.: 11 (22.4%)
- No good soul remains.: 7 (14.3%)
- Demon evidence on the board: 100.0% of games; good win rate 63.3% of 49
- Demon evidence reachable: 79.6% of games; good win rate 69.2% of 39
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
| rumormonger | 32 | 3.5 | 9.4% | 18.8% | 100.0% |
| surveyor | 30 | 3.5 | 10.0% | 20.0% | 93.3% |
| registrar | 27 | 2.6 | 25.9% | 11.1% | 88.9% |
| archivist | 24 | 3.0 | 12.5% | 8.3% | 91.7% |
| clerk | 23 | 3.5 | 4.3% | 13.0% | 100.0% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| dowser | 14 | 7 | 0.0% | 57.1% |
| archivist | 13 | 4 | 0.0% | 46.2% |
| confessor | 11 | 5 | 0.0% | 54.5% |
| seer | 10 | 2 | 0.0% | 70.0% |
| registrar | 10 | 4 | 0.0% | 80.0% |
| lamplighter | 10 | 7 | 0.0% | 40.0% |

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
| No kill night survived since the claim | 2 | 0.0% | – |
| One kill night survived | 17 | 29.4% | 36% |
| Two or more | 5 | 20.0% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 60 | 38 | 63.3% | 65% |
| Mid claim (worth 3) | 90 | 40 | 44.4% | 41% |
| Low claim (worth 2) | 41 | 12 | 29.3% | – |
| Claim worth nothing now (spent, Martyr, ...) | 312 | 42 | 13.5% | – |
| The Warden | 8 | 5 | 62.5% | 22% |
| Never claimed | 300 | 25 | 8.3% | 8% |

- Strong good claimants hanged: 3 of 55 (5.5%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.76 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 10, Minion 21, both 0, neither 6 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 38 (0.18 a day across the town; reference about 0.4). Good askers naming evil: 23 of 27 (85.2%) (reference 81%).
- Lookouts kept by the player (bot cells only): 129; saw someone 78; saw the Demon 36.
- Vouches for a claim: 0.45 a game; window alibis for the nominee: 0.04 a game; other exonerations: 0.51 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 4.
- Readings about others doubted: 0.80 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 29.10 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.12 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 15 of 34 (44.1%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=49 games, 1801 good votes)

- Yes: 720 (40.0%). Close: 208 (11.5%). Pivotal: 313 (17.4%); close and pivotal: 27 (1.5%).
- After a case about the nominee that day: 693 votes, 414 (59.7%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 665 | 137 |
| shared_execution_priority | 127 | 20 |
| town_pressure | 103 | 24 |
| player_votes_yes | 56 | 9 |
| prefers_block | 47 | 14 |
| revenant_curse | 40 | 3 |
| self_nomination | 40 | 1 |
| player_votes_no | 22 | 4 |
| gravedigger_wants_hanging | 14 | 5 |
| trusts_nominee | 4 | 0 |
| ill_omened_cost | 2 | 0 |
| distrusts_nominator | 1 | 1 |
| resentment | 1 | 0 |

## Marked watch

- Games with Marked dealt: 10; with an evil Marked claim: 2.
- (a) The real holder was never hanged: 1 of 2 games with an evil Marked claim; 7 of 10 Marked games in all.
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
| dowser | 412 | 0.39 | 3.19 | +0.37 (50) | +0.44 (86) | −0.39 (62) | 36.8% | 30.7% | 28 |
| monitor | 167 | 0.35 | 2.13 | +0.17 (3) | +0.57 (17) | −0.15 (23) | 15.0% | 30.6% | 51 |
| gravedigger | 706 | 0.30 | 3.20 | +0.12 (75) | +0.13 (120) | −0.23 (44) | 38.5% | 37.6% | 300 |
| archivist | 4691 | 0.27 | 2.69 | +0.57 (180) | +0.57 (481) | −0.17 (952) | 27.2% | 33.7% | 1170 |
| rumormonger | 5176 | 0.27 | 5.28 | +0.17 (1059) | +0.15 (1571) | −0.46 (251) | 40.3% | 38.1% | 1263 |
| chronicler | 646 | 0.26 | 3.69 | +0.30 (58) | +0.23 (72) | −0.18 (41) | 44.6% | 40.4% | 300 |
| secret_claim | 2812 | 0.26 | 5.66 | – | – | −0.14 (533) | – | – | 834 |
| martyr | 272 | 0.23 | 2.13 | – | – | −0.16 (53) | – | – | 108 |
| magistrate | 328 | 0.22 | 2.28 | +0.58 (12) | +0.20 (34) | −0.20 (29) | 26.1% | 29.8% | 132 |
| confessor | 1042 | 0.21 | 1.96 | +0.13 (157) | +0.13 (383) | −0.56 (62) | 29.1% | 31.0% | 231 |
| surveyor | 3969 | 0.20 | 3.32 | +0.22 (490) | +0.19 (788) | −0.17 (549) | 38.3% | 37.1% | 918 |
| nightwatch | 43 | 0.19 | 0.43 | +0.28 (15) | +0.34 (1) | −0.13 (6) | 93.8% | 36.5% | 0 |
| veteran | 22 | 0.18 | 0.44 | +0.19 (8) | – | – | 100.0% | 70.8% | 9 |
| augur | 29 | 0.18 | 1.16 | +0.15 (6) | +0.09 (4) | – | 60.0% | 42.7% | 15 |
| claim | 563 | 0.14 | 4.61 | – | – | −0.20 (14) | – | – | 24 |
| trace | 3 | 0.13 | 0.21 | +0.07 (1) | +0.16 (2) | – | 33.3% | 37.5% | 0 |
| sighting | 38 | 0.13 | 0.94 | +0.30 (4) | +0.07 (2) | −0.11 (5) | 66.7% | 40.1% | 2 |
| gift_hint | 658 | 0.13 | 0.41 | +0.06 (150) | +0.06 (258) | – | 36.8% | 35.5% | 86 |
| clerk | 2660 | 0.12 | 1.34 | +0.07 (353) | +0.07 (763) | −0.19 (209) | 31.6% | 31.9% | 504 |
| psychologist | 121 | 0.10 | 0.56 | +0.34 (6) | +0.28 (5) | – | 54.5% | 19.4% | 15 |
| seer | 250 | 0.10 | 0.47 | +0.09 (14) | +0.11 (72) | −0.08 (45) | 16.3% | 32.5% | 29 |
| registrar | 75 | 0.06 | 0.07 | – | – | – | – | – | 0 |
| executor | 49 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 412 | 0.39 | 3.19 | +0.37 (50) | +0.44 (86) | −0.39 (62) | 36.8% | 30.7% | 28 |
| monitor | 163 | 0.36 | 2.13 | +0.17 (3) | +0.57 (17) | −0.15 (23) | 15.0% | 30.6% | 47 |
| gravedigger | 434 | 0.32 | 3.20 | +0.14 (35) | +0.15 (62) | −0.24 (26) | 36.1% | 35.4% | 200 |
| chronicler | 342 | 0.28 | 3.69 | +0.30 (22) | +0.30 (31) | −0.19 (22) | 41.5% | 38.1% | 176 |
| archivist | 1860 | 0.27 | 2.49 | +0.55 (49) | +0.56 (169) | −0.17 (327) | 22.5% | 31.6% | 625 |
| rumormonger | 1960 | 0.27 | 4.66 | +0.18 (308) | +0.14 (469) | −0.39 (81) | 39.6% | 36.7% | 704 |
| martyr | 146 | 0.25 | 2.13 | – | – | −0.19 (24) | – | – | 68 |
| secret_claim | 1234 | 0.23 | 5.66 | – | – | −0.13 (186) | – | – | 488 |
| magistrate | 328 | 0.22 | 2.28 | +0.58 (12) | +0.20 (34) | −0.20 (29) | 26.1% | 29.8% | 132 |
| confessor | 848 | 0.21 | 1.96 | +0.14 (131) | +0.13 (300) | −0.52 (45) | 30.4% | 30.6% | 191 |
| surveyor | 1504 | 0.20 | 2.46 | +0.22 (158) | +0.18 (280) | −0.16 (174) | 36.1% | 36.5% | 484 |
| veteran | 19 | 0.19 | 0.44 | +0.23 (6) | – | – | 100.0% | 72.2% | 9 |
| augur | 22 | 0.19 | 1.16 | +0.18 (4) | +0.08 (2) | – | 66.7% | 44.4% | 13 |
| nightwatch | 43 | 0.19 | 0.43 | +0.28 (15) | +0.34 (1) | −0.13 (6) | 93.8% | 36.5% | 0 |
| claim | 253 | 0.15 | 3.80 | – | – | −0.20 (9) | – | – | 19 |
| trace | 3 | 0.13 | 0.21 | +0.07 (1) | +0.16 (2) | – | 33.3% | 37.5% | 0 |
| gift_hint | 204 | 0.13 | 0.41 | +0.06 (43) | +0.05 (64) | – | 40.2% | 40.2% | 38 |
| sighting | 38 | 0.13 | 0.94 | +0.30 (4) | +0.07 (2) | −0.11 (5) | 66.7% | 40.1% | 2 |
| psychologist | 84 | 0.12 | 0.56 | +0.34 (6) | +0.28 (5) | – | 54.5% | 19.4% | 15 |
| clerk | 879 | 0.12 | 1.11 | +0.07 (91) | +0.08 (212) | −0.21 (54) | 30.0% | 29.7% | 269 |
| seer | 201 | 0.10 | 0.46 | +0.09 (14) | +0.10 (50) | −0.09 (37) | 21.9% | 32.3% | 25 |
| registrar | 37 | 0.06 | 0.07 | – | – | – | – | – | 0 |
| executor | 28 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 42.2% / 39.2% (663) | – | 24.6% / 22.0% (114) | – | 28.1% of 228 | 21.8% of 78 | 105 (−0.68) / 37 (+0.35) | 11 (−0.45) / 20 (+1.04) |
| archivist | 40.2% / 38.0% (122) | 0.0% / 33.2% (6) | 0.0% / 22.9% (90) | – | 36.0% of 539 | 33.7% of 350 | 48 (−0.19) / 9 (+0.31) | 18 (−0.07) / 12 (+0.23) |
| surveyor | 42.2% / 38.6% (320) | – | 19.5% / 30.8% (118) | – | 33.1% of 393 | 44.9% of 98 | 72 (−0.06) / 4 (+0.07) | 15 (−0.06) / 0 |
| secret_claim | – | – | – | – | 57.4% of 68 | 27.3% of 539 | 0 / 14 (+0.53) | 0 / 125 (+1.08) |
| clerk | 48.6% / 36.5% (146) | 5.7% / 30.8% (53) | 16.3% / 19.5% (104) | – | 5.7% of 70 | 37.0% of 46 | 74 (−0.06) / 9 (+0.19) | 35 (−0.06) / 8 (+0.33) |
| confessor | 44.4% / 37.9% (162) | – | 21.9% / 26.3% (269) | – | 18.5% of 81 | 45.5% of 66 | 22 (−0.18) / 5 (+0.35) | 42 (−0.12) / 10 (+0.92) |
| gravedigger | 48.3% / 47.1% (58) | – | 17.9% / 17.9% (39) | – | 33.3% of 39 | 25.5% of 51 | 18 (−0.24) / 5 (+2.98) | 21 (−0.12) / 3 (+0.90) |
| dowser | 50.7% / 34.3% (69) | – | 22.4% / 27.1% (67) | – | 22.1% of 95 | 29.9% of 137 | 6 (−0.52) / 0 | 9 (−0.07) / 1 (+1.90) |
| chronicler | 47.6% / 43.3% (42) | – | 18.2% / 18.2% (11) | – | 31.7% of 41 | 23.1% of 39 | 20 (−0.42) / 3 (+0.71) | 6 (−0.14) / 4 (+0.61) |
| magistrate | 47.6% / 22.9% (21) | 28.6% / 46.4% (7) | 0.0% / 31.2% (18) | – | 14.9% of 87 | 40.0% of 30 | 18 (−0.20) / 0 | 3 (−0.07) / 5 (+0.20) |
| claim | – | – | – | – | 20.0% of 5 | 47.1% of 17 | 2 (−0.07) / 151 (+0.11) | 6 (−0.08) / 53 (+0.27) |
| gift_hint | 49.0% / 48.1% (49) | – | 32.8% / 33.5% (58) | – | – | – | 28 (−0.32) / 0 | 31 (−0.31) / 0 |
| seer | 26.9% / 35.1% (52) | – | 0.0% / 20.2% (12) | – | 42.0% of 88 | – | 11 (−0.17) / 7 (+0.14) | 0 / 6 (+0.11) |
| monitor | 15.0% / 30.6% (20) | – | – | – | 31.1% of 74 | 0.0% of 5 | 11 (−1.35) / 0 | 0 / 6 (+0.15) |
| martyr | – | – | – | – | 33.3% of 18 | – | 3 (−0.06) / 6 (+1.18) | – |
| psychologist | 54.5% / 19.4% (11) | – | – | – | 0.0% of 17 | – | 30 (−0.09) / 0 | 11 (−0.06) / 0 |
| nightwatch | 93.8% / 36.5% (16) | – | – | – | 24.0% of 25 | – | 2 (−0.06) / 0 | – |
| sighting | 66.7% / 40.1% (6) | – | – | – | 27.8% of 18 | – | 0 / 12 (+0.09) | – |
| registrar | – | – | – | – | – | – | 29 (−0.06) / 0 | 2 (−0.06) / 0 |
| executor | – | – | – | – | – | – | 22 (−0.06) / 0 | 6 (−0.06) / 0 |
| augur | 50.0% / 33.3% (2) | – | 75.0% / 50.0% (4) | – | – | – | 1 (−0.14) / 0 | 2 (−0.63) / 0 |
| veteran | 100.0% / 72.2% (6) | – | – | – | 0.0% of 2 | – | 2 (−0.21) / 0 | – |
| trace | – | – | – | 33.3% / 37.5% (3) | – | – | – | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibix3+lamplighterx2+nightwatchx4+sightingx7 | 18 | 1.52 | 4.26 | – | +0.35 (1) | – | 0.0% | 0.0% | 2 |
| item:alibix6+nightwatchx3+refusal+sightingx5+trace | 18 | 1.46 | 4.98 | – | – | −0.64 (2) | – | – | 3 |
| core:augur+chronicler+dowserx4+gravedigger+location+rumormonger+secret_claimx2 | 18 | 1.44 | 4.87 | – | +0.08 (1) | – | 0.0% | 0.0% | 6 |
| item:alibix4+lamplighterx3+sightingx11+trace | 17 | 1.39 | 5.45 | – | – | – | – | – | 2 |
| item:alibix2+lamplighter+nightwatchx2+refusal+sightingx3 | 18 | 1.36 | 2.92 | – | – | −0.66 (2) | – | – | 0 |
| item:alibix3+lamplighterx3+sightingx12+trace | 16 | 1.36 | 4.59 | – | – | – | – | – | 3 |
| item:alibix4+lamplighter+nightwatchx2+refusalx2+sightingx6 | 18 | 1.32 | 2.95 | – | – | −0.68 (1) | – | – | 2 |
| item:alibix2+lamplighterx2+nightwatchx3+sightingx9 | 17 | 1.31 | 4.34 | – | +0.37 (1) | – | 0.0% | 0.0% | 0 |
| item:alibix3+lamplighter+nightwatchx2+refusal+sightingx3 | 18 | 1.30 | 3.69 | – | – | −0.60 (2) | – | – | 0 |
| item:alibix2+lamplighterx3+nightwatchx3+sightingx4 | 18 | 1.29 | 4.56 | – | – | – | – | – | 2 |
| item:alibix3+coverage+lamplighterx3+nightwatchx3+sightingx6+trace | 18 | 1.29 | 4.59 | +0.16 (1) | – | −0.48 (1) | 100.0% | 50.0% | 4 |
| item:alibix2+lamplighterx2+nightwatchx3+sightingx7 | 18 | 1.27 | 4.29 | – | +0.35 (2) | – | 0.0% | 0.0% | 0 |
| item:alibix4+lamplighterx3+nightwatchx2+refusal+sightingx6+tracex2 | 17 | 1.26 | 3.30 | – | – | – | – | – | 4 |
| item:alibix2+nightwatchx2+sightingx5+trace | 18 | 1.23 | 2.74 | +0.61 (2) | – | – | 100.0% | 37.5% | 4 |
| item:alibix3+lamplighterx2+nightwatchx2+refusal+sightingx5+trace | 27 | 1.20 | 3.97 | – | – | −0.46 (3) | – | – | 6 |
| item:alibix3+lamplighterx2+nightwatchx4+sightingx9 | 17 | 1.19 | 4.25 | – | +0.29 (1) | – | 0.0% | 0.0% | 2 |
| core:chronicler+dowserx3+gravedigger+rumormonger+secret_claimx2 | 29 | 1.18 | 4.87 | +0.98 (3) | +0.23 (2) | – | 60.0% | 40.0% | 7 |
| item:alibix3+lamplighterx3+nightwatchx2+refusal+sightingx5+trace | 27 | 1.16 | 3.33 | – | – | −0.60 (3) | – | – | 6 |
| item:alibix7+sightingx10+trace | 17 | 1.16 | 2.77 | – | – | – | – | – | 2 |
| item:alibix3+nightwatchx2+sightingx4+trace | 18 | 1.16 | 3.99 | – | – | −0.50 (2) | – | – | 2 |
| item:alibix4+nightwatchx2+sightingx3+trace | 18 | 1.15 | 3.76 | – | – | −0.53 (2) | – | – | 6 |
| item:monitorx5 | 18 | 1.06 | 5.17 | – | – | −0.31 (2) | – | – | 14 |
| item:alibix2+lamplighter+nightwatch+sightingx3 | 18 | 1.02 | 3.57 | – | – | −0.54 (2) | – | – | 0 |
| item:alibix3+nightwatchx2+refusal+sightingx2+trace | 18 | 0.99 | 2.56 | – | – | −0.50 (2) | – | – | 2 |
| item:alibix4+nightwatchx3+refusal+sightingx6+trace | 18 | 0.99 | 4.88 | – | – | −0.34 (1) | – | – | 3 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:archivist+dowserx3+rumormongerx2 | 15 | 0.37 | 1.83 | – | – | – | – | – | 4 |
| npc:dowserx4+registrar+rumormonger+seer | 32 | 0.30 | 1.87 | +0.24 (1) | +0.13 (1) | −0.06 (2) | 50.0% | 33.3% | 10 |
| npc:dowserx2+rumormonger+surveyor | 31 | 0.27 | 1.61 | +0.23 (4) | +0.18 (6) | −0.13 (4) | 40.0% | 40.0% | 2 |
| npc:archivist+chronicler+clerk+dowser | 17 | 0.25 | 1.19 | – | +0.29 (2) | – | 0.0% | 0.0% | 5 |
| npc:dowserx3+rumormonger+seer | 26 | 0.24 | 1.19 | +0.23 (3) | +0.19 (4) | −0.15 (3) | 42.9% | 50.0% | 6 |
| npc:archivist+chronicler+clerk | 22 | 0.23 | 0.96 | – | +0.12 (4) | −0.11 (2) | 0.0% | 20.0% | 2 |
| npc:archivist+gravedigger | 10 | 0.22 | 0.51 | – | – | – | – | – | 4 |
| npc:alibi+chronicler+gravedigger+lamplighterx3+magistratex2+nightwatch+rumormonger+seerx3+sighting | 41 | 0.22 | 0.48 | – | – | – | – | – | 9 |
| npc:archivist+chronicler+dowser+registrarx2 | 17 | 0.22 | 0.51 | +0.22 (2) | – | – | 100.0% | 33.3% | 5 |
| npc:chronicler+dowserx3 | 21 | 0.19 | 0.58 | – | +0.21 (2) | −0.12 (2) | 0.0% | 25.0% | 5 |
| player:clerk+context+evening+sighting | 10 | 0.19 | 0.93 | +0.05 (1) | +0.05 (2) | – | 33.3% | 33.3% | 6 |
| npc:archivist+chronicler+dowserx2+refusal | 26 | 0.19 | 0.76 | – | +0.09 (1) | −0.12 (4) | 0.0% | 25.0% | 6 |
| npc:dowserx2+magistrate | 15 | 0.18 | 0.50 | – | +0.09 (1) | −0.12 (2) | 0.0% | 25.0% | 5 |
| player:contextx3+dowser+sighting+trace | 20 | 0.18 | 0.43 | +0.05 (2) | +0.05 (4) | −0.05 (1) | 33.3% | 28.3% | 12 |
| npc:archivist+chronicler+trace | 15 | 0.15 | 0.51 | +0.21 (4) | – | −0.23 (2) | 100.0% | 67.5% | 5 |
| npc:dowserx2+rumormonger | 34 | 0.15 | 1.09 | +0.14 (4) | +0.06 (1) | −0.13 (3) | 80.0% | 30.0% | 6 |
| npc:archivist+confessor+dowserx2 | 17 | 0.15 | 0.48 | +0.08 (1) | +0.38 (2) | – | 33.3% | 33.3% | 5 |
| player:alibi+contextx2+sighting+trace | 21 | 0.15 | 0.19 | – | – | – | – | – | 0 |
| npc:augurx4 | 10 | 0.15 | 0.22 | – | – | – | – | – | 4 |
| npc:archivist+dowserx3+magistratex2 | 25 | 0.15 | 0.84 | – | +0.25 (6) | – | 0.0% | 0.0% | 5 |
| npc:archivist+dowser | 54 | 0.14 | 1.29 | +0.12 (4) | +0.09 (13) | −0.08 (5) | 23.5% | 27.5% | 17 |
| player:contextx2+refusal+sighting+trace | 11 | 0.14 | 0.17 | – | – | – | – | – | 0 |
| player:contextx5+refusal+sighting+trace | 14 | 0.14 | 0.19 | – | – | – | – | – | 0 |
| player:archivist+clerk+contextx3+trace | 21 | 0.14 | 0.34 | +0.13 (5) | +0.11 (2) | – | 71.4% | 39.5% | 1 |
| player:alibi+contextx5+sighting+trace | 15 | 0.13 | 0.17 | – | – | – | – | – | 0 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 1 — seeds 100039 (timeout)
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 378.3 | 757.4 | 1727.4 |

Slowest seeds: 100015 (10 NPCs bot, 1727 s), 100028 (10 NPCs bot, 1144 s), 100030 (10 NPCs bot, 981 s), 100004 (10 NPCs bot, 767 s), 100024 (10 NPCs bot, 757 s), 100036 (10 NPCs bot, 757 s), 100047 (10 NPCs bot, 755 s), 100010 (10 NPCs bot, 742 s), 100001 (10 NPCs bot, 704 s), 100040 (10 NPCs bot, 623 s), 100035 (10 NPCs bot, 616 s), 100013 (10 NPCs bot, 603 s), 100016 (10 NPCs bot, 590 s), 100019 (10 NPCs bot, 557 s), 100032 (10 NPCs bot, 526 s), 100042 (10 NPCs bot, 525 s), 100041 (10 NPCs bot, 517 s), 100000 (10 NPCs bot, 514 s), 100031 (10 NPCs bot, 497 s), 100018 (10 NPCs bot, 490 s)

