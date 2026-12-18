# Balance sweep report

Records: 149 games, 1 failed, 0 stuck (left out of the rates). Commit(s): `d3755bd058`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 149 | 70.5% (62.7%–77.2%) | 4.30 | 0.83 | 1.94 | 2.53 | 4.0% | 0.14 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 8.32 | 13.7% | 24.0% | 3.56 | 12.8% | 11.8% | 10.2% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=149)

- The Demon's host was executed.: 105 (70.5%)
- Only two townsfolk remain and the Demon still walks among them.: 28 (18.8%)
- No good soul remains.: 16 (10.7%)
- Demon evidence on the board: 100.0% of games; good win rate 70.5% of 149
- Demon evidence reachable: 81.2% of games; good win rate 69.4% of 121
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, bot insight 1.0

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| augur | 39 | 56.4% | 110 | 75.5% | -19.0 (-36.6 to -1.5) **\*** |
| clerk | 71 | 80.3% | 78 | 61.5% | +18.7 (+4.5 to +33.0) **\*** |
| veteran | 33 | 57.6% | 116 | 74.1% | -16.6 (-35.2 to +2.1) |
| rumormonger | 97 | 64.9% | 52 | 80.8% | -15.8 (-30.1 to -1.5) **\*** |
| magistrate | 33 | 81.8% | 116 | 67.2% | +14.6 (-1.1 to +30.3) |
| medium | 48 | 62.5% | 101 | 74.3% | -11.8 (-27.9 to +4.4) |
| warden | 34 | 79.4% | 115 | 67.8% | +11.6 (-4.5 to +27.6) |
| seer | 38 | 78.9% | 111 | 67.6% | +11.4 (-4.2 to +27.0) |
| psychologist | 32 | 78.1% | 117 | 68.4% | +9.7 (-6.9 to +26.4) |
| confessor | 47 | 76.6% | 102 | 67.6% | +8.9 (-6.2 to +24.1) |
| martyr | 38 | 65.8% | 111 | 72.1% | -6.3 (-23.5 to +11.0) |
| dowser | 51 | 74.5% | 98 | 68.4% | +6.1 (-9.0 to +21.2) |
| nightwatch | 47 | 74.5% | 102 | 68.6% | +5.8 (-9.5 to +21.2) |
| surveyor | 78 | 67.9% | 71 | 73.2% | -5.3 (-19.9 to +9.3) |
| monitor | 31 | 74.2% | 118 | 69.5% | +4.7 (-12.8 to +22.2) |
| lamplighter | 37 | 67.6% | 112 | 71.4% | -3.9 (-21.1 to +13.4) |
| gravedigger | 55 | 72.7% | 94 | 69.1% | +3.6 (-11.4 to +18.6) |
| archivist | 88 | 71.6% | 61 | 68.9% | +2.7 (-12.2 to +17.7) |
| sexton | 30 | 70.0% | 119 | 70.6% | -0.6 (-18.9 to +17.7) |
| registrar | 68 | 70.6% | 81 | 70.4% | +0.2 (-14.5 to +14.9) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| poisoner | 76 | 64.5% | 73 | 76.7% | -12.2 (-26.7 to +2.2) |
| changeling | 79 | 75.9% | 70 | 64.3% | +11.7 (-3.0 to +26.3) |
| scion | 65 | 73.8% | 84 | 67.9% | +6.0 (-8.6 to +20.6) |
| revenant | 78 | 67.9% | 71 | 73.2% | -5.3 (-19.9 to +9.3) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| unrequited | 38 | 60.5% | 111 | 73.9% | -13.3 (-30.9 to +4.2) |
| ill_omened | 44 | 79.5% | 105 | 66.7% | +12.9 (-2.1 to +27.8) |
| marked | 39 | 76.9% | 110 | 68.2% | +8.7 (-7.1 to +24.6) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 3 night-walkers | 70 | 71.4% | 79 | 69.6% | +1.8 (-12.8 to +16.5) |
| 4 night-walkers | 50 | 70.0% | 99 | 70.7% | -0.7 (-16.3 to +14.8) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 97 | 3.6 | 4.1% | 15.5% | 100.0% |
| archivist | 88 | 2.8 | 17.0% | 20.5% | 95.5% |
| surveyor | 78 | 3.3 | 9.0% | 11.5% | 98.7% |
| clerk | 71 | 2.6 | 12.7% | 12.7% | 94.4% |
| registrar | 68 | 2.6 | 29.4% | 8.8% | 91.2% |
| gravedigger | 55 | 2.4 | 36.4% | 14.5% | 96.4% |
| dowser | 51 | 1.9 | 49.0% | 7.8% | 88.2% |
| medium | 48 | 2.5 | 27.1% | 22.9% | 89.6% |
| confessor | 47 | 2.1 | 44.7% | 2.1% | 91.5% |
| nightwatch | 47 | 1.9 | 55.3% | 2.1% | 89.4% |
| augur | 39 | 2.6 | 35.9% | 0.0% | 79.5% |
| seer | 38 | 2.4 | 42.1% | 5.3% | 97.4% |
| martyr | 38 | 2.9 | 21.1% | 10.5% | 97.4% |
| lamplighter | 37 | 2.5 | 29.7% | 10.8% | 91.9% |
| warden | 34 | 2.6 | 29.4% | 11.8% | 94.1% |
| veteran | 33 | 4.1 | 0.0% | 12.1% | 93.9% |
| magistrate | 33 | 2.6 | 21.2% | 12.1% | 90.9% |
| psychologist | 32 | 3.0 | 21.9% | 6.2% | 87.5% |
| monitor | 31 | 2.7 | 32.3% | 0.0% | 80.6% |
| sexton | 30 | 2.1 | 33.3% | 13.3% | 70.0% |
| executor | 26 | 2.8 | 23.1% | 7.7% | 88.5% |
| chronicler | 22 | 3.2 | 9.1% | 13.6% | 86.4% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 40 | 21 | 0.0% | 60.0% |
| gravedigger | 33 | 7 | 3.0% | 72.7% |
| lamplighter | 29 | 22 | 0.0% | 65.5% |
| archivist | 28 | 8 | 3.6% | 57.1% |
| surveyor | 28 | 7 | 3.6% | 64.3% |
| clerk | 27 | 8 | 3.7% | 70.4% |
| registrar | 26 | 9 | 0.0% | 88.5% |
| dowser | 25 | 7 | 0.0% | 72.0% |
| rumormonger | 25 | 4 | 8.0% | 80.0% |
| nightwatch | 22 | 9 | 0.0% | 59.1% |
| magistrate | 19 | 8 | 0.0% | 52.6% |
| augur | 18 | 3 | 0.0% | 44.4% |
| seer | 18 | 4 | 0.0% | 61.1% |
| warden | 16 | 15 | 0.0% | 62.5% |
| executor | 15 | 4 | 0.0% | 60.0% |
| medium | 15 | 8 | 6.7% | 66.7% |
| chronicler | 14 | 2 | 0.0% | 71.4% |
| monitor | 13 | 3 | 0.0% | 76.9% |
| psychologist | 11 | 0 | 0.0% | 54.5% |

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
| No kill night survived since the claim | 15 | 13.3% | – |
| One kill night survived | 62 | 43.5% | 36% |
| Two or more | 30 | 43.3% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 220 | 133 | 60.5% | 65% |
| Mid claim (worth 3) | 305 | 119 | 39.0% | 41% |
| Low claim (worth 2) | 136 | 38 | 27.9% | – |
| Claim worth nothing now (spent, Martyr, ...) | 841 | 112 | 13.3% | – |
| The Warden | 36 | 18 | 50.0% | 22% |
| Never claimed | 887 | 66 | 7.4% | 8% |

- Strong good claimants hanged: 8 of 198 (4.0%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.83 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 46, Minion 61, both 0, neither 17 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 104 (0.16 a day across the town; reference about 0.4). Good askers naming evil: 70 of 83 (84.3%) (reference 81%).
- Lookouts kept by the player (bot cells only): 395; saw someone 264; saw the Demon 139.
- Vouches for a claim: 0.36 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.32 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 13.
- Readings about others doubted: 0.70 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 28.98 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.10 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 60 of 102 (58.8%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=149 games, 5010 good votes)

- Yes: 2325 (46.4%). Close: 453 (9.0%). Pivotal: 902 (18.0%); close and pivotal: 103 (2.1%).
- After a case about the nominee that day: 2122 votes, 1466 (69.1%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 1997 | 411 |
| shared_execution_priority | 304 | 65 |
| town_pressure | 286 | 71 |
| prefers_block | 186 | 78 |
| player_votes_yes | 145 | 36 |
| self_nomination | 47 | 2 |
| player_votes_no | 36 | 10 |
| revenant_curse | 30 | 6 |
| trusts_nominee | 15 | 2 |
| gravedigger_wants_hanging | 14 | 0 |
| ill_omened_cost | 13 | 7 |
| distrusts_nominator | 5 | 0 |
| resentment | 5 | 2 |

## Marked watch

- Games with Marked dealt: 39; with an evil Marked claim: 10.
- (a) The real holder was never hanged: 9 of 10 games with an evil Marked claim; 34 of 39 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 1 | +0.075 | 0 | 1 | 1 |
| Minion | 0 | — | 0 | 0 | 0 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (149 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 2957 | 0.40 | 4.58 | +0.50 (404) | +0.31 (514) | −0.34 (369) | 44.0% | 34.5% | 572 |
| gravedigger | 2310 | 0.29 | 4.99 | +0.14 (159) | +0.14 (286) | −0.21 (223) | 35.7% | 36.0% | 994 |
| archivist | 14533 | 0.28 | 3.30 | +0.60 (717) | +0.60 (1301) | −0.18 (2895) | 35.5% | 35.2% | 3688 |
| veteran | 294 | 0.28 | 1.04 | +0.59 (23) | +0.58 (13) | −0.19 (31) | 63.9% | 42.6% | 127 |
| chronicler | 1629 | 0.27 | 3.36 | +0.32 (149) | +0.21 (181) | −0.24 (119) | 45.2% | 39.5% | 722 |
| martyr | 829 | 0.27 | 2.84 | – | – | −0.18 (128) | – | – | 267 |
| monitor | 764 | 0.26 | 3.24 | +0.20 (88) | +0.19 (141) | −0.18 (79) | 38.4% | 34.1% | 176 |
| rumormonger | 16054 | 0.26 | 5.40 | +0.15 (3196) | +0.14 (4987) | −0.39 (750) | 39.1% | 36.7% | 3866 |
| augur | 269 | 0.23 | 1.82 | +0.23 (16) | +0.20 (39) | −0.12 (20) | 29.1% | 30.2% | 127 |
| secret_claim | 7184 | 0.23 | 5.76 | – | – | −0.13 (1301) | – | – | 2265 |
| confessor | 3646 | 0.20 | 2.29 | +0.16 (547) | +0.14 (1176) | −0.42 (271) | 31.7% | 32.3% | 849 |
| magistrate | 1374 | 0.20 | 2.11 | +0.25 (96) | +0.15 (151) | −0.16 (153) | 38.9% | 35.8% | 530 |
| surveyor | 10827 | 0.20 | 4.76 | +0.20 (1405) | +0.18 (2342) | −0.16 (1208) | 37.5% | 34.5% | 2617 |
| psychologist | 574 | 0.17 | 2.60 | +0.33 (4) | +0.37 (11) | −0.12 (56) | 26.7% | 44.5% | 196 |
| nightwatch | 105 | 0.17 | 1.22 | +0.29 (11) | +0.27 (13) | −0.15 (11) | 45.8% | 35.4% | 1 |
| sighting | 218 | 0.16 | 2.55 | +0.31 (12) | +0.27 (8) | −0.11 (39) | 60.0% | 34.5% | 10 |
| claim | 1909 | 0.15 | 5.35 | – | – | −0.24 (37) | – | – | 49 |
| gift_hint | 1192 | 0.14 | 0.41 | +0.06 (191) | +0.06 (437) | – | 30.4% | 30.1% | 193 |
| refusal | 8 | 0.14 | 0.18 | – | – | – | – | – | 0 |
| clerk | 7332 | 0.11 | 4.96 | +0.07 (1031) | +0.07 (2040) | −0.20 (471) | 33.6% | 32.2% | 1376 |
| seer | 547 | 0.10 | 0.46 | +0.09 (42) | +0.10 (172) | −0.09 (83) | 19.6% | 31.8% | 56 |
| registrar | 233 | 0.09 | 1.06 | – | +0.11 (25) | −0.69 (6) | 0.0% | 16.7% | 10 |
| trace | 4 | 0.08 | 0.11 | – | +0.11 (1) | – | 0.0% | 37.5% | 0 |
| executor | 243 | 0.07 | 1.15 | – | – | – | – | – | 1 |
| sexton | 2 | 0.06 | 0.07 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 1657 | 0.42 | 4.24 | +0.46 (204) | +0.37 (309) | −0.38 (209) | 39.8% | 33.1% | 345 |
| gravedigger | 1765 | 0.29 | 4.99 | +0.15 (127) | +0.15 (235) | −0.22 (144) | 35.1% | 35.2% | 795 |
| archivist | 5819 | 0.28 | 3.30 | +0.55 (219) | +0.60 (453) | −0.18 (993) | 32.6% | 34.3% | 1990 |
| monitor | 591 | 0.27 | 3.24 | +0.21 (70) | +0.20 (125) | −0.16 (55) | 35.9% | 32.4% | 128 |
| chronicler | 978 | 0.27 | 3.36 | +0.28 (72) | +0.20 (115) | −0.26 (65) | 38.5% | 36.2% | 460 |
| veteran | 178 | 0.27 | 0.79 | +0.54 (14) | +0.47 (6) | −0.18 (13) | 70.0% | 46.9% | 95 |
| rumormonger | 6246 | 0.26 | 5.40 | +0.15 (1038) | +0.14 (1619) | −0.34 (246) | 39.1% | 36.8% | 2084 |
| martyr | 439 | 0.25 | 2.08 | – | – | −0.16 (49) | – | – | 172 |
| secret_claim | 3207 | 0.21 | 5.24 | – | – | −0.12 (470) | – | – | 1288 |
| surveyor | 4187 | 0.21 | 4.76 | +0.21 (428) | +0.19 (789) | −0.15 (405) | 35.2% | 33.6% | 1401 |
| augur | 156 | 0.21 | 1.43 | +0.20 (8) | +0.20 (24) | −0.14 (9) | 25.0% | 30.5% | 85 |
| confessor | 2722 | 0.21 | 2.29 | +0.15 (385) | +0.14 (922) | −0.44 (204) | 29.5% | 31.1% | 627 |
| magistrate | 963 | 0.21 | 2.11 | +0.27 (79) | +0.16 (120) | −0.18 (94) | 39.7% | 34.7% | 363 |
| nightwatch | 105 | 0.17 | 1.22 | +0.29 (11) | +0.27 (13) | −0.15 (11) | 45.8% | 35.4% | 1 |
| claim | 838 | 0.16 | 4.96 | – | – | −0.21 (26) | – | – | 44 |
| sighting | 218 | 0.16 | 2.55 | +0.31 (12) | +0.27 (8) | −0.11 (39) | 60.0% | 34.5% | 10 |
| psychologist | 290 | 0.16 | 2.02 | +0.31 (3) | +0.32 (7) | −0.11 (27) | 30.0% | 48.8% | 105 |
| refusal | 8 | 0.14 | 0.18 | – | – | – | – | – | 0 |
| gift_hint | 469 | 0.13 | 0.41 | +0.06 (72) | +0.06 (152) | – | 32.1% | 31.2% | 114 |
| clerk | 2466 | 0.12 | 4.96 | +0.07 (261) | +0.08 (593) | −0.21 (152) | 30.6% | 30.8% | 673 |
| seer | 450 | 0.10 | 0.46 | +0.09 (32) | +0.11 (134) | −0.09 (70) | 19.3% | 30.9% | 43 |
| registrar | 143 | 0.10 | 1.06 | – | +0.11 (25) | −0.69 (6) | 0.0% | 16.7% | 10 |
| trace | 4 | 0.08 | 0.11 | – | +0.11 (1) | – | 0.0% | 37.5% | 0 |
| executor | 113 | 0.07 | 1.15 | – | – | – | – | – | 1 |
| sexton | 2 | 0.06 | 0.07 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 42.0% / 39.2% (2240) | – | 23.5% / 24.4% (417) | – | 25.4% of 705 | 27.1% of 247 | 334 (−0.76) / 91 (+0.39) | 76 (−0.33) / 52 (+1.58) |
| archivist | 45.1% / 38.1% (475) | 0.0% / 36.0% (23) | 2.9% / 23.7% (174) | – | 34.5% of 2068 | 32.4% of 698 | 160 (−0.16) / 41 (+0.32) | 34 (−0.09) / 29 (+0.31) |
| surveyor | 43.5% / 37.0% (894) | – | 12.1% / 24.1% (323) | – | 29.3% of 1006 | 33.3% of 330 | 158 (−0.06) / 5 (+0.20) | 68 (−0.06) / 2 (+2.46) |
| secret_claim | – | – | – | – | 40.5% of 402 | 27.0% of 1139 | 0 / 112 (+0.59) | 0 / 266 (+1.03) |
| confessor | 38.4% / 35.7% (588) | – | 22.1% / 27.2% (719) | – | 32.2% of 363 | 49.2% of 177 | 82 (−0.15) / 41 (+0.21) | 111 (−0.12) / 14 (+0.61) |
| clerk | 42.0% / 35.2% (476) | 18.3% / 29.4% (60) | 15.7% / 24.4% (318) | – | 13.0% of 292 | 47.5% of 200 | 238 (−0.06) / 35 (+0.22) | 99 (−0.06) / 31 (+0.50) |
| gravedigger | 46.4% / 46.6% (209) | 19.4% / 19.4% (31) | 19.7% / 19.7% (122) | – | 34.5% of 296 | 29.4% of 143 | 83 (−0.18) / 13 (+1.17) | 56 (−0.08) / 13 (+2.09) |
| dowser | 49.2% / 35.3% (366) | 0.0% / 39.4% (19) | 18.8% / 25.9% (128) | – | 23.7% of 497 | 32.9% of 158 | 37 (−0.30) / 2 (+0.23) | 17 (−0.07) / 6 (+0.41) |
| chronicler | 45.4% / 44.1% (108) | – | 29.1% / 25.4% (79) | – | 40.2% of 107 | 18.5% of 119 | 43 (−0.47) / 7 (+0.23) | 25 (−0.36) / 30 (+0.63) |
| magistrate | 50.5% / 41.1% (97) | 25.0% / 52.5% (4) | 29.6% / 27.7% (98) | – | 26.1% of 218 | 28.0% of 107 | 29 (−0.10) / 4 (+0.15) | 22 (−0.15) / 8 (+0.53) |
| claim | – | – | – | – | 55.6% of 18 | 25.8% of 62 | 13 (−0.08) / 484 (+0.11) | 19 (−0.07) / 198 (+0.28) |
| monitor | 36.4% / 33.4% (176) | 0.0% / 28.6% (1) | 33.3% / 23.3% (18) | – | 30.7% of 153 | 27.3% of 22 | 49 (−0.73) / 15 (+0.32) | 12 (−0.69) / 11 (+1.47) |
| gift_hint | 52.8% / 52.9% (36) | – | 28.2% / 27.0% (188) | – | – | – | 57 (−0.31) / 0 | 74 (−0.32) / 0 |
| seer | 27.2% / 35.2% (103) | 66.7% / 34.7% (6) | 0.0% / 22.8% (57) | – | 38.3% of 162 | 25.0% of 24 | 23 (−0.18) / 3 (+0.31) | 1 (−0.07) / 14 (+0.16) |
| martyr | – | – | – | – | 19.5% of 174 | 20.0% of 15 | 10 (−0.06) / 35 (+0.51) | 0 / 5 (+0.66) |
| psychologist | 75.0% / 81.2% (4) | – | 0.0% / 27.1% (6) | – | 37.0% of 46 | 31.2% of 32 | 57 (−0.08) / 1 (+0.06) | 38 (−0.07) / 1 (+0.86) |
| sighting | 61.1% / 35.5% (18) | 100.0% / 33.3% (1) | 0.0% / 16.7% (1) | – | 29.4% of 109 | 23.3% of 30 | 0 / 32 (+0.14) | 0 / 13 (+0.53) |
| veteran | 70.0% / 46.9% (20) | – | – | – | 26.0% of 50 | – | 13 (−0.28) / 0 | – |
| augur | 31.2% / 43.1% (16) | – | 18.8% / 17.9% (16) | – | 46.7% of 15 | 33.3% of 6 | 9 (−0.42) / 2 (+0.14) | 5 (−0.48) / 2 (+0.14) |
| registrar | – | – | 0.0% / 16.7% (25) | – | 0.0% of 1 | 100.0% of 6 | 65 (−0.06) / 0 | 33 (−0.07) / 1 (+0.11) |
| executor | – | – | – | – | – | – | 74 (−0.06) / 0 | 38 (−0.06) / 0 |
| nightwatch | 45.8% / 35.4% (24) | – | – | – | 27.5% of 40 | 0.0% of 31 | 6 (−0.26) / 1 (+0.33) | 0 / 2 (+0.06) |
| refusal | – | – | – | – | – | – | 0 / 1 (+0.18) | 0 / 7 (+0.14) |
| trace | – | – | – | 0.0% / 37.5% (1) | – | – | – | – |
| sexton | – | – | – | – | – | – | 2 (−0.06) / 0 | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibix5+nightwatchx4+sightingx7+tracex2 | 16 | 1.77 | 4.84 | – | – | – | – | – | 4 |
| item:alibix3+lamplighterx3+nightwatchx3+sightingx6 | 25 | 1.71 | 5.74 | – | – | – | – | – | 3 |
| item:alibix6+nightwatchx3+sightingx7 | 16 | 1.71 | 3.20 | – | – | −1.79 (2) | – | – | 3 |
| core:clerk+confessorx2+magistratex3+monitorx4+rumormonger+seerx2+surveyor | 18 | 1.64 | 3.84 | – | +0.45 (2) | – | 0.0% | 0.0% | 4 |
| core:alibix4+archivist+augur+confessor+gravedigger+locationx6+nightwatchx3+psychologistx2+rumormonger+sightingx3+surveyor+veteran | 18 | 1.63 | 2.78 | – | – | – | – | – | 0 |
| item:dowserx5 | 73 | 1.61 | 4.44 | +2.26 (2) | +0.15 (1) | −1.50 (6) | 66.7% | 50.0% | 52 |
| item:alibix4+lamplighter+nightwatchx2+refusal+sightingx7 | 18 | 1.61 | 3.28 | – | – | – | – | – | 0 |
| item:alibix4+nightwatchx3+sightingx6 | 18 | 1.49 | 2.94 | – | – | −1.24 (2) | – | – | 5 |
| item:alibix4+nightwatchx3+sightingx2 | 18 | 1.43 | 4.30 | – | – | −0.40 (2) | – | – | 2 |
| item:alibix4+nightwatchx3+sightingx3 | 27 | 1.41 | 5.07 | – | – | −0.52 (2) | – | – | 3 |
| item:alibix6+nightwatchx2+sightingx8 | 18 | 1.39 | 3.13 | – | – | −0.98 (1) | – | – | 4 |
| item:alibix2+lamplighter+nightwatchx2+refusal+sightingx3 | 18 | 1.36 | 2.86 | – | – | −0.65 (2) | – | – | 0 |
| item:alibix2+lamplighterx3+nightwatchx2+refusal+sightingx8 | 23 | 1.31 | 2.43 | – | – | −1.12 (3) | – | – | 3 |
| item:alibix3+nightwatchx2+sightingx5+tracex2 | 18 | 1.30 | 3.72 | – | – | – | – | – | 6 |
| item:alibix3+lamplighter+nightwatchx2+refusal+sightingx3 | 18 | 1.30 | 3.60 | – | – | −0.61 (2) | – | – | 0 |
| item:alibi+lamplighterx2+nightwatchx2+sightingx8 | 18 | 1.30 | 3.39 | – | – | −0.62 (3) | – | – | 2 |
| core:alibix4+archivist+confessorx2+dowser+gravedigger+rumormongerx2+sightingx6+surveyor+trace | 17 | 1.29 | 5.46 | +1.70 (2) | – | – | 100.0% | 50.0% | 2 |
| item:alibix3+nightwatchx2+sightingx4+trace | 36 | 1.29 | 4.05 | – | – | −0.70 (4) | – | – | 4 |
| item:alibix2+lamplighterx4+refusal+sightingx8+trace | 18 | 1.28 | 4.73 | – | – | – | – | – | 4 |
| item:alibix3+nightwatchx2+sightingx5 | 18 | 1.27 | 3.12 | +1.13 (1) | – | −0.77 (2) | 100.0% | 50.0% | 0 |
| item:alibix2+lamplighterx4+refusalx2+sightingx14+trace | 13 | 1.27 | 3.31 | – | – | – | – | – | 4 |
| item:alibix3+nightwatchx2+sightingx4+tracex2 | 18 | 1.26 | 4.01 | – | – | – | – | – | 6 |
| item:alibi+lamplighterx3+nightwatchx2+refusal+sightingx8+trace | 18 | 1.25 | 3.77 | +0.46 (1) | – | – | 100.0% | 50.0% | 4 |
| item:alibix5+nightwatchx4+sightingx5+tracex2 | 17 | 1.25 | 4.59 | – | – | – | – | – | 3 |
| item:alibi+coverage+lamplighterx3+nightwatchx3+refusal+sightingx2+tracex2 | 18 | 1.25 | 2.34 | – | – | −2.34 (1) | – | – | 4 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:augur+dowserx3+rumormonger+surveyor | 14 | 0.37 | 2.34 | +0.21 (2) | – | −0.11 (2) | 100.0% | 100.0% | 3 |
| npc:archivist+clerk+psychologistx2 | 12 | 0.33 | 0.91 | – | – | – | – | – | 3 |
| npc:chronicler+dowser+rumormonger | 23 | 0.29 | 0.72 | +0.36 (6) | +0.45 (2) | −0.20 (3) | 75.0% | 81.2% | 5 |
| npc:dowser+nightwatch+psychologist | 37 | 0.28 | 1.18 | +0.29 (3) | +0.12 (2) | – | 60.0% | 33.3% | 11 |
| player:archivist+dowser+sightingx2 | 11 | 0.28 | 1.32 | +0.10 (5) | – | – | 100.0% | 33.3% | 3 |
| npc:archivist+dowser+surveyor | 39 | 0.24 | 1.01 | – | +0.48 (9) | – | 0.0% | 0.0% | 8 |
| npc:archivist+dowser+magistrate+registrar+rumormonger+secret_claim | 51 | 0.23 | 1.03 | +0.07 (3) | +0.13 (3) | – | 50.0% | 30.6% | 7 |
| player:contextx4+sighting+tracex2 | 12 | 0.22 | 0.42 | – | – | – | – | – | 10 |
| npc:archivist+dowserx2+rumormonger+surveyor+trace | 27 | 0.21 | 0.65 | – | +0.57 (2) | – | 0.0% | 0.0% | 9 |
| player:chronicler+rumormonger | 12 | 0.21 | 0.52 | – | – | – | – | – | 6 |
| player:contextx3+dowser+sighting+trace | 21 | 0.20 | 0.40 | +0.07 (2) | +0.06 (4) | – | 33.3% | 18.3% | 13 |
| player:archivist+registrar | 28 | 0.20 | 0.72 | +0.15 (5) | +0.08 (2) | −0.17 (1) | 71.4% | 35.7% | 10 |
| npc:magistrate+surveyor | 15 | 0.19 | 1.11 | +0.10 (1) | +0.12 (1) | −0.49 (1) | 50.0% | 41.7% | 6 |
| npc:chronicler+nightwatchx2+rumormonger | 19 | 0.19 | 0.52 | +0.14 (2) | – | −0.22 (2) | 100.0% | 83.3% | 8 |
| npc:archivist+magistrate | 17 | 0.19 | 0.83 | +0.19 (1) | +0.83 (1) | −0.13 (2) | 50.0% | 66.7% | 6 |
| npc:dowser+rumormonger | 56 | 0.18 | 0.96 | +0.30 (11) | +0.08 (8) | −0.08 (7) | 57.9% | 39.8% | 12 |
| player:alibi+contextx5+sighting+trace | 15 | 0.18 | 0.26 | – | – | – | – | – | 0 |
| npc:dowser+nightwatchx2+surveyor | 29 | 0.18 | 0.97 | +0.13 (6) | +0.06 (4) | −0.07 (4) | 60.0% | 55.7% | 8 |
| player:archivist+contextx3+magistrate+refusal+sighting+tracex2 | 26 | 0.18 | 0.80 | +0.07 (1) | – | – | 100.0% | 40.0% | 10 |
| npc:chronicler+dowserx2 | 18 | 0.17 | 0.55 | – | +0.14 (4) | −0.09 (1) | 0.0% | 17.5% | 4 |
| player:alibi+contextx4+seer+sighting+trace | 14 | 0.17 | 0.45 | +0.06 (1) | +0.06 (3) | – | 25.0% | 37.5% | 0 |
| npc:dowserx3+rumormonger | 28 | 0.17 | 0.62 | – | +0.06 (2) | −0.16 (8) | 0.0% | 50.0% | 13 |
| player:archivist+dowser | 70 | 0.17 | 1.51 | +0.07 (15) | +0.18 (10) | −0.14 (2) | 60.0% | 23.8% | 10 |
| npc:dowserx2+nightwatchx2+rumormonger+surveyor | 19 | 0.16 | 0.35 | +0.14 (3) | +0.35 (1) | −0.06 (3) | 75.0% | 54.2% | 3 |
| player:alibi+contextx2+seer+sighting+trace | 22 | 0.16 | 0.29 | +0.10 (2) | +0.06 (1) | – | 66.7% | 31.7% | 0 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 1 — seeds 100012 (timeout)
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 391.3 | 786.5 | 1542.3 |

Slowest seeds: 100035 (10 NPCs bot, 1542 s), 100138 (10 NPCs bot, 1356 s), 100132 (10 NPCs bot, 1279 s), 100030 (10 NPCs bot, 1221 s), 100001 (10 NPCs bot, 1114 s), 100057 (10 NPCs bot, 1079 s), 100084 (10 NPCs bot, 959 s), 100068 (10 NPCs bot, 934 s), 100014 (10 NPCs bot, 873 s), 100090 (10 NPCs bot, 863 s), 100013 (10 NPCs bot, 828 s), 100077 (10 NPCs bot, 805 s), 100039 (10 NPCs bot, 799 s), 100092 (10 NPCs bot, 798 s), 100028 (10 NPCs bot, 792 s), 100073 (10 NPCs bot, 787 s), 100096 (10 NPCs bot, 774 s), 100003 (10 NPCs bot, 750 s), 100010 (10 NPCs bot, 733 s), 100072 (10 NPCs bot, 727 s)

