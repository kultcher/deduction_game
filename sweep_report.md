# Balance sweep report

Records: 150 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `505ddbb8e3`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 150 | 64.0% (56.1%–71.2%) | 4.34 | 0.88 | 1.85 | 2.49 | 4.0% | 0.14 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 8.61 | 12.3% | 22.1% | 3.61 | 14.6% | 13.6% | 10.8% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=150)

- The Demon's host was executed.: 96 (64.0%)
- Only two townsfolk remain and the Demon still walks among them.: 37 (24.7%)
- No good soul remains.: 17 (11.3%)
- Demon evidence on the board: 98.7% of games; good win rate 63.5% of 148
- Demon evidence reachable: 74.7% of games; good win rate 64.3% of 112
- Neither: 0.7% of games; good win rate 100.0% of 1
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, bot insight 1.0

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| archivist | 88 | 71.6% | 62 | 53.2% | +18.4 (+2.8 to +34.0) **\*** |
| confessor | 47 | 55.3% | 103 | 68.0% | -12.6 (-29.5 to +4.2) |
| clerk | 72 | 58.3% | 78 | 69.2% | -10.9 (-26.2 to +4.4) |
| surveyor | 78 | 59.0% | 72 | 69.4% | -10.5 (-25.7 to +4.8) |
| monitor | 32 | 56.2% | 118 | 66.1% | -9.9 (-29.0 to +9.3) |
| lamplighter | 38 | 71.1% | 112 | 61.6% | +9.4 (-7.6 to +26.4) |
| nightwatch | 47 | 70.2% | 103 | 61.2% | +9.0 (-7.1 to +25.2) |
| seer | 38 | 57.9% | 112 | 66.1% | -8.2 (-26.2 to +9.8) |
| sexton | 31 | 58.1% | 119 | 65.5% | -7.5 (-26.8 to +11.9) |
| warden | 34 | 58.8% | 116 | 65.5% | -6.7 (-25.4 to +12.0) |
| psychologist | 32 | 68.8% | 118 | 62.7% | +6.0 (-12.2 to +24.3) |
| magistrate | 34 | 67.6% | 116 | 62.9% | +4.7 (-13.3 to +22.7) |
| veteran | 33 | 60.6% | 117 | 65.0% | -4.4 (-23.1 to +14.4) |
| augur | 39 | 66.7% | 111 | 63.1% | +3.6 (-13.7 to +20.9) |
| gravedigger | 55 | 65.5% | 95 | 63.2% | +2.3 (-13.6 to +18.2) |
| dowser | 52 | 65.4% | 98 | 63.3% | +2.1 (-14.0 to +18.2) |
| rumormonger | 98 | 63.3% | 52 | 65.4% | -2.1 (-18.2 to +14.0) |
| registrar | 68 | 63.2% | 82 | 64.6% | -1.4 (-16.8 to +14.0) |
| martyr | 38 | 63.2% | 112 | 64.3% | -1.1 (-18.8 to +16.6) |
| medium | 48 | 64.6% | 102 | 63.7% | +0.9 (-15.6 to +17.3) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling | 80 | 70.0% | 70 | 57.1% | +12.9 (-2.5 to +28.2) |
| poisoner | 76 | 60.5% | 74 | 67.6% | -7.0 (-22.4 to +8.3) |
| scion | 65 | 61.5% | 85 | 65.9% | -4.3 (-19.9 to +11.2) |
| revenant | 79 | 63.3% | 71 | 64.8% | -1.5 (-16.9 to +13.9) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| ill_omened | 44 | 72.7% | 106 | 60.4% | +12.3 (-3.8 to +28.5) |
| marked | 39 | 71.8% | 111 | 61.3% | +10.5 (-6.2 to +27.3) |
| unrequited | 38 | 65.8% | 112 | 63.4% | +2.4 (-15.1 to +19.9) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 3 night-walkers | 71 | 60.6% | 79 | 67.1% | -6.5 (-21.9 to +8.9) |
| 4 night-walkers | 50 | 68.0% | 100 | 62.0% | +6.0 (-10.1 to +22.1) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 98 | 3.8 | 6.1% | 15.3% | 99.0% |
| archivist | 88 | 2.9 | 18.2% | 10.2% | 96.6% |
| surveyor | 78 | 3.3 | 10.3% | 20.5% | 96.2% |
| clerk | 72 | 3.1 | 13.9% | 15.3% | 93.1% |
| registrar | 68 | 2.5 | 33.8% | 7.4% | 95.6% |
| gravedigger | 55 | 2.1 | 40.0% | 12.7% | 89.1% |
| dowser | 52 | 2.2 | 53.8% | 11.5% | 88.5% |
| medium | 48 | 2.7 | 27.1% | 10.4% | 89.6% |
| nightwatch | 47 | 1.8 | 66.0% | 4.3% | 83.0% |
| confessor | 47 | 2.3 | 36.2% | 12.8% | 89.4% |
| augur | 39 | 2.3 | 30.8% | 7.7% | 84.6% |
| lamplighter | 38 | 2.5 | 18.4% | 10.5% | 89.5% |
| seer | 38 | 2.4 | 36.8% | 7.9% | 94.7% |
| martyr | 38 | 3.2 | 2.6% | 13.2% | 97.4% |
| magistrate | 34 | 2.4 | 29.4% | 11.8% | 88.2% |
| warden | 34 | 2.6 | 38.2% | 11.8% | 94.1% |
| veteran | 33 | 4.2 | 6.1% | 15.2% | 93.9% |
| monitor | 32 | 3.2 | 9.4% | 6.2% | 93.8% |
| psychologist | 32 | 2.7 | 25.0% | 3.1% | 90.6% |
| sexton | 31 | 2.7 | 22.6% | 25.8% | 83.9% |
| executor | 26 | 3.1 | 19.2% | 7.7% | 92.3% |
| chronicler | 22 | 2.7 | 13.6% | 0.0% | 72.7% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 41 | 22 | 0.0% | 73.2% |
| gravedigger | 34 | 7 | 5.9% | 73.5% |
| lamplighter | 29 | 22 | 0.0% | 69.0% |
| surveyor | 28 | 7 | 3.6% | 57.1% |
| archivist | 28 | 8 | 0.0% | 53.6% |
| registrar | 27 | 9 | 0.0% | 63.0% |
| rumormonger | 26 | 4 | 11.5% | 84.6% |
| dowser | 26 | 7 | 3.8% | 65.4% |
| clerk | 25 | 8 | 0.0% | 56.0% |
| nightwatch | 22 | 9 | 0.0% | 54.5% |
| magistrate | 19 | 8 | 0.0% | 63.2% |
| seer | 18 | 4 | 0.0% | 44.4% |
| augur | 16 | 3 | 0.0% | 43.8% |
| executor | 16 | 4 | 0.0% | 37.5% |
| warden | 16 | 15 | 0.0% | 56.2% |
| psychologist | 14 | 0 | 7.1% | 50.0% |
| chronicler | 14 | 2 | 0.0% | 50.0% |
| medium | 14 | 8 | 7.1% | 78.6% |
| monitor | 13 | 3 | 0.0% | 76.9% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|

## Watch list (Michael, Dec 13)

The items under "Watch in the next sweeps" in docs/balance_sweep.md, with the reference figure where there is one. Claim worth is the public record's (Evil.public_claim_value), the Warden kept apart. Records from before the watch are skipped.

### 10 NPCs, bot insight 1.0 (n=150)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 19 | 10.5% | – |
| One kill night survived | 56 | 48.2% | 36% |
| Two or more | 22 | 54.5% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 204 | 129 | 63.2% | 65% |
| Mid claim (worth 3) | 318 | 128 | 40.3% | 41% |
| Low claim (worth 2) | 131 | 38 | 29.0% | – |
| Claim worth nothing now (spent, Martyr, ...) | 878 | 117 | 13.3% | – |
| The Warden | 46 | 20 | 43.5% | 22% |
| Never claimed | 851 | 61 | 7.2% | 8% |

- Strong good claimants hanged: 20 of 196 (10.2%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.88 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 42, Minion 59, both 0, neither 31 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 187 (0.29 a day across the town; reference about 0.4). Good askers naming evil: 116 of 141 (82.3%) (reference 81%).
- Lookouts kept by the player (bot cells only): 402; saw someone 263; saw the Demon 133.
- Vouches for a claim: 0.31 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.37 a game.
- Vouches caught (someone saw the subject out): 1, in 1 catches; lies about another rebutted at the meeting: 15.
- Readings about others doubted: 0.61 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 27.57 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.08 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 61 of 103 (59.2%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=150 games, 5178 good votes)

- Yes: 2484 (48.0%). Close: 397 (7.7%). Pivotal: 929 (17.9%); close and pivotal: 76 (1.5%).
- After a case about the nominee that day: 2149 votes, 1489 (69.3%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 2354 | 472 |
| shared_execution_priority | 324 | 50 |
| town_pressure | 315 | 66 |
| prefers_block | 194 | 85 |
| player_votes_yes | 146 | 33 |
| self_nomination | 50 | 2 |
| player_votes_no | 38 | 7 |
| revenant_curse | 24 | 7 |
| gravedigger_wants_hanging | 17 | 3 |
| trusts_nominee | 12 | 4 |
| ill_omened_cost | 5 | 1 |
| distrusts_nominator | 3 | 0 |
| resentment | 3 | 1 |

## Marked watch

- Games with Marked dealt: 39; with an evil Marked claim: 11.
- (a) The real holder was never hanged: 10 of 11 games with an evil Marked claim; 33 of 39 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 1 | +0.078 | 1 | 0 | 0 |
| Minion | 0 | — | 0 | 0 | 0 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (150 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| warden | 1 | 0.51 | 0.51 | – | – | – | – | – | 0 |
| dowser | 2252 | 0.47 | 3.97 | +0.57 (364) | +0.34 (447) | −0.34 (247) | 44.9% | 33.6% | 347 |
| gravedigger | 2780 | 0.37 | 4.48 | +0.17 (153) | +0.15 (375) | −0.27 (281) | 29.0% | 28.2% | 1108 |
| veteran | 135 | 0.35 | 1.06 | +0.53 (4) | +0.73 (9) | −0.21 (23) | 30.8% | 58.5% | 70 |
| rumormonger | 16456 | 0.32 | 5.13 | +0.18 (3232) | +0.17 (4973) | −0.49 (813) | 39.4% | 36.8% | 3906 |
| chronicler | 1478 | 0.31 | 3.34 | +0.24 (112) | +0.29 (161) | −0.18 (122) | 41.0% | 37.0% | 666 |
| monitor | 914 | 0.31 | 3.99 | +0.21 (109) | +0.17 (194) | −0.19 (90) | 36.0% | 32.0% | 181 |
| archivist | 15301 | 0.30 | 4.05 | +0.65 (680) | +0.63 (1350) | −0.19 (3065) | 33.5% | 34.7% | 3876 |
| augur | 256 | 0.30 | 2.10 | +0.30 (17) | +0.33 (35) | −0.17 (13) | 32.7% | 28.9% | 119 |
| secret_claim | 6439 | 0.27 | 5.70 | – | – | −0.14 (1239) | – | – | 1918 |
| confessor | 3817 | 0.24 | 3.95 | +0.17 (483) | +0.16 (1183) | −0.45 (338) | 29.0% | 31.6% | 911 |
| martyr | 962 | 0.23 | 2.41 | – | – | −0.15 (206) | – | – | 340 |
| surveyor | 11990 | 0.23 | 3.03 | +0.24 (1454) | +0.22 (2325) | −0.18 (1415) | 38.5% | 35.2% | 2860 |
| magistrate | 1261 | 0.21 | 2.47 | +0.22 (97) | +0.14 (174) | −0.23 (119) | 35.8% | 34.1% | 507 |
| sighting | 159 | 0.18 | 3.15 | +0.13 (9) | +0.29 (7) | −0.14 (27) | 56.2% | 34.1% | 1 |
| psychologist | 639 | 0.18 | 1.24 | +0.25 (27) | +0.24 (18) | −0.13 (49) | 60.0% | 43.8% | 219 |
| nightwatch | 133 | 0.17 | 1.42 | +0.36 (18) | +0.25 (8) | −0.15 (11) | 69.2% | 33.3% | 2 |
| claim | 2047 | 0.16 | 4.90 | – | – | −0.16 (66) | – | – | 175 |
| clerk | 9360 | 0.13 | 2.21 | +0.08 (1545) | +0.08 (2934) | −0.25 (512) | 34.5% | 33.1% | 1707 |
| gift_hint | 2916 | 0.12 | 0.41 | +0.06 (583) | +0.06 (1139) | – | 33.9% | 33.3% | 691 |
| refusal | 9 | 0.11 | 0.18 | – | – | – | – | – | 0 |
| seer | 1015 | 0.11 | 0.92 | +0.08 (124) | +0.09 (312) | −0.10 (164) | 28.4% | 35.3% | 63 |
| executor | 279 | 0.11 | 1.15 | – | – | – | – | – | 21 |
| sexton | 8 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| registrar | 245 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| trace | 2 | 0.08 | 0.09 | – | – | – | – | – | 2 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| warden | 1 | 0.51 | 0.51 | – | – | – | – | – | 0 |
| dowser | 1434 | 0.47 | 3.97 | +0.55 (209) | +0.38 (286) | −0.32 (167) | 42.2% | 32.2% | 218 |
| gravedigger | 1836 | 0.37 | 4.48 | +0.16 (79) | +0.15 (257) | −0.27 (178) | 23.5% | 23.3% | 765 |
| veteran | 117 | 0.36 | 1.06 | +0.53 (4) | +0.71 (8) | −0.21 (19) | 33.3% | 60.0% | 62 |
| chronicler | 857 | 0.33 | 3.34 | +0.25 (51) | +0.31 (93) | −0.19 (62) | 35.4% | 33.5% | 428 |
| rumormonger | 6320 | 0.33 | 5.03 | +0.19 (1040) | +0.17 (1589) | −0.44 (276) | 39.6% | 37.2% | 2080 |
| archivist | 5953 | 0.30 | 3.79 | +0.62 (194) | +0.62 (443) | −0.19 (997) | 30.5% | 33.7% | 2093 |
| monitor | 802 | 0.30 | 3.68 | +0.22 (98) | +0.17 (173) | −0.17 (77) | 36.2% | 32.1% | 165 |
| augur | 157 | 0.27 | 1.98 | +0.25 (8) | +0.25 (21) | −0.13 (5) | 27.6% | 26.3% | 83 |
| secret_claim | 3167 | 0.25 | 5.70 | – | – | −0.14 (504) | – | – | 1206 |
| confessor | 2794 | 0.24 | 3.95 | +0.17 (347) | +0.16 (896) | −0.48 (244) | 27.9% | 31.4% | 678 |
| surveyor | 4671 | 0.23 | 2.70 | +0.23 (475) | +0.21 (838) | −0.19 (465) | 36.2% | 34.1% | 1523 |
| magistrate | 960 | 0.22 | 2.47 | +0.23 (83) | +0.15 (143) | −0.26 (84) | 36.7% | 33.9% | 385 |
| martyr | 450 | 0.22 | 1.86 | – | – | −0.15 (80) | – | – | 194 |
| sighting | 158 | 0.19 | 3.15 | +0.13 (9) | +0.29 (7) | −0.14 (26) | 56.2% | 34.1% | 1 |
| psychologist | 374 | 0.18 | 1.23 | +0.28 (16) | +0.31 (11) | −0.13 (22) | 59.3% | 41.5% | 154 |
| claim | 950 | 0.17 | 4.90 | – | – | −0.18 (38) | – | – | 133 |
| nightwatch | 133 | 0.17 | 1.42 | +0.36 (18) | +0.25 (8) | −0.15 (11) | 69.2% | 33.3% | 2 |
| clerk | 3033 | 0.14 | 2.21 | +0.09 (393) | +0.08 (800) | −0.26 (151) | 32.9% | 32.5% | 804 |
| gift_hint | 1120 | 0.12 | 0.41 | +0.07 (191) | +0.06 (365) | – | 34.4% | 33.9% | 382 |
| seer | 765 | 0.11 | 0.92 | +0.08 (86) | +0.10 (232) | −0.10 (131) | 27.0% | 34.9% | 43 |
| refusal | 9 | 0.11 | 0.18 | – | – | – | – | – | 0 |
| executor | 147 | 0.11 | 1.15 | – | – | – | – | – | 13 |
| sexton | 5 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| registrar | 144 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| trace | 2 | 0.08 | 0.09 | – | – | – | – | – | 2 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 42.7% / 39.5% (2243) | – | 21.2% / 23.9% (386) | – | 25.8% of 682 | 30.0% of 333 | 372 (−0.83) / 87 (+0.42) | 78 (−0.31) / 59 (+2.01) |
| archivist | 42.8% / 37.3% (453) | 0.0% / 38.3% (11) | 0.0% / 23.9% (173) | – | 34.6% of 2026 | 32.0% of 779 | 188 (−0.16) / 46 (+0.42) | 47 (−0.08) / 39 (+0.39) |
| surveyor | 45.7% / 38.6% (919) | – | 14.0% / 23.7% (394) | – | 30.7% of 1090 | 35.6% of 365 | 262 (−0.07) / 4 (+0.20) | 109 (−0.07) / 5 (+0.22) |
| secret_claim | – | – | – | – | 40.7% of 423 | 28.1% of 1180 | 0 / 99 (+0.65) | 0 / 259 (+1.26) |
| clerk | 40.5% / 35.0% (748) | 23.3% / 38.4% (103) | 19.3% / 25.2% (342) | – | 14.6% of 295 | 46.8% of 158 | 319 (−0.08) / 36 (+0.25) | 127 (−0.08) / 24 (+0.37) |
| confessor | 39.3% / 36.7% (466) | – | 21.1% / 28.3% (777) | – | 34.4% of 366 | 52.2% of 226 | 83 (−0.13) / 36 (+0.29) | 141 (−0.12) / 21 (+0.61) |
| gravedigger | 35.0% / 35.2% (120) | – | 17.1% / 16.8% (216) | – | 29.3% of 352 | 38.3% of 196 | 74 (−0.17) / 14 (+2.69) | 56 (−0.12) / 43 (+1.67) |
| dowser | 50.4% / 35.6% (359) | 0.0% / 36.5% (24) | 25.0% / 20.5% (112) | – | 21.7% of 419 | 20.6% of 160 | 18 (−0.07) / 0 | 19 (−0.07) / 6 (+1.01) |
| gift_hint | 43.3% / 43.2% (217) | – | 28.6% / 27.9% (339) | – | – | – | 86 (−0.41) / 0 | 96 (−0.41) / 0 |
| magistrate | 44.7% / 32.6% (132) | 25.0% / 43.1% (12) | 25.6% / 34.6% (82) | – | 25.0% of 216 | 52.9% of 51 | 45 (−0.16) / 4 (+0.21) | 14 (−0.15) / 9 (+0.23) |
| claim | – | – | – | – | 44.2% of 52 | 30.0% of 50 | 15 (−0.08) / 490 (+0.15) | 24 (−0.08) / 186 (+0.28) |
| chronicler | 38.6% / 34.4% (101) | – | 27.9% / 31.3% (43) | – | 30.1% of 123 | 34.2% of 73 | 48 (−0.52) / 5 (+0.23) | 19 (−0.30) / 17 (+0.98) |
| monitor | 42.9% / 35.8% (177) | 15.4% / 33.0% (13) | 24.7% / 23.9% (81) | – | 31.5% of 219 | 13.6% of 44 | 44 (−1.20) / 23 (+0.33) | 6 (−0.40) / 19 (+0.70) |
| seer | 29.6% / 36.7% (277) | 66.7% / 34.7% (6) | 0.0% / 21.1% (35) | – | 39.7% of 287 | 30.0% of 40 | 31 (−0.22) / 14 (+0.62) | 0 / 11 (+0.12) |
| martyr | – | – | – | – | 36.1% of 155 | 50.0% of 24 | 7 (−0.08) / 33 (+0.55) | 0 / 6 (+0.60) |
| psychologist | 66.7% / 41.8% (24) | – | 0.0% / 38.9% (3) | – | 16.5% of 79 | 56.2% of 16 | 50 (−0.14) / 0 | 48 (−0.10) / 0 |
| sighting | 56.2% / 34.1% (16) | – | – | – | 30.8% of 65 | 23.1% of 26 | 0 / 33 (+0.11) | 0 / 10 (+0.71) |
| augur | 27.3% / 33.3% (11) | – | 27.8% / 21.9% (18) | – | 33.3% of 9 | 13.3% of 15 | 6 (−0.53) / 2 (+0.19) | 8 (−0.56) / 5 (+0.41) |
| executor | – | – | – | – | – | – | 93 (−0.08) / 0 | 41 (−0.08) / 0 |
| registrar | – | – | – | – | – | – | 95 (−0.08) / 0 | 49 (−0.08) / 0 |
| nightwatch | 76.2% / 35.3% (21) | – | 40.0% / 25.0% (5) | – | 18.3% of 60 | 0.0% of 32 | 6 (−0.06) / 1 (+0.43) | 0 / 6 (+0.06) |
| veteran | 33.3% / 60.0% (12) | – | – | – | 55.9% of 34 | – | 9 (−0.64) / 0 | – |
| refusal | – | – | – | – | – | – | 0 / 1 (+0.18) | 0 / 8 (+0.11) |
| sexton | – | – | – | – | – | – | 5 (−0.08) / 0 | – |
| trace | – | – | – | – | – | – | – | – |
| warden | – | – | – | – | – | – | 1 (−0.51) / 0 | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:dowserx5 | 25 | 2.28 | 5.13 | – | – | −3.08 (6) | – | – | 16 |
| core:archivist+chronicler+claim+clerk+confessor+dowserx2+executorx2+registrarx2+rumormonger+surveyor | 18 | 2.11 | 4.12 | – | – | – | – | – | 2 |
| item:alibix5+lamplighterx3+nightwatchx3+sightingx6+warden | 18 | 1.90 | 2.88 | – | – | – | – | – | 0 |
| item:alibix5+lamplighterx3+nightwatchx3+sightingx5 | 17 | 1.76 | 3.03 | – | – | – | – | – | 0 |
| item:alibix4+nightwatchx2+sightingx6 | 18 | 1.74 | 3.48 | – | – | – | – | – | 2 |
| item:alibix7+nightwatchx2+sightingx11+trace | 18 | 1.73 | 4.13 | – | – | – | – | – | 2 |
| item:alibix4+lamplighterx4+sightingx12+trace | 18 | 1.67 | 2.80 | – | – | – | – | – | 0 |
| item:alibix3+lamplighterx2+nightwatchx2+sighting | 36 | 1.57 | 4.29 | – | – | −1.27 (4) | – | – | 4 |
| item:alibix4+nightwatchx5+refusalx2+sightingx8+warden | 18 | 1.55 | 6.10 | – | – | −2.40 (2) | – | – | 4 |
| core:chronicler+dowserx2+rumormonger | 18 | 1.54 | 4.04 | +1.70 (3) | +2.07 (2) | −1.49 (2) | 60.0% | 56.0% | 5 |
| item:alibi+lamplighterx2+nightwatchx2+refusal+sightingx5+trace | 36 | 1.51 | 4.09 | – | – | −1.62 (3) | – | – | 4 |
| item:claimx2+dowserx2 | 43 | 1.46 | 4.53 | +3.90 (5) | – | −0.42 (5) | 100.0% | 28.6% | 0 |
| item:alibix8+nightwatchx2+sightingx10+trace | 17 | 1.44 | 3.05 | – | – | – | – | – | 1 |
| core:alibix2+archivist+dowserx2+psychologist+registrarx2+rumormonger+secret_claim+sightingx4+surveyor | 18 | 1.42 | 2.43 | +1.45 (2) | +0.07 (1) | – | 66.7% | 50.0% | 2 |
| item:alibix6+nightwatch+refusalx2+sightingx6 | 18 | 1.41 | 2.00 | – | – | – | – | – | 4 |
| item:alibix4+lamplighter+nightwatchx2+sightingx4 | 18 | 1.40 | 5.05 | – | – | −1.54 (2) | – | – | 2 |
| item:alibix3+lamplighterx3+nightwatchx4+refusal+sightingx7+trace | 17 | 1.40 | 4.62 | – | – | −0.67 (1) | – | – | 3 |
| item:alibix4+coverage+lamplighterx2+nightwatchx3+sightingx4 | 18 | 1.36 | 2.99 | – | – | −1.10 (2) | – | – | 4 |
| item:alibix7+nightwatchx2+sightingx6+trace | 17 | 1.35 | 3.04 | – | – | – | – | – | 0 |
| item:alibi+nightwatchx2+refusal+sightingx6+trace | 16 | 1.25 | 4.10 | – | – | – | – | – | 5 |
| item:alibix3+nightwatchx4+sightingx10+tracex2 | 17 | 1.23 | 4.17 | – | – | −1.50 (2) | – | – | 4 |
| item:alibix3+lamplighterx2+nightwatchx2+sightingx4 | 18 | 1.23 | 2.38 | – | – | – | – | – | 1 |
| item:alibix3+lamplighterx3+nightwatchx3+sightingx5+trace | 17 | 1.23 | 4.32 | +0.18 (2) | – | −0.60 (2) | 100.0% | 100.0% | 2 |
| item:alibix3+lamplighterx3+nightwatchx2+sightingx5+trace | 18 | 1.23 | 3.89 | – | – | – | – | – | 4 |
| item:alibix2+lamplighterx2+nightwatchx2+sightingx4 | 27 | 1.22 | 5.41 | +0.57 (1) | +0.06 (1) | −1.04 (1) | 50.0% | 12.5% | 2 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:rumormonger+surveyor | 16 | 0.74 | 1.86 | +0.74 (4) | – | – | 100.0% | 58.3% | 5 |
| player:claim+contextx2+nightwatch+trace | 13 | 0.33 | 0.46 | – | – | – | – | – | 0 |
| npc:chronicler+confessorx3+rumormonger+seer | 12 | 0.32 | 1.21 | – | – | −1.21 (1) | – | – | 3 |
| npc:gravedigger+registrar+seer | 22 | 0.30 | 1.09 | – | +0.42 (4) | −0.18 (3) | 0.0% | 41.7% | 8 |
| npc:archivist+dowser+registrar | 23 | 0.29 | 0.83 | +0.74 (3) | +0.16 (2) | −0.48 (2) | 60.0% | 60.0% | 7 |
| npc:lamplighter+rumormonger | 15 | 0.29 | 1.23 | – | +0.10 (2) | −0.07 (3) | 0.0% | 50.0% | 1 |
| npc:archivist+dowser+gravedigger+trace | 10 | 0.27 | 0.69 | – | – | – | – | – | 3 |
| npc:registrar+rumormonger+surveyor | 46 | 0.27 | 1.50 | – | +0.07 (1) | −0.17 (7) | 0.0% | 40.0% | 2 |
| npc:dowserx2+magistrate+rumormonger | 26 | 0.26 | 1.00 | +0.54 (4) | – | – | 100.0% | 41.7% | 7 |
| npc:dowser+magistrate+nightwatch | 26 | 0.26 | 0.83 | +0.33 (1) | +0.09 (1) | – | 50.0% | 25.0% | 13 |
| npc:clerk+gravedigger+rumormonger+seer | 10 | 0.25 | 0.81 | +0.09 (2) | – | – | 100.0% | 75.0% | 4 |
| npc:dowser+rumormonger | 30 | 0.24 | 0.85 | +0.39 (8) | – | – | 100.0% | 47.5% | 4 |
| npc:dowser+rumormonger+sighting | 34 | 0.24 | 0.92 | – | – | −0.14 (16) | – | – | 0 |
| player:archivist+evening+refusal+sighting | 21 | 0.24 | 0.59 | +0.08 (2) | +0.05 (1) | – | 66.7% | 45.2% | 1 |
| npc:clerk+confessor+dowser+location+magistratex2+nightwatchx2+seerx3 | 48 | 0.23 | 0.89 | +0.21 (6) | – | – | 100.0% | 52.8% | 7 |
| npc:archivist+confessorx2+magistratex3 | 17 | 0.22 | 0.94 | – | +0.13 (4) | – | 0.0% | 0.0% | 4 |
| npc:archivist+registrar+surveyor | 31 | 0.22 | 1.09 | – | – | −0.06 (1) | – | – | 5 |
| npc:dowserx3+magistrate | 14 | 0.22 | 0.74 | – | +0.27 (3) | −0.23 (3) | 0.0% | 25.0% | 4 |
| npc:archivist+gravedigger+rumormonger+sighting | 21 | 0.22 | 0.77 | +0.11 (1) | – | −0.12 (2) | 100.0% | 50.0% | 4 |
| npc:confessor+nightwatch+psychologist | 72 | 0.21 | 0.90 | +0.11 (8) | – | −0.05 (1) | 100.0% | 35.8% | 11 |
| npc:archivist+chronicler+clerk+dowserx2+executorx2+rumormonger | 16 | 0.21 | 1.06 | +0.62 (2) | – | – | 100.0% | 100.0% | 4 |
| npc:augur+clerk+dowser+trace | 24 | 0.21 | 0.83 | +0.15 (7) | +0.15 (2) | – | 77.8% | 40.0% | 3 |
| npc:clerk+gravedigger+monitorx3+seerx2+trace | 11 | 0.21 | 0.44 | – | +0.11 (1) | – | 0.0% | 0.0% | 4 |
| npc:archivist+claimx3+clerk+confessor+dowser+rumormonger+seer+tracex2 | 39 | 0.21 | 0.55 | – | +0.28 (5) | −0.18 (4) | 0.0% | 46.7% | 3 |
| npc:claim+dowser | 24 | 0.21 | 1.07 | +0.07 (3) | +0.07 (5) | – | 37.5% | 20.0% | 10 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 456.7 | 865.9 | 1621.4 |

Slowest seeds: 100132 (10 NPCs bot, 1621 s), 100112 (10 NPCs bot, 1350 s), 100078 (10 NPCs bot, 1205 s), 100100 (10 NPCs bot, 1170 s), 100076 (10 NPCs bot, 1121 s), 100114 (10 NPCs bot, 1040 s), 100001 (10 NPCs bot, 997 s), 100007 (10 NPCs bot, 984 s), 100033 (10 NPCs bot, 956 s), 100080 (10 NPCs bot, 936 s), 100133 (10 NPCs bot, 928 s), 100104 (10 NPCs bot, 928 s), 100095 (10 NPCs bot, 927 s), 100148 (10 NPCs bot, 901 s), 100035 (10 NPCs bot, 874 s), 100021 (10 NPCs bot, 866 s), 100090 (10 NPCs bot, 855 s), 100055 (10 NPCs bot, 821 s), 100068 (10 NPCs bot, 820 s), 100004 (10 NPCs bot, 817 s)

