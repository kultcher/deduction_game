# Balance sweep report

Records: 300 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `ac564a34b4`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 150 | 63.3% (55.4%–70.6%) | 4.36 | 0.83 | 1.84 | 2.51 | 4.0% | 0.11 |
| 10 NPCs, passive | 150 | 32.7% (25.7%–40.5%) | 4.80 | 1.34 | 1.26 | 2.69 | 2.0% | 0.21 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 8.95 | 12.1% | 23.6% | 3.92 | 13.8% | 12.8% | 10.2% |
| 10 NPCs, passive | 10.99 | 8.3% | 35.2% | 4.99 | 22.2% | 23.0% | 20.5% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=150)

- The Demon's host was executed.: 95 (63.3%)
- Only two townsfolk remain and the Demon still walks among them.: 39 (26.0%)
- No good soul remains.: 16 (10.7%)
- Demon evidence on the board: 98.7% of games; good win rate 62.8% of 148
- Demon evidence reachable: 73.3% of games; good win rate 64.5% of 110
- Neither: 0.7% of games; good win rate 100.0% of 1
- Deal fallback (guarantees or night-walker band not met): 0 games

**10 NPCs, passive** (n=150)

- Only two townsfolk remain and the Demon still walks among them.: 52 (34.7%)
- The Demon's host was executed.: 49 (32.7%)
- No good soul remains.: 49 (32.7%)
- Demon evidence on the board: 74.7% of games; good win rate 38.4% of 112
- Demon evidence reachable: 100.0% of games; good win rate 32.7% of 150
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, bot insight 1.0

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| martyr | 38 | 52.6% | 112 | 67.0% | -14.3 (-32.4 to +3.8) |
| registrar | 68 | 55.9% | 82 | 69.5% | -13.6 (-29.1 to +1.8) |
| magistrate | 34 | 73.5% | 116 | 60.3% | +13.2 (-4.1 to +30.5) |
| monitor | 32 | 53.1% | 118 | 66.1% | -13.0 (-32.3 to +6.3) |
| confessor | 47 | 55.3% | 103 | 67.0% | -11.7 (-28.5 to +5.2) |
| nightwatch | 47 | 70.2% | 103 | 60.2% | +10.0 (-6.1 to +26.2) |
| gravedigger | 55 | 69.1% | 95 | 60.0% | +9.1 (-6.6 to +24.8) |
| augur | 39 | 69.2% | 111 | 61.3% | +8.0 (-9.1 to +25.1) |
| sexton | 31 | 58.1% | 119 | 64.7% | -6.6 (-26.0 to +12.7) |
| archivist | 88 | 65.9% | 62 | 59.7% | +6.2 (-9.5 to +22.0) |
| dowser | 52 | 67.3% | 98 | 61.2% | +6.1 (-9.9 to +22.1) |
| rumormonger | 98 | 61.2% | 52 | 67.3% | -6.1 (-22.1 to +9.9) |
| warden | 34 | 58.8% | 116 | 64.7% | -5.8 (-24.5 to +12.9) |
| medium | 48 | 66.7% | 102 | 61.8% | +4.9 (-11.4 to +21.2) |
| seer | 38 | 60.5% | 112 | 64.3% | -3.8 (-21.7 to +14.1) |
| veteran | 33 | 60.6% | 117 | 64.1% | -3.5 (-22.3 to +15.3) |
| lamplighter | 38 | 65.8% | 112 | 62.5% | +3.3 (-14.3 to +20.8) |
| surveyor | 78 | 62.8% | 72 | 63.9% | -1.1 (-16.5 to +14.4) |
| clerk | 72 | 63.9% | 78 | 62.8% | +1.1 (-14.4 to +16.5) |
| psychologist | 32 | 62.5% | 118 | 63.6% | -1.1 (-19.9 to +17.8) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling | 80 | 67.5% | 70 | 58.6% | +8.9 (-6.5 to +24.4) |
| revenant | 79 | 60.8% | 71 | 66.2% | -5.4 (-20.8 to +10.0) |
| scion | 65 | 61.5% | 85 | 64.7% | -3.2 (-18.8 to +12.4) |
| poisoner | 76 | 63.2% | 74 | 63.5% | -0.4 (-15.8 to +15.1) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| ill_omened | 44 | 72.7% | 106 | 59.4% | +13.3 (-2.8 to +29.4) |
| marked | 39 | 69.2% | 111 | 61.3% | +8.0 (-9.1 to +25.1) |
| unrequited | 38 | 68.4% | 112 | 61.6% | +6.8 (-10.5 to +24.1) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 3 night-walkers | 71 | 59.2% | 79 | 67.1% | -7.9 (-23.4 to +7.5) |
| 4 night-walkers | 50 | 64.0% | 100 | 63.0% | +1.0 (-15.3 to +17.3) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 98 | 3.9 | 5.1% | 11.2% | 99.0% |
| archivist | 88 | 3.1 | 18.2% | 13.6% | 96.6% |
| surveyor | 78 | 3.1 | 14.1% | 19.2% | 94.9% |
| clerk | 72 | 3.2 | 12.5% | 20.8% | 94.4% |
| registrar | 68 | 2.5 | 36.8% | 5.9% | 95.6% |
| gravedigger | 55 | 2.1 | 38.2% | 12.7% | 92.7% |
| dowser | 52 | 2.0 | 55.8% | 9.6% | 90.4% |
| medium | 48 | 2.7 | 27.1% | 8.3% | 85.4% |
| confessor | 47 | 2.2 | 38.3% | 10.6% | 89.4% |
| nightwatch | 47 | 1.7 | 68.1% | 2.1% | 80.9% |
| augur | 39 | 2.5 | 25.6% | 7.7% | 84.6% |
| martyr | 38 | 3.4 | 5.3% | 13.2% | 94.7% |
| seer | 38 | 2.5 | 36.8% | 7.9% | 94.7% |
| lamplighter | 38 | 2.7 | 18.4% | 10.5% | 89.5% |
| warden | 34 | 2.6 | 38.2% | 8.8% | 94.1% |
| magistrate | 34 | 2.5 | 26.5% | 8.8% | 88.2% |
| veteran | 33 | 4.5 | 6.1% | 21.2% | 93.9% |
| psychologist | 32 | 2.7 | 21.9% | 3.1% | 90.6% |
| monitor | 32 | 3.0 | 9.4% | 3.1% | 90.6% |
| sexton | 31 | 2.8 | 22.6% | 19.4% | 83.9% |
| executor | 26 | 2.7 | 19.2% | 7.7% | 92.3% |
| chronicler | 22 | 2.9 | 13.6% | 0.0% | 72.7% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 41 | 22 | 0.0% | 65.9% |
| gravedigger | 34 | 7 | 5.9% | 73.5% |
| lamplighter | 28 | 22 | 0.0% | 71.4% |
| archivist | 28 | 8 | 0.0% | 50.0% |
| surveyor | 28 | 7 | 3.6% | 53.6% |
| registrar | 27 | 9 | 0.0% | 66.7% |
| rumormonger | 26 | 4 | 11.5% | 84.6% |
| dowser | 26 | 7 | 3.8% | 65.4% |
| clerk | 25 | 8 | 0.0% | 44.0% |
| nightwatch | 22 | 9 | 0.0% | 50.0% |
| magistrate | 19 | 8 | 0.0% | 73.7% |
| seer | 18 | 4 | 0.0% | 61.1% |
| augur | 17 | 3 | 0.0% | 41.2% |
| executor | 16 | 4 | 0.0% | 43.8% |
| warden | 16 | 15 | 0.0% | 50.0% |
| chronicler | 14 | 2 | 0.0% | 64.3% |
| psychologist | 14 | 0 | 7.1% | 50.0% |
| medium | 14 | 8 | 7.1% | 71.4% |
| monitor | 13 | 3 | 0.0% | 69.2% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

### 10 NPCs, passive

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| veteran | 33 | 18.2% | 117 | 36.8% | -18.6 (-34.4 to -2.8) **\*** |
| nightwatch | 47 | 44.7% | 103 | 27.2% | +17.5 (+0.9 to +34.1) **\*** |
| clerk | 72 | 40.3% | 78 | 25.6% | +14.6 (-0.3 to +29.5) |
| warden | 34 | 38.2% | 116 | 31.0% | +7.2 (-11.2 to +25.6) |
| monitor | 32 | 37.5% | 118 | 31.4% | +6.1 (-12.6 to +24.9) |
| registrar | 68 | 29.4% | 82 | 35.4% | -6.0 (-20.9 to +9.0) |
| dowser | 52 | 36.5% | 98 | 30.6% | +5.9 (-10.0 to +21.9) |
| gravedigger | 55 | 29.1% | 95 | 34.7% | -5.6 (-21.0 to +9.7) |
| lamplighter | 38 | 28.9% | 112 | 33.9% | -5.0 (-21.9 to +11.9) |
| martyr | 38 | 28.9% | 112 | 33.9% | -5.0 (-21.9 to +11.9) |
| surveyor | 78 | 30.8% | 72 | 34.7% | -4.0 (-19.0 to +11.1) |
| sexton | 31 | 35.5% | 119 | 31.9% | +3.6 (-15.3 to +22.4) |
| rumormonger | 98 | 31.6% | 52 | 34.6% | -3.0 (-18.9 to +12.9) |
| confessor | 47 | 34.0% | 103 | 32.0% | +2.0 (-14.3 to +18.3) |
| psychologist | 32 | 31.2% | 118 | 33.1% | -1.8 (-20.0 to +16.4) |
| seer | 38 | 31.6% | 112 | 33.0% | -1.5 (-18.6 to +15.7) |
| medium | 48 | 33.3% | 102 | 32.4% | +1.0 (-15.2 to +17.1) |
| augur | 39 | 33.3% | 111 | 32.4% | +0.9 (-16.3 to +18.1) |
| archivist | 88 | 33.0% | 62 | 32.3% | +0.7 (-14.5 to +15.9) |
| magistrate | 34 | 32.4% | 116 | 32.8% | -0.4 (-18.3 to +17.5) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| revenant | 79 | 26.6% | 71 | 39.4% | -12.9 (-27.8 to +2.1) |
| scion | 65 | 36.9% | 85 | 29.4% | +7.5 (-7.7 to +22.7) |
| poisoner | 76 | 35.5% | 74 | 29.7% | +5.8 (-9.2 to +20.8) |
| changeling | 80 | 32.5% | 70 | 32.9% | -0.4 (-15.4 to +14.7) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| marked | 39 | 17.9% | 111 | 37.8% | -19.9 (-34.9 to -4.8) **\*** |
| unrequited | 38 | 42.1% | 112 | 29.5% | +12.6 (-5.2 to +30.5) |
| ill_omened | 44 | 31.8% | 106 | 33.0% | -1.2 (-17.6 to +15.2) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 3 night-walkers | 71 | 22.5% | 79 | 41.8% | -19.2 (-33.8 to -4.7) **\*** |
| 4 night-walkers | 50 | 36.0% | 100 | 31.0% | +5.0 (-11.1 to +21.1) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| rumormonger | 98 | 3.9 | 3.1% | 23.5% | 99.0% |
| archivist | 88 | 3.3 | 19.3% | 19.3% | 98.9% |
| surveyor | 78 | 4.1 | 7.7% | 30.8% | 94.9% |
| clerk | 72 | 3.5 | 13.9% | 22.2% | 95.8% |
| registrar | 68 | 2.9 | 36.8% | 17.6% | 91.2% |
| gravedigger | 55 | 2.4 | 49.1% | 10.9% | 89.1% |
| dowser | 52 | 1.8 | 59.6% | 11.5% | 94.2% |
| medium | 48 | 2.8 | 27.1% | 18.8% | 91.7% |
| nightwatch | 47 | 2.0 | 63.8% | 6.4% | 89.4% |
| confessor | 47 | 2.4 | 36.2% | 21.3% | 93.6% |
| augur | 39 | 2.6 | 25.6% | 12.8% | 84.6% |
| martyr | 38 | 3.5 | 10.5% | 28.9% | 92.1% |
| lamplighter | 38 | 2.5 | 36.8% | 13.2% | 86.8% |
| seer | 38 | 2.6 | 47.4% | 2.6% | 89.5% |
| magistrate | 34 | 2.5 | 35.3% | 11.8% | 88.2% |
| warden | 34 | 2.9 | 29.4% | 11.8% | 91.2% |
| veteran | 33 | 4.6 | 6.1% | 45.5% | 97.0% |
| monitor | 32 | 3.0 | 12.5% | 6.2% | 90.6% |
| psychologist | 32 | 3.2 | 25.0% | 15.6% | 96.9% |
| sexton | 31 | 3.5 | 16.1% | 32.3% | 87.1% |
| executor | 26 | 3.8 | 15.4% | 11.5% | 100.0% |
| chronicler | 22 | 2.6 | 31.8% | 9.1% | 59.1% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 40 | 22 | 0.0% | 27.5% |
| gravedigger | 33 | 7 | 3.0% | 51.5% |
| lamplighter | 30 | 22 | 0.0% | 46.7% |
| surveyor | 30 | 7 | 10.0% | 40.0% |
| archivist | 29 | 8 | 0.0% | 31.0% |
| registrar | 27 | 9 | 0.0% | 40.7% |
| clerk | 27 | 8 | 3.7% | 40.7% |
| dowser | 26 | 7 | 3.8% | 53.8% |
| rumormonger | 23 | 4 | 0.0% | 47.8% |
| nightwatch | 23 | 9 | 0.0% | 17.4% |
| magistrate | 20 | 8 | 0.0% | 40.0% |
| seer | 18 | 4 | 0.0% | 44.4% |
| augur | 17 | 3 | 0.0% | 47.1% |
| executor | 16 | 4 | 0.0% | 43.8% |
| warden | 16 | 15 | 0.0% | 56.2% |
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
| 10 | 10 NPCs, bot insight 1.0 | 150 | 60 (40.0%) | 14 (9.3%) | 35 | 41 |

## Watch list (Michael, Dec 13)

The items under "Watch in the next sweeps" in docs/balance_sweep.md, with the reference figure where there is one. Claim worth is the public record's (Evil.public_claim_value), the Warden kept apart. Records from before the watch are skipped.

### 10 NPCs, bot insight 1.0 (n=150)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 18 | 5.6% | – |
| One kill night survived | 59 | 52.5% | 36% |
| Two or more | 27 | 44.4% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 214 | 130 | 60.7% | 65% |
| Mid claim (worth 3) | 328 | 126 | 38.4% | 41% |
| Low claim (worth 2) | 143 | 40 | 28.0% | – |
| Claim worth nothing now (spent, Martyr, ...) | 881 | 119 | 13.5% | – |
| The Warden | 49 | 22 | 44.9% | 22% |
| Never claimed | 846 | 60 | 7.1% | 8% |

- Strong good claimants hanged: 17 of 196 (8.7%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.83 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 38, Minion 59, both 0, neither 27 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 201 (0.31 a day across the town; reference about 0.4). Good askers naming evil: 129 of 158 (81.6%) (reference 81%).
- Lookouts kept by the player (bot cells only): 406; saw someone 255; saw the Demon 127.
- Vouches for a claim: 0.36 a game; window alibis for the nominee: 0.02 a game; other exonerations: 0.41 a game.
- Vouches caught (someone saw the subject out): 1, in 1 catches; lies about another rebutted at the meeting: 17.
- Readings about others doubted: 0.55 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 26.97 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.09 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 61 of 103 (59.2%) (target about 65%, #966).

### 10 NPCs, passive (n=150)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 10 | 20.0% | – |
| One kill night survived | 64 | 31.2% | 36% |
| Two or more | 20 | 35.0% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 227 | 144 | 63.4% | 65% |
| Mid claim (worth 3) | 379 | 162 | 42.7% | 41% |
| Low claim (worth 2) | 157 | 53 | 33.8% | – |
| Claim worth nothing now (spent, Martyr, ...) | 1003 | 167 | 16.7% | – |
| The Warden | 44 | 22 | 50.0% | 22% |
| Never claimed | 921 | 60 | 6.5% | 8% |

- Strong good claimants hanged: 25 of 202 (12.4%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 1.34 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 82, Minion 102, both 0, neither 17 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.51 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.53 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 18.
- Readings about others doubted: 0.63 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 20.00 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.11 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 61 of 103 (59.2%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=150 games, 5360 good votes)

- Yes: 2479 (46.2%). Close: 506 (9.4%). Pivotal: 957 (17.9%); close and pivotal: 92 (1.7%).
- After a case about the nominee that day: 2214 votes, 1484 (67.0%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 2349 | 470 |
| shared_execution_priority | 336 | 52 |
| town_pressure | 317 | 68 |
| prefers_block | 187 | 77 |
| player_votes_yes | 146 | 30 |
| revenant_curse | 101 | 9 |
| player_votes_no | 57 | 5 |
| self_nomination | 54 | 1 |
| trusts_nominee | 20 | 5 |
| gravedigger_wants_hanging | 15 | 1 |
| distrusts_nominator | 7 | 3 |
| ill_omened_cost | 6 | 4 |
| resentment | 5 | 2 |

### 10 NPCs, passive (n=150 games, 6032 good votes)

- Yes: 2395 (39.7%). Close: 661 (11.0%). Pivotal: 1000 (16.6%); close and pivotal: 113 (1.9%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 2379 | 561 |
| town_pressure | 479 | 127 |
| shared_execution_priority | 457 | 92 |
| player_votes_no | 241 | 35 |
| prefers_block | 158 | 24 |
| revenant_curse | 107 | 0 |
| self_nomination | 91 | 0 |
| trusts_nominee | 23 | 6 |
| gravedigger_wants_hanging | 14 | 2 |
| resentment | 8 | 3 |
| ill_omened_cost | 8 | 3 |
| distrusts_nominator | 5 | 0 |

## Marked watch

- Games with Marked dealt: 78; with an evil Marked claim: 21.
- (a) The real holder was never hanged: 18 of 21 games with an evil Marked claim; 64 of 78 Marked games in all.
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
| dowser | 5876 | 0.43 | 4.93 | +0.58 (900) | +0.33 (979) | −0.31 (806) | 47.9% | 36.1% | 845 |
| gravedigger | 4906 | 0.37 | 5.00 | +0.20 (312) | +0.16 (505) | −0.26 (526) | 38.2% | 37.0% | 2073 |
| veteran | 467 | 0.36 | 1.39 | +0.67 (24) | +0.56 (51) | −0.23 (81) | 32.0% | 47.1% | 182 |
| rumormonger | 33601 | 0.32 | 4.63 | +0.19 (6938) | +0.17 (10159) | −0.50 (1687) | 40.6% | 38.2% | 7802 |
| archivist | 31243 | 0.30 | 4.05 | +0.65 (1505) | +0.61 (2824) | −0.19 (6550) | 34.8% | 36.1% | 7709 |
| chronicler | 3020 | 0.30 | 4.03 | +0.28 (279) | +0.28 (325) | −0.19 (238) | 46.2% | 40.5% | 1328 |
| monitor | 2291 | 0.29 | 4.24 | +0.22 (281) | +0.17 (590) | −0.21 (223) | 32.3% | 31.7% | 447 |
| warden | 21 | 0.28 | 1.31 | +0.11 (5) | +0.11 (10) | – | 33.3% | 29.4% | 1 |
| secret_claim | 11676 | 0.26 | 5.75 | – | – | −0.14 (2202) | – | – | 3614 |
| martyr | 1609 | 0.25 | 2.52 | – | – | −0.16 (361) | – | – | 578 |
| augur | 459 | 0.25 | 2.10 | +0.24 (42) | +0.23 (72) | −0.18 (27) | 36.8% | 33.3% | 187 |
| confessor | 7537 | 0.24 | 3.95 | +0.18 (1038) | +0.16 (2302) | −0.44 (648) | 31.1% | 32.3% | 1730 |
| surveyor | 24045 | 0.23 | 5.38 | +0.24 (3058) | +0.22 (4668) | −0.19 (2968) | 39.6% | 36.5% | 5672 |
| magistrate | 2721 | 0.22 | 3.45 | +0.20 (245) | +0.17 (435) | −0.22 (299) | 36.0% | 36.1% | 904 |
| psychologist | 1356 | 0.21 | 2.72 | +0.40 (64) | +0.31 (38) | −0.15 (130) | 62.7% | 43.5% | 490 |
| claim | 4384 | 0.17 | 5.38 | – | – | −0.15 (169) | – | – | 449 |
| nightwatch | 253 | 0.16 | 1.42 | +0.33 (31) | +0.24 (16) | −0.13 (29) | 66.0% | 32.8% | 3 |
| sighting | 541 | 0.16 | 3.15 | +0.22 (47) | +0.19 (50) | −0.12 (73) | 48.5% | 34.5% | 48 |
| clerk | 18200 | 0.13 | 4.95 | +0.08 (3115) | +0.08 (5603) | −0.26 (969) | 35.7% | 33.5% | 3207 |
| gift_hint | 3182 | 0.12 | 0.41 | +0.06 (608) | +0.06 (1222) | – | 33.2% | 32.4% | 788 |
| refusal | 9 | 0.11 | 0.18 | – | – | – | – | – | 0 |
| seer | 1960 | 0.11 | 0.92 | +0.08 (220) | +0.10 (555) | −0.10 (322) | 28.4% | 35.2% | 169 |
| executor | 599 | 0.10 | 1.15 | – | – | – | – | – | 21 |
| registrar | 494 | 0.09 | 1.38 | +0.22 (4) | +0.22 (6) | −1.23 (1) | 40.0% | 41.7% | 3 |
| sexton | 15 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| trace | 3 | 0.08 | 0.12 | – | – | – | – | – | 3 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 3270 | 0.45 | 4.93 | +0.57 (467) | +0.36 (583) | −0.33 (424) | 44.5% | 34.4% | 533 |
| gravedigger | 3206 | 0.39 | 4.91 | +0.20 (186) | +0.16 (334) | −0.28 (305) | 35.8% | 35.2% | 1433 |
| veteran | 287 | 0.35 | 1.39 | +0.64 (15) | +0.55 (24) | −0.22 (41) | 38.5% | 53.6% | 149 |
| rumormonger | 12682 | 0.33 | 4.55 | +0.19 (2263) | +0.18 (3104) | −0.47 (590) | 42.2% | 39.7% | 4069 |
| chronicler | 1656 | 0.33 | 3.88 | +0.32 (130) | +0.30 (160) | −0.20 (122) | 44.8% | 39.8% | 805 |
| archivist | 12230 | 0.30 | 3.79 | +0.64 (480) | +0.60 (959) | −0.19 (2226) | 33.4% | 36.2% | 4136 |
| monitor | 1926 | 0.28 | 3.94 | +0.19 (241) | +0.17 (502) | −0.19 (175) | 32.4% | 31.5% | 393 |
| warden | 21 | 0.28 | 1.31 | +0.11 (5) | +0.11 (10) | – | 33.3% | 29.4% | 1 |
| martyr | 727 | 0.25 | 2.52 | – | – | −0.17 (143) | – | – | 322 |
| secret_claim | 5436 | 0.25 | 5.75 | – | – | −0.13 (846) | – | – | 2183 |
| confessor | 5545 | 0.24 | 3.95 | +0.18 (742) | +0.17 (1728) | −0.45 (483) | 30.0% | 32.1% | 1281 |
| surveyor | 9224 | 0.24 | 5.16 | +0.24 (1057) | +0.22 (1599) | −0.19 (972) | 39.8% | 37.3% | 2950 |
| augur | 291 | 0.23 | 1.96 | +0.23 (23) | +0.19 (44) | −0.17 (14) | 34.3% | 32.5% | 129 |
| magistrate | 2144 | 0.23 | 3.45 | +0.20 (203) | +0.17 (371) | −0.24 (219) | 35.4% | 35.3% | 715 |
| psychologist | 798 | 0.21 | 2.72 | +0.44 (27) | +0.31 (21) | −0.15 (67) | 56.2% | 43.7% | 337 |
| claim | 1997 | 0.18 | 5.28 | – | – | −0.15 (100) | – | – | 321 |
| nightwatch | 248 | 0.16 | 1.42 | +0.33 (31) | +0.24 (16) | −0.13 (29) | 66.0% | 32.8% | 3 |
| sighting | 529 | 0.16 | 3.15 | +0.20 (46) | +0.19 (50) | −0.12 (71) | 47.9% | 34.5% | 47 |
| clerk | 6132 | 0.14 | 4.95 | +0.09 (860) | +0.08 (1644) | −0.26 (310) | 34.3% | 32.8% | 1500 |
| gift_hint | 1259 | 0.12 | 0.41 | +0.07 (195) | +0.06 (411) | – | 32.2% | 31.7% | 453 |
| seer | 1468 | 0.12 | 0.92 | +0.09 (151) | +0.11 (409) | −0.10 (259) | 27.0% | 34.7% | 112 |
| refusal | 9 | 0.11 | 0.18 | – | – | – | – | – | 0 |
| executor | 303 | 0.10 | 1.15 | – | – | – | – | – | 13 |
| registrar | 298 | 0.10 | 1.38 | +0.22 (4) | +0.22 (6) | −1.23 (1) | 40.0% | 41.7% | 3 |
| trace | 3 | 0.08 | 0.12 | – | – | – | – | – | 3 |
| sexton | 11 | 0.08 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 44.8% / 41.6% (4584) | – | 26.6% / 28.9% (783) | – | 28.2% of 1377 | 30.5% of 662 | 750 (−0.86) / 179 (+0.44) | 157 (−0.39) / 121 (+1.83) |
| archivist | 45.9% / 40.5% (1026) | 0.0% / 38.0% (21) | 2.3% / 24.9% (392) | – | 37.3% of 4242 | 34.1% of 1607 | 373 (−0.18) / 83 (+0.37) | 100 (−0.11) / 46 (+0.34) |
| surveyor | 48.8% / 41.2% (1926) | – | 16.2% / 27.0% (730) | – | 32.5% of 2084 | 37.4% of 787 | 510 (−0.07) / 6 (+0.24) | 215 (−0.07) / 16 (+1.01) |
| clerk | 42.4% / 35.4% (1620) | 23.7% / 39.5% (173) | 18.6% / 25.3% (711) | – | 12.3% of 651 | 48.1% of 351 | 599 (−0.08) / 76 (+0.27) | 268 (−0.08) / 49 (+0.48) |
| confessor | 44.1% / 38.3% (974) | – | 20.9% / 28.0% (1496) | – | 31.1% of 810 | 55.8% of 414 | 170 (−0.16) / 86 (+0.30) | 279 (−0.12) / 35 (+0.52) |
| secret_claim | – | – | – | – | 42.8% of 766 | 27.8% of 1861 | 0 / 193 (+0.70) | 0 / 433 (+1.24) |
| dowser | 51.5% / 37.6% (777) | 28.9% / 41.2% (45) | 23.7% / 22.2% (228) | – | 26.2% of 1101 | 23.2% of 298 | 71 (−0.16) / 4 (+0.20) | 29 (−0.07) / 9 (+1.11) |
| gravedigger | 47.4% / 46.8% (209) | – | 28.0% / 27.4% (311) | – | 32.7% of 596 | 34.1% of 308 | 128 (−0.15) / 25 (+2.76) | 109 (−0.11) / 57 (+1.74) |
| magistrate | 45.7% / 38.8% (300) | 29.4% / 43.0% (17) | 23.7% / 30.9% (257) | – | 29.5% of 421 | 36.7% of 248 | 100 (−0.15) / 5 (+0.23) | 54 (−0.10) / 15 (+0.28) |
| claim | – | – | – | – | 55.1% of 118 | 29.7% of 118 | 19 (−0.08) / 984 (+0.16) | 32 (−0.08) / 405 (+0.28) |
| monitor | 38.4% / 37.9% (393) | 15.4% / 33.0% (13) | 26.1% / 24.0% (337) | – | 36.9% of 426 | 13.2% of 121 | 83 (−1.29) / 53 (+0.32) | 38 (−0.51) / 57 (+0.50) |
| chronicler | 49.0% / 42.5% (198) | – | 35.9% / 34.0% (92) | – | 33.5% of 197 | 29.3% of 191 | 82 (−0.52) / 9 (+0.20) | 42 (−0.30) / 40 (+1.14) |
| seer | 29.9% / 36.4% (478) | 60.0% / 34.2% (10) | 2.8% / 23.6% (72) | – | 39.8% of 553 | 30.9% of 97 | 59 (−0.23) / 29 (+0.45) | 3 (−0.15) / 20 (+0.15) |
| gift_hint | 41.5% / 41.3% (272) | – | 24.6% / 23.9% (334) | – | – | – | 102 (−0.41) / 0 | 98 (−0.41) / 0 |
| psychologist | 65.9% / 43.9% (41) | – | 0.0% / 42.9% (7) | – | 27.2% of 191 | 46.9% of 32 | 98 (−0.13) / 6 (+0.54) | 84 (−0.10) / 2 (+0.15) |
| martyr | – | – | – | – | 40.0% of 235 | 50.0% of 44 | 10 (−0.08) / 46 (+0.52) | 0 / 12 (+0.77) |
| sighting | 50.0% / 35.3% (86) | – | 30.0% / 27.6% (10) | – | 26.9% of 212 | 22.6% of 62 | 3 (−0.27) / 69 (+0.11) | 1 (−1.51) / 32 (+0.34) |
| executor | – | – | – | – | – | – | 192 (−0.08) / 0 | 98 (−0.08) / 0 |
| registrar | 40.0% / 33.3% (5) | 40.0% / 50.0% (5) | – | – | 0.0% of 1 | 0.0% of 1 | 185 (−0.08) / 0 | 95 (−0.08) / 0 |
| augur | 40.0% / 39.2% (30) | 0.0% / 50.0% (1) | 30.6% / 26.4% (36) | – | 29.2% of 24 | 16.1% of 31 | 10 (−0.43) / 4 (+0.27) | 16 (−0.41) / 6 (+0.37) |
| veteran | 38.5% / 53.6% (39) | – | – | – | 51.9% of 79 | – | 20 (−0.69) / 0 | – |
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
| npc:rumormonger+surveyor | 30 | 0.44 | 1.86 | +0.45 (7) | – | – | 100.0% | 49.8% | 8 |
| npc:archivist+dowserx3+monitorx3+seerx2 | 16 | 0.44 | 1.77 | +1.47 (2) | – | −0.13 (2) | 100.0% | 100.0% | 5 |
| npc:magistrate+registrar+rumormonger | 27 | 0.37 | 1.58 | – | – | −0.18 (4) | – | – | 10 |
| npc:archivist+augur+dowser | 16 | 0.35 | 1.23 | – | +0.05 (1) | −0.10 (2) | 0.0% | 50.0% | 4 |
| npc:confessor+dowser+rumormonger | 22 | 0.34 | 1.49 | +0.21 (3) | – | – | 100.0% | 61.1% | 10 |
| npc:confessor+dowser+lamplighterx3+registrarx3+rumormonger | 20 | 0.33 | 1.91 | – | +1.05 (4) | – | 0.0% | 0.0% | 6 |
| player:claim+contextx2+nightwatch+trace | 13 | 0.33 | 0.46 | – | – | – | – | – | 0 |
| npc:executor+surveyor | 10 | 0.32 | 1.53 | – | – | −0.51 (1) | – | – | 2 |
| npc:confessor+rumormonger | 15 | 0.32 | 1.58 | +1.11 (2) | – | −0.08 (1) | 100.0% | 100.0% | 8 |
| npc:archivist+registrarx2+rumormonger+surveyor | 42 | 0.30 | 1.90 | +0.07 (2) | +0.19 (4) | −0.14 (1) | 33.3% | 16.7% | 11 |
| npc:confessorx2+rumormonger | 13 | 0.29 | 1.58 | +0.13 (1) | +0.06 (1) | −0.61 (1) | 50.0% | 50.0% | 5 |
| npc:gravedigger+registrar+seer | 23 | 0.29 | 1.08 | – | +0.41 (4) | −0.18 (3) | 0.0% | 41.7% | 8 |
| player:archivist+clerk+contextx2+dowser+trace | 20 | 0.29 | 1.44 | +0.07 (1) | +0.07 (2) | – | 33.3% | 20.0% | 1 |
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

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 398.5 | 859.1 | 1778.5 |
| 10 NPCs, passive | 174.1 | 369.8 | 1405.8 |

Slowest seeds: 100001 (10 NPCs bot, 1779 s), 100043 (10 NPCs passive, 1406 s), 100112 (10 NPCs bot, 1235 s), 100100 (10 NPCs bot, 1149 s), 100007 (10 NPCs bot, 1137 s), 100076 (10 NPCs bot, 1083 s), 100035 (10 NPCs bot, 991 s), 100021 (10 NPCs bot, 971 s), 100047 (10 NPCs bot, 967 s), 100032 (10 NPCs bot, 939 s), 100068 (10 NPCs bot, 921 s), 100104 (10 NPCs bot, 900 s), 100033 (10 NPCs bot, 884 s), 100004 (10 NPCs bot, 868 s), 100013 (10 NPCs bot, 865 s), 100009 (10 NPCs bot, 861 s), 100024 (10 NPCs bot, 859 s), 100095 (10 NPCs bot, 857 s), 100015 (10 NPCs bot, 824 s), 100090 (10 NPCs bot, 805 s)

