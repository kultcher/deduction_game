# Balance sweep report

Records: 300 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `d3755bd058`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, passive | 300 | 33.0% (27.9%–38.5%) | 4.87 | 1.31 | 1.26 | 2.82 | 1.7% | 0.18 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, passive | 10.92 | 10.5% | 35.0% | 5.04 | 23.2% | 23.3% | 19.9% |

### End reasons and solvability

**10 NPCs, passive** (n=300)

- No good soul remains.: 107 (35.7%)
- The Demon's host was executed.: 99 (33.0%)
- Only two townsfolk remain and the Demon still walks among them.: 94 (31.3%)
- Demon evidence on the board: 78.0% of games; good win rate 35.9% of 234
- Demon evidence reachable: 100.0% of games; good win rate 33.0% of 300
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, passive

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 97 | 47.4% | 203 | 26.1% | +21.3 (+9.7 to +32.9) **\*** |
| dowser | 114 | 43.0% | 186 | 26.9% | +16.1 (+5.0 to +27.2) **\*** |
| medium | 90 | 22.2% | 210 | 37.6% | -15.4 (-26.2 to -4.6) **\*** |
| psychologist | 55 | 21.8% | 245 | 35.5% | -13.7 (-26.1 to -1.2) **\*** |
| archivist | 155 | 37.4% | 145 | 28.3% | +9.1 (-1.4 to +19.7) |
| surveyor | 161 | 29.2% | 139 | 37.4% | -8.2 (-18.9 to +2.5) |
| veteran | 62 | 27.4% | 238 | 34.5% | -7.0 (-19.7 to +5.6) |
| clerk | 175 | 30.3% | 125 | 36.8% | -6.5 (-17.4 to +4.3) |
| registrar | 144 | 29.9% | 156 | 35.9% | -6.0 (-16.6 to +4.6) |
| martyr | 72 | 37.5% | 228 | 31.6% | +5.9 (-6.8 to +18.6) |
| seer | 66 | 36.4% | 234 | 32.1% | +4.3 (-8.7 to +17.4) |
| chronicler | 57 | 29.8% | 243 | 33.7% | -3.9 (-17.2 to +9.4) |
| augur | 71 | 35.2% | 229 | 32.3% | +2.9 (-9.8 to +15.6) |
| executor | 54 | 35.2% | 246 | 32.5% | +2.7 (-11.4 to +16.7) |
| lamplighter | 83 | 31.3% | 217 | 33.6% | -2.3 (-14.1 to +9.5) |
| gravedigger | 101 | 31.7% | 199 | 33.7% | -2.0 (-13.2 to +9.2) |
| rumormonger | 183 | 32.2% | 117 | 34.2% | -1.9 (-12.9 to +9.0) |
| sexton | 68 | 33.8% | 232 | 32.8% | +1.1 (-11.7 to +13.8) |
| confessor | 86 | 32.6% | 214 | 33.2% | -0.6 (-12.4 to +11.1) |
| monitor | 66 | 33.3% | 234 | 32.9% | +0.4 (-12.4 to +13.3) |
| magistrate | 64 | 32.8% | 236 | 33.1% | -0.2 (-13.2 to +12.7) |
| warden | 76 | 32.9% | 224 | 33.0% | -0.1 (-12.4 to +12.1) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling | 153 | 38.6% | 147 | 27.2% | +11.4 (+0.8 to +21.9) **\*** |
| poisoner | 152 | 28.9% | 148 | 37.2% | -8.2 (-18.8 to +2.4) |
| scion | 137 | 32.1% | 163 | 33.7% | -1.6 (-12.3 to +9.0) |
| revenant | 158 | 32.3% | 142 | 33.8% | -1.5 (-12.2 to +9.1) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| unrequited | 70 | 38.6% | 230 | 31.3% | +7.3 (-5.6 to +20.1) |
| delusional | 77 | 28.6% | 223 | 34.5% | -6.0 (-17.8 to +5.9) |
| ill_omened | 77 | 32.5% | 223 | 33.2% | -0.7 (-12.9 to +11.4) |
| marked | 76 | 32.9% | 224 | 33.0% | -0.1 (-12.4 to +12.1) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 3 night-walkers | 146 | 28.8% | 154 | 37.0% | -8.2 (-18.8 to +2.3) |
| 5 night-walkers | 53 | 37.7% | 247 | 32.0% | +5.8 (-8.5 to +20.0) |
| 4 night-walkers | 101 | 36.6% | 199 | 31.2% | +5.5 (-5.9 to +16.9) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 183 | 4.1 | 7.1% | 25.1% | 97.8% |
| clerk | 175 | 3.9 | 10.3% | 21.7% | 97.1% |
| surveyor | 161 | 3.9 | 6.8% | 32.9% | 98.1% |
| archivist | 155 | 3.7 | 13.5% | 20.0% | 95.5% |
| registrar | 144 | 2.8 | 36.8% | 15.3% | 93.1% |
| dowser | 114 | 2.0 | 62.3% | 7.9% | 91.2% |
| gravedigger | 101 | 2.4 | 39.6% | 15.8% | 90.1% |
| nightwatch | 97 | 1.9 | 68.0% | 2.1% | 85.6% |
| medium | 90 | 3.0 | 25.6% | 26.7% | 91.1% |
| confessor | 86 | 2.5 | 39.5% | 14.0% | 93.0% |
| lamplighter | 83 | 2.8 | 28.9% | 9.6% | 90.4% |
| warden | 76 | 2.9 | 32.9% | 11.8% | 88.2% |
| martyr | 72 | 3.5 | 8.3% | 15.3% | 90.3% |
| augur | 71 | 2.6 | 40.8% | 5.6% | 85.9% |
| sexton | 68 | 3.1 | 25.0% | 27.9% | 82.4% |
| monitor | 66 | 3.3 | 18.2% | 12.1% | 93.9% |
| seer | 66 | 2.4 | 50.0% | 7.6% | 92.4% |
| magistrate | 64 | 2.5 | 43.8% | 9.4% | 82.8% |
| veteran | 62 | 4.3 | 8.1% | 24.2% | 98.4% |
| chronicler | 57 | 3.4 | 10.5% | 22.8% | 86.0% |
| psychologist | 55 | 3.3 | 25.5% | 25.5% | 83.6% |
| executor | 54 | 3.1 | 22.2% | 14.8% | 92.6% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 74 | 44 | 0.0% | 37.8% |
| gravedigger | 62 | 14 | 1.6% | 50.0% |
| archivist | 61 | 13 | 1.6% | 39.3% |
| surveyor | 59 | 9 | 10.2% | 40.7% |
| dowser | 54 | 19 | 3.7% | 46.3% |
| nightwatch | 48 | 24 | 2.1% | 33.3% |
| lamplighter | 48 | 35 | 0.0% | 56.2% |
| rumormonger | 47 | 9 | 4.3% | 44.7% |
| clerk | 47 | 11 | 2.1% | 48.9% |
| registrar | 44 | 12 | 0.0% | 50.0% |
| medium | 43 | 25 | 0.0% | 53.5% |
| executor | 43 | 9 | 0.0% | 44.2% |
| magistrate | 37 | 8 | 0.0% | 18.9% |
| seer | 36 | 11 | 0.0% | 33.3% |
| augur | 35 | 5 | 0.0% | 40.0% |
| chronicler | 34 | 11 | 0.0% | 38.2% |
| psychologist | 34 | 6 | 0.0% | 32.4% |
| warden | 33 | 30 | 0.0% | 33.3% |
| monitor | 26 | 5 | 0.0% | 50.0% |
| martyr | 12 | 0 | 0.0% | 33.3% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|

## Watch list (Michael, Dec 13)

The items under "Watch in the next sweeps" in docs/balance_sweep.md, with the reference figure where there is one. Claim worth is the public record's (Evil.public_claim_value), the Warden kept apart. Records from before the watch are skipped.

### 10 NPCs, passive (n=300)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 12 | 8.3% | – |
| One kill night survived | 122 | 31.1% | 36% |
| Two or more | 63 | 34.9% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 477 | 294 | 61.6% | 65% |
| Mid claim (worth 3) | 712 | 303 | 42.6% | 41% |
| Low claim (worth 2) | 312 | 100 | 32.1% | – |
| Claim worth nothing now (spent, Martyr, ...) | 2187 | 344 | 15.7% | – |
| The Warden | 100 | 49 | 49.0% | 22% |
| Never claimed | 1863 | 143 | 7.7% | 8% |

- Strong good claimants hanged: 32 of 389 (8.2%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 1.31 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 135, Minion 222, both 0, neither 35 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.55 a game; window alibis for the nominee: 0.02 a game; other exonerations: 0.49 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 49.
- Readings about others doubted: 0.60 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 21.93 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.09 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 136 of 210 (64.8%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, passive (n=300 games, 11739 good votes)

- Yes: 4899 (41.7%). Close: 1312 (11.2%). Pivotal: 2152 (18.3%); close and pivotal: 259 (2.2%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 4814 | 1200 |
| town_pressure | 905 | 229 |
| shared_execution_priority | 834 | 136 |
| prefers_block | 325 | 68 |
| player_votes_no | 295 | 75 |
| self_nomination | 240 | 8 |
| revenant_curse | 78 | 9 |
| gravedigger_wants_hanging | 53 | 10 |
| trusts_nominee | 37 | 14 |
| ill_omened_cost | 24 | 8 |
| resentment | 18 | 5 |

## Marked watch

- Games with Marked dealt: 76; with an evil Marked claim: 26.
- (a) The real holder was never hanged: 22 of 26 games with an evil Marked claim; 63 of 76 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 1 | +0.145 | 1 | 0 | 0 |
| Minion | 3 | -0.034 | 1 | 2 | 3 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (300 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 6160 | 0.40 | 4.21 | +0.45 (911) | +0.30 (1140) | −0.34 (895) | 44.4% | 36.2% | 967 |
| veteran | 779 | 0.32 | 1.60 | +0.57 (83) | +0.56 (53) | −0.18 (104) | 61.0% | 47.7% | 306 |
| gravedigger | 3665 | 0.31 | 4.48 | +0.17 (305) | +0.14 (514) | −0.23 (292) | 37.2% | 36.9% | 1611 |
| archivist | 28813 | 0.28 | 4.68 | +0.61 (1428) | +0.54 (2603) | −0.18 (6303) | 35.4% | 37.4% | 7114 |
| chronicler | 4635 | 0.27 | 3.43 | +0.31 (504) | +0.27 (451) | −0.21 (463) | 52.8% | 46.5% | 2002 |
| martyr | 1758 | 0.26 | 2.52 | – | – | −0.17 (317) | – | – | 638 |
| rumormonger | 31299 | 0.25 | 5.51 | +0.15 (6896) | +0.14 (9319) | −0.38 (1450) | 42.5% | 39.4% | 7182 |
| monitor | 2178 | 0.25 | 4.32 | +0.20 (259) | +0.17 (392) | −0.17 (292) | 39.8% | 37.2% | 436 |
| warden | 12 | 0.24 | 1.09 | +0.07 (3) | +0.07 (4) | – | 42.9% | 37.5% | 1 |
| surveyor | 24458 | 0.23 | 4.90 | +0.24 (3565) | +0.21 (4666) | −0.18 (3112) | 43.3% | 38.5% | 5588 |
| augur | 676 | 0.21 | 1.52 | +0.26 (69) | +0.19 (81) | −0.14 (66) | 46.0% | 40.7% | 274 |
| confessor | 6290 | 0.21 | 2.91 | +0.15 (1043) | +0.14 (2052) | −0.37 (487) | 33.7% | 33.9% | 1283 |
| magistrate | 2630 | 0.21 | 2.59 | +0.20 (247) | +0.16 (392) | −0.20 (342) | 38.7% | 39.1% | 962 |
| secret_claim | 9415 | 0.20 | 5.73 | – | – | −0.11 (1914) | – | – | 3035 |
| sighting | 978 | 0.17 | 2.39 | +0.23 (66) | +0.18 (69) | −0.12 (170) | 48.9% | 34.6% | 103 |
| claim | 4101 | 0.15 | 5.28 | – | – | −0.16 (149) | – | – | 267 |
| nightwatch | 205 | 0.15 | 0.83 | +0.26 (29) | +0.20 (14) | −0.12 (38) | 67.4% | 36.3% | 3 |
| psychologist | 865 | 0.14 | 1.49 | +0.29 (21) | +0.37 (52) | −0.11 (68) | 28.8% | 33.4% | 262 |
| clerk | 15828 | 0.11 | 4.95 | +0.07 (2625) | +0.07 (4191) | −0.20 (970) | 38.5% | 35.2% | 2694 |
| seer | 1371 | 0.11 | 0.86 | +0.09 (116) | +0.11 (376) | −0.08 (234) | 23.6% | 34.2% | 111 |
| registrar | 415 | 0.07 | 1.49 | +0.13 (4) | +0.13 (7) | −0.93 (1) | 36.4% | 38.5% | 3 |
| executor | 607 | 0.06 | 1.02 | – | – | – | – | – | 1 |
| sexton | 14 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 3539 | 0.41 | 4.21 | +0.45 (510) | +0.32 (690) | −0.33 (496) | 42.5% | 34.8% | 565 |
| gravedigger | 2294 | 0.32 | 4.42 | +0.19 (191) | +0.16 (302) | −0.24 (165) | 38.7% | 38.3% | 1084 |
| veteran | 451 | 0.30 | 1.60 | +0.55 (45) | +0.50 (22) | −0.17 (55) | 67.2% | 53.9% | 217 |
| chronicler | 2497 | 0.29 | 3.12 | +0.34 (242) | +0.27 (220) | −0.21 (231) | 52.4% | 48.6% | 1199 |
| archivist | 10827 | 0.28 | 4.68 | +0.61 (478) | +0.53 (779) | −0.17 (2155) | 38.0% | 39.3% | 3647 |
| rumormonger | 11707 | 0.26 | 5.51 | +0.15 (2361) | +0.13 (2861) | −0.36 (502) | 45.2% | 42.4% | 3712 |
| monitor | 1811 | 0.25 | 4.32 | +0.20 (219) | +0.18 (332) | −0.17 (245) | 39.7% | 37.6% | 355 |
| martyr | 768 | 0.25 | 2.52 | – | – | −0.17 (120) | – | – | 336 |
| surveyor | 8894 | 0.23 | 4.90 | +0.25 (1196) | +0.21 (1420) | −0.19 (1006) | 45.7% | 41.6% | 2905 |
| warden | 11 | 0.22 | 1.09 | +0.07 (3) | +0.07 (4) | – | 42.9% | 37.5% | 1 |
| confessor | 4676 | 0.21 | 2.56 | +0.15 (746) | +0.14 (1572) | −0.41 (359) | 32.2% | 33.4% | 989 |
| augur | 343 | 0.20 | 1.52 | +0.22 (33) | +0.17 (33) | −0.13 (32) | 50.0% | 46.3% | 161 |
| secret_claim | 4118 | 0.20 | 5.64 | – | – | −0.11 (726) | – | – | 1714 |
| magistrate | 1809 | 0.20 | 2.59 | +0.20 (169) | +0.15 (283) | −0.23 (233) | 37.4% | 39.0% | 655 |
| claim | 1769 | 0.17 | 5.28 | – | – | −0.18 (88) | – | – | 176 |
| sighting | 892 | 0.17 | 2.39 | +0.22 (56) | +0.18 (64) | −0.12 (156) | 46.7% | 34.7% | 95 |
| nightwatch | 182 | 0.15 | 0.83 | +0.26 (24) | +0.17 (13) | −0.12 (30) | 64.9% | 36.0% | 3 |
| psychologist | 602 | 0.14 | 1.49 | +0.29 (20) | +0.33 (34) | −0.11 (51) | 37.0% | 35.3% | 195 |
| clerk | 5489 | 0.12 | 4.95 | +0.08 (819) | +0.07 (1271) | −0.22 (297) | 39.2% | 35.6% | 1292 |
| seer | 962 | 0.10 | 0.86 | +0.10 (81) | +0.11 (267) | −0.08 (158) | 23.3% | 32.7% | 69 |
| registrar | 196 | 0.08 | 1.49 | +0.13 (4) | +0.13 (7) | −0.93 (1) | 36.4% | 38.5% | 3 |
| executor | 250 | 0.06 | 1.02 | – | – | – | – | – | 1 |
| sexton | 8 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 48.6% / 44.8% (4324) | – | 28.8% / 30.8% (898) | – | 26.7% of 1170 | 35.8% of 530 | 667 (−0.70) / 141 (+0.28) | 163 (−0.29) / 102 (+1.23) |
| archivist | 50.8% / 42.6% (911) | 0.0% / 43.0% (34) | 4.8% / 29.2% (312) | – | 39.0% of 3675 | 38.0% of 1511 | 267 (−0.19) / 53 (+0.36) | 68 (−0.07) / 80 (+0.36) |
| surveyor | 54.6% / 46.0% (1896) | 31.8% / 38.1% (44) | 21.6% / 29.4% (676) | – | 35.3% of 1994 | 35.8% of 796 | 351 (−0.07) / 6 (+0.22) | 165 (−0.06) / 20 (+1.20) |
| clerk | 47.2% / 38.6% (1393) | 29.7% / 40.5% (145) | 21.4% / 26.6% (552) | – | 13.9% of 755 | 45.5% of 312 | 593 (−0.06) / 89 (+0.21) | 197 (−0.07) / 49 (+0.40) |
| confessor | 45.9% / 40.4% (801) | 25.0% / 43.0% (28) | 24.9% / 29.4% (1489) | – | 32.0% of 490 | 49.3% of 367 | 103 (−0.16) / 61 (+0.27) | 242 (−0.11) / 37 (+0.36) |
| secret_claim | – | – | – | – | 46.3% of 581 | 34.2% of 1337 | 0 / 152 (+0.56) | 0 / 334 (+0.98) |
| dowser | 49.3% / 37.5% (814) | 33.3% / 40.2% (63) | 27.2% / 26.9% (323) | – | 29.3% of 1191 | 26.6% of 320 | 65 (−0.18) / 6 (+0.27) | 42 (−0.07) / 3 (+0.79) |
| chronicler | 61.2% / 53.7% (322) | – | 32.1% / 36.9% (140) | – | 41.6% of 334 | 36.9% of 249 | 105 (−0.44) / 24 (+0.25) | 74 (−0.42) / 50 (+0.74) |
| gravedigger | 54.2% / 53.2% (214) | – | 26.9% / 26.9% (279) | – | 38.7% of 292 | 25.8% of 159 | 95 (−0.15) / 8 (+1.55) | 100 (−0.13) / 25 (+1.73) |
| monitor | 41.2% / 39.3% (408) | 40.0% / 39.6% (15) | 35.2% / 32.0% (128) | – | 38.9% of 470 | 34.9% of 152 | 94 (−0.79) / 73 (+0.24) | 36 (−0.68) / 49 (+0.91) |
| magistrate | 49.8% / 44.6% (215) | 31.2% / 49.6% (16) | 25.8% / 32.7% (221) | – | 38.0% of 397 | 45.1% of 144 | 67 (−0.08) / 2 (+0.20) | 56 (−0.07) / 7 (+0.42) |
| claim | – | – | – | – | 78.8% of 66 | 32.1% of 112 | 12 (−0.07) / 980 (+0.13) | 14 (−0.07) / 409 (+0.25) |
| seer | 33.8% / 36.2% (231) | 33.3% / 34.4% (9) | 0.0% / 24.9% (108) | – | 35.9% of 398 | 33.3% of 36 | 66 (−0.15) / 13 (+0.09) | 0 / 19 (+0.11) |
| sighting | 52.1% / 37.7% (96) | 100.0% / 33.3% (1) | 21.7% / 22.4% (23) | – | 32.2% of 395 | 23.5% of 119 | 5 (−0.70) / 99 (+0.28) | 3 (−0.95) / 54 (+0.29) |
| martyr | – | – | – | – | 34.8% of 287 | – | 4 (−0.07) / 59 (+0.74) | – |
| psychologist | 95.0% / 57.6% (20) | – | 2.9% / 22.1% (34) | – | 37.5% of 72 | 33.8% of 71 | 92 (−0.09) / 0 | 107 (−0.09) / 11 (+0.28) |
| veteran | 66.1% / 52.6% (62) | – | 80.0% / 70.0% (5) | – | 41.6% of 125 | 50.0% of 6 | 32 (−0.50) / 0 | 4 (−0.41) / 0 |
| augur | 47.2% / 49.7% (36) | – | 53.3% / 42.3% (30) | – | 46.3% of 54 | 31.8% of 22 | 15 (−0.31) / 5 (+0.56) | 14 (−0.53) / 6 (+0.26) |
| executor | – | – | – | – | – | – | 155 (−0.06) / 0 | 86 (−0.06) / 0 |
| registrar | 40.0% / 33.3% (5) | 33.3% / 42.9% (6) | – | – | 0.0% of 1 | – | 133 (−0.06) / 0 | 41 (−0.07) / 0 |
| nightwatch | 66.7% / 35.8% (36) | 0.0% / 42.9% (1) | – | – | 23.9% of 109 | 0.0% of 15 | 3 (−0.08) / 5 (+0.46) | 0 / 0 |
| warden | 42.9% / 37.5% (7) | – | – | – | 0.0% of 1 | – | 2 (−0.39) / 0 | – |
| sexton | – | – | – | – | – | – | 5 (−0.06) / 0 | 3 (−0.06) / 0 |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibix3+nightwatchx4+sightingx11 | 18 | 2.66 | 5.19 | – | – | −4.12 (2) | – | – | 4 |
| core:archivist+clerk+dowserx3+gravedigger+magistrate+psychologistx2+rumormonger+secret_claim | 27 | 2.34 | 5.71 | – | – | – | – | – | 3 |
| core:chronicler+dowserx2+rumormonger+secret_claim | 16 | 1.93 | 4.26 | +1.40 (1) | – | – | 100.0% | 50.0% | 9 |
| core:alibix3+archivist+executorx2+gravedigger+lamplighterx3+rumormonger+sightingx5 | 18 | 1.71 | 3.13 | – | – | – | – | – | 4 |
| item:alibix3+lamplighterx5+nightwatchx3+sightingx13 | 18 | 1.68 | 4.40 | – | +0.43 (1) | – | 0.0% | 0.0% | 6 |
| core:archivist+clerk+psychologist+registrarx4+surveyor | 14 | 1.56 | 2.49 | – | – | −1.53 (4) | – | – | 4 |
| core:confessorx2+dowserx2+registrarx3+rumormonger+secret_claim+surveyor | 17 | 1.54 | 3.70 | – | +0.26 (1) | −1.63 (3) | 0.0% | 40.0% | 0 |
| item:alibix4+lamplighterx3+nightwatchx3+sightingx8 | 17 | 1.52 | 4.31 | – | +0.23 (1) | – | 0.0% | 50.0% | 2 |
| item:alibix2+nightwatchx4+sightingx8 | 35 | 1.50 | 3.82 | – | – | −1.66 (3) | – | – | 5 |
| item:alibix7+nightwatchx4+sightingx4 | 17 | 1.50 | 2.64 | – | – | – | – | – | 4 |
| core:archivist+confessorx2+magistratex3+monitorx3+rumormonger+surveyor | 17 | 1.49 | 2.65 | – | +1.14 (2) | – | 0.0% | 0.0% | 6 |
| item:alibix5+nightwatchx2+sightingx8 | 27 | 1.47 | 3.51 | – | – | −0.94 (1) | – | – | 4 |
| item:alibix4+nightwatchx2+sightingx7 | 26 | 1.47 | 4.50 | – | – | −1.22 (3) | – | – | 4 |
| core:alibix3+archivist+clerk+confessorx3+lamplighterx2+magistrate+nightwatchx2+secret_claim+seerx4+sightingx4+surveyor | 18 | 1.46 | 4.12 | +2.54 (1) | – | – | 100.0% | 100.0% | 3 |
| item:alibix2+nightwatchx4+sightingx11 | 18 | 1.45 | 3.76 | – | – | – | – | – | 5 |
| item:alibix4+lamplighterx2+nightwatchx2+sightingx4 | 18 | 1.43 | 4.21 | – | – | −0.77 (6) | – | – | 2 |
| item:alibix3+nightwatchx2+sightingx9 | 16 | 1.42 | 2.74 | – | – | – | – | – | 4 |
| item:alibix4+nightwatchx3+sightingx7 | 35 | 1.41 | 5.81 | – | +0.06 (1) | −1.14 (3) | 0.0% | 25.0% | 2 |
| item:claimx2+dowserx3 | 144 | 1.40 | 4.07 | +1.15 (6) | +1.25 (26) | −1.64 (24) | 18.8% | 35.0% | 26 |
| item:alibix6+nightwatchx4+sightingx9 | 36 | 1.39 | 5.76 | – | – | −2.62 (1) | – | – | 3 |
| item:alibix5+nightwatchx2+sightingx9 | 18 | 1.37 | 3.36 | – | – | – | – | – | 2 |
| item:alibix4+nightwatchx4+sightingx8 | 18 | 1.35 | 5.95 | – | – | −1.74 (1) | – | – | 3 |
| item:alibix3+lamplighterx3+nightwatchx2+sightingx4 | 27 | 1.34 | 3.65 | – | – | −0.97 (2) | – | – | 1 |
| item:alibix3+lamplighterx3+nightwatchx2+sightingx5 | 26 | 1.28 | 2.47 | – | – | −0.55 (1) | – | – | 0 |
| item:alibix5+nightwatchx3+sightingx7 | 26 | 1.27 | 3.79 | – | – | – | – | – | 4 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:chronicler+rumormongerx2 | 11 | 0.86 | 3.39 | – | – | – | – | – | 4 |
| npc:archivist+augur+dowserx3+gravedigger+lamplighterx2+registrar+rumormonger | 15 | 0.66 | 2.31 | +0.55 (2) | – | – | 100.0% | 75.0% | 3 |
| npc:augurx2+dowserx2 | 12 | 0.60 | 2.10 | – | +0.07 (1) | −0.83 (2) | 0.0% | 33.3% | 5 |
| npc:rumormonger+seerx2+surveyor | 12 | 0.52 | 2.06 | – | +0.08 (1) | – | 0.0% | 0.0% | 6 |
| npc:chronicler+clerk+dowserx2 | 13 | 0.44 | 1.69 | – | +0.20 (2) | – | 0.0% | 0.0% | 5 |
| npc:archivist+dowser+registrar+surveyor | 60 | 0.41 | 2.18 | +0.16 (13) | – | −0.10 (2) | 100.0% | 47.7% | 0 |
| npc:confessor+dowser+registrar | 62 | 0.41 | 3.33 | +0.17 (3) | – | −0.18 (5) | 100.0% | 38.9% | 12 |
| npc:augur+dowser | 18 | 0.40 | 1.20 | – | +0.13 (4) | −0.11 (3) | 0.0% | 26.4% | 2 |
| npc:dowser+registrar+rumormonger+surveyor | 39 | 0.32 | 1.37 | – | – | −0.28 (8) | – | – | 7 |
| npc:archivist+nightwatch+sighting | 34 | 0.32 | 2.36 | +0.10 (3) | +0.10 (4) | −0.07 (2) | 42.9% | 48.6% | 15 |
| npc:augurx5+monitorx2+registrar | 14 | 0.31 | 0.76 | +0.38 (2) | +0.28 (1) | −0.51 (2) | 66.7% | 77.8% | 5 |
| npc:magistrate+rumormonger | 23 | 0.31 | 2.36 | +0.19 (4) | – | −0.10 (1) | 100.0% | 58.3% | 6 |
| npc:archivist+claim+registrar+surveyor | 14 | 0.31 | 1.33 | – | – | – | – | – | 0 |
| npc:archivist+confessorx2+magistrate+monitor | 26 | 0.31 | 1.80 | +0.19 (3) | +0.13 (2) | – | 60.0% | 33.3% | 4 |
| npc:chronicler+confessorx3 | 18 | 0.30 | 0.93 | – | +0.27 (1) | −0.80 (1) | 0.0% | 50.0% | 10 |
| npc:nightwatchx3+veteran | 13 | 0.30 | 1.48 | +0.22 (2) | +0.79 (2) | −0.33 (1) | 50.0% | 36.7% | 2 |
| npc:archivist+claim+confessor+registrar | 45 | 0.29 | 1.77 | – | +0.07 (1) | −0.08 (10) | 0.0% | 50.0% | 7 |
| npc:archivist+magistrate+rumormonger | 29 | 0.29 | 0.80 | +0.16 (5) | +0.11 (2) | −0.21 (1) | 71.4% | 41.4% | 4 |
| npc:archivist+confessor+seer | 11 | 0.29 | 1.24 | – | – | – | – | – | 4 |
| npc:archivist+registrar+rumormonger | 10 | 0.29 | 0.98 | +0.12 (1) | – | – | 100.0% | 50.0% | 5 |
| npc:confessor+dowser+monitor | 21 | 0.28 | 0.62 | – | +0.36 (2) | −0.29 (3) | 0.0% | 50.0% | 10 |
| npc:archivist+claim+dowser | 16 | 0.28 | 2.51 | +0.07 (3) | +0.09 (6) | – | 33.3% | 23.1% | 1 |
| npc:lamplighterx4+registrar | 19 | 0.28 | 1.10 | +0.19 (2) | +0.22 (1) | – | 66.7% | 27.8% | 7 |
| npc:augurx3+dowserx2 | 12 | 0.28 | 1.60 | +1.60 (1) | +0.17 (1) | −0.17 (1) | 50.0% | 66.7% | 5 |
| npc:augur+registrar | 10 | 0.28 | 0.75 | – | +0.39 (2) | – | 0.0% | 12.5% | 6 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, passive | 140.6 | 313.7 | 589.0 |

Slowest seeds: 100155 (10 NPCs passive, 589 s), 100043 (10 NPCs passive, 581 s), 100157 (10 NPCs passive, 581 s), 100088 (10 NPCs passive, 572 s), 100000 (10 NPCs passive, 546 s), 100032 (10 NPCs passive, 531 s), 100151 (10 NPCs passive, 506 s), 100253 (10 NPCs passive, 503 s), 100167 (10 NPCs passive, 466 s), 100150 (10 NPCs passive, 446 s), 100001 (10 NPCs passive, 439 s), 100138 (10 NPCs passive, 434 s), 100007 (10 NPCs passive, 424 s), 100028 (10 NPCs passive, 423 s), 100265 (10 NPCs passive, 417 s), 100104 (10 NPCs passive, 409 s), 100210 (10 NPCs passive, 408 s), 100162 (10 NPCs passive, 407 s), 100145 (10 NPCs passive, 376 s), 100069 (10 NPCs passive, 373 s)

