# Balance sweep report

Records: 149 games, 1 failed, 0 stuck (left out of the rates). Commit(s): `8e4802c9f7`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 149 | 71.1% (63.4%–77.8%) | 4.18 | 0.70 | 1.89 | 2.49 | 3.4% | 0.11 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 8.16 | 12.7% | 23.3% | 3.49 | 12.5% | 12.0% | 9.5% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=149)

- The Demon's host was executed.: 106 (71.1%)
- Only two townsfolk remain and the Demon still walks among them.: 31 (20.8%)
- No good soul remains.: 12 (8.1%)
- Demon evidence on the board: 100.0% of games; good win rate 71.1% of 149
- Demon evidence reachable: 78.5% of games; good win rate 70.9% of 117
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, bot insight 1.0

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| monitor | 32 | 56.2% | 117 | 75.2% | -19.0 (-37.8 to -0.1) **\*** |
| archivist | 88 | 78.4% | 61 | 60.7% | +17.8 (+2.8 to +32.7) **\*** |
| nightwatch | 47 | 83.0% | 102 | 65.7% | +17.3 (+3.1 to +31.4) **\*** |
| dowser | 51 | 82.4% | 98 | 65.3% | +17.0 (+3.0 to +31.1) **\*** |
| seer | 37 | 62.2% | 112 | 74.1% | -11.9 (-29.6 to +5.7) |
| surveyor | 78 | 66.7% | 71 | 76.1% | -9.4 (-23.8 to +5.0) |
| confessor | 47 | 76.6% | 102 | 68.6% | +8.0 (-7.1 to +23.1) |
| lamplighter | 38 | 76.3% | 111 | 69.4% | +6.9 (-9.1 to +23.0) |
| gravedigger | 55 | 67.3% | 94 | 73.4% | -6.1 (-21.4 to +9.2) |
| augur | 39 | 66.7% | 110 | 72.7% | -6.1 (-23.0 to +10.9) |
| warden | 33 | 66.7% | 116 | 72.4% | -5.7 (-23.8 to +12.3) |
| veteran | 33 | 66.7% | 116 | 72.4% | -5.7 (-23.8 to +12.3) |
| magistrate | 34 | 67.6% | 115 | 72.2% | -4.5 (-22.3 to +13.2) |
| martyr | 38 | 68.4% | 111 | 72.1% | -3.7 (-20.6 to +13.3) |
| medium | 48 | 68.8% | 101 | 72.3% | -3.5 (-19.3 to +12.2) |
| rumormonger | 97 | 70.1% | 52 | 73.1% | -3.0 (-18.1 to +12.1) |
| clerk | 71 | 71.8% | 78 | 70.5% | +1.3 (-13.2 to +15.9) |
| psychologist | 32 | 71.9% | 117 | 70.9% | +0.9 (-16.7 to +18.6) |
| registrar | 67 | 71.6% | 82 | 70.7% | +0.9 (-13.7 to +15.5) |
| sexton | 31 | 71.0% | 118 | 71.2% | -0.2 (-18.2 to +17.7) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling | 79 | 75.9% | 70 | 65.7% | +10.2 (-4.3 to +24.8) |
| poisoner | 75 | 66.7% | 74 | 75.7% | -9.0 (-23.5 to +5.5) |
| revenant | 79 | 68.4% | 70 | 74.3% | -5.9 (-20.4 to +8.6) |
| scion | 65 | 73.8% | 84 | 69.0% | +4.8 (-9.8 to +19.4) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| marked | 39 | 76.9% | 110 | 69.1% | +7.8 (-8.0 to +23.6) |
| ill_omened | 44 | 75.0% | 105 | 69.5% | +5.5 (-10.1 to +21.0) |
| unrequited | 38 | 71.1% | 111 | 71.2% | -0.1 (-16.8 to +16.6) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 3 night-walkers | 71 | 66.2% | 78 | 75.6% | -9.4 (-24.0 to +5.1) |
| 4 night-walkers | 49 | 69.4% | 100 | 72.0% | -2.6 (-18.2 to +13.0) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 97 | 3.6 | 4.1% | 16.5% | 100.0% |
| archivist | 88 | 2.9 | 14.8% | 10.2% | 96.6% |
| surveyor | 78 | 3.4 | 9.0% | 10.3% | 98.7% |
| clerk | 71 | 3.1 | 12.7% | 9.9% | 94.4% |
| registrar | 67 | 2.5 | 29.9% | 7.5% | 91.0% |
| gravedigger | 55 | 2.1 | 40.0% | 9.1% | 87.3% |
| dowser | 51 | 2.1 | 49.0% | 5.9% | 82.4% |
| medium | 48 | 2.6 | 22.9% | 18.8% | 89.6% |
| nightwatch | 47 | 1.9 | 53.2% | 0.0% | 83.0% |
| confessor | 47 | 2.1 | 44.7% | 6.4% | 80.9% |
| augur | 39 | 2.5 | 35.9% | 2.6% | 89.7% |
| lamplighter | 38 | 2.1 | 42.1% | 7.9% | 84.2% |
| martyr | 38 | 3.2 | 10.5% | 18.4% | 100.0% |
| seer | 37 | 2.3 | 45.9% | 2.7% | 89.2% |
| magistrate | 34 | 2.8 | 23.5% | 8.8% | 88.2% |
| warden | 33 | 2.6 | 39.4% | 6.1% | 97.0% |
| veteran | 33 | 4.5 | 0.0% | 18.2% | 97.0% |
| monitor | 32 | 2.6 | 25.0% | 6.2% | 90.6% |
| psychologist | 32 | 2.9 | 21.9% | 6.2% | 84.4% |
| sexton | 31 | 2.4 | 29.0% | 12.9% | 83.9% |
| executor | 25 | 2.5 | 16.0% | 4.0% | 92.0% |
| chronicler | 22 | 3.9 | 9.1% | 0.0% | 81.8% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 40 | 22 | 0.0% | 67.5% |
| gravedigger | 32 | 7 | 3.1% | 62.5% |
| lamplighter | 29 | 22 | 0.0% | 72.4% |
| surveyor | 28 | 7 | 3.6% | 39.3% |
| archivist | 28 | 7 | 0.0% | 64.3% |
| registrar | 27 | 9 | 0.0% | 63.0% |
| rumormonger | 26 | 4 | 11.5% | 65.4% |
| dowser | 26 | 7 | 3.8% | 73.1% |
| clerk | 25 | 8 | 0.0% | 64.0% |
| nightwatch | 20 | 9 | 0.0% | 70.0% |
| seer | 18 | 4 | 0.0% | 66.7% |
| magistrate | 18 | 8 | 0.0% | 83.3% |
| augur | 17 | 3 | 0.0% | 58.8% |
| executor | 16 | 4 | 0.0% | 50.0% |
| warden | 16 | 15 | 0.0% | 68.8% |
| chronicler | 14 | 2 | 0.0% | 64.3% |
| medium | 14 | 8 | 7.1% | 85.7% |
| monitor | 13 | 3 | 0.0% | 61.5% |
| psychologist | 12 | 0 | 0.0% | 50.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|

## Watch list (Michael, Dec 13)

The items under "Watch in the next sweeps" in docs/balance_sweep.md, with the reference figure where there is one. Claim worth is the public record's (Evil.public_claim_value), the Warden kept apart. Records from before the watch are skipped.

### 10 NPCs, bot insight 1.0 (n=149)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 19 | 26.3% | – |
| One kill night survived | 55 | 36.4% | 36% |
| Two or more | 18 | 50.0% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 189 | 118 | 62.4% | 65% |
| Mid claim (worth 3) | 293 | 116 | 39.6% | 41% |
| Low claim (worth 2) | 120 | 35 | 29.2% | – |
| Claim worth nothing now (spent, Martyr, ...) | 830 | 105 | 12.7% | – |
| The Warden | 43 | 21 | 48.8% | 22% |
| Never claimed | 880 | 68 | 7.7% | 8% |

- Strong good claimants hanged: 8 of 187 (4.3%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.70 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 31, Minion 54, both 0, neither 20 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 96 (0.15 a day across the town; reference about 0.4). Good askers naming evil: 70 of 79 (88.6%) (reference 81%).
- Lookouts kept by the player (bot cells only): 375; saw someone 259; saw the Demon 123.
- Vouches for a claim: 0.41 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.35 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 17.
- Readings about others doubted: 0.62 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 26.69 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.05 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 61 of 103 (59.2%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=149 games, 4969 good votes)

- Yes: 2359 (47.5%). Close: 436 (8.8%). Pivotal: 864 (17.4%); close and pivotal: 83 (1.7%).
- After a case about the nominee that day: 2022 votes, 1417 (70.1%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 2030 | 411 |
| town_pressure | 300 | 47 |
| shared_execution_priority | 293 | 56 |
| prefers_block | 213 | 75 |
| player_votes_yes | 145 | 33 |
| self_nomination | 55 | 0 |
| player_votes_no | 38 | 7 |
| revenant_curse | 23 | 13 |
| gravedigger_wants_hanging | 20 | 2 |
| ill_omened_cost | 12 | 3 |
| trusts_nominee | 10 | 4 |
| resentment | 9 | 3 |
| distrusts_nominator | 1 | 0 |

## Marked watch

- Games with Marked dealt: 39; with an evil Marked claim: 8.
- (a) The real holder was never hanged: 8 of 8 games with an evil Marked claim; 35 of 39 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 0 | — | 0 | 0 | 0 |
| Minion | 0 | — | 0 | 0 | 0 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (149 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 1738 | 0.40 | 3.97 | +0.46 (243) | +0.38 (337) | −0.30 (226) | 41.9% | 33.0% | 252 |
| gravedigger | 2336 | 0.34 | 4.99 | +0.17 (171) | +0.16 (295) | −0.26 (171) | 36.7% | 35.4% | 960 |
| veteran | 271 | 0.28 | 1.04 | +0.52 (18) | +0.45 (20) | −0.20 (7) | 47.4% | 31.3% | 145 |
| archivist | 14202 | 0.28 | 3.27 | +0.59 (634) | +0.59 (1345) | −0.18 (2786) | 32.0% | 34.3% | 3552 |
| chronicler | 1710 | 0.28 | 2.44 | +0.39 (130) | +0.27 (195) | −0.17 (109) | 40.0% | 33.3% | 778 |
| monitor | 735 | 0.26 | 2.13 | +0.14 (61) | +0.25 (119) | −0.13 (75) | 33.9% | 36.4% | 186 |
| martyr | 790 | 0.25 | 2.13 | – | – | −0.16 (134) | – | – | 292 |
| rumormonger | 15715 | 0.25 | 5.46 | +0.14 (3090) | +0.14 (4812) | −0.40 (719) | 39.1% | 36.4% | 3812 |
| magistrate | 1335 | 0.23 | 2.57 | +0.33 (131) | +0.15 (174) | −0.18 (124) | 43.0% | 33.3% | 485 |
| secret_claim | 7393 | 0.22 | 5.67 | – | – | −0.13 (1361) | – | – | 2206 |
| augur | 205 | 0.21 | 1.89 | +0.10 (18) | +0.21 (35) | −0.12 (19) | 34.0% | 31.2% | 80 |
| confessor | 3227 | 0.20 | 2.08 | +0.16 (410) | +0.14 (1149) | −0.50 (252) | 26.3% | 29.1% | 705 |
| surveyor | 11330 | 0.20 | 3.25 | +0.22 (1417) | +0.19 (2302) | −0.14 (1314) | 38.1% | 34.4% | 2755 |
| sighting | 199 | 0.19 | 2.55 | +0.43 (14) | +0.28 (7) | −0.13 (36) | 66.7% | 36.0% | 5 |
| nightwatch | 104 | 0.17 | 1.19 | +0.34 (18) | +0.33 (6) | −0.14 (9) | 75.0% | 35.1% | 1 |
| claim | 1908 | 0.16 | 4.78 | – | – | −0.20 (49) | – | – | 105 |
| psychologist | 547 | 0.16 | 1.65 | +0.32 (19) | +0.45 (19) | −0.13 (28) | 50.0% | 24.9% | 173 |
| refusal | 3 | 0.13 | 0.18 | – | – | – | – | – | 0 |
| gift_hint | 771 | 0.13 | 0.41 | +0.05 (158) | +0.06 (310) | – | 33.8% | 33.3% | 104 |
| clerk | 7202 | 0.11 | 1.31 | +0.07 (1020) | +0.07 (2035) | −0.20 (443) | 33.4% | 31.7% | 1277 |
| seer | 755 | 0.10 | 0.51 | +0.08 (56) | +0.09 (193) | −0.09 (146) | 22.5% | 34.4% | 67 |
| registrar | 275 | 0.07 | 1.18 | +0.09 (2) | +0.13 (5) | −0.43 (3) | 28.6% | 31.6% | 10 |
| sexton | 6 | 0.07 | 0.08 | – | – | – | – | – | 0 |
| executor | 223 | 0.07 | 1.14 | – | – | – | – | – | 1 |
| trace | 1 | 0.06 | 0.06 | – | +0.06 (1) | – | 0.0% | 37.5% | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 1303 | 0.41 | 3.97 | +0.44 (183) | +0.38 (271) | −0.32 (169) | 40.3% | 32.2% | 174 |
| gravedigger | 1734 | 0.33 | 4.99 | +0.16 (118) | +0.16 (219) | −0.24 (104) | 35.0% | 33.7% | 746 |
| chronicler | 960 | 0.28 | 2.20 | +0.47 (50) | +0.29 (94) | −0.18 (56) | 34.7% | 30.1% | 477 |
| archivist | 5744 | 0.27 | 3.27 | +0.55 (190) | +0.56 (488) | −0.17 (948) | 28.0% | 33.0% | 1955 |
| veteran | 218 | 0.27 | 0.76 | +0.50 (12) | +0.42 (13) | −0.14 (5) | 48.0% | 32.6% | 124 |
| monitor | 621 | 0.26 | 2.13 | +0.14 (54) | +0.25 (101) | −0.14 (70) | 34.8% | 36.3% | 154 |
| rumormonger | 6084 | 0.25 | 5.46 | +0.15 (932) | +0.14 (1583) | −0.36 (242) | 37.1% | 35.2% | 2102 |
| martyr | 441 | 0.24 | 2.05 | – | – | −0.16 (66) | – | – | 182 |
| magistrate | 1017 | 0.22 | 2.47 | +0.27 (103) | +0.16 (150) | −0.19 (79) | 40.7% | 32.0% | 372 |
| secret_claim | 3318 | 0.21 | 5.67 | – | – | −0.12 (489) | – | – | 1278 |
| augur | 108 | 0.21 | 1.89 | +0.13 (6) | +0.20 (18) | −0.13 (8) | 25.0% | 25.8% | 52 |
| confessor | 2497 | 0.21 | 2.08 | +0.16 (311) | +0.14 (893) | −0.51 (188) | 25.8% | 28.6% | 573 |
| surveyor | 4348 | 0.21 | 2.53 | +0.22 (456) | +0.19 (772) | −0.13 (404) | 37.1% | 33.9% | 1487 |
| sighting | 198 | 0.19 | 2.55 | +0.43 (14) | +0.28 (7) | −0.13 (35) | 66.7% | 36.0% | 5 |
| nightwatch | 104 | 0.17 | 1.19 | +0.34 (18) | +0.33 (6) | −0.14 (9) | 75.0% | 35.1% | 1 |
| psychologist | 336 | 0.16 | 1.65 | +0.32 (14) | +0.45 (19) | −0.15 (14) | 42.4% | 23.7% | 113 |
| claim | 855 | 0.16 | 4.75 | – | – | −0.18 (28) | – | – | 79 |
| refusal | 3 | 0.13 | 0.18 | – | – | – | – | – | 0 |
| gift_hint | 326 | 0.12 | 0.41 | +0.06 (53) | +0.06 (133) | – | 28.5% | 29.2% | 62 |
| clerk | 2485 | 0.12 | 1.09 | +0.07 (279) | +0.08 (639) | −0.23 (125) | 30.4% | 29.7% | 654 |
| seer | 477 | 0.10 | 0.46 | +0.09 (35) | +0.10 (120) | −0.09 (91) | 22.6% | 33.4% | 48 |
| registrar | 142 | 0.08 | 1.18 | +0.09 (2) | +0.13 (5) | −0.43 (3) | 28.6% | 31.6% | 10 |
| sexton | 4 | 0.07 | 0.08 | – | – | – | – | – | 0 |
| executor | 103 | 0.07 | 1.14 | – | – | – | – | – | 1 |
| trace | 1 | 0.06 | 0.06 | – | +0.06 (1) | – | 0.0% | 37.5% | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 40.1% / 37.6% (2088) | – | 22.0% / 23.5% (427) | – | 25.6% of 664 | 27.3% of 264 | 335 (−0.75) / 82 (+0.43) | 67 (−0.26) / 55 (+1.14) |
| archivist | 38.0% / 35.7% (489) | 0.0% / 35.9% (21) | 2.4% / 24.9% (168) | – | 32.7% of 2047 | 34.2% of 669 | 170 (−0.17) / 42 (+0.31) | 36 (−0.08) / 26 (+0.29) |
| surveyor | 45.8% / 37.5% (915) | – | 11.8% / 23.2% (313) | – | 28.3% of 1045 | 31.1% of 347 | 172 (−0.06) / 5 (+0.14) | 57 (−0.06) / 7 (+0.13) |
| secret_claim | – | – | – | – | 37.4% of 431 | 26.7% of 1227 | 0 / 111 (+0.69) | 0 / 271 (+0.99) |
| confessor | 41.1% / 34.0% (431) | – | 17.3% / 25.6% (773) | – | 24.1% of 315 | 67.5% of 166 | 64 (−0.14) / 33 (+0.23) | 131 (−0.10) / 11 (+0.35) |
| clerk | 41.0% / 34.4% (529) | 9.9% / 26.0% (71) | 17.3% / 22.7% (318) | – | 11.0% of 263 | 41.1% of 168 | 246 (−0.06) / 37 (+0.22) | 107 (−0.07) / 28 (+0.28) |
| gravedigger | 47.6% / 45.5% (208) | 23.8% / 23.8% (21) | 13.0% / 13.0% (108) | – | 21.6% of 282 | 21.1% of 204 | 67 (−0.20) / 22 (+2.31) | 59 (−0.07) / 13 (+1.85) |
| dowser | 47.6% / 34.1% (315) | 0.0% / 39.5% (20) | 27.7% / 25.7% (119) | – | 22.0% of 381 | 25.7% of 171 | 13 (−0.23) / 3 (+0.26) | 20 (−0.07) / 1 (+1.90) |
| magistrate | 56.4% / 36.1% (117) | 40.7% / 47.8% (27) | 23.9% / 23.8% (109) | – | 23.9% of 255 | 19.6% of 51 | 45 (−0.16) / 2 (+0.15) | 16 (−0.09) / 7 (+0.21) |
| chronicler | 46.9% / 37.7% (96) | – | 10.4% / 15.1% (48) | – | 24.1% of 116 | 22.0% of 127 | 45 (−0.44) / 7 (+0.52) | 26 (−0.26) / 18 (+0.59) |
| claim | – | – | – | – | 50.0% of 24 | 32.0% of 50 | 6 (−0.07) / 476 (+0.13) | 31 (−0.07) / 189 (+0.25) |
| monitor | 38.3% / 38.6% (115) | 0.0% / 21.7% (5) | 28.6% / 31.0% (35) | – | 31.4% of 172 | 28.6% of 35 | 41 (−0.78) / 22 (+0.23) | 11 (−0.82) / 6 (+0.15) |
| seer | 23.8% / 35.1% (130) | 100.0% / 35.4% (4) | 0.0% / 22.5% (21) | – | 42.7% of 192 | 38.9% of 18 | 36 (−0.15) / 9 (+0.13) | 0 / 5 (+0.19) |
| martyr | – | – | – | – | 28.9% of 187 | – | 1 (−0.07) / 43 (+0.57) | – |
| psychologist | 48.3% / 24.3% (29) | – | 0.0% / 20.0% (4) | – | 16.4% of 73 | 13.3% of 15 | 54 (−0.11) / 2 (+0.27) | 43 (−0.06) / 3 (+0.40) |
| gift_hint | 42.5% / 42.6% (73) | – | 19.5% / 20.6% (113) | – | – | – | 38 (−0.32) / 0 | 40 (−0.34) / 0 |
| veteran | 48.0% / 32.6% (25) | – | – | – | 9.4% of 53 | – | 16 (−0.38) / 0 | – |
| sighting | 58.8% / 35.9% (17) | 100.0% / 33.3% (1) | – | 100.0% / 37.5% (3) | 30.2% of 96 | 24.0% of 25 | 0 / 31 (+0.11) | 0 / 11 (+0.65) |
| registrar | 100.0% / 50.0% (1) | – | 16.7% / 28.6% (6) | – | 0.0% of 3 | 50.0% of 6 | 81 (−0.06) / 0 | 28 (−0.07) / 1 (+0.39) |
| augur | 25.0% / 24.9% (12) | 75.0% / 75.0% (4) | 0.0% / 2.5% (8) | – | 40.0% of 10 | 25.0% of 4 | 7 (−0.40) / 1 (+0.23) | 2 (−0.15) / 1 (+0.21) |
| nightwatch | 75.0% / 35.1% (24) | – | – | – | 14.8% of 61 | 0.0% of 15 | 2 (−0.06) / 0 | 0 / 1 (+0.05) |
| executor | – | – | – | – | – | – | 67 (−0.06) / 0 | 35 (−0.06) / 0 |
| sexton | – | – | – | – | – | – | 4 (−0.07) / 0 | – |
| refusal | – | – | – | – | – | – | 0 / 1 (+0.18) | 0 / 2 (+0.10) |
| trace | – | – | – | 0.0% / 37.5% (1) | – | – | – | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| core:archivist+chronicler+clerk+confessorx3+gravediggerx2+lamplighterx4+monitorx3+nightwatchx2+refusal+seerx2+sightingx10+tracex2 | 17 | 2.73 | 7.06 | – | – | – | – | – | 2 |
| item:alibix4+nightwatchx4+refusal+sightingx5 | 18 | 1.74 | 4.39 | – | – | – | – | – | 4 |
| core:alibix4+archivist+chronicler+clerk+dowserx3+gravediggerx2+nightwatchx3+refusal+secret_claimx4+sightingx15+trace | 17 | 1.65 | 4.88 | – | – | – | – | – | 0 |
| item:alibix2+nightwatchx3+sightingx6+trace | 34 | 1.64 | 5.39 | +0.47 (3) | – | – | 100.0% | 100.0% | 11 |
| item:alibix4+nightwatchx4+refusal+sightingx6 | 18 | 1.58 | 4.85 | – | – | – | – | – | 4 |
| item:alibix3+lamplighterx2+nightwatchx2+sighting | 36 | 1.57 | 4.29 | – | – | −1.27 (4) | – | – | 4 |
| item:alibi+lamplighterx3+nightwatchx2+refusalx2+sightingx6+trace | 18 | 1.57 | 4.93 | – | – | – | – | – | 2 |
| item:alibix2+lamplighterx3+nightwatchx2+refusalx2+sightingx5+trace | 18 | 1.53 | 3.77 | – | – | – | – | – | 2 |
| item:alibix4+lamplighterx2+nightwatchx2+sightingx5+trace | 18 | 1.51 | 4.38 | – | – | −0.73 (1) | – | – | 2 |
| item:alibix2+lamplighter+nightwatchx2+sightingx6 | 27 | 1.51 | 3.57 | – | +0.27 (1) | −1.09 (2) | 0.0% | 25.0% | 1 |
| item:alibix5+lamplighterx2+nightwatchx5+refusalx3+sightingx8+trace | 18 | 1.51 | 3.23 | – | – | – | – | – | 3 |
| item:alibix3+nightwatchx3+refusal+sightingx9 | 26 | 1.47 | 5.64 | +0.10 (1) | – | – | 100.0% | 33.3% | 2 |
| item:alibix4+nightwatchx3+refusal+sightingx7+tracex2 | 18 | 1.47 | 3.44 | – | – | −1.45 (2) | – | – | 2 |
| item:alibix6+nightwatchx3+refusal+sightingx13+trace | 15 | 1.46 | 3.18 | – | – | – | – | – | 2 |
| item:alibix3+nightwatchx3+sightingx7+trace | 27 | 1.45 | 3.99 | – | – | −0.87 (3) | – | – | 6 |
| item:dowser+psychologist+rumormonger | 104 | 1.45 | 4.51 | – | – | −0.94 (6) | – | – | 18 |
| core:alibix4+archivist+gravediggerx2+nightwatchx4+psychologist+refusal+rumormonger+sightingx5+surveyor+veteran | 18 | 1.44 | 2.91 | – | – | – | – | – | 2 |
| item:alibix5+sightingx9 | 18 | 1.44 | 5.03 | – | – | – | – | – | 2 |
| item:alibix3+lamplighter+nightwatchx3+sightingx4+trace | 27 | 1.43 | 3.33 | – | +0.58 (1) | −1.63 (5) | 0.0% | 33.3% | 3 |
| item:alibix4+lamplighterx2+nightwatchx4+refusalx3+sightingx7+trace | 18 | 1.40 | 2.86 | – | – | – | – | – | 3 |
| item:alibi+nightwatchx3+sightingx5+trace | 27 | 1.39 | 4.79 | – | – | −0.76 (2) | – | – | 9 |
| item:alibi+lamplighter+nightwatchx3+sightingx3+trace | 18 | 1.37 | 3.79 | – | – | −1.22 (4) | – | – | 2 |
| item:alibi+nightwatchx3+sightingx4+trace | 18 | 1.31 | 4.50 | – | – | −0.99 (2) | – | – | 5 |
| item:alibix4+lamplighter+nightwatchx2+sightingx3 | 18 | 1.31 | 3.66 | – | – | −0.62 (2) | – | – | 0 |
| core:alibix4+archivist+confessorx2+dowser+gravedigger+rumormongerx2+sightingx6+surveyor+trace | 17 | 1.29 | 5.46 | +1.70 (2) | – | – | 100.0% | 50.0% | 2 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| player:claim+contextx2+nightwatch+trace | 17 | 0.38 | 0.50 | – | – | – | – | – | 0 |
| npc:claim+clerk+confessor+dowserx2+lamplighterx2+registrarx2+seer+surveyor+trace | 69 | 0.28 | 1.88 | +0.21 (3) | – | −0.23 (5) | 100.0% | 100.0% | 6 |
| npc:magistrate+sighting | 10 | 0.27 | 0.56 | +0.09 (1) | – | – | 100.0% | 20.0% | 3 |
| npc:clerk+surveyor+warden | 19 | 0.26 | 0.59 | +0.09 (2) | – | −0.17 (2) | 100.0% | 100.0% | 7 |
| npc:context+locationx2+refusal+registrar | 29 | 0.25 | 1.20 | – | – | −0.07 (3) | – | – | 4 |
| npc:clerk+rumormonger | 25 | 0.25 | 1.66 | +0.14 (1) | – | −0.05 (1) | 100.0% | 50.0% | 11 |
| npc:archivist+augur+dowserx2 | 43 | 0.25 | 1.34 | +0.26 (10) | +0.08 (1) | −0.10 (5) | 90.9% | 57.3% | 6 |
| npc:registrar+rumormonger | 20 | 0.25 | 1.10 | +0.23 (1) | – | −0.08 (1) | 100.0% | 25.0% | 6 |
| npc:claim+psychologist+registrar | 54 | 0.24 | 0.76 | +0.07 (2) | – | −0.13 (5) | 100.0% | 45.0% | 18 |
| npc:dowser+rumormonger | 40 | 0.22 | 0.96 | +0.33 (10) | +0.08 (5) | −0.07 (6) | 66.7% | 40.2% | 4 |
| npc:clerk+dowser+registrar | 17 | 0.21 | 0.58 | – | +0.11 (2) | – | 0.0% | 0.0% | 3 |
| npc:archivist+chronicler+location+nightwatchx2+refusal+registrarx3+seer+sighting | 20 | 0.21 | 0.69 | +0.28 (3) | +0.07 (1) | – | 75.0% | 29.2% | 0 |
| npc:claim+dowser | 38 | 0.21 | 0.79 | +0.09 (3) | +0.08 (11) | – | 21.4% | 9.5% | 17 |
| npc:archivist+confessor+dowser+registrarx2 | 31 | 0.21 | 1.00 | – | – | – | – | – | 9 |
| npc:dowserx2+rumormonger | 49 | 0.19 | 1.93 | +0.14 (4) | +0.06 (2) | −0.13 (4) | 66.7% | 29.2% | 8 |
| npc:confessor+dowserx3+registrar+trace | 20 | 0.19 | 0.74 | – | +0.13 (2) | −0.19 (4) | 0.0% | 50.0% | 5 |
| player:contextx3+dowser+sighting+trace | 17 | 0.19 | 0.40 | +0.07 (1) | +0.05 (3) | – | 25.0% | 22.5% | 11 |
| npc:chronicler+dowserx3 | 17 | 0.19 | 0.53 | – | +0.17 (3) | −0.11 (1) | 0.0% | 16.7% | 3 |
| npc:archivist+confessorx2+magistrate+nightwatchx2+rumormonger | 12 | 0.19 | 0.42 | +0.13 (2) | – | – | 100.0% | 29.2% | 1 |
| npc:archivist+dowserx3+nightwatch+registrarx2 | 13 | 0.19 | 0.77 | – | – | – | – | – | 6 |
| npc:clerk+magistrate+nightwatchx2+registrarx2 | 38 | 0.19 | 0.65 | +0.07 (1) | +0.16 (3) | −0.18 (4) | 25.0% | 39.6% | 10 |
| player:archivist+context+dowser+location+refusal | 14 | 0.19 | 0.70 | +0.06 (1) | +0.06 (1) | – | 50.0% | 25.0% | 3 |
| player:location+refusal+seer+sighting | 15 | 0.18 | 1.15 | +0.09 (1) | +0.07 (1) | – | 50.0% | 20.0% | 2 |
| npc:gravedigger+nightwatch+registrarx2 | 17 | 0.18 | 0.60 | – | – | −0.07 (1) | – | – | 6 |
| npc:alibi+archivist+clerk+dowserx2+evening+nightwatch | 15 | 0.17 | 0.34 | – | +0.16 (2) | −0.16 (3) | 0.0% | 25.0% | 1 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 1 — seeds 100084 (timeout)
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 402.4 | 884.8 | 1642.0 |

Slowest seeds: 100060 (10 NPCs bot, 1642 s), 100073 (10 NPCs bot, 1508 s), 100074 (10 NPCs bot, 1353 s), 100095 (10 NPCs bot, 1276 s), 100034 (10 NPCs bot, 1264 s), 100010 (10 NPCs bot, 1216 s), 100068 (10 NPCs bot, 1190 s), 100004 (10 NPCs bot, 1183 s), 100042 (10 NPCs bot, 1180 s), 100001 (10 NPCs bot, 1117 s), 100028 (10 NPCs bot, 1114 s), 100071 (10 NPCs bot, 1055 s), 100041 (10 NPCs bot, 934 s), 100117 (10 NPCs bot, 921 s), 100014 (10 NPCs bot, 915 s), 100027 (10 NPCs bot, 885 s), 100124 (10 NPCs bot, 850 s), 100104 (10 NPCs bot, 769 s), 100054 (10 NPCs bot, 758 s), 100043 (10 NPCs bot, 735 s)

