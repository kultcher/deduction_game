# Balance sweep report

Records: 50 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `fb3b2e7717`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 50 | 68.0% (54.2%–79.2%) | 4.12 | 0.70 | 1.90 | 2.39 | 2.0% | 0.10 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 8.12 | 11.6% | 22.2% | 3.54 | 12.4% | 12.0% | 10.8% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=50)

- The Demon's host was executed.: 34 (68.0%)
- Only two townsfolk remain and the Demon still walks among them.: 12 (24.0%)
- No good soul remains.: 4 (8.0%)
- Demon evidence on the board: 100.0% of games; good win rate 68.0% of 50
- Demon evidence reachable: 86.0% of games; good win rate 69.8% of 43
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
| rumormonger | 32 | 3.4 | 6.2% | 21.9% | 100.0% |
| surveyor | 30 | 3.7 | 6.7% | 13.3% | 96.7% |
| registrar | 27 | 2.6 | 22.2% | 11.1% | 88.9% |
| archivist | 25 | 2.9 | 12.0% | 12.0% | 92.0% |
| clerk | 24 | 2.6 | 4.2% | 16.7% | 100.0% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| dowser | 14 | 7 | 0.0% | 71.4% |
| archivist | 13 | 4 | 0.0% | 53.8% |
| confessor | 12 | 5 | 0.0% | 58.3% |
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
| No kill night survived since the claim | 4 | 25.0% | – |
| One kill night survived | 19 | 36.8% | 36% |
| Two or more | 4 | 25.0% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 57 | 34 | 59.6% | 65% |
| Mid claim (worth 3) | 86 | 37 | 43.0% | 41% |
| Low claim (worth 2) | 46 | 14 | 30.4% | – |
| Claim worth nothing now (spent, Martyr, ...) | 288 | 36 | 12.5% | – |
| The Warden | 11 | 7 | 63.6% | 22% |
| Never claimed | 295 | 25 | 8.5% | 8% |

- Strong good claimants hanged: 2 of 58 (3.4%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.70 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 9, Minion 18, both 0, neither 8 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 28 (0.14 a day across the town; reference about 0.4). Good askers naming evil: 15 of 19 (78.9%) (reference 81%).
- Lookouts kept by the player (bot cells only): 122; saw someone 79; saw the Demon 37.
- Vouches for a claim: 0.30 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.40 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 8.
- Readings about others doubted: 0.68 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 28.42 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.08 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 15 of 35 (42.9%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=50 games, 1680 good votes)

- Yes: 760 (45.2%). Close: 174 (10.4%). Pivotal: 306 (18.2%); close and pivotal: 24 (1.4%).
- After a case about the nominee that day: 687 votes, 437 (63.6%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 672 | 133 |
| shared_execution_priority | 94 | 11 |
| town_pressure | 81 | 9 |
| prefers_block | 52 | 24 |
| player_votes_yes | 52 | 4 |
| revenant_curse | 38 | 3 |
| self_nomination | 22 | 1 |
| player_votes_no | 18 | 3 |
| trusts_nominee | 8 | 3 |
| gravedigger_wants_hanging | 6 | 0 |
| ill_omened_cost | 3 | 0 |
| resentment | 1 | 0 |

## Marked watch

- Games with Marked dealt: 10; with an evil Marked claim: 4.
- (a) The real holder was never hanged: 4 of 4 games with an evil Marked claim; 10 of 10 Marked games in all.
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
| monitor | 167 | 0.35 | 2.13 | +0.17 (3) | +0.57 (17) | −0.15 (23) | 15.0% | 30.6% | 51 |
| dowser | 718 | 0.34 | 3.06 | +0.43 (71) | +0.38 (130) | −0.33 (92) | 35.3% | 29.2% | 131 |
| gravedigger | 675 | 0.30 | 3.19 | +0.13 (65) | +0.14 (130) | −0.20 (36) | 33.3% | 32.5% | 269 |
| martyr | 288 | 0.28 | 2.30 | – | – | −0.19 (47) | – | – | 122 |
| secret_claim | 2753 | 0.27 | 5.67 | – | – | −0.15 (480) | – | – | 834 |
| archivist | 4642 | 0.27 | 2.71 | +0.55 (220) | +0.57 (474) | −0.17 (861) | 31.7% | 33.1% | 1172 |
| rumormonger | 5281 | 0.25 | 4.61 | +0.15 (996) | +0.14 (1611) | −0.48 (239) | 38.2% | 36.1% | 1401 |
| augur | 38 | 0.24 | 0.75 | +0.11 (3) | +0.28 (6) | −0.15 (3) | 33.3% | 33.5% | 19 |
| chronicler | 666 | 0.23 | 2.30 | +0.31 (46) | +0.24 (81) | −0.14 (34) | 36.2% | 33.3% | 308 |
| magistrate | 364 | 0.22 | 2.28 | +0.59 (12) | +0.20 (34) | −0.13 (26) | 26.1% | 25.4% | 151 |
| veteran | 31 | 0.21 | 0.61 | +0.39 (4) | – | −0.10 (2) | 100.0% | 79.2% | 21 |
| confessor | 1090 | 0.21 | 1.96 | +0.14 (131) | +0.13 (417) | −0.61 (66) | 23.9% | 27.5% | 266 |
| surveyor | 4085 | 0.20 | 3.27 | +0.22 (455) | +0.19 (796) | −0.15 (550) | 36.4% | 35.0% | 1021 |
| nightwatch | 29 | 0.19 | 0.43 | +0.28 (10) | +0.34 (1) | −0.14 (1) | 90.9% | 36.0% | 0 |
| claim | 579 | 0.17 | 4.78 | – | – | −0.26 (12) | – | – | 24 |
| trace | 3 | 0.13 | 0.21 | +0.07 (1) | +0.16 (2) | – | 33.3% | 37.5% | 0 |
| sighting | 39 | 0.13 | 0.94 | +0.30 (4) | +0.09 (1) | −0.11 (5) | 80.0% | 36.1% | 2 |
| gift_hint | 509 | 0.13 | 0.41 | +0.05 (118) | +0.05 (203) | – | 36.8% | 35.5% | 61 |
| clerk | 2614 | 0.12 | 1.34 | +0.07 (345) | +0.07 (737) | −0.19 (176) | 31.9% | 31.0% | 495 |
| psychologist | 132 | 0.11 | 0.64 | +0.41 (6) | +0.33 (5) | – | 54.5% | 19.4% | 17 |
| seer | 364 | 0.10 | 0.51 | +0.08 (28) | +0.10 (96) | −0.09 (64) | 22.6% | 34.9% | 45 |
| registrar | 74 | 0.06 | 0.07 | – | – | – | – | – | 0 |
| executor | 48 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 460 | 0.36 | 2.51 | +0.33 (46) | +0.39 (96) | −0.40 (57) | 32.4% | 27.8% | 80 |
| monitor | 163 | 0.36 | 2.13 | +0.17 (3) | +0.57 (17) | −0.15 (23) | 15.0% | 30.6% | 47 |
| gravedigger | 476 | 0.31 | 3.19 | +0.14 (41) | +0.15 (92) | −0.22 (20) | 30.8% | 30.3% | 201 |
| martyr | 212 | 0.28 | 2.30 | – | – | −0.19 (33) | – | – | 90 |
| archivist | 1919 | 0.26 | 2.65 | +0.49 (69) | +0.53 (187) | −0.17 (304) | 27.0% | 31.4% | 628 |
| rumormonger | 1961 | 0.25 | 3.68 | +0.15 (280) | +0.13 (485) | −0.40 (69) | 36.6% | 34.1% | 743 |
| augur | 22 | 0.24 | 0.75 | +0.11 (1) | +0.36 (3) | −0.12 (2) | 25.0% | 29.2% | 12 |
| secret_claim | 1216 | 0.24 | 5.67 | – | – | −0.14 (174) | – | – | 479 |
| chronicler | 382 | 0.24 | 2.30 | +0.28 (19) | +0.29 (37) | −0.16 (19) | 33.9% | 32.4% | 197 |
| magistrate | 331 | 0.23 | 2.28 | +0.59 (12) | +0.20 (34) | −0.13 (22) | 26.1% | 25.4% | 136 |
| confessor | 861 | 0.21 | 1.96 | +0.14 (104) | +0.13 (313) | −0.58 (49) | 24.9% | 27.0% | 217 |
| veteran | 31 | 0.21 | 0.61 | +0.39 (4) | – | −0.10 (2) | 100.0% | 79.2% | 21 |
| surveyor | 1607 | 0.19 | 2.46 | +0.21 (150) | +0.18 (288) | −0.14 (169) | 34.2% | 33.1% | 563 |
| nightwatch | 29 | 0.19 | 0.43 | +0.28 (10) | +0.34 (1) | −0.14 (1) | 90.9% | 36.0% | 0 |
| claim | 250 | 0.16 | 3.46 | – | – | −0.23 (5) | – | – | 17 |
| gift_hint | 166 | 0.13 | 0.41 | +0.05 (37) | +0.05 (51) | – | 42.0% | 42.5% | 30 |
| psychologist | 95 | 0.13 | 0.64 | +0.41 (6) | +0.33 (5) | – | 54.5% | 19.4% | 17 |
| trace | 3 | 0.13 | 0.21 | +0.07 (1) | +0.16 (2) | – | 33.3% | 37.5% | 0 |
| sighting | 39 | 0.13 | 0.94 | +0.30 (4) | +0.09 (1) | −0.11 (5) | 80.0% | 36.1% | 2 |
| clerk | 834 | 0.12 | 1.11 | +0.07 (88) | +0.08 (198) | −0.19 (36) | 30.8% | 28.3% | 257 |
| seer | 234 | 0.10 | 0.46 | +0.08 (21) | +0.10 (58) | −0.09 (38) | 26.6% | 34.4% | 33 |
| registrar | 37 | 0.07 | 0.07 | – | – | – | – | – | 0 |
| executor | 21 | 0.06 | 0.07 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 38.4% / 36.6% (645) | – | 26.7% / 20.7% (120) | – | 28.8% of 226 | 7.3% of 55 | 107 (−0.70) / 34 (+0.38) | 12 (−0.31) / 19 (+0.59) |
| archivist | 45.1% / 37.7% (153) | 0.0% / 33.2% (6) | 0.0% / 21.4% (97) | – | 31.5% of 575 | 32.8% of 329 | 51 (−0.18) / 12 (+0.21) | 19 (−0.07) / 8 (+0.23) |
| surveyor | 40.8% / 36.5% (338) | – | 12.0% / 21.3% (100) | – | 32.5% of 421 | 34.4% of 93 | 74 (−0.06) / 3 (+0.07) | 15 (−0.07) / 0 |
| secret_claim | – | – | – | – | 56.1% of 41 | 27.0% of 560 | 0 / 9 (+0.57) | 0 / 127 (+1.11) |
| confessor | 42.4% / 36.3% (144) | – | 15.8% / 22.1% (273) | – | 19.5% of 77 | 49.3% of 69 | 18 (−0.19) / 5 (+0.29) | 48 (−0.12) / 10 (+0.91) |
| clerk | 50.4% / 37.0% (127) | 7.0% / 24.1% (57) | 19.6% / 19.7% (102) | – | 3.0% of 66 | 29.5% of 44 | 74 (−0.07) / 11 (+0.19) | 35 (−0.06) / 8 (+0.37) |
| gravedigger | 41.7% / 40.9% (84) | – | 12.2% / 12.2% (49) | – | 20.0% of 25 | 23.4% of 64 | 21 (−0.24) / 5 (+2.99) | 23 (−0.11) / 4 (+1.10) |
| dowser | 42.5% / 30.3% (73) | – | 21.7% / 25.2% (69) | – | 21.2% of 99 | 30.0% of 120 | 6 (−0.41) / 0 | 12 (−0.07) / 1 (+1.90) |
| chronicler | 40.5% / 35.6% (42) | – | 14.3% / 22.9% (14) | – | 17.5% of 40 | 23.5% of 51 | 19 (−0.35) / 4 (+0.52) | 11 (−0.29) / 4 (+0.60) |
| magistrate | 47.6% / 22.9% (21) | 28.6% / 46.4% (7) | 0.0% / 20.1% (18) | – | 10.8% of 83 | 28.1% of 32 | 18 (−0.20) / 0 | 4 (−0.06) / 5 (+0.20) |
| claim | – | – | – | – | 66.7% of 3 | 25.0% of 12 | 2 (−0.06) / 155 (+0.12) | 7 (−0.07) / 54 (+0.23) |
| seer | 31.3% / 36.9% (67) | – | 0.0% / 20.2% (12) | – | 40.0% of 90 | 25.0% of 8 | 11 (−0.16) / 8 (+0.13) | 0 / 5 (+0.18) |
| martyr | – | – | – | – | 30.0% of 70 | – | 4 (−0.07) / 16 (+1.00) | – |
| gift_hint | 51.9% / 52.5% (54) | – | 26.5% / 26.5% (34) | – | – | – | 22 (−0.33) / 0 | 26 (−0.31) / 0 |
| monitor | 15.0% / 30.6% (20) | – | – | – | 31.1% of 74 | 0.0% of 5 | 11 (−1.35) / 0 | 0 / 6 (+0.15) |
| psychologist | 54.5% / 19.4% (11) | – | – | – | 0.0% of 20 | – | 36 (−0.09) / 0 | 11 (−0.06) / 0 |
| sighting | 80.0% / 36.1% (5) | – | – | – | 27.8% of 18 | – | 0 / 12 (+0.09) | 0 / 2 (+0.08) |
| registrar | – | – | – | – | – | – | 28 (−0.06) / 0 | 3 (−0.07) / 0 |
| veteran | 100.0% / 79.2% (4) | – | – | – | 50.0% of 4 | – | 2 (−0.28) / 0 | – |
| nightwatch | 90.9% / 36.0% (11) | – | – | – | 6.2% of 16 | – | 2 (−0.06) / 0 | – |
| augur | 25.0% / 29.2% (4) | – | – | – | 50.0% of 4 | – | 2 (−0.12) / 0 | – |
| executor | – | – | – | – | – | – | 16 (−0.06) / 0 | 5 (−0.05) / 0 |
| trace | – | – | – | 33.3% / 37.5% (3) | – | – | – | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| core:alibix3+chronicler+claimx2+lamplighterx3+magistratex2+nightwatch+rumormonger+sightingx6+surveyor | 17 | 2.31 | 4.58 | – | – | – | – | – | 0 |
| item:alibix2+nightwatchx3+sightingx6+trace | 34 | 1.65 | 5.47 | +0.48 (3) | – | – | 100.0% | 100.0% | 11 |
| item:alibix3+nightwatchx3+sightingx7+trace | 27 | 1.46 | 4.01 | – | – | −0.87 (3) | – | – | 6 |
| item:alibix3+coverage+lamplighterx4+nightwatchx3+sightingx3+tracex2 | 18 | 1.41 | 3.52 | – | – | −0.62 (2) | – | – | 4 |
| item:alibix4+lamplighterx3+sightingx11+trace | 17 | 1.38 | 5.44 | – | – | – | – | – | 2 |
| item:alibix3+lamplighter+nightwatchx2+sightingx3 | 18 | 1.36 | 2.89 | – | – | −0.66 (2) | – | – | 0 |
| item:alibi+nightwatchx3+sightingx5+trace | 18 | 1.35 | 4.49 | – | – | −0.76 (2) | – | – | 7 |
| item:alibix4+lamplighter+nightwatchx2+sightingx3 | 18 | 1.31 | 3.66 | – | – | −0.62 (2) | – | – | 0 |
| item:alibix2+coverage+lamplighterx3+nightwatchx3+sightingx4+trace | 18 | 1.28 | 5.31 | – | – | – | – | – | 2 |
| item:alibix3+nightwatchx3+sightingx5+trace | 16 | 1.23 | 4.35 | – | – | −0.38 (1) | – | – | 4 |
| core:augur+chronicler+dowserx3+gravedigger+location+rumormonger+secret_claimx2 | 18 | 1.22 | 4.29 | +0.40 (1) | +0.68 (1) | – | 50.0% | 33.3% | 5 |
| item:alibix3+nightwatchx2+sightingx3+tracex2 | 18 | 1.20 | 4.04 | – | – | – | – | – | 6 |
| item:alibix2+lamplighterx2+nightwatchx3+sightingx9 | 17 | 1.16 | 3.18 | – | – | – | – | – | 0 |
| item:alibix3+nightwatchx2+sightingx4+trace | 18 | 1.16 | 3.99 | – | – | −0.50 (2) | – | – | 2 |
| item:alibix6+lamplighterx3+nightwatch+sightingx8+trace | 27 | 1.13 | 2.45 | – | – | – | – | – | 6 |
| core:chronicler+dowserx3+gravedigger+rumormonger+secret_claimx2 | 31 | 1.09 | 4.85 | +0.76 (4) | +0.23 (2) | – | 66.7% | 50.0% | 9 |
| item:alibix2+coverage+lamplighterx3+nightwatchx3+sightingx5+trace | 26 | 1.07 | 4.67 | +0.09 (1) | – | −0.46 (1) | 100.0% | 33.3% | 5 |
| item:alibix3+lamplighterx2+nightwatch+sightingx4 | 43 | 1.06 | 2.30 | – | – | −0.65 (5) | – | – | 0 |
| item:alibix2+nightwatchx2+sightingx3+trace | 17 | 1.05 | 4.32 | +0.86 (1) | – | −0.49 (1) | 100.0% | 33.3% | 2 |
| item:alibix3+nightwatchx3+refusal+sightingx8 | 18 | 1.04 | 2.47 | – | – | −0.78 (2) | – | – | 2 |
| item:alibix2+lamplighter+nightwatch+sightingx3 | 18 | 1.02 | 3.57 | – | – | −0.54 (2) | – | – | 0 |
| item:alibix6+coverage+nightwatchx2+sightingx8+tracex2 | 16 | 1.01 | 3.22 | – | – | – | – | – | 4 |
| item:alibix2+coverage+lamplighterx3+nightwatchx3+sightingx2+trace | 18 | 1.01 | 2.96 | – | – | −0.49 (2) | – | – | 4 |
| item:alibix4+nightwatchx3+sightingx6+trace | 16 | 0.99 | 2.29 | – | – | – | – | – | 4 |
| item:alibix4+lamplighter+nightwatch+sightingx3 | 18 | 0.99 | 2.19 | – | – | −0.56 (2) | – | – | 0 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:archivist+dowserx3+rumormongerx2 | 17 | 0.31 | 1.55 | – | – | – | – | – | 5 |
| npc:claimx2+clerk+confessor+lamplighterx2+registrarx2+seer+sighting+surveyor+trace | 44 | 0.28 | 1.47 | +0.10 (1) | – | −0.17 (10) | 100.0% | 100.0% | 2 |
| npc:archivist+clerk+dowser | 17 | 0.25 | 1.19 | – | +0.23 (3) | – | 0.0% | 0.0% | 5 |
| npc:archivist+chronicler+clerk | 22 | 0.23 | 0.96 | – | +0.12 (4) | −0.11 (2) | 0.0% | 20.0% | 2 |
| npc:archivist+chronicler+location+nightwatchx2+refusal+registrarx3+seer+sighting | 20 | 0.21 | 0.69 | +0.28 (3) | +0.07 (1) | – | 75.0% | 29.2% | 0 |
| npc:archivist+clerk+dowserx4+executorx2+locationx2+magistrate+sighting | 15 | 0.19 | 0.63 | – | +0.10 (1) | – | 0.0% | 0.0% | 6 |
| npc:chronicler+dowserx3 | 17 | 0.19 | 0.52 | – | +0.18 (3) | −0.11 (1) | 0.0% | 16.7% | 3 |
| player:clerk+context+evening+sighting | 10 | 0.19 | 0.93 | +0.05 (1) | +0.05 (2) | – | 33.3% | 33.3% | 6 |
| npc:archivist+chronicler+dowserx2+refusal | 25 | 0.19 | 0.71 | – | +0.09 (1) | −0.12 (4) | 0.0% | 25.0% | 5 |
| player:contextx3+dowser+sighting+trace | 19 | 0.18 | 0.43 | +0.05 (2) | +0.05 (4) | −0.05 (1) | 33.3% | 28.3% | 11 |
| npc:archivist+dowser+registrarx2 | 23 | 0.18 | 0.57 | +0.19 (2) | – | – | 100.0% | 33.3% | 11 |
| player:archivist+dowser+sightingx2 | 10 | 0.17 | 0.84 | +0.05 (2) | +0.05 (2) | −0.06 (1) | 50.0% | 33.3% | 2 |
| npc:archivist+chronicler+trace | 15 | 0.15 | 0.51 | +0.21 (4) | – | −0.23 (2) | 100.0% | 67.5% | 5 |
| npc:dowserx2+rumormonger | 34 | 0.15 | 1.09 | +0.14 (4) | +0.06 (1) | −0.13 (3) | 80.0% | 30.0% | 6 |
| player:alibi+contextx2+sighting+trace | 21 | 0.15 | 0.19 | – | – | – | – | – | 0 |
| npc:confessor+dowser+trace | 32 | 0.14 | 0.58 | – | +0.08 (4) | −0.09 (6) | 0.0% | 40.0% | 3 |
| npc:archivist+dowserx3+magistratex2 | 30 | 0.14 | 0.59 | – | +0.14 (7) | – | 0.0% | 0.0% | 6 |
| player:contextx3+refusal+sighting+trace | 15 | 0.14 | 0.17 | – | – | – | – | – | 0 |
| player:alibi+contextx5+sighting+trace | 15 | 0.14 | 0.17 | – | – | – | – | – | 0 |
| npc:augurx4+location+refusal+sighting+surveyor | 10 | 0.14 | 0.24 | – | – | – | – | – | 7 |
| npc:archivist+registrar | 43 | 0.14 | 0.73 | +0.08 (2) | – | −0.07 (10) | 100.0% | 100.0% | 6 |
| npc:archivist+dowser | 92 | 0.14 | 0.70 | +0.11 (4) | +0.09 (20) | −0.11 (12) | 16.7% | 26.2% | 31 |
| npc:archivist+confessorx2+location+nightwatch+refusal+registrar+seer+sighting | 11 | 0.13 | 0.42 | – | +0.42 (1) | – | 0.0% | 0.0% | 3 |
| player:contextx3+sighting+trace | 18 | 0.13 | 0.17 | – | – | – | – | – | 18 |
| npc:archivist+gravedigger+location+rumormonger+sighting+surveyor+trace | 10 | 0.13 | 0.33 | – | +0.07 (1) | – | 0.0% | 0.0% | 2 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 265.5 | 559.5 | 874.9 |

Slowest seeds: 100004 (10 NPCs bot, 875 s), 100028 (10 NPCs bot, 716 s), 100030 (10 NPCs bot, 655 s), 100042 (10 NPCs bot, 572 s), 100043 (10 NPCs bot, 570 s), 100010 (10 NPCs bot, 560 s), 100027 (10 NPCs bot, 529 s), 100034 (10 NPCs bot, 507 s), 100029 (10 NPCs bot, 431 s), 100011 (10 NPCs bot, 400 s), 100015 (10 NPCs bot, 391 s), 100009 (10 NPCs bot, 382 s), 100041 (10 NPCs bot, 379 s), 100036 (10 NPCs bot, 378 s), 100035 (10 NPCs bot, 378 s), 100047 (10 NPCs bot, 364 s), 100018 (10 NPCs bot, 355 s), 100025 (10 NPCs bot, 346 s), 100033 (10 NPCs bot, 342 s), 100000 (10 NPCs bot, 305 s)

