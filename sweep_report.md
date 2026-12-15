# Balance sweep report

Records: 300 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `971881f7a1`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 150 | 64.0% (56.1%–71.2%) | 4.37 | 0.85 | 1.88 | 2.52 | 4.0% | 0.12 |
| 10 NPCs, passive | 150 | 35.3% (28.1%–43.3%) | 4.75 | 1.29 | 1.29 | 2.69 | 2.0% | 0.21 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 8.79 | 12.7% | 22.8% | 3.81 | 14.0% | 13.1% | 10.3% |
| 10 NPCs, passive | 10.67 | 8.6% | 35.0% | 4.86 | 22.4% | 22.8% | 20.1% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=150)

- The Demon's host was executed.: 96 (64.0%)
- Only two townsfolk remain and the Demon still walks among them.: 39 (26.0%)
- No good soul remains.: 15 (10.0%)
- Demon evidence on the board: 98.7% of games; good win rate 63.5% of 148
- Demon evidence reachable: 74.0% of games; good win rate 64.0% of 111
- Neither: 0.7% of games; good win rate 100.0% of 1
- Deal fallback (guarantees or night-walker band not met): 0 games

**10 NPCs, passive** (n=150)

- The Demon's host was executed.: 53 (35.3%)
- No good soul remains.: 50 (33.3%)
- Only two townsfolk remain and the Demon still walks among them.: 47 (31.3%)
- Demon evidence on the board: 76.0% of games; good win rate 41.2% of 114
- Demon evidence reachable: 100.0% of games; good win rate 35.3% of 150
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, bot insight 1.0

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| monitor | 32 | 53.1% | 118 | 66.9% | -13.8 (-33.1 to +5.4) |
| lamplighter | 38 | 73.7% | 112 | 60.7% | +13.0 (-3.7 to +29.6) |
| archivist | 88 | 69.3% | 62 | 56.5% | +12.9 (-2.8 to +28.5) |
| confessor | 47 | 55.3% | 103 | 68.0% | -12.6 (-29.5 to +4.2) |
| nightwatch | 47 | 72.3% | 103 | 60.2% | +12.1 (-3.8 to +28.0) |
| registrar | 68 | 58.8% | 82 | 68.3% | -9.5 (-24.9 to +6.0) |
| magistrate | 34 | 70.6% | 116 | 62.1% | +8.5 (-9.2 to +26.2) |
| gravedigger | 55 | 69.1% | 95 | 61.1% | +8.0 (-7.6 to +23.7) |
| warden | 34 | 58.8% | 116 | 65.5% | -6.7 (-25.4 to +12.0) |
| clerk | 72 | 61.1% | 78 | 66.7% | -5.6 (-20.9 to +9.8) |
| surveyor | 78 | 61.5% | 72 | 66.7% | -5.1 (-20.5 to +10.2) |
| rumormonger | 98 | 62.2% | 52 | 67.3% | -5.1 (-21.0 to +10.9) |
| martyr | 38 | 60.5% | 112 | 65.2% | -4.7 (-22.5 to +13.2) |
| seer | 38 | 60.5% | 112 | 65.2% | -4.7 (-22.5 to +13.2) |
| sexton | 31 | 61.3% | 119 | 64.7% | -3.4 (-22.6 to +15.8) |
| dowser | 52 | 65.4% | 98 | 63.3% | +2.1 (-14.0 to +18.2) |
| psychologist | 32 | 65.6% | 118 | 63.6% | +2.1 (-16.5 to +20.7) |
| medium | 48 | 64.6% | 102 | 63.7% | +0.9 (-15.6 to +17.3) |
| veteran | 33 | 63.6% | 117 | 64.1% | -0.5 (-19.0 to +18.1) |
| augur | 39 | 64.1% | 111 | 64.0% | +0.1 (-17.4 to +17.6) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling | 80 | 70.0% | 70 | 57.1% | +12.9 (-2.5 to +28.2) |
| poisoner | 76 | 61.8% | 74 | 66.2% | -4.4 (-19.7 to +11.0) |
| scion | 65 | 61.5% | 85 | 65.9% | -4.3 (-19.9 to +11.2) |
| revenant | 79 | 62.0% | 71 | 66.2% | -4.2 (-19.5 to +11.2) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| ill_omened | 44 | 77.3% | 106 | 58.5% | +18.8 (+3.2 to +34.3) **\*** |
| marked | 39 | 71.8% | 111 | 61.3% | +10.5 (-6.2 to +27.3) |
| unrequited | 38 | 63.2% | 112 | 64.3% | -1.1 (-18.8 to +16.6) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 3 night-walkers | 71 | 60.6% | 79 | 67.1% | -6.5 (-21.9 to +8.9) |
| 4 night-walkers | 50 | 64.0% | 100 | 64.0% | +0.0 (-16.3 to +16.3) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 98 | 3.9 | 5.1% | 10.2% | 99.0% |
| archivist | 88 | 2.9 | 19.3% | 11.4% | 96.6% |
| surveyor | 78 | 3.2 | 11.5% | 20.5% | 96.2% |
| clerk | 72 | 3.2 | 13.9% | 20.8% | 93.1% |
| registrar | 68 | 2.6 | 33.8% | 7.4% | 95.6% |
| gravedigger | 55 | 2.1 | 38.2% | 12.7% | 92.7% |
| dowser | 52 | 2.1 | 55.8% | 11.5% | 88.5% |
| medium | 48 | 2.7 | 27.1% | 10.4% | 87.5% |
| confessor | 47 | 2.2 | 36.2% | 10.6% | 89.4% |
| nightwatch | 47 | 1.7 | 68.1% | 2.1% | 80.9% |
| augur | 39 | 2.5 | 30.8% | 7.7% | 84.6% |
| martyr | 38 | 3.5 | 2.6% | 15.8% | 97.4% |
| seer | 38 | 2.5 | 36.8% | 7.9% | 94.7% |
| lamplighter | 38 | 2.5 | 21.1% | 10.5% | 89.5% |
| warden | 34 | 2.6 | 38.2% | 8.8% | 94.1% |
| magistrate | 34 | 2.5 | 26.5% | 8.8% | 88.2% |
| veteran | 33 | 4.4 | 6.1% | 15.2% | 93.9% |
| psychologist | 32 | 2.6 | 25.0% | 3.1% | 90.6% |
| monitor | 32 | 3.0 | 9.4% | 6.2% | 93.8% |
| sexton | 31 | 2.8 | 22.6% | 19.4% | 83.9% |
| executor | 26 | 2.9 | 19.2% | 11.5% | 92.3% |
| chronicler | 22 | 2.9 | 13.6% | 0.0% | 72.7% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 41 | 22 | 0.0% | 68.3% |
| gravedigger | 34 | 7 | 5.9% | 73.5% |
| lamplighter | 29 | 22 | 0.0% | 69.0% |
| archivist | 28 | 8 | 0.0% | 53.6% |
| surveyor | 28 | 7 | 3.6% | 53.6% |
| registrar | 27 | 9 | 0.0% | 70.4% |
| rumormonger | 26 | 4 | 11.5% | 84.6% |
| dowser | 26 | 7 | 3.8% | 65.4% |
| clerk | 25 | 8 | 0.0% | 52.0% |
| nightwatch | 22 | 9 | 0.0% | 54.5% |
| magistrate | 19 | 8 | 0.0% | 68.4% |
| seer | 18 | 4 | 0.0% | 55.6% |
| augur | 17 | 3 | 0.0% | 41.2% |
| executor | 16 | 4 | 0.0% | 43.8% |
| warden | 16 | 15 | 0.0% | 50.0% |
| chronicler | 14 | 2 | 0.0% | 64.3% |
| psychologist | 14 | 0 | 7.1% | 50.0% |
| medium | 14 | 8 | 7.1% | 78.6% |
| monitor | 13 | 3 | 0.0% | 76.9% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

### 10 NPCs, passive

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| veteran | 33 | 21.2% | 117 | 39.3% | -18.1 (-34.6 to -1.6) **\*** |
| nightwatch | 47 | 46.8% | 103 | 30.1% | +16.7 (-0.1 to +33.5) |
| clerk | 72 | 41.7% | 78 | 29.5% | +12.2 (-3.1 to +27.4) |
| monitor | 32 | 43.8% | 118 | 33.1% | +10.7 (-8.5 to +29.9) |
| martyr | 38 | 28.9% | 112 | 37.5% | -8.6 (-25.5 to +8.4) |
| magistrate | 34 | 41.2% | 116 | 33.6% | +7.6 (-11.1 to +26.2) |
| gravedigger | 55 | 30.9% | 95 | 37.9% | -7.0 (-22.6 to +8.6) |
| registrar | 68 | 32.4% | 82 | 37.8% | -5.5 (-20.7 to +9.8) |
| dowser | 52 | 38.5% | 98 | 33.7% | +4.8 (-11.4 to +21.0) |
| confessor | 47 | 38.3% | 103 | 34.0% | +4.3 (-12.3 to +21.0) |
| sexton | 31 | 38.7% | 119 | 34.5% | +4.3 (-14.9 to +23.4) |
| surveyor | 78 | 33.3% | 72 | 37.5% | -4.2 (-19.5 to +11.1) |
| warden | 34 | 38.2% | 116 | 34.5% | +3.8 (-14.7 to +22.2) |
| augur | 39 | 33.3% | 111 | 36.0% | -2.7 (-20.0 to +14.6) |
| archivist | 88 | 36.4% | 62 | 33.9% | +2.5 (-13.0 to +18.0) |
| rumormonger | 98 | 34.7% | 52 | 36.5% | -1.8 (-18.0 to +14.3) |
| seer | 38 | 34.2% | 112 | 35.7% | -1.5 (-19.0 to +16.0) |
| lamplighter | 38 | 34.2% | 112 | 35.7% | -1.5 (-19.0 to +16.0) |
| psychologist | 32 | 34.4% | 118 | 35.6% | -1.2 (-19.8 to +17.4) |
| medium | 48 | 35.4% | 102 | 35.3% | +0.1 (-16.3 to +16.5) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| revenant | 79 | 31.6% | 71 | 39.4% | -7.8 (-23.1 to +7.5) |
| changeling | 80 | 37.5% | 70 | 32.9% | +4.6 (-10.6 to +19.9) |
| scion | 65 | 36.9% | 85 | 34.1% | +2.8 (-12.7 to +18.3) |
| poisoner | 76 | 35.5% | 74 | 35.1% | +0.4 (-14.9 to +15.7) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| marked | 39 | 20.5% | 111 | 40.5% | -20.0 (-35.6 to -4.4) **\*** |
| unrequited | 38 | 44.7% | 112 | 32.1% | +12.6 (-5.4 to +30.6) |
| ill_omened | 44 | 36.4% | 106 | 34.9% | +1.5 (-15.4 to +18.3) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 3 night-walkers | 71 | 23.9% | 79 | 45.6% | -21.6 (-36.4 to -6.8) **\*** |
| 4 night-walkers | 50 | 42.0% | 100 | 32.0% | +10.0 (-6.5 to +26.5) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 98 | 3.9 | 3.1% | 21.4% | 99.0% |
| archivist | 88 | 3.3 | 19.3% | 18.2% | 98.9% |
| surveyor | 78 | 4.0 | 7.7% | 28.2% | 94.9% |
| clerk | 72 | 3.5 | 13.9% | 23.6% | 95.8% |
| registrar | 68 | 3.0 | 33.8% | 17.6% | 92.6% |
| gravedigger | 55 | 2.3 | 49.1% | 10.9% | 87.3% |
| dowser | 52 | 1.9 | 59.6% | 11.5% | 94.2% |
| medium | 48 | 2.6 | 29.2% | 18.8% | 91.7% |
| nightwatch | 47 | 2.0 | 61.7% | 6.4% | 89.4% |
| confessor | 47 | 2.4 | 36.2% | 23.4% | 93.6% |
| augur | 39 | 2.6 | 28.2% | 12.8% | 87.2% |
| martyr | 38 | 3.5 | 10.5% | 28.9% | 94.7% |
| lamplighter | 38 | 2.4 | 39.5% | 13.2% | 86.8% |
| seer | 38 | 2.5 | 50.0% | 2.6% | 86.8% |
| magistrate | 34 | 2.5 | 32.4% | 11.8% | 88.2% |
| warden | 34 | 2.9 | 29.4% | 11.8% | 91.2% |
| veteran | 33 | 4.5 | 6.1% | 39.4% | 97.0% |
| monitor | 32 | 2.9 | 15.6% | 6.2% | 90.6% |
| psychologist | 32 | 3.2 | 25.0% | 15.6% | 96.9% |
| sexton | 31 | 3.4 | 16.1% | 29.0% | 87.1% |
| executor | 26 | 3.8 | 15.4% | 7.7% | 100.0% |
| chronicler | 22 | 2.6 | 31.8% | 9.1% | 59.1% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 40 | 22 | 0.0% | 27.5% |
| gravedigger | 33 | 7 | 3.0% | 54.5% |
| lamplighter | 30 | 22 | 0.0% | 50.0% |
| surveyor | 30 | 7 | 10.0% | 36.7% |
| archivist | 29 | 8 | 0.0% | 31.0% |
| registrar | 27 | 9 | 0.0% | 40.7% |
| clerk | 27 | 8 | 3.7% | 51.9% |
| dowser | 26 | 7 | 3.8% | 50.0% |
| rumormonger | 23 | 4 | 0.0% | 47.8% |
| nightwatch | 23 | 9 | 0.0% | 21.7% |
| magistrate | 20 | 8 | 0.0% | 35.0% |
| seer | 18 | 4 | 0.0% | 38.9% |
| augur | 17 | 3 | 0.0% | 47.1% |
| executor | 16 | 4 | 0.0% | 43.8% |
| warden | 16 | 15 | 0.0% | 68.8% |
| medium | 14 | 8 | 0.0% | 35.7% |
| psychologist | 13 | 0 | 0.0% | 30.8% |
| chronicler | 13 | 2 | 0.0% | 69.2% |
| monitor | 12 | 3 | 0.0% | 50.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|
| 10 | 10 NPCs, bot insight 1.0 | 150 | 59 (39.3%) | 16 (10.7%) | 37 | 38 |

## Watch list (Michael, Dec 13)

The items under "Watch in the next sweeps" in docs/balance_sweep.md, with the reference figure where there is one. Claim worth is the public record's (Evil.public_claim_value), the Warden kept apart. Records from before the watch are skipped.

### 10 NPCs, bot insight 1.0 (n=150)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 18 | 5.6% | – |
| One kill night survived | 55 | 52.7% | 36% |
| Two or more | 25 | 44.0% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 207 | 129 | 62.3% | 65% |
| Mid claim (worth 3) | 325 | 124 | 38.2% | 41% |
| Low claim (worth 2) | 134 | 39 | 29.1% | – |
| Claim worth nothing now (spent, Martyr, ...) | 880 | 122 | 13.9% | – |
| The Warden | 48 | 22 | 45.8% | 22% |
| Never claimed | 857 | 61 | 7.1% | 8% |

- Strong good claimants hanged: 18 of 195 (9.2%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.85 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 39, Minion 59, both 0, neither 29 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 193 (0.29 a day across the town; reference about 0.4). Good askers naming evil: 123 of 152 (80.9%) (reference 81%).
- Lookouts kept by the player (bot cells only): 406; saw someone 262; saw the Demon 133.
- Vouches for a claim: 0.34 a game; window alibis for the nominee: 0.02 a game; other exonerations: 0.36 a game.
- Vouches caught (someone saw the subject out): 1, in 1 catches; lies about another rebutted at the meeting: 14.
- Readings about others doubted: 0.60 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 27.34 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.07 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 61 of 103 (59.2%) (target about 65%, #966).

### 10 NPCs, passive (n=150)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 10 | 20.0% | – |
| One kill night survived | 65 | 33.8% | 36% |
| Two or more | 19 | 42.1% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 227 | 144 | 63.4% | 65% |
| Mid claim (worth 3) | 366 | 156 | 42.6% | 41% |
| Low claim (worth 2) | 148 | 51 | 34.5% | – |
| Claim worth nothing now (spent, Martyr, ...) | 993 | 164 | 16.5% | – |
| The Warden | 44 | 22 | 50.0% | 22% |
| Never claimed | 926 | 60 | 6.5% | 8% |

- Strong good claimants hanged: 26 of 202 (12.9%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 1.29 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 78, Minion 99, both 0, neither 17 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.50 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.49 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 21.
- Readings about others doubted: 0.63 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 19.75 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.11 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 61 of 103 (59.2%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=150 games, 5236 good votes)

- Yes: 2510 (47.9%). Close: 410 (7.8%). Pivotal: 984 (18.8%); close and pivotal: 86 (1.6%).
- After a case about the nominee that day: 2174 votes, 1515 (69.7%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 2380 | 494 |
| shared_execution_priority | 341 | 51 |
| town_pressure | 328 | 69 |
| prefers_block | 195 | 86 |
| player_votes_yes | 158 | 33 |
| self_nomination | 51 | 1 |
| player_votes_no | 31 | 4 |
| revenant_curse | 22 | 4 |
| gravedigger_wants_hanging | 14 | 1 |
| trusts_nominee | 13 | 4 |
| distrusts_nominator | 7 | 4 |
| ill_omened_cost | 6 | 4 |
| resentment | 5 | 2 |

### 10 NPCs, passive (n=150 games, 5894 good votes)

- Yes: 2428 (41.2%). Close: 534 (9.1%). Pivotal: 1023 (17.4%); close and pivotal: 104 (1.8%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 2413 | 566 |
| town_pressure | 485 | 117 |
| shared_execution_priority | 466 | 84 |
| prefers_block | 163 | 34 |
| player_votes_no | 123 | 32 |
| self_nomination | 90 | 0 |
| revenant_curse | 28 | 2 |
| trusts_nominee | 18 | 7 |
| gravedigger_wants_hanging | 14 | 1 |
| resentment | 7 | 3 |
| ill_omened_cost | 5 | 3 |
| distrusts_nominator | 3 | 0 |

## Marked watch

- Games with Marked dealt: 78; with an evil Marked claim: 22.
- (a) The real holder was never hanged: 19 of 22 games with an evil Marked claim; 64 of 78 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 2 | +0.009 | 1 | 1 | 1 |
| Minion | 1 | — | 0 | 1 | 1 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (300 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 5264 | 0.40 | 4.93 | +0.53 (805) | +0.31 (931) | −0.28 (722) | 46.4% | 35.8% | 742 |
| veteran | 467 | 0.36 | 1.39 | +0.67 (24) | +0.56 (51) | −0.23 (81) | 32.0% | 47.1% | 182 |
| gravedigger | 4634 | 0.36 | 4.48 | +0.19 (291) | +0.16 (513) | −0.26 (479) | 36.2% | 35.3% | 1944 |
| rumormonger | 33397 | 0.32 | 4.63 | +0.18 (6892) | +0.17 (10098) | −0.50 (1697) | 40.6% | 38.3% | 7742 |
| monitor | 2169 | 0.32 | 4.24 | +0.23 (250) | +0.18 (502) | −0.23 (247) | 33.2% | 33.3% | 414 |
| archivist | 30828 | 0.31 | 4.05 | +0.65 (1425) | +0.62 (2774) | −0.19 (6531) | 33.9% | 35.8% | 7551 |
| chronicler | 3020 | 0.30 | 4.03 | +0.28 (279) | +0.28 (325) | −0.19 (238) | 46.2% | 40.5% | 1328 |
| warden | 21 | 0.28 | 1.31 | +0.11 (5) | +0.11 (10) | – | 33.3% | 29.4% | 1 |
| secret_claim | 11074 | 0.26 | 5.75 | – | – | −0.14 (2110) | – | – | 3408 |
| martyr | 1599 | 0.25 | 2.57 | – | – | −0.16 (354) | – | – | 581 |
| augur | 444 | 0.25 | 2.10 | +0.26 (38) | +0.23 (69) | −0.18 (25) | 35.5% | 32.5% | 183 |
| confessor | 7564 | 0.24 | 3.95 | +0.17 (1047) | +0.16 (2306) | −0.43 (671) | 31.2% | 32.7% | 1735 |
| surveyor | 23931 | 0.23 | 5.38 | +0.24 (3010) | +0.22 (4616) | −0.18 (2974) | 39.5% | 36.5% | 5654 |
| magistrate | 2608 | 0.22 | 3.45 | +0.21 (229) | +0.17 (404) | −0.24 (278) | 36.2% | 36.1% | 908 |
| psychologist | 1370 | 0.21 | 2.72 | +0.40 (66) | +0.30 (40) | −0.15 (129) | 62.3% | 43.2% | 493 |
| claim | 4360 | 0.17 | 5.38 | – | – | −0.15 (168) | – | – | 449 |
| sighting | 551 | 0.16 | 3.15 | +0.23 (44) | +0.22 (46) | −0.12 (79) | 48.9% | 34.2% | 51 |
| nightwatch | 253 | 0.16 | 1.42 | +0.33 (31) | +0.24 (16) | −0.13 (29) | 66.0% | 32.8% | 3 |
| clerk | 17971 | 0.13 | 4.95 | +0.08 (3096) | +0.08 (5524) | −0.25 (966) | 35.9% | 33.8% | 3156 |
| gift_hint | 2816 | 0.12 | 0.41 | +0.06 (555) | +0.06 (1084) | – | 33.9% | 33.3% | 688 |
| refusal | 9 | 0.11 | 0.18 | – | – | – | – | – | 0 |
| seer | 1960 | 0.11 | 0.92 | +0.08 (220) | +0.10 (555) | −0.10 (322) | 28.4% | 35.2% | 169 |
| executor | 599 | 0.10 | 1.15 | – | – | – | – | – | 21 |
| registrar | 497 | 0.09 | 1.38 | +0.22 (4) | +0.22 (6) | −1.23 (1) | 40.0% | 41.7% | 3 |
| sexton | 15 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| trace | 3 | 0.08 | 0.12 | – | – | – | – | – | 3 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 3028 | 0.43 | 4.93 | +0.55 (441) | +0.35 (564) | −0.31 (393) | 43.9% | 34.2% | 464 |
| gravedigger | 3095 | 0.37 | 4.48 | +0.19 (174) | +0.16 (345) | −0.27 (287) | 33.5% | 33.1% | 1365 |
| veteran | 287 | 0.35 | 1.39 | +0.64 (15) | +0.55 (24) | −0.22 (41) | 38.5% | 53.6% | 149 |
| rumormonger | 12674 | 0.33 | 4.55 | +0.19 (2259) | +0.17 (3115) | −0.47 (591) | 42.0% | 39.7% | 4058 |
| chronicler | 1656 | 0.33 | 3.88 | +0.32 (130) | +0.30 (160) | −0.20 (122) | 44.8% | 39.8% | 805 |
| monitor | 1804 | 0.32 | 3.94 | +0.19 (210) | +0.18 (414) | −0.21 (199) | 33.7% | 33.3% | 360 |
| archivist | 12146 | 0.30 | 3.79 | +0.65 (456) | +0.61 (939) | −0.19 (2231) | 32.7% | 35.8% | 4096 |
| warden | 21 | 0.28 | 1.31 | +0.11 (5) | +0.11 (10) | – | 33.3% | 29.4% | 1 |
| martyr | 780 | 0.26 | 2.57 | – | – | −0.17 (150) | – | – | 340 |
| secret_claim | 5285 | 0.25 | 5.75 | – | – | −0.14 (835) | – | – | 2103 |
| confessor | 5562 | 0.24 | 3.95 | +0.18 (760) | +0.16 (1745) | −0.45 (479) | 30.3% | 32.3% | 1297 |
| surveyor | 9219 | 0.24 | 5.16 | +0.24 (1028) | +0.22 (1576) | −0.19 (978) | 39.5% | 37.1% | 2978 |
| augur | 283 | 0.23 | 1.96 | +0.24 (21) | +0.19 (42) | −0.17 (13) | 33.3% | 31.3% | 127 |
| magistrate | 2118 | 0.23 | 3.45 | +0.21 (202) | +0.17 (365) | −0.26 (211) | 35.6% | 35.4% | 724 |
| psychologist | 808 | 0.21 | 2.72 | +0.43 (29) | +0.29 (23) | −0.15 (66) | 55.8% | 42.9% | 340 |
| claim | 1995 | 0.18 | 5.28 | – | – | −0.15 (99) | – | – | 321 |
| sighting | 538 | 0.16 | 3.15 | +0.21 (43) | +0.22 (46) | −0.12 (76) | 48.3% | 34.2% | 50 |
| nightwatch | 248 | 0.16 | 1.42 | +0.33 (31) | +0.24 (16) | −0.13 (29) | 66.0% | 32.8% | 3 |
| clerk | 6116 | 0.14 | 4.95 | +0.08 (873) | +0.08 (1644) | −0.26 (318) | 34.7% | 33.4% | 1476 |
| gift_hint | 1153 | 0.12 | 0.41 | +0.07 (189) | +0.06 (383) | – | 33.0% | 32.5% | 400 |
| seer | 1468 | 0.12 | 0.92 | +0.09 (151) | +0.11 (409) | −0.10 (259) | 27.0% | 34.7% | 112 |
| refusal | 9 | 0.11 | 0.18 | – | – | – | – | – | 0 |
| executor | 305 | 0.10 | 1.15 | – | – | – | – | – | 13 |
| registrar | 296 | 0.10 | 1.38 | +0.22 (4) | +0.22 (6) | −1.23 (1) | 40.0% | 41.7% | 3 |
| trace | 3 | 0.08 | 0.12 | – | – | – | – | – | 3 |
| sexton | 11 | 0.08 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 44.7% / 41.5% (4581) | – | 26.7% / 28.9% (793) | – | 28.5% of 1380 | 30.2% of 656 | 749 (−0.85) / 178 (+0.44) | 155 (−0.39) / 124 (+1.77) |
| archivist | 45.4% / 39.6% (998) | 0.0% / 38.0% (21) | 0.8% / 25.6% (376) | – | 36.8% of 4246 | 35.4% of 1614 | 364 (−0.18) / 85 (+0.41) | 88 (−0.08) / 54 (+0.36) |
| surveyor | 48.8% / 41.2% (1863) | – | 16.1% / 26.9% (741) | – | 32.6% of 2096 | 37.2% of 794 | 509 (−0.07) / 6 (+0.24) | 215 (−0.07) / 17 (+0.96) |
| clerk | 42.8% / 36.0% (1628) | 23.7% / 39.5% (173) | 19.0% / 25.9% (716) | – | 13.2% of 644 | 48.7% of 353 | 601 (−0.08) / 76 (+0.27) | 265 (−0.08) / 50 (+0.47) |
| confessor | 44.3% / 38.6% (993) | – | 21.2% / 28.2% (1512) | – | 31.9% of 772 | 55.1% of 423 | 171 (−0.16) / 77 (+0.30) | 282 (−0.13) / 35 (+0.54) |
| secret_claim | – | – | – | – | 43.8% of 673 | 28.5% of 1898 | 0 / 175 (+0.70) | 0 / 436 (+1.25) |
| gravedigger | 46.2% / 45.9% (199) | – | 25.6% / 25.1% (320) | – | 32.2% of 543 | 33.0% of 324 | 122 (−0.15) / 19 (+2.62) | 114 (−0.10) / 59 (+1.70) |
| dowser | 51.1% / 37.5% (732) | 28.9% / 41.2% (45) | 23.7% / 22.2% (228) | – | 26.2% of 984 | 23.2% of 298 | 60 (−0.17) / 4 (+0.20) | 29 (−0.07) / 9 (+1.11) |
| magistrate | 45.3% / 37.5% (289) | 29.4% / 43.0% (17) | 25.3% / 32.5% (261) | – | 28.7% of 404 | 38.1% of 239 | 98 (−0.15) / 5 (+0.23) | 52 (−0.10) / 17 (+0.27) |
| claim | – | – | – | – | 54.7% of 117 | 29.7% of 118 | 18 (−0.08) / 981 (+0.16) | 35 (−0.08) / 405 (+0.28) |
| monitor | 38.8% / 38.3% (379) | 15.4% / 33.0% (13) | 26.3% / 25.1% (232) | – | 37.3% of 413 | 23.4% of 184 | 86 (−1.28) / 46 (+0.33) | 22 (−0.47) / 57 (+1.17) |
| chronicler | 49.0% / 42.5% (198) | – | 35.9% / 34.0% (92) | – | 33.5% of 197 | 29.3% of 191 | 82 (−0.52) / 9 (+0.20) | 42 (−0.30) / 40 (+1.14) |
| seer | 29.9% / 36.4% (478) | 60.0% / 34.2% (10) | 2.8% / 23.6% (72) | – | 39.8% of 553 | 30.9% of 97 | 59 (−0.23) / 29 (+0.45) | 3 (−0.15) / 20 (+0.15) |
| gift_hint | 42.2% / 42.0% (249) | – | 26.0% / 25.2% (323) | – | – | – | 90 (−0.41) / 0 | 91 (−0.41) / 0 |
| psychologist | 64.4% / 43.0% (45) | – | 0.0% / 42.9% (7) | – | 26.6% of 192 | 46.9% of 32 | 100 (−0.14) / 6 (+0.54) | 84 (−0.10) / 2 (+0.15) |
| martyr | – | – | – | – | 38.4% of 263 | 50.0% of 44 | 10 (−0.08) / 53 (+0.67) | 0 / 12 (+0.77) |
| sighting | 50.6% / 35.0% (79) | – | 30.0% / 27.6% (10) | – | 27.7% of 224 | 22.6% of 62 | 2 (−0.08) / 71 (+0.14) | 1 (−1.51) / 32 (+0.34) |
| executor | – | – | – | – | – | – | 194 (−0.08) / 0 | 98 (−0.08) / 0 |
| registrar | 40.0% / 33.3% (5) | 40.0% / 50.0% (5) | – | – | 0.0% of 1 | 0.0% of 1 | 183 (−0.08) / 0 | 95 (−0.08) / 0 |
| veteran | 38.5% / 53.6% (39) | – | – | – | 51.9% of 79 | – | 20 (−0.69) / 0 | – |
| augur | 38.5% / 37.4% (26) | 0.0% / 50.0% (1) | 30.6% / 26.4% (36) | – | 26.1% of 23 | 16.1% of 31 | 9 (−0.45) / 4 (+0.27) | 16 (−0.41) / 6 (+0.37) |
| nightwatch | 73.0% / 34.9% (37) | – | 40.0% / 25.0% (10) | – | 22.3% of 130 | 0.0% of 46 | 9 (−0.06) / 4 (+0.43) | 0 / 9 (+0.06) |
| warden | 33.3% / 29.4% (15) | – | – | – | 0.0% of 2 | – | 3 (−0.51) / 0 | – |
| sexton | – | – | – | – | – | – | 10 (−0.08) / 0 | 1 (−0.05) / 0 |
| refusal | – | – | – | – | – | – | 0 / 1 (+0.18) | 0 / 8 (+0.11) |
| trace | – | – | – | – | – | – | – | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| core:chronicler+claim+clerk+confessorx2+dowserx2+executorx2+registrarx2+rumormonger+surveyor | 27 | 2.76 | 4.10 | +2.58 (2) | – | – | 100.0% | 100.0% | 4 |
| core:archivist+chronicler+claim+clerk+confessor+dowserx2+executorx2+registrarx2+rumormonger+surveyor | 18 | 2.11 | 4.12 | – | – | – | – | – | 2 |
| item:alibix5+lamplighterx3+nightwatchx3+sightingx7 | 17 | 1.92 | 4.56 | – | – | – | – | – | 1 |
| item:alibix5+lamplighterx3+nightwatchx3+sightingx6+warden | 18 | 1.90 | 2.88 | – | – | – | – | – | 0 |
| core:claimx2+gravedigger+surveyor | 12 | 1.90 | 4.28 | – | – | – | – | – | 4 |
| item:alibix5+lamplighterx3+nightwatchx3+sightingx5 | 17 | 1.76 | 3.03 | – | – | – | – | – | 0 |
| item:alibix7+nightwatchx2+sightingx11+trace | 18 | 1.74 | 4.13 | – | – | – | – | – | 2 |
| item:alibix3+nightwatch+sightingx8 | 27 | 1.65 | 4.75 | – | – | −1.84 (3) | – | – | 1 |
| core:alibi+augur+claim+dowser+locationx2+psychologist+sightingx4+surveyorx2 | 17 | 1.63 | 6.68 | – | – | – | – | – | 6 |
| item:alibix5+nightwatchx2+sightingx6 | 18 | 1.58 | 4.45 | – | – | – | – | – | 1 |
| item:alibix3+lamplighterx2+nightwatchx2+sighting | 36 | 1.57 | 4.29 | – | – | −1.27 (4) | – | – | 4 |
| item:alibix6+nightwatchx2+sightingx7 | 18 | 1.56 | 2.64 | +2.64 (1) | – | – | 100.0% | 100.0% | 2 |
| item:alibix4+nightwatchx5+refusalx2+sightingx8+warden | 18 | 1.55 | 6.10 | – | – | −2.40 (2) | – | – | 4 |
| core:chronicler+dowserx2+rumormonger | 18 | 1.54 | 4.04 | +1.70 (3) | +2.07 (2) | −1.49 (2) | 60.0% | 56.0% | 5 |
| item:alibix5+lamplighterx2+nightwatch+sightingx4 | 33 | 1.54 | 3.32 | – | – | −1.89 (2) | – | – | 7 |
| item:alibix4+lamplighterx3+nightwatchx3+sightingx10 | 17 | 1.52 | 4.08 | – | – | −0.68 (1) | – | – | 5 |
| item:claimx2+dowserx2 | 43 | 1.46 | 4.53 | +3.90 (5) | – | −0.42 (5) | 100.0% | 28.6% | 0 |
| item:alibi+lamplighterx2+nightwatch+sightingx4 | 16 | 1.45 | 3.10 | – | – | −1.19 (1) | – | – | 4 |
| item:alibix8+nightwatchx2+sightingx10+trace | 17 | 1.45 | 3.07 | – | – | – | – | – | 1 |
| item:alibix4+lamplighterx3+nightwatchx3+sightingx5 | 18 | 1.44 | 4.13 | – | – | – | – | – | 6 |
| item:alibi+lamplighterx2+nightwatchx2+sightingx5+trace | 34 | 1.44 | 4.03 | – | – | −1.04 (5) | – | – | 4 |
| core:alibix2+archivist+dowserx2+psychologist+registrarx2+rumormonger+secret_claim+sightingx4+surveyor | 18 | 1.42 | 2.43 | +1.45 (2) | +0.07 (1) | – | 66.7% | 50.0% | 2 |
| item:alibix2+lamplighter+nightwatchx3+sightingx4 | 18 | 1.42 | 3.61 | – | – | – | – | – | 4 |
| item:alibix6+nightwatchx2+sightingx6 | 18 | 1.42 | 2.80 | – | – | −1.97 (2) | – | – | 0 |
| item:alibix6+nightwatch+refusalx2+sightingx6 | 18 | 1.41 | 2.00 | – | – | – | – | – | 4 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:archivist+clerk+confessorx4+refusalx2+registrarx2+trace | 15 | 0.60 | 2.93 | – | – | – | – | – | 6 |
| npc:rumormonger+surveyor | 23 | 0.55 | 1.86 | +0.45 (7) | – | – | 100.0% | 55.5% | 7 |
| npc:archivist+dowserx3+monitorx3+seerx2 | 16 | 0.44 | 1.77 | +1.47 (2) | – | −0.13 (2) | 100.0% | 100.0% | 5 |
| npc:magistrate+registrar+rumormonger | 27 | 0.37 | 1.58 | – | – | −0.18 (4) | – | – | 10 |
| npc:archivist+augur+dowser | 16 | 0.35 | 1.23 | – | +0.05 (1) | −0.10 (2) | 0.0% | 50.0% | 4 |
| npc:confessor+dowser+lamplighterx3+registrarx3+rumormonger | 20 | 0.33 | 1.91 | – | +1.05 (4) | – | 0.0% | 0.0% | 6 |
| player:claim+contextx2+nightwatch+trace | 13 | 0.33 | 0.46 | – | – | – | – | – | 0 |
| npc:executor+surveyor | 10 | 0.32 | 1.53 | – | – | −0.51 (1) | – | – | 2 |
| npc:confessor+rumormonger | 15 | 0.32 | 1.58 | +1.11 (2) | – | −0.08 (1) | 100.0% | 100.0% | 8 |
| npc:confessorx2+rumormonger | 12 | 0.31 | 1.58 | +0.13 (1) | +0.06 (1) | −0.61 (1) | 50.0% | 50.0% | 5 |
| npc:archivist+registrarx2+rumormonger+surveyor | 42 | 0.30 | 1.90 | +0.07 (2) | +0.19 (4) | −0.14 (1) | 33.3% | 16.7% | 11 |
| npc:gravedigger+registrar+seer | 23 | 0.29 | 1.08 | – | +0.41 (4) | −0.18 (3) | 0.0% | 41.7% | 8 |
| npc:archivist+dowser+registrar | 23 | 0.29 | 0.83 | +0.74 (3) | +0.16 (2) | −0.48 (2) | 60.0% | 60.0% | 7 |
| npc:lamplighter+rumormonger | 15 | 0.29 | 1.23 | – | +0.10 (2) | −0.07 (3) | 0.0% | 50.0% | 1 |
| npc:alibi+magistratex2+registrar+rumormonger+sighting+surveyor | 37 | 0.29 | 1.49 | – | – | −0.05 (1) | – | – | 12 |
| npc:confessor+sighting | 14 | 0.28 | 0.77 | +0.07 (2) | – | – | 100.0% | 33.3% | 2 |
| npc:registrar+rumormonger+surveyor | 50 | 0.28 | 1.50 | – | +0.07 (1) | −0.17 (7) | 0.0% | 40.0% | 4 |
| npc:archivist+clerk+registrar | 59 | 0.26 | 1.98 | – | +0.14 (7) | −0.18 (6) | 0.0% | 28.6% | 15 |
| npc:dowserx2+nightwatch+rumormonger | 17 | 0.26 | 1.50 | – | +0.06 (5) | −0.08 (2) | 0.0% | 34.0% | 1 |
| npc:archivist+clerk+confessorx3+dowserx2+magistratex3+psychologist | 15 | 0.26 | 0.85 | – | – | – | – | – | 4 |
| npc:confessor+dowser+rumormonger+seer+surveyor | 30 | 0.26 | 1.18 | – | – | – | – | – | 13 |
| npc:dowserx2+magistrate+rumormonger | 26 | 0.26 | 1.00 | +0.54 (4) | – | – | 100.0% | 41.7% | 7 |
| npc:dowser+magistrate+nightwatch | 26 | 0.26 | 0.83 | +0.33 (1) | +0.09 (1) | – | 50.0% | 25.0% | 13 |
| npc:clerk+gravedigger+rumormonger+seer | 10 | 0.25 | 0.80 | +0.10 (2) | – | – | 100.0% | 75.0% | 4 |
| npc:claim+dowser | 45 | 0.25 | 1.79 | +0.07 (3) | +0.10 (8) | −0.12 (4) | 27.3% | 22.8% | 11 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 318.1 | 568.8 | 807.4 |
| 10 NPCs, passive | 103.8 | 222.9 | 797.9 |

Slowest seeds: 100112 (10 NPCs bot, 807 s), 100047 (10 NPCs bot, 803 s), 100043 (10 NPCs passive, 798 s), 100068 (10 NPCs bot, 772 s), 100132 (10 NPCs bot, 731 s), 100007 (10 NPCs bot, 710 s), 100076 (10 NPCs bot, 696 s), 100100 (10 NPCs bot, 683 s), 100001 (10 NPCs bot, 679 s), 100053 (10 NPCs bot, 675 s), 100133 (10 NPCs bot, 638 s), 100114 (10 NPCs bot, 621 s), 100139 (10 NPCs bot, 620 s), 100035 (10 NPCs bot, 614 s), 100021 (10 NPCs bot, 611 s), 100049 (10 NPCs bot, 577 s), 100004 (10 NPCs bot, 569 s), 100032 (10 NPCs bot, 563 s), 100024 (10 NPCs bot, 562 s), 100033 (10 NPCs bot, 562 s)

