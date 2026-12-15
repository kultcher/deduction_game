# Balance sweep report

Records: 300 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `ae1c80d22f`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, passive | 300 | 34.3% (29.2%–39.9%) | 4.83 | 1.32 | 1.30 | 2.73 | 2.0% | 0.22 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, passive | 10.95 | 8.9% | 35.1% | 4.98 | 22.7% | 23.0% | 20.1% |

### End reasons and solvability

**10 NPCs, passive** (n=300)

- The Demon's host was executed.: 103 (34.3%)
- No good soul remains.: 100 (33.3%)
- Only two townsfolk remain and the Demon still walks among them.: 97 (32.3%)
- Demon evidence on the board: 74.0% of games; good win rate 37.8% of 222
- Demon evidence reachable: 100.0% of games; good win rate 34.3% of 300
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, passive

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 97 | 47.4% | 203 | 28.1% | +19.3 (+7.6 to +31.0) **\*** |
| veteran | 62 | 25.8% | 238 | 36.6% | -10.7 (-23.2 to +1.7) |
| martyr | 72 | 26.4% | 228 | 36.8% | -10.5 (-22.4 to +1.5) |
| registrar | 144 | 29.9% | 156 | 38.5% | -8.6 (-19.3 to +2.1) |
| executor | 54 | 27.8% | 246 | 35.8% | -8.0 (-21.4 to +5.4) |
| seer | 66 | 28.8% | 234 | 35.9% | -7.1 (-19.6 to +5.4) |
| dowser | 114 | 38.6% | 186 | 31.7% | +6.9 (-4.3 to +18.0) |
| gravedigger | 101 | 38.6% | 199 | 32.2% | +6.5 (-5.0 to +18.0) |
| monitor | 66 | 37.9% | 234 | 33.3% | +4.5 (-8.6 to +17.7) |
| clerk | 175 | 36.0% | 125 | 32.0% | +4.0 (-6.8 to +14.8) |
| chronicler | 57 | 31.6% | 243 | 35.0% | -3.4 (-16.9 to +10.1) |
| sexton | 68 | 36.8% | 232 | 33.6% | +3.1 (-9.8 to +16.1) |
| medium | 90 | 32.2% | 210 | 35.2% | -3.0 (-14.6 to +8.6) |
| rumormonger | 183 | 35.0% | 117 | 33.3% | +1.6 (-9.3 to +12.6) |
| archivist | 155 | 33.5% | 145 | 35.2% | -1.6 (-12.4 to +9.1) |
| lamplighter | 83 | 33.7% | 217 | 34.6% | -0.8 (-12.8 to +11.2) |
| confessor | 86 | 34.9% | 214 | 34.1% | +0.8 (-11.1 to +12.7) |
| augur | 71 | 33.8% | 229 | 34.5% | -0.7 (-13.3 to +11.9) |
| surveyor | 161 | 34.2% | 139 | 34.5% | -0.4 (-11.1 to +10.4) |
| psychologist | 55 | 34.5% | 245 | 34.3% | +0.3 (-13.6 to +14.2) |
| warden | 76 | 34.2% | 224 | 34.4% | -0.2 (-12.5 to +12.2) |
| magistrate | 64 | 34.4% | 236 | 34.3% | +0.1 (-13.1 to +13.2) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| revenant | 158 | 31.6% | 142 | 37.3% | -5.7 (-16.4 to +5.1) |
| scion | 137 | 36.5% | 163 | 32.5% | +4.0 (-6.8 to +14.8) |
| poisoner | 152 | 34.9% | 148 | 33.8% | +1.1 (-9.7 to +11.8) |
| changeling | 153 | 34.6% | 147 | 34.0% | +0.6 (-10.1 to +11.4) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| ill_omened | 77 | 37.7% | 223 | 33.2% | +4.5 (-8.0 to +16.9) |
| delusional | 77 | 31.2% | 223 | 35.4% | -4.3 (-16.4 to +7.8) |
| marked | 76 | 31.6% | 224 | 35.3% | -3.7 (-15.9 to +8.5) |
| unrequited | 70 | 37.1% | 230 | 33.5% | +3.7 (-9.2 to +16.5) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 5 night-walkers | 53 | 45.3% | 247 | 32.0% | +13.3 (-1.3 to +27.9) |
| 3 night-walkers | 146 | 28.8% | 154 | 39.6% | -10.8 (-21.5 to -0.2) **\*** |
| 4 night-walkers | 101 | 36.6% | 199 | 33.2% | +3.5 (-8.0 to +14.9) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 183 | 3.8 | 4.9% | 23.0% | 97.3% |
| clerk | 175 | 3.8 | 12.6% | 20.0% | 97.1% |
| surveyor | 161 | 3.9 | 7.5% | 29.2% | 96.3% |
| archivist | 155 | 3.6 | 16.1% | 23.9% | 98.1% |
| registrar | 144 | 2.9 | 37.5% | 16.7% | 90.3% |
| dowser | 114 | 1.9 | 60.5% | 11.4% | 91.2% |
| gravedigger | 101 | 2.6 | 36.6% | 12.9% | 91.1% |
| nightwatch | 97 | 2.0 | 60.8% | 7.2% | 89.7% |
| medium | 90 | 2.8 | 28.9% | 20.0% | 92.2% |
| confessor | 86 | 2.2 | 46.5% | 22.1% | 93.0% |
| lamplighter | 83 | 2.7 | 32.5% | 13.3% | 90.4% |
| warden | 76 | 2.8 | 34.2% | 13.2% | 92.1% |
| martyr | 72 | 3.5 | 8.3% | 18.1% | 91.7% |
| augur | 71 | 2.6 | 31.0% | 11.3% | 83.1% |
| sexton | 68 | 3.2 | 23.5% | 27.9% | 80.9% |
| monitor | 66 | 2.8 | 24.2% | 6.1% | 86.4% |
| seer | 66 | 2.6 | 39.4% | 7.6% | 90.9% |
| magistrate | 64 | 2.6 | 35.9% | 10.9% | 85.9% |
| veteran | 62 | 4.7 | 4.8% | 35.5% | 98.4% |
| chronicler | 57 | 3.0 | 19.3% | 8.8% | 73.7% |
| psychologist | 55 | 2.8 | 30.9% | 14.5% | 85.5% |
| executor | 54 | 3.5 | 18.5% | 13.0% | 94.4% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 73 | 44 | 0.0% | 32.9% |
| gravedigger | 62 | 14 | 1.6% | 43.5% |
| surveyor | 61 | 9 | 9.8% | 45.9% |
| archivist | 60 | 13 | 0.0% | 38.3% |
| dowser | 52 | 19 | 3.8% | 50.0% |
| lamplighter | 49 | 35 | 0.0% | 44.9% |
| nightwatch | 48 | 24 | 2.1% | 22.9% |
| clerk | 47 | 11 | 2.1% | 44.7% |
| rumormonger | 46 | 9 | 2.2% | 43.5% |
| registrar | 45 | 12 | 0.0% | 48.9% |
| medium | 43 | 25 | 0.0% | 44.2% |
| executor | 43 | 9 | 0.0% | 39.5% |
| magistrate | 37 | 8 | 0.0% | 37.8% |
| seer | 36 | 11 | 0.0% | 36.1% |
| psychologist | 35 | 6 | 0.0% | 37.1% |
| augur | 34 | 5 | 0.0% | 52.9% |
| chronicler | 33 | 11 | 0.0% | 60.6% |
| warden | 33 | 30 | 0.0% | 48.5% |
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
| No kill night survived since the claim | 16 | 18.8% | – |
| One kill night survived | 127 | 34.6% | 36% |
| Two or more | 50 | 36.0% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 456 | 280 | 61.4% | 65% |
| Mid claim (worth 3) | 737 | 305 | 41.4% | 41% |
| Low claim (worth 2) | 300 | 103 | 34.3% | – |
| Claim worth nothing now (spent, Martyr, ...) | 2094 | 350 | 16.7% | – |
| The Warden | 99 | 49 | 49.5% | 22% |
| Never claimed | 1856 | 140 | 7.5% | 8% |

- Strong good claimants hanged: 52 of 390 (13.3%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 1.32 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 147, Minion 210, both 0, neither 38 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.54 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.46 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 32.
- Readings about others doubted: 0.57 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 20.09 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.09 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 136 of 210 (64.8%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, passive (n=300 games, 12116 good votes)

- Yes: 4816 (39.7%). Close: 1356 (11.2%). Pivotal: 2048 (16.9%); close and pivotal: 218 (1.8%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 4786 | 1130 |
| town_pressure | 901 | 230 |
| shared_execution_priority | 877 | 155 |
| player_votes_no | 541 | 72 |
| prefers_block | 350 | 68 |
| revenant_curse | 270 | 2 |
| self_nomination | 196 | 4 |
| trusts_nominee | 59 | 13 |
| ill_omened_cost | 42 | 6 |
| gravedigger_wants_hanging | 28 | 4 |
| resentment | 12 | 3 |
| distrusts_nominator | 8 | 1 |

## Marked watch

- Games with Marked dealt: 76; with an evil Marked claim: 23.
- (a) The real holder was never hanged: 19 of 23 games with an evil Marked claim; 61 of 76 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 1 | +0.015 | 0 | 1 | 1 |
| Minion | 3 | — | 0 | 3 | 3 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (300 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 7465 | 0.47 | 4.93 | +0.63 (1088) | +0.35 (1181) | −0.40 (1155) | 48.0% | 37.5% | 1104 |
| veteran | 853 | 0.37 | 1.39 | +0.63 (91) | +0.58 (76) | −0.24 (137) | 54.5% | 50.7% | 297 |
| gravedigger | 4174 | 0.34 | 4.44 | +0.20 (354) | +0.17 (434) | −0.25 (433) | 44.9% | 44.5% | 1864 |
| monitor | 2557 | 0.34 | 5.32 | +0.29 (278) | +0.17 (506) | −0.23 (336) | 35.5% | 34.2% | 548 |
| rumormonger | 31879 | 0.31 | 4.59 | +0.18 (6868) | +0.17 (9528) | −0.49 (1555) | 41.9% | 39.3% | 7450 |
| chronicler | 4126 | 0.30 | 4.53 | +0.34 (424) | +0.29 (437) | −0.22 (395) | 49.2% | 44.4% | 1797 |
| archivist | 29182 | 0.30 | 3.94 | +0.66 (1482) | +0.58 (2637) | −0.19 (6357) | 36.0% | 37.4% | 7141 |
| martyr | 1264 | 0.27 | 2.70 | – | – | −0.18 (267) | – | – | 478 |
| surveyor | 25190 | 0.25 | 5.38 | +0.26 (3440) | +0.23 (4666) | −0.22 (3267) | 42.4% | 38.3% | 5955 |
| magistrate | 2889 | 0.24 | 3.45 | +0.22 (300) | +0.18 (442) | −0.23 (358) | 40.4% | 39.9% | 916 |
| confessor | 7381 | 0.24 | 3.19 | +0.19 (1055) | +0.17 (2162) | −0.42 (660) | 32.8% | 33.9% | 1764 |
| warden | 28 | 0.24 | 1.31 | +0.09 (7) | +0.10 (11) | – | 38.9% | 32.9% | 4 |
| secret_claim | 9480 | 0.22 | 5.75 | +0.05 (2) | – | −0.12 (1929) | 100.0% | 100.0% | 3093 |
| psychologist | 1217 | 0.21 | 2.72 | +0.50 (48) | +0.50 (25) | −0.15 (133) | 65.8% | 39.2% | 402 |
| augur | 475 | 0.20 | 1.47 | +0.21 (47) | +0.20 (74) | −0.17 (46) | 38.8% | 37.8% | 181 |
| claim | 4509 | 0.17 | 5.38 | – | – | −0.14 (217) | – | – | 487 |
| sighting | 950 | 0.17 | 3.15 | +0.24 (75) | +0.17 (100) | −0.12 (138) | 42.9% | 34.0% | 105 |
| nightwatch | 267 | 0.15 | 0.83 | +0.23 (29) | +0.17 (28) | −0.12 (48) | 50.9% | 34.0% | 4 |
| clerk | 19834 | 0.13 | 4.95 | +0.08 (3684) | +0.08 (5977) | −0.26 (1006) | 38.1% | 35.0% | 3350 |
| seer | 1767 | 0.12 | 0.92 | +0.09 (200) | +0.11 (446) | −0.09 (283) | 31.0% | 36.1% | 196 |
| executor | 728 | 0.11 | 2.41 | – | – | −0.22 (8) | – | – | 26 |
| registrar | 539 | 0.09 | 1.38 | +0.22 (4) | +0.22 (6) | −1.23 (1) | 40.0% | 41.7% | 3 |
| sexton | 22 | 0.08 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 3904 | 0.47 | 4.93 | +0.57 (578) | +0.36 (698) | −0.40 (551) | 45.3% | 36.5% | 638 |
| veteran | 425 | 0.36 | 1.39 | +0.62 (47) | +0.56 (28) | −0.25 (58) | 62.7% | 58.4% | 199 |
| gravedigger | 2787 | 0.36 | 4.44 | +0.21 (243) | +0.17 (282) | −0.26 (249) | 46.3% | 46.4% | 1319 |
| rumormonger | 11906 | 0.33 | 4.55 | +0.19 (2278) | +0.17 (2830) | −0.47 (574) | 44.6% | 42.2% | 3863 |
| chronicler | 2233 | 0.33 | 4.43 | +0.37 (211) | +0.32 (189) | −0.23 (221) | 52.8% | 47.5% | 1068 |
| monitor | 2027 | 0.31 | 5.32 | +0.24 (247) | +0.16 (438) | −0.22 (231) | 36.1% | 33.6% | 434 |
| archivist | 11408 | 0.29 | 3.28 | +0.67 (505) | +0.57 (872) | −0.19 (2248) | 36.7% | 39.0% | 3782 |
| martyr | 560 | 0.27 | 2.52 | – | – | −0.19 (108) | – | – | 259 |
| surveyor | 9639 | 0.25 | 5.16 | +0.26 (1226) | +0.22 (1532) | −0.23 (1105) | 44.5% | 40.6% | 3092 |
| confessor | 4979 | 0.25 | 3.19 | +0.18 (703) | +0.16 (1552) | −0.47 (422) | 31.2% | 32.9% | 1198 |
| warden | 28 | 0.24 | 1.31 | +0.09 (7) | +0.10 (11) | – | 38.9% | 32.9% | 4 |
| magistrate | 2145 | 0.24 | 3.45 | +0.23 (213) | +0.18 (352) | −0.23 (254) | 37.7% | 38.3% | 695 |
| secret_claim | 4162 | 0.22 | 5.75 | +0.05 (2) | – | −0.13 (747) | 100.0% | 100.0% | 1753 |
| psychologist | 686 | 0.21 | 2.72 | +0.55 (18) | +0.49 (12) | −0.16 (67) | 60.0% | 39.3% | 267 |
| augur | 271 | 0.20 | 1.47 | +0.23 (26) | +0.15 (37) | −0.18 (21) | 41.3% | 39.5% | 115 |
| claim | 2030 | 0.18 | 5.28 | – | – | −0.14 (129) | – | – | 350 |
| sighting | 897 | 0.17 | 3.15 | +0.22 (71) | +0.18 (94) | −0.12 (132) | 43.0% | 34.9% | 98 |
| nightwatch | 228 | 0.15 | 0.83 | +0.24 (28) | +0.18 (25) | −0.12 (36) | 52.8% | 34.0% | 4 |
| clerk | 6815 | 0.14 | 4.95 | +0.09 (1140) | +0.08 (1789) | −0.28 (314) | 38.9% | 35.6% | 1532 |
| executor | 384 | 0.12 | 2.41 | – | – | −0.22 (8) | – | – | 22 |
| seer | 1346 | 0.12 | 0.92 | +0.09 (147) | +0.11 (332) | −0.09 (222) | 30.7% | 35.4% | 137 |
| registrar | 277 | 0.10 | 1.38 | +0.22 (4) | +0.22 (6) | −1.23 (1) | 40.0% | 41.7% | 3 |
| sexton | 17 | 0.08 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 47.6% / 44.4% (4286) | – | 29.1% / 31.2% (822) | – | 30.0% of 1242 | 34.3% of 586 | 696 (−0.86) / 165 (+0.39) | 145 (−0.40) / 101 (+1.66) |
| archivist | 51.1% / 43.2% (959) | 0.0% / 43.3% (38) | 3.9% / 28.0% (380) | – | 38.9% of 3846 | 38.3% of 1619 | 328 (−0.18) / 52 (+0.42) | 97 (−0.09) / 51 (+0.32) |
| surveyor | 52.7% / 44.5% (1987) | 47.2% / 48.5% (36) | 22.0% / 29.7% (735) | – | 35.7% of 2129 | 36.7% of 860 | 486 (−0.07) / 8 (+0.35) | 222 (−0.07) / 21 (+1.54) |
| clerk | 45.5% / 37.8% (2132) | 28.9% / 42.1% (149) | 19.4% / 26.6% (648) | – | 14.1% of 806 | 48.6% of 319 | 734 (−0.08) / 88 (+0.28) | 257 (−0.08) / 46 (+0.48) |
| confessor | 46.3% / 39.5% (816) | 33.3% / 41.9% (39) | 22.3% / 28.9% (1400) | – | 32.3% of 662 | 58.7% of 341 | 140 (−0.17) / 79 (+0.32) | 260 (−0.13) / 28 (+0.41) |
| secret_claim | – | – | 100.0% / 100.0% (2) | – | 48.2% of 639 | 34.4% of 1277 | 0 / 169 (+0.72) | 0 / 322 (+0.99) |
| dowser | 51.5% / 39.2% (938) | 43.5% / 45.3% (62) | 24.6% / 25.3% (276) | – | 30.2% of 1422 | 26.7% of 281 | 123 (−0.23) / 13 (+0.23) | 21 (−0.07) / 3 (+1.42) |
| gravedigger | 55.2% / 55.6% (239) | – | 38.8% / 38.7% (286) | – | 41.7% of 412 | 28.5% of 207 | 111 (−0.10) / 16 (+1.74) | 116 (−0.14) / 27 (+1.76) |
| chronicler | 60.9% / 52.4% (274) | – | 34.9% / 36.8% (126) | – | 43.0% of 277 | 38.1% of 268 | 93 (−0.56) / 18 (+0.20) | 55 (−0.37) / 54 (+1.20) |
| magistrate | 48.0% / 43.9% (304) | 70.0% / 45.7% (10) | 23.9% / 31.2% (251) | – | 36.2% of 412 | 33.6% of 280 | 90 (−0.13) / 3 (+0.28) | 59 (−0.08) / 13 (+0.38) |
| claim | – | – | – | – | 61.3% of 150 | 32.5% of 114 | 9 (−0.08) / 959 (+0.16) | 17 (−0.08) / 431 (+0.27) |
| monitor | 42.8% / 39.1% (416) | 37.5% / 40.8% (16) | 24.9% / 24.1% (253) | – | 37.6% of 433 | 29.9% of 194 | 100 (−1.08) / 57 (+0.31) | 34 (−0.53) / 57 (+1.57) |
| seer | 35.4% / 37.4% (401) | 33.3% / 34.4% (9) | 2.9% / 23.7% (69) | – | 36.6% of 513 | 31.2% of 80 | 58 (−0.21) / 29 (+0.30) | 3 (−0.15) / 18 (+0.15) |
| sighting | 48.0% / 36.0% (125) | – | 27.5% / 31.4% (40) | – | 29.1% of 351 | 25.0% of 108 | 5 (−0.64) / 96 (+0.22) | 6 (−0.67) / 58 (+0.27) |
| psychologist | 81.8% / 44.3% (22) | – | 0.0% / 25.4% (8) | – | 30.9% of 136 | 44.6% of 56 | 69 (−0.12) / 6 (+0.54) | 112 (−0.10) / 10 (+0.64) |
| martyr | – | – | – | – | 43.3% of 180 | 50.0% of 20 | 5 (−0.08) / 39 (+0.55) | 0 / 6 (+0.93) |
| veteran | 62.7% / 58.4% (75) | – | – | – | 48.3% of 120 | – | 31 (−0.60) / 0 | – |
| executor | – | – | – | – | 47.1% of 17 | – | 201 (−0.08) / 0 | 139 (−0.08) / 0 |
| registrar | 40.0% / 33.3% (5) | 40.0% / 50.0% (5) | – | – | 0.0% of 5 | 0.0% of 1 | 189 (−0.08) / 0 | 57 (−0.08) / 0 |
| augur | 41.5% / 41.7% (41) | 0.0% / 50.0% (1) | 42.9% / 34.7% (21) | – | 44.4% of 36 | 13.6% of 22 | 11 (−0.44) / 4 (+0.42) | 11 (−0.17) / 5 (+0.40) |
| nightwatch | 55.3% / 34.8% (47) | 0.0% / 37.5% (1) | 40.0% / 25.0% (5) | – | 26.8% of 123 | 0.0% of 24 | 4 (−0.13) / 7 (+0.38) | 0 / 5 (+0.05) |
| warden | 38.9% / 32.9% (18) | – | – | – | 0.0% of 2 | – | 4 (−0.51) / 0 | – |
| sexton | – | – | – | – | – | – | 16 (−0.08) / 0 | 1 (−0.05) / 0 |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| core:chronicler+claim+clerk+confessorx2+dowserx2+executorx2+registrarx2+rumormonger+surveyor | 27 | 2.76 | 4.10 | +2.58 (2) | – | – | 100.0% | 100.0% | 4 |
| item:alibix5+lamplighterx2+sightingx17 | 16 | 1.92 | 3.01 | – | – | – | – | – | 4 |
| core:claimx2+gravedigger+surveyor | 12 | 1.90 | 4.28 | – | – | – | – | – | 4 |
| item:alibix3+nightwatchx5 | 17 | 1.66 | 4.33 | – | – | −1.71 (2) | – | – | 4 |
| core:alibi+augur+claim+dowser+locationx2+psychologist+sightingx4+surveyorx2 | 17 | 1.63 | 6.68 | – | – | – | – | – | 6 |
| item:alibix7+nightwatchx3+sightingx10 | 18 | 1.59 | 2.61 | – | – | – | – | – | 4 |
| item:alibix6+nightwatchx2+sightingx7 | 18 | 1.56 | 2.64 | +2.64 (1) | – | – | 100.0% | 100.0% | 2 |
| item:alibix3+lamplighter+nightwatchx4+sightingx5 | 18 | 1.55 | 4.12 | – | – | −1.85 (1) | – | – | 3 |
| item:alibix5+lamplighterx2+nightwatch+sightingx4 | 33 | 1.54 | 3.32 | – | – | −1.89 (2) | – | – | 7 |
| item:alibix4+lamplighterx3+nightwatchx3+sightingx10 | 17 | 1.52 | 4.08 | – | – | −0.68 (1) | – | – | 5 |
| item:alibix4+nightwatchx5+sightingx3 | 17 | 1.51 | 4.06 | – | – | −1.54 (1) | – | – | 5 |
| item:alibix3+nightwatchx4+sightingx4 | 18 | 1.50 | 4.30 | – | – | −0.86 (2) | – | – | 4 |
| item:alibix3+lamplighterx3+nightwatchx3+sightingx9 | 34 | 1.46 | 4.82 | +1.47 (1) | +0.37 (1) | −0.78 (5) | 50.0% | 41.7% | 2 |
| item:alibix4+lamplighterx3+nightwatchx3+sightingx5 | 18 | 1.44 | 4.13 | – | – | – | – | – | 6 |
| item:alibix3+nightwatch+sightingx8 | 36 | 1.43 | 4.75 | – | – | −1.43 (4) | – | – | 2 |
| item:alibix6+nightwatchx2+sightingx6 | 18 | 1.42 | 2.80 | – | – | −1.97 (2) | – | – | 0 |
| item:alibix5+nightwatchx3+sightingx5 | 27 | 1.42 | 3.40 | – | – | −1.51 (2) | – | – | 2 |
| item:alibix6+nightwatchx3+sightingx7 | 16 | 1.38 | 2.95 | – | – | −2.34 (1) | – | – | 2 |
| item:alibix6+nightwatch+sightingx9 | 18 | 1.38 | 3.70 | – | – | −1.05 (1) | – | – | 1 |
| item:alibix3+lamplighter+nightwatchx5+sightingx5 | 17 | 1.36 | 3.70 | – | – | – | – | – | 6 |
| item:alibix4+nightwatchx4+sightingx7 | 18 | 1.35 | 3.93 | – | +1.02 (1) | −0.46 (1) | 0.0% | 0.0% | 5 |
| item:alibix3+lamplighterx5+sightingx10 | 18 | 1.35 | 3.74 | – | +0.06 (1) | – | 0.0% | 0.0% | 4 |
| item:alibix3+lamplighter+nightwatchx3+sightingx5 | 18 | 1.34 | 4.13 | – | – | – | – | – | 3 |
| item:alibix5+nightwatchx2+sightingx10 | 26 | 1.33 | 2.89 | +2.72 (2) | – | −0.51 (1) | 100.0% | 50.0% | 3 |
| item:alibix5+nightwatchx3+sightingx8 | 18 | 1.30 | 2.73 | – | – | – | – | – | 4 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:archivist+dowserx3+monitorx3+seerx2 | 16 | 0.44 | 1.77 | +1.47 (2) | – | −0.13 (2) | 100.0% | 100.0% | 5 |
| npc:claim+dowser+registrar | 11 | 0.42 | 2.13 | +0.38 (1) | +0.06 (2) | −0.48 (1) | 33.3% | 40.0% | 0 |
| npc:magistrate+registrar+rumormonger | 27 | 0.37 | 1.58 | – | – | −0.18 (4) | – | – | 10 |
| npc:archivist+augur+dowser | 16 | 0.35 | 1.23 | – | +0.05 (1) | −0.10 (2) | 0.0% | 50.0% | 4 |
| npc:augurx2+claim+registrar | 19 | 0.35 | 1.89 | – | – | −0.18 (4) | – | – | 7 |
| npc:archivist+claim+clerk+registrar | 38 | 0.34 | 1.86 | +0.05 (1) | – | −0.05 (4) | 100.0% | 100.0% | 5 |
| npc:confessor+dowser+lamplighterx3+registrarx3+rumormonger | 20 | 0.33 | 1.91 | – | +1.05 (4) | – | 0.0% | 0.0% | 6 |
| npc:dowserx3+registrar | 16 | 0.32 | 1.62 | +0.16 (2) | +0.13 (1) | −0.23 (2) | 66.7% | 50.0% | 6 |
| npc:executor+surveyor | 10 | 0.32 | 1.53 | – | – | −0.51 (1) | – | – | 2 |
| npc:confessor+rumormonger | 15 | 0.32 | 1.58 | +1.11 (2) | – | −0.08 (1) | 100.0% | 100.0% | 8 |
| npc:chronicler+dowserx2+registrarx2 | 17 | 0.31 | 0.66 | +0.61 (1) | – | −0.11 (2) | 100.0% | 50.0% | 5 |
| npc:clerk+dowserx2+registrar+rumormonger+surveyor | 48 | 0.31 | 1.39 | +0.10 (3) | +0.09 (3) | – | 50.0% | 31.9% | 8 |
| npc:confessorx3+psychologistx3 | 13 | 0.30 | 0.95 | – | – | – | – | – | 8 |
| npc:archivist+registrarx2+rumormonger+surveyor | 42 | 0.30 | 1.90 | +0.07 (2) | +0.19 (4) | −0.14 (1) | 33.3% | 16.7% | 11 |
| npc:chronicler+magistrate | 12 | 0.30 | 0.86 | +0.47 (3) | – | – | 100.0% | 77.8% | 4 |
| npc:confessorx2+rumormonger | 13 | 0.29 | 1.58 | +0.13 (1) | +0.06 (1) | −0.61 (1) | 50.0% | 50.0% | 5 |
| npc:alibi+magistratex2+registrar+rumormonger+sighting+surveyor | 37 | 0.29 | 1.49 | – | – | −0.05 (1) | – | – | 12 |
| npc:registrar+seer | 28 | 0.28 | 0.83 | – | – | −0.43 (4) | – | – | 9 |
| npc:dowserx3+nightwatch+rumormonger+surveyor | 21 | 0.28 | 1.18 | – | +0.17 (1) | – | 0.0% | 0.0% | 0 |
| npc:archivist+clerk+confessorx3+dowserx2+magistratex3+psychologist | 15 | 0.26 | 0.85 | – | – | – | – | – | 4 |
| npc:archivist+clerk+confessor+surveyor | 56 | 0.26 | 1.51 | +0.25 (7) | +0.17 (7) | – | 50.0% | 32.7% | 12 |
| npc:confessor+dowser+rumormonger+seer+surveyor | 30 | 0.26 | 1.18 | – | – | – | – | – | 13 |
| npc:archivist+chronicler+clerk+rumormonger | 14 | 0.25 | 0.90 | +0.25 (2) | +0.07 (1) | −0.16 (2) | 66.7% | 55.6% | 3 |
| npc:archivist+dowser+magistrate+rumormonger | 40 | 0.25 | 1.31 | +0.12 (2) | – | – | 100.0% | 41.7% | 16 |
| npc:archivist+clerk+confessorx2+magistratex2+registrarx2+rumormonger | 58 | 0.25 | 0.92 | – | +0.44 (3) | – | 0.0% | 0.0% | 16 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, passive | 125.8 | 285.8 | 1114.9 |

Slowest seeds: 100043 (10 NPCs passive, 1115 s), 100215 (10 NPCs passive, 928 s), 100274 (10 NPCs passive, 908 s), 100253 (10 NPCs passive, 624 s), 100001 (10 NPCs passive, 602 s), 100019 (10 NPCs passive, 545 s), 100078 (10 NPCs passive, 492 s), 100251 (10 NPCs passive, 462 s), 100012 (10 NPCs passive, 457 s), 100040 (10 NPCs passive, 421 s), 100007 (10 NPCs passive, 413 s), 100061 (10 NPCs passive, 412 s), 100290 (10 NPCs passive, 404 s), 100260 (10 NPCs passive, 393 s), 100039 (10 NPCs passive, 382 s), 100277 (10 NPCs passive, 370 s), 100259 (10 NPCs passive, 367 s), 100052 (10 NPCs passive, 367 s), 100232 (10 NPCs passive, 335 s), 100162 (10 NPCs passive, 334 s)

