# Balance sweep report

Records: 300 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `505ddbb8e3`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, passive | 300 | 35.3% (30.1%–40.9%) | 4.80 | 1.28 | 1.33 | 2.71 | 2.0% | 0.21 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, passive | 10.74 | 9.2% | 35.1% | 4.88 | 23.1% | 23.1% | 20.0% |

### End reasons and solvability

**10 NPCs, passive** (n=300)

- The Demon's host was executed.: 106 (35.3%)
- No good soul remains.: 101 (33.7%)
- Only two townsfolk remain and the Demon still walks among them.: 93 (31.0%)
- Demon evidence on the board: 74.3% of games; good win rate 38.6% of 223
- Demon evidence reachable: 100.0% of games; good win rate 35.3% of 300
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, passive

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 97 | 47.4% | 203 | 29.6% | +17.9 (+6.1 to +29.6) **\*** |
| martyr | 72 | 26.4% | 228 | 38.2% | -11.8 (-23.7 to +0.2) |
| veteran | 62 | 27.4% | 238 | 37.4% | -10.0 (-22.7 to +2.7) |
| executor | 54 | 27.8% | 246 | 37.0% | -9.2 (-22.6 to +4.2) |
| monitor | 66 | 42.4% | 234 | 33.3% | +9.1 (-4.3 to +22.5) |
| chronicler | 57 | 28.1% | 243 | 37.0% | -9.0 (-22.1 to +4.2) |
| dowser | 114 | 40.4% | 186 | 32.3% | +8.1 (-3.1 to +19.3) |
| registrar | 144 | 31.9% | 156 | 38.5% | -6.5 (-17.3 to +4.3) |
| seer | 66 | 30.3% | 234 | 36.8% | -6.4 (-19.1 to +6.2) |
| medium | 90 | 31.1% | 210 | 37.1% | -6.0 (-17.6 to +5.6) |
| sexton | 68 | 39.7% | 232 | 34.1% | +5.7 (-7.5 to +18.8) |
| gravedigger | 101 | 38.6% | 199 | 33.7% | +4.9 (-6.6 to +16.5) |
| magistrate | 64 | 39.1% | 236 | 34.3% | +4.7 (-8.7 to +18.1) |
| augur | 71 | 32.4% | 229 | 36.2% | -3.9 (-16.4 to +8.7) |
| archivist | 155 | 36.1% | 145 | 34.5% | +1.6 (-9.2 to +12.5) |
| clerk | 175 | 36.0% | 125 | 34.4% | +1.6 (-9.4 to +12.6) |
| warden | 76 | 34.2% | 224 | 35.7% | -1.5 (-13.9 to +10.9) |
| psychologist | 55 | 36.4% | 245 | 35.1% | +1.3 (-12.8 to +15.3) |
| lamplighter | 83 | 36.1% | 217 | 35.0% | +1.1 (-11.0 to +13.3) |
| confessor | 86 | 36.0% | 214 | 35.0% | +1.0 (-11.0 to +13.0) |
| rumormonger | 183 | 35.0% | 117 | 35.9% | -0.9 (-12.0 to +10.2) |
| surveyor | 161 | 35.4% | 139 | 35.3% | +0.2 (-10.7 to +11.0) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling | 153 | 37.3% | 147 | 33.3% | +3.9 (-6.9 to +14.7) |
| revenant | 158 | 33.5% | 142 | 37.3% | -3.8 (-14.6 to +7.1) |
| poisoner | 152 | 34.2% | 148 | 36.5% | -2.3 (-13.1 to +8.5) |
| scion | 137 | 36.5% | 163 | 34.4% | +2.1 (-8.7 to +13.0) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| ill_omened | 77 | 40.3% | 223 | 33.6% | +6.6 (-6.0 to +19.2) |
| delusional | 77 | 31.2% | 223 | 36.8% | -5.6 (-17.7 to +6.5) |
| marked | 76 | 31.6% | 224 | 36.6% | -5.0 (-17.2 to +7.2) |
| unrequited | 70 | 38.6% | 230 | 34.3% | +4.2 (-8.7 to +17.2) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 3 night-walkers | 146 | 30.1% | 154 | 40.3% | -10.1 (-20.9 to +0.6) |
| 5 night-walkers | 53 | 43.4% | 247 | 33.6% | +9.8 (-4.8 to +24.4) |
| 4 night-walkers | 101 | 38.6% | 199 | 33.7% | +4.9 (-6.6 to +16.5) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 183 | 3.8 | 4.9% | 23.0% | 97.3% |
| clerk | 175 | 3.8 | 12.6% | 21.1% | 97.1% |
| surveyor | 161 | 3.9 | 7.5% | 27.3% | 96.3% |
| archivist | 155 | 3.5 | 15.5% | 21.9% | 98.7% |
| registrar | 144 | 2.9 | 36.1% | 16.0% | 91.0% |
| dowser | 114 | 2.0 | 59.6% | 11.4% | 91.2% |
| gravedigger | 101 | 2.5 | 37.6% | 13.9% | 90.1% |
| nightwatch | 97 | 2.0 | 60.8% | 7.2% | 89.7% |
| medium | 90 | 2.7 | 31.1% | 18.9% | 91.1% |
| confessor | 86 | 2.3 | 45.3% | 23.3% | 94.2% |
| lamplighter | 83 | 2.6 | 33.7% | 13.3% | 90.4% |
| warden | 76 | 2.8 | 32.9% | 11.8% | 92.1% |
| martyr | 72 | 3.5 | 8.3% | 19.4% | 93.1% |
| augur | 71 | 2.5 | 32.4% | 11.3% | 83.1% |
| sexton | 68 | 3.1 | 23.5% | 23.5% | 80.9% |
| monitor | 66 | 2.8 | 25.8% | 6.1% | 86.4% |
| seer | 66 | 2.6 | 39.4% | 7.6% | 89.4% |
| magistrate | 64 | 2.5 | 35.9% | 10.9% | 85.9% |
| veteran | 62 | 4.6 | 4.8% | 32.3% | 98.4% |
| chronicler | 57 | 3.0 | 19.3% | 10.5% | 73.7% |
| psychologist | 55 | 2.7 | 32.7% | 14.5% | 83.6% |
| executor | 54 | 3.5 | 18.5% | 11.1% | 94.4% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 73 | 44 | 0.0% | 32.9% |
| gravedigger | 62 | 14 | 1.6% | 45.2% |
| surveyor | 61 | 9 | 9.8% | 45.9% |
| archivist | 60 | 13 | 0.0% | 36.7% |
| dowser | 52 | 19 | 3.8% | 48.1% |
| lamplighter | 49 | 35 | 0.0% | 46.9% |
| nightwatch | 48 | 24 | 2.1% | 25.0% |
| clerk | 47 | 11 | 2.1% | 55.3% |
| rumormonger | 46 | 9 | 2.2% | 47.8% |
| registrar | 45 | 12 | 0.0% | 48.9% |
| executor | 43 | 9 | 0.0% | 41.9% |
| medium | 43 | 25 | 0.0% | 44.2% |
| magistrate | 37 | 8 | 0.0% | 35.1% |
| seer | 36 | 11 | 0.0% | 33.3% |
| psychologist | 35 | 6 | 0.0% | 37.1% |
| augur | 34 | 5 | 0.0% | 52.9% |
| warden | 33 | 30 | 0.0% | 51.5% |
| chronicler | 33 | 11 | 0.0% | 63.6% |
| monitor | 25 | 5 | 0.0% | 64.0% |
| martyr | 13 | 0 | 7.7% | 46.2% |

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
| No kill night survived since the claim | 13 | 23.1% | – |
| One kill night survived | 125 | 36.0% | 36% |
| Two or more | 49 | 38.8% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 452 | 279 | 61.7% | 65% |
| Mid claim (worth 3) | 716 | 301 | 42.0% | 41% |
| Low claim (worth 2) | 291 | 101 | 34.7% | – |
| Claim worth nothing now (spent, Martyr, ...) | 2087 | 346 | 16.6% | – |
| The Warden | 100 | 49 | 49.0% | 22% |
| Never claimed | 1863 | 141 | 7.6% | 8% |

- Strong good claimants hanged: 53 of 390 (13.6%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 1.28 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 144, Minion 203, both 0, neither 38 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.51 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.44 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 35.
- Readings about others doubted: 0.58 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 19.97 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.11 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 136 of 210 (64.8%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, passive (n=300 games, 11889 good votes)

- Yes: 4910 (41.3%). Close: 1072 (9.0%). Pivotal: 2090 (17.6%); close and pivotal: 211 (1.8%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 4880 | 1137 |
| town_pressure | 932 | 227 |
| shared_execution_priority | 902 | 153 |
| prefers_block | 346 | 81 |
| player_votes_no | 262 | 66 |
| self_nomination | 195 | 4 |
| revenant_curse | 73 | 6 |
| trusts_nominee | 38 | 14 |
| gravedigger_wants_hanging | 29 | 4 |
| ill_omened_cost | 15 | 6 |
| resentment | 11 | 3 |
| distrusts_nominator | 4 | 1 |

## Marked watch

- Games with Marked dealt: 76; with an evil Marked claim: 25.
- (a) The real holder was never hanged: 22 of 25 games with an evil Marked claim; 62 of 76 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 1 | +0.015 | 0 | 1 | 1 |
| Minion | 2 | — | 0 | 2 | 2 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (300 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 7093 | 0.46 | 4.93 | +0.60 (1013) | +0.34 (1154) | −0.39 (1113) | 46.7% | 37.3% | 1032 |
| veteran | 853 | 0.37 | 1.39 | +0.63 (91) | +0.58 (76) | −0.24 (137) | 54.5% | 50.7% | 297 |
| monitor | 2560 | 0.36 | 5.32 | +0.29 (261) | +0.18 (467) | −0.24 (365) | 35.9% | 35.0% | 537 |
| gravedigger | 4093 | 0.34 | 4.44 | +0.19 (329) | +0.17 (446) | −0.25 (424) | 42.5% | 42.1% | 1799 |
| rumormonger | 31625 | 0.31 | 4.59 | +0.18 (6815) | +0.17 (9491) | −0.49 (1568) | 41.8% | 39.3% | 7345 |
| chronicler | 4097 | 0.30 | 4.20 | +0.34 (430) | +0.29 (436) | −0.22 (394) | 49.7% | 44.9% | 1769 |
| archivist | 28690 | 0.30 | 3.94 | +0.64 (1392) | +0.58 (2600) | −0.19 (6305) | 34.9% | 36.9% | 6964 |
| martyr | 1299 | 0.28 | 2.70 | – | – | −0.18 (271) | – | – | 493 |
| warden | 29 | 0.25 | 1.31 | +0.09 (7) | +0.10 (11) | – | 38.9% | 32.9% | 4 |
| surveyor | 25136 | 0.25 | 5.38 | +0.26 (3402) | +0.22 (4669) | −0.21 (3277) | 42.2% | 38.1% | 5917 |
| confessor | 7517 | 0.24 | 3.19 | +0.19 (1085) | +0.17 (2166) | −0.40 (695) | 33.4% | 34.3% | 1777 |
| magistrate | 2801 | 0.23 | 3.45 | +0.20 (276) | +0.17 (439) | −0.24 (332) | 38.6% | 39.3% | 909 |
| secret_claim | 9319 | 0.22 | 5.75 | +0.05 (2) | – | −0.13 (1890) | 100.0% | 100.0% | 3036 |
| psychologist | 1231 | 0.21 | 2.72 | +0.49 (50) | +0.47 (27) | −0.15 (132) | 64.9% | 38.9% | 405 |
| augur | 494 | 0.18 | 1.45 | +0.21 (46) | +0.15 (65) | −0.15 (42) | 41.4% | 37.8% | 212 |
| sighting | 954 | 0.17 | 3.15 | +0.25 (72) | +0.18 (95) | −0.12 (142) | 43.1% | 33.8% | 107 |
| claim | 4440 | 0.17 | 5.38 | – | – | −0.14 (211) | – | – | 468 |
| nightwatch | 267 | 0.15 | 0.83 | +0.23 (29) | +0.17 (28) | −0.12 (48) | 50.9% | 34.1% | 5 |
| clerk | 19622 | 0.13 | 4.95 | +0.08 (3718) | +0.08 (5911) | −0.26 (979) | 38.6% | 35.3% | 3264 |
| seer | 1767 | 0.12 | 0.92 | +0.09 (200) | +0.12 (445) | −0.09 (283) | 31.0% | 36.2% | 197 |
| executor | 717 | 0.11 | 2.41 | – | – | −0.22 (8) | – | – | 26 |
| registrar | 537 | 0.09 | 1.38 | +0.22 (4) | +0.22 (6) | −1.23 (1) | 40.0% | 41.7% | 3 |
| sexton | 22 | 0.08 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 3804 | 0.46 | 4.93 | +0.56 (560) | +0.35 (692) | −0.39 (538) | 44.7% | 36.2% | 605 |
| veteran | 425 | 0.36 | 1.39 | +0.62 (47) | +0.56 (28) | −0.25 (58) | 62.7% | 58.4% | 199 |
| gravedigger | 2757 | 0.35 | 4.44 | +0.20 (227) | +0.17 (295) | −0.26 (245) | 43.5% | 43.6% | 1284 |
| monitor | 2019 | 0.34 | 5.32 | +0.24 (226) | +0.17 (396) | −0.23 (260) | 36.3% | 34.3% | 423 |
| chronicler | 2216 | 0.32 | 3.89 | +0.38 (213) | +0.32 (187) | −0.22 (221) | 53.2% | 48.0% | 1053 |
| rumormonger | 11913 | 0.32 | 4.55 | +0.19 (2288) | +0.17 (2855) | −0.47 (578) | 44.5% | 42.3% | 3839 |
| archivist | 11313 | 0.30 | 3.28 | +0.67 (480) | +0.57 (859) | −0.19 (2242) | 35.8% | 38.2% | 3731 |
| martyr | 595 | 0.28 | 2.57 | – | – | −0.19 (112) | – | – | 274 |
| surveyor | 9645 | 0.25 | 5.16 | +0.26 (1208) | +0.22 (1520) | −0.23 (1105) | 44.3% | 40.4% | 3112 |
| warden | 29 | 0.25 | 1.31 | +0.09 (7) | +0.10 (11) | – | 38.9% | 32.9% | 4 |
| confessor | 5024 | 0.24 | 3.19 | +0.19 (724) | +0.16 (1542) | −0.46 (430) | 32.0% | 33.3% | 1204 |
| magistrate | 2109 | 0.23 | 3.45 | +0.20 (203) | +0.18 (357) | −0.23 (237) | 36.2% | 37.7% | 694 |
| secret_claim | 4173 | 0.23 | 5.75 | +0.05 (2) | – | −0.13 (745) | 100.0% | 100.0% | 1749 |
| psychologist | 696 | 0.21 | 2.72 | +0.53 (20) | +0.43 (14) | −0.16 (66) | 58.8% | 38.6% | 270 |
| augur | 292 | 0.19 | 1.45 | +0.24 (26) | +0.14 (29) | −0.17 (23) | 47.3% | 42.8% | 142 |
| claim | 2020 | 0.18 | 5.28 | – | – | −0.14 (129) | – | – | 338 |
| sighting | 901 | 0.17 | 3.15 | +0.23 (68) | +0.19 (89) | −0.13 (136) | 43.3% | 34.7% | 100 |
| nightwatch | 228 | 0.15 | 0.83 | +0.24 (28) | +0.18 (25) | −0.12 (36) | 52.8% | 34.1% | 5 |
| clerk | 6866 | 0.14 | 4.95 | +0.09 (1176) | +0.08 (1814) | −0.27 (319) | 39.3% | 36.0% | 1518 |
| executor | 380 | 0.12 | 2.41 | – | – | −0.22 (8) | – | – | 22 |
| seer | 1346 | 0.12 | 0.92 | +0.09 (147) | +0.11 (331) | −0.09 (222) | 30.8% | 35.4% | 138 |
| registrar | 275 | 0.10 | 1.38 | +0.22 (4) | +0.22 (6) | −1.23 (1) | 40.0% | 41.7% | 3 |
| sexton | 17 | 0.08 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 47.5% / 44.4% (4322) | – | 28.7% / 31.1% (821) | – | 30.4% of 1240 | 34.5% of 582 | 701 (−0.86) / 160 (+0.40) | 144 (−0.39) / 104 (+1.59) |
| archivist | 50.7% / 42.1% (929) | 0.0% / 43.3% (38) | 2.4% / 27.9% (372) | – | 38.4% of 3855 | 39.1% of 1610 | 326 (−0.19) / 51 (+0.43) | 93 (−0.07) / 52 (+0.29) |
| surveyor | 52.3% / 44.2% (1962) | 47.2% / 48.5% (36) | 22.5% / 30.0% (730) | – | 35.3% of 2141 | 36.8% of 866 | 484 (−0.07) / 8 (+0.35) | 221 (−0.07) / 22 (+1.47) |
| clerk | 46.3% / 38.5% (2130) | 28.9% / 42.1% (149) | 20.5% / 27.3% (711) | – | 14.1% of 797 | 48.4% of 335 | 733 (−0.08) / 89 (+0.28) | 254 (−0.08) / 46 (+0.48) |
| confessor | 47.4% / 39.9% (848) | 33.3% / 41.9% (39) | 22.4% / 29.0% (1379) | – | 32.3% of 685 | 58.3% of 345 | 147 (−0.18) / 74 (+0.32) | 258 (−0.13) / 29 (+0.42) |
| secret_claim | – | – | 100.0% / 100.0% (2) | – | 48.2% of 599 | 34.3% of 1329 | 0 / 163 (+0.72) | 0 / 331 (+1.02) |
| dowser | 50.9% / 38.8% (914) | 43.5% / 45.3% (62) | 24.6% / 25.3% (276) | – | 30.1% of 1383 | 26.7% of 281 | 119 (−0.24) / 13 (+0.23) | 21 (−0.07) / 3 (+1.42) |
| gravedigger | 53.4% / 53.8% (219) | – | 36.3% / 36.2% (303) | – | 40.5% of 390 | 29.2% of 236 | 107 (−0.10) / 15 (+1.84) | 117 (−0.14) / 32 (+1.78) |
| chronicler | 62.2% / 53.2% (275) | – | 33.6% / 36.7% (125) | – | 43.1% of 276 | 37.9% of 269 | 93 (−0.56) / 17 (+0.19) | 56 (−0.39) / 52 (+1.10) |
| magistrate | 46.9% / 43.4% (292) | 40.0% / 42.9% (5) | 24.3% / 31.3% (263) | – | 35.8% of 388 | 33.3% of 291 | 92 (−0.13) / 3 (+0.28) | 66 (−0.08) / 13 (+0.38) |
| claim | – | – | – | – | 60.9% of 151 | 31.6% of 117 | 8 (−0.08) / 959 (+0.16) | 20 (−0.08) / 427 (+0.28) |
| monitor | 43.1% / 39.3% (401) | 37.5% / 40.8% (16) | 22.9% / 24.0% (205) | – | 37.7% of 438 | 32.3% of 263 | 103 (−1.07) / 50 (+0.32) | 24 (−0.53) / 63 (+2.04) |
| seer | 35.5% / 37.5% (400) | 33.3% / 34.4% (9) | 2.9% / 23.7% (69) | – | 36.6% of 513 | 31.2% of 80 | 58 (−0.21) / 29 (+0.30) | 3 (−0.15) / 18 (+0.15) |
| sighting | 48.7% / 35.8% (117) | – | 27.5% / 31.4% (40) | – | 29.4% of 360 | 25.0% of 108 | 4 (−0.64) / 98 (+0.23) | 6 (−0.67) / 58 (+0.27) |
| psychologist | 76.9% / 42.6% (26) | – | 0.0% / 25.4% (8) | – | 29.9% of 137 | 44.6% of 56 | 71 (−0.14) / 6 (+0.54) | 112 (−0.10) / 10 (+0.64) |
| martyr | – | – | – | – | 41.8% of 196 | 50.0% of 20 | 5 (−0.08) / 43 (+0.67) | 0 / 6 (+0.93) |
| veteran | 62.7% / 58.4% (75) | – | – | – | 48.3% of 120 | – | 31 (−0.60) / 0 | – |
| executor | – | – | – | – | 47.1% of 17 | – | 197 (−0.08) / 0 | 139 (−0.08) / 0 |
| augur | 44.7% / 41.2% (38) | 0.0% / 50.0% (1) | 56.2% / 46.2% (16) | – | 42.1% of 38 | 22.7% of 22 | 7 (−0.50) / 6 (+0.39) | 12 (−0.19) / 6 (+0.40) |
| registrar | 40.0% / 33.3% (5) | 40.0% / 50.0% (5) | – | – | 0.0% of 5 | 0.0% of 1 | 187 (−0.08) / 0 | 57 (−0.08) / 0 |
| nightwatch | 55.3% / 34.8% (47) | 0.0% / 42.9% (1) | 40.0% / 25.0% (5) | – | 26.8% of 123 | 0.0% of 24 | 4 (−0.13) / 7 (+0.38) | 0 / 5 (+0.05) |
| warden | 38.9% / 32.9% (18) | – | – | – | 0.0% of 2 | – | 5 (−0.51) / 0 | – |
| sexton | – | – | – | – | – | – | 16 (−0.08) / 0 | 1 (−0.05) / 0 |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| core:chronicler+claim+clerk+confessorx2+dowserx2+executorx2+registrarx2+rumormonger+surveyor | 27 | 2.76 | 4.10 | +2.58 (2) | – | – | 100.0% | 100.0% | 4 |
| item:alibix5+lamplighterx2+sightingx17 | 16 | 1.92 | 3.01 | – | – | – | – | – | 4 |
| core:claimx2+gravedigger+surveyor | 12 | 1.90 | 4.28 | – | – | – | – | – | 4 |
| item:alibix7+nightwatchx3+sightingx10 | 18 | 1.59 | 2.61 | – | – | – | – | – | 4 |
| item:alibix6+nightwatchx2+sightingx7 | 18 | 1.56 | 2.64 | +2.64 (1) | – | – | 100.0% | 100.0% | 2 |
| item:alibix3+lamplighter+nightwatchx4+sightingx5 | 18 | 1.55 | 4.12 | – | – | −1.85 (1) | – | – | 3 |
| item:alibix5+lamplighterx2+nightwatch+sightingx4 | 33 | 1.54 | 3.32 | – | – | −1.89 (2) | – | – | 7 |
| item:alibix4+lamplighterx3+nightwatchx3+sightingx10 | 17 | 1.52 | 4.08 | – | – | −0.68 (1) | – | – | 5 |
| item:alibix3+nightwatchx4+sightingx4 | 18 | 1.50 | 4.30 | – | – | −0.86 (2) | – | – | 4 |
| item:alibix3+lamplighterx3+nightwatchx3+sightingx9 | 34 | 1.46 | 4.82 | +1.47 (1) | +0.37 (1) | −0.78 (5) | 50.0% | 41.7% | 2 |
| item:alibix4+lamplighterx3+nightwatchx3+sightingx5 | 18 | 1.44 | 4.13 | – | – | – | – | – | 6 |
| item:alibix3+nightwatch+sightingx8 | 36 | 1.43 | 4.75 | – | – | −1.43 (4) | – | – | 2 |
| item:alibix6+nightwatchx2+sightingx6 | 18 | 1.42 | 2.80 | – | – | −1.97 (2) | – | – | 0 |
| item:alibix6+nightwatchx3+sightingx7 | 16 | 1.38 | 2.95 | – | – | −2.34 (1) | – | – | 2 |
| item:alibix6+nightwatch+sightingx9 | 18 | 1.38 | 3.70 | – | – | −1.05 (1) | – | – | 1 |
| item:alibix3+lamplighter+nightwatchx5+sightingx5 | 17 | 1.36 | 3.70 | – | – | – | – | – | 6 |
| item:alibix4+nightwatchx4+sightingx7 | 18 | 1.35 | 3.93 | – | +1.02 (1) | −0.46 (1) | 0.0% | 0.0% | 5 |
| item:alibix3+lamplighterx5+sightingx10 | 18 | 1.35 | 3.74 | – | +0.06 (1) | – | 0.0% | 0.0% | 4 |
| item:alibix3+lamplighter+nightwatchx3+sightingx5 | 18 | 1.34 | 4.13 | – | – | – | – | – | 3 |
| item:alibix5+nightwatchx2+sightingx10 | 26 | 1.33 | 2.89 | +2.72 (2) | – | −0.51 (1) | 100.0% | 50.0% | 3 |
| item:alibix5+nightwatchx3+sightingx8 | 18 | 1.30 | 2.73 | – | – | – | – | – | 4 |
| item:alibix3+lamplighterx3+nightwatchx3+sightingx3 | 25 | 1.30 | 4.26 | – | – | −0.84 (3) | – | – | 8 |
| item:alibi+lamplighterx2+nightwatch+sightingx4 | 24 | 1.28 | 4.08 | +0.10 (1) | +0.11 (3) | −1.19 (1) | 25.0% | 20.0% | 4 |
| item:alibix4+lamplighterx3+nightwatchx3+sightingx9 | 17 | 1.28 | 3.14 | – | +0.32 (1) | −1.00 (2) | 0.0% | 50.0% | 4 |
| core:chronicler+dowserx3+rumormonger | 35 | 1.26 | 3.71 | +1.44 (7) | – | – | 100.0% | 42.9% | 10 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:archivist+dowserx3+monitorx3+seerx2 | 16 | 0.44 | 1.77 | +1.47 (2) | – | −0.13 (2) | 100.0% | 100.0% | 5 |
| npc:claim+dowser+registrar | 11 | 0.42 | 2.13 | +0.38 (1) | +0.06 (2) | −0.48 (1) | 33.3% | 40.0% | 0 |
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
| npc:confessorx3+psychologistx3 | 13 | 0.30 | 0.95 | – | – | – | – | – | 8 |
| npc:archivist+registrarx2+rumormonger+surveyor | 42 | 0.30 | 1.90 | +0.07 (2) | +0.19 (4) | −0.14 (1) | 33.3% | 16.7% | 11 |
| npc:chronicler+magistrate | 12 | 0.30 | 0.86 | +0.47 (3) | – | – | 100.0% | 77.8% | 4 |
| npc:alibi+magistratex2+registrar+rumormonger+sighting+surveyor | 37 | 0.29 | 1.49 | – | – | −0.05 (1) | – | – | 12 |
| npc:claim+dowser | 23 | 0.28 | 1.79 | – | +0.15 (3) | −0.12 (4) | 0.0% | 30.2% | 2 |
| npc:confessor+sighting | 14 | 0.28 | 0.77 | +0.07 (2) | – | – | 100.0% | 33.3% | 2 |
| npc:registrar+seer | 28 | 0.28 | 0.83 | – | – | −0.43 (4) | – | – | 9 |
| npc:dowserx3+nightwatch+rumormonger+surveyor | 21 | 0.28 | 1.18 | – | +0.17 (1) | – | 0.0% | 0.0% | 0 |
| npc:archivist+clerk+confessorx3+dowserx2+magistratex3+psychologist | 15 | 0.26 | 0.85 | – | – | – | – | – | 4 |
| npc:confessor+dowser+rumormonger+seer+surveyor | 30 | 0.26 | 1.18 | – | – | – | – | – | 13 |
| npc:archivist+chronicler+clerk+rumormonger | 14 | 0.25 | 0.90 | +0.25 (2) | +0.07 (1) | −0.16 (2) | 66.7% | 55.6% | 3 |
| npc:augurx2+confessorx2 | 15 | 0.25 | 1.33 | – | – | −0.22 (1) | – | – | 8 |
| npc:archivist+dowser+magistrate+rumormonger | 40 | 0.25 | 1.31 | +0.12 (2) | – | – | 100.0% | 41.7% | 16 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, passive | 138.5 | 291.6 | 1105.5 |

Slowest seeds: 100215 (10 NPCs passive, 1106 s), 100162 (10 NPCs passive, 878 s), 100043 (10 NPCs passive, 821 s), 100253 (10 NPCs passive, 582 s), 100078 (10 NPCs passive, 502 s), 100251 (10 NPCs passive, 444 s), 100232 (10 NPCs passive, 440 s), 100019 (10 NPCs passive, 439 s), 100154 (10 NPCs passive, 414 s), 100230 (10 NPCs passive, 394 s), 100290 (10 NPCs passive, 388 s), 100196 (10 NPCs passive, 388 s), 100178 (10 NPCs passive, 379 s), 100260 (10 NPCs passive, 376 s), 100156 (10 NPCs passive, 373 s), 100012 (10 NPCs passive, 372 s), 100210 (10 NPCs passive, 370 s), 100226 (10 NPCs passive, 367 s), 100231 (10 NPCs passive, 358 s), 100259 (10 NPCs passive, 354 s)

