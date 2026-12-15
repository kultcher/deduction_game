# Balance sweep report

Records: 299 games, 1 failed, 0 stuck (left out of the rates). Commit(s): `139547b86a`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, passive | 299 | 32.4% (27.4%–37.9%) | 4.95 | 1.28 | 1.23 | 2.83 | 1.0% | 0.17 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, passive | 11.28 | 9.6% | 35.3% | 5.26 | 21.9% | 22.1% | 18.8% |

### End reasons and solvability

**10 NPCs, passive** (n=299)

- No good soul remains.: 102 (34.1%)
- Only two townsfolk remain and the Demon still walks among them.: 99 (33.1%)
- The Demon's host was executed.: 97 (32.4%)
- Time ran out: the Demon survived 8 days.: 1 (0.3%)
- Demon evidence on the board: 74.9% of games; good win rate 34.4% of 224
- Demon evidence reachable: 100.0% of games; good win rate 32.4% of 299
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, passive

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 97 | 41.2% | 202 | 28.2% | +13.0 (+1.4 to +24.6) **\*** |
| dowser | 113 | 38.9% | 186 | 28.5% | +10.4 (-0.6 to +21.5) |
| martyr | 72 | 25.0% | 227 | 34.8% | -9.8 (-21.6 to +2.0) |
| clerk | 174 | 29.9% | 125 | 36.0% | -6.1 (-16.9 to +4.7) |
| lamplighter | 83 | 36.1% | 216 | 31.0% | +5.1 (-6.9 to +17.2) |
| seer | 66 | 28.8% | 233 | 33.5% | -4.7 (-17.2 to +7.8) |
| surveyor | 161 | 30.4% | 138 | 34.8% | -4.3 (-15.0 to +6.3) |
| warden | 75 | 29.3% | 224 | 33.5% | -4.1 (-16.2 to +7.9) |
| gravedigger | 100 | 35.0% | 199 | 31.2% | +3.8 (-7.5 to +15.2) |
| magistrate | 64 | 29.7% | 235 | 33.2% | -3.5 (-16.2 to +9.2) |
| executor | 54 | 35.2% | 245 | 31.8% | +3.3 (-10.7 to +17.4) |
| medium | 89 | 30.3% | 210 | 33.3% | -3.0 (-14.5 to +8.5) |
| registrar | 144 | 31.2% | 155 | 33.5% | -2.3 (-12.9 to +8.3) |
| veteran | 62 | 30.6% | 237 | 32.9% | -2.3 (-15.2 to +10.7) |
| augur | 71 | 33.8% | 228 | 32.0% | +1.8 (-10.8 to +14.3) |
| rumormonger | 182 | 33.0% | 117 | 31.6% | +1.3 (-9.5 to +12.2) |
| chronicler | 57 | 31.6% | 242 | 32.6% | -1.1 (-14.5 to +12.4) |
| archivist | 155 | 32.3% | 144 | 32.6% | -0.4 (-11.0 to +10.2) |
| psychologist | 55 | 32.7% | 244 | 32.4% | +0.4 (-13.4 to +14.1) |
| monitor | 65 | 32.3% | 234 | 32.5% | -0.2 (-13.0 to +12.7) |
| confessor | 86 | 32.6% | 213 | 32.4% | +0.2 (-11.6 to +11.9) |
| sexton | 68 | 32.4% | 231 | 32.5% | -0.1 (-12.8 to +12.5) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| poisoner | 152 | 27.0% | 147 | 38.1% | -11.1 (-21.7 to -0.6) **\*** |
| changeling | 153 | 35.3% | 146 | 29.5% | +5.8 (-4.7 to +16.4) |
| revenant | 157 | 33.8% | 142 | 31.0% | +2.8 (-7.8 to +13.4) |
| scion | 136 | 33.8% | 163 | 31.3% | +2.5 (-8.1 to +13.2) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| unrequited | 70 | 38.6% | 229 | 30.6% | +8.0 (-4.9 to +20.9) |
| delusional | 77 | 29.9% | 222 | 33.3% | -3.5 (-15.4 to +8.5) |
| marked | 76 | 30.3% | 223 | 33.2% | -2.9 (-15.0 to +9.1) |
| ill_omened | 76 | 31.6% | 223 | 32.7% | -1.2 (-13.3 to +11.0) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 3 night-walkers | 145 | 28.3% | 154 | 36.4% | -8.1 (-18.6 to +2.5) |
| 4 night-walkers | 101 | 36.6% | 198 | 30.3% | +6.3 (-5.0 to +17.7) |
| 5 night-walkers | 53 | 35.8% | 246 | 31.7% | +4.1 (-10.0 to +18.3) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 182 | 4.1 | 8.8% | 25.3% | 98.9% |
| clerk | 174 | 3.9 | 11.5% | 24.7% | 96.6% |
| surveyor | 161 | 4.0 | 7.5% | 27.3% | 98.1% |
| archivist | 155 | 3.8 | 16.1% | 27.7% | 94.8% |
| registrar | 144 | 2.8 | 36.8% | 11.8% | 93.1% |
| dowser | 113 | 2.1 | 58.4% | 8.8% | 91.2% |
| gravedigger | 100 | 2.4 | 40.0% | 17.0% | 92.0% |
| nightwatch | 97 | 2.0 | 69.1% | 1.0% | 86.6% |
| medium | 89 | 2.9 | 24.7% | 22.5% | 89.9% |
| confessor | 86 | 2.6 | 39.5% | 12.8% | 93.0% |
| lamplighter | 83 | 2.7 | 31.3% | 8.4% | 89.2% |
| warden | 75 | 2.9 | 34.7% | 16.0% | 85.3% |
| martyr | 72 | 3.7 | 8.3% | 18.1% | 91.7% |
| augur | 71 | 2.6 | 40.8% | 5.6% | 84.5% |
| sexton | 68 | 3.2 | 25.0% | 26.5% | 85.3% |
| seer | 66 | 2.5 | 45.5% | 6.1% | 92.4% |
| monitor | 65 | 3.6 | 15.4% | 10.8% | 92.3% |
| magistrate | 64 | 2.6 | 35.9% | 12.5% | 82.8% |
| veteran | 62 | 4.9 | 6.5% | 24.2% | 96.8% |
| chronicler | 57 | 3.3 | 12.3% | 22.8% | 84.2% |
| psychologist | 55 | 3.1 | 25.5% | 18.2% | 83.6% |
| executor | 54 | 3.2 | 22.2% | 5.6% | 92.6% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 72 | 43 | 0.0% | 37.5% |
| surveyor | 61 | 9 | 9.8% | 49.2% |
| archivist | 61 | 13 | 1.6% | 39.3% |
| gravedigger | 61 | 14 | 1.6% | 42.6% |
| dowser | 53 | 19 | 3.8% | 47.2% |
| lamplighter | 48 | 34 | 0.0% | 43.8% |
| clerk | 47 | 11 | 2.1% | 40.4% |
| rumormonger | 47 | 9 | 4.3% | 44.7% |
| nightwatch | 46 | 24 | 2.2% | 37.0% |
| medium | 43 | 25 | 0.0% | 41.9% |
| executor | 43 | 9 | 0.0% | 39.5% |
| registrar | 43 | 12 | 0.0% | 46.5% |
| seer | 37 | 11 | 2.7% | 45.9% |
| magistrate | 36 | 8 | 0.0% | 19.4% |
| psychologist | 35 | 6 | 0.0% | 34.3% |
| augur | 35 | 5 | 0.0% | 42.9% |
| chronicler | 34 | 11 | 0.0% | 44.1% |
| warden | 33 | 30 | 0.0% | 33.3% |
| monitor | 26 | 5 | 0.0% | 61.5% |
| martyr | 12 | 0 | 0.0% | 25.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|

## Watch list (Michael, Dec 13)

The items under "Watch in the next sweeps" in docs/balance_sweep.md, with the reference figure where there is one. Claim worth is the public record's (Evil.public_claim_value), the Warden kept apart. Records from before the watch are skipped.

### 10 NPCs, passive (n=299)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 18 | 5.6% | – |
| One kill night survived | 128 | 35.9% | 36% |
| Two or more | 60 | 41.7% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 487 | 301 | 61.8% | 65% |
| Mid claim (worth 3) | 740 | 322 | 43.5% | 41% |
| Low claim (worth 2) | 308 | 100 | 32.5% | – |
| Claim worth nothing now (spent, Martyr, ...) | 2230 | 341 | 15.3% | – |
| The Warden | 91 | 44 | 48.4% | 22% |
| Never claimed | 1888 | 144 | 7.6% | 8% |

- Strong good claimants hanged: 30 of 388 (7.7%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 1.28 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 128, Minion 224, both 0, neither 32 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.58 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.51 a game.
- Vouches caught (someone saw the subject out): 1, in 1 catches; lies about another rebutted at the meeting: 52.
- Readings about others doubted: 0.64 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 20.59 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.11 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 135 of 209 (64.6%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, passive (n=299 games, 12302 good votes)

- Yes: 4782 (38.9%). Close: 1592 (12.9%). Pivotal: 2071 (16.8%); close and pivotal: 272 (2.2%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 4678 | 1105 |
| town_pressure | 908 | 215 |
| shared_execution_priority | 878 | 151 |
| player_votes_no | 550 | 86 |
| prefers_block | 312 | 77 |
| revenant_curse | 252 | 5 |
| self_nomination | 249 | 6 |
| ill_omened_cost | 57 | 10 |
| trusts_nominee | 57 | 10 |
| gravedigger_wants_hanging | 40 | 4 |
| resentment | 16 | 5 |

## Marked watch

- Games with Marked dealt: 76; with an evil Marked claim: 20.
- (a) The real holder was never hanged: 16 of 20 games with an evil Marked claim; 64 of 76 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 1 | -0.174 | 0 | 1 | 1 |
| Minion | 3 | -0.147 | 0 | 3 | 3 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (299 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 5923 | 0.44 | 4.33 | +0.49 (885) | +0.32 (1077) | −0.35 (822) | 45.1% | 36.0% | 906 |
| veteran | 696 | 0.30 | 1.26 | +0.50 (77) | +0.51 (59) | −0.19 (91) | 56.6% | 46.1% | 260 |
| gravedigger | 3869 | 0.30 | 3.99 | +0.18 (302) | +0.14 (471) | −0.22 (331) | 39.1% | 37.5% | 1757 |
| archivist | 29872 | 0.28 | 4.68 | +0.64 (1511) | +0.55 (2726) | −0.18 (6518) | 35.7% | 37.4% | 7317 |
| chronicler | 4458 | 0.27 | 4.34 | +0.30 (477) | +0.27 (461) | −0.21 (447) | 50.9% | 45.3% | 1900 |
| martyr | 1706 | 0.25 | 2.52 | – | – | −0.16 (340) | – | – | 651 |
| rumormonger | 31814 | 0.24 | 5.51 | +0.14 (7018) | +0.13 (9532) | −0.37 (1529) | 42.4% | 39.6% | 7237 |
| monitor | 2031 | 0.24 | 4.32 | +0.18 (250) | +0.17 (404) | −0.16 (251) | 38.2% | 36.5% | 400 |
| warden | 12 | 0.24 | 1.09 | +0.07 (3) | +0.07 (4) | – | 42.9% | 37.5% | 1 |
| surveyor | 24995 | 0.23 | 4.90 | +0.25 (3698) | +0.20 (4732) | −0.18 (3170) | 43.9% | 38.7% | 5696 |
| confessor | 6279 | 0.21 | 2.32 | +0.15 (1059) | +0.14 (2019) | −0.36 (468) | 34.4% | 33.7% | 1278 |
| magistrate | 2580 | 0.20 | 2.59 | +0.28 (230) | +0.17 (332) | −0.19 (349) | 40.9% | 38.7% | 921 |
| augur | 681 | 0.19 | 1.51 | +0.23 (65) | +0.23 (87) | −0.13 (66) | 42.8% | 39.5% | 287 |
| secret_claim | 10028 | 0.19 | 5.73 | – | – | −0.11 (2093) | – | – | 3061 |
| sighting | 971 | 0.17 | 2.39 | +0.22 (64) | +0.18 (70) | −0.12 (176) | 47.8% | 33.9% | 92 |
| claim | 4281 | 0.15 | 5.20 | – | – | −0.14 (184) | – | – | 278 |
| nightwatch | 201 | 0.15 | 0.83 | +0.26 (29) | +0.20 (14) | −0.12 (37) | 67.4% | 36.1% | 0 |
| psychologist | 680 | 0.12 | 1.43 | +0.43 (12) | +0.33 (32) | −0.11 (44) | 27.3% | 28.5% | 146 |
| clerk | 15818 | 0.11 | 4.95 | +0.07 (2632) | +0.07 (4184) | −0.20 (976) | 38.6% | 35.5% | 2677 |
| seer | 1373 | 0.10 | 0.68 | +0.08 (111) | +0.10 (402) | −0.08 (223) | 21.6% | 33.5% | 109 |
| executor | 603 | 0.07 | 1.03 | – | – | – | – | – | 7 |
| registrar | 450 | 0.07 | 1.49 | +0.13 (4) | +0.13 (7) | −0.93 (1) | 36.4% | 38.5% | 3 |
| sexton | 18 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 3491 | 0.42 | 4.27 | +0.47 (496) | +0.33 (694) | −0.33 (484) | 41.7% | 34.5% | 533 |
| gravedigger | 2386 | 0.31 | 3.99 | +0.18 (180) | +0.15 (273) | −0.23 (189) | 39.7% | 39.0% | 1171 |
| veteran | 435 | 0.29 | 1.26 | +0.47 (46) | +0.43 (28) | −0.17 (53) | 62.2% | 52.7% | 202 |
| chronicler | 2476 | 0.28 | 4.34 | +0.32 (245) | +0.27 (223) | −0.22 (246) | 52.4% | 47.2% | 1153 |
| archivist | 10934 | 0.27 | 4.68 | +0.64 (490) | +0.53 (772) | −0.17 (2166) | 38.8% | 39.3% | 3741 |
| monitor | 1607 | 0.25 | 4.32 | +0.20 (206) | +0.16 (311) | −0.16 (202) | 39.8% | 37.8% | 316 |
| rumormonger | 11656 | 0.25 | 5.51 | +0.15 (2317) | +0.13 (2800) | −0.33 (517) | 45.3% | 42.5% | 3743 |
| martyr | 764 | 0.24 | 2.52 | – | – | −0.15 (147) | – | – | 327 |
| surveyor | 8951 | 0.23 | 4.69 | +0.26 (1233) | +0.20 (1416) | −0.19 (1010) | 46.5% | 41.4% | 2901 |
| warden | 11 | 0.22 | 1.09 | +0.07 (3) | +0.07 (4) | – | 42.9% | 37.5% | 1 |
| confessor | 4629 | 0.21 | 2.32 | +0.15 (774) | +0.14 (1555) | −0.40 (336) | 33.2% | 33.3% | 942 |
| magistrate | 1891 | 0.20 | 2.59 | +0.27 (175) | +0.16 (267) | −0.20 (243) | 39.6% | 38.2% | 669 |
| secret_claim | 4221 | 0.19 | 5.64 | – | – | −0.11 (753) | – | – | 1682 |
| augur | 335 | 0.19 | 1.51 | +0.20 (33) | +0.17 (35) | −0.12 (25) | 48.5% | 45.1% | 166 |
| sighting | 888 | 0.17 | 2.39 | +0.21 (55) | +0.19 (60) | −0.12 (163) | 47.8% | 35.4% | 88 |
| claim | 1872 | 0.16 | 5.20 | – | – | −0.13 (120) | – | – | 206 |
| nightwatch | 186 | 0.15 | 0.83 | +0.26 (24) | +0.20 (14) | −0.12 (32) | 63.2% | 35.9% | 0 |
| psychologist | 452 | 0.12 | 1.43 | +0.43 (11) | +0.30 (23) | −0.11 (31) | 32.4% | 28.7% | 117 |
| clerk | 5310 | 0.12 | 4.95 | +0.08 (802) | +0.07 (1221) | −0.21 (277) | 39.6% | 36.0% | 1273 |
| seer | 1034 | 0.10 | 0.68 | +0.09 (84) | +0.11 (298) | −0.08 (166) | 22.0% | 32.3% | 82 |
| executor | 255 | 0.09 | 1.03 | – | – | – | – | – | 7 |
| registrar | 201 | 0.08 | 1.49 | +0.13 (4) | +0.13 (7) | −0.93 (1) | 36.4% | 38.5% | 3 |
| sexton | 9 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 48.7% / 45.0% (4255) | – | 28.4% / 30.2% (862) | – | 28.3% of 1185 | 33.5% of 544 | 675 (−0.67) / 137 (+0.30) | 152 (−0.33) / 103 (+1.30) |
| archivist | 52.6% / 43.0% (905) | 0.0% / 43.8% (34) | 4.3% / 28.5% (323) | – | 39.5% of 3725 | 38.2% of 1463 | 298 (−0.19) / 43 (+0.38) | 79 (−0.10) / 77 (+0.39) |
| surveyor | 55.5% / 45.6% (1928) | 31.8% / 38.0% (44) | 22.0% / 29.7% (677) | – | 34.9% of 2035 | 36.4% of 760 | 371 (−0.07) / 5 (+0.25) | 161 (−0.06) / 22 (+1.06) |
| clerk | 48.0% / 39.7% (1378) | 29.2% / 39.2% (154) | 19.3% / 24.6% (491) | – | 13.8% of 734 | 44.0% of 291 | 548 (−0.06) / 92 (+0.20) | 194 (−0.06) / 46 (+0.38) |
| confessor | 47.0% / 40.0% (908) | 25.0% / 43.0% (28) | 24.4% / 28.7% (1393) | – | 28.9% of 509 | 47.5% of 354 | 117 (−0.15) / 52 (+0.30) | 221 (−0.11) / 36 (+0.39) |
| secret_claim | – | – | – | – | 45.9% of 619 | 33.0% of 1421 | 0 / 159 (+0.54) | 0 / 340 (+0.89) |
| dowser | 48.6% / 37.4% (790) | 31.8% / 39.6% (66) | 27.2% / 26.9% (334) | – | 29.0% of 1194 | 26.8% of 321 | 68 (−0.19) / 5 (+0.29) | 44 (−0.07) / 3 (+0.79) |
| chronicler | 59.5% / 51.0% (321) | – | 36.7% / 39.1% (147) | – | 40.8% of 355 | 40.2% of 251 | 104 (−0.45) / 23 (+0.26) | 71 (−0.42) / 51 (+0.79) |
| gravedigger | 54.7% / 52.8% (192) | 100.0% / 20.0% (1) | 28.5% / 28.9% (260) | – | 38.9% of 347 | 27.0% of 178 | 85 (−0.13) / 14 (+2.36) | 85 (−0.10) / 24 (+0.89) |
| magistrate | 58.2% / 44.3% (189) | 25.8% / 43.6% (31) | 25.7% / 32.3% (222) | – | 36.0% of 442 | 36.4% of 176 | 67 (−0.08) / 2 (+0.20) | 58 (−0.08) / 7 (+0.42) |
| claim | – | – | – | – | 72.6% of 117 | 29.9% of 117 | 10 (−0.07) / 996 (+0.14) | 12 (−0.07) / 414 (+0.23) |
| monitor | 41.3% / 39.1% (385) | 38.5% / 43.8% (13) | 35.3% / 32.8% (119) | – | 38.8% of 410 | 32.7% of 104 | 83 (−0.82) / 73 (+0.25) | 37 (−0.68) / 38 (+0.75) |
| seer | 30.7% / 35.3% (251) | 33.3% / 33.3% (9) | 3.3% / 25.9% (122) | – | 37.3% of 397 | 34.9% of 43 | 73 (−0.14) / 17 (+0.22) | 5 (−0.14) / 20 (+0.11) |
| sighting | 52.6% / 36.9% (95) | 100.0% / 33.3% (1) | 21.1% / 27.6% (19) | – | 32.5% of 421 | 23.8% of 105 | 3 (−0.66) / 102 (+0.31) | 3 (−0.91) / 49 (+0.27) |
| martyr | – | – | – | – | 42.0% of 300 | – | 8 (−0.07) / 59 (+0.73) | – |
| psychologist | 100.0% / 58.9% (11) | – | 0.0% / 14.2% (23) | – | 43.1% of 51 | 22.0% of 41 | 90 (−0.07) / 0 | 115 (−0.08) / 4 (+0.12) |
| veteran | 61.4% / 52.1% (70) | – | 75.0% / 62.5% (4) | – | 42.1% of 121 | 66.7% of 3 | 32 (−0.50) / 0 | 3 (−0.43) / 0 |
| augur | 47.2% / 49.2% (36) | – | 50.0% / 40.4% (32) | – | 44.1% of 34 | 35.7% of 28 | 12 (−0.42) / 5 (+0.36) | 14 (−0.29) / 8 (+0.26) |
| executor | – | – | – | – | – | – | 157 (−0.06) / 0 | 82 (−0.06) / 0 |
| registrar | 40.0% / 33.3% (5) | 33.3% / 42.9% (6) | – | – | 0.0% of 1 | – | 134 (−0.06) / 0 | 42 (−0.07) / 0 |
| nightwatch | 66.7% / 35.8% (36) | 0.0% / 37.5% (2) | – | – | 23.9% of 109 | 0.0% of 15 | 3 (−0.08) / 5 (+0.46) | 0 / 0 |
| warden | 42.9% / 37.5% (7) | – | – | – | 0.0% of 1 | – | 2 (−0.39) / 0 | – |
| sexton | – | – | – | – | – | – | 7 (−0.06) / 0 | 2 (−0.06) / 0 |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibix3+nightwatchx4+sightingx11 | 18 | 2.65 | 5.18 | – | – | – | – | – | 6 |
| core:archivist+clerk+dowserx3+gravedigger+magistrate+psychologistx2+rumormonger+secret_claim | 27 | 2.34 | 5.71 | – | – | – | – | – | 3 |
| core:chronicler+dowserx2+rumormonger+secret_claim | 16 | 1.93 | 4.26 | +1.38 (1) | – | – | 100.0% | 50.0% | 9 |
| item:alibix4+lamplighterx3+nightwatchx3+sightingx5 | 26 | 1.83 | 5.25 | – | – | −2.12 (3) | – | – | 8 |
| core:alibix5+archivist+chronicler+confessorx3+dowserx3+psychologist+registrarx3+seer+sightingx8+warden | 17 | 1.77 | 4.52 | – | +1.60 (2) | – | 0.0% | 0.0% | 0 |
| core:alibix5+archivist+clerk+dowserx3+monitorx3+nightwatchx2+rumormonger+seerx3+sightingx6 | 18 | 1.74 | 3.38 | – | – | – | – | – | 0 |
| core:alibix2+archivist+augurx3+clerk+dowser+locationx7+nightwatchx3+psychologistx4+rumormonger+sightingx7+surveyor | 17 | 1.73 | 4.22 | – | +0.96 (1) | – | 0.0% | 0.0% | 2 |
| core:alibix5+archivist+clerk+dowserx3+monitorx2+nightwatchx2+rumormonger+seerx3+sightingx5 | 18 | 1.56 | 4.18 | – | – | – | – | – | 0 |
| core:archivist+clerk+psychologist+registrarx4+surveyor | 14 | 1.56 | 2.49 | – | – | −1.53 (4) | – | – | 4 |
| core:archivist+confessorx2+magistratex3+monitorx3+rumormonger+surveyor | 17 | 1.49 | 2.65 | – | +1.14 (2) | – | 0.0% | 0.0% | 6 |
| item:alibix4+lamplighterx4+nightwatchx2+sightingx4 | 17 | 1.47 | 4.00 | – | – | – | – | – | 4 |
| core:alibix4+chronicler+clerk+dowserx2+nightwatchx4+sightingx4+surveyor | 18 | 1.46 | 3.18 | – | – | – | – | – | 2 |
| item:lamplighterx4+nightwatchx4+sightingx2 | 18 | 1.46 | 2.64 | – | +0.58 (2) | −1.12 (2) | 0.0% | 41.7% | 6 |
| core:alibix5+archivist+chronicler+claimx2+clerk+dowserx2+monitorx3+nightwatchx4+registrarx4+sightingx2+surveyor | 16 | 1.45 | 3.12 | – | – | – | – | – | 2 |
| item:alibix3+lamplighterx3+nightwatchx2+sightingx3 | 36 | 1.43 | 5.12 | – | +0.83 (1) | – | 0.0% | 0.0% | 6 |
| item:alibix4+lamplighterx2+nightwatchx2+sightingx4 | 18 | 1.43 | 4.21 | – | – | −0.77 (6) | – | – | 2 |
| core:alibix3+archivist+clerk+confessorx2+dowserx2+lamplighterx3+nightwatchx2+rumormonger+sightingx3 | 17 | 1.42 | 4.17 | – | +0.95 (1) | – | 0.0% | 0.0% | 2 |
| item:alibix5+nightwatchx3+sightingx8 | 34 | 1.41 | 5.79 | +0.62 (1) | – | −0.88 (3) | 100.0% | 100.0% | 2 |
| item:alibix6+nightwatchx2+sightingx2 | 27 | 1.40 | 2.87 | – | – | −1.52 (3) | – | – | 6 |
| item:alibix6+nightwatchx4+sightingx8 | 36 | 1.40 | 5.77 | – | – | −1.46 (4) | – | – | 4 |
| core:alibix4+archivist+confessorx3+lamplighterx2+monitor+nightwatchx3+seerx3+sightingx4+surveyor+veteran | 17 | 1.39 | 3.84 | – | – | – | – | – | 2 |
| item:alibix7+nightwatchx3+sightingx6 | 18 | 1.38 | 3.45 | – | – | – | – | – | 2 |
| item:alibix5+lamplighterx3+nightwatchx3+sightingx6 | 18 | 1.37 | 5.13 | – | – | −2.01 (1) | – | – | 4 |
| item:alibix5+lamplighterx2+nightwatchx3+sightingx7 | 27 | 1.37 | 4.14 | – | – | – | – | – | 3 |
| core:alibix5+archivist+augur+locationx2+magistrate+nightwatchx4+rumormonger+sightingx8+surveyor | 18 | 1.36 | 2.78 | – | +2.11 (2) | – | 0.0% | 0.0% | 2 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:archivist+confessor+dowserx3+gravedigger+lamplighter+registrar+rumormonger | 13 | 0.74 | 2.31 | – | – | – | – | – | 4 |
| npc:augur+dowserx2 | 12 | 0.60 | 2.10 | – | +0.07 (1) | −0.83 (2) | 0.0% | 33.3% | 5 |
| npc:confessor+dowser+registrar | 60 | 0.40 | 4.11 | +0.11 (2) | – | −0.26 (5) | 100.0% | 45.8% | 14 |
| npc:archivist+claim+clerk+registrar | 41 | 0.39 | 2.03 | – | – | −0.05 (3) | – | – | 5 |
| npc:archivist+dowser+registrar+surveyor | 64 | 0.39 | 2.18 | +0.14 (8) | – | – | 100.0% | 32.3% | 8 |
| npc:chronicler+dowserx3+rumormonger | 18 | 0.38 | 2.38 | +0.27 (3) | +0.42 (2) | – | 60.0% | 40.0% | 4 |
| npc:augurx2+dowser+nightwatch+rumormonger | 27 | 0.38 | 1.52 | +0.37 (3) | +0.23 (2) | – | 60.0% | 25.0% | 3 |
| npc:archivist+claim+registrar+surveyor | 17 | 0.34 | 1.32 | – | – | – | – | – | 0 |
| npc:chronicler+rumormonger+surveyor | 33 | 0.33 | 2.95 | +0.27 (2) | +0.08 (4) | −0.21 (1) | 33.3% | 40.3% | 11 |
| npc:archivist+gravedigger+rumormonger+seerx2 | 10 | 0.32 | 0.62 | +0.25 (1) | – | – | 100.0% | 100.0% | 5 |
| npc:archivist+claim+confessor+registrar | 48 | 0.32 | 1.79 | – | +0.07 (1) | −0.09 (11) | 0.0% | 50.0% | 7 |
| npc:chronicler+confessor+rumormonger | 55 | 0.32 | 1.86 | +0.25 (4) | +0.12 (4) | −0.05 (1) | 50.0% | 28.1% | 20 |
| npc:clerk+confessor+dowser+rumormonger | 38 | 0.32 | 1.40 | +0.24 (4) | +0.21 (3) | −0.07 (1) | 57.1% | 52.4% | 11 |
| npc:archivist+nightwatch+sighting | 34 | 0.32 | 2.36 | +0.10 (3) | +0.10 (4) | −0.07 (2) | 42.9% | 48.6% | 15 |
| npc:archivist+confessorx2+dowserx2 | 16 | 0.31 | 1.29 | – | +0.17 (1) | −0.50 (2) | 0.0% | 50.0% | 7 |
| npc:archivist+confessorx2+magistrate+monitor | 26 | 0.31 | 1.80 | +0.19 (3) | +0.13 (2) | – | 60.0% | 33.3% | 4 |
| npc:nightwatchx3+veteran | 13 | 0.29 | 1.48 | +0.22 (2) | +0.79 (2) | −0.33 (1) | 50.0% | 36.7% | 2 |
| npc:chronicler+confessorx2 | 25 | 0.29 | 1.07 | – | +0.17 (3) | −0.53 (3) | 0.0% | 38.9% | 12 |
| npc:archivist+dowserx2+registrar | 47 | 0.29 | 1.70 | +0.18 (7) | – | – | 100.0% | 28.6% | 9 |
| npc:confessorx2+dowser+nightwatchx2+rumormonger | 41 | 0.29 | 1.62 | +0.08 (1) | +0.07 (1) | – | 50.0% | 50.0% | 18 |
| npc:dowserx2+gravedigger+nightwatchx2 | 17 | 0.28 | 1.36 | – | +0.07 (1) | – | 0.0% | 0.0% | 12 |
| npc:archivist+claim+dowser | 16 | 0.28 | 2.51 | +0.07 (3) | +0.09 (6) | – | 33.3% | 23.1% | 1 |
| npc:rumormonger+surveyor | 14 | 0.28 | 2.03 | – | +0.09 (1) | −0.12 (1) | 0.0% | 0.0% | 6 |
| npc:chronicler+dowser+registrar+rumormonger | 49 | 0.27 | 1.20 | +0.13 (2) | – | −0.23 (11) | 100.0% | 66.7% | 8 |
| npc:archivist+confessor+dowserx2 | 89 | 0.27 | 1.51 | – | +0.20 (19) | −0.18 (11) | 0.0% | 22.1% | 16 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 1 — seeds 100169 (timeout)
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, passive | 153.3 | 356.7 | 1602.1 |

Slowest seeds: 100043 (10 NPCs passive, 1602 s), 100195 (10 NPCs passive, 805 s), 100157 (10 NPCs passive, 781 s), 100001 (10 NPCs passive, 766 s), 100162 (10 NPCs passive, 762 s), 100253 (10 NPCs passive, 692 s), 100210 (10 NPCs passive, 685 s), 100217 (10 NPCs passive, 659 s), 100000 (10 NPCs passive, 657 s), 100225 (10 NPCs passive, 595 s), 100079 (10 NPCs passive, 591 s), 100268 (10 NPCs passive, 547 s), 100007 (10 NPCs passive, 498 s), 100189 (10 NPCs passive, 486 s), 100032 (10 NPCs passive, 477 s), 100196 (10 NPCs passive, 454 s), 100139 (10 NPCs passive, 443 s), 100061 (10 NPCs passive, 441 s), 100015 (10 NPCs passive, 430 s), 100251 (10 NPCs passive, 425 s)

