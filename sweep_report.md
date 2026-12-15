# Balance sweep report

Records: 300 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `139547b86a`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, passive | 300 | 30.3% (25.4%–35.8%) | 5.12 | 1.27 | 1.24 | 2.99 | 0.7% | 0.17 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, passive | 12.01 | 8.8% | 38.6% | 5.55 | 20.6% | 20.9% | 18.1% |

### End reasons and solvability

**10 NPCs, passive** (n=300)

- Only two townsfolk remain and the Demon still walks among them.: 111 (37.0%)
- No good soul remains.: 98 (32.7%)
- The Demon's host was executed.: 91 (30.3%)
- Demon evidence on the board: 76.0% of games; good win rate 32.9% of 228
- Demon evidence reachable: 100.0% of games; good win rate 30.3% of 300
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, passive

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 97 | 40.2% | 203 | 25.6% | +14.6 (+3.1 to +26.0) **\*** |
| dowser | 114 | 36.8% | 186 | 26.3% | +10.5 (-0.4 to +21.4) |
| martyr | 72 | 25.0% | 228 | 32.0% | -7.0 (-18.7 to +4.7) |
| lamplighter | 83 | 34.9% | 217 | 28.6% | +6.4 (-5.5 to +18.3) |
| veteran | 62 | 25.8% | 238 | 31.5% | -5.7 (-18.1 to +6.7) |
| medium | 90 | 26.7% | 210 | 31.9% | -5.2 (-16.3 to +5.9) |
| chronicler | 57 | 26.3% | 243 | 31.3% | -5.0 (-17.8 to +7.9) |
| rumormonger | 183 | 28.4% | 117 | 33.3% | -4.9 (-15.7 to +5.8) |
| clerk | 175 | 28.6% | 125 | 32.8% | -4.2 (-14.8 to +6.4) |
| monitor | 66 | 33.3% | 234 | 29.5% | +3.8 (-8.9 to +16.6) |
| surveyor | 161 | 28.6% | 139 | 32.4% | -3.8 (-14.3 to +6.6) |
| psychologist | 55 | 27.3% | 245 | 31.0% | -3.7 (-16.9 to +9.4) |
| executor | 54 | 33.3% | 246 | 29.7% | +3.7 (-10.2 to +17.5) |
| sexton | 68 | 27.9% | 232 | 31.0% | -3.1 (-15.3 to +9.1) |
| magistrate | 64 | 28.1% | 236 | 30.9% | -2.8 (-15.3 to +9.7) |
| archivist | 155 | 31.6% | 145 | 29.0% | +2.6 (-7.7 to +13.0) |
| registrar | 144 | 29.2% | 156 | 31.4% | -2.2 (-12.6 to +8.2) |
| gravedigger | 101 | 31.7% | 199 | 29.6% | +2.0 (-9.0 to +13.1) |
| augur | 71 | 31.0% | 229 | 30.1% | +0.9 (-11.4 to +13.1) |
| confessor | 86 | 30.2% | 214 | 30.4% | -0.1 (-11.6 to +11.4) |
| warden | 76 | 30.3% | 224 | 30.4% | -0.1 (-12.0 to +11.9) |
| seer | 66 | 30.3% | 234 | 30.3% | -0.0 (-12.6 to +12.5) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| scion | 137 | 33.6% | 163 | 27.6% | +6.0 (-4.5 to +16.4) |
| poisoner | 152 | 27.6% | 148 | 33.1% | -5.5 (-15.9 to +4.9) |
| revenant | 158 | 29.7% | 142 | 31.0% | -1.2 (-11.7 to +9.2) |
| changeling | 153 | 30.7% | 147 | 29.9% | +0.8 (-9.6 to +11.2) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| unrequited | 70 | 35.7% | 230 | 28.7% | +7.0 (-5.6 to +19.7) |
| delusional | 77 | 27.3% | 223 | 31.4% | -4.1 (-15.8 to +7.5) |
| marked | 76 | 27.6% | 224 | 31.2% | -3.6 (-15.4 to +8.1) |
| ill_omened | 77 | 31.2% | 223 | 30.0% | +1.1 (-10.8 to +13.1) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 3 night-walkers | 146 | 24.7% | 154 | 35.7% | -11.1 (-21.4 to -0.8) **\*** |
| 4 night-walkers | 101 | 36.6% | 199 | 27.1% | +9.5 (-1.7 to +20.7) |
| 5 night-walkers | 53 | 34.0% | 247 | 29.6% | +4.4 (-9.6 to +18.4) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 183 | 4.2 | 8.7% | 26.8% | 98.4% |
| clerk | 175 | 4.1 | 10.3% | 21.7% | 97.1% |
| surveyor | 161 | 4.2 | 8.1% | 26.7% | 96.9% |
| archivist | 155 | 3.8 | 16.1% | 22.6% | 96.8% |
| registrar | 144 | 2.7 | 38.9% | 9.7% | 93.8% |
| dowser | 114 | 2.0 | 61.4% | 8.8% | 92.1% |
| gravedigger | 101 | 2.5 | 39.6% | 14.9% | 92.1% |
| nightwatch | 97 | 2.0 | 67.0% | 1.0% | 86.6% |
| medium | 90 | 3.1 | 23.3% | 21.1% | 88.9% |
| confessor | 86 | 2.7 | 41.9% | 12.8% | 93.0% |
| lamplighter | 83 | 2.8 | 30.1% | 8.4% | 89.2% |
| warden | 76 | 3.0 | 31.6% | 18.4% | 86.8% |
| martyr | 72 | 3.7 | 6.9% | 22.2% | 90.3% |
| augur | 71 | 2.6 | 39.4% | 7.0% | 84.5% |
| sexton | 68 | 3.4 | 25.0% | 25.0% | 83.8% |
| monitor | 66 | 3.7 | 15.2% | 13.6% | 92.4% |
| seer | 66 | 2.5 | 48.5% | 7.6% | 92.4% |
| magistrate | 64 | 2.7 | 37.5% | 10.9% | 84.4% |
| veteran | 62 | 4.8 | 6.5% | 32.3% | 96.8% |
| chronicler | 57 | 3.4 | 12.3% | 19.3% | 84.2% |
| psychologist | 55 | 3.2 | 27.3% | 21.8% | 83.6% |
| executor | 54 | 3.2 | 22.2% | 11.1% | 92.6% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 74 | 44 | 0.0% | 33.8% |
| gravedigger | 62 | 14 | 1.6% | 48.4% |
| archivist | 61 | 13 | 1.6% | 37.7% |
| surveyor | 61 | 9 | 9.8% | 44.3% |
| dowser | 54 | 19 | 3.7% | 53.7% |
| lamplighter | 50 | 35 | 0.0% | 42.0% |
| clerk | 47 | 11 | 2.1% | 38.3% |
| rumormonger | 47 | 9 | 4.3% | 46.8% |
| nightwatch | 46 | 24 | 2.2% | 34.8% |
| registrar | 44 | 12 | 0.0% | 50.0% |
| executor | 43 | 9 | 0.0% | 37.2% |
| medium | 43 | 25 | 0.0% | 37.2% |
| magistrate | 37 | 8 | 0.0% | 35.1% |
| seer | 37 | 11 | 2.7% | 48.6% |
| psychologist | 36 | 6 | 0.0% | 30.6% |
| augur | 35 | 5 | 0.0% | 34.3% |
| chronicler | 34 | 11 | 0.0% | 44.1% |
| warden | 33 | 30 | 0.0% | 36.4% |
| monitor | 26 | 5 | 0.0% | 57.7% |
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
| One kill night survived | 133 | 35.3% | 36% |
| Two or more | 63 | 41.3% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 502 | 308 | 61.4% | 65% |
| Mid claim (worth 3) | 780 | 325 | 41.7% | 41% |
| Low claim (worth 2) | 320 | 104 | 32.5% | – |
| Claim worth nothing now (spent, Martyr, ...) | 2329 | 369 | 15.8% | – |
| The Warden | 93 | 41 | 44.1% | 22% |
| Never claimed | 1897 | 145 | 7.6% | 8% |

- Strong good claimants hanged: 32 of 390 (8.2%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 1.27 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 113, Minion 237, both 0, neither 30 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.64 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.56 a game.
- Vouches caught (someone saw the subject out): 1, in 1 catches; lies about another rebutted at the meeting: 53.
- Readings about others doubted: 0.63 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 21.26 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.12 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 136 of 210 (64.8%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, passive (n=300 games, 13071 good votes)

- Yes: 4825 (36.9%). Close: 1727 (13.2%). Pivotal: 2093 (16.0%); close and pivotal: 278 (2.1%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 4779 | 1111 |
| shared_execution_priority | 998 | 146 |
| town_pressure | 951 | 213 |
| player_votes_no | 589 | 92 |
| self_nomination | 341 | 9 |
| prefers_block | 284 | 66 |
| revenant_curse | 252 | 2 |
| trusts_nominee | 55 | 15 |
| ill_omened_cost | 50 | 5 |
| gravedigger_wants_hanging | 42 | 6 |
| resentment | 14 | 2 |

## Marked watch

- Games with Marked dealt: 76; with an evil Marked claim: 23.
- (a) The real holder was never hanged: 20 of 23 games with an evil Marked claim; 65 of 76 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 1 | -0.236 | 0 | 1 | 1 |
| Minion | 2 | -0.113 | 0 | 2 | 2 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (300 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 6584 | 0.44 | 4.58 | +0.51 (1018) | +0.33 (1219) | −0.37 (920) | 45.5% | 36.7% | 979 |
| veteran | 695 | 0.31 | 1.60 | +0.54 (77) | +0.52 (61) | −0.20 (88) | 55.8% | 46.4% | 264 |
| gravedigger | 3695 | 0.31 | 3.99 | +0.18 (309) | +0.14 (508) | −0.22 (322) | 37.8% | 36.7% | 1646 |
| archivist | 30626 | 0.28 | 4.68 | +0.64 (1615) | +0.55 (2796) | −0.18 (6677) | 36.6% | 37.6% | 7414 |
| chronicler | 4868 | 0.26 | 4.34 | +0.29 (532) | +0.26 (496) | −0.20 (500) | 51.8% | 46.4% | 2040 |
| martyr | 1342 | 0.26 | 2.52 | – | – | −0.17 (283) | – | – | 524 |
| rumormonger | 33207 | 0.25 | 5.51 | +0.14 (7399) | +0.13 (9829) | −0.39 (1568) | 42.9% | 39.9% | 7525 |
| monitor | 2275 | 0.24 | 4.32 | +0.18 (277) | +0.16 (440) | −0.16 (299) | 38.6% | 37.1% | 448 |
| surveyor | 25651 | 0.23 | 4.90 | +0.25 (3822) | +0.20 (4850) | −0.18 (3283) | 44.1% | 38.9% | 5853 |
| warden | 23 | 0.23 | 1.09 | +0.08 (6) | +0.08 (9) | – | 40.0% | 35.3% | 1 |
| magistrate | 2963 | 0.21 | 2.59 | +0.32 (293) | +0.16 (402) | −0.20 (390) | 42.2% | 38.2% | 1027 |
| confessor | 6424 | 0.21 | 2.32 | +0.15 (1106) | +0.14 (2059) | −0.35 (496) | 34.9% | 34.3% | 1272 |
| augur | 687 | 0.20 | 1.67 | +0.20 (71) | +0.23 (83) | −0.14 (70) | 46.1% | 43.4% | 281 |
| secret_claim | 10644 | 0.19 | 5.73 | – | – | −0.11 (2195) | – | – | 3263 |
| sighting | 997 | 0.17 | 2.39 | +0.23 (68) | +0.18 (70) | −0.12 (184) | 49.3% | 34.8% | 87 |
| claim | 4609 | 0.15 | 5.28 | – | – | −0.13 (226) | – | – | 355 |
| nightwatch | 201 | 0.15 | 0.83 | +0.26 (29) | +0.20 (14) | −0.12 (37) | 67.4% | 36.1% | 0 |
| psychologist | 699 | 0.11 | 1.43 | +0.46 (19) | +0.32 (32) | −0.11 (39) | 37.3% | 32.2% | 134 |
| clerk | 16336 | 0.11 | 4.95 | +0.07 (2696) | +0.07 (4277) | −0.20 (1040) | 38.7% | 35.7% | 2832 |
| seer | 1434 | 0.10 | 0.68 | +0.08 (112) | +0.11 (416) | −0.08 (226) | 21.2% | 33.7% | 131 |
| executor | 605 | 0.07 | 1.03 | – | – | – | – | – | 7 |
| registrar | 444 | 0.07 | 1.49 | +0.13 (4) | +0.13 (7) | −0.93 (1) | 36.4% | 38.5% | 3 |
| sexton | 17 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 3638 | 0.42 | 4.27 | +0.49 (518) | +0.33 (729) | −0.36 (503) | 41.5% | 35.0% | 580 |
| gravedigger | 2144 | 0.32 | 3.99 | +0.19 (174) | +0.15 (253) | −0.23 (182) | 40.7% | 40.1% | 1049 |
| veteran | 423 | 0.31 | 1.60 | +0.54 (44) | +0.45 (29) | −0.18 (47) | 60.3% | 52.2% | 202 |
| chronicler | 2519 | 0.27 | 4.34 | +0.30 (280) | +0.25 (228) | −0.20 (246) | 55.1% | 49.5% | 1159 |
| archivist | 10986 | 0.27 | 4.68 | +0.65 (515) | +0.53 (775) | −0.17 (2158) | 39.9% | 39.3% | 3774 |
| rumormonger | 11735 | 0.25 | 5.51 | +0.15 (2345) | +0.13 (2774) | −0.35 (525) | 45.8% | 42.9% | 3785 |
| monitor | 1778 | 0.25 | 4.32 | +0.20 (227) | +0.16 (343) | −0.16 (232) | 39.8% | 38.3% | 350 |
| martyr | 584 | 0.24 | 2.52 | – | – | −0.15 (123) | – | – | 249 |
| surveyor | 8929 | 0.24 | 4.87 | +0.25 (1224) | +0.20 (1409) | −0.19 (1028) | 46.5% | 41.9% | 2915 |
| confessor | 4671 | 0.21 | 2.32 | +0.15 (800) | +0.14 (1579) | −0.39 (349) | 33.6% | 33.7% | 916 |
| magistrate | 2056 | 0.20 | 2.59 | +0.29 (208) | +0.16 (310) | −0.21 (265) | 40.2% | 38.1% | 707 |
| augur | 363 | 0.20 | 1.67 | +0.20 (38) | +0.19 (35) | −0.12 (26) | 52.1% | 46.9% | 181 |
| warden | 20 | 0.20 | 1.09 | +0.08 (6) | +0.08 (9) | – | 40.0% | 35.3% | 1 |
| secret_claim | 4416 | 0.19 | 5.64 | – | – | −0.11 (778) | – | – | 1767 |
| sighting | 912 | 0.17 | 2.39 | +0.23 (59) | +0.19 (60) | −0.12 (170) | 49.6% | 35.8% | 84 |
| claim | 1958 | 0.16 | 5.28 | – | – | −0.13 (134) | – | – | 245 |
| nightwatch | 186 | 0.15 | 0.83 | +0.26 (24) | +0.20 (14) | −0.12 (32) | 63.2% | 35.9% | 0 |
| clerk | 5327 | 0.13 | 4.95 | +0.08 (792) | +0.08 (1213) | −0.21 (305) | 39.5% | 36.2% | 1300 |
| psychologist | 464 | 0.12 | 1.43 | +0.46 (16) | +0.30 (23) | −0.11 (29) | 41.0% | 32.4% | 111 |
| seer | 1005 | 0.10 | 0.68 | +0.09 (85) | +0.11 (280) | −0.08 (156) | 23.3% | 32.0% | 85 |
| executor | 252 | 0.09 | 1.03 | – | – | – | – | – | 7 |
| registrar | 190 | 0.08 | 1.49 | +0.13 (4) | +0.13 (7) | −0.93 (1) | 36.4% | 38.5% | 3 |
| sexton | 8 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 49.2% / 45.4% (4236) | – | 29.4% / 31.1% (883) | – | 28.2% of 1194 | 33.8% of 557 | 674 (−0.67) / 137 (+0.29) | 155 (−0.39) / 114 (+1.30) |
| archivist | 53.2% / 43.0% (933) | 0.0% / 41.3% (33) | 5.9% / 28.5% (324) | – | 39.6% of 3714 | 37.8% of 1455 | 303 (−0.19) / 43 (+0.38) | 76 (−0.09) / 74 (+0.38) |
| surveyor | 55.7% / 46.4% (1901) | 32.7% / 38.5% (49) | 21.8% / 29.7% (683) | – | 36.2% of 2019 | 36.6% of 748 | 381 (−0.07) / 6 (+0.29) | 158 (−0.06) / 20 (+1.25) |
| clerk | 47.7% / 39.5% (1335) | 30.2% / 40.9% (149) | 21.1% / 26.4% (521) | – | 15.1% of 737 | 46.6% of 309 | 540 (−0.06) / 91 (+0.21) | 189 (−0.06) / 46 (+0.41) |
| confessor | 48.1% / 40.6% (930) | 25.0% / 43.0% (28) | 24.3% / 28.9% (1421) | – | 29.7% of 529 | 49.3% of 347 | 120 (−0.15) / 54 (+0.30) | 219 (−0.11) / 38 (+0.38) |
| secret_claim | – | – | – | – | 46.6% of 597 | 32.6% of 1534 | 0 / 155 (+0.53) | 0 / 363 (+0.91) |
| dowser | 49.1% / 37.7% (813) | 34.1% / 41.1% (85) | 25.8% / 27.3% (349) | – | 28.8% of 1206 | 29.5% of 339 | 75 (−0.20) / 5 (+0.29) | 45 (−0.07) / 4 (+1.13) |
| chronicler | 60.8% / 53.1% (352) | – | 42.3% / 41.5% (156) | – | 43.1% of 353 | 38.5% of 244 | 109 (−0.41) / 22 (+0.29) | 76 (−0.40) / 48 (+1.00) |
| gravedigger | 55.5% / 54.3% (220) | 100.0% / 20.0% (1) | 24.8% / 25.2% (206) | – | 41.5% of 311 | 34.8% of 135 | 87 (−0.13) / 11 (+2.52) | 74 (−0.12) / 21 (+0.99) |
| magistrate | 59.2% / 44.0% (228) | 22.2% / 42.4% (27) | 25.5% / 32.6% (263) | – | 35.8% of 464 | 38.4% of 198 | 70 (−0.10) / 2 (+0.20) | 56 (−0.08) / 7 (+0.42) |
| claim | – | – | – | – | 67.9% of 140 | 32.0% of 122 | 11 (−0.07) / 1009 (+0.14) | 13 (−0.07) / 418 (+0.25) |
| monitor | 41.4% / 39.9% (432) | 40.0% / 39.6% (15) | 34.1% / 32.5% (123) | – | 40.7% of 450 | 33.3% of 120 | 93 (−0.83) / 81 (+0.25) | 38 (−0.68) / 45 (+0.67) |
| seer | 33.5% / 35.3% (230) | 33.3% / 33.3% (9) | 4.0% / 25.9% (126) | – | 35.8% of 383 | 36.4% of 44 | 68 (−0.15) / 19 (+0.21) | 6 (−0.13) / 20 (+0.11) |
| sighting | 54.5% / 37.5% (99) | 100.0% / 33.3% (1) | 21.1% / 27.1% (19) | – | 32.7% of 425 | 24.4% of 123 | 3 (−0.66) / 101 (+0.31) | 3 (−0.91) / 52 (+0.31) |
| martyr | – | – | – | – | 43.8% of 235 | – | 6 (−0.06) / 44 (+0.69) | – |
| psychologist | 100.0% / 58.5% (16) | – | 0.0% / 14.2% (23) | – | 38.5% of 52 | 22.0% of 41 | 88 (−0.07) / 0 | 129 (−0.08) / 4 (+0.12) |
| veteran | 60.3% / 52.2% (73) | – | – | – | 41.2% of 114 | – | 34 (−0.53) / 0 | – |
| augur | 52.6% / 52.7% (38) | – | 51.4% / 40.6% (35) | – | 41.2% of 34 | 41.4% of 29 | 13 (−0.39) / 5 (+0.37) | 19 (−0.34) / 9 (+0.43) |
| executor | – | – | – | – | – | – | 154 (−0.06) / 0 | 83 (−0.06) / 0 |
| registrar | 40.0% / 33.3% (5) | 33.3% / 42.9% (6) | – | – | 0.0% of 1 | – | 128 (−0.06) / 0 | 42 (−0.07) / 0 |
| nightwatch | 66.7% / 35.8% (36) | 0.0% / 37.5% (2) | – | – | 23.9% of 109 | 0.0% of 15 | 3 (−0.08) / 5 (+0.46) | 0 / 0 |
| warden | 40.0% / 35.3% (15) | – | – | – | 0.0% of 2 | – | 2 (−0.34) / 0 | – |
| sexton | – | – | – | – | – | – | 6 (−0.06) / 0 | 2 (−0.06) / 0 |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibix3+nightwatchx4+sightingx11 | 18 | 2.67 | 5.21 | – | – | −4.12 (2) | – | – | 4 |
| core:archivist+clerk+dowserx3+gravedigger+magistrate+psychologistx2+rumormonger+secret_claim | 27 | 2.34 | 5.71 | – | – | – | – | – | 3 |
| core:alibix2+archivist+clerk+dowserx2+lamplighterx4+magistratex3+monitorx2+sightingx7+surveyor | 17 | 1.94 | 5.32 | +3.22 (2) | – | – | 100.0% | 100.0% | 1 |
| core:archivist+chronicler+confessorx2+dowserx4+executorx2+rumormonger+surveyor | 18 | 1.94 | 4.85 | – | – | – | – | – | 5 |
| core:alibix5+chronicler+clerk+dowserx2+nightwatchx5+sightingx4+surveyor | 18 | 1.84 | 3.46 | – | – | – | – | – | 2 |
| item:alibix4+lamplighterx3+nightwatchx3+sightingx5 | 26 | 1.83 | 5.25 | – | – | −2.12 (3) | – | – | 8 |
| core:alibix5+archivist+clerk+dowserx3+monitorx3+nightwatchx2+rumormonger+seerx3+sightingx6 | 18 | 1.74 | 3.38 | – | – | – | – | – | 0 |
| item:alibix3+lamplighterx4+nightwatchx2+sightingx4 | 25 | 1.58 | 3.81 | – | – | −0.36 (1) | – | – | 4 |
| core:alibix5+archivist+clerk+dowserx3+monitorx2+nightwatchx2+rumormonger+seerx3+sightingx5 | 18 | 1.56 | 4.18 | – | – | – | – | – | 0 |
| core:archivist+clerk+psychologist+registrarx4+surveyor | 14 | 1.56 | 2.49 | – | – | −1.53 (4) | – | – | 4 |
| item:alibix3+lamplighterx3+nightwatchx2+sightingx3 | 36 | 1.51 | 5.12 | – | +0.82 (1) | −1.16 (1) | 0.0% | 25.0% | 5 |
| core:alibix4+chronicler+clerk+dowserx2+nightwatchx4+sightingx4+surveyor | 18 | 1.46 | 3.18 | – | – | – | – | – | 2 |
| item:lamplighterx4+nightwatchx4+sightingx2 | 18 | 1.46 | 2.64 | – | +0.58 (2) | −1.12 (2) | 0.0% | 41.7% | 6 |
| core:alibix5+archivist+chronicler+claimx2+clerk+dowserx2+monitorx3+nightwatchx4+registrarx4+sightingx2+surveyor | 16 | 1.45 | 3.12 | – | – | – | – | – | 2 |
| item:alibix4+lamplighterx2+nightwatchx2+sightingx4 | 18 | 1.43 | 4.21 | – | – | −0.77 (6) | – | – | 2 |
| core:alibix3+archivist+clerk+confessorx2+dowserx2+lamplighterx3+nightwatchx2+rumormonger+sightingx3 | 17 | 1.42 | 4.17 | – | +0.95 (1) | – | 0.0% | 0.0% | 2 |
| item:alibix5+nightwatchx5+sightingx4 | 17 | 1.41 | 3.43 | – | – | – | – | – | 4 |
| item:alibix6+nightwatchx2+sightingx2 | 27 | 1.40 | 2.87 | – | – | −1.52 (3) | – | – | 6 |
| item:alibix6+nightwatchx4+sightingx8 | 36 | 1.40 | 5.77 | – | – | −1.45 (4) | – | – | 4 |
| core:alibix4+archivist+confessorx3+lamplighterx2+monitor+nightwatchx3+seerx3+sightingx4+surveyor+veteran | 17 | 1.39 | 3.84 | – | – | – | – | – | 2 |
| core:alibix4+archivist+augur+locationx2+magistrate+nightwatchx4+rumormonger+sightingx8+surveyor | 18 | 1.39 | 2.92 | – | +2.22 (2) | – | 0.0% | 0.0% | 2 |
| core:archivist+clerk+confessorx2+dowserx3+psychologistx2+rumormonger+secret_claimx2 | 18 | 1.38 | 4.09 | – | +0.96 (1) | – | 0.0% | 0.0% | 5 |
| item:alibix7+nightwatchx3+sightingx6 | 18 | 1.38 | 3.45 | – | – | – | – | – | 2 |
| item:alibix5+lamplighterx3+nightwatchx3+sightingx6 | 18 | 1.37 | 5.13 | – | – | −2.01 (1) | – | – | 4 |
| item:alibix5+lamplighterx2+nightwatchx3+sightingx7 | 27 | 1.37 | 4.14 | – | – | – | – | – | 3 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:archivist+confessor+dowserx3+gravedigger+lamplighter+registrar+rumormonger | 13 | 0.74 | 2.31 | – | – | – | – | – | 4 |
| npc:augur+dowserx2 | 12 | 0.60 | 2.10 | – | +0.07 (1) | −0.83 (2) | 0.0% | 33.3% | 5 |
| npc:claim+registrar+surveyor | 10 | 0.48 | 1.37 | – | – | −0.16 (5) | – | – | 0 |
| npc:archivist+claim+clerk+registrar | 41 | 0.39 | 2.03 | – | – | −0.05 (3) | – | – | 5 |
| npc:chronicler+dowserx3+rumormonger | 18 | 0.38 | 2.38 | +0.27 (3) | +0.42 (2) | – | 60.0% | 40.0% | 4 |
| npc:dowserx5+magistrate | 21 | 0.38 | 2.47 | – | +0.14 (3) | −0.26 (1) | 0.0% | 27.8% | 8 |
| npc:augurx2+dowser+nightwatch+rumormonger | 27 | 0.38 | 1.52 | +0.37 (3) | +0.23 (2) | – | 60.0% | 25.0% | 3 |
| npc:archivist+claim+registrar+surveyor | 21 | 0.36 | 1.37 | – | – | – | – | – | 0 |
| npc:dowser+monitorx2+rumormonger+surveyor | 33 | 0.36 | 1.89 | +0.13 (2) | +0.32 (6) | −0.11 (4) | 25.0% | 50.0% | 8 |
| npc:dowserx2+gravedigger+nightwatchx2 | 10 | 0.36 | 1.68 | – | – | – | – | – | 4 |
| npc:archivist+dowser+registrar+surveyor | 31 | 0.36 | 1.95 | +0.15 (6) | – | −0.07 (1) | 100.0% | 48.3% | 1 |
| npc:chronicler+rumormonger+surveyor | 44 | 0.32 | 2.95 | +0.27 (2) | +0.10 (3) | −0.19 (2) | 40.0% | 41.7% | 17 |
| npc:archivist+nightwatch+sighting | 34 | 0.32 | 2.36 | +0.10 (3) | +0.10 (4) | −0.07 (2) | 42.9% | 48.6% | 15 |
| npc:archivist+augurx2+dowserx2+magistrate | 23 | 0.32 | 1.84 | – | +0.42 (2) | −0.10 (2) | 0.0% | 33.3% | 6 |
| npc:archivist+confessorx2+dowserx2 | 16 | 0.31 | 1.29 | – | +0.17 (1) | −0.50 (2) | 0.0% | 50.0% | 7 |
| npc:clerk+magistratex4+seer | 16 | 0.30 | 1.07 | +0.38 (1) | +0.17 (1) | – | 50.0% | 75.0% | 9 |
| npc:surveyor+veteran | 15 | 0.30 | 0.87 | +0.61 (3) | +0.13 (1) | −0.31 (1) | 75.0% | 60.0% | 3 |
| npc:nightwatchx3+veteran | 13 | 0.29 | 1.48 | +0.22 (2) | +0.79 (2) | −0.33 (1) | 50.0% | 36.7% | 2 |
| npc:dowserx2+rumormonger+seerx2 | 11 | 0.29 | 1.26 | – | +0.07 (2) | – | 0.0% | 0.0% | 5 |
| npc:dowserx2+nightwatchx3 | 14 | 0.28 | 0.80 | +0.49 (3) | +0.11 (3) | −0.10 (2) | 50.0% | 46.7% | 1 |
| npc:rumormonger+surveyor | 14 | 0.28 | 2.03 | – | +0.09 (1) | −0.12 (1) | 0.0% | 0.0% | 6 |
| npc:dowserx3 | 13 | 0.27 | 1.66 | – | +0.12 (2) | −0.09 (1) | 0.0% | 41.7% | 10 |
| npc:chronicler+dowser+registrar+rumormonger | 49 | 0.27 | 1.20 | +0.13 (2) | – | −0.23 (11) | 100.0% | 66.7% | 8 |
| npc:chronicler+confessor+rumormonger | 44 | 0.27 | 1.80 | +0.27 (2) | +0.12 (4) | −0.05 (1) | 33.3% | 26.4% | 14 |
| npc:archivist+claim+confessor+registrar | 40 | 0.27 | 1.79 | – | +0.07 (1) | −0.07 (9) | 0.0% | 50.0% | 5 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, passive | 130.8 | 323.6 | 1040.6 |

Slowest seeds: 100169 (10 NPCs passive, 1041 s), 100195 (10 NPCs passive, 773 s), 100210 (10 NPCs passive, 692 s), 100079 (10 NPCs passive, 605 s), 100253 (10 NPCs passive, 603 s), 100225 (10 NPCs passive, 602 s), 100001 (10 NPCs passive, 538 s), 100217 (10 NPCs passive, 521 s), 100189 (10 NPCs passive, 483 s), 100000 (10 NPCs passive, 473 s), 100196 (10 NPCs passive, 457 s), 100012 (10 NPCs passive, 456 s), 100061 (10 NPCs passive, 450 s), 100268 (10 NPCs passive, 438 s), 100191 (10 NPCs passive, 428 s), 100007 (10 NPCs passive, 427 s), 100162 (10 NPCs passive, 424 s), 100187 (10 NPCs passive, 407 s), 100201 (10 NPCs passive, 394 s), 100104 (10 NPCs passive, 379 s)

