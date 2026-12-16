# Balance sweep report

Records: 294 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `8e4802c9f7`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, passive | 294 | 33.3% (28.2%–38.9%) | 4.85 | 1.33 | 1.25 | 2.83 | 0.7% | 0.19 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, passive | 10.78 | 10.6% | 34.9% | 4.98 | 23.2% | 23.2% | 20.0% |

### End reasons and solvability

**10 NPCs, passive** (n=294)

- No good soul remains.: 107 (36.4%)
- The Demon's host was executed.: 98 (33.3%)
- Only two townsfolk remain and the Demon still walks among them.: 89 (30.3%)
- Demon evidence on the board: 77.6% of games; good win rate 36.0% of 228
- Demon evidence reachable: 100.0% of games; good win rate 33.3% of 294
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, passive

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 95 | 48.4% | 199 | 26.1% | +22.3 (+10.5 to +34.0) **\*** |
| dowser | 112 | 44.6% | 182 | 26.4% | +18.3 (+7.1 to +29.5) **\*** |
| medium | 89 | 23.6% | 205 | 37.6% | -14.0 (-25.0 to -2.9) **\*** |
| surveyor | 160 | 29.4% | 134 | 38.1% | -8.7 (-19.5 to +2.2) |
| veteran | 61 | 27.9% | 233 | 34.8% | -6.9 (-19.7 to +5.9) |
| archivist | 150 | 36.7% | 144 | 29.9% | +6.8 (-3.9 to +17.5) |
| confessor | 85 | 29.4% | 209 | 34.9% | -5.5 (-17.2 to +6.1) |
| psychologist | 55 | 29.1% | 239 | 34.3% | -5.2 (-18.6 to +8.2) |
| sexton | 67 | 37.3% | 227 | 32.2% | +5.2 (-7.9 to +18.2) |
| gravedigger | 97 | 29.9% | 197 | 35.0% | -5.1 (-16.4 to +6.2) |
| warden | 74 | 29.7% | 220 | 34.5% | -4.8 (-17.0 to +7.3) |
| martyr | 71 | 36.6% | 223 | 32.3% | +4.3 (-8.4 to +17.1) |
| registrar | 143 | 31.5% | 151 | 35.1% | -3.6 (-14.4 to +7.1) |
| seer | 64 | 35.9% | 230 | 32.6% | +3.3 (-9.9 to +16.6) |
| clerk | 172 | 32.0% | 122 | 35.2% | -3.3 (-14.2 to +7.7) |
| lamplighter | 80 | 31.2% | 214 | 34.1% | -2.9 (-14.8 to +9.1) |
| chronicler | 56 | 32.1% | 238 | 33.6% | -1.5 (-15.1 to +12.2) |
| magistrate | 62 | 32.3% | 232 | 33.6% | -1.4 (-14.5 to +11.8) |
| augur | 68 | 32.4% | 226 | 33.6% | -1.3 (-14.0 to +11.4) |
| executor | 53 | 34.0% | 241 | 33.2% | +0.8 (-13.3 to +14.8) |
| monitor | 64 | 32.8% | 230 | 33.5% | -0.7 (-13.7 to +12.4) |
| rumormonger | 180 | 33.3% | 114 | 33.3% | +0.0 (-11.1 to +11.1) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling | 149 | 39.6% | 145 | 26.9% | +12.7 (+2.0 to +23.4) **\*** |
| poisoner | 148 | 31.1% | 146 | 35.6% | -4.5 (-15.3 to +6.2) |
| scion | 135 | 31.1% | 159 | 35.2% | -4.1 (-14.9 to +6.7) |
| revenant | 156 | 31.4% | 138 | 35.5% | -4.1 (-14.9 to +6.7) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| unrequited | 69 | 40.6% | 225 | 31.1% | +9.5 (-3.6 to +22.5) |
| delusional | 76 | 27.6% | 218 | 35.3% | -7.7 (-19.6 to +4.2) |
| ill_omened | 74 | 29.7% | 220 | 34.5% | -4.8 (-17.0 to +7.3) |
| marked | 75 | 36.0% | 219 | 32.4% | +3.6 (-8.9 to +16.1) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 3 night-walkers | 144 | 28.5% | 150 | 38.0% | -9.5 (-20.2 to +1.2) |
| 4 night-walkers | 99 | 38.4% | 195 | 30.8% | +7.6 (-3.9 to +19.2) |
| 5 night-walkers | 51 | 37.3% | 243 | 32.5% | +4.7 (-9.8 to +19.3) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 180 | 4.0 | 7.2% | 24.4% | 97.8% |
| clerk | 172 | 3.8 | 10.5% | 22.7% | 97.1% |
| surveyor | 160 | 3.9 | 7.5% | 34.4% | 97.5% |
| archivist | 150 | 3.7 | 14.7% | 18.7% | 95.3% |
| registrar | 143 | 2.7 | 37.1% | 15.4% | 93.0% |
| dowser | 112 | 2.0 | 60.7% | 8.0% | 91.1% |
| gravedigger | 97 | 2.4 | 41.2% | 16.5% | 89.7% |
| nightwatch | 95 | 1.9 | 68.4% | 2.1% | 86.3% |
| medium | 89 | 3.1 | 24.7% | 27.0% | 92.1% |
| confessor | 85 | 2.5 | 40.0% | 14.1% | 92.9% |
| lamplighter | 80 | 2.8 | 28.7% | 11.2% | 91.2% |
| warden | 74 | 2.9 | 32.4% | 12.2% | 86.5% |
| martyr | 71 | 3.5 | 7.0% | 15.5% | 90.1% |
| augur | 68 | 2.6 | 41.2% | 5.9% | 86.8% |
| sexton | 67 | 3.1 | 23.9% | 28.4% | 83.6% |
| seer | 64 | 2.4 | 51.6% | 4.7% | 90.6% |
| monitor | 64 | 3.3 | 18.8% | 14.1% | 93.8% |
| magistrate | 62 | 2.5 | 40.3% | 9.7% | 82.3% |
| veteran | 61 | 4.5 | 8.2% | 24.6% | 98.4% |
| chronicler | 56 | 3.5 | 10.7% | 21.4% | 85.7% |
| psychologist | 55 | 3.2 | 25.5% | 27.3% | 81.8% |
| executor | 53 | 3.2 | 20.8% | 17.0% | 92.5% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 71 | 41 | 0.0% | 39.4% |
| archivist | 61 | 13 | 1.6% | 39.3% |
| gravedigger | 61 | 14 | 1.6% | 47.5% |
| surveyor | 57 | 9 | 10.5% | 42.1% |
| dowser | 53 | 19 | 3.8% | 47.2% |
| lamplighter | 47 | 34 | 0.0% | 55.3% |
| nightwatch | 46 | 24 | 2.2% | 32.6% |
| clerk | 46 | 11 | 2.2% | 43.5% |
| rumormonger | 45 | 9 | 4.4% | 46.7% |
| medium | 42 | 24 | 0.0% | 54.8% |
| registrar | 42 | 11 | 0.0% | 47.6% |
| executor | 41 | 8 | 0.0% | 46.3% |
| magistrate | 36 | 8 | 0.0% | 16.7% |
| seer | 36 | 11 | 0.0% | 36.1% |
| augur | 35 | 5 | 0.0% | 40.0% |
| chronicler | 34 | 11 | 0.0% | 38.2% |
| psychologist | 33 | 6 | 0.0% | 27.3% |
| warden | 33 | 30 | 0.0% | 36.4% |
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

### 10 NPCs, passive (n=294)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 14 | 7.1% | – |
| One kill night survived | 118 | 30.5% | 36% |
| Two or more | 61 | 32.8% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 467 | 290 | 62.1% | 65% |
| Mid claim (worth 3) | 688 | 289 | 42.0% | 41% |
| Low claim (worth 2) | 297 | 94 | 31.6% | – |
| Claim worth nothing now (spent, Martyr, ...) | 2120 | 338 | 15.9% | – |
| The Warden | 95 | 47 | 49.5% | 22% |
| Never claimed | 1829 | 139 | 7.6% | 8% |

- Strong good claimants hanged: 30 of 380 (7.9%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 1.33 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 133, Minion 223, both 0, neither 34 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.54 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.48 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 49.
- Readings about others doubted: 0.62 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 20.34 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.09 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 132 of 205 (64.4%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, passive (n=294 games, 11369 good votes)

- Yes: 4726 (41.6%). Close: 1266 (11.1%). Pivotal: 2022 (17.8%); close and pivotal: 254 (2.2%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 4646 | 1099 |
| town_pressure | 879 | 226 |
| shared_execution_priority | 803 | 122 |
| prefers_block | 308 | 62 |
| player_votes_no | 283 | 74 |
| self_nomination | 230 | 7 |
| revenant_curse | 74 | 8 |
| gravedigger_wants_hanging | 52 | 9 |
| trusts_nominee | 38 | 14 |
| ill_omened_cost | 19 | 6 |
| resentment | 16 | 5 |

## Marked watch

- Games with Marked dealt: 75; with an evil Marked claim: 26.
- (a) The real holder was never hanged: 22 of 26 games with an evil Marked claim; 60 of 75 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 1 | +0.144 | 1 | 0 | 0 |
| Minion | 3 | -0.034 | 1 | 2 | 3 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (294 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 5997 | 0.41 | 4.42 | +0.47 (887) | +0.31 (1112) | −0.35 (877) | 44.4% | 36.1% | 927 |
| veteran | 788 | 0.32 | 1.60 | +0.57 (84) | +0.56 (53) | −0.18 (104) | 61.3% | 48.1% | 314 |
| gravedigger | 3434 | 0.30 | 4.48 | +0.17 (316) | +0.14 (529) | −0.23 (247) | 37.4% | 37.2% | 1503 |
| archivist | 28116 | 0.28 | 4.68 | +0.61 (1399) | +0.54 (2560) | −0.18 (6164) | 35.3% | 37.3% | 6854 |
| chronicler | 4593 | 0.28 | 3.43 | +0.31 (500) | +0.26 (447) | −0.21 (458) | 52.8% | 46.1% | 1980 |
| martyr | 1465 | 0.26 | 2.52 | – | – | −0.17 (273) | – | – | 572 |
| monitor | 2053 | 0.25 | 4.32 | +0.19 (240) | +0.18 (361) | −0.16 (275) | 39.9% | 36.7% | 402 |
| rumormonger | 30392 | 0.25 | 5.51 | +0.15 (6697) | +0.13 (9135) | −0.38 (1414) | 42.3% | 39.4% | 6926 |
| warden | 12 | 0.24 | 1.09 | +0.07 (3) | +0.07 (4) | – | 42.9% | 37.5% | 1 |
| surveyor | 24116 | 0.23 | 4.90 | +0.24 (3569) | +0.20 (4641) | −0.18 (3075) | 43.5% | 38.5% | 5428 |
| confessor | 6145 | 0.21 | 2.91 | +0.15 (1020) | +0.14 (1997) | −0.36 (488) | 33.8% | 34.0% | 1251 |
| magistrate | 2542 | 0.21 | 2.59 | +0.22 (236) | +0.16 (375) | −0.21 (337) | 38.6% | 39.0% | 924 |
| augur | 672 | 0.21 | 1.63 | +0.25 (61) | +0.17 (90) | −0.14 (70) | 40.4% | 38.8% | 263 |
| secret_claim | 9117 | 0.20 | 5.73 | – | – | −0.11 (1884) | – | – | 2860 |
| sighting | 965 | 0.17 | 2.39 | +0.24 (69) | +0.19 (72) | −0.12 (170) | 48.9% | 34.6% | 99 |
| claim | 3979 | 0.15 | 5.28 | – | – | −0.16 (149) | – | – | 260 |
| nightwatch | 205 | 0.15 | 0.83 | +0.26 (29) | +0.20 (14) | −0.12 (38) | 67.4% | 36.3% | 3 |
| psychologist | 806 | 0.13 | 1.31 | +0.29 (21) | +0.36 (45) | −0.11 (65) | 31.8% | 34.5% | 229 |
| clerk | 15530 | 0.11 | 4.95 | +0.07 (2602) | +0.07 (4082) | −0.20 (937) | 38.9% | 35.4% | 2621 |
| seer | 1396 | 0.11 | 0.86 | +0.09 (114) | +0.11 (386) | −0.08 (241) | 22.8% | 34.1% | 116 |
| registrar | 414 | 0.07 | 1.49 | +0.13 (4) | +0.13 (7) | −0.93 (1) | 36.4% | 38.5% | 3 |
| sexton | 16 | 0.06 | 0.08 | – | – | – | – | – | 0 |
| executor | 580 | 0.06 | 1.02 | – | – | – | – | – | 1 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 3414 | 0.41 | 4.21 | +0.47 (503) | +0.32 (648) | −0.33 (468) | 43.7% | 34.8% | 555 |
| gravedigger | 2169 | 0.32 | 4.42 | +0.19 (204) | +0.16 (318) | −0.24 (141) | 39.1% | 38.8% | 1021 |
| veteran | 460 | 0.30 | 1.60 | +0.54 (46) | +0.50 (22) | −0.17 (55) | 67.6% | 54.5% | 225 |
| chronicler | 2470 | 0.29 | 3.12 | +0.33 (244) | +0.26 (217) | −0.20 (226) | 52.9% | 48.2% | 1179 |
| archivist | 10550 | 0.28 | 4.68 | +0.61 (461) | +0.53 (769) | −0.18 (2109) | 37.5% | 39.1% | 3524 |
| monitor | 1692 | 0.26 | 4.32 | +0.19 (200) | +0.18 (301) | −0.16 (230) | 39.9% | 37.1% | 323 |
| rumormonger | 11523 | 0.25 | 5.51 | +0.15 (2321) | +0.13 (2831) | −0.35 (495) | 45.1% | 42.3% | 3637 |
| martyr | 670 | 0.25 | 2.52 | – | – | −0.17 (110) | – | – | 302 |
| surveyor | 8717 | 0.24 | 4.90 | +0.25 (1189) | +0.21 (1413) | −0.19 (985) | 45.7% | 41.4% | 2837 |
| warden | 11 | 0.22 | 1.09 | +0.07 (3) | +0.07 (4) | – | 42.9% | 37.5% | 1 |
| confessor | 4556 | 0.21 | 2.56 | +0.15 (729) | +0.14 (1529) | −0.40 (357) | 32.3% | 33.4% | 958 |
| secret_claim | 3989 | 0.20 | 5.64 | – | – | −0.11 (711) | – | – | 1626 |
| augur | 342 | 0.20 | 1.63 | +0.18 (26) | +0.16 (35) | −0.13 (35) | 42.6% | 44.0% | 163 |
| magistrate | 1733 | 0.20 | 2.59 | +0.21 (161) | +0.15 (276) | −0.23 (226) | 36.8% | 39.1% | 629 |
| claim | 1741 | 0.17 | 5.28 | – | – | −0.19 (88) | – | – | 177 |
| sighting | 873 | 0.17 | 2.39 | +0.23 (59) | +0.20 (61) | −0.12 (156) | 49.2% | 35.9% | 90 |
| nightwatch | 182 | 0.15 | 0.83 | +0.26 (24) | +0.17 (13) | −0.12 (30) | 64.9% | 36.0% | 3 |
| psychologist | 590 | 0.14 | 1.31 | +0.29 (20) | +0.33 (31) | −0.11 (52) | 39.2% | 36.2% | 183 |
| clerk | 5382 | 0.12 | 4.95 | +0.08 (805) | +0.07 (1232) | −0.21 (299) | 39.5% | 35.9% | 1264 |
| seer | 987 | 0.10 | 0.86 | +0.09 (79) | +0.11 (277) | −0.08 (165) | 22.2% | 32.6% | 74 |
| registrar | 199 | 0.08 | 1.49 | +0.13 (4) | +0.13 (7) | −0.93 (1) | 36.4% | 38.5% | 3 |
| executor | 248 | 0.06 | 1.02 | – | – | – | – | – | 1 |
| sexton | 9 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 48.4% / 44.6% (4292) | – | 28.1% / 30.6% (860) | – | 26.9% of 1154 | 34.8% of 531 | 653 (−0.70) / 142 (+0.28) | 150 (−0.30) / 104 (+1.29) |
| archivist | 50.6% / 42.5% (882) | 0.0% / 43.0% (34) | 4.8% / 29.1% (314) | – | 38.9% of 3552 | 38.2% of 1519 | 260 (−0.19) / 49 (+0.37) | 67 (−0.07) / 80 (+0.35) |
| surveyor | 54.4% / 45.5% (1897) | 31.8% / 38.1% (44) | 21.6% / 29.7% (661) | – | 35.5% of 1956 | 36.4% of 747 | 348 (−0.07) / 6 (+0.23) | 160 (−0.06) / 20 (+1.17) |
| clerk | 47.3% / 38.7% (1358) | 29.7% / 40.5% (145) | 22.3% / 27.3% (534) | – | 14.6% of 749 | 45.9% of 305 | 587 (−0.06) / 87 (+0.21) | 193 (−0.07) / 48 (+0.40) |
| confessor | 47.0% / 40.8% (772) | 25.0% / 43.0% (28) | 24.6% / 29.3% (1458) | – | 32.0% of 491 | 50.6% of 354 | 100 (−0.17) / 61 (+0.27) | 234 (−0.11) / 31 (+0.37) |
| secret_claim | – | – | – | – | 46.0% of 574 | 34.0% of 1316 | 0 / 151 (+0.55) | 0 / 322 (+0.99) |
| dowser | 50.3% / 37.4% (786) | 33.3% / 40.2% (63) | 28.8% / 26.8% (302) | – | 28.4% of 1170 | 26.6% of 278 | 66 (−0.19) / 5 (+0.28) | 35 (−0.06) / 7 (+0.64) |
| chronicler | 62.0% / 53.2% (321) | – | 32.1% / 36.9% (140) | – | 40.6% of 330 | 36.9% of 249 | 105 (−0.46) / 23 (+0.26) | 73 (−0.42) / 50 (+0.74) |
| gravedigger | 53.2% / 52.7% (231) | – | 27.8% / 27.8% (291) | – | 40.4% of 240 | 25.4% of 130 | 90 (−0.16) / 8 (+1.56) | 98 (−0.13) / 22 (+1.85) |
| claim | – | – | – | – | 77.6% of 67 | 31.0% of 116 | 12 (−0.07) / 962 (+0.13) | 12 (−0.07) / 395 (+0.26) |
| magistrate | 50.0% / 45.0% (204) | 33.3% / 44.6% (21) | 24.5% / 32.9% (212) | – | 38.4% of 378 | 47.1% of 136 | 63 (−0.08) / 2 (+0.20) | 47 (−0.08) / 7 (+0.42) |
| monitor | 41.6% / 38.8% (358) | 40.0% / 39.6% (15) | 35.2% / 32.0% (128) | – | 37.7% of 446 | 34.9% of 152 | 87 (−0.78) / 67 (+0.25) | 36 (−0.68) / 49 (+0.91) |
| seer | 31.8% / 36.0% (239) | 33.3% / 33.3% (9) | 0.0% / 24.9% (108) | – | 37.1% of 404 | 33.3% of 36 | 72 (−0.15) / 13 (+0.09) | 0 / 19 (+0.11) |
| sighting | 53.1% / 37.6% (98) | 100.0% / 33.3% (1) | 28.6% / 28.1% (21) | – | 32.6% of 396 | 23.4% of 111 | 5 (−0.70) / 96 (+0.28) | 3 (−0.91) / 50 (+0.29) |
| martyr | – | – | – | – | 35.4% of 246 | – | 5 (−0.07) / 53 (+0.77) | – |
| psychologist | 100.0% / 59.4% (19) | – | 3.1% / 22.5% (32) | – | 34.1% of 82 | 34.3% of 70 | 90 (−0.09) / 0 | 104 (−0.09) / 10 (+0.28) |
| veteran | 66.7% / 53.3% (63) | – | 80.0% / 70.0% (5) | – | 41.6% of 125 | 50.0% of 6 | 32 (−0.50) / 0 | 4 (−0.41) / 0 |
| augur | 40.6% / 47.2% (32) | – | 44.8% / 40.5% (29) | – | 47.9% of 48 | 41.4% of 29 | 14 (−0.32) / 4 (+0.51) | 13 (−0.47) / 10 (+0.33) |
| executor | – | – | – | – | – | – | 152 (−0.06) / 0 | 87 (−0.06) / 0 |
| registrar | 40.0% / 33.3% (5) | 33.3% / 42.9% (6) | – | – | 0.0% of 1 | – | 136 (−0.06) / 0 | 41 (−0.07) / 0 |
| nightwatch | 66.7% / 35.8% (36) | 0.0% / 42.9% (1) | – | – | 23.9% of 109 | 0.0% of 15 | 3 (−0.07) / 5 (+0.46) | 0 / 0 |
| warden | 42.9% / 37.5% (7) | – | – | – | 0.0% of 1 | – | 2 (−0.39) / 0 | – |
| sexton | – | – | – | – | – | – | 6 (−0.06) / 0 | 3 (−0.06) / 0 |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibix3+nightwatchx4+sightingx11 | 18 | 2.66 | 5.19 | – | – | −4.12 (2) | – | – | 4 |
| core:archivist+clerk+dowserx3+gravedigger+magistrate+psychologistx2+rumormonger+secret_claim | 27 | 2.34 | 5.71 | – | – | – | – | – | 3 |
| core:chronicler+dowserx2+rumormonger+secret_claim | 16 | 1.93 | 4.26 | +1.38 (1) | – | – | 100.0% | 50.0% | 9 |
| core:alibix3+archivist+executorx2+gravedigger+lamplighterx3+rumormonger+sightingx5 | 18 | 1.71 | 3.15 | – | – | – | – | – | 4 |
| core:archivist+clerk+psychologist+registrarx4+surveyor | 14 | 1.56 | 2.49 | – | – | −1.53 (4) | – | – | 4 |
| core:confessorx2+dowserx2+registrarx3+rumormonger+secret_claim+surveyor | 17 | 1.54 | 3.70 | – | +0.26 (1) | −1.63 (3) | 0.0% | 40.0% | 0 |
| item:alibix7+nightwatchx4+sightingx4 | 17 | 1.50 | 2.64 | – | – | – | – | – | 4 |
| core:archivist+confessorx2+magistratex3+monitorx3+rumormonger+surveyor | 17 | 1.49 | 2.65 | – | +1.14 (2) | – | 0.0% | 0.0% | 6 |
| item:alibix5+nightwatchx2+sightingx8 | 27 | 1.48 | 3.51 | – | – | −0.94 (1) | – | – | 4 |
| item:alibix4+nightwatchx2+sightingx7 | 26 | 1.47 | 4.50 | – | – | −1.22 (3) | – | – | 4 |
| item:alibix2+nightwatchx4+sightingx8 | 36 | 1.46 | 3.81 | – | – | −1.66 (3) | – | – | 5 |
| item:alibix2+nightwatchx4+sightingx11 | 18 | 1.45 | 3.76 | – | – | – | – | – | 5 |
| item:alibix4+lamplighterx2+nightwatchx2+sightingx4 | 18 | 1.43 | 4.21 | – | – | −0.77 (6) | – | – | 2 |
| item:alibix3+nightwatchx2+sightingx9 | 16 | 1.42 | 2.75 | – | – | – | – | – | 4 |
| item:alibix4+nightwatchx3+sightingx7 | 35 | 1.41 | 5.81 | – | +0.06 (1) | −1.14 (3) | 0.0% | 25.0% | 2 |
| item:claimx2+dowserx3 | 144 | 1.40 | 4.07 | +1.15 (6) | +1.25 (26) | −1.64 (24) | 18.8% | 35.0% | 26 |
| item:alibix6+nightwatchx4+sightingx9 | 36 | 1.39 | 5.76 | – | – | −2.62 (1) | – | – | 3 |
| item:alibix5+nightwatchx2+sightingx9 | 18 | 1.37 | 3.36 | – | – | – | – | – | 2 |
| item:alibix3+lamplighterx3+nightwatchx2+sightingx3 | 18 | 1.36 | 5.12 | – | +0.20 (1) | – | 0.0% | 0.0% | 4 |
| item:alibix4+nightwatchx4+sightingx8 | 18 | 1.35 | 5.95 | – | – | −1.74 (1) | – | – | 3 |
| item:alibix3+lamplighterx3+nightwatchx2+sightingx4 | 27 | 1.34 | 3.65 | – | – | −0.97 (2) | – | – | 1 |
| item:alibix4+nightwatchx2+sightingx6 | 72 | 1.31 | 4.19 | +0.46 (2) | – | −0.97 (5) | 100.0% | 75.0% | 9 |
| item:alibix3+lamplighterx3+nightwatchx2+sightingx5 | 26 | 1.28 | 2.47 | – | – | −0.55 (1) | – | – | 0 |
| core:alibi+archivist+clerk+confessorx3+lamplighterx2+magistrate+nightwatchx2+secret_claim+seerx4+sightingx4+surveyor | 18 | 1.28 | 3.90 | +2.49 (1) | – | – | 100.0% | 100.0% | 3 |
| item:alibix5+nightwatchx3+sightingx7 | 26 | 1.27 | 3.79 | – | – | – | – | – | 4 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:archivist+augur+dowserx3+gravedigger+lamplighterx2+registrar+rumormonger | 15 | 0.66 | 2.31 | +0.55 (2) | – | – | 100.0% | 75.0% | 3 |
| npc:augurx2+dowserx2 | 12 | 0.60 | 2.10 | – | +0.07 (1) | −0.83 (2) | 0.0% | 33.3% | 5 |
| npc:dowser+rumormonger | 24 | 0.49 | 3.00 | +0.11 (1) | +0.29 (1) | −0.37 (2) | 50.0% | 50.0% | 13 |
| npc:chronicler+clerk+dowserx2 | 13 | 0.44 | 1.69 | – | +0.20 (2) | – | 0.0% | 0.0% | 5 |
| npc:archivist+dowser+registrar+surveyor | 60 | 0.41 | 2.18 | +0.16 (13) | – | −0.10 (2) | 100.0% | 47.7% | 0 |
| npc:confessor+dowser+registrar | 62 | 0.41 | 3.33 | +0.17 (3) | – | −0.18 (5) | 100.0% | 38.9% | 12 |
| npc:augur+dowser | 18 | 0.40 | 1.20 | – | +0.13 (4) | −0.11 (3) | 0.0% | 26.4% | 2 |
| npc:claim+dowser+surveyor | 18 | 0.39 | 1.79 | +0.18 (1) | +0.09 (6) | −0.10 (1) | 14.3% | 23.3% | 4 |
| npc:augurx2+dowser+nightwatch+rumormonger | 27 | 0.38 | 1.52 | +0.37 (3) | +0.23 (2) | – | 60.0% | 25.0% | 3 |
| npc:rumormonger+seer+surveyor | 19 | 0.36 | 2.03 | – | +0.07 (2) | – | 0.0% | 0.0% | 10 |
| npc:archivist+claim+registrar+surveyor | 21 | 0.34 | 1.32 | – | – | – | – | – | 1 |
| npc:chronicler+dowserx3 | 19 | 0.34 | 2.40 | +0.11 (1) | +0.24 (2) | −0.22 (3) | 33.3% | 40.0% | 2 |
| npc:dowser+registrar+rumormonger+surveyor | 39 | 0.32 | 1.37 | – | – | −0.28 (8) | – | – | 7 |
| npc:confessor+dowser+monitor | 14 | 0.32 | 0.61 | – | +0.40 (1) | −0.38 (2) | 0.0% | 50.0% | 7 |
| npc:archivist+nightwatch+sighting | 34 | 0.32 | 2.36 | +0.10 (3) | +0.10 (4) | −0.07 (2) | 42.9% | 48.6% | 15 |
| npc:augurx5+monitorx2+registrar | 14 | 0.31 | 0.76 | +0.38 (2) | +0.28 (1) | −0.51 (2) | 66.7% | 77.8% | 5 |
| npc:archivist+confessorx2+magistrate+monitor | 26 | 0.31 | 1.80 | +0.19 (3) | +0.13 (2) | – | 60.0% | 33.3% | 4 |
| npc:chronicler+confessorx3 | 18 | 0.30 | 0.93 | – | +0.27 (1) | −0.80 (1) | 0.0% | 50.0% | 10 |
| npc:magistrate+rumormonger | 19 | 0.30 | 2.36 | +0.21 (3) | – | −0.10 (1) | 100.0% | 66.7% | 6 |
| npc:nightwatchx3+veteran | 13 | 0.30 | 1.48 | +0.22 (2) | +0.79 (2) | −0.33 (1) | 50.0% | 36.7% | 2 |
| npc:archivist+claim+confessor+registrar | 45 | 0.29 | 1.77 | – | +0.07 (1) | −0.08 (10) | 0.0% | 50.0% | 7 |
| npc:archivist+confessor+seer | 11 | 0.29 | 1.24 | – | – | – | – | – | 4 |
| npc:archivist+registrar+rumormonger | 10 | 0.29 | 0.98 | +0.12 (1) | – | – | 100.0% | 50.0% | 5 |
| npc:lamplighterx4+registrar | 19 | 0.28 | 1.10 | +0.19 (2) | +0.22 (1) | – | 66.7% | 27.8% | 7 |
| npc:augurx3+dowserx2 | 12 | 0.28 | 1.60 | +1.60 (1) | +0.17 (1) | −0.17 (1) | 50.0% | 66.7% | 5 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: 10 NPCs, passive: 6 (first 100069, 100070, 100071, 100072, 100073, 100074)
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, passive | 182.5 | 409.4 | 705.1 |

Slowest seeds: 100043 (10 NPCs passive, 705 s), 100000 (10 NPCs passive, 696 s), 100104 (10 NPCs passive, 670 s), 100032 (10 NPCs passive, 670 s), 100217 (10 NPCs passive, 653 s), 100253 (10 NPCs passive, 646 s), 100210 (10 NPCs passive, 598 s), 100155 (10 NPCs passive, 589 s), 100157 (10 NPCs passive, 571 s), 100028 (10 NPCs passive, 556 s), 100007 (10 NPCs passive, 549 s), 100001 (10 NPCs passive, 542 s), 100138 (10 NPCs passive, 521 s), 100265 (10 NPCs passive, 512 s), 100151 (10 NPCs passive, 505 s), 100093 (10 NPCs passive, 499 s), 100201 (10 NPCs passive, 471 s), 100061 (10 NPCs passive, 466 s), 100112 (10 NPCs passive, 465 s), 100167 (10 NPCs passive, 463 s)

