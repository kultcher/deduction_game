# Balance sweep report

Records: 58 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `ec12e14b75`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 58 | 77.6% (65.3%–86.4%) | 4.19 | 0.60 | 2.03 | 2.42 | 3.4% | 0.05 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 8.36 | 12.0% | 24.7% | 3.76 | 10.1% | 9.6% | 7.7% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=58)

- The Demon's host was executed.: 45 (77.6%)
- Only two townsfolk remain and the Demon still walks among them.: 9 (15.5%)
- No good soul remains.: 4 (6.9%)
- Demon evidence on the board: 100.0% of games; good win rate 77.6% of 58
- Demon evidence reachable: 79.3% of games; good win rate 76.1% of 46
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
| rumormonger | 38 | 3.4 | 7.9% | 13.2% | 100.0% |
| archivist | 36 | 2.9 | 11.1% | 5.6% | 100.0% |
| clerk | 30 | 2.2 | 20.0% | 13.3% | 93.3% |
| surveyor | 29 | 3.9 | 3.4% | 13.8% | 96.6% |
| dowser | 26 | 2.1 | 46.2% | 3.8% | 76.9% |
| registrar | 22 | 2.7 | 27.3% | 13.6% | 100.0% |
| gravedigger | 22 | 2.2 | 36.4% | 4.5% | 90.9% |
| confessor | 20 | 2.4 | 45.0% | 10.0% | 80.0% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| lamplighter | 15 | 11 | 0.0% | 66.7% |
| confessor | 13 | 6 | 0.0% | 69.2% |
| surveyor | 12 | 1 | 0.0% | 41.7% |
| gravedigger | 11 | 3 | 0.0% | 45.5% |
| seer | 10 | 4 | 0.0% | 70.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|

## Watch list (Michael, Dec 13)

The items under "Watch in the next sweeps" in docs/balance_sweep.md, with the reference figure where there is one. Claim worth is the public record's (Evil.public_claim_value), the Warden kept apart. Records from before the watch are skipped.

### 10 NPCs, bot insight 1.0 (n=58)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 7 | 28.6% | – |
| One kill night survived | 14 | 57.1% | 36% |
| Two or more | 8 | 62.5% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 67 | 45 | 67.2% | 65% |
| Mid claim (worth 3) | 114 | 41 | 36.0% | 41% |
| Low claim (worth 2) | 34 | 13 | 38.2% | – |
| Claim worth nothing now (spent, Martyr, ...) | 338 | 44 | 13.0% | – |
| The Warden | 20 | 11 | 55.0% | 22% |
| Never claimed | 338 | 23 | 6.8% | 8% |

- Strong good claimants hanged: 3 of 70 (4.3%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.60 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 13, Minion 14, both 0, neither 8 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 40 (0.16 a day across the town; reference about 0.4). Good askers naming evil: 27 of 31 (87.1%) (reference 81%).
- Lookouts kept by the player (bot cells only): 144; saw someone 108; saw the Demon 52.
- Vouches for a claim: 0.47 a game; window alibis for the nominee: 0.03 a game; other exonerations: 0.36 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 11.
- Readings about others doubted: 0.74 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 27.02 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.05 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 27 of 46 (58.7%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=58 games, 1954 good votes)

- Yes: 901 (46.1%). Close: 150 (7.7%). Pivotal: 352 (18.0%); close and pivotal: 28 (1.4%).
- After a case about the nominee that day: 770 votes, 547 (71.0%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 797 | 180 |
| town_pressure | 104 | 17 |
| shared_execution_priority | 96 | 18 |
| prefers_block | 86 | 32 |
| player_votes_yes | 61 | 18 |
| self_nomination | 17 | 0 |
| gravedigger_wants_hanging | 9 | 1 |
| player_votes_no | 7 | 1 |
| revenant_curse | 5 | 0 |
| ill_omened_cost | 4 | 0 |
| resentment | 4 | 1 |
| trusts_nominee | 2 | 0 |

## Marked watch

- Games with Marked dealt: 17; with an evil Marked claim: 3.
- (a) The real holder was never hanged: 3 of 3 games with an evil Marked claim; 14 of 17 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 0 | — | 0 | 0 | 0 |
| Minion | 0 | — | 0 | 0 | 0 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (58 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 992 | 0.45 | 3.97 | +0.52 (138) | +0.41 (171) | −0.32 (120) | 44.7% | 32.4% | 167 |
| gravedigger | 691 | 0.33 | 3.54 | +0.14 (51) | +0.13 (44) | −0.23 (45) | 53.7% | 53.7% | 291 |
| chronicler | 929 | 0.31 | 2.44 | +0.33 (63) | +0.31 (117) | −0.18 (66) | 35.0% | 31.9% | 424 |
| archivist | 5480 | 0.29 | 3.04 | +0.60 (292) | +0.59 (476) | −0.19 (1095) | 38.0% | 35.6% | 1266 |
| martyr | 319 | 0.26 | 2.13 | – | – | −0.16 (52) | – | – | 137 |
| monitor | 227 | 0.25 | 2.13 | +0.09 (17) | +0.30 (34) | −0.11 (19) | 33.3% | 35.3% | 57 |
| magistrate | 416 | 0.24 | 2.47 | +0.33 (32) | +0.19 (35) | −0.15 (42) | 47.8% | 33.8% | 157 |
| rumormonger | 6249 | 0.23 | 4.61 | +0.13 (1223) | +0.13 (1934) | −0.39 (270) | 38.7% | 35.8% | 1517 |
| secret_claim | 2962 | 0.23 | 5.55 | – | – | −0.14 (538) | – | – | 924 |
| sighting | 53 | 0.22 | 2.46 | +0.53 (5) | +0.09 (1) | −0.15 (7) | 83.3% | 37.0% | 2 |
| veteran | 54 | 0.20 | 0.61 | +0.40 (6) | – | −0.12 (6) | 100.0% | 88.9% | 37 |
| confessor | 1164 | 0.19 | 1.75 | +0.17 (148) | +0.13 (328) | −0.32 (88) | 31.1% | 30.1% | 266 |
| refusal | 1 | 0.18 | 0.18 | – | – | – | – | – | 0 |
| augur | 52 | 0.18 | 0.86 | +0.16 (9) | +0.15 (4) | −0.13 (3) | 69.2% | 38.7% | 18 |
| surveyor | 4145 | 0.18 | 2.01 | +0.20 (504) | +0.16 (905) | −0.13 (477) | 35.8% | 33.5% | 1028 |
| nightwatch | 45 | 0.17 | 0.43 | +0.27 (12) | +0.26 (3) | −0.13 (2) | 80.0% | 36.4% | 0 |
| claim | 779 | 0.17 | 4.75 | – | – | −0.20 (24) | – | – | 47 |
| psychologist | 350 | 0.17 | 1.65 | +0.39 (11) | +0.33 (16) | −0.12 (28) | 40.7% | 31.4% | 119 |
| gift_hint | 377 | 0.12 | 0.41 | +0.06 (65) | +0.06 (147) | – | 30.7% | 28.6% | 85 |
| clerk | 2813 | 0.11 | 1.09 | +0.07 (417) | +0.07 (794) | −0.22 (115) | 34.4% | 30.9% | 463 |
| seer | 212 | 0.10 | 0.51 | +0.10 (11) | +0.10 (60) | −0.09 (44) | 15.5% | 33.5% | 28 |
| registrar | 90 | 0.08 | 0.39 | +0.06 (1) | – | −0.06 (2) | 100.0% | 50.0% | 9 |
| sexton | 2 | 0.07 | 0.08 | – | – | – | – | – | 0 |
| executor | 74 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 643 | 0.48 | 3.97 | +0.48 (85) | +0.43 (116) | −0.34 (78) | 42.3% | 30.7% | 108 |
| gravedigger | 504 | 0.34 | 3.54 | +0.14 (49) | +0.13 (42) | −0.25 (24) | 53.8% | 53.8% | 223 |
| chronicler | 529 | 0.29 | 2.08 | +0.39 (20) | +0.32 (51) | −0.16 (40) | 28.2% | 27.9% | 263 |
| archivist | 2279 | 0.27 | 3.00 | +0.55 (89) | +0.55 (178) | −0.17 (400) | 33.3% | 35.8% | 714 |
| martyr | 197 | 0.26 | 2.05 | – | – | −0.16 (28) | – | – | 93 |
| monitor | 192 | 0.24 | 2.13 | +0.10 (15) | +0.31 (26) | −0.11 (19) | 36.6% | 35.7% | 46 |
| magistrate | 358 | 0.24 | 2.47 | +0.35 (26) | +0.21 (31) | −0.15 (32) | 45.6% | 33.2% | 137 |
| rumormonger | 2364 | 0.24 | 4.00 | +0.13 (355) | +0.13 (608) | −0.35 (96) | 36.9% | 35.0% | 819 |
| sighting | 53 | 0.22 | 2.46 | +0.53 (5) | +0.09 (1) | −0.15 (7) | 83.3% | 37.0% | 2 |
| secret_claim | 1290 | 0.22 | 5.40 | – | – | −0.15 (199) | – | – | 502 |
| veteran | 45 | 0.21 | 0.61 | +0.42 (5) | – | −0.13 (5) | 100.0% | 86.7% | 31 |
| confessor | 858 | 0.20 | 1.65 | +0.17 (101) | +0.14 (272) | −0.40 (63) | 27.1% | 28.5% | 206 |
| augur | 17 | 0.20 | 0.50 | +0.44 (1) | +0.05 (1) | −0.16 (1) | 50.0% | 33.3% | 9 |
| surveyor | 1683 | 0.19 | 2.01 | +0.22 (162) | +0.16 (312) | −0.13 (171) | 34.2% | 32.9% | 578 |
| refusal | 1 | 0.18 | 0.18 | – | – | – | – | – | 0 |
| nightwatch | 45 | 0.17 | 0.43 | +0.27 (12) | +0.26 (3) | −0.13 (2) | 80.0% | 36.4% | 0 |
| psychologist | 184 | 0.17 | 1.65 | +0.41 (8) | +0.38 (10) | −0.16 (8) | 44.4% | 23.8% | 61 |
| claim | 345 | 0.16 | 4.75 | – | – | −0.16 (12) | – | – | 33 |
| clerk | 915 | 0.12 | 1.09 | +0.07 (114) | +0.08 (235) | −0.23 (27) | 32.7% | 28.5% | 232 |
| gift_hint | 138 | 0.11 | 0.41 | +0.06 (14) | +0.06 (50) | – | 21.9% | 22.3% | 45 |
| seer | 182 | 0.10 | 0.46 | +0.10 (11) | +0.10 (54) | −0.09 (38) | 16.9% | 33.5% | 21 |
| sexton | 1 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| registrar | 55 | 0.08 | 0.39 | +0.06 (1) | – | −0.06 (2) | 100.0% | 50.0% | 9 |
| executor | 36 | 0.06 | 0.07 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 38.2% / 36.3% (835) | – | 28.1% / 26.1% (128) | – | 26.5% of 272 | 27.3% of 88 | 148 (−0.71) / 30 (+0.33) | 22 (−0.29) / 22 (+0.91) |
| archivist | 42.1% / 37.1% (202) | 0.0% / 34.7% (9) | 7.1% / 31.5% (56) | – | 31.5% of 877 | 38.0% of 250 | 63 (−0.18) / 11 (+0.32) | 13 (−0.08) / 8 (+0.30) |
| surveyor | 46.1% / 37.9% (310) | – | 11.6% / 23.4% (164) | – | 30.1% of 399 | 35.7% of 143 | 59 (−0.06) / 3 (+0.18) | 25 (−0.07) / 2 (+0.11) |
| secret_claim | – | – | – | – | 40.3% of 134 | 28.7% of 505 | 0 / 39 (+0.96) | 0 / 110 (+0.94) |
| clerk | 43.6% / 33.9% (211) | 4.8% / 26.0% (21) | 17.9% / 19.3% (117) | – | 6.3% of 111 | 28.6% of 49 | 100 (−0.06) / 14 (+0.22) | 42 (−0.07) / 7 (+0.38) |
| confessor | 42.2% / 33.7% (147) | – | 17.3% / 25.2% (226) | – | 21.6% of 148 | 68.9% of 45 | 27 (−0.11) / 15 (+0.27) | 42 (−0.13) / 2 (+0.28) |
| dowser | 47.0% / 32.2% (164) | 0.0% / 48.2% (5) | 25.0% / 20.5% (32) | – | 19.7% of 198 | 24.4% of 86 | 9 (−0.30) / 2 (+0.24) | 5 (−0.06) / 1 (+1.90) |
| chronicler | 45.2% / 36.9% (42) | – | 3.4% / 14.9% (29) | – | 26.8% of 56 | 29.8% of 84 | 21 (−0.51) / 2 (+0.35) | 21 (−0.32) / 11 (+0.55) |
| gravedigger | 53.8% / 53.8% (91) | – | – | – | 22.1% of 86 | 8.6% of 58 | 33 (−0.18) / 5 (+2.99) | 8 (−0.06) / 0 |
| magistrate | 52.2% / 32.5% (46) | 40.0% / 50.0% (5) | 0.0% / 25.0% (6) | – | 21.1% of 109 | 34.8% of 23 | 23 (−0.15) / 0 | 8 (−0.10) / 0 |
| claim | – | – | – | – | 38.5% of 13 | 36.8% of 19 | 3 (−0.07) / 190 (+0.13) | 6 (−0.08) / 81 (+0.23) |
| martyr | – | – | – | – | 33.7% of 83 | – | 1 (−0.07) / 20 (+0.80) | – |
| monitor | 41.7% / 37.7% (36) | 0.0% / 21.7% (5) | – | – | 22.0% of 59 | – | 13 (−0.73) / 8 (+0.23) | – |
| psychologist | 57.1% / 24.9% (14) | – | 0.0% / 20.0% (4) | – | 18.2% of 33 | 13.3% of 15 | 29 (−0.13) / 0 | 25 (−0.06) / 3 (+0.40) |
| seer | 20.8% / 36.4% (53) | – | 0.0% / 20.8% (12) | – | 50.7% of 69 | 33.3% of 9 | 9 (−0.17) / 4 (+0.19) | 0 / 5 (+0.19) |
| gift_hint | 37.5% / 37.5% (24) | – | 12.5% / 13.1% (40) | – | – | – | 10 (−0.31) / 0 | 19 (−0.32) / 0 |
| registrar | 100.0% / 50.0% (1) | – | – | – | 0.0% of 2 | 40.0% of 5 | 27 (−0.07) / 0 | 10 (−0.07) / 1 (+0.39) |
| sighting | 66.7% / 36.5% (3) | – | – | 100.0% / 37.5% (3) | 27.8% of 18 | 25.0% of 8 | 0 / 8 (+0.08) | 0 / 6 (+0.47) |
| veteran | 100.0% / 86.7% (5) | – | – | – | 71.4% of 7 | – | 2 (−0.37) / 0 | – |
| nightwatch | 80.0% / 36.4% (15) | – | – | – | 6.9% of 29 | – | 1 (−0.06) / 0 | – |
| executor | – | – | – | – | – | – | 15 (−0.06) / 0 | 21 (−0.06) / 0 |
| augur | 100.0% / 66.7% (1) | – | 0.0% / 0.0% (1) | – | 50.0% of 2 | 0.0% of 1 | 2 (−0.18) / 0 | 0 / 1 (+0.21) |
| refusal | – | – | – | – | – | – | 0 / 1 (+0.18) | – |
| sexton | – | – | – | – | – | – | 1 (−0.08) / 0 | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| core:alibix4+archivist+chronicler+clerk+dowserx3+gravediggerx2+nightwatchx3+refusal+secret_claimx4+sightingx15+trace | 17 | 1.65 | 4.88 | – | – | – | – | – | 0 |
| item:alibix3+lamplighterx2+nightwatchx2+sighting | 36 | 1.57 | 4.29 | – | – | −1.27 (4) | – | – | 4 |
| item:alibi+lamplighterx3+nightwatchx2+refusalx2+sightingx6+trace | 18 | 1.57 | 4.93 | – | – | – | – | – | 2 |
| item:alibix2+lamplighterx3+nightwatchx2+refusalx2+sightingx5+trace | 18 | 1.53 | 3.77 | – | – | – | – | – | 2 |
| item:alibix2+lamplighter+nightwatchx2+sightingx6 | 27 | 1.51 | 3.57 | – | +0.27 (1) | −1.09 (2) | 0.0% | 25.0% | 1 |
| item:alibix6+nightwatchx3+refusal+sightingx13+trace | 15 | 1.46 | 3.18 | – | – | – | – | – | 2 |
| item:alibix4+lamplighter+nightwatchx2+sightingx3 | 18 | 1.31 | 3.66 | – | – | −0.62 (2) | – | – | 0 |
| core:alibix4+archivist+confessorx2+dowser+gravedigger+rumormongerx2+sightingx6+surveyor+trace | 17 | 1.29 | 5.46 | +1.70 (2) | – | – | 100.0% | 50.0% | 2 |
| item:alibix4+lamplighterx3+sightingx11+trace | 18 | 1.28 | 5.45 | – | – | – | – | – | 2 |
| item:alibix3+lamplighter+nightwatchx3+sightingx6 | 18 | 1.25 | 3.62 | – | – | −1.26 (2) | – | – | 0 |
| item:alibix3+lamplighterx3+nightwatchx2+refusalx2+sightingx12+tracex2 | 18 | 1.23 | 3.80 | – | – | – | – | – | 2 |
| item:alibix3+lamplighterx3+nightwatchx2+sightingx4 | 24 | 1.22 | 2.33 | – | – | – | – | – | 3 |
| item:alibix4+refusalx4+sightingx9 | 18 | 1.21 | 4.15 | – | – | −1.54 (2) | – | – | 2 |
| item:alibix3+lamplighter+nightwatchx2+sightingx3 | 27 | 1.20 | 2.89 | – | – | −0.66 (2) | – | – | 0 |
| core:archivist+chronicler+confessorx2+rumormonger+secret_claim+surveyor | 15 | 1.16 | 3.61 | – | – | – | – | – | 1 |
| item:alibix3+lamplighterx3+nightwatchx2+refusal+sightingx8+tracex2 | 16 | 1.16 | 4.51 | – | – | – | – | – | 2 |
| item:alibix4+refusalx4+sightingx11+trace | 17 | 1.14 | 3.85 | – | – | −0.98 (2) | – | – | 2 |
| item:alibix5+coverage+lamplighterx2+nightwatchx2+sightingx5+trace | 29 | 1.08 | 2.36 | – | – | −0.76 (4) | – | – | 4 |
| item:alibix4+lamplighter+nightwatchx2+sightingx4 | 16 | 1.08 | 3.26 | – | – | – | – | – | 0 |
| item:alibix3+lamplighterx2+nightwatchx2+sightingx4 | 18 | 1.07 | 2.39 | – | – | −0.79 (2) | – | – | 2 |
| item:alibix2+coverage+lamplighterx3+nightwatchx3+sightingx4+trace | 18 | 1.06 | 2.41 | – | – | −1.14 (1) | – | – | 2 |
| item:dowser+gravedigger+psychologist | 18 | 1.05 | 4.20 | +1.05 (2) | – | −1.08 (2) | 100.0% | 83.3% | 8 |
| item:alibix3+nightwatchx3+refusal+sightingx8 | 18 | 1.04 | 2.47 | – | – | −0.78 (2) | – | – | 2 |
| item:alibix2+lamplighterx4+nightwatch+sightingx7+trace | 18 | 1.04 | 2.72 | – | +0.09 (1) | −1.11 (2) | 0.0% | 50.0% | 4 |
| item:alibix2+lamplighterx2+nightwatch+sightingx5+tracex2 | 27 | 1.04 | 4.11 | +0.57 (3) | – | – | 100.0% | 23.3% | 0 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:claim+rumormonger | 13 | 0.56 | 2.54 | +0.06 (2) | +0.06 (6) | – | 25.0% | 25.0% | 1 |
| npc:clerk+rumormonger | 20 | 0.26 | 1.66 | +0.14 (1) | – | −0.05 (1) | 100.0% | 50.0% | 8 |
| npc:registrar+rumormonger | 20 | 0.25 | 1.10 | +0.23 (1) | – | −0.08 (1) | 100.0% | 25.0% | 6 |
| npc:claim+psychologist+registrar | 54 | 0.24 | 0.76 | +0.07 (2) | – | −0.13 (5) | 100.0% | 45.0% | 18 |
| npc:archivist+confessor+dowser+registrarx2 | 31 | 0.21 | 1.06 | – | – | – | – | – | 9 |
| npc:archivist+chronicler+location+nightwatchx2+refusal+registrarx3+seer+sighting | 20 | 0.21 | 0.69 | +0.28 (3) | +0.07 (1) | – | 75.0% | 29.2% | 0 |
| player:contextx3+dowser+sighting+trace | 17 | 0.19 | 0.40 | +0.07 (1) | +0.05 (3) | – | 25.0% | 22.5% | 11 |
| player:archivist+context+dowser+location+refusal | 14 | 0.19 | 0.70 | +0.06 (1) | +0.06 (1) | – | 50.0% | 25.0% | 3 |
| npc:confessor+monitor | 14 | 0.17 | 0.38 | – | – | −0.11 (2) | – | – | 6 |
| npc:chronicler+rumormonger+trace | 28 | 0.16 | 0.87 | – | +0.07 (1) | −0.09 (7) | 0.0% | 50.0% | 9 |
| player:archivist+dowser+sightingx2 | 11 | 0.16 | 0.84 | +0.05 (2) | +0.05 (2) | −0.06 (1) | 50.0% | 33.3% | 3 |
| npc:archivist+chronicler+trace | 15 | 0.15 | 0.51 | +0.21 (4) | – | −0.23 (2) | 100.0% | 67.5% | 5 |
| npc:archivist+augurx2+chronicler | 25 | 0.15 | 0.37 | +0.09 (2) | +0.17 (8) | – | 20.0% | 35.0% | 5 |
| npc:claim+clerk+confessor+dowserx2+gravedigger+rumormonger+seerx4+sighting+surveyor | 27 | 0.15 | 0.54 | +0.09 (1) | +0.34 (4) | – | 20.0% | 23.3% | 1 |
| player:alibi+archivist+seer+sightingx2 | 22 | 0.15 | 0.47 | +0.06 (1) | +0.06 (2) | – | 33.3% | 37.8% | 0 |
| npc:confessorx2+nightwatch+rumormonger | 31 | 0.15 | 0.61 | +0.11 (2) | +0.11 (5) | −0.21 (3) | 28.6% | 45.2% | 8 |
| npc:confessor+dowser+trace | 32 | 0.15 | 0.60 | – | +0.08 (4) | −0.09 (6) | 0.0% | 40.0% | 3 |
| npc:archivist+augur+chronicler+gift_hint+surveyor | 13 | 0.14 | 0.40 | +0.15 (1) | – | – | 100.0% | 33.3% | 2 |
| npc:archivist+registrar | 43 | 0.14 | 0.73 | +0.08 (2) | – | −0.07 (10) | 100.0% | 100.0% | 6 |
| npc:archivist+sighting | 14 | 0.14 | 0.30 | – | +0.08 (2) | – | 0.0% | 24.3% | 9 |
| npc:confessor+rumormonger | 14 | 0.14 | 0.23 | – | – | −0.23 (1) | – | – | 6 |
| npc:dowser+magistratex2+registrarx2+trace | 11 | 0.13 | 0.46 | – | +0.28 (2) | – | 0.0% | 0.0% | 5 |
| npc:archivist+dowser | 101 | 0.13 | 0.70 | +0.12 (1) | +0.10 (38) | −0.09 (22) | 2.6% | 28.3% | 16 |
| npc:confessor+dowserx3+trace | 51 | 0.13 | 0.46 | +0.13 (7) | +0.08 (6) | −0.23 (4) | 53.8% | 39.0% | 13 |
| npc:dowser+seer | 12 | 0.13 | 0.46 | – | – | −0.08 (1) | – | – | 2 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: 10 NPCs, bot insight 1.0: 83 (first 100007, 100008, 100009, 100010, 100011, 100012, 100013, 100014, 100015, 100016)
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 363.8 | 779.5 | 1469.8 |

Slowest seeds: 100060 (10 NPCs bot, 1470 s), 100095 (10 NPCs bot, 1295 s), 100004 (10 NPCs bot, 871 s), 100041 (10 NPCs bot, 836 s), 100001 (10 NPCs bot, 833 s), 100061 (10 NPCs bot, 796 s), 100043 (10 NPCs bot, 779 s), 100042 (10 NPCs bot, 754 s), 100027 (10 NPCs bot, 644 s), 100138 (10 NPCs bot, 585 s), 100059 (10 NPCs bot, 531 s), 100083 (10 NPCs bot, 530 s), 100098 (10 NPCs bot, 527 s), 100023 (10 NPCs bot, 505 s), 100081 (10 NPCs bot, 504 s), 100114 (10 NPCs bot, 500 s), 100120 (10 NPCs bot, 499 s), 100082 (10 NPCs bot, 475 s), 100025 (10 NPCs bot, 473 s), 100133 (10 NPCs bot, 452 s)

