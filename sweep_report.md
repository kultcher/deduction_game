# Balance sweep report

Records: 95 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `407f13311b`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, passive | 95 | 35.8% (26.9%–45.8%) | 4.74 | 1.28 | 1.25 | 2.87 | 0.0% | 0.18 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, passive | 10.74 | 9.5% | 35.4% | 4.84 | 22.8% | 22.3% | 19.4% |

### End reasons and solvability

**10 NPCs, passive** (n=95)

- No good soul remains.: 38 (40.0%)
- The Demon's host was executed.: 34 (35.8%)
- Only two townsfolk remain and the Demon still walks among them.: 23 (24.2%)
- Demon evidence on the board: 75.8% of games; good win rate 36.1% of 72
- Demon evidence reachable: 100.0% of games; good win rate 35.8% of 95
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, passive

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 35 | 48.6% | 60 | 28.3% | +20.2 (+0.1 to +40.3) **\*** |
| archivist | 42 | 45.2% | 53 | 28.3% | +16.9 (-2.4 to +36.3) |
| clerk | 58 | 31.0% | 37 | 43.2% | -12.2 (-32.1 to +7.7) |
| rumormonger | 62 | 33.9% | 33 | 39.4% | -5.5 (-25.9 to +14.9) |
| dowser | 47 | 38.3% | 48 | 33.3% | +5.0 (-14.3 to +24.2) |
| registrar | 46 | 34.8% | 49 | 36.7% | -2.0 (-21.2 to +17.3) |
| surveyor | 52 | 36.5% | 43 | 34.9% | +1.7 (-17.7 to +21.0) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling | 43 | 46.5% | 52 | 26.9% | +19.6 (+0.4 to +38.8) **\*** |
| revenant | 50 | 32.0% | 45 | 40.0% | -8.0 (-27.3 to +11.3) |
| scion | 41 | 31.7% | 54 | 38.9% | -7.2 (-26.5 to +12.1) |
| poisoner | 56 | 33.9% | 39 | 38.5% | -4.5 (-24.2 to +15.1) |

_One demon type in every game: no demon comparison._

**Secrets**

_Not enough games._

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 3 night-walkers | 43 | 30.2% | 52 | 40.4% | -10.2 (-29.3 to +9.0) |
| 4 night-walkers | 36 | 36.1% | 59 | 35.6% | +0.5 (-19.4 to +20.4) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 62 | 3.8 | 4.8% | 21.0% | 96.8% |
| clerk | 58 | 3.5 | 17.2% | 25.9% | 94.8% |
| surveyor | 52 | 3.6 | 9.6% | 28.8% | 98.1% |
| dowser | 47 | 2.1 | 59.6% | 14.9% | 95.7% |
| registrar | 46 | 2.9 | 28.3% | 19.6% | 91.3% |
| archivist | 42 | 3.8 | 2.4% | 23.8% | 97.6% |
| nightwatch | 35 | 2.2 | 54.3% | 5.7% | 88.6% |
| medium | 29 | 2.4 | 37.9% | 13.8% | 82.8% |
| lamplighter | 28 | 2.7 | 39.3% | 10.7% | 96.4% |
| gravedigger | 25 | 2.6 | 40.0% | 4.0% | 80.0% |
| monitor | 25 | 2.5 | 40.0% | 0.0% | 84.0% |
| warden | 24 | 2.8 | 29.2% | 16.7% | 95.8% |
| sexton | 23 | 3.5 | 13.0% | 26.1% | 91.3% |
| seer | 23 | 2.4 | 47.8% | 4.3% | 82.6% |
| confessor | 22 | 2.3 | 50.0% | 18.2% | 90.9% |
| martyr | 21 | 3.3 | 4.8% | 14.3% | 90.5% |
| augur | 20 | 2.4 | 30.0% | 15.0% | 80.0% |
| veteran | 20 | 5.5 | 0.0% | 35.0% | 100.0% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 28 | 19 | 0.0% | 28.6% |
| archivist | 24 | 6 | 0.0% | 33.3% |
| surveyor | 18 | 2 | 16.7% | 33.3% |
| rumormonger | 17 | 3 | 0.0% | 64.7% |
| gravedigger | 17 | 5 | 0.0% | 41.2% |
| nightwatch | 16 | 5 | 0.0% | 18.8% |
| clerk | 16 | 2 | 6.2% | 43.8% |
| augur | 15 | 2 | 0.0% | 60.0% |
| magistrate | 15 | 4 | 0.0% | 33.3% |
| executor | 14 | 3 | 0.0% | 28.6% |
| registrar | 14 | 3 | 0.0% | 50.0% |
| lamplighter | 13 | 9 | 0.0% | 69.2% |
| warden | 13 | 12 | 0.0% | 53.8% |
| psychologist | 11 | 2 | 0.0% | 54.5% |
| dowser | 11 | 4 | 9.1% | 27.3% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|

## Watch list (Michael, Dec 13)

The items under "Watch in the next sweeps" in docs/balance_sweep.md, with the reference figure where there is one. Claim worth is the public record's (Evil.public_claim_value), the Warden kept apart. Records from before the watch are skipped.

### 10 NPCs, passive (n=95)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 2 | 0.0% | – |
| One kill night survived | 39 | 51.3% | 36% |
| Two or more | 13 | 46.2% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 149 | 97 | 65.1% | 65% |
| Mid claim (worth 3) | 211 | 89 | 42.2% | 41% |
| Low claim (worth 2) | 97 | 37 | 38.1% | – |
| Claim worth nothing now (spent, Martyr, ...) | 640 | 101 | 15.8% | – |
| The Warden | 33 | 14 | 42.4% | 22% |
| Never claimed | 622 | 49 | 7.9% | 8% |

- Strong good claimants hanged: 17 of 131 (13.0%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 1.28 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 46, Minion 63, both 0, neither 13 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.47 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.51 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 10.
- Readings about others doubted: 0.54 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 20.29 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.16 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 44 of 62 (71.0%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, passive (n=95 games, 3758 good votes)

- Yes: 1542 (41.0%). Close: 339 (9.0%). Pivotal: 660 (17.6%); close and pivotal: 67 (1.8%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 1534 | 345 |
| shared_execution_priority | 278 | 43 |
| town_pressure | 278 | 58 |
| prefers_block | 106 | 20 |
| player_votes_no | 85 | 28 |
| self_nomination | 69 | 3 |
| revenant_curse | 19 | 1 |
| trusts_nominee | 10 | 4 |
| ill_omened_cost | 7 | 3 |
| gravedigger_wants_hanging | 6 | 1 |
| resentment | 2 | 0 |

## Marked watch

- Games with Marked dealt: 28; with an evil Marked claim: 12.
- (a) The real holder was never hanged: 11 of 12 games with an evil Marked claim; 25 of 28 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 1 | +0.015 | 0 | 1 | 1 |
| Minion | 0 | — | 0 | 0 | 0 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (95 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| warden | 1 | 0.51 | 0.51 | – | – | – | – | – | 0 |
| dowser | 2437 | 0.44 | 2.67 | +0.53 (374) | +0.33 (450) | −0.34 (377) | 45.4% | 37.8% | 347 |
| veteran | 89 | 0.38 | 0.92 | +0.55 (5) | +0.58 (11) | −0.29 (17) | 31.2% | 57.5% | 44 |
| monitor | 851 | 0.38 | 4.32 | +0.39 (88) | +0.24 (181) | −0.23 (119) | 32.7% | 34.1% | 182 |
| gravedigger | 791 | 0.33 | 4.44 | +0.22 (69) | +0.20 (75) | −0.23 (88) | 47.9% | 47.4% | 358 |
| rumormonger | 11299 | 0.30 | 4.20 | +0.17 (2615) | +0.17 (3363) | −0.49 (488) | 43.7% | 40.1% | 2455 |
| martyr | 337 | 0.30 | 2.70 | – | – | −0.20 (64) | – | – | 129 |
| archivist | 8302 | 0.30 | 3.07 | +0.66 (379) | +0.59 (791) | −0.19 (1819) | 32.4% | 35.5% | 2040 |
| chronicler | 1139 | 0.29 | 3.89 | +0.31 (157) | +0.26 (124) | −0.21 (113) | 55.9% | 48.8% | 458 |
| confessor | 1925 | 0.26 | 3.19 | +0.18 (311) | +0.16 (683) | −0.57 (135) | 31.3% | 33.0% | 394 |
| surveyor | 7576 | 0.25 | 5.16 | +0.24 (1102) | +0.24 (1394) | −0.21 (977) | 44.2% | 39.1% | 1761 |
| magistrate | 886 | 0.21 | 2.59 | +0.21 (77) | +0.17 (152) | −0.27 (116) | 33.6% | 38.8% | 276 |
| augur | 122 | 0.20 | 1.45 | +0.33 (15) | +0.16 (12) | −0.14 (9) | 55.6% | 51.4% | 54 |
| secret_claim | 1975 | 0.19 | 5.64 | +0.05 (2) | – | −0.12 (388) | 100.0% | 100.0% | 712 |
| psychologist | 220 | 0.17 | 2.72 | +0.37 (6) | +0.18 (2) | −0.16 (16) | 75.0% | 64.6% | 52 |
| claim | 1437 | 0.16 | 5.16 | – | – | −0.15 (61) | – | – | 126 |
| executor | 240 | 0.16 | 2.41 | – | – | −0.22 (8) | – | – | 26 |
| sighting | 239 | 0.16 | 3.15 | +0.21 (13) | +0.15 (10) | −0.12 (33) | 56.5% | 38.1% | 25 |
| nightwatch | 113 | 0.15 | 0.83 | +0.24 (7) | +0.21 (12) | −0.12 (20) | 36.8% | 34.5% | 2 |
| seer | 700 | 0.13 | 0.89 | +0.09 (59) | +0.15 (171) | −0.09 (129) | 25.7% | 38.2% | 98 |
| clerk | 6269 | 0.13 | 4.95 | +0.09 (1267) | +0.08 (1880) | −0.25 (308) | 40.3% | 36.2% | 952 |
| registrar | 147 | 0.11 | 1.38 | +0.22 (4) | +0.22 (6) | −1.23 (1) | 40.0% | 41.7% | 3 |
| sexton | 14 | 0.08 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| warden | 1 | 0.51 | 0.51 | – | – | – | – | – | 0 |
| dowser | 1308 | 0.45 | 2.67 | +0.51 (214) | +0.34 (257) | −0.32 (183) | 45.4% | 36.7% | 185 |
| veteran | 53 | 0.35 | 0.92 | +0.54 (4) | +0.57 (4) | −0.24 (9) | 50.0% | 79.2% | 34 |
| gravedigger | 590 | 0.33 | 4.44 | +0.22 (57) | +0.20 (68) | −0.26 (48) | 45.6% | 45.0% | 279 |
| monitor | 669 | 0.32 | 4.32 | +0.26 (79) | +0.20 (163) | −0.21 (85) | 32.6% | 33.3% | 146 |
| chronicler | 648 | 0.32 | 3.89 | +0.33 (77) | +0.29 (54) | −0.20 (68) | 58.8% | 51.9% | 292 |
| rumormonger | 4131 | 0.31 | 4.20 | +0.17 (840) | +0.16 (982) | −0.44 (187) | 46.1% | 43.8% | 1298 |
| martyr | 162 | 0.30 | 2.52 | – | – | −0.20 (26) | – | – | 74 |
| archivist | 3425 | 0.29 | 3.00 | +0.66 (146) | +0.55 (273) | −0.18 (668) | 34.8% | 36.7% | 1160 |
| surveyor | 2871 | 0.27 | 5.16 | +0.25 (393) | +0.24 (447) | −0.25 (334) | 46.8% | 41.7% | 915 |
| confessor | 1343 | 0.26 | 3.19 | +0.18 (208) | +0.16 (469) | −0.58 (101) | 30.7% | 33.0% | 284 |
| augur | 74 | 0.22 | 1.45 | +0.39 (10) | +0.09 (6) | −0.16 (5) | 62.5% | 59.3% | 37 |
| secret_claim | 977 | 0.21 | 5.64 | +0.05 (2) | – | −0.13 (173) | 100.0% | 100.0% | 430 |
| psychologist | 142 | 0.20 | 2.72 | +0.41 (3) | +0.18 (2) | −0.16 (14) | 60.0% | 63.3% | 38 |
| magistrate | 672 | 0.20 | 2.59 | +0.20 (51) | +0.18 (121) | −0.27 (80) | 29.7% | 35.8% | 227 |
| executor | 145 | 0.19 | 2.41 | – | – | −0.22 (8) | – | – | 22 |
| claim | 666 | 0.18 | 5.16 | – | – | −0.17 (40) | – | – | 94 |
| sighting | 233 | 0.16 | 3.15 | +0.21 (13) | +0.15 (10) | −0.12 (33) | 56.5% | 38.1% | 24 |
| nightwatch | 107 | 0.15 | 0.83 | +0.24 (7) | +0.20 (11) | −0.12 (19) | 38.9% | 34.3% | 2 |
| clerk | 2182 | 0.15 | 4.95 | +0.10 (392) | +0.09 (578) | −0.27 (112) | 40.4% | 37.5% | 453 |
| registrar | 92 | 0.13 | 1.38 | +0.22 (4) | +0.22 (6) | −1.23 (1) | 40.0% | 41.7% | 3 |
| seer | 433 | 0.13 | 0.86 | +0.10 (34) | +0.15 (97) | −0.09 (83) | 26.0% | 38.1% | 61 |
| sexton | 10 | 0.08 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 49.6% / 46.5% (1487) | – | 30.7% / 31.6% (335) | – | 28.4% of 380 | 33.3% of 237 | 249 (−0.79) / 51 (+0.36) | 51 (−0.41) / 43 (+1.07) |
| archivist | 52.8% / 40.3% (271) | 0.0% / 48.2% (4) | 2.1% / 29.7% (144) | – | 37.5% of 1036 | 42.0% of 629 | 71 (−0.15) / 18 (+0.55) | 46 (−0.07) / 19 (+0.28) |
| surveyor | 52.3% / 43.8% (656) | 0.0% / 38.8% (4) | 27.8% / 33.9% (180) | – | 34.8% of 653 | 40.1% of 222 | 142 (−0.07) / 2 (+0.63) | 51 (−0.07) / 11 (+1.52) |
| clerk | 46.4% / 40.3% (720) | 28.6% / 45.8% (21) | 22.7% / 28.1% (229) | – | 19.5% of 267 | 47.7% of 107 | 245 (−0.08) / 29 (+0.30) | 74 (−0.08) / 16 (+0.62) |
| confessor | 45.8% / 37.7% (168) | 32.4% / 41.8% (37) | 25.2% / 30.7% (472) | – | 27.0% of 115 | 51.2% of 125 | 26 (−0.18) / 11 (+0.36) | 84 (−0.14) / 10 (+0.52) |
| dowser | 52.4% / 40.3% (340) | 41.2% / 41.2% (17) | 25.4% / 25.2% (114) | – | 30.6% of 471 | 25.0% of 64 | 38 (−0.07) / 1 (+0.11) | 6 (−0.07) / 1 (+0.48) |
| secret_claim | – | – | 100.0% / 100.0% (2) | – | 55.1% of 78 | 37.4% of 348 | 0 / 28 (+0.64) | 0 / 91 (+0.87) |
| magistrate | 40.9% / 43.9% (66) | – | 22.6% / 30.8% (106) | – | 41.0% of 105 | 33.3% of 111 | 18 (−0.06) / 2 (+0.39) | 35 (−0.07) / 2 (+0.50) |
| monitor | 36.7% / 37.3% (169) | 0.0% / 38.5% (5) | 25.0% / 23.2% (68) | – | 47.8% of 134 | 31.1% of 45 | 49 (−0.84) / 13 (+0.28) | 9 (−0.29) / 14 (+1.83) |
| claim | – | – | – | – | 70.7% of 41 | 23.4% of 47 | 2 (−0.08) / 331 (+0.15) | 6 (−0.08) / 145 (+0.30) |
| chronicler | 63.9% / 55.4% (97) | – | 44.1% / 42.1% (34) | – | 37.9% of 95 | 47.1% of 68 | 35 (−0.58) / 0 | 14 (−0.37) / 13 (+0.84) |
| gravedigger | 50.8% / 50.8% (63) | – | 40.3% / 39.1% (62) | – | 47.5% of 61 | 28.8% of 66 | 20 (−0.07) / 4 (+2.55) | 27 (−0.10) / 8 (+1.21) |
| seer | 28.1% / 38.8% (121) | 0.0% / 35.2% (5) | 0.0% / 25.0% (5) | – | 40.8% of 174 | 31.6% of 19 | 15 (−0.20) / 16 (+0.13) | 0 / 2 (+0.27) |
| sighting | 61.9% / 39.3% (21) | – | 0.0% / 25.0% (2) | – | 27.4% of 84 | 25.0% of 40 | 0 / 37 (+0.12) | 1 (−0.14) / 24 (+0.34) |
| martyr | – | – | – | – | 35.6% of 73 | – | 0 / 15 (+0.48) | – |
| executor | – | – | – | – | 47.1% of 17 | – | 67 (−0.08) / 0 | 39 (−0.08) / 0 |
| psychologist | 100.0% / 72.2% (3) | – | 0.0% / 50.0% (2) | – | 40.6% of 32 | 33.3% of 3 | 11 (−0.15) / 4 (+0.69) | 45 (−0.08) / 4 (+0.18) |
| nightwatch | 41.2% / 33.8% (17) | 0.0% / 42.9% (1) | – | – | 25.4% of 63 | 0.0% of 10 | 0 / 4 (+0.34) | 0 / 3 (+0.05) |
| registrar | 40.0% / 33.3% (5) | 40.0% / 50.0% (5) | – | – | 0.0% of 5 | – | 47 (−0.08) / 0 | 24 (−0.08) / 0 |
| augur | 42.9% / 48.8% (7) | – | 77.8% / 67.4% (9) | – | 50.0% of 2 | 40.0% of 10 | 1 (−1.43) / 1 (+0.23) | 4 (−0.29) / 3 (+0.37) |
| veteran | 50.0% / 79.2% (8) | – | – | – | 100.0% of 9 | – | 2 (−0.91) / 0 | – |
| sexton | – | – | – | – | – | – | 10 (−0.08) / 0 | – |
| warden | – | – | – | – | – | – | 1 (−0.51) / 0 | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| core:chronicler+claim+clerk+confessorx2+dowserx2+executorx2+registrarx2+rumormonger+surveyor | 27 | 2.76 | 4.10 | +2.58 (2) | – | – | 100.0% | 100.0% | 4 |
| item:alibix7+nightwatchx3+sightingx10 | 18 | 1.59 | 2.61 | – | – | – | – | – | 4 |
| item:alibix4+nightwatchx2+sightingx4 | 17 | 1.54 | 2.76 | +1.98 (2) | – | −1.69 (1) | 100.0% | 33.3% | 1 |
| item:alibix3+nightwatchx4+sightingx4 | 18 | 1.50 | 4.30 | – | – | −0.86 (2) | – | – | 4 |
| item:alibix3+lamplighterx3+nightwatchx3+sightingx9 | 26 | 1.48 | 4.82 | +1.47 (1) | – | −0.78 (4) | 100.0% | 50.0% | 0 |
| core:chronicler+dowserx3+rumormonger | 26 | 1.45 | 3.71 | +1.95 (5) | – | – | 100.0% | 46.7% | 9 |
| item:alibix4+lamplighterx3+nightwatchx3+sightingx5 | 18 | 1.44 | 4.13 | – | – | – | – | – | 6 |
| item:alibix6+nightwatchx2+sightingx6 | 18 | 1.42 | 2.80 | – | – | −1.97 (2) | – | – | 0 |
| item:alibix5+nightwatchx2+sightingx10 | 18 | 1.40 | 2.89 | +2.72 (2) | – | – | 100.0% | 50.0% | 2 |
| item:alibix5+nightwatchx3+sightingx5 | 45 | 1.31 | 3.43 | – | – | −0.88 (5) | – | – | 6 |
| item:dowserx5 | 42 | 1.31 | 3.61 | – | +0.27 (1) | −1.14 (7) | 0.0% | 66.7% | 27 |
| item:alibix5+nightwatchx2+sightingx7 | 18 | 1.30 | 2.64 | +2.61 (2) | – | – | 100.0% | 100.0% | 2 |
| item:alibix5+nightwatchx3+sightingx8 | 18 | 1.30 | 2.73 | – | – | – | – | – | 4 |
| item:alibix3+nightwatchx2+sightingx4 | 24 | 1.26 | 5.42 | +2.83 (2) | – | −0.93 (2) | 100.0% | 45.0% | 3 |
| item:alibix6+nightwatchx2+sighting | 14 | 1.26 | 3.72 | – | – | −0.61 (1) | – | – | 3 |
| item:alibix3+lamplighterx3+nightwatchx2+sightingx3 | 16 | 1.25 | 3.55 | – | – | −0.25 (1) | – | – | 2 |
| core:alibix2+chronicler+dowserx2+lamplighterx2+nightwatchx2+rumormonger+sightingx8+surveyor | 16 | 1.24 | 3.33 | +0.58 (1) | – | – | 100.0% | 100.0% | 3 |
| item:lamplighterx2+nightwatchx3+sightingx8 | 18 | 1.23 | 4.97 | +0.05 (1) | – | −0.08 (1) | 100.0% | 50.0% | 0 |
| item:alibix2+lamplighterx2+nightwatchx2+sightingx2 | 16 | 1.23 | 5.07 | +0.64 (1) | – | −0.47 (3) | 100.0% | 40.0% | 2 |
| core:alibix2+claim+clerk+dowserx5+gravedigger+monitorx2+registrarx2+sightingx6 | 17 | 1.22 | 2.43 | – | – | −0.52 (2) | – | – | 4 |
| item:alibix6+nightwatchx3+sightingx9 | 18 | 1.11 | 2.52 | – | – | – | – | – | 3 |
| item:alibix4+nightwatchx3+sightingx4 | 36 | 1.10 | 5.11 | – | – | −0.74 (4) | – | – | 9 |
| item:alibix4+nightwatchx2+sighting | 34 | 1.10 | 3.44 | +0.68 (2) | – | −0.92 (4) | 100.0% | 40.0% | 4 |
| item:alibix3+nightwatchx3+sightingx6 | 18 | 1.10 | 2.76 | – | – | −0.17 (1) | – | – | 4 |
| core:alibix2+claim+clerk+monitor+nightwatchx3+psychologistx2+rumormonger+seerx3+sightingx3+surveyor | 18 | 1.10 | 2.17 | – | – | – | – | – | 2 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:dowser+rumormonger | 25 | 0.40 | 2.16 | +0.85 (5) | – | – | 100.0% | 50.0% | 11 |
| npc:magistrate+registrar+rumormonger | 27 | 0.37 | 1.58 | – | – | −0.18 (4) | – | – | 10 |
| npc:archivist+augur+dowser | 16 | 0.35 | 1.23 | – | +0.05 (1) | −0.10 (2) | 0.0% | 50.0% | 4 |
| npc:augurx2+claim+registrar | 19 | 0.35 | 1.89 | – | – | −0.18 (4) | – | – | 7 |
| npc:confessor+dowser+lamplighterx3+registrarx3+rumormonger | 20 | 0.33 | 1.91 | – | +1.05 (4) | – | 0.0% | 0.0% | 6 |
| npc:dowserx3+registrar | 16 | 0.32 | 1.62 | +0.16 (2) | +0.13 (1) | −0.23 (2) | 66.7% | 50.0% | 6 |
| npc:executor+surveyor | 10 | 0.32 | 1.53 | – | – | −0.51 (1) | – | – | 2 |
| npc:confessor+rumormonger | 15 | 0.32 | 1.58 | +1.11 (2) | – | −0.08 (1) | 100.0% | 100.0% | 8 |
| npc:confessorx2+rumormonger | 12 | 0.31 | 1.58 | +0.13 (1) | +0.06 (1) | −0.61 (1) | 50.0% | 50.0% | 5 |
| npc:chronicler+dowserx2+registrarx2 | 17 | 0.31 | 0.66 | +0.61 (1) | – | −0.11 (2) | 100.0% | 50.0% | 5 |
| npc:clerk+dowserx2+registrar+rumormonger+surveyor | 48 | 0.31 | 1.39 | +0.10 (3) | +0.09 (3) | – | 50.0% | 31.9% | 8 |
| npc:claim+dowser | 21 | 0.31 | 1.79 | – | +0.15 (3) | −0.12 (4) | 0.0% | 30.2% | 2 |
| npc:archivist+registrarx2+rumormonger+surveyor | 42 | 0.30 | 1.90 | +0.07 (2) | +0.19 (4) | −0.14 (1) | 33.3% | 16.7% | 11 |
| npc:archivist+nightwatchx2 | 41 | 0.29 | 1.29 | +0.12 (3) | +0.07 (4) | −0.18 (5) | 42.9% | 37.1% | 14 |
| npc:alibi+magistratex2+registrar+rumormonger+sighting+surveyor | 37 | 0.29 | 1.49 | – | – | −0.05 (1) | – | – | 12 |
| npc:archivist+clerk+registrar | 59 | 0.26 | 1.98 | – | +0.14 (7) | −0.18 (6) | 0.0% | 28.6% | 15 |
| npc:dowser+rumormonger+sighting | 49 | 0.26 | 1.24 | +0.05 (1) | +0.11 (4) | −0.16 (14) | 20.0% | 42.7% | 8 |
| npc:augurx2+confessorx2 | 15 | 0.25 | 1.33 | – | – | −0.22 (1) | – | – | 8 |
| npc:archivist+claim+clerk+registrar | 15 | 0.24 | 1.14 | – | – | −0.05 (3) | – | – | 2 |
| npc:archivist+clerk+dowserx2+rumormonger | 17 | 0.24 | 0.57 | +0.34 (3) | +0.05 (1) | – | 75.0% | 62.5% | 6 |
| npc:dowser+magistrate+nightwatch+seer | 20 | 0.23 | 1.33 | +0.26 (1) | +0.20 (2) | −0.10 (1) | 33.3% | 40.0% | 3 |
| npc:confessor+dowser+rumormonger | 13 | 0.23 | 0.86 | +0.47 (4) | – | −0.12 (2) | 100.0% | 60.0% | 1 |
| npc:archivist+augur+rumormonger+surveyor | 39 | 0.22 | 1.04 | +0.20 (6) | +0.09 (3) | – | 66.7% | 59.3% | 14 |
| npc:confessorx2+dowserx2+gravedigger | 34 | 0.22 | 0.74 | – | +0.36 (7) | – | 0.0% | 0.0% | 16 |
| npc:clerk+dowserx2+rumormonger | 13 | 0.21 | 0.77 | +0.34 (5) | – | – | 100.0% | 63.0% | 1 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: 10 NPCs, passive: 156 (first 100019, 100020, 100021, 100022, 100023, 100024, 100025, 100026, 100027, 100028)
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, passive | 126.3 | 263.4 | 636.7 |

Slowest seeds: 100162 (10 NPCs passive, 637 s), 100078 (10 NPCs passive, 636 s), 100012 (10 NPCs passive, 463 s), 100007 (10 NPCs passive, 403 s), 100001 (10 NPCs passive, 392 s), 100000 (10 NPCs passive, 322 s), 100232 (10 NPCs passive, 306 s), 100085 (10 NPCs passive, 298 s), 100154 (10 NPCs passive, 284 s), 100156 (10 NPCs passive, 268 s), 100226 (10 NPCs passive, 263 s), 100230 (10 NPCs passive, 263 s), 100090 (10 NPCs passive, 261 s), 100093 (10 NPCs passive, 259 s), 100231 (10 NPCs passive, 253 s), 100087 (10 NPCs passive, 248 s), 100013 (10 NPCs passive, 230 s), 100015 (10 NPCs passive, 224 s), 100008 (10 NPCs passive, 222 s), 100157 (10 NPCs passive, 220 s)

