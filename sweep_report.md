# Balance sweep report

Records: 300 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `52503cfa7a`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, passive | 300 | 32.0% (27.0%–37.5%) | 5.01 | 1.29 | 1.25 | 2.85 | 1.3% | 0.17 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, passive | 11.48 | 9.4% | 36.2% | 5.33 | 21.1% | 21.5% | 18.4% |

### End reasons and solvability

**10 NPCs, passive** (n=300)

- No good soul remains.: 108 (36.0%)
- Only two townsfolk remain and the Demon still walks among them.: 96 (32.0%)
- The Demon's host was executed.: 96 (32.0%)
- Demon evidence on the board: 73.3% of games; good win rate 33.6% of 220
- Demon evidence reachable: 100.0% of games; good win rate 32.0% of 300
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, passive

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| martyr | 72 | 20.8% | 228 | 35.5% | -14.7 (-25.9 to -3.4) **\*** |
| dowser | 114 | 40.4% | 186 | 26.9% | +13.5 (+2.4 to +24.5) **\*** |
| nightwatch | 97 | 39.2% | 203 | 28.6% | +10.6 (-0.9 to +22.1) |
| lamplighter | 83 | 38.6% | 217 | 29.5% | +9.1 (-3.0 to +21.2) |
| veteran | 62 | 38.7% | 238 | 30.3% | +8.5 (-5.0 to +21.9) |
| registrar | 144 | 27.8% | 156 | 35.9% | -8.1 (-18.6 to +2.4) |
| seer | 66 | 27.3% | 234 | 33.3% | -6.1 (-18.4 to +6.3) |
| psychologist | 55 | 27.3% | 245 | 33.1% | -5.8 (-19.0 to +7.4) |
| clerk | 175 | 29.7% | 125 | 35.2% | -5.5 (-16.3 to +5.3) |
| magistrate | 64 | 28.1% | 236 | 33.1% | -4.9 (-17.5 to +7.6) |
| surveyor | 161 | 29.8% | 139 | 34.5% | -4.7 (-15.3 to +5.9) |
| augur | 71 | 35.2% | 229 | 31.0% | +4.2 (-8.4 to +16.8) |
| monitor | 66 | 28.8% | 234 | 32.9% | -4.1 (-16.6 to +8.4) |
| gravedigger | 101 | 34.7% | 199 | 30.7% | +4.0 (-7.3 to +15.3) |
| archivist | 155 | 33.5% | 145 | 30.3% | +3.2 (-7.3 to +13.8) |
| medium | 90 | 30.0% | 210 | 32.9% | -2.9 (-14.3 to +8.5) |
| chronicler | 57 | 29.8% | 243 | 32.5% | -2.7 (-15.9 to +10.6) |
| rumormonger | 183 | 32.8% | 117 | 30.8% | +2.0 (-8.8 to +12.8) |
| executor | 54 | 33.3% | 246 | 31.7% | +1.6 (-12.2 to +15.5) |
| confessor | 86 | 31.4% | 214 | 32.2% | -0.8 (-12.5 to +10.8) |
| warden | 76 | 31.6% | 224 | 32.1% | -0.6 (-12.7 to +11.5) |
| sexton | 68 | 32.4% | 232 | 31.9% | +0.5 (-12.2 to +13.1) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| poisoner | 152 | 27.0% | 148 | 37.2% | -10.2 (-20.7 to +0.3) |
| scion | 137 | 35.8% | 163 | 28.8% | +6.9 (-3.7 to +17.6) |
| revenant | 158 | 32.9% | 142 | 31.0% | +1.9 (-8.6 to +12.5) |
| changeling | 153 | 32.7% | 147 | 31.3% | +1.4 (-9.2 to +11.9) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| marked | 76 | 26.3% | 224 | 33.9% | -7.6 (-19.3 to +4.1) |
| ill_omened | 77 | 36.4% | 223 | 30.5% | +5.9 (-6.5 to +18.2) |
| unrequited | 70 | 34.3% | 230 | 31.3% | +3.0 (-9.7 to +15.6) |
| delusional | 77 | 31.2% | 223 | 32.3% | -1.1 (-13.1 to +10.9) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 4 night-walkers | 101 | 36.6% | 199 | 29.6% | +7.0 (-4.4 to +18.3) |
| 3 night-walkers | 146 | 28.8% | 154 | 35.1% | -6.3 (-16.8 to +4.2) |
| 5 night-walkers | 53 | 32.1% | 247 | 32.0% | +0.1 (-13.8 to +13.9) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 183 | 4.0 | 8.2% | 30.1% | 98.9% |
| clerk | 175 | 3.9 | 11.4% | 22.9% | 96.6% |
| surveyor | 161 | 4.0 | 8.1% | 26.7% | 98.8% |
| archivist | 155 | 3.8 | 16.8% | 25.2% | 95.5% |
| registrar | 144 | 2.8 | 38.9% | 11.1% | 92.4% |
| dowser | 114 | 2.1 | 57.9% | 10.5% | 92.1% |
| gravedigger | 101 | 2.4 | 40.6% | 14.9% | 92.1% |
| nightwatch | 97 | 2.0 | 69.1% | 2.1% | 84.5% |
| medium | 90 | 2.9 | 24.4% | 20.0% | 88.9% |
| confessor | 86 | 2.7 | 39.5% | 15.1% | 93.0% |
| lamplighter | 83 | 2.6 | 32.5% | 8.4% | 89.2% |
| warden | 76 | 2.8 | 35.5% | 13.2% | 85.5% |
| martyr | 72 | 3.8 | 8.3% | 20.8% | 93.1% |
| augur | 71 | 2.6 | 38.0% | 7.0% | 84.5% |
| sexton | 68 | 3.2 | 23.5% | 25.0% | 88.2% |
| monitor | 66 | 3.7 | 15.2% | 12.1% | 92.4% |
| seer | 66 | 2.6 | 40.9% | 6.1% | 93.9% |
| magistrate | 64 | 2.7 | 37.5% | 14.1% | 82.8% |
| veteran | 62 | 4.5 | 6.5% | 22.6% | 98.4% |
| chronicler | 57 | 3.3 | 12.3% | 22.8% | 84.2% |
| psychologist | 55 | 3.0 | 29.1% | 16.4% | 83.6% |
| executor | 54 | 3.3 | 22.2% | 7.4% | 96.3% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 74 | 44 | 0.0% | 37.8% |
| surveyor | 61 | 9 | 9.8% | 49.2% |
| archivist | 61 | 13 | 1.6% | 34.4% |
| gravedigger | 61 | 14 | 1.6% | 39.3% |
| dowser | 54 | 19 | 3.7% | 46.3% |
| lamplighter | 49 | 34 | 0.0% | 44.9% |
| clerk | 47 | 11 | 2.1% | 38.3% |
| rumormonger | 47 | 9 | 4.3% | 42.6% |
| nightwatch | 46 | 24 | 2.2% | 34.8% |
| registrar | 44 | 12 | 0.0% | 52.3% |
| medium | 43 | 25 | 0.0% | 39.5% |
| executor | 43 | 9 | 0.0% | 44.2% |
| magistrate | 37 | 8 | 0.0% | 18.9% |
| seer | 37 | 11 | 2.7% | 45.9% |
| psychologist | 35 | 6 | 0.0% | 34.3% |
| augur | 35 | 5 | 0.0% | 48.6% |
| chronicler | 34 | 11 | 0.0% | 50.0% |
| warden | 33 | 30 | 0.0% | 36.4% |
| monitor | 26 | 5 | 0.0% | 69.2% |
| martyr | 12 | 0 | 0.0% | 25.0% |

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
| No kill night survived since the claim | 16 | 6.2% | – |
| One kill night survived | 130 | 37.7% | 36% |
| Two or more | 66 | 47.0% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 495 | 300 | 60.6% | 65% |
| Mid claim (worth 3) | 782 | 336 | 43.0% | 41% |
| Low claim (worth 2) | 311 | 101 | 32.5% | – |
| Claim worth nothing now (spent, Martyr, ...) | 2254 | 352 | 15.6% | – |
| The Warden | 90 | 44 | 48.9% | 22% |
| Never claimed | 1884 | 145 | 7.7% | 8% |

- Strong good claimants hanged: 36 of 389 (9.3%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 1.29 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 130, Minion 222, both 0, neither 35 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.56 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.56 a game.
- Vouches caught (someone saw the subject out): 2, in 2 catches; lies about another rebutted at the meeting: 45.
- Readings about others doubted: 0.62 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 21.00 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.11 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 136 of 210 (64.8%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, passive (n=300 games, 12425 good votes)

- Yes: 4771 (38.4%). Close: 1643 (13.2%). Pivotal: 2069 (16.7%); close and pivotal: 276 (2.2%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 4668 | 1085 |
| town_pressure | 916 | 216 |
| shared_execution_priority | 865 | 148 |
| player_votes_no | 591 | 89 |
| prefers_block | 328 | 87 |
| revenant_curse | 279 | 5 |
| self_nomination | 252 | 7 |
| trusts_nominee | 64 | 14 |
| ill_omened_cost | 58 | 10 |
| gravedigger_wants_hanging | 43 | 4 |
| resentment | 18 | 4 |
| distrusts_nominator | 1 | 1 |

## Marked watch

- Games with Marked dealt: 76; with an evil Marked claim: 22.
- (a) The real holder was never hanged: 16 of 22 games with an evil Marked claim; 61 of 76 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 1 | -0.174 | 0 | 1 | 1 |
| Minion | 4 | -0.024 | 1 | 3 | 4 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (300 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 6226 | 0.43 | 4.33 | +0.49 (928) | +0.32 (1150) | −0.33 (893) | 44.7% | 36.2% | 910 |
| veteran | 835 | 0.29 | 1.26 | +0.44 (105) | +0.47 (71) | −0.18 (103) | 59.7% | 43.3% | 275 |
| gravedigger | 4108 | 0.29 | 3.93 | +0.17 (320) | +0.14 (481) | −0.21 (357) | 40.0% | 39.1% | 1844 |
| archivist | 29698 | 0.28 | 4.71 | +0.64 (1494) | +0.55 (2667) | −0.18 (6514) | 35.9% | 37.8% | 7291 |
| chronicler | 4683 | 0.27 | 4.34 | +0.26 (498) | +0.28 (471) | −0.20 (486) | 51.4% | 46.9% | 2017 |
| martyr | 1817 | 0.25 | 2.52 | – | – | −0.16 (359) | – | – | 710 |
| rumormonger | 32093 | 0.25 | 5.51 | +0.14 (7086) | +0.13 (9555) | −0.37 (1523) | 42.6% | 39.7% | 7344 |
| monitor | 2140 | 0.24 | 4.32 | +0.19 (260) | +0.16 (411) | −0.16 (289) | 38.7% | 36.7% | 423 |
| warden | 12 | 0.24 | 1.09 | +0.07 (3) | +0.07 (4) | – | 42.9% | 37.5% | 1 |
| surveyor | 25200 | 0.23 | 4.90 | +0.25 (3752) | +0.20 (4691) | −0.18 (3189) | 44.4% | 39.1% | 5846 |
| magistrate | 2767 | 0.21 | 3.18 | +0.29 (267) | +0.16 (365) | −0.19 (365) | 42.2% | 39.6% | 944 |
| confessor | 6392 | 0.20 | 2.38 | +0.15 (1060) | +0.14 (2049) | −0.36 (496) | 34.1% | 33.7% | 1296 |
| augur | 574 | 0.20 | 2.27 | +0.16 (61) | +0.23 (74) | −0.14 (45) | 45.2% | 40.2% | 247 |
| secret_claim | 10402 | 0.20 | 5.73 | – | – | −0.11 (2188) | – | – | 3200 |
| sighting | 973 | 0.17 | 2.39 | +0.22 (65) | +0.19 (72) | −0.12 (176) | 47.4% | 33.9% | 92 |
| claim | 4374 | 0.15 | 5.20 | +0.07 (1) | – | −0.14 (181) | 100.0% | 100.0% | 307 |
| nightwatch | 201 | 0.15 | 0.83 | +0.25 (29) | +0.20 (14) | −0.12 (37) | 67.4% | 36.1% | 0 |
| psychologist | 696 | 0.12 | 1.43 | +0.41 (16) | +0.32 (34) | −0.10 (35) | 32.0% | 27.8% | 154 |
| clerk | 16106 | 0.11 | 4.95 | +0.07 (2707) | +0.07 (4247) | −0.20 (992) | 38.9% | 35.8% | 2757 |
| seer | 1346 | 0.10 | 0.43 | +0.09 (114) | +0.10 (388) | −0.08 (223) | 22.7% | 34.2% | 107 |
| executor | 587 | 0.07 | 1.03 | – | – | – | – | – | 7 |
| registrar | 457 | 0.07 | 1.49 | +0.13 (4) | +0.13 (7) | −0.93 (1) | 36.4% | 38.5% | 3 |
| sexton | 13 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 3455 | 0.44 | 4.27 | +0.49 (494) | +0.34 (684) | −0.33 (477) | 41.9% | 34.6% | 527 |
| gravedigger | 2415 | 0.30 | 3.93 | +0.17 (189) | +0.15 (269) | −0.23 (185) | 41.3% | 41.0% | 1172 |
| veteran | 456 | 0.28 | 1.26 | +0.43 (47) | +0.43 (31) | −0.17 (52) | 60.3% | 46.5% | 204 |
| chronicler | 2496 | 0.28 | 4.34 | +0.27 (261) | +0.28 (224) | −0.21 (260) | 53.8% | 49.9% | 1169 |
| archivist | 10938 | 0.27 | 4.67 | +0.64 (480) | +0.53 (781) | −0.17 (2177) | 38.1% | 39.8% | 3750 |
| rumormonger | 11625 | 0.25 | 5.51 | +0.15 (2302) | +0.13 (2782) | −0.34 (521) | 45.3% | 42.5% | 3743 |
| monitor | 1661 | 0.25 | 4.32 | +0.21 (206) | +0.16 (313) | −0.16 (227) | 39.7% | 38.2% | 334 |
| surveyor | 8937 | 0.24 | 4.69 | +0.26 (1228) | +0.20 (1355) | −0.19 (1033) | 47.5% | 42.3% | 2938 |
| martyr | 747 | 0.23 | 2.52 | – | – | −0.15 (144) | – | – | 331 |
| warden | 11 | 0.22 | 1.09 | +0.07 (3) | +0.07 (4) | – | 42.9% | 37.5% | 1 |
| confessor | 4583 | 0.21 | 2.38 | +0.15 (752) | +0.14 (1546) | −0.39 (342) | 32.7% | 33.0% | 923 |
| magistrate | 2022 | 0.20 | 3.18 | +0.29 (199) | +0.17 (287) | −0.20 (260) | 40.9% | 39.2% | 674 |
| augur | 302 | 0.20 | 1.97 | +0.18 (31) | +0.20 (28) | −0.13 (23) | 52.5% | 45.8% | 149 |
| secret_claim | 4352 | 0.19 | 5.64 | – | – | −0.11 (783) | – | – | 1762 |
| sighting | 890 | 0.17 | 2.39 | +0.21 (56) | +0.21 (62) | −0.13 (163) | 47.5% | 35.4% | 88 |
| claim | 1906 | 0.16 | 5.20 | +0.07 (1) | – | −0.13 (122) | 100.0% | 100.0% | 229 |
| nightwatch | 186 | 0.15 | 0.83 | +0.25 (24) | +0.20 (14) | −0.12 (32) | 63.2% | 35.9% | 0 |
| psychologist | 474 | 0.12 | 1.43 | +0.41 (16) | +0.30 (23) | −0.10 (26) | 41.0% | 27.7% | 126 |
| clerk | 5392 | 0.12 | 4.95 | +0.08 (841) | +0.07 (1272) | −0.21 (288) | 39.8% | 36.6% | 1274 |
| seer | 1008 | 0.10 | 0.43 | +0.09 (88) | +0.11 (296) | −0.08 (166) | 22.9% | 33.1% | 73 |
| executor | 255 | 0.09 | 1.03 | – | – | – | – | – | 7 |
| registrar | 197 | 0.08 | 1.49 | +0.13 (4) | +0.13 (7) | −0.93 (1) | 36.4% | 38.5% | 3 |
| sexton | 8 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 48.7% / 45.1% (4213) | – | 28.7% / 30.3% (871) | – | 28.8% of 1186 | 32.4% of 553 | 666 (−0.67) / 136 (+0.29) | 150 (−0.34) / 107 (+1.25) |
| archivist | 52.4% / 43.6% (890) | 0.0% / 43.8% (34) | 4.2% / 29.2% (337) | – | 39.5% of 3690 | 38.8% of 1493 | 304 (−0.19) / 49 (+0.38) | 77 (−0.11) / 62 (+0.38) |
| surveyor | 56.2% / 46.4% (1888) | 33.3% / 36.8% (42) | 23.4% / 30.7% (653) | – | 35.8% of 2054 | 36.8% of 766 | 366 (−0.06) / 5 (+0.25) | 160 (−0.06) / 20 (+1.19) |
| clerk | 48.0% / 39.6% (1441) | 30.4% / 40.6% (148) | 20.0% / 27.3% (524) | – | 12.7% of 725 | 48.5% of 305 | 546 (−0.06) / 87 (+0.20) | 184 (−0.06) / 48 (+0.39) |
| confessor | 46.8% / 39.4% (841) | 25.0% / 43.0% (28) | 24.6% / 29.1% (1429) | – | 28.4% of 532 | 50.0% of 340 | 110 (−0.14) / 57 (+0.30) | 225 (−0.11) / 29 (+0.39) |
| secret_claim | – | – | – | – | 45.0% of 676 | 34.2% of 1402 | 0 / 171 (+0.54) | 0 / 341 (+0.92) |
| dowser | 48.8% / 37.5% (789) | 34.4% / 39.9% (61) | 26.8% / 26.7% (328) | – | 28.8% of 1194 | 26.9% of 316 | 68 (−0.20) / 7 (+0.23) | 40 (−0.06) / 3 (+0.79) |
| chronicler | 60.9% / 53.5% (340) | – | 37.2% / 41.5% (145) | – | 43.3% of 319 | 45.2% of 270 | 108 (−0.44) / 20 (+0.27) | 71 (−0.43) / 54 (+0.96) |
| gravedigger | 49.8% / 48.8% (243) | – | 31.6% / 32.2% (215) | – | 36.4% of 360 | 24.7% of 174 | 93 (−0.15) / 15 (+1.68) | 82 (−0.10) / 23 (+0.59) |
| magistrate | 58.0% / 45.5% (207) | 66.7% / 45.4% (12) | 26.6% / 34.0% (267) | – | 35.4% of 452 | 38.5% of 221 | 75 (−0.10) / 3 (+0.25) | 62 (−0.08) / 7 (+0.42) |
| claim | – | – | 100.0% / 100.0% (1) | – | 73.9% of 115 | 31.1% of 119 | 8 (−0.06) / 998 (+0.14) | 16 (−0.07) / 420 (+0.24) |
| monitor | 41.1% / 39.2% (404) | 38.5% / 43.8% (13) | 34.3% / 33.2% (102) | – | 41.2% of 452 | 34.8% of 92 | 88 (−0.80) / 78 (+0.24) | 39 (−0.64) / 30 (+0.92) |
| seer | 32.2% / 36.4% (255) | 33.3% / 33.3% (9) | 2.5% / 26.1% (120) | – | 38.4% of 383 | 37.2% of 43 | 75 (−0.15) / 12 (+0.10) | 5 (−0.14) / 20 (+0.11) |
| sighting | 52.0% / 36.9% (98) | 100.0% / 33.3% (1) | 21.1% / 27.6% (19) | – | 32.6% of 420 | 23.6% of 106 | 3 (−0.66) / 101 (+0.32) | 3 (−0.91) / 49 (+0.28) |
| martyr | – | – | – | – | 42.2% of 282 | – | 8 (−0.06) / 56 (+0.68) | – |
| psychologist | 100.0% / 50.8% (11) | – | 17.9% / 18.7% (28) | – | 27.8% of 36 | 23.5% of 68 | 88 (−0.08) / 0 | 113 (−0.09) / 4 (+0.13) |
| veteran | 60.3% / 46.5% (78) | – | – | – | 38.0% of 137 | – | 37 (−0.49) / 0 | – |
| augur | 48.6% / 50.2% (35) | – | 58.3% / 39.4% (24) | – | 47.1% of 34 | 26.9% of 26 | 12 (−0.44) / 5 (+0.27) | 10 (−0.35) / 7 (+0.24) |
| executor | – | – | – | – | – | – | 158 (−0.06) / 0 | 81 (−0.06) / 0 |
| registrar | 40.0% / 33.3% (5) | 33.3% / 42.9% (6) | – | – | 0.0% of 1 | – | 130 (−0.06) / 0 | 42 (−0.07) / 0 |
| nightwatch | 66.7% / 35.8% (36) | 0.0% / 37.5% (2) | – | – | 23.9% of 109 | 0.0% of 15 | 3 (−0.07) / 5 (+0.46) | 0 / 0 |
| warden | 42.9% / 37.5% (7) | – | – | – | 0.0% of 1 | – | 2 (−0.39) / 0 | – |
| sexton | – | – | – | – | – | – | 6 (−0.06) / 0 | 2 (−0.06) / 0 |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibix3+nightwatchx4+sightingx11 | 18 | 2.67 | 5.21 | – | – | −4.13 (2) | – | – | 4 |
| core:archivist+clerk+dowserx3+gravedigger+magistrate+psychologistx2+rumormonger+secret_claim | 27 | 2.34 | 5.71 | – | – | – | – | – | 3 |
| item:alibix5+lamplighterx4+nightwatchx3+sightingx6 | 18 | 1.98 | 5.17 | – | – | −2.32 (2) | – | – | 2 |
| core:chronicler+dowserx2+rumormonger+secret_claim | 16 | 1.93 | 4.26 | +1.38 (1) | – | – | 100.0% | 50.0% | 9 |
| core:confessorx2+dowserx2+registrarx3+rumormonger+sightingx4 | 18 | 1.89 | 4.08 | – | +1.71 (2) | −2.20 (4) | 0.0% | 66.7% | 4 |
| item:alibix5+lamplighterx2+nightwatchx3+sightingx7 | 18 | 1.88 | 4.02 | – | – | – | – | – | 3 |
| item:alibix4+lamplighterx3+nightwatchx3+sightingx13 | 18 | 1.82 | 5.42 | – | – | −2.14 (2) | – | – | 3 |
| item:alibix5+lamplighterx4+nightwatchx4+sightingx7 | 36 | 1.80 | 5.41 | – | – | −3.33 (1) | – | – | 9 |
| core:alibix5+archivist+chronicler+confessorx3+dowserx3+psychologist+registrarx3+seer+sightingx8+warden | 17 | 1.77 | 4.52 | – | +1.60 (2) | – | 0.0% | 0.0% | 0 |
| core:alibix5+archivist+confessorx3+lamplighterx2+monitor+nightwatchx3+registrarx4+seerx3+sightingx7+surveyor+veteran | 16 | 1.63 | 5.25 | – | – | – | – | – | 0 |
| core:archivist+clerk+psychologist+registrarx4+surveyor | 14 | 1.56 | 2.49 | – | – | −1.53 (4) | – | – | 4 |
| item:alibix5+lamplighterx3+nightwatchx3+sightingx4 | 18 | 1.50 | 5.11 | – | – | −1.26 (2) | – | – | 2 |
| core:archivist+confessorx2+magistratex3+monitorx3+rumormonger+surveyor | 17 | 1.49 | 2.65 | – | +1.14 (2) | – | 0.0% | 0.0% | 6 |
| item:alibix4+lamplighterx4+nightwatchx2+sightingx4 | 17 | 1.47 | 4.00 | – | – | – | – | – | 4 |
| core:alibix4+chronicler+clerk+dowserx2+nightwatchx4+sightingx4+surveyor | 18 | 1.46 | 3.18 | – | – | – | – | – | 2 |
| core:alibix5+archivist+chronicler+claimx2+clerk+dowserx2+monitorx3+nightwatchx4+registrarx4+sightingx2+surveyor | 16 | 1.45 | 3.12 | – | – | – | – | – | 2 |
| item:alibix3+lamplighterx3+nightwatchx2+sightingx3 | 18 | 1.45 | 5.12 | – | +0.83 (1) | – | 0.0% | 0.0% | 4 |
| item:alibix2+nightwatchx4+sightingx8 | 26 | 1.41 | 3.81 | +0.16 (1) | – | −1.96 (2) | 100.0% | 33.3% | 4 |
| item:alibix7+nightwatchx3+sightingx6 | 18 | 1.38 | 3.45 | – | – | – | – | – | 2 |
| core:alibix5+archivist+augur+locationx2+magistrate+nightwatchx4+rumormonger+sightingx8+surveyor | 18 | 1.36 | 2.78 | – | +2.11 (2) | – | 0.0% | 0.0% | 2 |
| item:claimx2+dowserx3 | 105 | 1.35 | 4.03 | +1.02 (3) | +0.62 (12) | −1.65 (17) | 20.0% | 35.1% | 24 |
| item:alibix3+lamplighterx4+nightwatchx3+sightingx5 | 18 | 1.34 | 4.56 | – | +0.12 (2) | −1.22 (1) | 0.0% | 25.0% | 5 |
| core:alibi+archivist+magistratex3+monitorx3+nightwatch+rumormonger+sightingx3 | 13 | 1.34 | 4.01 | – | – | – | – | – | 2 |
| item:alibi+lamplighterx3+nightwatchx3+sightingx9 | 17 | 1.31 | 4.19 | +0.72 (1) | +0.68 (1) | −0.47 (1) | 50.0% | 33.3% | 2 |
| item:alibix3+lamplighterx3+nightwatchx2+sightingx6 | 26 | 1.30 | 2.88 | – | – | – | – | – | 3 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:augur+dowserx2 | 12 | 0.60 | 2.10 | – | +0.07 (1) | −0.83 (2) | 0.0% | 33.3% | 5 |
| npc:chronicler+rumormonger+surveyor | 11 | 0.57 | 2.95 | +0.39 (1) | – | −0.21 (1) | 100.0% | 75.0% | 3 |
| npc:confessor+dowser+registrar | 62 | 0.45 | 4.11 | +0.08 (1) | – | −0.29 (6) | 100.0% | 25.0% | 15 |
| npc:chronicler+registrar+rumormonger | 20 | 0.44 | 1.72 | +0.26 (1) | – | −0.31 (1) | 100.0% | 100.0% | 10 |
| npc:archivist+claim+clerk+registrar | 41 | 0.39 | 2.03 | – | – | −0.05 (3) | – | – | 5 |
| npc:augurx2+dowser+nightwatch+rumormonger | 27 | 0.38 | 1.52 | +0.37 (3) | +0.23 (2) | – | 60.0% | 25.0% | 3 |
| npc:archivist+claim+registrar+surveyor | 17 | 0.34 | 1.32 | – | – | – | – | – | 0 |
| npc:archivist+gravedigger+rumormonger+seerx2 | 10 | 0.32 | 0.62 | +0.25 (1) | – | – | 100.0% | 100.0% | 5 |
| npc:archivist+nightwatch+sighting | 34 | 0.32 | 2.36 | +0.10 (3) | +0.10 (4) | −0.07 (2) | 42.9% | 48.6% | 15 |
| npc:archivist+confessorx2+magistrate+monitor | 26 | 0.31 | 1.80 | +0.19 (3) | +0.13 (2) | – | 60.0% | 33.3% | 4 |
| npc:claim+registrar+surveyor | 31 | 0.30 | 1.18 | +0.09 (1) | – | −0.17 (11) | 100.0% | 100.0% | 0 |
| npc:nightwatchx3+veteran | 13 | 0.29 | 1.48 | +0.22 (2) | +0.79 (2) | −0.33 (1) | 50.0% | 36.7% | 2 |
| npc:chronicler+confessorx2 | 25 | 0.29 | 1.07 | – | +0.17 (3) | −0.53 (3) | 0.0% | 38.9% | 12 |
| npc:archivist+dowserx2+registrar | 47 | 0.29 | 1.70 | +0.18 (7) | – | – | 100.0% | 28.6% | 9 |
| npc:confessorx2+dowser+nightwatchx2+rumormonger | 41 | 0.29 | 1.62 | +0.08 (1) | +0.07 (1) | – | 50.0% | 50.0% | 18 |
| npc:archivist+claim+confessor+registrar | 60 | 0.28 | 1.91 | – | +0.08 (2) | −0.07 (16) | 0.0% | 50.0% | 6 |
| npc:archivist+claim+dowser | 16 | 0.28 | 2.51 | +0.07 (3) | +0.09 (6) | – | 33.3% | 23.1% | 1 |
| npc:chronicler+dowserx3+rumormonger | 35 | 0.27 | 2.38 | +0.22 (5) | +0.42 (2) | −0.07 (1) | 71.4% | 38.1% | 7 |
| npc:dowser+psychologist | 13 | 0.27 | 0.60 | – | +0.18 (1) | – | 0.0% | 0.0% | 6 |
| npc:clerk+dowserx2+rumormonger | 31 | 0.27 | 1.59 | +0.52 (11) | – | −0.06 (2) | 100.0% | 52.7% | 3 |
| npc:rumormonger+surveyor | 18 | 0.27 | 1.77 | – | +0.13 (8) | −0.12 (1) | 0.0% | 30.4% | 4 |
| npc:archivist+confessor+dowserx2 | 89 | 0.27 | 1.51 | – | +0.20 (19) | −0.18 (11) | 0.0% | 22.1% | 16 |
| npc:archivist+confessor+dowserx3 | 16 | 0.26 | 0.55 | – | – | −0.20 (2) | – | – | 8 |
| npc:dowserx2+gravedigger+nightwatchx2 | 17 | 0.26 | 1.18 | – | +0.07 (1) | – | 0.0% | 0.0% | 12 |
| npc:dowserx2+registrar+surveyor | 55 | 0.25 | 1.17 | – | +0.14 (3) | −0.12 (20) | 0.0% | 56.7% | 8 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, passive | 102.6 | 237.0 | 1025.0 |

Slowest seeds: 100169 (10 NPCs passive, 1025 s), 100043 (10 NPCs passive, 890 s), 100079 (10 NPCs passive, 687 s), 100061 (10 NPCs passive, 464 s), 100157 (10 NPCs passive, 428 s), 100001 (10 NPCs passive, 413 s), 100072 (10 NPCs passive, 410 s), 100162 (10 NPCs passive, 409 s), 100068 (10 NPCs passive, 405 s), 100210 (10 NPCs passive, 385 s), 100000 (10 NPCs passive, 377 s), 100121 (10 NPCs passive, 347 s), 100217 (10 NPCs passive, 336 s), 100268 (10 NPCs passive, 335 s), 100112 (10 NPCs passive, 313 s), 100225 (10 NPCs passive, 312 s), 100114 (10 NPCs passive, 305 s), 100032 (10 NPCs passive, 303 s), 100093 (10 NPCs passive, 300 s), 100065 (10 NPCs passive, 295 s)

