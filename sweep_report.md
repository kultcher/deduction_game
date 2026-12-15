# Balance sweep report

Records: 49 games, 1 failed, 0 stuck (left out of the rates). Commit(s): `b68296c763`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 49 | 71.4% (57.6%–82.2%) | 4.33 | 0.86 | 2.02 | 2.31 | 6.1% | 0.16 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 8.00 | 15.6% | 28.1% | 3.41 | 15.0% | 13.8% | 11.9% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=49)

- The Demon's host was executed.: 35 (71.4%)
- Only two townsfolk remain and the Demon still walks among them.: 9 (18.4%)
- No good soul remains.: 5 (10.2%)
- Demon evidence on the board: 100.0% of games; good win rate 71.4% of 49
- Demon evidence reachable: 65.3% of games; good win rate 71.9% of 32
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
| rumormonger | 31 | 3.6 | 6.5% | 9.7% | 100.0% |
| surveyor | 30 | 3.3 | 10.0% | 20.0% | 93.3% |
| registrar | 26 | 2.9 | 23.1% | 15.4% | 96.2% |
| clerk | 24 | 2.9 | 20.8% | 29.2% | 95.8% |
| archivist | 24 | 3.0 | 16.7% | 16.7% | 91.7% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| dowser | 14 | 7 | 0.0% | 85.7% |
| archivist | 12 | 4 | 0.0% | 75.0% |
| confessor | 12 | 5 | 0.0% | 75.0% |
| registrar | 11 | 5 | 0.0% | 81.8% |
| lamplighter | 10 | 7 | 0.0% | 70.0% |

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
| No kill night survived since the claim | 1 | 0.0% | – |
| One kill night survived | 18 | 38.9% | 36% |
| Two or more | 9 | 44.4% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 70 | 43 | 61.4% | 65% |
| Mid claim (worth 3) | 96 | 37 | 38.5% | 41% |
| Low claim (worth 2) | 52 | 9 | 17.3% | – |
| Claim worth nothing now (spent, Martyr, ...) | 290 | 38 | 13.1% | – |
| The Warden | 13 | 8 | 61.5% | 22% |
| Never claimed | 298 | 27 | 9.1% | 8% |

- Strong good claimants hanged: 5 of 59 (8.5%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.86 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 15, Minion 20, both 0, neither 7 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 54 (0.25 a day across the town; reference about 0.4). Good askers naming evil: 36 of 40 (90.0%) (reference 81%).
- Lookouts kept by the player (bot cells only): 124; saw someone 68; saw the Demon 33.
- Vouches for a claim: 0.55 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.49 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 2.
- Readings about others doubted: 0.47 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 28.20 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.04 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 15 of 35 (42.9%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=49 games, 1588 good votes)

- Yes: 723 (45.5%). Close: 140 (8.8%). Pivotal: 245 (15.4%); close and pivotal: 22 (1.4%).
- After a case about the nominee that day: 693 votes, 462 (66.7%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 672 | 106 |
| shared_execution_priority | 91 | 8 |
| town_pressure | 77 | 12 |
| prefers_block | 40 | 16 |
| player_votes_yes | 34 | 5 |
| revenant_curse | 26 | 0 |
| self_nomination | 16 | 0 |
| player_votes_no | 16 | 1 |
| gravedigger_wants_hanging | 10 | 0 |
| trusts_nominee | 4 | 0 |
| ill_omened_cost | 3 | 3 |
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

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (49 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| monitor | 210 | 0.38 | 2.64 | +0.33 (22) | +0.29 (28) | −0.25 (26) | 44.0% | 33.2% | 52 |
| dowser | 692 | 0.35 | 2.19 | +0.32 (85) | +0.33 (124) | −0.26 (71) | 40.7% | 31.6% | 155 |
| gravedigger | 598 | 0.35 | 3.13 | +0.21 (38) | +0.15 (66) | −0.23 (59) | 36.5% | 30.0% | 247 |
| archivist | 4833 | 0.28 | 2.64 | +0.62 (202) | +0.61 (465) | −0.18 (925) | 30.3% | 33.8% | 1303 |
| secret_claim | 1923 | 0.28 | 5.67 | – | – | −0.14 (340) | – | – | 623 |
| chronicler | 620 | 0.27 | 3.43 | +0.26 (51) | +0.24 (96) | −0.21 (28) | 34.7% | 31.9% | 273 |
| rumormonger | 5036 | 0.26 | 5.20 | +0.15 (939) | +0.14 (1517) | −0.36 (223) | 38.2% | 36.2% | 1343 |
| martyr | 347 | 0.20 | 1.95 | – | – | −0.13 (87) | – | – | 119 |
| surveyor | 3745 | 0.20 | 2.92 | +0.21 (444) | +0.19 (783) | −0.18 (486) | 36.2% | 36.0% | 912 |
| confessor | 1331 | 0.19 | 1.88 | +0.14 (150) | +0.13 (446) | −0.43 (120) | 25.2% | 30.5% | 347 |
| magistrate | 404 | 0.18 | 2.41 | +0.14 (18) | +0.19 (49) | −0.13 (35) | 26.9% | 27.3% | 162 |
| nightwatch | 43 | 0.17 | 0.43 | +0.27 (13) | – | −0.14 (1) | 100.0% | 36.5% | 0 |
| gift_hint | 373 | 0.16 | 0.41 | +0.06 (63) | +0.06 (131) | – | 32.5% | 31.3% | 45 |
| psychologist | 175 | 0.15 | 0.70 | +0.32 (14) | +0.59 (1) | −0.12 (14) | 93.3% | 45.7% | 50 |
| claim | 592 | 0.14 | 4.59 | – | – | −0.15 (9) | – | – | 34 |
| clerk | 2914 | 0.12 | 1.68 | +0.08 (388) | +0.08 (849) | −0.20 (209) | 31.4% | 31.6% | 578 |
| seer | 277 | 0.10 | 0.47 | +0.08 (23) | +0.11 (78) | −0.08 (51) | 22.8% | 33.3% | 14 |
| augur | 9 | 0.10 | 0.15 | – | – | – | – | – | 4 |
| sighting | 33 | 0.10 | 0.28 | +0.14 (4) | +0.09 (1) | −0.09 (2) | 80.0% | 34.2% | 0 |
| registrar | 71 | 0.07 | 0.18 | – | – | −0.18 (1) | – | – | 0 |
| executor | 17 | 0.06 | 0.08 | – | – | – | – | – | 0 |
| sexton | 1 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| monitor | 178 | 0.38 | 2.64 | +0.33 (22) | +0.29 (28) | −0.18 (18) | 44.0% | 33.2% | 44 |
| dowser | 463 | 0.35 | 1.98 | +0.37 (43) | +0.38 (81) | −0.29 (56) | 34.7% | 28.8% | 95 |
| gravedigger | 481 | 0.33 | 3.13 | +0.16 (32) | +0.15 (66) | −0.22 (39) | 32.7% | 29.7% | 205 |
| secret_claim | 1015 | 0.29 | 5.67 | – | – | −0.14 (157) | – | – | 387 |
| chronicler | 353 | 0.29 | 3.43 | +0.27 (19) | +0.27 (47) | −0.24 (14) | 28.8% | 28.8% | 178 |
| archivist | 1890 | 0.27 | 2.64 | +0.62 (64) | +0.60 (157) | −0.17 (293) | 29.0% | 32.7% | 688 |
| rumormonger | 1906 | 0.26 | 4.03 | +0.16 (280) | +0.14 (454) | −0.32 (66) | 38.1% | 35.2% | 714 |
| martyr | 159 | 0.22 | 1.95 | – | – | −0.15 (33) | – | – | 67 |
| surveyor | 1509 | 0.21 | 2.92 | +0.21 (158) | +0.18 (284) | −0.17 (162) | 35.7% | 35.8% | 507 |
| magistrate | 301 | 0.21 | 2.41 | +0.16 (14) | +0.20 (35) | −0.16 (23) | 28.6% | 28.4% | 128 |
| confessor | 900 | 0.20 | 1.88 | +0.13 (96) | +0.13 (317) | −0.48 (73) | 23.2% | 29.3% | 246 |
| nightwatch | 43 | 0.17 | 0.43 | +0.27 (13) | – | −0.14 (1) | 100.0% | 36.5% | 0 |
| psychologist | 108 | 0.15 | 0.70 | +0.31 (9) | +0.59 (1) | −0.14 (8) | 90.0% | 45.7% | 38 |
| claim | 264 | 0.15 | 3.81 | – | – | −0.15 (4) | – | – | 30 |
| gift_hint | 163 | 0.14 | 0.41 | +0.06 (26) | +0.05 (54) | – | 32.5% | 31.1% | 33 |
| clerk | 981 | 0.14 | 1.68 | +0.08 (101) | +0.09 (219) | −0.22 (54) | 31.6% | 29.8% | 310 |
| augur | 8 | 0.10 | 0.15 | – | – | – | – | – | 4 |
| sighting | 33 | 0.10 | 0.28 | +0.14 (4) | +0.09 (1) | −0.09 (2) | 80.0% | 34.2% | 0 |
| seer | 200 | 0.10 | 0.38 | +0.08 (21) | +0.11 (55) | −0.09 (35) | 27.6% | 33.3% | 9 |
| registrar | 38 | 0.07 | 0.18 | – | – | −0.18 (1) | – | – | 0 |
| executor | 11 | 0.07 | 0.08 | – | – | – | – | – | 0 |
| sexton | 1 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 41.1% / 37.8% (613) | – | 23.1% / 21.8% (121) | – | 23.6% of 195 | 20.6% of 97 | 98 (−0.65) / 25 (+0.47) | 28 (−0.36) / 15 (+0.97) |
| archivist | 50.4% / 38.2% (127) | 0.0% / 34.7% (3) | 0.0% / 25.0% (91) | – | 31.8% of 532 | 33.0% of 345 | 46 (−0.14) / 10 (+0.27) | 14 (−0.07) / 6 (+0.25) |
| surveyor | 44.6% / 39.0% (307) | – | 15.6% / 28.6% (135) | – | 32.6% of 380 | 43.7% of 87 | 73 (−0.07) / 0 | 17 (−0.06) / 3 (+0.24) |
| secret_claim | – | – | – | – | 59.7% of 62 | 26.5% of 452 | 0 / 13 (+0.57) | 0 / 101 (+1.46) |
| clerk | 42.9% / 33.4% (191) | 23.1% / 34.1% (52) | 9.1% / 17.8% (77) | – | 8.8% of 114 | 47.7% of 44 | 82 (−0.06) / 14 (+0.17) | 35 (−0.06) / 11 (+0.28) |
| confessor | 28.8% / 29.1% (139) | – | 20.4% / 29.4% (274) | – | 31.8% of 85 | 65.7% of 70 | 30 (−0.12) / 5 (+0.35) | 44 (−0.12) / 7 (+0.36) |
| gravedigger | 45.2% / 40.4% (62) | – | 11.1% / 11.1% (36) | – | 33.3% of 87 | 20.0% of 50 | 20 (−0.21) / 6 (+2.07) | 10 (−0.08) / 5 (+1.20) |
| dowser | 44.2% / 32.3% (77) | – | 19.1% / 23.1% (47) | – | 21.6% of 102 | 27.4% of 124 | 6 (−0.12) / 0 | 11 (−0.06) / 1 (+1.90) |
| chronicler | 40.9% / 35.2% (44) | – | 4.5% / 15.9% (22) | – | 12.8% of 39 | 26.5% of 34 | 16 (−0.55) / 2 (+0.09) | 11 (−0.26) / 7 (+0.89) |
| magistrate | 46.7% / 30.2% (15) | 36.4% / 38.3% (11) | 13.0% / 22.6% (23) | – | 22.1% of 68 | 25.9% of 27 | 13 (−0.19) / 0 | 11 (−0.08) / 3 (+0.18) |
| claim | – | – | – | – | 25.0% of 8 | 25.0% of 8 | 4 (−0.07) / 141 (+0.14) | 9 (−0.07) / 64 (+0.17) |
| seer | 30.9% / 34.8% (68) | – | 0.0% / 20.2% (8) | – | 36.1% of 97 | – | 17 (−0.16) / 1 (+0.10) | 0 / 0 |
| monitor | 53.7% / 35.0% (41) | – | 0.0% / 25.0% (9) | – | 26.3% of 57 | 30.0% of 10 | 12 (−1.65) / 0 | 1 (−0.66) / 4 (+1.21) |
| gift_hint | 37.5% / 33.3% (16) | – | 31.2% / 30.6% (64) | – | – | – | 23 (−0.32) / 0 | 27 (−0.32) / 0 |
| martyr | – | – | – | – | 58.1% of 31 | – | 7 (−0.07) / 5 (+1.16) | – |
| psychologist | 90.0% / 45.7% (10) | – | – | – | 32.0% of 25 | – | 29 (−0.08) / 0 | 6 (−0.06) / 0 |
| nightwatch | 100.0% / 36.5% (13) | – | – | – | 6.2% of 16 | 0.0% of 9 | 3 (−0.06) / 1 (+0.33) | 0 / 1 (+0.06) |
| registrar | – | – | – | – | – | 100.0% of 1 | 21 (−0.07) / 0 | 11 (−0.07) / 0 |
| sighting | 80.0% / 34.2% (5) | – | – | – | 18.2% of 11 | – | 0 / 15 (+0.08) | 0 / 2 (+0.08) |
| executor | – | – | – | – | – | – | 11 (−0.07) / 0 | – |
| augur | – | – | – | – | 0.0% of 1 | 0.0% of 3 | 0 / 0 | 0 / 0 |
| sexton | – | – | – | – | – | – | 1 (−0.06) / 0 | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibix5+lamplighter+nightwatchx2+sightingx7 | 18 | 1.51 | 2.98 | – | – | – | – | – | 2 |
| item:alibix4+lamplighter+nightwatchx2+sightingx4 | 36 | 1.48 | 3.38 | – | – | −0.70 (4) | – | – | 0 |
| core:chronicler+claimx2+gravedigger+rumormonger+seerx3 | 18 | 1.29 | 3.00 | +1.51 (4) | – | – | 100.0% | 66.7% | 4 |
| item:alibi+lamplighterx3+nightwatchx3+refusal+sightingx3 | 26 | 1.27 | 5.77 | – | – | −1.23 (3) | – | – | 6 |
| item:alibi+refusal+sightingx7+tracex2 | 18 | 1.23 | 3.18 | – | – | – | – | – | 6 |
| item:alibi+lamplighterx4+nightwatchx4+refusal+sightingx4 | 27 | 1.20 | 4.34 | – | – | −1.00 (3) | – | – | 9 |
| item:alibix2+lamplighterx2+nightwatchx2+sightingx3 | 18 | 1.14 | 3.25 | – | +0.47 (1) | −0.91 (1) | 0.0% | 0.0% | 2 |
| item:alibi+nightwatchx2+refusal+sightingx6+trace | 16 | 1.12 | 3.58 | – | – | – | – | – | 5 |
| item:dowserx4 | 188 | 1.06 | 3.82 | +2.01 (7) | +0.63 (10) | −1.72 (10) | 41.2% | 22.1% | 103 |
| item:alibix4+lamplighter+sightingx12+trace | 25 | 1.06 | 3.12 | – | – | – | – | – | 0 |
| item:alibi+lamplighterx2+nightwatchx3+sightingx5+tracex2 | 18 | 1.04 | 2.79 | – | – | −0.47 (4) | – | – | 0 |
| item:alibix3+nightwatchx2+refusal+sightingx2+trace | 18 | 1.04 | 3.13 | +2.00 (1) | – | −0.31 (2) | 100.0% | 50.0% | 2 |
| item:alibix2+coverage+nightwatchx2+sightingx2 | 18 | 1.02 | 4.67 | – | – | −0.69 (6) | – | – | 0 |
| item:alibix2+coverage+nightwatchx2+sightingx4+trace | 18 | 1.02 | 4.35 | +0.42 (2) | +0.18 (2) | −0.44 (2) | 50.0% | 45.0% | 2 |
| item:alibix2+lamplighterx3+sightingx10+trace | 17 | 0.98 | 3.83 | – | +0.11 (1) | – | 0.0% | 0.0% | 4 |
| item:alibix3+lamplighter+nightwatchx3+sightingx4+tracex2 | 15 | 0.98 | 2.55 | – | – | – | – | – | 4 |
| item:alibix2+nightwatch+refusalx3+sightingx8+tracex2 | 17 | 0.95 | 2.81 | – | – | – | – | – | 2 |
| item:alibix4+lamplighterx3+refusal+sightingx8+trace | 17 | 0.92 | 2.72 | +0.57 (1) | – | −0.29 (1) | 100.0% | 33.3% | 4 |
| item:alibi+nightwatchx2+refusal+sightingx4+trace | 18 | 0.88 | 3.19 | – | – | – | – | – | 7 |
| item:alibix2+nightwatchx3+sightingx5 | 18 | 0.88 | 3.80 | – | – | −0.14 (2) | – | – | 4 |
| item:alibi+nightwatchx2+refusal+sightingx2+trace | 18 | 0.87 | 3.49 | +0.88 (2) | – | −0.20 (2) | 100.0% | 40.0% | 2 |
| item:alibix5+sightingx9+trace | 18 | 0.83 | 2.02 | – | – | −0.55 (1) | – | – | 5 |
| item:alibix2+lamplighterx2+nightwatchx2+refusal+sightingx5+trace | 25 | 0.83 | 1.91 | – | – | −0.68 (3) | – | – | 6 |
| item:alibix3+lamplighter+sightingx8+trace | 17 | 0.82 | 2.10 | – | +0.58 (1) | – | 0.0% | 0.0% | 0 |
| item:alibix2+nightwatch+refusal+sightingx4+tracex2 | 26 | 0.82 | 4.02 | – | – | −0.45 (3) | – | – | 3 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:archivist+registrar+surveyor | 15 | 0.33 | 1.09 | – | – | – | – | – | 0 |
| npc:archivist+chronicler+clerk+dowserx4+gravediggerx2+refusal+rumormonger | 17 | 0.25 | 0.60 | – | +0.20 (4) | – | 0.0% | 0.0% | 2 |
| npc:dowserx2+rumormonger | 37 | 0.23 | 1.28 | +0.25 (3) | +0.24 (7) | – | 30.0% | 27.5% | 17 |
| npc:archivist+chronicler+gravedigger+rumormonger | 33 | 0.21 | 0.84 | – | +0.17 (3) | −0.16 (3) | 0.0% | 11.1% | 11 |
| npc:confessor+dowser | 18 | 0.21 | 0.56 | +0.12 (1) | +0.42 (2) | −0.06 (1) | 33.3% | 25.0% | 3 |
| npc:chronicler+confessor+dowser+magistrate+seerx2 | 25 | 0.19 | 0.50 | – | +0.06 (1) | – | 0.0% | 0.0% | 7 |
| npc:nightwatch+seerx2 | 18 | 0.17 | 0.32 | +0.25 (3) | – | – | 100.0% | 50.0% | 7 |
| player:alibi+contextx2+sighting+trace | 17 | 0.16 | 0.19 | – | – | – | – | – | 0 |
| player:contextx8+sighting+trace | 11 | 0.16 | 0.18 | – | – | – | – | – | 11 |
| npc:dowserx2+surveyor | 21 | 0.16 | 0.82 | +0.07 (1) | +0.14 (3) | −0.12 (6) | 25.0% | 60.0% | 3 |
| npc:archivist+rumormonger+surveyor | 19 | 0.15 | 0.49 | +0.20 (4) | +0.09 (3) | −0.16 (3) | 57.1% | 51.4% | 2 |
| player:contextx4+coverage+refusal+trace | 14 | 0.15 | 0.24 | – | – | – | – | – | 0 |
| npc:gravedigger+registrar | 13 | 0.15 | 0.56 | +0.11 (1) | +0.06 (1) | −0.05 (1) | 50.0% | 75.0% | 4 |
| player:clerk+refusal+sighting | 10 | 0.15 | 0.34 | – | – | – | – | – | 1 |
| npc:archivist+registrar | 41 | 0.15 | 0.68 | +0.10 (5) | +0.26 (1) | −0.07 (8) | 83.3% | 39.7% | 6 |
| npc:chronicler+dowserx3+evening+registrarx2+rumormonger | 14 | 0.15 | 0.26 | +0.14 (1) | +0.20 (1) | −0.10 (3) | 50.0% | 83.3% | 6 |
| npc:confessorx2+registrar | 13 | 0.14 | 0.31 | – | +0.20 (3) | −0.09 (2) | 0.0% | 21.7% | 3 |
| npc:clerk+psychologist+trace | 19 | 0.14 | 0.41 | +0.17 (3) | +0.06 (1) | −0.19 (5) | 75.0% | 62.5% | 3 |
| player:contextx3+refusal+sighting+trace | 16 | 0.14 | 0.17 | – | – | – | – | – | 0 |
| player:contextx5+dowser+location+registrar+trace | 15 | 0.14 | 0.38 | +0.05 (1) | +0.06 (2) | – | 33.3% | 25.0% | 4 |
| npc:archivist+surveyor | 38 | 0.14 | 0.78 | +0.07 (1) | +0.18 (16) | −0.10 (6) | 5.9% | 17.4% | 6 |
| npc:confessor+dowser+psychologist+trace | 16 | 0.13 | 0.39 | – | +0.15 (2) | −0.10 (2) | 0.0% | 41.7% | 6 |
| player:contextx4+sighting+trace | 17 | 0.13 | 0.17 | – | – | – | – | – | 17 |
| npc:dowserx3+magistratex2 | 13 | 0.13 | 0.37 | – | +0.16 (4) | – | 0.0% | 20.0% | 3 |
| npc:archivist+context+dowserx3+trace | 13 | 0.12 | 0.39 | +0.10 (1) | +0.06 (3) | – | 25.0% | 20.0% | 2 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 1 — seeds 100001 (timeout)
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 341.6 | 773.2 | 1020.2 |

Slowest seeds: 100012 (10 NPCs bot, 1020 s), 100014 (10 NPCs bot, 899 s), 100003 (10 NPCs bot, 846 s), 100002 (10 NPCs bot, 792 s), 100009 (10 NPCs bot, 782 s), 100016 (10 NPCs bot, 773 s), 100004 (10 NPCs bot, 711 s), 100013 (10 NPCs bot, 608 s), 100011 (10 NPCs bot, 566 s), 100019 (10 NPCs bot, 549 s), 100010 (10 NPCs bot, 524 s), 100033 (10 NPCs bot, 510 s), 100039 (10 NPCs bot, 445 s), 100024 (10 NPCs bot, 427 s), 100007 (10 NPCs bot, 419 s), 100049 (10 NPCs bot, 393 s), 100021 (10 NPCs bot, 384 s), 100035 (10 NPCs bot, 373 s), 100047 (10 NPCs bot, 367 s), 100023 (10 NPCs bot, 367 s)

