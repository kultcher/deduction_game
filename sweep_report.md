# Balance sweep report

Records: 68 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `ec12e14b75`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, passive | 68 | 32.4% (22.4%–44.2%) | 4.88 | 1.46 | 1.28 | 2.73 | 0.0% | 0.21 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, passive | 10.59 | 13.2% | 38.1% | 4.84 | 24.9% | 24.3% | 21.3% |

### End reasons and solvability

**10 NPCs, passive** (n=68)

- Only two townsfolk remain and the Demon still walks among them.: 24 (35.3%)
- The Demon's host was executed.: 22 (32.4%)
- No good soul remains.: 22 (32.4%)
- Demon evidence on the board: 83.8% of games; good win rate 33.3% of 57
- Demon evidence reachable: 100.0% of games; good win rate 32.4% of 68
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, passive

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 30 | 46.7% | 38 | 21.1% | +25.6 (+3.6 to +47.7) **\*** |
| dowser | 35 | 42.9% | 33 | 21.2% | +21.6 (+0.1 to +43.2) **\*** |
| surveyor | 36 | 25.0% | 32 | 40.6% | -15.6 (-37.8 to +6.5) |
| archivist | 35 | 34.3% | 33 | 30.3% | +4.0 (-18.2 to +26.2) |
| registrar | 32 | 31.2% | 36 | 33.3% | -2.1 (-24.3 to +20.2) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| scion | 30 | 26.7% | 38 | 36.8% | -10.2 (-32.2 to +11.9) |
| revenant | 38 | 34.2% | 30 | 30.0% | +4.2 (-18.1 to +26.5) |

_One demon type in every game: no demon comparison._

**Secrets**

_Not enough games._

**Night-walkers dealt (including the Demon)**

_Not enough games._

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 43 | 4.2 | 7.0% | 25.6% | 100.0% |
| clerk | 40 | 3.7 | 15.0% | 17.5% | 92.5% |
| surveyor | 36 | 4.1 | 5.6% | 50.0% | 100.0% |
| archivist | 35 | 3.5 | 2.9% | 25.7% | 94.3% |
| dowser | 35 | 2.2 | 51.4% | 11.4% | 100.0% |
| registrar | 32 | 2.8 | 31.2% | 12.5% | 93.8% |
| nightwatch | 30 | 1.7 | 76.7% | 0.0% | 73.3% |
| lamplighter | 21 | 3.1 | 23.8% | 19.0% | 95.2% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 18 | 12 | 0.0% | 44.4% |
| surveyor | 14 | 1 | 21.4% | 42.9% |
| rumormonger | 13 | 2 | 0.0% | 38.5% |
| clerk | 13 | 2 | 0.0% | 69.2% |
| augur | 12 | 2 | 0.0% | 33.3% |
| archivist | 12 | 3 | 0.0% | 8.3% |
| executor | 11 | 3 | 0.0% | 45.5% |
| psychologist | 11 | 2 | 0.0% | 36.4% |
| gravedigger | 11 | 4 | 0.0% | 63.6% |
| lamplighter | 10 | 6 | 0.0% | 60.0% |
| magistrate | 10 | 2 | 0.0% | 10.0% |
| warden | 10 | 10 | 0.0% | 40.0% |
| nightwatch | 10 | 3 | 0.0% | 20.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|

## Watch list (Michael, Dec 13)

The items under "Watch in the next sweeps" in docs/balance_sweep.md, with the reference figure where there is one. Claim worth is the public record's (Evil.public_claim_value), the Warden kept apart. Records from before the watch are skipped.

### 10 NPCs, passive (n=68)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 2 | 0.0% | – |
| One kill night survived | 34 | 38.2% | 36% |
| Two or more | 12 | 50.0% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 119 | 74 | 62.2% | 65% |
| Mid claim (worth 3) | 138 | 64 | 46.4% | 41% |
| Low claim (worth 2) | 67 | 22 | 32.8% | – |
| Claim worth nothing now (spent, Martyr, ...) | 492 | 70 | 14.2% | – |
| The Warden | 20 | 10 | 50.0% | 22% |
| Never claimed | 430 | 34 | 7.9% | 8% |

- Strong good claimants hanged: 10 of 99 (10.1%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 1.46 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 32, Minion 55, both 0, neither 12 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.56 a game; window alibis for the nominee: 0.04 a game; other exonerations: 0.41 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 16.
- Readings about others doubted: 0.57 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 20.25 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.04 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 31 of 43 (72.1%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, passive (n=68 games, 2583 good votes)

- Yes: 1075 (41.6%). Close: 273 (10.6%). Pivotal: 418 (16.2%); close and pivotal: 48 (1.9%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 1051 | 232 |
| shared_execution_priority | 197 | 24 |
| town_pressure | 173 | 42 |
| prefers_block | 82 | 19 |
| self_nomination | 58 | 1 |
| player_votes_no | 54 | 19 |
| revenant_curse | 14 | 1 |
| trusts_nominee | 13 | 6 |
| gravedigger_wants_hanging | 12 | 1 |
| ill_omened_cost | 3 | 2 |
| resentment | 1 | 0 |

## Marked watch

- Games with Marked dealt: 21; with an evil Marked claim: 4.
- (a) The real holder was never hanged: 4 of 4 games with an evil Marked claim; 18 of 21 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 0 | — | 0 | 0 | 0 |
| Minion | 0 | — | 0 | 0 | 0 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (68 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 1366 | 0.33 | 2.53 | +0.38 (224) | +0.29 (232) | −0.24 (197) | 49.1% | 38.4% | 230 |
| gravedigger | 721 | 0.31 | 2.94 | +0.20 (64) | +0.18 (101) | −0.20 (54) | 38.8% | 38.3% | 344 |
| veteran | 79 | 0.29 | 0.86 | +0.64 (7) | +0.67 (3) | −0.18 (7) | 70.0% | 55.0% | 43 |
| archivist | 6196 | 0.28 | 3.08 | +0.62 (310) | +0.54 (534) | −0.18 (1404) | 36.7% | 37.2% | 1469 |
| martyr | 323 | 0.27 | 1.65 | – | – | −0.17 (81) | – | – | 110 |
| monitor | 450 | 0.26 | 4.32 | +0.16 (41) | +0.20 (97) | −0.19 (76) | 29.7% | 35.4% | 75 |
| magistrate | 699 | 0.26 | 2.59 | +0.19 (35) | +0.24 (95) | −0.18 (113) | 26.9% | 31.8% | 222 |
| chronicler | 647 | 0.25 | 2.19 | +0.24 (46) | +0.29 (66) | −0.17 (74) | 41.1% | 38.6% | 280 |
| rumormonger | 8081 | 0.25 | 5.51 | +0.14 (1755) | +0.13 (2509) | −0.39 (379) | 41.2% | 38.0% | 1699 |
| surveyor | 5321 | 0.24 | 4.76 | +0.24 (842) | +0.21 (1026) | −0.17 (654) | 45.1% | 38.2% | 1142 |
| confessor | 1241 | 0.21 | 2.06 | +0.15 (207) | +0.14 (411) | −0.33 (86) | 33.5% | 32.6% | 238 |
| augur | 157 | 0.21 | 1.63 | +0.36 (8) | +0.16 (10) | −0.14 (22) | 44.4% | 43.5% | 70 |
| warden | 9 | 0.19 | 1.09 | +0.07 (3) | +0.07 (4) | – | 42.9% | 37.5% | 1 |
| secret_claim | 1620 | 0.16 | 4.63 | – | – | −0.10 (317) | – | – | 598 |
| sighting | 171 | 0.16 | 1.88 | +0.27 (9) | +0.26 (10) | −0.12 (30) | 47.4% | 37.0% | 13 |
| claim | 936 | 0.15 | 5.06 | – | – | −0.21 (26) | – | – | 33 |
| nightwatch | 80 | 0.15 | 0.83 | +0.27 (4) | +0.35 (5) | −0.11 (17) | 44.4% | 36.4% | 3 |
| seer | 512 | 0.13 | 0.88 | +0.09 (30) | +0.12 (116) | −0.09 (97) | 20.5% | 34.5% | 74 |
| psychologist | 137 | 0.12 | 1.09 | +0.12 (1) | +0.50 (8) | −0.12 (12) | 11.1% | 40.7% | 32 |
| clerk | 3982 | 0.11 | 1.40 | +0.07 (660) | +0.07 (1057) | −0.20 (248) | 38.4% | 34.7% | 652 |
| registrar | 57 | 0.09 | 0.93 | +0.13 (2) | +0.13 (4) | −0.93 (1) | 33.3% | 42.9% | 1 |
| sexton | 1 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| executor | 137 | 0.06 | 0.07 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 835 | 0.36 | 2.53 | +0.45 (135) | +0.33 (141) | −0.25 (121) | 48.9% | 37.6% | 128 |
| gravedigger | 486 | 0.33 | 2.94 | +0.21 (44) | +0.17 (79) | −0.22 (30) | 35.8% | 35.2% | 237 |
| archivist | 2405 | 0.27 | 3.00 | +0.60 (119) | +0.54 (159) | −0.17 (491) | 42.8% | 39.0% | 780 |
| veteran | 71 | 0.27 | 0.86 | +0.62 (6) | +0.63 (2) | −0.18 (6) | 75.0% | 56.2% | 40 |
| chronicler | 354 | 0.27 | 2.19 | +0.24 (20) | +0.25 (31) | −0.19 (37) | 39.2% | 42.9% | 177 |
| rumormonger | 3050 | 0.26 | 5.51 | +0.15 (573) | +0.13 (779) | −0.34 (141) | 42.4% | 40.4% | 944 |
| surveyor | 1893 | 0.25 | 4.44 | +0.26 (260) | +0.22 (292) | −0.18 (212) | 47.1% | 42.0% | 640 |
| monitor | 367 | 0.25 | 4.32 | +0.16 (40) | +0.17 (89) | −0.18 (53) | 31.0% | 34.6% | 60 |
| martyr | 143 | 0.24 | 1.40 | – | – | −0.16 (36) | – | – | 60 |
| magistrate | 412 | 0.24 | 2.59 | +0.20 (19) | +0.20 (63) | −0.21 (58) | 23.2% | 31.8% | 136 |
| augur | 96 | 0.21 | 1.63 | +0.30 (4) | +0.15 (4) | −0.14 (13) | 50.0% | 44.4% | 51 |
| confessor | 854 | 0.20 | 1.90 | +0.14 (133) | +0.14 (300) | −0.35 (64) | 30.7% | 31.6% | 157 |
| warden | 9 | 0.19 | 1.09 | +0.07 (3) | +0.07 (4) | – | 42.9% | 37.5% | 1 |
| secret_claim | 729 | 0.17 | 4.11 | – | – | −0.10 (119) | – | – | 346 |
| claim | 389 | 0.16 | 5.06 | – | – | −0.21 (14) | – | – | 23 |
| sighting | 167 | 0.16 | 1.88 | +0.27 (9) | +0.26 (10) | −0.12 (29) | 47.4% | 37.0% | 13 |
| nightwatch | 72 | 0.15 | 0.83 | +0.27 (4) | +0.28 (4) | −0.11 (14) | 50.0% | 35.6% | 3 |
| psychologist | 93 | 0.12 | 0.75 | +0.12 (1) | +0.41 (7) | −0.10 (8) | 12.5% | 39.6% | 24 |
| clerk | 1325 | 0.12 | 1.40 | +0.08 (194) | +0.08 (292) | −0.18 (85) | 39.9% | 36.1% | 305 |
| seer | 321 | 0.12 | 0.82 | +0.09 (16) | +0.12 (80) | −0.08 (59) | 16.7% | 33.1% | 43 |
| registrar | 29 | 0.11 | 0.93 | +0.13 (2) | +0.13 (4) | −0.93 (1) | 33.3% | 42.9% | 1 |
| sexton | 1 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| executor | 53 | 0.06 | 0.07 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 47.0% / 43.0% (1049) | – | 26.4% / 31.5% (303) | – | 23.7% of 283 | 38.7% of 191 | 155 (−0.75) / 39 (+0.21) | 53 (−0.26) / 33 (+1.21) |
| archivist | 55.1% / 41.0% (216) | 0.0% / 41.8% (5) | 0.0% / 31.2% (57) | – | 38.0% of 890 | 42.5% of 318 | 54 (−0.15) / 17 (+0.36) | 14 (−0.07) / 14 (+0.22) |
| surveyor | 49.7% / 44.4% (441) | – | 36.9% / 32.5% (111) | – | 37.9% of 443 | 31.0% of 142 | 69 (−0.06) / 1 (+0.34) | 40 (−0.07) / 6 (+1.60) |
| clerk | 47.6% / 40.1% (334) | – | 23.0% / 27.2% (152) | – | 18.8% of 191 | 47.6% of 103 | 146 (−0.06) / 19 (+0.23) | 59 (−0.06) / 16 (+0.32) |
| confessor | 38.7% / 36.9% (124) | 50.0% / 28.6% (2) | 27.4% / 29.5% (307) | – | 35.7% of 98 | 38.5% of 65 | 13 (−0.17) / 9 (+0.15) | 44 (−0.08) / 8 (+0.27) |
| dowser | 52.1% / 37.7% (259) | 0.0% / 34.9% (17) | – | – | 27.1% of 339 | 36.4% of 11 | 22 (−0.07) / 0 | 0 / 1 (+0.48) |
| secret_claim | – | – | – | – | 38.8% of 121 | 40.0% of 180 | 0 / 31 (+0.61) | 0 / 51 (+0.72) |
| gravedigger | 53.8% / 53.8% (65) | – | 15.5% / 14.2% (58) | – | 36.1% of 72 | 66.7% of 6 | 25 (−0.06) / 3 (+1.07) | 18 (−0.22) / 2 (+2.93) |
| magistrate | 50.0% / 34.5% (16) | 0.0% / 39.2% (4) | 17.7% / 30.6% (62) | – | 32.5% of 83 | 29.8% of 57 | 10 (−0.06) / 0 | 16 (−0.08) / 2 (+0.44) |
| claim | – | – | – | – | 87.5% of 8 | 31.8% of 22 | 2 (−0.06) / 224 (+0.12) | 0 / 110 (+0.22) |
| monitor | 33.3% / 35.5% (93) | 0.0% / 42.9% (1) | 25.7% / 32.0% (35) | – | 51.7% of 87 | 21.7% of 23 | 19 (−0.46) / 16 (+0.23) | 13 (−0.62) / 14 (+1.34) |
| chronicler | 57.1% / 57.9% (28) | – | 17.4% / 24.6% (23) | – | 52.0% of 50 | 29.7% of 37 | 10 (−0.27) / 2 (+0.21) | 21 (−0.39) / 6 (+0.49) |
| seer | 25.4% / 37.0% (63) | 0.0% / 33.3% (5) | 0.0% / 24.4% (28) | – | 40.8% of 125 | 32.0% of 25 | 21 (−0.14) / 5 (+0.09) | 0 / 5 (+0.16) |
| sighting | 56.2% / 39.0% (16) | – | 0.0% / 26.2% (3) | – | 30.8% of 78 | 23.8% of 21 | 0 / 20 (+0.28) | 1 (−0.12) / 15 (+0.14) |
| martyr | – | – | – | – | 52.2% of 69 | – | 0 / 14 (+0.52) | – |
| augur | 50.0% / 50.0% (2) | – | 50.0% / 42.5% (6) | – | 45.5% of 11 | 53.3% of 15 | 2 (−0.26) / 0 | 3 (−0.64) / 6 (+0.33) |
| psychologist | 100.0% / 100.0% (1) | – | 0.0% / 31.0% (7) | – | – | 61.5% of 13 | 11 (−0.06) / 0 | 35 (−0.09) / 2 (+0.30) |
| nightwatch | 57.1% / 34.5% (7) | 0.0% / 42.9% (1) | – | – | 20.4% of 49 | – | 0 / 2 (+0.59) | – |
| veteran | 75.0% / 50.0% (4) | – | 75.0% / 62.5% (4) | – | 25.0% of 12 | 50.0% of 6 | 2 (−0.16) / 0 | 3 (−0.51) / 0 |
| executor | – | – | – | – | – | – | 26 (−0.06) / 0 | 27 (−0.06) / 0 |
| registrar | – | 33.3% / 42.9% (6) | – | – | – | – | 11 (−0.06) / 0 | 9 (−0.07) / 0 |
| warden | 42.9% / 37.5% (7) | – | – | – | 0.0% of 1 | – | 0 / 0 | – |
| sexton | – | – | – | – | – | – | 1 (−0.08) / 0 | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibix4+nightwatchx3+sightingx3 | 50 | 1.32 | 2.92 | – | – | −1.48 (7) | – | – | 13 |
| core:chronicler+dowserx4+rumormonger+surveyor | 18 | 1.24 | 2.22 | +1.85 (1) | – | – | 100.0% | 33.3% | 8 |
| item:alibix4+nightwatchx2+sightingx3 | 27 | 1.20 | 2.78 | – | +1.03 (2) | −1.26 (4) | 0.0% | 45.0% | 3 |
| item:alibix2+lamplighterx4+nightwatchx2+sightingx6 | 18 | 1.18 | 3.17 | – | – | – | – | – | 2 |
| core:alibix4+archivist+clerk+dowserx2+executor+gravedigger+nightwatchx3+rumormonger+sightingx3 | 16 | 1.17 | 2.21 | +1.30 (4) | +1.29 (1) | – | 80.0% | 80.0% | 1 |
| item:alibix2+lamplighterx2+nightwatchx2+sightingx5 | 25 | 1.16 | 3.94 | +2.05 (1) | +0.13 (1) | −0.53 (1) | 50.0% | 33.3% | 4 |
| item:alibix4+nightwatchx3+sightingx6 | 18 | 1.16 | 3.68 | – | – | −0.60 (2) | – | – | 2 |
| item:alibi+lamplighterx2+nightwatchx4+sightingx6 | 17 | 1.14 | 2.44 | – | – | −0.98 (2) | – | – | 1 |
| item:alibix5+nightwatchx3+sightingx3 | 14 | 1.12 | 2.12 | – | – | – | – | – | 4 |
| item:alibix4+lamplighterx3+nightwatchx3+sightingx12 | 18 | 1.08 | 2.41 | – | – | −0.98 (2) | – | – | 2 |
| item:alibix4+nightwatchx2+sightingx2 | 26 | 1.07 | 3.29 | – | – | −0.77 (4) | – | – | 3 |
| item:alibix3+nightwatchx3+sightingx3 | 35 | 1.03 | 3.45 | +0.19 (2) | – | −0.40 (1) | 100.0% | 75.0% | 6 |
| item:lamplighterx2+nightwatchx2+sightingx2 | 18 | 1.03 | 4.57 | +0.66 (1) | +0.56 (3) | −0.70 (3) | 25.0% | 31.0% | 2 |
| item:alibi+lamplighterx2+nightwatchx2+sightingx2 | 27 | 1.03 | 4.09 | – | – | −0.71 (4) | – | – | 3 |
| core:archivist+chronicler+dowserx3+rumormonger | 14 | 1.02 | 2.85 | – | – | −0.36 (1) | – | – | 5 |
| core:alibix2+dowserx3+gravedigger+lamplighterx4+nightwatchx2+sightingx5 | 16 | 1.01 | 2.39 | – | – | – | – | – | 0 |
| item:dowserx3 | 638 | 0.99 | 4.39 | +1.07 (87) | +0.45 (50) | −0.98 (53) | 63.5% | 42.9% | 246 |
| core:chronicler+dowserx3+registrarx3+rumormonger | 16 | 0.97 | 3.39 | +1.64 (2) | +1.18 (1) | −0.39 (2) | 66.7% | 50.0% | 4 |
| item:alibi+lamplighterx2+nightwatchx2 | 18 | 0.94 | 2.74 | – | – | −1.68 (2) | – | – | 2 |
| item:alibix3+nightwatchx3+sightingx4 | 18 | 0.94 | 3.60 | – | – | −0.34 (2) | – | – | 4 |
| item:alibix2+lamplighterx2+nightwatchx2+sightingx4 | 26 | 0.94 | 2.82 | +1.20 (3) | – | −0.26 (3) | 100.0% | 77.8% | 3 |
| item:alibi+lamplighterx2+nightwatchx2+sightingx5 | 25 | 0.93 | 3.50 | +1.69 (2) | – | −0.70 (3) | 100.0% | 58.3% | 6 |
| item:alibi+lamplighterx3+nightwatchx2+sightingx2 | 29 | 0.92 | 2.83 | – | – | −1.10 (3) | – | – | 3 |
| item:alibix6+nightwatchx4+sightingx7 | 25 | 0.92 | 3.13 | – | – | −1.03 (3) | – | – | 0 |
| item:alibix2+lamplighterx4+nightwatchx2+sightingx5 | 35 | 0.92 | 3.45 | – | +0.14 (2) | – | 0.0% | 0.0% | 4 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:augurx2+dowserx2+nightwatch+rumormonger | 27 | 0.38 | 1.52 | +0.37 (3) | +0.23 (2) | – | 60.0% | 25.0% | 3 |
| npc:clerk+dowser+registrar+rumormonger+surveyor | 36 | 0.35 | 2.26 | +0.22 (5) | – | – | 100.0% | 56.7% | 7 |
| npc:confessor+dowser+monitor | 14 | 0.32 | 0.61 | – | +0.40 (1) | −0.38 (2) | 0.0% | 50.0% | 7 |
| npc:archivist+confessor+rumormonger+seer | 12 | 0.31 | 1.49 | – | – | – | – | – | 4 |
| npc:augurx5+monitorx2+registrar | 14 | 0.31 | 0.76 | +0.38 (2) | +0.28 (1) | −0.51 (2) | 66.7% | 77.8% | 5 |
| npc:dowser+nightwatch+surveyor | 11 | 0.29 | 0.81 | – | +0.19 (1) | −0.74 (2) | 0.0% | 40.0% | 3 |
| npc:dowser+veteran | 17 | 0.27 | 1.37 | – | – | −0.12 (2) | – | – | 8 |
| npc:dowserx2+registrar+seer+surveyor | 19 | 0.25 | 1.88 | +0.06 (1) | – | −0.14 (4) | 100.0% | 50.0% | 3 |
| npc:monitorx3+nightwatch+registrar | 16 | 0.25 | 1.15 | +0.06 (1) | +0.37 (2) | −0.30 (1) | 33.3% | 33.3% | 6 |
| npc:confessorx2+dowserx2+registrar | 15 | 0.24 | 1.39 | +0.30 (1) | +0.06 (1) | −0.74 (1) | 50.0% | 50.0% | 8 |
| npc:archivist+nightwatchx3+registrar | 18 | 0.23 | 0.61 | – | +0.18 (1) | −0.20 (5) | 0.0% | 66.7% | 5 |
| npc:archivist+seerx3 | 10 | 0.23 | 1.06 | +0.10 (1) | – | −0.12 (1) | 100.0% | 50.0% | 4 |
| npc:confessor+dowserx2 | 13 | 0.23 | 0.79 | +0.20 (2) | +0.12 (2) | −0.31 (1) | 50.0% | 41.7% | 2 |
| npc:archivist+magistrate+registrar | 54 | 0.23 | 1.43 | +0.14 (5) | +0.09 (1) | −0.09 (5) | 83.3% | 57.8% | 17 |
| npc:archivist+nightwatch+seer | 16 | 0.22 | 0.59 | – | – | – | – | – | 0 |
| npc:clerk+dowserx2+executorx2+lamplighterx4+monitorx2+surveyor | 15 | 0.22 | 0.58 | +0.35 (2) | – | – | 100.0% | 100.0% | 4 |
| npc:dowserx2+nightwatch+registrarx3+rumormonger | 32 | 0.22 | 1.18 | +0.30 (5) | +0.10 (1) | – | 83.3% | 43.1% | 8 |
| npc:archivist+dowser+executorx2+rumormonger+secret_claim+sighting | 14 | 0.21 | 0.61 | – | +0.21 (1) | −0.16 (1) | 0.0% | 0.0% | 2 |
| npc:dowser+nightwatchx2 | 81 | 0.21 | 1.00 | +0.05 (5) | – | −0.14 (6) | 100.0% | 40.0% | 21 |
| npc:dowser+rumormonger+seerx3 | 21 | 0.21 | 0.94 | +0.13 (2) | +0.08 (2) | −0.06 (1) | 50.0% | 31.2% | 4 |
| npc:dowserx2+magistrate | 15 | 0.20 | 0.62 | – | +0.14 (4) | −0.09 (2) | 0.0% | 18.8% | 1 |
| npc:dowser+gravedigger+surveyor | 15 | 0.19 | 0.65 | – | – | −0.14 (2) | – | – | 5 |
| npc:chronicler+dowserx3+nightwatch+rumormonger | 31 | 0.19 | 0.74 | +0.23 (4) | +0.20 (1) | −0.22 (1) | 80.0% | 60.0% | 7 |
| npc:archivist+gravedigger+psychologistx2+rumormonger+surveyor | 17 | 0.19 | 0.83 | +0.05 (1) | – | −0.05 (1) | 100.0% | 100.0% | 5 |
| npc:chronicler+dowser+rumormonger | 12 | 0.19 | 0.79 | +0.27 (2) | – | – | 100.0% | 75.0% | 4 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: 10 NPCs, passive: 182 (first 100012, 100013, 100014, 100015, 100016, 100017, 100018, 100019, 100020, 100021)
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, passive | 147.5 | 349.3 | 589.8 |

Slowest seeds: 100001 (10 NPCs passive, 590 s), 100157 (10 NPCs passive, 456 s), 100007 (10 NPCs passive, 443 s), 100155 (10 NPCs passive, 422 s), 100151 (10 NPCs passive, 422 s), 100000 (10 NPCs passive, 416 s), 100076 (10 NPCs passive, 362 s), 100150 (10 NPCs passive, 349 s), 100004 (10 NPCs passive, 344 s), 100162 (10 NPCs passive, 335 s), 100080 (10 NPCs passive, 327 s), 100249 (10 NPCs passive, 324 s), 100232 (10 NPCs passive, 296 s), 100092 (10 NPCs passive, 285 s), 100077 (10 NPCs passive, 259 s), 100158 (10 NPCs passive, 228 s), 100010 (10 NPCs passive, 228 s), 100084 (10 NPCs passive, 227 s), 100248 (10 NPCs passive, 225 s), 100090 (10 NPCs passive, 223 s)

