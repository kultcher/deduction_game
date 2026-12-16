# Balance sweep report

Records: 72 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `407f13311b`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 72 | 68.1% (56.6%–77.7%) | 4.18 | 0.79 | 1.89 | 2.37 | 4.2% | 0.10 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 8.22 | 12.5% | 22.6% | 3.53 | 15.7% | 14.8% | 11.9% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=72)

- The Demon's host was executed.: 49 (68.1%)
- Only two townsfolk remain and the Demon still walks among them.: 15 (20.8%)
- No good soul remains.: 8 (11.1%)
- Demon evidence on the board: 100.0% of games; good win rate 68.1% of 72
- Demon evidence reachable: 80.6% of games; good win rate 65.5% of 58
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, bot insight 1.0

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| clerk | 40 | 60.0% | 32 | 78.1% | -18.1 (-39.0 to +2.7) |
| registrar | 33 | 72.7% | 39 | 64.1% | +8.6 (-12.8 to +30.0) |
| surveyor | 35 | 65.7% | 37 | 70.3% | -4.6 (-26.1 to +17.0) |
| dowser | 30 | 66.7% | 42 | 69.0% | -2.4 (-24.3 to +19.5) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| scion | 30 | 76.7% | 42 | 61.9% | +14.8 (-6.3 to +35.9) |
| poisoner | 36 | 63.9% | 36 | 72.2% | -8.3 (-29.8 to +13.1) |
| revenant | 37 | 64.9% | 35 | 71.4% | -6.6 (-28.0 to +14.9) |
| changeling | 41 | 68.3% | 31 | 67.7% | +0.6 (-21.2 to +22.3) |

_One demon type in every game: no demon comparison._

**Secrets**

_Not enough games._

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 3 night-walkers | 32 | 65.6% | 40 | 70.0% | -4.4 (-26.1 to +17.4) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 48 | 3.6 | 6.2% | 18.8% | 100.0% |
| archivist | 43 | 3.0 | 14.0% | 11.6% | 100.0% |
| clerk | 40 | 3.2 | 12.5% | 12.5% | 95.0% |
| surveyor | 35 | 3.7 | 2.9% | 17.1% | 100.0% |
| registrar | 33 | 2.3 | 36.4% | 6.1% | 90.9% |
| dowser | 30 | 2.3 | 50.0% | 16.7% | 90.0% |
| gravedigger | 26 | 1.9 | 38.5% | 7.7% | 88.5% |
| confessor | 26 | 2.2 | 34.6% | 7.7% | 92.3% |
| medium | 21 | 2.7 | 28.6% | 4.8% | 76.2% |
| nightwatch | 20 | 1.8 | 65.0% | 5.0% | 80.0% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| gravedigger | 17 | 5 | 0.0% | 76.5% |
| confessor | 16 | 7 | 0.0% | 50.0% |
| lamplighter | 15 | 11 | 0.0% | 66.7% |
| seer | 14 | 4 | 0.0% | 50.0% |
| surveyor | 14 | 2 | 0.0% | 50.0% |
| archivist | 14 | 6 | 0.0% | 78.6% |
| rumormonger | 13 | 3 | 23.1% | 76.9% |
| nightwatch | 12 | 5 | 0.0% | 66.7% |
| psychologist | 10 | 0 | 10.0% | 50.0% |
| dowser | 10 | 5 | 0.0% | 90.0% |
| registrar | 10 | 4 | 0.0% | 60.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|

## Watch list (Michael, Dec 13)

The items under "Watch in the next sweeps" in docs/balance_sweep.md, with the reference figure where there is one. Claim worth is the public record's (Evil.public_claim_value), the Warden kept apart. Records from before the watch are skipped.

### 10 NPCs, bot insight 1.0 (n=72)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 10 | 10.0% | – |
| One kill night survived | 27 | 40.7% | 36% |
| Two or more | 10 | 30.0% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 95 | 60 | 63.2% | 65% |
| Mid claim (worth 3) | 144 | 56 | 38.9% | 41% |
| Low claim (worth 2) | 60 | 17 | 28.3% | – |
| Claim worth nothing now (spent, Martyr, ...) | 405 | 51 | 12.6% | – |
| The Warden | 23 | 10 | 43.5% | 22% |
| Never claimed | 374 | 27 | 7.2% | 8% |

- Strong good claimants hanged: 11 of 94 (11.7%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.79 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 20, Minion 24, both 0, neither 13 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 91 (0.30 a day across the town; reference about 0.4). Good askers naming evil: 55 of 67 (82.1%) (reference 81%).
- Lookouts kept by the player (bot cells only): 185; saw someone 133; saw the Demon 66.
- Vouches for a claim: 0.39 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.25 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 2.
- Readings about others doubted: 0.67 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 27.68 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.04 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 27 of 49 (55.1%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=72 games, 2440 good votes)

- Yes: 1187 (48.6%). Close: 198 (8.1%). Pivotal: 409 (16.8%); close and pivotal: 41 (1.7%).
- After a case about the nominee that day: 1035 votes, 731 (70.6%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 1116 | 198 |
| town_pressure | 174 | 40 |
| shared_execution_priority | 173 | 27 |
| prefers_block | 83 | 40 |
| player_votes_yes | 72 | 14 |
| self_nomination | 27 | 2 |
| player_votes_no | 19 | 5 |
| gravedigger_wants_hanging | 11 | 1 |
| revenant_curse | 9 | 3 |
| trusts_nominee | 4 | 3 |
| ill_omened_cost | 2 | 1 |
| resentment | 1 | 1 |

## Marked watch

- Games with Marked dealt: 20; with an evil Marked claim: 2.
- (a) The real holder was never hanged: 2 of 2 games with an evil Marked claim; 18 of 20 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 0 | — | 0 | 0 | 0 |
| Minion | 0 | — | 0 | 0 | 0 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (72 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 1483 | 0.58 | 3.97 | +0.68 (248) | +0.41 (279) | −0.43 (148) | 47.1% | 32.4% | 218 |
| veteran | 82 | 0.36 | 1.06 | +0.53 (4) | +0.74 (5) | −0.22 (11) | 44.4% | 61.5% | 43 |
| gravedigger | 1507 | 0.34 | 4.18 | +0.15 (100) | +0.14 (250) | −0.27 (137) | 28.6% | 28.3% | 579 |
| chronicler | 759 | 0.33 | 3.34 | +0.27 (60) | +0.32 (87) | −0.18 (64) | 40.8% | 36.5% | 335 |
| rumormonger | 8205 | 0.31 | 5.13 | +0.18 (1595) | +0.17 (2593) | −0.49 (395) | 38.1% | 35.7% | 1890 |
| monitor | 331 | 0.31 | 2.64 | +0.29 (34) | +0.28 (55) | −0.10 (31) | 38.2% | 32.4% | 59 |
| archivist | 7773 | 0.31 | 3.22 | +0.65 (370) | +0.63 (678) | −0.20 (1478) | 35.3% | 34.3% | 1971 |
| augur | 127 | 0.25 | 1.63 | +0.24 (15) | +0.22 (14) | −0.09 (4) | 51.7% | 38.7% | 64 |
| magistrate | 569 | 0.25 | 2.09 | +0.16 (40) | +0.13 (82) | −0.18 (51) | 32.8% | 29.7% | 220 |
| sighting | 53 | 0.25 | 3.15 | +0.14 (4) | +0.08 (2) | −0.22 (7) | 66.7% | 33.3% | 0 |
| secret_claim | 2614 | 0.25 | 5.63 | – | – | −0.13 (550) | – | – | 733 |
| martyr | 455 | 0.23 | 2.41 | – | – | −0.16 (83) | – | – | 157 |
| confessor | 1823 | 0.23 | 2.40 | +0.16 (243) | +0.15 (504) | −0.31 (132) | 32.5% | 31.3% | 457 |
| surveyor | 5567 | 0.20 | 2.70 | +0.23 (556) | +0.19 (1144) | −0.18 (732) | 32.7% | 33.8% | 1350 |
| nightwatch | 46 | 0.18 | 0.54 | +0.32 (10) | +0.33 (3) | −0.13 (5) | 76.9% | 36.2% | 1 |
| claim | 1130 | 0.17 | 4.90 | – | – | −0.16 (52) | – | – | 144 |
| psychologist | 277 | 0.16 | 1.23 | +0.26 (14) | +0.27 (16) | −0.12 (18) | 46.7% | 48.7% | 81 |
| clerk | 4336 | 0.12 | 1.34 | +0.08 (745) | +0.08 (1344) | −0.24 (200) | 35.7% | 33.0% | 768 |
| executor | 160 | 0.12 | 1.00 | – | – | – | – | – | 20 |
| gift_hint | 1115 | 0.12 | 0.41 | +0.06 (181) | +0.06 (474) | – | 27.6% | 26.2% | 267 |
| seer | 487 | 0.12 | 0.92 | +0.08 (46) | +0.10 (145) | −0.10 (90) | 24.1% | 32.7% | 21 |
| refusal | 9 | 0.11 | 0.18 | – | – | – | – | – | 0 |
| sexton | 7 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| registrar | 122 | 0.08 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 972 | 0.56 | 3.97 | +0.66 (133) | +0.46 (180) | −0.36 (115) | 42.5% | 30.5% | 146 |
| chronicler | 458 | 0.37 | 3.34 | +0.33 (25) | +0.35 (51) | −0.18 (34) | 32.9% | 31.4% | 224 |
| veteran | 82 | 0.36 | 1.06 | +0.53 (4) | +0.74 (5) | −0.22 (11) | 44.4% | 61.5% | 43 |
| gravedigger | 1064 | 0.36 | 4.18 | +0.15 (55) | +0.15 (172) | −0.28 (95) | 24.2% | 23.9% | 425 |
| rumormonger | 3138 | 0.33 | 5.03 | +0.19 (504) | +0.18 (823) | −0.42 (143) | 38.0% | 35.4% | 1001 |
| monitor | 318 | 0.31 | 2.64 | +0.29 (34) | +0.28 (55) | −0.10 (31) | 38.2% | 32.4% | 58 |
| archivist | 3020 | 0.30 | 3.22 | +0.62 (100) | +0.61 (225) | −0.19 (469) | 30.8% | 32.8% | 1076 |
| magistrate | 394 | 0.26 | 2.09 | +0.18 (34) | +0.13 (68) | −0.20 (30) | 33.3% | 29.0% | 146 |
| augur | 76 | 0.25 | 1.44 | +0.27 (7) | +0.20 (8) | −0.10 (3) | 46.7% | 40.9% | 42 |
| sighting | 53 | 0.25 | 3.15 | +0.14 (4) | +0.08 (2) | −0.22 (7) | 66.7% | 33.3% | 0 |
| secret_claim | 1405 | 0.24 | 5.53 | – | – | −0.13 (260) | – | – | 481 |
| confessor | 1327 | 0.23 | 2.40 | +0.16 (173) | +0.16 (375) | −0.34 (102) | 31.6% | 32.0% | 342 |
| martyr | 240 | 0.21 | 1.83 | – | – | −0.15 (34) | – | – | 98 |
| surveyor | 2261 | 0.21 | 2.70 | +0.22 (199) | +0.18 (450) | −0.21 (259) | 30.7% | 33.1% | 710 |
| nightwatch | 46 | 0.18 | 0.54 | +0.32 (10) | +0.33 (3) | −0.13 (5) | 76.9% | 36.2% | 1 |
| claim | 526 | 0.18 | 4.90 | – | – | −0.17 (26) | – | – | 107 |
| psychologist | 192 | 0.18 | 1.23 | +0.33 (10) | +0.31 (11) | −0.12 (16) | 47.6% | 44.3% | 67 |
| clerk | 1473 | 0.13 | 1.34 | +0.08 (183) | +0.09 (383) | −0.24 (72) | 32.3% | 31.6% | 392 |
| executor | 86 | 0.12 | 1.00 | – | – | – | – | – | 12 |
| gift_hint | 437 | 0.12 | 0.41 | +0.06 (61) | +0.06 (154) | – | 28.4% | 26.8% | 153 |
| seer | 457 | 0.12 | 0.92 | +0.09 (43) | +0.10 (136) | −0.10 (89) | 24.0% | 33.1% | 15 |
| refusal | 9 | 0.11 | 0.18 | – | – | – | – | – | 0 |
| sexton | 4 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| registrar | 60 | 0.08 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 41.3% / 37.8% (1119) | – | 20.2% / 22.5% (208) | – | 25.1% of 363 | 31.5% of 165 | 170 (−0.92) / 45 (+0.39) | 40 (−0.32) / 27 (+1.80) |
| archivist | 46.3% / 36.1% (216) | 0.0% / 38.3% (11) | 0.0% / 24.9% (98) | – | 30.6% of 953 | 32.8% of 445 | 89 (−0.15) / 20 (+0.42) | 23 (−0.09) / 22 (+0.33) |
| surveyor | 39.4% / 37.5% (419) | – | 14.8% / 24.9% (230) | – | 35.5% of 550 | 39.8% of 161 | 124 (−0.07) / 3 (+0.12) | 61 (−0.07) / 3 (+0.07) |
| clerk | 38.6% / 34.1% (404) | 0.0% / 32.4% (25) | 19.7% / 24.0% (137) | – | 18.8% of 176 | 39.1% of 69 | 183 (−0.08) / 18 (+0.22) | 44 (−0.08) / 8 (+0.40) |
| secret_claim | – | – | – | – | 40.3% of 206 | 31.7% of 558 | 0 / 51 (+0.65) | 0 / 109 (+1.19) |
| confessor | 41.2% / 37.2% (255) | – | 23.2% / 27.5% (293) | – | 32.7% of 199 | 35.9% of 103 | 44 (−0.13) / 23 (+0.30) | 56 (−0.14) / 12 (+0.77) |
| gravedigger | 35.8% / 35.8% (67) | – | 19.4% / 18.9% (160) | – | 26.2% of 210 | 42.6% of 94 | 44 (−0.10) / 5 (+4.05) | 32 (−0.15) / 27 (+1.50) |
| dowser | 53.7% / 34.2% (203) | 0.0% / 36.7% (22) | 27.3% / 20.5% (88) | – | 19.0% of 269 | 19.2% of 125 | 7 (−0.07) / 0 | 14 (−0.07) / 6 (+1.01) |
| claim | – | – | – | – | 41.5% of 41 | 36.0% of 25 | 8 (−0.08) / 244 (+0.17) | 11 (−0.08) / 90 (+0.29) |
| chronicler | 39.3% / 33.3% (56) | – | 15.0% / 26.0% (20) | – | 28.6% of 70 | 35.0% of 40 | 27 (−0.52) / 4 (+0.27) | 8 (−0.31) / 9 (+0.90) |
| seer | 27.9% / 35.8% (140) | 66.7% / 34.7% (6) | 0.0% / 21.3% (33) | – | 42.2% of 173 | 30.6% of 36 | 10 (−0.20) / 12 (+0.70) | 0 / 11 (+0.12) |
| gift_hint | 41.0% / 39.7% (39) | – | 25.6% / 24.0% (176) | – | – | – | 18 (−0.41) / 0 | 51 (−0.41) / 0 |
| magistrate | 37.5% / 31.9% (72) | 40.0% / 50.0% (5) | 20.0% / 16.7% (25) | – | 26.1% of 111 | 0.0% of 5 | 25 (−0.23) / 3 (+0.14) | 1 (−0.06) / 0 |
| monitor | 44.1% / 33.1% (68) | 15.4% / 33.0% (13) | 25.0% / 25.4% (8) | – | 26.2% of 103 | 14.3% of 14 | 20 (−1.43) / 13 (+0.35) | 3 (−0.41) / 7 (+0.35) |
| martyr | – | – | – | – | 30.6% of 111 | – | 7 (−0.08) / 24 (+0.56) | – |
| psychologist | 55.6% / 45.2% (18) | – | 0.0% / 38.9% (3) | – | 21.9% of 32 | 56.2% of 16 | 18 (−0.15) / 0 | 38 (−0.11) / 0 |
| executor | – | – | – | – | – | – | 50 (−0.08) / 0 | 24 (−0.08) / 0 |
| veteran | 44.4% / 61.5% (9) | – | – | – | 45.8% of 24 | – | 6 (−0.63) / 0 | – |
| augur | 37.5% / 32.3% (8) | – | 57.1% / 50.7% (7) | – | 33.3% of 3 | 33.3% of 6 | 2 (−0.15) / 2 (+0.19) | 4 (−0.91) / 2 (+0.13) |
| registrar | – | – | – | – | – | – | 49 (−0.08) / 0 | 11 (−0.08) / 0 |
| sighting | 66.7% / 33.3% (6) | – | – | – | 23.1% of 13 | 23.5% of 17 | 0 / 11 (+0.10) | 0 / 6 (+0.84) |
| nightwatch | 76.9% / 36.2% (13) | – | – | – | 19.2% of 26 | – | 5 (−0.06) / 1 (+0.43) | – |
| refusal | – | – | – | – | – | – | 0 / 1 (+0.18) | 0 / 8 (+0.11) |
| sexton | – | – | – | – | – | – | 4 (−0.08) / 0 | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibix5+lamplighterx3+nightwatchx3+sightingx6+warden | 18 | 1.90 | 2.88 | – | – | – | – | – | 0 |
| item:alibix5+lamplighterx3+nightwatchx3+sightingx5 | 17 | 1.76 | 3.03 | – | – | – | – | – | 0 |
| item:alibix4+nightwatchx2+sightingx6 | 18 | 1.74 | 3.48 | – | – | – | – | – | 2 |
| item:alibix7+nightwatchx2+sightingx11+trace | 18 | 1.73 | 4.13 | – | – | – | – | – | 2 |
| item:alibix4+nightwatchx5+refusalx2+sightingx8+warden | 18 | 1.55 | 6.10 | – | – | −2.40 (2) | – | – | 4 |
| core:chronicler+dowserx2+rumormonger | 18 | 1.54 | 4.04 | +1.70 (3) | +2.07 (2) | −1.49 (2) | 60.0% | 56.0% | 5 |
| item:alibi+lamplighterx2+nightwatchx2+refusal+sightingx5+trace | 36 | 1.51 | 4.09 | – | – | −1.62 (3) | – | – | 4 |
| item:alibix8+nightwatchx2+sightingx10+trace | 17 | 1.44 | 3.05 | – | – | – | – | – | 1 |
| core:alibix2+archivist+dowserx2+psychologist+registrarx2+rumormonger+secret_claim+sightingx4+surveyor | 18 | 1.42 | 2.43 | +1.45 (2) | +0.07 (1) | – | 66.7% | 50.0% | 2 |
| item:alibix4+lamplighter+nightwatchx2+sightingx4 | 18 | 1.40 | 5.05 | – | – | −1.54 (2) | – | – | 2 |
| item:alibix4+coverage+lamplighterx2+nightwatchx3+sightingx4 | 18 | 1.36 | 2.99 | – | – | −1.10 (2) | – | – | 4 |
| item:alibix7+nightwatchx2+sightingx6+trace | 17 | 1.35 | 3.04 | – | – | – | – | – | 0 |
| item:alibix2+lamplighterx2+nightwatchx2+sightingx4 | 27 | 1.22 | 5.41 | +0.57 (1) | +0.06 (1) | −1.04 (1) | 50.0% | 12.5% | 2 |
| item:alibi+lamplighterx3+nightwatch+refusal+sightingx4+trace | 33 | 1.14 | 2.43 | – | +0.06 (1) | −1.18 (2) | 0.0% | 0.0% | 4 |
| core:archivist+dowserx2+psychologist+rumormonger+secret_claim | 27 | 1.11 | 2.86 | +0.83 (6) | +0.86 (3) | – | 66.7% | 66.7% | 6 |
| core:magistrate+psychologistx3+registrarx4+rumormonger+seerx2 | 17 | 1.09 | 3.70 | – | +0.48 (2) | – | 0.0% | 0.0% | 6 |
| core:confessor+dowserx2+rumormonger+surveyor | 15 | 1.08 | 2.84 | +0.95 (3) | +2.54 (2) | – | 60.0% | 52.0% | 2 |
| item:alibi+sightingx6 | 27 | 1.07 | 4.14 | – | – | −0.48 (3) | – | – | 6 |
| item:alibix6+nightwatchx2+sightingx7+tracex2 | 15 | 1.07 | 3.58 | – | – | −0.99 (2) | – | – | 6 |
| core:archivist+dowserx3+executorx2+gravediggerx2+magistratex3 | 17 | 1.06 | 2.25 | – | – | – | – | – | 7 |
| item:alibix2+lamplighterx2+nightwatchx2+sightingx3 | 27 | 1.04 | 3.56 | – | – | −0.49 (3) | – | – | 3 |
| item:alibix3+lamplighterx3+nightwatch+refusal+sightingx4+trace | 18 | 1.03 | 2.37 | – | – | −1.37 (1) | – | – | 3 |
| item:alibi+lamplighterx3+nightwatch+refusal+sightingx5+trace | 18 | 1.03 | 2.29 | – | – | −1.39 (1) | – | – | 3 |
| item:alibix2+lamplighter+nightwatchx2+sightingx2 | 26 | 1.02 | 5.27 | – | – | −1.01 (3) | – | – | 3 |
| item:alibix4+lamplighterx2+nightwatchx2+sightingx5 | 17 | 1.02 | 4.10 | – | – | – | – | – | 0 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:archivist+registrar+surveyor | 15 | 0.33 | 1.09 | – | – | – | – | – | 0 |
| npc:clerk+rumormonger+trace | 10 | 0.32 | 1.88 | – | – | −0.09 (1) | – | – | 5 |
| npc:gravedigger+registrar+seer | 22 | 0.30 | 1.09 | – | +0.42 (4) | −0.18 (3) | 0.0% | 41.7% | 8 |
| npc:archivist+dowser+gravedigger+trace | 10 | 0.27 | 0.69 | – | – | – | – | – | 3 |
| npc:dowser+magistrate+nightwatch | 26 | 0.26 | 0.83 | +0.33 (1) | +0.09 (1) | – | 50.0% | 25.0% | 13 |
| npc:clerk+gravedigger+rumormonger+seer | 10 | 0.25 | 0.81 | +0.09 (2) | – | – | 100.0% | 75.0% | 4 |
| npc:dowser+rumormonger | 30 | 0.24 | 0.85 | +0.39 (8) | – | – | 100.0% | 47.5% | 4 |
| npc:dowser+rumormonger+sighting | 34 | 0.24 | 0.92 | – | – | −0.14 (16) | – | – | 0 |
| npc:archivist+confessorx2+magistratex3 | 17 | 0.22 | 0.94 | – | +0.13 (4) | – | 0.0% | 0.0% | 4 |
| npc:augur+clerk+dowser+trace | 24 | 0.21 | 0.83 | +0.15 (7) | +0.15 (2) | – | 77.8% | 40.0% | 3 |
| npc:clerk+gravedigger+monitorx3+seerx2+trace | 11 | 0.21 | 0.44 | – | +0.11 (1) | – | 0.0% | 0.0% | 4 |
| npc:archivist+claimx3+clerk+confessor+dowser+rumormonger+seer+tracex2 | 39 | 0.21 | 0.55 | – | +0.28 (5) | −0.18 (4) | 0.0% | 46.7% | 3 |
| npc:archivist+claimx2+clerk+confessor+dowser+rumormonger+seer+tracex2 | 37 | 0.20 | 0.61 | – | +0.13 (5) | −0.34 (3) | 0.0% | 36.7% | 8 |
| npc:clerk+confessor+dowser+gravediggerx2+seer | 12 | 0.19 | 0.56 | – | – | – | – | – | 4 |
| npc:confessorx2+nightwatch+refusal+registrar+seer+sighting+trace | 14 | 0.19 | 0.41 | +0.13 (2) | +0.27 (3) | – | 40.0% | 25.0% | 1 |
| npc:archivist+clerk+confessor+lamplighterx3+sighting | 11 | 0.18 | 0.59 | +0.12 (2) | – | – | 100.0% | 50.0% | 4 |
| npc:archivist+confessorx4+rumormonger | 10 | 0.17 | 0.51 | – | +0.07 (2) | – | 0.0% | 0.0% | 2 |
| npc:clerk+gravediggerx2+rumormonger+seerx3+trace | 14 | 0.17 | 0.39 | +0.17 (2) | – | −0.07 (1) | 100.0% | 100.0% | 7 |
| npc:archivist+claim+clerk+confessor+dowser+rumormonger+seer+tracex2 | 21 | 0.17 | 0.34 | +0.11 (2) | +0.09 (3) | – | 40.0% | 40.0% | 2 |
| npc:archivist+clerk+rumormonger+trace | 21 | 0.17 | 0.40 | – | +0.11 (1) | −0.16 (8) | 0.0% | 40.0% | 0 |
| npc:clerk+confessor+dowserx2 | 24 | 0.17 | 0.37 | – | +0.10 (6) | – | 0.0% | 23.3% | 0 |
| npc:archivist+magistratex2 | 12 | 0.17 | 0.59 | +0.13 (1) | – | −0.52 (2) | 100.0% | 100.0% | 8 |
| npc:archivist+gravedigger+seerx2+trace | 19 | 0.16 | 0.55 | – | – | – | – | – | 5 |
| npc:alibi+clerk+dowser+nightwatch+refusal+seerx2+sighting | 47 | 0.16 | 0.65 | – | +0.06 (3) | – | 0.0% | 0.0% | 7 |
| player:contextx5+dowser+location+registrar+trace | 13 | 0.16 | 0.40 | – | – | – | – | – | 5 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: 10 NPCs, bot insight 1.0: 66 (first 100007, 100008, 100009, 100010, 100011, 100012, 100013, 100014, 100015, 100016)
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 352.7 | 722.9 | 1286.9 |

Slowest seeds: 100132 (10 NPCs bot, 1287 s), 100001 (10 NPCs bot, 1187 s), 100021 (10 NPCs bot, 981 s), 100004 (10 NPCs bot, 930 s), 100133 (10 NPCs bot, 845 s), 100114 (10 NPCs bot, 826 s), 100078 (10 NPCs bot, 752 s), 100076 (10 NPCs bot, 742 s), 100100 (10 NPCs bot, 723 s), 100002 (10 NPCs bot, 671 s), 100115 (10 NPCs bot, 644 s), 100042 (10 NPCs bot, 627 s), 100080 (10 NPCs bot, 592 s), 100039 (10 NPCs bot, 584 s), 100104 (10 NPCs bot, 583 s), 100095 (10 NPCs bot, 570 s), 100022 (10 NPCs bot, 562 s), 100136 (10 NPCs bot, 550 s), 100066 (10 NPCs bot, 538 s), 100117 (10 NPCs bot, 524 s)

