# Balance sweep report

Records: 300 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `139547b86a`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, passive | 300 | 30.3% (25.4%–35.8%) | 5.11 | 1.25 | 1.22 | 2.95 | 1.0% | 0.18 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, passive | 12.42 | 8.3% | 39.4% | 5.73 | 19.8% | 20.4% | 17.4% |

### End reasons and solvability

**10 NPCs, passive** (n=300)

- No good soul remains.: 105 (35.0%)
- Only two townsfolk remain and the Demon still walks among them.: 104 (34.7%)
- The Demon's host was executed.: 91 (30.3%)
- Demon evidence on the board: 78.3% of games; good win rate 31.9% of 235
- Demon evidence reachable: 100.0% of games; good win rate 30.3% of 300
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, passive

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| dowser | 114 | 40.4% | 186 | 24.2% | +16.2 (+5.2 to +27.1) **\*** |
| nightwatch | 97 | 41.2% | 203 | 25.1% | +16.1 (+4.6 to +27.6) **\*** |
| psychologist | 55 | 23.6% | 245 | 31.8% | -8.2 (-20.9 to +4.5) |
| clerk | 175 | 27.4% | 125 | 34.4% | -7.0 (-17.6 to +3.7) |
| medium | 90 | 25.6% | 210 | 32.4% | -6.8 (-17.8 to +4.2) |
| seer | 66 | 25.8% | 234 | 31.6% | -5.9 (-18.0 to +6.3) |
| surveyor | 161 | 28.0% | 139 | 33.1% | -5.1 (-15.6 to +5.3) |
| registrar | 144 | 27.8% | 156 | 32.7% | -4.9 (-15.3 to +5.5) |
| veteran | 62 | 27.4% | 238 | 31.1% | -3.7 (-16.2 to +8.9) |
| lamplighter | 83 | 32.5% | 217 | 29.5% | +3.0 (-8.7 to +14.8) |
| magistrate | 64 | 28.1% | 236 | 30.9% | -2.8 (-15.3 to +9.7) |
| archivist | 155 | 31.6% | 145 | 29.0% | +2.6 (-7.7 to +13.0) |
| sexton | 68 | 32.4% | 232 | 29.7% | +2.6 (-10.0 to +15.2) |
| monitor | 66 | 28.8% | 234 | 30.8% | -2.0 (-14.4 to +10.4) |
| confessor | 86 | 29.1% | 214 | 30.8% | -1.8 (-13.2 to +9.6) |
| warden | 76 | 31.6% | 224 | 29.9% | +1.7 (-10.4 to +13.7) |
| chronicler | 57 | 31.6% | 243 | 30.0% | +1.5 (-11.8 to +14.9) |
| martyr | 72 | 29.2% | 228 | 30.7% | -1.5 (-13.6 to +10.6) |
| executor | 54 | 31.5% | 246 | 30.1% | +1.4 (-12.2 to +15.0) |
| augur | 71 | 31.0% | 229 | 30.1% | +0.9 (-11.4 to +13.1) |
| rumormonger | 183 | 30.1% | 117 | 30.8% | -0.7 (-11.4 to +10.0) |
| gravedigger | 101 | 30.7% | 199 | 30.2% | +0.5 (-10.5 to +11.6) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| scion | 137 | 33.6% | 163 | 27.6% | +6.0 (-4.5 to +16.4) |
| poisoner | 152 | 28.3% | 148 | 32.4% | -4.1 (-14.5 to +6.3) |
| revenant | 158 | 29.1% | 142 | 31.7% | -2.6 (-13.0 to +7.9) |
| changeling | 153 | 30.7% | 147 | 29.9% | +0.8 (-9.6 to +11.2) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| unrequited | 70 | 35.7% | 230 | 28.7% | +7.0 (-5.6 to +19.7) |
| ill_omened | 77 | 28.6% | 223 | 30.9% | -2.4 (-14.1 to +9.4) |
| delusional | 77 | 28.6% | 223 | 30.9% | -2.4 (-14.1 to +9.4) |
| marked | 76 | 28.9% | 224 | 30.8% | -1.9 (-13.7 to +10.0) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 3 night-walkers | 146 | 26.0% | 154 | 34.4% | -8.4 (-18.7 to +2.0) |
| 5 night-walkers | 53 | 35.8% | 247 | 29.1% | +6.7 (-7.4 to +20.8) |
| 4 night-walkers | 101 | 33.7% | 199 | 28.6% | +5.0 (-6.1 to +16.2) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 183 | 4.2 | 7.7% | 20.2% | 98.9% |
| clerk | 175 | 4.0 | 12.0% | 24.6% | 97.1% |
| surveyor | 161 | 4.1 | 6.8% | 28.6% | 97.5% |
| archivist | 155 | 3.8 | 16.1% | 21.3% | 96.1% |
| registrar | 144 | 2.7 | 39.6% | 8.3% | 93.1% |
| dowser | 114 | 2.0 | 63.2% | 9.6% | 92.1% |
| gravedigger | 101 | 2.7 | 37.6% | 15.8% | 93.1% |
| nightwatch | 97 | 2.1 | 66.0% | 3.1% | 86.6% |
| medium | 90 | 3.0 | 23.3% | 22.2% | 88.9% |
| confessor | 86 | 2.7 | 40.7% | 12.8% | 91.9% |
| lamplighter | 83 | 2.8 | 27.7% | 10.8% | 89.2% |
| warden | 76 | 3.0 | 35.5% | 15.8% | 85.5% |
| martyr | 72 | 3.7 | 8.3% | 25.0% | 91.7% |
| augur | 71 | 2.6 | 39.4% | 8.5% | 83.1% |
| sexton | 68 | 3.2 | 26.5% | 23.5% | 82.4% |
| monitor | 66 | 3.7 | 16.7% | 15.2% | 90.9% |
| seer | 66 | 2.5 | 47.0% | 10.6% | 92.4% |
| magistrate | 64 | 2.6 | 35.9% | 9.4% | 87.5% |
| veteran | 62 | 4.8 | 6.5% | 25.8% | 96.8% |
| chronicler | 57 | 3.2 | 14.0% | 19.3% | 80.7% |
| psychologist | 55 | 3.3 | 23.6% | 20.0% | 85.5% |
| executor | 54 | 3.3 | 22.2% | 7.4% | 92.6% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 74 | 44 | 0.0% | 32.4% |
| gravedigger | 62 | 14 | 1.6% | 43.5% |
| surveyor | 61 | 9 | 9.8% | 45.9% |
| archivist | 61 | 13 | 1.6% | 39.3% |
| dowser | 54 | 19 | 3.7% | 44.4% |
| lamplighter | 50 | 35 | 0.0% | 42.0% |
| clerk | 47 | 11 | 2.1% | 44.7% |
| rumormonger | 47 | 9 | 4.3% | 42.6% |
| nightwatch | 46 | 24 | 2.2% | 43.5% |
| registrar | 45 | 12 | 0.0% | 42.2% |
| medium | 43 | 25 | 0.0% | 34.9% |
| executor | 43 | 9 | 0.0% | 37.2% |
| magistrate | 37 | 8 | 0.0% | 29.7% |
| seer | 37 | 11 | 2.7% | 48.6% |
| psychologist | 36 | 6 | 0.0% | 33.3% |
| augur | 35 | 5 | 0.0% | 37.1% |
| chronicler | 34 | 11 | 0.0% | 44.1% |
| warden | 33 | 30 | 0.0% | 33.3% |
| monitor | 26 | 5 | 0.0% | 53.8% |
| martyr | 12 | 0 | 0.0% | 16.7% |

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
| No kill night survived since the claim | 20 | 10.0% | – |
| One kill night survived | 136 | 36.8% | 36% |
| Two or more | 69 | 40.6% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 505 | 302 | 59.8% | 65% |
| Mid claim (worth 3) | 782 | 330 | 42.2% | 41% |
| Low claim (worth 2) | 315 | 106 | 33.7% | – |
| Claim worth nothing now (spent, Martyr, ...) | 2306 | 366 | 15.9% | – |
| The Warden | 87 | 41 | 47.1% | 22% |
| Never claimed | 1903 | 148 | 7.8% | 8% |

- Strong good claimants hanged: 38 of 388 (9.8%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 1.25 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 115, Minion 225, both 0, neither 34 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.61 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.63 a game.
- Vouches caught (someone saw the subject out): 1, in 1 catches; lies about another rebutted at the meeting: 59.
- Readings about others doubted: 0.59 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 21.33 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.11 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 136 of 210 (64.8%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, passive (n=300 games, 13483 good votes)

- Yes: 4899 (36.3%). Close: 1820 (13.5%). Pivotal: 2016 (15.0%); close and pivotal: 272 (2.0%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 4850 | 1028 |
| shared_execution_priority | 1057 | 138 |
| town_pressure | 1002 | 209 |
| player_votes_no | 587 | 82 |
| self_nomination | 412 | 9 |
| prefers_block | 274 | 69 |
| revenant_curse | 256 | 2 |
| gravedigger_wants_hanging | 56 | 7 |
| ill_omened_cost | 50 | 5 |
| trusts_nominee | 46 | 10 |
| resentment | 21 | 5 |
| distrusts_nominator | 2 | 1 |

## Marked watch

- Games with Marked dealt: 76; with an evil Marked claim: 19.
- (a) The real holder was never hanged: 16 of 19 games with an evil Marked claim; 65 of 76 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 1 | -0.181 | 0 | 1 | 1 |
| Minion | 2 | -0.113 | 0 | 2 | 2 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (300 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 6400 | 0.44 | 4.58 | +0.51 (987) | +0.33 (1184) | −0.37 (882) | 45.5% | 36.2% | 936 |
| veteran | 786 | 0.31 | 1.60 | +0.53 (81) | +0.54 (59) | −0.20 (114) | 57.9% | 45.1% | 279 |
| gravedigger | 3837 | 0.30 | 3.96 | +0.19 (356) | +0.14 (516) | −0.22 (313) | 40.8% | 40.0% | 1721 |
| archivist | 30488 | 0.28 | 4.68 | +0.64 (1593) | +0.55 (2790) | −0.18 (6682) | 36.3% | 37.5% | 7343 |
| chronicler | 4728 | 0.27 | 4.34 | +0.29 (530) | +0.27 (483) | −0.20 (489) | 52.3% | 46.7% | 1962 |
| martyr | 1450 | 0.27 | 2.52 | – | – | −0.17 (292) | – | – | 569 |
| rumormonger | 32974 | 0.25 | 5.00 | +0.14 (7319) | +0.13 (9780) | −0.39 (1640) | 42.8% | 40.0% | 7432 |
| monitor | 2301 | 0.24 | 4.32 | +0.19 (265) | +0.16 (424) | −0.16 (317) | 38.5% | 36.8% | 467 |
| surveyor | 25293 | 0.23 | 4.90 | +0.25 (3756) | +0.20 (4775) | −0.18 (3264) | 44.0% | 38.9% | 5699 |
| magistrate | 3206 | 0.22 | 2.59 | +0.31 (320) | +0.16 (424) | −0.21 (409) | 43.0% | 39.4% | 1126 |
| warden | 21 | 0.22 | 1.09 | +0.08 (6) | +0.08 (9) | – | 40.0% | 35.3% | 1 |
| confessor | 6281 | 0.21 | 2.36 | +0.15 (1073) | +0.13 (2038) | −0.38 (509) | 34.5% | 34.5% | 1254 |
| augur | 561 | 0.20 | 1.67 | +0.21 (66) | +0.20 (68) | −0.14 (55) | 49.3% | 43.8% | 217 |
| secret_claim | 11099 | 0.19 | 5.73 | – | – | −0.11 (2298) | – | – | 3428 |
| sighting | 932 | 0.18 | 2.39 | +0.25 (61) | +0.18 (63) | −0.13 (172) | 49.2% | 34.1% | 82 |
| claim | 4447 | 0.15 | 5.28 | – | – | −0.14 (198) | – | – | 284 |
| nightwatch | 203 | 0.15 | 0.83 | +0.26 (29) | +0.20 (14) | −0.12 (37) | 67.4% | 36.1% | 1 |
| psychologist | 732 | 0.12 | 1.44 | +0.53 (22) | +0.32 (27) | −0.11 (44) | 44.9% | 38.2% | 146 |
| clerk | 16697 | 0.11 | 4.95 | +0.07 (2764) | +0.07 (4464) | −0.20 (1072) | 38.2% | 35.6% | 2829 |
| seer | 1385 | 0.10 | 0.68 | +0.08 (112) | +0.10 (389) | −0.08 (218) | 22.4% | 33.7% | 130 |
| executor | 600 | 0.07 | 1.09 | – | – | – | – | – | 7 |
| registrar | 456 | 0.07 | 1.49 | +0.14 (4) | +0.14 (7) | −1.01 (1) | 36.4% | 38.5% | 3 |
| sexton | 21 | 0.06 | 0.07 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 3570 | 0.44 | 4.27 | +0.49 (518) | +0.33 (724) | −0.36 (478) | 41.7% | 34.5% | 549 |
| gravedigger | 2327 | 0.31 | 3.93 | +0.20 (209) | +0.15 (270) | −0.22 (181) | 43.6% | 43.4% | 1144 |
| veteran | 462 | 0.31 | 1.60 | +0.54 (43) | +0.50 (29) | −0.19 (61) | 59.7% | 50.4% | 207 |
| chronicler | 2489 | 0.28 | 4.34 | +0.32 (277) | +0.26 (224) | −0.21 (252) | 55.3% | 49.5% | 1122 |
| archivist | 10889 | 0.27 | 4.68 | +0.64 (498) | +0.54 (781) | −0.17 (2148) | 38.9% | 39.4% | 3723 |
| rumormonger | 11773 | 0.25 | 4.59 | +0.15 (2350) | +0.13 (2810) | −0.35 (546) | 45.5% | 42.9% | 3754 |
| martyr | 689 | 0.25 | 2.52 | – | – | −0.16 (136) | – | – | 292 |
| monitor | 1729 | 0.25 | 4.32 | +0.20 (215) | +0.16 (331) | −0.16 (230) | 39.4% | 38.1% | 355 |
| surveyor | 8911 | 0.23 | 4.87 | +0.25 (1242) | +0.20 (1453) | −0.19 (1024) | 46.1% | 41.6% | 2842 |
| magistrate | 2161 | 0.21 | 2.59 | +0.28 (216) | +0.17 (320) | −0.23 (262) | 40.3% | 38.8% | 766 |
| confessor | 4535 | 0.21 | 2.36 | +0.15 (753) | +0.14 (1538) | −0.40 (379) | 32.9% | 34.1% | 887 |
| augur | 303 | 0.21 | 1.67 | +0.20 (34) | +0.17 (33) | −0.13 (19) | 50.7% | 46.4% | 142 |
| warden | 20 | 0.21 | 1.09 | +0.08 (6) | +0.08 (9) | – | 40.0% | 35.3% | 1 |
| secret_claim | 4613 | 0.19 | 5.64 | – | – | −0.11 (831) | – | – | 1868 |
| sighting | 844 | 0.18 | 2.39 | +0.24 (53) | +0.20 (52) | −0.13 (158) | 50.5% | 35.7% | 78 |
| claim | 1899 | 0.16 | 5.28 | – | – | −0.13 (121) | – | – | 208 |
| nightwatch | 186 | 0.15 | 0.83 | +0.26 (24) | +0.20 (14) | −0.12 (32) | 63.2% | 35.9% | 1 |
| clerk | 5383 | 0.12 | 4.95 | +0.08 (812) | +0.08 (1258) | −0.21 (308) | 39.2% | 36.3% | 1297 |
| psychologist | 447 | 0.12 | 1.37 | +0.49 (12) | +0.30 (20) | −0.12 (26) | 37.5% | 36.9% | 110 |
| seer | 990 | 0.10 | 0.68 | +0.09 (85) | +0.11 (272) | −0.08 (154) | 23.8% | 32.0% | 83 |
| executor | 246 | 0.09 | 1.09 | – | – | – | – | – | 7 |
| registrar | 197 | 0.08 | 1.49 | +0.14 (4) | +0.14 (7) | −1.01 (1) | 36.4% | 38.5% | 3 |
| sexton | 9 | 0.05 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 48.8% / 45.3% (4287) | – | 29.8% / 31.2% (873) | – | 29.7% of 1217 | 32.9% of 563 | 680 (−0.66) / 135 (+0.29) | 152 (−0.35) / 112 (+1.30) |
| archivist | 53.0% / 43.3% (913) | 0.0% / 40.0% (36) | 4.2% / 28.4% (330) | – | 39.5% of 3658 | 38.4% of 1472 | 301 (−0.18) / 43 (+0.36) | 78 (−0.09) / 70 (+0.41) |
| surveyor | 55.0% / 46.1% (1948) | 35.6% / 37.5% (45) | 21.9% / 29.3% (702) | – | 36.6% of 2016 | 35.2% of 747 | 373 (−0.07) / 7 (+0.24) | 158 (−0.06) / 17 (+1.42) |
| clerk | 47.1% / 39.0% (1366) | 32.5% / 43.8% (166) | 21.2% / 27.1% (538) | – | 13.8% of 715 | 47.3% of 330 | 531 (−0.06) / 85 (+0.20) | 195 (−0.06) / 45 (+0.41) |
| secret_claim | – | – | – | – | 46.5% of 639 | 34.1% of 1568 | 0 / 157 (+0.53) | 0 / 381 (+0.91) |
| confessor | 46.8% / 40.6% (895) | 25.0% / 43.0% (28) | 23.9% / 29.7% (1368) | – | 32.0% of 538 | 55.2% of 337 | 110 (−0.15) / 52 (+0.29) | 215 (−0.11) / 36 (+0.35) |
| dowser | 49.7% / 37.5% (776) | 34.1% / 41.1% (85) | 27.0% / 26.9% (381) | – | 27.8% of 1178 | 27.6% of 341 | 71 (−0.15) / 5 (+0.32) | 44 (−0.07) / 3 (+1.49) |
| chronicler | 61.3% / 53.1% (344) | – | 42.0% / 41.7% (157) | – | 43.3% of 365 | 37.9% of 248 | 106 (−0.40) / 20 (+0.29) | 77 (−0.39) / 50 (+1.03) |
| gravedigger | 58.6% / 57.9% (256) | 100.0% / 20.0% (1) | 26.1% / 26.8% (222) | – | 39.1% of 335 | 33.6% of 131 | 96 (−0.14) / 8 (+2.39) | 84 (−0.14) / 21 (+1.20) |
| magistrate | 56.8% / 44.7% (264) | 22.2% / 42.4% (27) | 24.5% / 32.1% (245) | – | 34.3% of 475 | 35.0% of 217 | 77 (−0.11) / 2 (+0.20) | 45 (−0.09) / 9 (+0.40) |
| claim | – | – | – | – | 67.2% of 128 | 29.4% of 119 | 10 (−0.07) / 1009 (+0.14) | 12 (−0.07) / 413 (+0.25) |
| monitor | 41.2% / 39.9% (413) | 40.0% / 39.6% (15) | 33.1% / 31.5% (118) | – | 41.6% of 435 | 36.0% of 111 | 91 (−0.85) / 74 (+0.25) | 41 (−0.64) / 45 (+0.66) |
| seer | 34.5% / 35.3% (223) | 33.3% / 33.3% (9) | 4.0% / 26.1% (125) | – | 35.6% of 368 | 37.7% of 53 | 70 (−0.15) / 17 (+0.22) | 6 (−0.13) / 21 (+0.11) |
| sighting | 55.8% / 37.4% (86) | 100.0% / 33.3% (1) | 22.2% / 27.5% (18) | – | 32.8% of 402 | 23.6% of 106 | 3 (−0.66) / 95 (+0.33) | 3 (−0.91) / 50 (+0.29) |
| martyr | – | – | – | – | 42.9% of 275 | – | 4 (−0.07) / 51 (+0.79) | – |
| veteran | 59.7% / 50.4% (72) | – | – | – | 41.5% of 147 | – | 36 (−0.51) / 0 | – |
| psychologist | 100.0% / 66.5% (12) | – | 0.0% / 19.1% (20) | – | 41.0% of 39 | 24.4% of 41 | 86 (−0.07) / 0 | 134 (−0.08) / 5 (+0.13) |
| augur | 47.5% / 50.1% (40) | – | 55.6% / 40.9% (27) | – | 37.1% of 35 | 35.3% of 17 | 15 (−0.34) / 5 (+0.37) | 14 (−0.38) / 8 (+0.36) |
| executor | – | – | – | – | – | – | 151 (−0.06) / 0 | 80 (−0.06) / 0 |
| registrar | 40.0% / 33.3% (5) | 33.3% / 42.9% (6) | – | – | 0.0% of 1 | – | 129 (−0.06) / 0 | 48 (−0.07) / 0 |
| nightwatch | 66.7% / 35.8% (36) | 0.0% / 37.5% (2) | – | – | 23.9% of 109 | 0.0% of 14 | 3 (−0.08) / 5 (+0.46) | 0 / 0 |
| warden | 40.0% / 35.3% (15) | – | – | – | 0.0% of 2 | – | 2 (−0.39) / 0 | – |
| sexton | – | – | – | – | – | – | 6 (−0.05) / 0 | 3 (−0.06) / 0 |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| core:archivist+clerk+dowserx3+gravedigger+magistrate+psychologistx2+rumormonger+secret_claim | 27 | 2.34 | 5.71 | – | – | – | – | – | 3 |
| core:alibix5+chronicler+clerk+dowserx2+nightwatchx5+sightingx4+surveyor | 18 | 1.84 | 3.46 | – | – | – | – | – | 2 |
| item:alibix4+lamplighterx3+nightwatchx3+sightingx5 | 26 | 1.83 | 5.25 | – | – | −2.12 (3) | – | – | 8 |
| core:alibix5+archivist+clerk+dowserx3+monitorx3+nightwatchx2+rumormonger+seerx3+sightingx6 | 18 | 1.74 | 3.38 | – | – | – | – | – | 0 |
| item:alibix5+lamplighterx4+nightwatchx2+sightingx8 | 18 | 1.70 | 3.44 | – | – | – | – | – | 2 |
| item:alibix4+nightwatchx3+sightingx8 | 36 | 1.65 | 5.89 | – | +0.25 (1) | −1.29 (3) | 0.0% | 33.3% | 2 |
| item:alibix4+nightwatchx3+sightingx9 | 18 | 1.63 | 3.65 | – | – | – | – | – | 2 |
| core:alibix5+archivist+clerk+dowserx3+monitorx2+nightwatchx2+rumormonger+seerx3+sightingx5 | 18 | 1.56 | 4.18 | – | – | – | – | – | 0 |
| core:alibix4+chronicler+clerk+dowserx2+nightwatchx4+sightingx4+surveyor | 18 | 1.46 | 3.18 | – | – | – | – | – | 2 |
| item:alibix3+lamplighterx3+nightwatchx3+sightingx8 | 14 | 1.46 | 5.11 | – | +0.23 (1) | −0.34 (1) | 0.0% | 50.0% | 0 |
| core:alibix5+archivist+chronicler+claimx2+clerk+dowserx2+monitorx3+nightwatchx4+registrarx4+sightingx2+surveyor | 16 | 1.45 | 3.12 | – | – | – | – | – | 2 |
| item:alibix4+lamplighterx2+nightwatchx2+sightingx4 | 18 | 1.43 | 4.21 | – | – | −0.77 (6) | – | – | 2 |
| item:alibix3+nightwatchx3+sightingx9 | 18 | 1.41 | 5.30 | – | +0.19 (1) | −0.86 (2) | 0.0% | 0.0% | 2 |
| item:alibix5+nightwatchx5+sightingx4 | 17 | 1.41 | 3.43 | – | – | – | – | – | 4 |
| item:alibi+lamplighterx3+nightwatchx3+sightingx4 | 26 | 1.40 | 4.68 | +1.58 (2) | – | −1.06 (3) | 100.0% | 58.3% | 6 |
| item:alibix6+nightwatchx2+sightingx2 | 27 | 1.40 | 2.87 | – | – | −1.52 (3) | – | – | 6 |
| item:alibix5+nightwatchx4+sightingx12 | 18 | 1.39 | 4.21 | – | – | – | – | – | 2 |
| item:alibi+lamplighterx3+nightwatchx3+sightingx7 | 18 | 1.39 | 4.72 | +3.51 (1) | – | −1.01 (2) | 100.0% | 50.0% | 3 |
| core:alibix4+archivist+confessorx3+lamplighterx2+monitor+nightwatchx3+seerx3+sightingx4+surveyor+veteran | 17 | 1.39 | 3.84 | – | – | – | – | – | 2 |
| item:alibix3+nightwatchx3+sightingx12 | 18 | 1.38 | 3.54 | – | – | −1.76 (3) | – | – | 2 |
| item:alibix7+nightwatchx3+sightingx6 | 18 | 1.38 | 3.45 | – | – | – | – | – | 2 |
| item:alibix5+lamplighterx3+nightwatchx3+sightingx6 | 18 | 1.37 | 5.13 | – | – | −2.01 (1) | – | – | 4 |
| item:alibix5+lamplighterx2+nightwatchx3+sightingx7 | 27 | 1.37 | 4.14 | – | – | – | – | – | 3 |
| item:alibix4+nightwatchx4+sightingx8 | 18 | 1.34 | 5.87 | – | – | −1.81 (1) | – | – | 2 |
| item:alibix6+nightwatchx4+sightingx8 | 45 | 1.32 | 5.77 | – | – | −1.45 (4) | – | – | 6 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:augur+dowserx2 | 12 | 0.60 | 2.10 | – | +0.07 (1) | −0.83 (2) | 0.0% | 33.3% | 5 |
| npc:claim+registrar+surveyor | 10 | 0.48 | 1.37 | – | – | −0.16 (5) | – | – | 0 |
| npc:clerk+dowser+magistratex3 | 27 | 0.39 | 1.71 | – | +0.14 (1) | −0.27 (3) | 0.0% | 50.0% | 13 |
| npc:archivist+claim+clerk+registrar | 41 | 0.39 | 2.03 | – | – | −0.05 (3) | – | – | 5 |
| npc:dowserx5+magistrate | 21 | 0.38 | 2.47 | – | +0.14 (3) | −0.26 (1) | 0.0% | 27.8% | 8 |
| npc:augurx2+dowser+nightwatch+rumormonger | 27 | 0.38 | 1.52 | +0.37 (3) | +0.23 (2) | – | 60.0% | 25.0% | 3 |
| npc:archivist+claim+registrar+surveyor | 21 | 0.36 | 1.37 | – | – | – | – | – | 0 |
| npc:dowser+monitorx2+rumormonger+surveyor | 33 | 0.36 | 1.89 | +0.13 (2) | +0.32 (6) | −0.11 (4) | 25.0% | 50.0% | 8 |
| npc:archivist+dowser+registrar+surveyor | 31 | 0.36 | 1.95 | +0.15 (6) | – | −0.07 (1) | 100.0% | 48.3% | 1 |
| npc:archivist+chronicler+dowserx2 | 26 | 0.35 | 1.12 | – | +0.31 (3) | −0.36 (5) | 0.0% | 41.7% | 7 |
| npc:chronicler+rumormonger+surveyor | 44 | 0.32 | 2.95 | +0.27 (2) | +0.10 (3) | −0.19 (2) | 40.0% | 41.7% | 17 |
| npc:archivist+nightwatch+sighting | 34 | 0.32 | 2.36 | +0.10 (3) | +0.10 (4) | −0.07 (2) | 42.9% | 48.6% | 15 |
| npc:archivist+augurx2+dowserx2+magistrate | 23 | 0.32 | 1.84 | – | +0.42 (2) | −0.10 (2) | 0.0% | 33.3% | 6 |
| npc:nightwatchx3+veteran | 13 | 0.29 | 1.48 | +0.22 (2) | +0.79 (2) | −0.33 (1) | 50.0% | 36.7% | 2 |
| npc:dowserx2+nightwatchx3 | 14 | 0.28 | 0.80 | +0.49 (3) | +0.11 (3) | −0.10 (2) | 50.0% | 46.7% | 1 |
| npc:rumormonger+surveyor | 14 | 0.28 | 2.03 | – | +0.09 (1) | −0.12 (1) | 0.0% | 0.0% | 6 |
| npc:chronicler+confessor+rumormonger | 44 | 0.27 | 1.80 | +0.27 (2) | +0.12 (4) | −0.05 (1) | 33.3% | 26.4% | 14 |
| npc:archivist+dowserx2+registrar | 73 | 0.27 | 1.78 | +0.17 (10) | +0.11 (2) | −0.25 (3) | 83.3% | 39.7% | 11 |
| npc:dowser+psychologist | 13 | 0.27 | 0.58 | – | +0.17 (1) | – | 0.0% | 0.0% | 6 |
| npc:clerk+dowser+rumormonger | 15 | 0.26 | 0.92 | +0.53 (5) | – | – | 100.0% | 60.0% | 1 |
| npc:archivist+confessor+dowserx2 | 96 | 0.26 | 1.51 | – | +0.20 (19) | −0.18 (11) | 0.0% | 22.1% | 20 |
| npc:confessorx2+dowserx2+magistrate+rumormonger | 26 | 0.26 | 0.89 | +0.14 (2) | +0.07 (1) | −0.13 (2) | 66.7% | 33.3% | 5 |
| npc:confessor+nightwatch | 41 | 0.26 | 1.33 | – | +0.08 (4) | −0.08 (10) | 0.0% | 36.8% | 3 |
| npc:dowserx3+nightwatchx4 | 12 | 0.25 | 0.50 | – | – | −0.21 (1) | – | – | 7 |
| npc:dowserx3+rumormonger+surveyor | 19 | 0.25 | 1.24 | +0.18 (4) | – | – | 100.0% | 75.0% | 8 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, passive | 140.8 | 330.8 | 983.4 |

Slowest seeds: 100169 (10 NPCs passive, 983 s), 100043 (10 NPCs passive, 948 s), 100079 (10 NPCs passive, 765 s), 100253 (10 NPCs passive, 730 s), 100001 (10 NPCs passive, 623 s), 100195 (10 NPCs passive, 601 s), 100073 (10 NPCs passive, 567 s), 100268 (10 NPCs passive, 554 s), 100162 (10 NPCs passive, 527 s), 100210 (10 NPCs passive, 518 s), 100104 (10 NPCs passive, 495 s), 100225 (10 NPCs passive, 470 s), 100072 (10 NPCs passive, 469 s), 100103 (10 NPCs passive, 440 s), 100251 (10 NPCs passive, 420 s), 100260 (10 NPCs passive, 400 s), 100000 (10 NPCs passive, 400 s), 100158 (10 NPCs passive, 392 s), 100075 (10 NPCs passive, 384 s), 100157 (10 NPCs passive, 380 s)

