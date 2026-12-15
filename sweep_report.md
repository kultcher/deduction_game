# Balance sweep report

Records: 49 games, 1 failed, 0 stuck (left out of the rates). Commit(s): `87af3c7465`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 49 | 73.5% (59.7%–83.8%) | 3.90 | 0.59 | 1.71 | 2.42 | 2.0% | 0.06 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 8.82 | 5.8% | 25.0% | 3.76 | 12.5% | 11.7% | 8.2% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=49)

- The Demon's host was executed.: 36 (73.5%)
- Only two townsfolk remain and the Demon still walks among them.: 7 (14.3%)
- No good soul remains.: 6 (12.2%)
- Demon evidence on the board: 100.0% of games; good win rate 73.5% of 49
- Demon evidence reachable: 85.7% of games; good win rate 71.4% of 42
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, bot insight 1.0

**Town gifts**

_Not enough games._

**Minions**

_Not enough games._

_One demon type in every game: no demon comparison._

**Secrets**

_Not enough games._

**Night-walkers dealt (including the Demon)**

_Not enough games._

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 32 | 3.3 | 12.5% | 9.4% | 100.0% |
| surveyor | 29 | 3.5 | 6.9% | 13.8% | 96.6% |
| registrar | 27 | 2.2 | 25.9% | 3.7% | 88.9% |
| clerk | 24 | 3.0 | 8.3% | 16.7% | 95.8% |
| archivist | 24 | 2.3 | 20.8% | 8.3% | 87.5% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| dowser | 14 | 7 | 0.0% | 78.6% |
| archivist | 13 | 4 | 0.0% | 38.5% |
| confessor | 12 | 5 | 0.0% | 58.3% |
| lamplighter | 10 | 7 | 0.0% | 70.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|

## Watch list (Michael, Dec 13)

The items under "Watch in the next sweeps" in docs/balance_sweep.md, with the reference figure where there is one. Claim worth is the public record's (Evil.public_claim_value), the Warden kept apart. Records from before the watch are skipped.

### 10 NPCs, bot insight 1.0 (n=49)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 4 | 25.0% | – |
| One kill night survived | 19 | 26.3% | 36% |
| Two or more | 7 | 42.9% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 63 | 37 | 58.7% | 65% |
| Mid claim (worth 3) | 83 | 35 | 42.2% | 41% |
| Low claim (worth 2) | 40 | 11 | 27.5% | – |
| Claim worth nothing now (spent, Martyr, ...) | 265 | 32 | 12.1% | – |
| The Warden | 11 | 6 | 54.5% | 22% |
| Never claimed | 285 | 24 | 8.4% | 8% |

- Strong good claimants hanged: 2 of 58 (3.4%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.59 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 10, Minion 13, both 0, neither 6 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 31 (0.16 a day across the town; reference about 0.4). Good askers naming evil: 18 of 20 (90.0%) (reference 81%).
- Lookouts kept by the player (bot cells only): 115; saw someone 78; saw the Demon 41.
- Vouches for a claim: 0.39 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.43 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 2.
- Readings about others doubted: 0.80 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 27.41 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.14 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 14 of 34 (41.2%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=49 games, 1837 good votes)

- Yes: 742 (40.4%). Close: 224 (12.2%). Pivotal: 331 (18.0%); close and pivotal: 42 (2.3%).
- After a case about the nominee that day: 774 votes, 454 (58.7%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 717 | 166 |
| shared_execution_priority | 155 | 39 |
| town_pressure | 118 | 35 |
| player_votes_yes | 68 | 21 |
| prefers_block | 41 | 22 |
| self_nomination | 41 | 0 |
| revenant_curse | 39 | 2 |
| player_votes_no | 20 | 3 |
| trusts_nominee | 11 | 3 |
| gravedigger_wants_hanging | 6 | 1 |
| resentment | 4 | 3 |
| distrusts_nominator | 3 | 2 |
| ill_omened_cost | 1 | 0 |

## Marked watch

- Games with Marked dealt: 10; with an evil Marked claim: 2.
- (a) The real holder was never hanged: 2 of 2 games with an evil Marked claim; 9 of 10 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 0 | — | 0 | 0 | 0 |
| Minion | 0 | — | 0 | 0 | 0 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (49 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 482 | 0.36 | 2.98 | +0.39 (55) | +0.44 (87) | −0.35 (68) | 38.7% | 30.9% | 53 |
| monitor | 205 | 0.33 | 2.13 | +0.12 (19) | +0.40 (29) | −0.18 (21) | 39.6% | 39.8% | 47 |
| veteran | 99 | 0.32 | 1.60 | +0.41 (2) | +0.36 (12) | −0.17 (18) | 14.3% | 39.1% | 37 |
| gravedigger | 488 | 0.31 | 3.53 | +0.14 (25) | +0.14 (80) | −0.20 (44) | 23.8% | 24.3% | 203 |
| rumormonger | 4922 | 0.28 | 5.25 | +0.16 (1016) | +0.15 (1556) | −0.48 (209) | 39.5% | 36.9% | 1182 |
| martyr | 105 | 0.27 | 1.80 | – | – | −0.18 (30) | – | – | 28 |
| archivist | 4296 | 0.27 | 2.68 | +0.54 (164) | +0.54 (451) | −0.17 (866) | 26.7% | 32.4% | 970 |
| chronicler | 664 | 0.25 | 2.65 | +0.23 (35) | +0.27 (95) | −0.26 (64) | 26.9% | 31.1% | 295 |
| magistrate | 384 | 0.25 | 2.65 | +0.41 (33) | +0.25 (53) | −0.22 (35) | 38.4% | 34.6% | 133 |
| secret_claim | 2488 | 0.23 | 5.60 | – | – | −0.13 (473) | – | – | 693 |
| surveyor | 3693 | 0.21 | 3.52 | +0.25 (426) | +0.20 (763) | −0.17 (502) | 35.8% | 35.0% | 840 |
| confessor | 1165 | 0.21 | 1.78 | +0.14 (163) | +0.13 (461) | −0.55 (69) | 26.1% | 28.2% | 264 |
| nightwatch | 29 | 0.19 | 0.43 | +0.28 (10) | +0.34 (1) | −0.14 (1) | 90.9% | 36.0% | 0 |
| claim | 556 | 0.18 | 4.80 | – | – | −0.26 (13) | – | – | 28 |
| gift_hint | 425 | 0.17 | 0.41 | +0.06 (94) | +0.06 (127) | – | 42.5% | 38.8% | 33 |
| augur | 26 | 0.14 | 0.29 | +0.14 (1) | +0.08 (3) | −0.14 (1) | 25.0% | 33.3% | 16 |
| sighting | 37 | 0.13 | 0.94 | +0.30 (4) | +0.07 (2) | −0.12 (4) | 66.7% | 40.1% | 2 |
| trace | 1 | 0.12 | 0.12 | – | +0.12 (1) | – | 0.0% | 37.5% | 0 |
| clerk | 2635 | 0.11 | 1.65 | +0.07 (366) | +0.07 (751) | −0.19 (200) | 32.8% | 32.4% | 459 |
| seer | 251 | 0.10 | 0.47 | +0.10 (20) | +0.11 (76) | −0.08 (43) | 20.8% | 33.2% | 22 |
| psychologist | 77 | 0.07 | 0.08 | – | – | – | – | – | 0 |
| registrar | 79 | 0.06 | 0.07 | – | – | – | – | – | 0 |
| executor | 65 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 410 | 0.36 | 2.51 | +0.37 (53) | +0.41 (81) | −0.38 (56) | 39.6% | 31.1% | 40 |
| gravedigger | 357 | 0.33 | 3.53 | +0.14 (18) | +0.14 (55) | −0.22 (30) | 24.7% | 25.3% | 151 |
| monitor | 205 | 0.33 | 2.13 | +0.12 (19) | +0.40 (29) | −0.18 (21) | 39.6% | 39.8% | 47 |
| veteran | 90 | 0.32 | 1.60 | +0.38 (1) | +0.34 (10) | −0.16 (16) | 9.1% | 39.6% | 36 |
| rumormonger | 1895 | 0.27 | 4.64 | +0.17 (298) | +0.15 (481) | −0.39 (67) | 38.3% | 35.6% | 664 |
| archivist | 1831 | 0.26 | 2.68 | +0.53 (51) | +0.53 (169) | −0.16 (311) | 23.2% | 29.8% | 563 |
| chronicler | 353 | 0.25 | 2.65 | +0.22 (14) | +0.26 (47) | −0.26 (32) | 23.0% | 29.5% | 173 |
| martyr | 64 | 0.24 | 1.79 | – | – | −0.16 (17) | – | – | 19 |
| magistrate | 350 | 0.23 | 2.48 | +0.44 (30) | +0.20 (45) | −0.19 (29) | 40.0% | 32.3% | 124 |
| secret_claim | 1122 | 0.21 | 5.24 | – | – | −0.12 (179) | – | – | 401 |
| confessor | 951 | 0.21 | 1.77 | +0.14 (135) | +0.13 (367) | −0.52 (53) | 26.9% | 27.6% | 218 |
| surveyor | 1458 | 0.21 | 3.52 | +0.25 (160) | +0.17 (289) | −0.14 (147) | 35.6% | 34.1% | 463 |
| nightwatch | 29 | 0.19 | 0.43 | +0.28 (10) | +0.34 (1) | −0.14 (1) | 90.9% | 36.0% | 0 |
| gift_hint | 150 | 0.17 | 0.41 | +0.06 (27) | +0.06 (36) | – | 42.9% | 42.9% | 26 |
| claim | 249 | 0.15 | 3.41 | – | – | −0.18 (5) | – | – | 22 |
| augur | 9 | 0.14 | 0.29 | – | +0.07 (1) | – | 0.0% | 0.0% | 7 |
| sighting | 37 | 0.13 | 0.94 | +0.30 (4) | +0.07 (2) | −0.12 (4) | 66.7% | 40.1% | 2 |
| clerk | 870 | 0.12 | 1.65 | +0.08 (92) | +0.08 (213) | −0.20 (46) | 30.2% | 29.5% | 248 |
| trace | 1 | 0.12 | 0.12 | – | +0.12 (1) | – | 0.0% | 37.5% | 0 |
| seer | 195 | 0.10 | 0.44 | +0.10 (17) | +0.11 (53) | −0.08 (35) | 24.3% | 33.0% | 18 |
| psychologist | 43 | 0.06 | 0.08 | – | – | – | – | – | 0 |
| registrar | 37 | 0.06 | 0.07 | – | – | – | – | – | 0 |
| executor | 31 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 41.1% / 38.4% (671) | – | 20.4% / 18.2% (108) | – | 24.6% of 224 | 19.4% of 62 | 103 (−0.67) / 32 (+0.36) | 18 (−0.56) / 13 (+0.76) |
| archivist | 39.2% / 35.4% (120) | 0.0% / 33.2% (6) | 4.3% / 22.5% (94) | – | 30.8% of 585 | 34.7% of 334 | 43 (−0.22) / 16 (+0.19) | 21 (−0.08) / 9 (+0.21) |
| surveyor | 45.5% / 39.7% (314) | – | 12.6% / 21.1% (135) | – | 32.2% of 379 | 31.2% of 80 | 66 (−0.06) / 2 (+0.08) | 19 (−0.07) / 0 |
| secret_claim | – | – | – | – | 45.6% of 136 | 25.5% of 459 | 0 / 25 (+1.10) | 0 / 101 (+0.88) |
| confessor | 38.7% / 33.6% (173) | – | 20.7% / 24.4% (329) | – | 27.4% of 84 | 49.2% of 61 | 24 (−0.20) / 6 (+0.13) | 49 (−0.13) / 7 (+0.38) |
| clerk | 49.3% / 39.0% (142) | 5.6% / 25.6% (54) | 17.4% / 19.2% (109) | – | 9.5% of 84 | 31.1% of 45 | 81 (−0.07) / 12 (+0.19) | 33 (−0.06) / 8 (+0.27) |
| dowser | 53.5% / 35.1% (71) | – | 23.8% / 26.5% (63) | – | 24.3% of 103 | 27.2% of 114 | 6 (−0.52) / 0 | 12 (−0.07) / 1 (+1.90) |
| gravedigger | 40.0% / 40.0% (30) | – | 14.0% / 15.1% (43) | – | 27.6% of 87 | 50.0% of 12 | 18 (−0.12) / 5 (+2.96) | 11 (−0.07) / 0 |
| chronicler | 22.7% / 30.6% (44) | – | 23.5% / 26.6% (17) | – | 46.2% of 52 | 23.5% of 34 | 14 (−0.38) / 5 (+0.35) | 7 (−0.38) / 7 (+0.42) |
| magistrate | 52.0% / 34.4% (50) | 0.0% / 37.5% (2) | 17.4% / 27.4% (23) | – | 19.5% of 87 | 33.3% of 21 | 17 (−0.23) / 3 (+0.79) | 6 (−0.06) / 5 (+0.11) |
| claim | – | – | – | – | 33.3% of 9 | 22.2% of 9 | 2 (−0.07) / 153 (+0.12) | 7 (−0.08) / 47 (+0.25) |
| monitor | 39.6% / 39.8% (48) | – | – | – | 26.2% of 80 | 0.0% of 5 | 16 (−1.09) / 3 (+0.27) | 0 / 6 (+0.15) |
| seer | 29.3% / 35.3% (58) | – | 0.0% / 22.1% (12) | – | 40.7% of 86 | – | 11 (−0.17) / 6 (+0.09) | 0 / 4 (+0.11) |
| gift_hint | 48.6% / 50.3% (37) | – | 34.6% / 32.4% (26) | – | – | – | 29 (−0.33) / 0 | 32 (−0.31) / 0 |
| veteran | 9.1% / 39.6% (11) | – | – | – | 45.7% of 35 | – | 8 (−0.57) / 0 | – |
| martyr | – | – | – | – | 50.0% of 10 | – | 5 (−0.08) / 2 (+0.70) | – |
| psychologist | – | – | – | – | – | – | 32 (−0.06) / 0 | 11 (−0.07) / 0 |
| sighting | 66.7% / 40.1% (6) | – | – | – | 23.5% of 17 | – | 0 / 10 (+0.09) | 0 / 2 (+0.08) |
| registrar | – | – | – | – | – | – | 30 (−0.06) / 0 | 2 (−0.07) / 0 |
| executor | – | – | – | – | – | – | 22 (−0.06) / 0 | 9 (−0.05) / 0 |
| nightwatch | 90.9% / 36.0% (11) | – | – | – | 6.2% of 16 | – | 2 (−0.06) / 0 | – |
| augur | 0.0% / 0.0% (1) | – | – | – | – | – | 1 (−0.29) / 0 | – |
| trace | – | – | – | 0.0% / 37.5% (1) | – | – | – | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibix3+lamplighterx3+nightwatchx4+sightingx19+trace | 17 | 3.01 | 5.02 | – | – | – | – | – | 0 |
| item:alibix5+lamplighterx3+nightwatchx3+sightingx9+trace | 18 | 2.08 | 4.93 | – | – | – | – | – | 2 |
| item:alibix7+lamplighterx4+nightwatchx3+sightingx13+trace | 18 | 2.05 | 4.90 | – | – | – | – | – | 1 |
| item:alibix3+lamplighterx2+nightwatchx2+sightingx7 | 18 | 1.85 | 4.04 | – | – | – | – | – | 2 |
| core:alibix7+archivist+clerk+dowserx4+lamplighterx4+monitorx3+nightwatchx3+rumormonger+seerx4+sightingx13+trace | 18 | 1.82 | 4.35 | – | – | – | – | – | 0 |
| item:claimx2+gravediggerx2 | 27 | 1.80 | 4.31 | +0.91 (3) | – | – | 100.0% | 38.9% | 13 |
| item:alibix2+lamplighterx2+nightwatchx2+sightingx7 | 18 | 1.78 | 4.33 | – | – | – | – | – | 1 |
| item:alibix3+nightwatchx3+sightingx7+trace | 17 | 1.27 | 4.87 | +0.38 (3) | +0.11 (1) | – | 75.0% | 66.7% | 4 |
| item:alibi+coverage+lamplighterx3+nightwatchx3+sightingx3+trace | 18 | 1.26 | 3.34 | – | – | −1.14 (2) | – | – | 2 |
| item:alibix4+nightwatchx2+sightingx2+trace | 15 | 1.24 | 3.56 | – | – | −0.67 (2) | – | – | 2 |
| item:alibix2+coverage+lamplighterx3+nightwatchx4+sightingx4+trace | 16 | 1.22 | 5.06 | – | – | – | – | – | 2 |
| item:claimx2+gravedigger | 44 | 1.21 | 3.05 | +0.29 (4) | – | – | 100.0% | 27.1% | 17 |
| item:alibix4+coverage+nightwatch+refusal+sightingx7+trace | 18 | 1.19 | 2.18 | – | – | – | – | – | 2 |
| item:alibix2+coverage+nightwatchx2+sightingx3 | 27 | 1.15 | 5.67 | +0.41 (1) | – | −0.95 (7) | 100.0% | 60.0% | 0 |
| item:magistratex5 | 27 | 1.15 | 3.38 | +0.42 (1) | +0.47 (2) | −1.58 (1) | 33.3% | 33.3% | 20 |
| item:alibix5+coverage+nightwatch+refusal+sightingx8+trace | 18 | 1.15 | 1.93 | – | – | – | – | – | 4 |
| core:chronicler+claim+clerk+dowserx3+surveyor | 18 | 1.14 | 2.47 | – | +1.62 (2) | −2.47 (1) | 0.0% | 16.7% | 7 |
| item:alibix5+sightingx11+trace | 17 | 1.12 | 3.33 | – | – | – | – | – | 0 |
| item:alibix5+nightwatchx2+sighting+trace | 21 | 1.09 | 2.80 | – | – | −0.26 (3) | – | – | 3 |
| item:alibix4+nightwatchx2+sighting+trace | 21 | 1.08 | 2.71 | – | – | −0.35 (3) | – | – | 3 |
| item:alibi+nightwatchx2+sightingx4+tracex2 | 18 | 1.07 | 4.08 | +0.51 (2) | +0.90 (1) | −0.48 (2) | 66.7% | 38.9% | 2 |
| item:alibix2+lamplighter+nightwatch+sightingx3 | 18 | 1.02 | 3.57 | – | – | −0.55 (2) | – | – | 0 |
| item:alibi+nightwatchx2+sightingx3+tracex2 | 18 | 1.02 | 3.80 | +0.58 (2) | +0.59 (2) | −0.62 (2) | 50.0% | 36.7% | 2 |
| item:alibi+lamplighterx2+nightwatchx2+sightingx5 | 24 | 1.01 | 5.08 | +0.16 (1) | +0.07 (2) | −0.14 (1) | 33.3% | 20.0% | 0 |
| item:alibix4+lamplighter+nightwatch+sightingx3 | 18 | 0.99 | 2.17 | – | – | −0.56 (2) | – | – | 0 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:archivist+clerk+dowserx3+registrar+rumormonger+trace | 14 | 0.58 | 2.59 | – | – | – | – | – | 8 |
| npc:chronicler+gravedigger+magistratex2+seer+trace | 43 | 0.35 | 0.93 | – | – | – | – | – | 18 |
| npc:archivist+confessor+nightwatch+seer+sighting | 12 | 0.35 | 1.53 | – | +0.21 (2) | – | 0.0% | 0.0% | 3 |
| npc:alibi+chronicler+magistratex3+nightwatch+refusal+seer | 34 | 0.34 | 2.20 | – | +0.16 (5) | – | 0.0% | 0.0% | 14 |
| npc:archivist+magistratex2 | 16 | 0.31 | 0.93 | +0.29 (2) | +0.17 (2) | −0.19 (1) | 50.0% | 47.5% | 4 |
| player:archivist+dowser+sightingx2 | 12 | 0.29 | 1.29 | +0.09 (4) | – | – | 100.0% | 31.2% | 3 |
| npc:archivist+confessor+nightwatch+seerx2+sighting | 38 | 0.28 | 2.02 | +0.07 (1) | +0.15 (6) | −0.09 (4) | 14.3% | 25.0% | 4 |
| npc:clerk+dowserx4+executorx2+locationx2+magistratex3 | 23 | 0.27 | 1.50 | +0.06 (1) | – | −0.15 (1) | 100.0% | 100.0% | 10 |
| npc:alibi+augurx3+clerk+gravedigger+sighting | 22 | 0.21 | 1.32 | – | – | – | – | – | 7 |
| npc:chronicler+magistratex2+seer+trace | 11 | 0.20 | 0.50 | – | +0.36 (2) | −0.16 (1) | 0.0% | 16.7% | 4 |
| npc:alibi+refusal+registrar+rumormonger+sighting+trace | 11 | 0.19 | 0.51 | +0.12 (1) | – | −0.11 (2) | 100.0% | 66.7% | 3 |
| npc:archivist+registrar+rumormonger+trace | 13 | 0.19 | 0.49 | – | – | −0.15 (4) | – | – | 3 |
| npc:archivist+magistrate | 18 | 0.18 | 0.43 | +0.13 (1) | +0.10 (1) | −0.16 (1) | 50.0% | 40.0% | 7 |
| npc:dowserx3+magistrate | 16 | 0.18 | 0.66 | – | – | −0.14 (1) | – | – | 7 |
| player:contextx3+dowser+sighting+trace | 26 | 0.17 | 0.53 | – | +0.06 (11) | −0.05 (1) | 0.0% | 33.3% | 12 |
| npc:archivist+dowser | 43 | 0.17 | 1.29 | +0.09 (3) | +0.07 (12) | −0.09 (5) | 20.0% | 30.2% | 11 |
| npc:archivist+dowser+surveyor | 11 | 0.16 | 0.36 | – | +0.06 (4) | – | 0.0% | 5.0% | 3 |
| npc:chronicler+dowser+rumormonger | 10 | 0.16 | 0.24 | – | – | −0.13 (6) | – | – | 2 |
| npc:archivist+augur+coverage+executor+lamplighterx3+psychologist+rumormonger | 10 | 0.16 | 0.60 | +0.14 (1) | – | – | 100.0% | 50.0% | 2 |
| npc:dowserx4+locationx2+magistratex3 | 12 | 0.15 | 0.31 | – | – | −0.14 (1) | – | – | 4 |
| player:archivist+context+nightwatch+refusal | 23 | 0.15 | 0.26 | +0.15 (5) | – | – | 100.0% | 30.0% | 0 |
| npc:rumormonger+seer | 17 | 0.14 | 0.43 | +0.16 (1) | – | – | 100.0% | 33.3% | 8 |
| npc:confessor+dowserx2+trace | 29 | 0.14 | 0.44 | – | +0.08 (3) | −0.17 (2) | 0.0% | 21.7% | 7 |
| npc:archivist+dowserx3+magistratex2 | 21 | 0.13 | 0.42 | – | +0.18 (5) | – | 0.0% | 0.0% | 3 |
| npc:archivist+surveyor | 18 | 0.13 | 0.54 | – | +0.10 (5) | −0.17 (1) | 0.0% | 20.0% | 6 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 1 — seeds 100014 (timeout)
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 323.2 | 811.7 | 1582.2 |

Slowest seeds: 100015 (10 NPCs bot, 1582 s), 100022 (10 NPCs bot, 1262 s), 100028 (10 NPCs bot, 1008 s), 100001 (10 NPCs bot, 935 s), 100010 (10 NPCs bot, 823 s), 100032 (10 NPCs bot, 812 s), 100034 (10 NPCs bot, 769 s), 100007 (10 NPCs bot, 669 s), 100016 (10 NPCs bot, 552 s), 100039 (10 NPCs bot, 540 s), 100000 (10 NPCs bot, 517 s), 100049 (10 NPCs bot, 486 s), 100011 (10 NPCs bot, 484 s), 100013 (10 NPCs bot, 482 s), 100047 (10 NPCs bot, 478 s), 100009 (10 NPCs bot, 467 s), 100031 (10 NPCs bot, 462 s), 100035 (10 NPCs bot, 442 s), 100024 (10 NPCs bot, 413 s), 100036 (10 NPCs bot, 407 s)

