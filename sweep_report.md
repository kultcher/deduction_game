# Balance sweep report

Records: 300 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `f48a63821c`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, passive | 300 | 35.3% (30.1%–40.9%) | 4.96 | 1.21 | 1.29 | 2.82 | 2.0% | 0.17 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, passive | 12.09 | 8.5% | 38.8% | 5.50 | 19.2% | 19.0% | 16.4% |

### End reasons and solvability

**10 NPCs, passive** (n=300)

- The Demon's host was executed.: 106 (35.3%)
- No good soul remains.: 99 (33.0%)
- Only two townsfolk remain and the Demon still walks among them.: 95 (31.7%)
- Demon evidence on the board: 77.0% of games; good win rate 40.7% of 231
- Demon evidence reachable: 100.0% of games; good win rate 35.3% of 300
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, passive

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 97 | 54.6% | 203 | 26.1% | +28.5 (+16.9 to +40.1) **\*** |
| medium | 90 | 24.4% | 210 | 40.0% | -15.6 (-26.6 to -4.5) **\*** |
| dowser | 114 | 43.9% | 186 | 30.1% | +13.8 (+2.5 to +25.0) **\*** |
| surveyor | 161 | 29.2% | 139 | 42.4% | -13.3 (-24.1 to -2.4) **\*** |
| psychologist | 55 | 25.5% | 245 | 37.6% | -12.1 (-25.1 to +0.9) |
| lamplighter | 83 | 43.4% | 217 | 32.3% | +11.1 (-1.2 to +23.5) |
| augur | 71 | 28.2% | 229 | 37.6% | -9.4 (-21.6 to +2.8) |
| seer | 66 | 28.8% | 234 | 37.2% | -8.4 (-20.9 to +4.2) |
| chronicler | 57 | 42.1% | 243 | 33.7% | +8.4 (-5.8 to +22.5) |
| monitor | 66 | 40.9% | 234 | 33.8% | +7.1 (-6.2 to +20.5) |
| martyr | 72 | 30.6% | 228 | 36.8% | -6.3 (-18.6 to +6.1) |
| veteran | 62 | 30.6% | 238 | 36.6% | -5.9 (-18.9 to +7.1) |
| confessor | 86 | 31.4% | 214 | 36.9% | -5.5 (-17.3 to +6.2) |
| clerk | 175 | 33.1% | 125 | 38.4% | -5.3 (-16.3 to +5.8) |
| archivist | 155 | 37.4% | 145 | 33.1% | +4.3 (-6.5 to +15.1) |
| registrar | 144 | 33.3% | 156 | 37.2% | -3.8 (-14.7 to +7.0) |
| magistrate | 64 | 37.5% | 236 | 34.7% | +2.8 (-10.6 to +16.1) |
| executor | 54 | 37.0% | 246 | 35.0% | +2.1 (-12.1 to +16.3) |
| warden | 76 | 36.8% | 224 | 34.8% | +2.0 (-10.5 to +14.5) |
| gravedigger | 101 | 36.6% | 199 | 34.7% | +2.0 (-9.5 to +13.5) |
| sexton | 68 | 33.8% | 232 | 35.8% | -2.0 (-14.8 to +10.9) |
| rumormonger | 183 | 36.1% | 117 | 34.2% | +1.9 (-9.2 to +12.9) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| poisoner | 152 | 28.3% | 148 | 42.6% | -14.3 (-25.0 to -3.6) **\*** |
| scion | 137 | 41.6% | 163 | 30.1% | +11.5 (+0.7 to +22.4) **\*** |
| changeling | 153 | 36.6% | 147 | 34.0% | +2.6 (-8.2 to +13.4) |
| revenant | 158 | 35.4% | 142 | 35.2% | +0.2 (-10.6 to +11.1) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| ill_omened | 77 | 50.6% | 223 | 30.0% | +20.6 (+7.9 to +33.3) **\*** |
| delusional | 77 | 28.6% | 223 | 37.7% | -9.1 (-21.0 to +2.8) |
| marked | 76 | 30.3% | 224 | 37.1% | -6.8 (-18.9 to +5.3) |
| unrequited | 70 | 31.4% | 230 | 36.5% | -5.1 (-17.6 to +7.4) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 4 night-walkers | 101 | 40.6% | 199 | 32.7% | +7.9 (-3.7 to +19.5) |
| 3 night-walkers | 146 | 32.9% | 154 | 37.7% | -4.8 (-15.6 to +6.0) |
| 5 night-walkers | 53 | 32.1% | 247 | 36.0% | -4.0 (-17.9 to +10.0) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 183 | 4.0 | 7.1% | 22.4% | 98.4% |
| clerk | 175 | 3.9 | 12.0% | 21.1% | 97.1% |
| surveyor | 161 | 3.9 | 9.3% | 25.5% | 96.9% |
| archivist | 155 | 3.5 | 18.1% | 23.9% | 95.5% |
| registrar | 144 | 2.7 | 36.8% | 10.4% | 91.7% |
| dowser | 114 | 2.0 | 63.2% | 8.8% | 93.0% |
| gravedigger | 101 | 2.6 | 40.6% | 8.9% | 92.1% |
| nightwatch | 97 | 2.0 | 60.8% | 1.0% | 86.6% |
| medium | 90 | 3.1 | 18.9% | 25.6% | 93.3% |
| confessor | 86 | 2.4 | 41.9% | 11.6% | 93.0% |
| lamplighter | 83 | 2.8 | 28.9% | 12.0% | 91.6% |
| warden | 76 | 2.9 | 28.9% | 9.2% | 86.8% |
| martyr | 72 | 4.1 | 6.9% | 20.8% | 91.7% |
| augur | 71 | 2.5 | 38.0% | 4.2% | 78.9% |
| sexton | 68 | 3.1 | 22.1% | 26.5% | 89.7% |
| monitor | 66 | 3.2 | 21.2% | 10.6% | 87.9% |
| seer | 66 | 2.6 | 51.5% | 9.1% | 92.4% |
| magistrate | 64 | 2.5 | 42.2% | 10.9% | 85.9% |
| veteran | 62 | 4.3 | 8.1% | 29.0% | 96.8% |
| chronicler | 57 | 3.4 | 12.3% | 19.3% | 82.5% |
| psychologist | 55 | 3.5 | 20.0% | 21.8% | 90.9% |
| executor | 54 | 3.1 | 22.2% | 16.7% | 94.4% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 75 | 44 | 0.0% | 46.7% |
| gravedigger | 62 | 14 | 1.6% | 41.9% |
| surveyor | 61 | 9 | 11.5% | 37.7% |
| archivist | 61 | 13 | 1.6% | 41.0% |
| dowser | 54 | 19 | 3.7% | 51.9% |
| lamplighter | 49 | 35 | 0.0% | 38.8% |
| nightwatch | 47 | 24 | 2.1% | 34.0% |
| clerk | 47 | 11 | 2.1% | 51.1% |
| rumormonger | 47 | 9 | 4.3% | 38.3% |
| registrar | 45 | 12 | 0.0% | 57.8% |
| medium | 43 | 25 | 0.0% | 58.1% |
| executor | 43 | 9 | 0.0% | 44.2% |
| magistrate | 37 | 8 | 0.0% | 27.0% |
| seer | 37 | 11 | 0.0% | 40.5% |
| psychologist | 35 | 6 | 0.0% | 42.9% |
| augur | 35 | 5 | 0.0% | 37.1% |
| chronicler | 34 | 11 | 0.0% | 50.0% |
| warden | 33 | 30 | 0.0% | 21.2% |
| monitor | 26 | 5 | 0.0% | 61.5% |
| martyr | 12 | 0 | 0.0% | 41.7% |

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
| No kill night survived since the claim | 19 | 5.3% | – |
| One kill night survived | 129 | 38.8% | 36% |
| Two or more | 64 | 37.5% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 490 | 299 | 61.0% | 65% |
| Mid claim (worth 3) | 753 | 318 | 42.2% | 41% |
| Low claim (worth 2) | 318 | 107 | 33.6% | – |
| Claim worth nothing now (spent, Martyr, ...) | 2210 | 348 | 15.7% | – |
| The Warden | 94 | 46 | 48.9% | 22% |
| Never claimed | 1887 | 136 | 7.2% | 8% |

- Strong good claimants hanged: 30 of 387 (7.8%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 1.21 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 119, Minion 213, both 0, neither 30 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.58 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.57 a game.
- Vouches caught (someone saw the subject out): 1, in 1 catches; lies about another rebutted at the meeting: 60.
- Readings about others doubted: 0.56 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 20.96 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.11 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 136 of 210 (64.8%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, passive (n=300 games, 13464 good votes)

- Yes: 4991 (37.1%). Close: 1769 (13.1%). Pivotal: 2107 (15.6%); close and pivotal: 262 (1.9%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 4934 | 1102 |
| shared_execution_priority | 1141 | 154 |
| town_pressure | 954 | 200 |
| player_votes_no | 568 | 83 |
| self_nomination | 446 | 8 |
| prefers_block | 356 | 72 |
| revenant_curse | 276 | 1 |
| ill_omened_cost | 59 | 14 |
| trusts_nominee | 58 | 13 |
| gravedigger_wants_hanging | 58 | 5 |
| resentment | 17 | 3 |
| distrusts_nominator | 1 | 0 |

## Marked watch

- Games with Marked dealt: 76; with an evil Marked claim: 22.
- (a) The real holder was never hanged: 19 of 22 games with an evil Marked claim; 60 of 76 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 0 | — | 0 | 0 | 0 |
| Minion | 3 | +0.044 | 0 | 3 | 3 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (300 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 7133 | 0.43 | 5.40 | +0.49 (1053) | +0.32 (1287) | −0.34 (958) | 45.0% | 35.7% | 1137 |
| veteran | 996 | 0.32 | 2.35 | +0.53 (120) | +0.51 (84) | −0.19 (175) | 58.8% | 48.7% | 265 |
| gravedigger | 3759 | 0.29 | 4.48 | +0.17 (283) | +0.14 (446) | −0.20 (339) | 38.8% | 38.0% | 1697 |
| archivist | 29717 | 0.28 | 4.75 | +0.63 (1447) | +0.54 (2739) | −0.18 (6409) | 34.6% | 36.7% | 7275 |
| chronicler | 4739 | 0.27 | 3.43 | +0.28 (483) | +0.26 (512) | −0.19 (438) | 48.5% | 42.2% | 2061 |
| martyr | 1136 | 0.26 | 2.18 | – | – | −0.17 (229) | – | – | 428 |
| monitor | 2174 | 0.26 | 4.32 | +0.21 (257) | +0.18 (432) | −0.16 (303) | 37.3% | 37.6% | 439 |
| warden | 14 | 0.26 | 1.09 | +0.07 (3) | +0.07 (4) | – | 42.9% | 37.5% | 1 |
| rumormonger | 31358 | 0.24 | 5.02 | +0.14 (6921) | +0.13 (9404) | −0.39 (1457) | 42.4% | 39.5% | 7188 |
| surveyor | 24885 | 0.23 | 5.36 | +0.25 (3581) | +0.20 (4758) | −0.19 (3177) | 42.9% | 38.2% | 5717 |
| magistrate | 2959 | 0.22 | 2.47 | +0.30 (303) | +0.16 (392) | −0.24 (420) | 43.6% | 42.1% | 983 |
| confessor | 6408 | 0.21 | 2.89 | +0.15 (1122) | +0.13 (2133) | −0.40 (438) | 34.5% | 34.2% | 1322 |
| secret_claim | 11197 | 0.20 | 5.99 | – | – | −0.11 (2256) | – | – | 3437 |
| augur | 497 | 0.18 | 1.33 | +0.19 (50) | +0.14 (56) | −0.13 (42) | 47.2% | 38.4% | 198 |
| psychologist | 1102 | 0.17 | 1.71 | +0.57 (46) | +0.27 (28) | −0.14 (118) | 62.2% | 49.5% | 300 |
| sighting | 947 | 0.17 | 2.39 | +0.25 (61) | +0.20 (60) | −0.12 (163) | 50.4% | 34.7% | 96 |
| nightwatch | 240 | 0.17 | 1.43 | +0.26 (29) | +0.20 (14) | −0.13 (47) | 67.4% | 36.1% | 17 |
| claim | 4374 | 0.16 | 5.36 | – | – | −0.16 (168) | – | – | 334 |
| clerk | 16454 | 0.11 | 4.95 | +0.07 (2665) | +0.07 (4382) | −0.20 (1051) | 37.8% | 35.0% | 2826 |
| seer | 1295 | 0.11 | 0.79 | +0.10 (108) | +0.11 (348) | −0.08 (212) | 23.7% | 33.7% | 98 |
| executor | 704 | 0.10 | 2.06 | +0.15 (2) | – | −0.16 (4) | 100.0% | 100.0% | 52 |
| registrar | 443 | 0.07 | 1.01 | +0.15 (2) | +0.15 (4) | −0.41 (3) | 33.3% | 42.9% | 3 |
| sexton | 23 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 3655 | 0.43 | 4.14 | +0.49 (505) | +0.33 (707) | −0.33 (466) | 41.7% | 34.1% | 634 |
| veteran | 507 | 0.32 | 2.35 | +0.55 (55) | +0.53 (34) | −0.19 (80) | 61.8% | 51.9% | 170 |
| gravedigger | 2469 | 0.29 | 4.44 | +0.18 (194) | +0.14 (304) | −0.20 (191) | 39.0% | 38.5% | 1184 |
| chronicler | 2439 | 0.27 | 3.11 | +0.30 (220) | +0.26 (208) | −0.20 (228) | 51.4% | 45.2% | 1200 |
| monitor | 1649 | 0.27 | 4.32 | +0.21 (209) | +0.18 (344) | −0.17 (217) | 37.8% | 37.8% | 339 |
| archivist | 10929 | 0.27 | 4.75 | +0.65 (456) | +0.53 (824) | −0.17 (2125) | 35.6% | 37.5% | 3723 |
| rumormonger | 11625 | 0.25 | 4.14 | +0.15 (2294) | +0.14 (2837) | −0.36 (528) | 44.7% | 42.3% | 3694 |
| surveyor | 8909 | 0.24 | 4.93 | +0.26 (1183) | +0.20 (1470) | −0.20 (1008) | 44.6% | 40.4% | 2884 |
| martyr | 528 | 0.24 | 1.76 | – | – | −0.17 (98) | – | – | 236 |
| warden | 12 | 0.23 | 1.09 | +0.07 (3) | +0.07 (4) | – | 42.9% | 37.5% | 1 |
| magistrate | 1980 | 0.21 | 2.47 | +0.27 (210) | +0.16 (273) | −0.25 (262) | 43.5% | 41.8% | 661 |
| confessor | 4485 | 0.21 | 2.89 | +0.15 (729) | +0.14 (1558) | −0.44 (330) | 31.9% | 33.2% | 946 |
| secret_claim | 4699 | 0.20 | 5.79 | – | – | −0.11 (792) | – | – | 1937 |
| augur | 263 | 0.18 | 1.33 | +0.20 (22) | +0.13 (23) | −0.13 (21) | 48.9% | 45.2% | 123 |
| psychologist | 652 | 0.17 | 1.71 | +0.51 (25) | +0.25 (24) | −0.13 (68) | 51.0% | 46.9% | 195 |
| sighting | 852 | 0.17 | 2.39 | +0.24 (55) | +0.19 (59) | −0.12 (144) | 48.2% | 34.6% | 86 |
| nightwatch | 201 | 0.17 | 1.43 | +0.26 (22) | +0.20 (14) | −0.13 (36) | 61.1% | 35.5% | 11 |
| claim | 1911 | 0.16 | 5.28 | – | – | −0.16 (102) | – | – | 243 |
| executor | 304 | 0.13 | 2.06 | +0.15 (2) | – | −0.30 (1) | 100.0% | 100.0% | 34 |
| clerk | 5342 | 0.12 | 4.95 | +0.07 (777) | +0.07 (1272) | −0.20 (284) | 37.9% | 34.7% | 1254 |
| seer | 947 | 0.10 | 0.71 | +0.10 (83) | +0.11 (274) | −0.08 (148) | 23.2% | 32.7% | 63 |
| registrar | 189 | 0.08 | 1.01 | +0.15 (2) | +0.15 (4) | −0.41 (3) | 33.3% | 42.9% | 3 |
| sexton | 14 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 47.9% / 44.5% (4266) | – | 28.8% / 31.2% (865) | – | 28.7% of 1210 | 33.8% of 536 | 642 (−0.69) / 146 (+0.29) | 165 (−0.35) / 101 (+1.03) |
| archivist | 49.8% / 41.8% (892) | 0.0% / 42.9% (41) | 3.5% / 25.9% (347) | – | 38.8% of 3692 | 37.0% of 1466 | 302 (−0.18) / 40 (+0.35) | 70 (−0.09) / 71 (+0.36) |
| surveyor | 54.2% / 45.3% (1885) | 34.0% / 38.6% (47) | 20.1% / 27.8% (721) | – | 36.0% of 1990 | 34.6% of 757 | 375 (−0.06) / 6 (+0.30) | 169 (−0.06) / 18 (+1.49) |
| clerk | 45.3% / 37.3% (1390) | 29.9% / 39.3% (147) | 20.3% / 26.0% (512) | – | 12.4% of 752 | 46.7% of 317 | 554 (−0.06) / 88 (+0.20) | 179 (−0.06) / 47 (+0.39) |
| secret_claim | – | – | – | – | 47.5% of 644 | 31.0% of 1568 | 0 / 161 (+0.51) | 0 / 389 (+0.95) |
| confessor | 45.7% / 40.3% (894) | 25.0% / 43.0% (28) | 22.9% / 28.4% (1365) | – | 31.8% of 459 | 53.3% of 306 | 113 (−0.16) / 53 (+0.31) | 220 (−0.10) / 32 (+0.37) |
| dowser | 49.1% / 36.9% (829) | 29.8% / 42.8% (57) | 24.8% / 25.4% (326) | – | 26.7% of 1240 | 26.0% of 312 | 89 (−0.23) / 7 (+0.28) | 41 (−0.06) / 3 (+1.43) |
| gravedigger | 51.7% / 50.8% (263) | – | 24.7% / 24.7% (235) | – | 34.8% of 374 | 30.6% of 186 | 97 (−0.19) / 9 (+2.42) | 100 (−0.13) / 15 (+1.06) |
| chronicler | 58.0% / 49.4% (283) | – | 38.6% / 37.0% (145) | – | 39.4% of 307 | 39.6% of 270 | 100 (−0.47) / 17 (+0.33) | 72 (−0.42) / 45 (+0.62) |
| magistrate | 52.3% / 47.2% (283) | 37.5% / 43.2% (24) | 30.1% / 32.9% (176) | – | 38.9% of 453 | 32.4% of 216 | 67 (−0.09) / 3 (+0.30) | 44 (−0.06) / 17 (+0.44) |
| claim | – | – | – | – | 58.1% of 117 | 31.2% of 109 | 12 (−0.07) / 993 (+0.14) | 17 (−0.07) / 420 (+0.25) |
| monitor | 39.4% / 39.0% (406) | 31.2% / 52.4% (16) | 33.6% / 32.2% (131) | – | 41.9% of 444 | 26.0% of 50 | 96 (−0.91) / 68 (+0.26) | 31 (−1.03) / 22 (+1.04) |
| seer | 33.6% / 36.3% (235) | 40.0% / 35.4% (10) | 0.0% / 25.0% (112) | – | 35.8% of 352 | 35.8% of 53 | 75 (−0.15) / 11 (+0.10) | 0 / 22 (+0.14) |
| sighting | 56.7% / 37.9% (90) | 100.0% / 33.3% (1) | 13.0% / 21.6% (23) | – | 30.5% of 367 | 24.6% of 126 | 7 (−0.39) / 89 (+0.26) | 4 (−0.78) / 56 (+0.30) |
| psychologist | 92.6% / 66.9% (27) | – | 0.0% / 22.4% (22) | – | 39.3% of 140 | 27.1% of 48 | 97 (−0.09) / 6 (+0.10) | 110 (−0.08) / 7 (+0.33) |
| martyr | – | – | – | – | 43.6% of 188 | 30.0% of 10 | 4 (−0.07) / 37 (+0.69) | 0 / 3 (+0.75) |
| veteran | 61.8% / 51.9% (89) | – | – | – | 39.2% of 204 | – | 43 (−0.55) / 1 (+0.07) | – |
| executor | 100.0% / 100.0% (2) | – | – | – | 10.0% of 10 | – | 167 (−0.06) / 0 | 83 (−0.06) / 0 |
| augur | 50.0% / 48.1% (30) | – | 46.7% / 39.4% (15) | – | 42.9% of 35 | 24.0% of 25 | 12 (−0.33) / 5 (+0.18) | 11 (−0.22) / 7 (+0.27) |
| nightwatch | 64.7% / 35.4% (34) | 0.0% / 37.5% (2) | – | – | 25.9% of 108 | 10.5% of 19 | 5 (−0.09) / 5 (+0.46) | 1 (−0.32) / 0 |
| registrar | – | 33.3% / 42.9% (6) | – | – | – | 40.0% of 5 | 130 (−0.06) / 0 | 36 (−0.07) / 1 (+0.59) |
| sexton | – | – | – | – | – | – | 10 (−0.06) / 0 | 4 (−0.06) / 0 |
| warden | 42.9% / 37.5% (7) | – | – | – | 0.0% of 1 | – | 3 (−0.38) / 0 | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| core:alibix2+archivist+chronicler+clerk+dowserx3+gravedigger+nightwatchx3+sightingx10+surveyor | 16 | 2.16 | 3.63 | – | – | – | – | – | 0 |
| core:claim+dowserx2+magistratex2+registrarx4+surveyorx2 | 16 | 1.94 | 4.37 | +0.36 (1) | +0.38 (1) | – | 50.0% | 20.0% | 0 |
| core:archivist+clerk+dowserx3+gravedigger+magistratex2+psychologistx2+rumormonger+secret_claim | 16 | 1.79 | 4.24 | – | – | – | – | – | 2 |
| core:archivist+chronicler+dowserx4+rumormonger+secret_claim+surveyor | 15 | 1.68 | 3.89 | – | +0.65 (1) | −0.94 (2) | 0.0% | 33.3% | 3 |
| core:alibix4+archivist+clerk+confessorx2+dowserx2+lamplighterx3+nightwatchx2+rumormonger+sightingx5 | 18 | 1.63 | 4.39 | – | +1.06 (1) | – | 0.0% | 0.0% | 2 |
| item:alibix2+lamplighterx3+nightwatchx3+sightingx5 | 33 | 1.55 | 5.24 | – | +0.61 (1) | −1.21 (1) | 0.0% | 50.0% | 5 |
| core:alibix2+archivist+clerk+dowserx4+gravedigger+lamplighterx2+nightwatchx2+psychologistx3+seerx5+sightingx2+surveyor | 18 | 1.54 | 4.96 | – | – | – | – | – | 2 |
| core:archivist+claim+clerk+dowser+magistratex2+psychologistx3+rumormonger | 17 | 1.53 | 4.20 | – | – | – | – | – | 5 |
| item:alibix3+nightwatchx4+sightingx12 | 18 | 1.52 | 3.68 | – | – | −1.08 (1) | – | – | 5 |
| item:alibix4+nightwatchx4+sightingx6 | 18 | 1.50 | 4.28 | – | +1.32 (1) | −0.86 (2) | 0.0% | 50.0% | 3 |
| item:alibix3+lamplighterx4+nightwatchx3+sightingx7 | 18 | 1.49 | 4.95 | – | +0.29 (2) | −1.61 (2) | 0.0% | 50.0% | 2 |
| core:alibi+confessorx2+lamplighterx3+nightwatchx3+rumormonger+seerx3+sightingx8 | 18 | 1.47 | 4.22 | – | +0.27 (1) | – | 0.0% | 0.0% | 2 |
| item:alibix3+nightwatchx4+sightingx9 | 17 | 1.43 | 5.04 | +0.10 (1) | – | – | 100.0% | 50.0% | 5 |
| item:alibix4+lamplighterx4+nightwatchx3+sightingx4 | 18 | 1.43 | 4.82 | – | – | −1.27 (2) | – | – | 2 |
| item:alibix4+lamplighterx5+sightingx19 | 17 | 1.40 | 3.79 | – | – | – | – | – | 4 |
| item:alibix4+lamplighterx3+nightwatchx2+sightingx5 | 18 | 1.39 | 3.26 | – | – | – | – | – | 2 |
| item:alibix3+nightwatchx3+sightingx12 | 18 | 1.38 | 3.53 | – | – | −1.75 (3) | – | – | 2 |
| item:alibix5+nightwatchx4+sightingx4 | 18 | 1.34 | 4.15 | – | – | −1.06 (1) | – | – | 4 |
| item:alibix4+nightwatchx4+sightingx4 | 60 | 1.32 | 5.19 | – | – | −0.78 (4) | – | – | 15 |
| item:alibix5+lamplighterx2+nightwatchx4+sightingx2 | 14 | 1.31 | 3.33 | – | – | – | – | – | 8 |
| item:alibix3+lamplighterx3+nightwatchx2+sightingx6 | 26 | 1.30 | 2.88 | – | – | – | – | – | 3 |
| core:claim+dowser+psychologist+surveyorx2 | 27 | 1.30 | 7.43 | +0.69 (3) | +0.61 (7) | – | 30.0% | 30.0% | 8 |
| item:alibi+lamplighterx3+nightwatchx3+sightingx4 | 44 | 1.28 | 4.68 | +1.58 (2) | +0.13 (2) | −0.88 (4) | 50.0% | 37.5% | 9 |
| item:alibix4+nightwatchx4+sightingx3 | 26 | 1.26 | 3.56 | – | – | −1.00 (2) | – | – | 6 |
| item:alibix3+lamplighterx3+nightwatchx3+sightingx8 | 47 | 1.25 | 5.11 | – | +0.23 (1) | −0.46 (4) | 0.0% | 50.0% | 6 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:confessorx2+dowser+rumormonger | 19 | 0.49 | 2.54 | +0.91 (1) | – | – | 100.0% | 33.3% | 7 |
| npc:augur+clerk | 18 | 0.46 | 2.62 | +0.67 (1) | +0.72 (4) | −0.48 (2) | 20.0% | 34.3% | 3 |
| npc:dowserx2+nightwatchx2+registrar | 46 | 0.43 | 2.42 | +0.21 (4) | – | – | 100.0% | 50.0% | 4 |
| npc:chronicler+rumormonger+seerx2 | 19 | 0.39 | 1.72 | +0.12 (1) | +0.13 (2) | −0.65 (2) | 33.3% | 66.7% | 7 |
| npc:archivist+claim+clerk+registrar | 41 | 0.39 | 2.03 | – | – | −0.05 (3) | – | – | 5 |
| npc:confessorx2+dowser+magistratex2+surveyorx2 | 23 | 0.39 | 2.73 | – | +0.44 (4) | – | 0.0% | 0.0% | 3 |
| npc:archivist+claim+registrar+surveyor | 21 | 0.36 | 1.37 | – | – | – | – | – | 0 |
| npc:confessor+gravedigger | 11 | 0.35 | 1.24 | +0.24 (2) | +0.15 (2) | – | 50.0% | 40.0% | 2 |
| npc:augurx2+magistrate | 17 | 0.34 | 0.71 | +0.27 (2) | – | −0.57 (2) | 100.0% | 100.0% | 10 |
| npc:dowser+magistratex3+registrar | 18 | 0.33 | 1.40 | – | +0.05 (1) | −0.23 (2) | 0.0% | 25.0% | 3 |
| npc:chronicler+dowser+registrarx3+surveyor | 60 | 0.33 | 2.66 | +0.27 (6) | +0.10 (2) | – | 75.0% | 30.2% | 13 |
| npc:chronicler+dowser+lamplighterx2+nightwatchx3+rumormonger+surveyor | 10 | 0.33 | 0.77 | – | – | – | – | – | 4 |
| npc:augurx5+monitorx2+registrar | 13 | 0.33 | 0.76 | +0.37 (2) | +0.20 (1) | −0.52 (2) | 66.7% | 77.8% | 5 |
| npc:gravediggerx2+psychologist | 16 | 0.33 | 1.52 | – | – | −0.13 (2) | – | – | 8 |
| npc:chronicler+dowser+nightwatchx2+rumormonger | 28 | 0.32 | 1.40 | +0.23 (2) | – | – | 100.0% | 50.0% | 6 |
| npc:archivist+nightwatch+sighting | 34 | 0.32 | 2.36 | +0.10 (3) | +0.10 (4) | −0.07 (2) | 42.9% | 48.6% | 15 |
| npc:registrarx3+rumormonger+surveyor | 49 | 0.31 | 2.15 | – | – | – | – | – | 24 |
| npc:confessorx2+lamplighterx2+monitorx2+registrarx3+rumormonger | 24 | 0.30 | 1.32 | +1.32 (1) | – | −0.39 (2) | 100.0% | 100.0% | 7 |
| npc:augur+clerkx2+gravedigger+monitorx3+registrarx3+rumormonger+surveyor | 26 | 0.29 | 1.17 | – | – | – | – | – | 3 |
| npc:clerk+registrar+seer | 51 | 0.29 | 2.17 | +0.05 (1) | – | −0.14 (15) | 100.0% | 100.0% | 7 |
| npc:confessor+monitor | 27 | 0.29 | 1.00 | – | +0.24 (3) | −0.13 (4) | 0.0% | 50.0% | 9 |
| npc:dowser+magistratex2+rumormonger+seer | 29 | 0.29 | 0.74 | – | – | −0.32 (4) | – | – | 4 |
| npc:archivist+dowser+psychologistx3+rumormonger+veteran | 63 | 0.28 | 1.41 | – | +0.14 (3) | – | 0.0% | 0.0% | 27 |
| npc:archivist+dowserx2+nightwatchx3+registrar | 11 | 0.27 | 0.88 | +0.07 (1) | – | – | 100.0% | 100.0% | 4 |
| npc:claim+clerk+registrar+surveyor | 38 | 0.27 | 1.18 | +0.10 (2) | – | −0.14 (7) | 100.0% | 87.5% | 8 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, passive | 119.7 | 287.8 | 833.1 |

Slowest seeds: 100032 (10 NPCs passive, 833 s), 100169 (10 NPCs passive, 788 s), 100068 (10 NPCs passive, 552 s), 100162 (10 NPCs passive, 496 s), 100243 (10 NPCs passive, 483 s), 100010 (10 NPCs passive, 475 s), 100028 (10 NPCs passive, 470 s), 100015 (10 NPCs passive, 449 s), 100251 (10 NPCs passive, 423 s), 100027 (10 NPCs passive, 413 s), 100000 (10 NPCs passive, 387 s), 100279 (10 NPCs passive, 385 s), 100012 (10 NPCs passive, 380 s), 100039 (10 NPCs passive, 368 s), 100004 (10 NPCs passive, 365 s), 100057 (10 NPCs passive, 364 s), 100210 (10 NPCs passive, 361 s), 100061 (10 NPCs passive, 351 s), 100052 (10 NPCs passive, 351 s), 100139 (10 NPCs passive, 342 s)

