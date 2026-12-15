# Balance sweep report

Records: 50 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `ae1c80d22f`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 50 | 54.0% (40.4%–67.0%) | 4.38 | 0.90 | 1.70 | 2.60 | 2.0% | 0.18 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 7.64 | 12.0% | 20.2% | 3.18 | 17.6% | 17.5% | 12.6% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=50)

- The Demon's host was executed.: 27 (54.0%)
- Only two townsfolk remain and the Demon still walks among them.: 16 (32.0%)
- No good soul remains.: 7 (14.0%)
- Demon evidence on the board: 100.0% of games; good win rate 54.0% of 50
- Demon evidence reachable: 78.0% of games; good win rate 51.3% of 39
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
| surveyor | 30 | 3.6 | 6.7% | 13.3% | 100.0% |
| registrar | 27 | 2.6 | 22.2% | 14.8% | 92.6% |
| archivist | 25 | 3.3 | 16.0% | 12.0% | 96.0% |
| clerk | 24 | 3.2 | 12.5% | 20.8% | 91.7% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| dowser | 14 | 7 | 0.0% | 57.1% |
| archivist | 13 | 4 | 0.0% | 38.5% |
| confessor | 12 | 5 | 0.0% | 66.7% |
| registrar | 11 | 5 | 0.0% | 54.5% |
| seer | 10 | 2 | 0.0% | 50.0% |
| lamplighter | 10 | 7 | 0.0% | 50.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|

## Watch list (Michael, Dec 13)

The items under "Watch in the next sweeps" in docs/balance_sweep.md, with the reference figure where there is one. Claim worth is the public record's (Evil.public_claim_value), the Warden kept apart. Records from before the watch are skipped.

### 10 NPCs, bot insight 1.0 (n=50)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 2 | 0.0% | – |
| One kill night survived | 12 | 25.0% | 36% |
| Two or more | 4 | 50.0% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 56 | 40 | 71.4% | 65% |
| Mid claim (worth 3) | 90 | 41 | 45.6% | 41% |
| Low claim (worth 2) | 54 | 18 | 33.3% | – |
| Claim worth nothing now (spent, Martyr, ...) | 314 | 46 | 14.6% | – |
| The Warden | 8 | 4 | 50.0% | 22% |
| Never claimed | 306 | 25 | 8.2% | 8% |

- Strong good claimants hanged: 5 of 56 (8.9%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.90 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 20, Minion 17, both 0, neither 8 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 37 (0.17 a day across the town; reference about 0.4). Good askers naming evil: 22 of 26 (84.6%) (reference 81%).
- Lookouts kept by the player (bot cells only): 140; saw someone 98; saw the Demon 50.
- Vouches for a claim: 0.28 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.42 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 9.
- Readings about others doubted: 0.58 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 27.94 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.04 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 15 of 35 (42.9%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=50 games, 1433 good votes)

- Yes: 666 (46.5%). Close: 192 (13.4%). Pivotal: 297 (20.7%); close and pivotal: 45 (3.1%).
- After a case about the nominee that day: 680 votes, 389 (57.2%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 644 | 158 |
| shared_execution_priority | 114 | 24 |
| town_pressure | 95 | 18 |
| player_votes_yes | 61 | 17 |
| revenant_curse | 40 | 14 |
| prefers_block | 32 | 14 |
| player_votes_no | 15 | 2 |
| self_nomination | 12 | 0 |
| trusts_nominee | 7 | 3 |
| gravedigger_wants_hanging | 5 | 2 |
| resentment | 5 | 1 |
| ill_omened_cost | 2 | 0 |

## Marked watch

- Games with Marked dealt: 10; with an evil Marked claim: 3.
- (a) The real holder was never hanged: 3 of 3 games with an evil Marked claim; 9 of 10 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 0 | — | 0 | 0 | 0 |
| Minion | 0 | — | 0 | 0 | 0 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (50 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| refusal | 1 | 0.56 | 0.56 | – | – | – | – | – | 0 |
| dowser | 551 | 0.34 | 2.98 | +0.38 (54) | +0.39 (103) | −0.36 (67) | 34.4% | 28.6% | 102 |
| gravedigger | 478 | 0.31 | 3.54 | +0.16 (52) | +0.17 (87) | −0.24 (18) | 37.4% | 37.4% | 206 |
| archivist | 4643 | 0.29 | 2.71 | +0.58 (247) | +0.61 (395) | −0.19 (933) | 38.5% | 36.7% | 1184 |
| monitor | 170 | 0.27 | 2.13 | +0.17 (16) | +0.36 (19) | −0.13 (21) | 45.7% | 44.4% | 39 |
| martyr | 255 | 0.25 | 1.79 | – | – | −0.17 (51) | – | – | 94 |
| secret_claim | 1763 | 0.25 | 5.57 | – | – | −0.14 (344) | – | – | 553 |
| chronicler | 676 | 0.25 | 2.06 | +0.28 (54) | +0.30 (90) | −0.21 (50) | 37.5% | 35.6% | 303 |
| magistrate | 552 | 0.23 | 2.82 | +0.56 (30) | +0.25 (54) | −0.19 (66) | 35.7% | 30.3% | 228 |
| rumormonger | 5014 | 0.23 | 4.61 | +0.14 (1003) | +0.13 (1495) | −0.40 (252) | 40.2% | 37.7% | 1265 |
| veteran | 18 | 0.20 | 0.62 | +0.46 (2) | – | −0.11 (1) | 100.0% | 100.0% | 15 |
| confessor | 1270 | 0.20 | 1.78 | +0.16 (174) | +0.14 (451) | −0.55 (109) | 27.8% | 31.4% | 283 |
| surveyor | 3985 | 0.20 | 3.54 | +0.26 (481) | +0.18 (782) | −0.16 (559) | 38.1% | 37.0% | 980 |
| nightwatch | 29 | 0.19 | 0.43 | +0.28 (10) | +0.34 (1) | −0.14 (1) | 90.9% | 36.0% | 0 |
| augur | 42 | 0.15 | 0.37 | +0.11 (5) | – | −0.15 (2) | 100.0% | 52.0% | 21 |
| psychologist | 185 | 0.15 | 1.37 | +0.34 (6) | +0.49 (10) | −0.23 (10) | 37.5% | 29.4% | 34 |
| claim | 558 | 0.15 | 4.61 | – | – | −0.23 (9) | – | – | 25 |
| sighting | 59 | 0.15 | 1.12 | +0.23 (6) | +0.25 (2) | −0.11 (9) | 75.0% | 41.1% | 4 |
| clerk | 2458 | 0.11 | 1.65 | +0.07 (342) | +0.07 (674) | −0.19 (192) | 33.7% | 33.6% | 455 |
| gift_hint | 226 | 0.11 | 0.41 | +0.05 (40) | +0.06 (105) | – | 27.6% | 26.4% | 45 |
| seer | 289 | 0.10 | 0.47 | +0.08 (22) | +0.10 (89) | −0.09 (55) | 19.8% | 34.8% | 21 |
| trace | 8 | 0.10 | 0.21 | +0.06 (5) | +0.16 (3) | – | 62.5% | 37.5% | 0 |
| registrar | 82 | 0.06 | 0.07 | – | – | – | – | – | 0 |
| executor | 35 | 0.06 | 0.07 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| refusal | 1 | 0.56 | 0.56 | – | – | – | – | – | 0 |
| dowser | 427 | 0.37 | 2.57 | +0.37 (44) | +0.40 (88) | −0.41 (52) | 33.3% | 28.6% | 69 |
| gravedigger | 367 | 0.33 | 3.54 | +0.17 (29) | +0.17 (57) | −0.24 (18) | 33.7% | 33.7% | 163 |
| archivist | 1920 | 0.28 | 2.63 | +0.55 (73) | +0.58 (149) | −0.18 (351) | 32.9% | 36.1% | 624 |
| chronicler | 350 | 0.27 | 2.06 | +0.36 (21) | +0.40 (34) | −0.22 (24) | 38.2% | 32.8% | 176 |
| monitor | 170 | 0.27 | 2.13 | +0.17 (16) | +0.36 (19) | −0.13 (21) | 45.7% | 44.4% | 39 |
| martyr | 166 | 0.25 | 1.79 | – | – | −0.17 (27) | – | – | 72 |
| magistrate | 454 | 0.24 | 2.62 | +0.59 (25) | +0.22 (49) | −0.21 (51) | 33.8% | 29.7% | 196 |
| rumormonger | 1922 | 0.23 | 3.72 | +0.14 (302) | +0.13 (474) | −0.35 (84) | 38.9% | 36.9% | 682 |
| secret_claim | 830 | 0.21 | 5.24 | – | – | −0.12 (143) | – | – | 319 |
| surveyor | 1533 | 0.20 | 3.13 | +0.25 (156) | +0.17 (293) | −0.17 (189) | 34.7% | 36.6% | 507 |
| veteran | 18 | 0.20 | 0.62 | +0.46 (2) | – | −0.11 (1) | 100.0% | 100.0% | 15 |
| confessor | 905 | 0.20 | 1.78 | +0.15 (117) | +0.14 (337) | −0.61 (69) | 25.8% | 30.4% | 201 |
| nightwatch | 29 | 0.19 | 0.43 | +0.28 (10) | +0.34 (1) | −0.14 (1) | 90.9% | 36.0% | 0 |
| augur | 33 | 0.16 | 0.37 | +0.12 (4) | – | −0.15 (2) | 100.0% | 52.5% | 16 |
| psychologist | 120 | 0.15 | 1.21 | +0.34 (6) | +0.41 (8) | −0.21 (6) | 42.9% | 27.1% | 26 |
| sighting | 56 | 0.15 | 1.12 | +0.26 (5) | +0.25 (2) | −0.11 (9) | 71.4% | 41.6% | 4 |
| claim | 246 | 0.14 | 3.33 | – | – | −0.17 (4) | – | – | 18 |
| clerk | 792 | 0.12 | 1.65 | +0.08 (90) | +0.07 (200) | −0.20 (52) | 31.0% | 32.1% | 221 |
| gift_hint | 80 | 0.11 | 0.41 | +0.05 (16) | +0.06 (30) | – | 34.8% | 33.5% | 18 |
| seer | 205 | 0.10 | 0.46 | +0.08 (20) | +0.09 (59) | −0.10 (37) | 25.3% | 34.3% | 17 |
| trace | 8 | 0.10 | 0.21 | +0.06 (5) | +0.16 (3) | – | 62.5% | 37.5% | 0 |
| registrar | 40 | 0.06 | 0.07 | – | – | – | – | – | 0 |
| executor | 16 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 41.2% / 39.4% (650) | – | 27.0% / 23.9% (126) | – | 29.0% of 224 | 25.7% of 74 | 101 (−0.60) / 29 (+0.40) | 16 (−0.31) / 20 (+0.66) |
| archivist | 52.5% / 42.7% (139) | 0.0% / 33.2% (6) | 0.0% / 24.3% (77) | – | 35.4% of 641 | 34.3% of 318 | 39 (−0.13) / 13 (+0.22) | 8 (−0.07) / 14 (+0.22) |
| surveyor | 43.0% / 39.6% (328) | – | 12.4% / 28.6% (121) | – | 34.8% of 402 | 51.6% of 95 | 60 (−0.06) / 3 (+0.07) | 17 (−0.06) / 0 |
| confessor | 46.9% / 41.7% (128) | – | 17.5% / 25.9% (326) | – | 23.5% of 102 | 69.2% of 65 | 17 (−0.13) / 8 (+0.14) | 55 (−0.12) / 3 (+0.35) |
| secret_claim | – | – | – | – | 59.4% of 32 | 32.2% of 385 | 0 / 8 (+0.58) | 0 / 86 (+0.96) |
| clerk | 52.3% / 41.8% (128) | 13.5% / 33.9% (52) | 14.5% / 19.9% (110) | – | 4.8% of 62 | 42.9% of 49 | 64 (−0.06) / 11 (+0.19) | 36 (−0.06) / 8 (+0.24) |
| magistrate | 71.4% / 27.1% (21) | 28.6% / 46.4% (7) | 17.4% / 28.4% (46) | – | 17.5% of 103 | 50.0% of 58 | 8 (−0.07) / 0 | 6 (−0.07) / 2 (+0.07) |
| dowser | 42.0% / 29.3% (69) | – | 23.8% / 27.8% (63) | – | 16.5% of 91 | 31.1% of 119 | 3 (−0.07) / 0 | 12 (−0.07) / 1 (+1.90) |
| gravedigger | 49.0% / 49.0% (49) | – | 13.5% / 13.5% (37) | – | 27.1% of 59 | 9.1% of 22 | 18 (−0.12) / 5 (+2.97) | 14 (−0.07) / 0 |
| chronicler | 40.0% / 34.8% (40) | – | 33.3% / 27.7% (15) | – | 27.1% of 48 | 31.4% of 35 | 10 (−0.31) / 9 (+0.37) | 13 (−0.29) / 4 (+0.42) |
| claim | – | – | – | – | 50.0% of 6 | 20.0% of 5 | 2 (−0.07) / 155 (+0.13) | 8 (−0.07) / 52 (+0.17) |
| seer | 29.9% / 36.8% (67) | – | 0.0% / 20.2% (12) | – | 41.1% of 90 | – | 11 (−0.18) / 7 (+0.16) | 0 / 1 (+0.08) |
| monitor | 45.7% / 44.4% (35) | – | – | – | 29.6% of 71 | 0.0% of 5 | 10 (−0.97) / 4 (+0.49) | 0 / 6 (+0.15) |
| martyr | – | – | – | – | 23.1% of 26 | – | 2 (−0.08) / 8 (+1.04) | – |
| psychologist | 42.9% / 27.1% (14) | – | – | – | 23.1% of 26 | – | 42 (−0.08) / 1 (+0.69) | 11 (−0.06) / 0 |
| gift_hint | 57.7% / 55.4% (26) | – | 5.0% / 5.0% (20) | – | – | – | 5 (−0.35) / 0 | 11 (−0.32) / 0 |
| sighting | 83.3% / 43.8% (6) | – | 0.0% / 28.6% (1) | – | 26.3% of 19 | 30.8% of 13 | 0 / 10 (+0.09) | 0 / 3 (+0.42) |
| registrar | – | – | – | – | – | – | 31 (−0.06) / 0 | 3 (−0.07) / 0 |
| augur | 100.0% / 60.0% (1) | – | 100.0% / 50.0% (3) | – | 50.0% of 4 | 0.0% of 6 | 0 / 0 | 0 / 3 (+0.17) |
| nightwatch | 90.9% / 36.0% (11) | – | – | – | 6.2% of 16 | – | 2 (−0.06) / 0 | – |
| veteran | 100.0% / 100.0% (2) | – | – | – | 100.0% of 1 | – | 0 / 0 | – |
| executor | – | – | – | – | – | – | 11 (−0.06) / 0 | 5 (−0.05) / 0 |
| trace | – | – | – | 62.5% / 37.5% (8) | – | – | – | – |
| refusal | – | – | – | – | – | – | 0 / 1 (+0.56) | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibix3+lamplighterx3+nightwatchx3+sightingx4 | 18 | 2.01 | 4.93 | – | – | – | – | – | 2 |
| item:alibix6+lamplighter+nightwatchx2+sightingx6+tracex2 | 18 | 1.66 | 2.91 | – | – | – | – | – | 2 |
| item:alibix2+nightwatchx3+sightingx6+trace | 34 | 1.65 | 5.47 | +0.48 (3) | – | – | 100.0% | 100.0% | 11 |
| item:alibix5+lamplighter+nightwatchx2+sightingx4+tracex2 | 18 | 1.59 | 3.06 | – | – | – | – | – | 0 |
| item:alibix5+nightwatchx4+refusalx2+sightingx14+warden | 18 | 1.47 | 3.92 | – | – | – | – | – | 0 |
| item:alibi+nightwatchx3+sightingx5+trace | 18 | 1.37 | 4.48 | – | – | −0.76 (2) | – | – | 7 |
| item:alibix3+nightwatchx3+sightingx7+trace | 36 | 1.35 | 4.36 | – | – | −0.70 (4) | – | – | 8 |
| item:alibix4+lamplighterx3+sightingx11+trace | 17 | 1.31 | 5.44 | – | – | – | – | – | 2 |
| item:alibix5+nightwatchx4+refusalx2+sightingx13 | 18 | 1.28 | 3.36 | – | – | – | – | – | 0 |
| item:alibix3+nightwatchx3+sightingx5+trace | 18 | 1.27 | 4.35 | – | – | −0.38 (2) | – | – | 4 |
| core:archivist+claimx2+confessor+rumormongerx2 | 17 | 1.27 | 4.67 | +0.27 (2) | – | −2.15 (1) | 100.0% | 45.8% | 5 |
| item:alibix4+coverage+lamplighterx5+nightwatchx4+refusal+sightingx8+tracex2 | 18 | 1.25 | 3.01 | – | – | – | – | – | 6 |
| item:dowserx5 | 18 | 1.18 | 4.24 | +0.35 (1) | – | −1.60 (3) | 100.0% | 100.0% | 12 |
| item:alibi+lamplighter+nightwatchx4+refusal+sightingx5+tracex2 | 14 | 1.18 | 4.13 | – | – | −0.20 (2) | – | – | 0 |
| item:dowserx4 | 147 | 1.15 | 6.23 | +1.08 (4) | +1.29 (11) | −1.48 (22) | 26.7% | 57.8% | 90 |
| item:lamplighter+nightwatchx3+refusal+sightingx5+trace | 14 | 1.08 | 2.80 | +0.17 (1) | – | −0.07 (1) | 100.0% | 50.0% | 0 |
| item:alibix2+lamplighter+nightwatch+sightingx3 | 18 | 1.02 | 3.57 | – | – | −0.55 (2) | – | – | 0 |
| item:alibix4+nightwatchx3+sightingx5+trace | 18 | 1.02 | 3.79 | – | – | −0.35 (1) | – | – | 4 |
| item:dowser+psychologist | 90 | 1.00 | 3.04 | +1.73 (5) | – | – | 100.0% | 24.0% | 35 |
| item:alibix4+lamplighter+nightwatch+sightingx3 | 18 | 0.99 | 2.17 | – | – | −0.56 (2) | – | – | 0 |
| item:alibix6+coverage+nightwatchx2+sightingx9+tracex2 | 16 | 0.98 | 3.22 | +0.81 (2) | – | – | 100.0% | 75.0% | 2 |
| core:alibix3+archivist+dowser+gravedigger+psychologistx2+rumormonger+sightingx5+surveyor+trace | 17 | 0.98 | 2.38 | +0.60 (2) | – | – | 100.0% | 75.0% | 0 |
| core:alibi+confessor+lamplighterx2+nightwatchx2+registrarx2+sightingx5 | 15 | 0.93 | 3.27 | +0.36 (2) | +0.40 (2) | – | 50.0% | 31.2% | 0 |
| item:alibix2+nightwatchx3+refusal+sightingx7+tracex2 | 17 | 0.92 | 5.32 | +0.07 (1) | +0.18 (1) | −0.42 (1) | 50.0% | 33.3% | 2 |
| item:lamplighter+nightwatchx2+sightingx4 | 18 | 0.90 | 3.53 | – | – | −0.20 (4) | – | – | 0 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:dowser+registrar | 37 | 0.31 | 2.43 | – | +0.13 (5) | −0.12 (3) | 0.0% | 20.0% | 10 |
| npc:claimx2+clerk+confessor+lamplighterx2+registrarx2+seer+sighting+surveyor+trace | 51 | 0.26 | 1.36 | – | – | −0.23 (9) | – | – | 2 |
| npc:archivist+augurx3+claim+lamplighterx5+magistratex2+refusal+rumormonger | 10 | 0.25 | 0.97 | – | +0.27 (1) | – | 0.0% | 0.0% | 2 |
| npc:archivist+dowserx3+rumormongerx2 | 15 | 0.24 | 0.69 | – | +0.08 (1) | – | 0.0% | 0.0% | 4 |
| npc:dowserx2+trace | 25 | 0.23 | 1.32 | +1.32 (1) | +0.06 (4) | −0.48 (2) | 20.0% | 20.0% | 12 |
| npc:archivist+clerk+refusal+registrarx2+rumormonger+seer+sighting+surveyor+trace | 16 | 0.18 | 0.45 | – | – | – | – | – | 4 |
| player:contextx3+dowser+sighting+trace | 26 | 0.17 | 0.58 | – | +0.06 (11) | −0.05 (1) | 0.0% | 33.3% | 12 |
| player:contextx3+refusal+sighting+trace | 18 | 0.16 | 0.27 | – | – | – | – | – | 0 |
| player:contextx2+seer+trace | 10 | 0.15 | 0.20 | – | +0.18 (7) | – | 0.0% | 36.3% | 3 |
| player:contextx5+refusal+sighting+trace | 12 | 0.15 | 0.19 | – | – | – | – | – | 0 |
| npc:archivist+registrar | 40 | 0.14 | 0.83 | – | – | −0.07 (12) | – | – | 7 |
| player:contextx2+location+psychologist+sighting+trace | 41 | 0.14 | 0.44 | +0.23 (9) | – | – | 100.0% | 30.8% | 14 |
| player:contextx3+sighting+trace | 18 | 0.13 | 0.17 | – | – | – | – | – | 18 |
| player:contextx4+sighting+trace | 14 | 0.13 | 0.17 | – | – | – | – | – | 14 |
| player:alibi+contextx5+sighting+trace | 18 | 0.13 | 0.17 | – | – | – | – | – | 0 |
| npc:chronicler+clerk+nightwatch+refusal+sighting | 21 | 0.12 | 0.43 | – | +0.08 (1) | −0.09 (4) | 0.0% | 50.0% | 5 |
| npc:archivist+location+refusal+rumormonger | 10 | 0.11 | 0.21 | – | – | −0.06 (1) | – | – | 4 |
| npc:archivist+dowser | 50 | 0.11 | 0.31 | +0.11 (4) | +0.15 (9) | −0.10 (6) | 30.8% | 22.9% | 13 |
| player:archivist+contextx2+dowser+trace | 33 | 0.11 | 0.36 | +0.10 (11) | – | −0.07 (2) | 100.0% | 44.5% | 10 |
| player:archivist+magistrate | 10 | 0.11 | 0.30 | – | – | – | – | – | 3 |
| player:archivist+contextx4+sighting+trace | 10 | 0.11 | 0.17 | – | +0.15 (3) | – | 0.0% | 0.0% | 2 |
| player:contextx2+trace | 17 | 0.10 | 0.13 | +0.11 (2) | +0.10 (3) | – | 40.0% | 45.0% | 12 |
| npc:archivist+confessor+nightwatch+sighting | 30 | 0.10 | 0.30 | +0.12 (1) | +0.09 (5) | −0.15 (4) | 16.7% | 34.4% | 5 |
| npc:dowser+nightwatchx2 | 11 | 0.10 | 0.17 | +0.07 (1) | +0.17 (1) | −0.12 (1) | 50.0% | 46.7% | 4 |
| player:archivist+magistrate+registrar | 24 | 0.10 | 0.28 | – | +0.08 (4) | – | 0.0% | 0.0% | 8 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 307.9 | 643.2 | 1580.5 |

Slowest seeds: 100039 (10 NPCs bot, 1581 s), 100001 (10 NPCs bot, 1183 s), 100004 (10 NPCs bot, 939 s), 100010 (10 NPCs bot, 782 s), 100028 (10 NPCs bot, 684 s), 100013 (10 NPCs bot, 643 s), 100042 (10 NPCs bot, 632 s), 100019 (10 NPCs bot, 598 s), 100047 (10 NPCs bot, 558 s), 100044 (10 NPCs bot, 539 s), 100011 (10 NPCs bot, 531 s), 100035 (10 NPCs bot, 531 s), 100032 (10 NPCs bot, 478 s), 100009 (10 NPCs bot, 463 s), 100024 (10 NPCs bot, 435 s), 100034 (10 NPCs bot, 414 s), 100041 (10 NPCs bot, 410 s), 100029 (10 NPCs bot, 403 s), 100002 (10 NPCs bot, 390 s), 100000 (10 NPCs bot, 386 s)

