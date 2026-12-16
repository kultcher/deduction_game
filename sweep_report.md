# Balance sweep report

Records: 300 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `fb3b2e7717`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, passive | 300 | 33.0% (27.9%–38.5%) | 5.01 | 1.32 | 1.24 | 2.85 | 0.7% | 0.18 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, passive | 11.45 | 9.7% | 34.5% | 5.31 | 21.5% | 21.7% | 19.0% |

### End reasons and solvability

**10 NPCs, passive** (n=300)

- No good soul remains.: 108 (36.0%)
- The Demon's host was executed.: 99 (33.0%)
- Only two townsfolk remain and the Demon still walks among them.: 93 (31.0%)
- Demon evidence on the board: 76.0% of games; good win rate 36.0% of 228
- Demon evidence reachable: 100.0% of games; good win rate 33.0% of 300
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, passive

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 97 | 46.4% | 203 | 26.6% | +19.8 (+8.2 to +31.4) **\*** |
| dowser | 114 | 42.1% | 186 | 27.4% | +14.7 (+3.6 to +25.8) **\*** |
| registrar | 144 | 27.1% | 156 | 38.5% | -11.4 (-21.9 to -0.8) **\*** |
| surveyor | 161 | 29.8% | 139 | 36.7% | -6.9 (-17.6 to +3.8) |
| medium | 90 | 28.9% | 210 | 34.8% | -5.9 (-17.2 to +5.5) |
| seer | 66 | 28.8% | 234 | 34.2% | -5.4 (-17.9 to +7.1) |
| martyr | 72 | 29.2% | 228 | 34.2% | -5.0 (-17.2 to +7.1) |
| veteran | 62 | 29.0% | 238 | 34.0% | -5.0 (-17.8 to +7.8) |
| psychologist | 55 | 29.1% | 245 | 33.9% | -4.8 (-18.2 to +8.6) |
| lamplighter | 83 | 30.1% | 217 | 34.1% | -4.0 (-15.7 to +7.7) |
| archivist | 155 | 34.8% | 145 | 31.0% | +3.8 (-6.8 to +14.4) |
| clerk | 175 | 31.4% | 125 | 35.2% | -3.8 (-14.6 to +7.1) |
| sexton | 68 | 35.3% | 232 | 32.3% | +3.0 (-9.9 to +15.8) |
| augur | 71 | 35.2% | 229 | 32.3% | +2.9 (-9.8 to +15.6) |
| chronicler | 57 | 35.1% | 243 | 32.5% | +2.6 (-11.1 to +16.3) |
| gravedigger | 101 | 34.7% | 199 | 32.2% | +2.5 (-8.8 to +13.8) |
| monitor | 66 | 34.8% | 234 | 32.5% | +2.4 (-10.6 to +15.3) |
| warden | 76 | 31.6% | 224 | 33.5% | -1.9 (-14.0 to +10.2) |
| rumormonger | 183 | 33.3% | 117 | 32.5% | +0.9 (-10.0 to +11.7) |
| confessor | 86 | 32.6% | 214 | 33.2% | -0.6 (-12.4 to +11.1) |
| executor | 54 | 33.3% | 246 | 32.9% | +0.4 (-13.5 to +14.3) |
| magistrate | 64 | 32.8% | 236 | 33.1% | -0.2 (-13.2 to +12.7) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| poisoner | 152 | 29.6% | 148 | 36.5% | -6.9 (-17.5 to +3.7) |
| scion | 137 | 35.8% | 163 | 30.7% | +5.1 (-5.6 to +15.8) |
| changeling | 153 | 34.6% | 147 | 31.3% | +3.3 (-7.3 to +14.0) |
| revenant | 158 | 32.3% | 142 | 33.8% | -1.5 (-12.2 to +9.1) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 77 | 26.0% | 223 | 35.4% | -9.5 (-21.1 to +2.2) |
| unrequited | 70 | 38.6% | 230 | 31.3% | +7.3 (-5.6 to +20.1) |
| ill_omened | 77 | 35.1% | 223 | 32.3% | +2.8 (-9.5 to +15.1) |
| marked | 76 | 32.9% | 224 | 33.0% | -0.1 (-12.4 to +12.1) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 4 night-walkers | 101 | 38.6% | 199 | 30.2% | +8.5 (-3.0 to +19.9) |
| 3 night-walkers | 146 | 28.8% | 154 | 37.0% | -8.2 (-18.8 to +2.3) |
| 5 night-walkers | 53 | 34.0% | 247 | 32.8% | +1.2 (-12.9 to +15.2) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 183 | 4.2 | 7.1% | 26.8% | 97.8% |
| clerk | 175 | 3.9 | 9.7% | 27.4% | 97.1% |
| surveyor | 161 | 3.9 | 8.7% | 29.2% | 97.5% |
| archivist | 155 | 3.8 | 15.5% | 21.9% | 95.5% |
| registrar | 144 | 2.7 | 36.1% | 12.5% | 93.1% |
| dowser | 114 | 2.1 | 58.8% | 12.3% | 92.1% |
| gravedigger | 101 | 2.4 | 40.6% | 12.9% | 91.1% |
| nightwatch | 97 | 2.0 | 67.0% | 2.1% | 86.6% |
| medium | 90 | 2.9 | 24.4% | 23.3% | 91.1% |
| confessor | 86 | 2.6 | 39.5% | 12.8% | 94.2% |
| lamplighter | 83 | 2.7 | 33.7% | 10.8% | 90.4% |
| warden | 76 | 2.8 | 32.9% | 13.2% | 84.2% |
| martyr | 72 | 3.5 | 6.9% | 15.3% | 91.7% |
| augur | 71 | 2.6 | 40.8% | 4.2% | 84.5% |
| sexton | 68 | 3.1 | 26.5% | 26.5% | 83.8% |
| monitor | 66 | 3.6 | 15.2% | 7.6% | 92.4% |
| seer | 66 | 2.5 | 48.5% | 6.1% | 92.4% |
| magistrate | 64 | 2.6 | 40.6% | 10.9% | 84.4% |
| veteran | 62 | 4.5 | 8.1% | 29.0% | 98.4% |
| chronicler | 57 | 3.4 | 12.3% | 22.8% | 84.2% |
| psychologist | 55 | 3.3 | 25.5% | 25.5% | 81.8% |
| executor | 54 | 3.1 | 22.2% | 11.1% | 92.6% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 74 | 44 | 0.0% | 39.2% |
| gravedigger | 62 | 14 | 1.6% | 53.2% |
| archivist | 61 | 13 | 1.6% | 42.6% |
| surveyor | 60 | 9 | 10.0% | 40.0% |
| dowser | 54 | 19 | 3.7% | 48.1% |
| lamplighter | 49 | 35 | 0.0% | 51.0% |
| nightwatch | 47 | 24 | 2.1% | 25.5% |
| clerk | 47 | 11 | 2.1% | 40.4% |
| rumormonger | 47 | 9 | 4.3% | 40.4% |
| registrar | 44 | 12 | 0.0% | 50.0% |
| medium | 43 | 25 | 0.0% | 53.5% |
| executor | 43 | 9 | 0.0% | 34.9% |
| magistrate | 37 | 8 | 0.0% | 21.6% |
| seer | 37 | 11 | 2.7% | 40.5% |
| psychologist | 35 | 6 | 0.0% | 37.1% |
| augur | 35 | 5 | 0.0% | 42.9% |
| chronicler | 34 | 11 | 0.0% | 41.2% |
| warden | 33 | 30 | 0.0% | 30.3% |
| monitor | 26 | 5 | 0.0% | 50.0% |
| martyr | 11 | 0 | 0.0% | 36.4% |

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
| No kill night survived since the claim | 14 | 7.1% | – |
| One kill night survived | 125 | 32.8% | 36% |
| Two or more | 64 | 35.9% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 495 | 308 | 62.2% | 65% |
| Mid claim (worth 3) | 746 | 310 | 41.6% | 41% |
| Low claim (worth 2) | 302 | 101 | 33.4% | – |
| Claim worth nothing now (spent, Martyr, ...) | 2225 | 349 | 15.7% | – |
| The Warden | 92 | 44 | 47.8% | 22% |
| Never claimed | 1894 | 143 | 7.6% | 8% |

- Strong good claimants hanged: 34 of 391 (8.7%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 1.32 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 137, Minion 227, both 0, neither 32 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.61 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.55 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 50.
- Readings about others doubted: 0.67 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 20.95 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.10 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 136 of 210 (64.8%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, passive (n=300 games, 12276 good votes)

- Yes: 4876 (39.7%). Close: 1614 (13.1%). Pivotal: 2091 (17.0%); close and pivotal: 244 (2.0%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 4779 | 1063 |
| town_pressure | 923 | 210 |
| shared_execution_priority | 867 | 125 |
| player_votes_no | 568 | 79 |
| prefers_block | 329 | 68 |
| revenant_curse | 268 | 7 |
| self_nomination | 242 | 3 |
| trusts_nominee | 67 | 15 |
| ill_omened_cost | 61 | 11 |
| gravedigger_wants_hanging | 53 | 9 |
| resentment | 10 | 3 |
| distrusts_nominator | 1 | 0 |

## Marked watch

- Games with Marked dealt: 76; with an evil Marked claim: 26.
- (a) The real holder was never hanged: 22 of 26 games with an evil Marked claim; 60 of 76 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 1 | -0.173 | 0 | 1 | 1 |
| Minion | 3 | -0.098 | 0 | 3 | 3 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (300 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 6328 | 0.42 | 4.42 | +0.50 (927) | +0.31 (1148) | −0.35 (914) | 44.7% | 35.7% | 970 |
| veteran | 820 | 0.32 | 1.32 | +0.56 (92) | +0.53 (53) | −0.18 (102) | 63.4% | 50.1% | 330 |
| gravedigger | 4077 | 0.31 | 4.48 | +0.18 (378) | +0.14 (524) | −0.24 (317) | 41.9% | 41.0% | 1834 |
| archivist | 29472 | 0.28 | 4.68 | +0.62 (1542) | +0.55 (2653) | −0.18 (6409) | 36.8% | 37.9% | 7231 |
| chronicler | 4602 | 0.27 | 3.43 | +0.31 (482) | +0.27 (457) | −0.19 (462) | 51.3% | 45.3% | 2006 |
| martyr | 1600 | 0.26 | 2.52 | – | – | −0.17 (306) | – | – | 632 |
| rumormonger | 31808 | 0.24 | 5.51 | +0.14 (7063) | +0.13 (9437) | −0.38 (1477) | 42.8% | 39.8% | 7310 |
| monitor | 2112 | 0.24 | 4.32 | +0.18 (265) | +0.16 (404) | −0.16 (271) | 39.6% | 38.3% | 438 |
| warden | 12 | 0.24 | 1.09 | +0.07 (3) | +0.07 (4) | – | 42.9% | 37.5% | 1 |
| surveyor | 24984 | 0.23 | 4.90 | +0.24 (3686) | +0.20 (4728) | −0.19 (3191) | 43.8% | 38.8% | 5792 |
| confessor | 6382 | 0.21 | 2.98 | +0.15 (1068) | +0.14 (2027) | −0.37 (487) | 34.5% | 34.2% | 1354 |
| magistrate | 2683 | 0.20 | 2.59 | +0.26 (284) | +0.15 (379) | −0.19 (353) | 42.8% | 39.8% | 924 |
| augur | 659 | 0.20 | 1.63 | +0.20 (63) | +0.19 (91) | −0.14 (62) | 40.9% | 37.3% | 261 |
| secret_claim | 9658 | 0.19 | 5.73 | – | – | −0.11 (1977) | – | – | 3007 |
| sighting | 984 | 0.17 | 2.39 | +0.23 (65) | +0.19 (80) | −0.12 (174) | 44.8% | 33.7% | 98 |
| claim | 4227 | 0.15 | 5.28 | – | – | −0.15 (174) | – | – | 277 |
| nightwatch | 201 | 0.15 | 0.83 | +0.26 (29) | +0.20 (14) | −0.12 (37) | 67.4% | 36.1% | 0 |
| psychologist | 871 | 0.13 | 1.43 | +0.33 (44) | +0.34 (39) | −0.11 (63) | 53.0% | 43.0% | 240 |
| clerk | 15783 | 0.11 | 4.95 | +0.07 (2614) | +0.07 (4122) | −0.20 (979) | 38.8% | 35.5% | 2700 |
| seer | 1364 | 0.10 | 0.58 | +0.08 (109) | +0.11 (397) | −0.08 (234) | 21.5% | 33.7% | 106 |
| registrar | 444 | 0.07 | 1.49 | +0.13 (4) | +0.13 (7) | −0.40 (3) | 36.4% | 38.5% | 3 |
| executor | 621 | 0.06 | 1.02 | – | – | – | – | – | 2 |
| sexton | 17 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 3507 | 0.41 | 4.31 | +0.49 (500) | +0.32 (675) | −0.33 (482) | 42.6% | 34.3% | 561 |
| gravedigger | 2516 | 0.31 | 4.42 | +0.19 (249) | +0.15 (342) | −0.24 (163) | 42.1% | 41.6% | 1212 |
| veteran | 495 | 0.31 | 1.32 | +0.55 (49) | +0.47 (22) | −0.18 (56) | 69.0% | 55.4% | 244 |
| chronicler | 2448 | 0.28 | 3.12 | +0.34 (238) | +0.26 (207) | −0.20 (225) | 53.5% | 48.4% | 1197 |
| archivist | 10877 | 0.27 | 4.68 | +0.62 (500) | +0.54 (771) | −0.17 (2159) | 39.3% | 40.0% | 3675 |
| martyr | 716 | 0.25 | 2.52 | – | – | −0.16 (125) | – | – | 325 |
| rumormonger | 11706 | 0.25 | 5.51 | +0.15 (2367) | +0.13 (2793) | −0.34 (508) | 45.9% | 43.0% | 3736 |
| monitor | 1738 | 0.24 | 4.32 | +0.20 (229) | +0.16 (334) | −0.17 (218) | 40.7% | 38.9% | 363 |
| surveyor | 8830 | 0.23 | 4.90 | +0.25 (1222) | +0.20 (1410) | −0.20 (994) | 46.4% | 42.0% | 2919 |
| warden | 11 | 0.22 | 1.09 | +0.07 (3) | +0.07 (4) | – | 42.9% | 37.5% | 1 |
| confessor | 4621 | 0.21 | 2.98 | +0.15 (754) | +0.14 (1563) | −0.42 (349) | 32.5% | 33.5% | 976 |
| augur | 350 | 0.21 | 1.63 | +0.22 (29) | +0.18 (38) | −0.13 (32) | 43.3% | 40.4% | 164 |
| secret_claim | 4111 | 0.20 | 5.64 | – | – | −0.11 (715) | – | – | 1665 |
| magistrate | 1828 | 0.19 | 2.59 | +0.24 (196) | +0.15 (287) | −0.20 (231) | 40.6% | 39.6% | 635 |
| claim | 1839 | 0.17 | 5.28 | – | – | −0.16 (107) | – | – | 193 |
| sighting | 898 | 0.17 | 2.39 | +0.23 (57) | +0.20 (66) | −0.12 (162) | 46.3% | 35.0% | 91 |
| nightwatch | 186 | 0.15 | 0.83 | +0.26 (24) | +0.20 (14) | −0.12 (32) | 63.2% | 35.9% | 0 |
| psychologist | 626 | 0.14 | 1.43 | +0.35 (30) | +0.33 (28) | −0.11 (50) | 51.7% | 43.3% | 196 |
| clerk | 5329 | 0.12 | 4.95 | +0.08 (813) | +0.07 (1243) | −0.20 (296) | 39.5% | 35.8% | 1219 |
| seer | 1001 | 0.10 | 0.55 | +0.09 (84) | +0.11 (294) | −0.08 (168) | 22.2% | 32.6% | 68 |
| registrar | 203 | 0.08 | 1.49 | +0.13 (4) | +0.13 (7) | −0.40 (3) | 36.4% | 38.5% | 3 |
| executor | 247 | 0.07 | 1.02 | – | – | – | – | – | 2 |
| sexton | 8 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 49.4% / 45.7% (4293) | – | 28.3% / 30.1% (867) | – | 28.1% of 1182 | 31.7% of 555 | 675 (−0.67) / 143 (+0.28) | 148 (−0.30) / 107 (+1.30) |
| archivist | 52.5% / 43.3% (929) | 0.0% / 43.2% (29) | 3.8% / 30.1% (313) | – | 39.2% of 3702 | 38.3% of 1482 | 292 (−0.19) / 46 (+0.37) | 72 (−0.10) / 87 (+0.36) |
| surveyor | 55.8% / 46.4% (1917) | 35.0% / 37.1% (40) | 20.6% / 29.7% (675) | – | 35.1% of 1960 | 38.5% of 763 | 344 (−0.07) / 5 (+0.24) | 156 (−0.06) / 19 (+1.23) |
| clerk | 47.1% / 38.9% (1383) | 31.3% / 41.5% (147) | 21.9% / 26.1% (526) | – | 13.9% of 749 | 44.7% of 318 | 549 (−0.06) / 87 (+0.22) | 191 (−0.07) / 48 (+0.42) |
| confessor | 46.8% / 40.6% (867) | 25.0% / 43.0% (28) | 24.0% / 29.0% (1422) | – | 30.9% of 486 | 52.2% of 341 | 113 (−0.15) / 57 (+0.29) | 233 (−0.10) / 29 (+0.36) |
| secret_claim | – | – | – | – | 45.0% of 605 | 32.8% of 1352 | 0 / 159 (+0.54) | 0 / 330 (+0.94) |
| dowser | 49.6% / 37.1% (787) | 33.3% / 40.2% (63) | 27.4% / 26.5% (325) | – | 28.1% of 1183 | 27.2% of 320 | 66 (−0.17) / 5 (+0.28) | 42 (−0.07) / 7 (+0.64) |
| gravedigger | 53.3% / 52.7% (291) | 100.0% / 20.0% (1) | 31.1% / 30.9% (299) | – | 38.2% of 306 | 26.8% of 149 | 97 (−0.15) / 12 (+2.85) | 96 (−0.14) / 24 (+1.58) |
| chronicler | 61.3% / 52.9% (313) | – | 34.8% / 37.8% (132) | – | 42.9% of 333 | 36.6% of 224 | 95 (−0.45) / 28 (+0.26) | 77 (−0.41) / 49 (+0.71) |
| claim | – | – | – | – | 73.6% of 91 | 31.2% of 128 | 11 (−0.07) / 996 (+0.14) | 11 (−0.07) / 409 (+0.26) |
| magistrate | 58.3% / 45.1% (192) | 30.2% / 44.5% (43) | 28.6% / 34.5% (248) | – | 35.0% of 397 | 43.9% of 155 | 63 (−0.09) / 2 (+0.20) | 49 (−0.08) / 7 (+0.42) |
| monitor | 41.3% / 39.9% (416) | 40.0% / 39.6% (15) | 38.6% / 35.7% (132) | – | 40.5% of 420 | 34.2% of 114 | 88 (−0.81) / 77 (+0.24) | 38 (−0.63) / 44 (+0.68) |
| seer | 30.9% / 35.8% (249) | 33.3% / 33.3% (9) | 3.3% / 26.0% (120) | – | 38.1% of 394 | 34.9% of 43 | 67 (−0.15) / 12 (+0.10) | 5 (−0.14) / 19 (+0.11) |
| sighting | 51.0% / 36.6% (102) | 100.0% / 33.3% (1) | 20.0% / 27.0% (20) | – | 32.6% of 408 | 24.3% of 115 | 4 (−0.85) / 100 (+0.28) | 4 (−0.75) / 51 (+0.29) |
| martyr | – | – | – | – | 38.5% of 265 | – | 6 (−0.06) / 56 (+0.69) | – |
| psychologist | 100.0% / 64.6% (30) | – | 0.0% / 20.5% (28) | – | 34.5% of 87 | 31.2% of 64 | 100 (−0.09) / 0 | 112 (−0.08) / 9 (+0.24) |
| veteran | 68.2% / 54.3% (66) | – | 80.0% / 70.0% (5) | – | 39.7% of 136 | 66.7% of 3 | 37 (−0.50) / 0 | 4 (−0.35) / 0 |
| augur | 54.3% / 50.5% (35) | – | 31.2% / 29.2% (32) | – | 39.0% of 41 | 45.7% of 35 | 12 (−0.43) / 5 (+0.27) | 15 (−0.38) / 11 (+0.39) |
| executor | – | – | – | – | – | – | 145 (−0.06) / 0 | 92 (−0.06) / 0 |
| registrar | 40.0% / 33.3% (5) | 33.3% / 42.9% (6) | – | – | 66.7% of 3 | – | 137 (−0.06) / 0 | 41 (−0.07) / 0 |
| nightwatch | 66.7% / 35.8% (36) | 0.0% / 37.5% (2) | – | – | 23.9% of 109 | 0.0% of 15 | 3 (−0.07) / 5 (+0.46) | 0 / 0 |
| warden | 42.9% / 37.5% (7) | – | – | – | 0.0% of 1 | – | 2 (−0.39) / 0 | – |
| sexton | – | – | – | – | – | – | 5 (−0.06) / 0 | 3 (−0.06) / 0 |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibix3+nightwatchx4+sightingx11 | 18 | 2.66 | 5.19 | – | – | −4.12 (2) | – | – | 4 |
| core:archivist+clerk+dowserx3+gravedigger+magistrate+psychologistx2+rumormonger+secret_claim | 27 | 2.34 | 5.71 | – | – | – | – | – | 3 |
| core:chronicler+dowserx2+rumormonger+secret_claim | 16 | 1.93 | 4.26 | +1.38 (1) | – | – | 100.0% | 50.0% | 9 |
| item:alibix6+nightwatchx2+sightingx9 | 18 | 1.80 | 3.75 | – | – | – | – | – | 2 |
| core:alibix5+archivist+chronicler+confessorx3+dowserx3+psychologist+registrarx3+seer+sightingx8+warden | 17 | 1.77 | 4.52 | – | +1.60 (2) | – | 0.0% | 0.0% | 0 |
| item:alibix5+lamplighterx2+nightwatchx4+sightingx5 | 18 | 1.76 | 3.99 | – | – | – | – | – | 3 |
| core:alibix3+archivist+executorx2+gravedigger+lamplighterx3+rumormonger+sightingx5 | 18 | 1.71 | 3.15 | – | – | – | – | – | 4 |
| core:archivist+clerk+psychologist+registrarx4+surveyor | 14 | 1.56 | 2.49 | – | – | −1.54 (4) | – | – | 4 |
| core:alibix2+archivist+clerk+dowserx4+gravedigger+lamplighterx2+nightwatchx2+psychologistx3+seerx5+sightingx2+surveyor | 18 | 1.54 | 4.96 | – | – | – | – | – | 2 |
| item:alibix7+nightwatchx4+sightingx4 | 17 | 1.50 | 2.64 | – | – | – | – | – | 4 |
| core:archivist+confessorx2+magistratex3+monitorx3+rumormonger+surveyor | 17 | 1.49 | 2.65 | – | +1.14 (2) | – | 0.0% | 0.0% | 6 |
| item:lamplighterx4+nightwatchx4+sightingx2 | 18 | 1.46 | 2.64 | +2.50 (2) | +0.58 (2) | −1.12 (2) | 50.0% | 58.3% | 4 |
| item:alibix2+nightwatchx4+sightingx8 | 27 | 1.45 | 3.81 | – | – | −1.96 (2) | – | – | 4 |
| item:alibix3+lamplighterx3+nightwatchx2+sightingx3 | 18 | 1.45 | 5.12 | – | +0.83 (1) | – | 0.0% | 0.0% | 4 |
| core:alibix4+archivist+chronicler+claimx2+clerk+dowserx2+monitorx3+nightwatchx4+registrarx4+sightingx2+surveyor | 16 | 1.45 | 3.10 | – | – | – | – | – | 2 |
| item:alibix4+lamplighterx2+nightwatchx2+sightingx4 | 18 | 1.43 | 4.21 | – | – | −0.77 (6) | – | – | 2 |
| item:alibix3+nightwatchx2+sightingx9 | 16 | 1.43 | 2.74 | – | – | – | – | – | 4 |
| item:alibix4+nightwatchx3+sightingx7 | 35 | 1.41 | 5.81 | – | +0.06 (1) | −1.14 (3) | 0.0% | 25.0% | 2 |
| item:alibix3+lamplighterx3+nightwatchx2+sightingx4 | 18 | 1.38 | 2.43 | – | – | −0.97 (2) | – | – | 0 |
| item:alibix4+nightwatchx2+sightingx6 | 63 | 1.37 | 4.19 | +0.64 (2) | – | −1.10 (5) | 100.0% | 66.7% | 7 |
| core:alibix5+archivist+augur+locationx2+magistrate+nightwatchx4+rumormonger+sightingx8+surveyor | 18 | 1.36 | 2.78 | – | +2.11 (2) | – | 0.0% | 0.0% | 2 |
| item:alibix6+nightwatchx4+sightingx9 | 27 | 1.34 | 5.76 | – | – | −2.62 (1) | – | – | 1 |
| item:lamplighterx2+nightwatchx4+sightingx7 | 25 | 1.33 | 4.25 | +0.50 (4) | – | −0.08 (1) | 100.0% | 58.3% | 3 |
| core:alibi+archivist+clerk+confessorx3+lamplighterx2+magistrate+nightwatchx2+secret_claim+seerx4+sightingx4+surveyor | 18 | 1.28 | 3.90 | +2.49 (1) | – | – | 100.0% | 100.0% | 3 |
| item:alibix4+nightwatchx5+sightingx4 | 17 | 1.28 | 2.70 | – | – | – | – | – | 5 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:augur+dowserx2 | 12 | 0.60 | 2.10 | – | +0.07 (1) | −0.83 (2) | 0.0% | 33.3% | 5 |
| npc:augur+dowser | 25 | 0.41 | 1.28 | – | +0.11 (5) | −0.11 (6) | 0.0% | 30.5% | 1 |
| npc:confessor+dowser+registrar | 62 | 0.41 | 3.33 | +0.17 (3) | – | −0.18 (5) | 100.0% | 38.9% | 12 |
| npc:archivist+dowser+registrar+surveyor | 60 | 0.39 | 2.18 | +0.16 (13) | – | −0.10 (2) | 100.0% | 47.7% | 0 |
| npc:claim+dowser+surveyor | 18 | 0.39 | 1.79 | +0.18 (1) | +0.09 (6) | −0.10 (1) | 14.3% | 23.3% | 4 |
| npc:augurx2+dowser+nightwatch+rumormonger | 27 | 0.38 | 1.52 | +0.37 (3) | +0.23 (2) | – | 60.0% | 25.0% | 3 |
| npc:archivist+claim+clerk+registrar | 39 | 0.38 | 2.03 | – | – | −0.05 (3) | – | – | 5 |
| npc:clerk+confessor | 15 | 0.33 | 1.18 | +0.23 (2) | – | −0.35 (2) | 100.0% | 83.3% | 6 |
| npc:archivist+claim+registrar+surveyor | 18 | 0.33 | 1.33 | – | – | – | – | – | 0 |
| npc:archivist+nightwatch+sighting | 34 | 0.32 | 2.36 | +0.10 (3) | +0.10 (4) | −0.07 (2) | 42.9% | 48.6% | 15 |
| npc:archivist+confessorx2+magistrate+monitor | 26 | 0.31 | 1.80 | +0.19 (3) | +0.13 (2) | – | 60.0% | 33.3% | 4 |
| npc:chronicler+confessorx3 | 18 | 0.30 | 0.93 | – | +0.27 (1) | −0.80 (1) | 0.0% | 50.0% | 10 |
| npc:nightwatchx3+veteran | 13 | 0.30 | 1.48 | +0.22 (2) | +0.79 (2) | −0.33 (1) | 50.0% | 36.7% | 2 |
| npc:archivist+claim+confessor+registrar | 45 | 0.29 | 1.77 | – | +0.07 (1) | −0.08 (10) | 0.0% | 50.0% | 7 |
| npc:archivist+dowser+registrar | 10 | 0.29 | 1.47 | +0.09 (2) | – | – | 100.0% | 40.0% | 1 |
| npc:archivist+confessorx3+gravedigger+magistratex2+martyr | 28 | 0.29 | 1.51 | +0.25 (4) | – | – | 100.0% | 75.0% | 10 |
| npc:archivist+dowser+magistratex2+rumormonger | 14 | 0.28 | 0.88 | – | +0.07 (1) | −0.11 (2) | 0.0% | 33.3% | 2 |
| npc:dowser+registrarx3+surveyor | 27 | 0.28 | 1.13 | +0.22 (3) | – | – | 100.0% | 25.0% | 6 |
| npc:chronicler+confessorx2 | 10 | 0.28 | 1.04 | – | +0.15 (2) | −0.60 (1) | 0.0% | 33.3% | 4 |
| npc:archivist+clerk+monitorx4 | 14 | 0.27 | 1.18 | +0.15 (4) | – | – | 100.0% | 100.0% | 6 |
| npc:archivist+confessorx2+registrarx2+rumormonger+surveyor | 24 | 0.27 | 1.09 | – | – | – | – | – | 14 |
| npc:dowserx2+registrar+surveyor | 57 | 0.26 | 1.68 | – | +0.14 (3) | −0.13 (20) | 0.0% | 56.7% | 9 |
| npc:archivist+confessor+dowserx3 | 16 | 0.26 | 0.55 | – | – | −0.20 (2) | – | – | 8 |
| npc:archivist+confessor+dowserx2 | 97 | 0.26 | 1.51 | – | +0.20 (19) | −0.18 (12) | 0.0% | 22.1% | 19 |
| npc:archivist+registrar+surveyor | 33 | 0.26 | 1.17 | – | +0.05 (1) | – | 0.0% | 25.0% | 1 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, passive | 142.3 | 336.1 | 1026.8 |

Slowest seeds: 100169 (10 NPCs passive, 1027 s), 100001 (10 NPCs passive, 728 s), 100253 (10 NPCs passive, 715 s), 100210 (10 NPCs passive, 646 s), 100217 (10 NPCs passive, 611 s), 100195 (10 NPCs passive, 611 s), 100104 (10 NPCs passive, 572 s), 100268 (10 NPCs passive, 544 s), 100265 (10 NPCs passive, 534 s), 100043 (10 NPCs passive, 521 s), 100201 (10 NPCs passive, 484 s), 100000 (10 NPCs passive, 469 s), 100072 (10 NPCs passive, 449 s), 100251 (10 NPCs passive, 424 s), 100108 (10 NPCs passive, 413 s), 100279 (10 NPCs passive, 404 s), 100014 (10 NPCs passive, 396 s), 100157 (10 NPCs passive, 379 s), 100071 (10 NPCs passive, 374 s), 100189 (10 NPCs passive, 370 s)

