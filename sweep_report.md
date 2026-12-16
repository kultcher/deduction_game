# Balance sweep report

Records: 5 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `407f13311b`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 5 | 100.0% (56.6%–100.0%) | 2.40 | 0.20 | 1.60 | 1.80 | 20.0% | 0.00 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 4.00 | 5.0% | 15.0% | 2.00 | 10.0% | 10.0% | 10.0% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=5)

- The Demon's host was executed.: 5 (100.0%)
- Demon evidence on the board: 100.0% of games; good win rate 100.0% of 5
- Demon evidence reachable: 80.0% of games; good win rate 100.0% of 4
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

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|

## Watch list (Michael, Dec 13)

The items under "Watch in the next sweeps" in docs/balance_sweep.md, with the reference figure where there is one. Claim worth is the public record's (Evil.public_claim_value), the Warden kept apart. Records from before the watch are skipped.

### 10 NPCs, bot insight 1.0 (n=5)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 0 | – | – |
| One kill night survived | 0 | – | 36% |
| Two or more | 0 | – | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 2 | 2 | 100.0% | 65% |
| Mid claim (worth 3) | 5 | 3 | 60.0% | 41% |
| Low claim (worth 2) | 3 | 0 | 0.0% | – |
| Claim worth nothing now (spent, Martyr, ...) | 11 | 1 | 9.1% | – |
| The Warden | 0 | 0 | – | 22% |
| Never claimed | 24 | 1 | 4.2% | 8% |

- Strong good claimants hanged: 0 of 4 (0.0%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.20 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 0, Minion 0, both 0, neither 1 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 2 (0.17 a day across the town; reference about 0.4). Good askers naming evil: 1 of 1 (100.0%) (reference 81%).
- Lookouts kept by the player (bot cells only): 4; saw someone 3; saw the Demon 2.
- Vouches for a claim: 0.20 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.00 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 0.
- Readings about others doubted: 0.00 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 14.80 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.00 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 1 of 4 (25.0%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=5 games, 109 good votes)

- Yes: 59 (54.1%). Close: 5 (4.6%). Pivotal: 8 (7.3%); close and pivotal: 0 (0.0%).
- After a case about the nominee that day: 38 votes, 37 (97.4%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 58 | 6 |
| shared_execution_priority | 6 | 0 |
| town_pressure | 6 | 0 |
| player_votes_yes | 4 | 0 |
| gravedigger_wants_hanging | 1 | 0 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (5 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| monitor | 54 | 0.53 | 2.64 | – | +0.95 (5) | −0.18 (6) | 0.0% | 19.3% | 18 |
| rumormonger | 323 | 0.34 | 3.79 | +0.16 (41) | +0.16 (94) | −0.34 (28) | 30.4% | 30.8% | 52 |
| sighting | 1 | 0.33 | 0.33 | +0.33 (1) | – | – | 100.0% | 33.3% | 0 |
| archivist | 397 | 0.28 | 2.97 | +0.54 (19) | +0.60 (32) | −0.19 (68) | 37.3% | 32.3% | 97 |
| dowser | 28 | 0.27 | 1.26 | +0.20 (7) | +0.18 (11) | −0.23 (2) | 38.9% | 32.9% | 1 |
| secret_claim | 189 | 0.23 | 5.13 | – | – | −0.13 (38) | – | – | 38 |
| gravedigger | 81 | 0.23 | 2.39 | +0.13 (14) | +0.14 (28) | – | 33.3% | 33.3% | 31 |
| confessor | 168 | 0.21 | 1.27 | +0.14 (14) | +0.17 (64) | −0.36 (15) | 17.9% | 26.1% | 48 |
| surveyor | 379 | 0.14 | 1.18 | +0.33 (22) | +0.20 (45) | −0.10 (68) | 32.8% | 33.4% | 75 |
| claim | 27 | 0.13 | 0.14 | – | – | – | – | – | 0 |
| gift_hint | 57 | 0.12 | 0.41 | +0.06 (14) | +0.06 (26) | – | 35.0% | 35.0% | 6 |
| clerk | 236 | 0.12 | 1.34 | +0.08 (52) | +0.08 (70) | −0.20 (5) | 42.6% | 34.0% | 43 |
| seer | 12 | 0.09 | 0.17 | – | +0.15 (4) | −0.06 (1) | 0.0% | 15.5% | 2 |
| registrar | 20 | 0.08 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| monitor | 54 | 0.53 | 2.64 | – | +0.95 (5) | −0.18 (6) | 0.0% | 19.3% | 18 |
| rumormonger | 166 | 0.39 | 3.66 | +0.15 (11) | +0.15 (25) | −0.24 (17) | 30.6% | 28.3% | 42 |
| sighting | 1 | 0.33 | 0.33 | +0.33 (1) | – | – | 100.0% | 33.3% | 0 |
| gravedigger | 45 | 0.28 | 2.39 | +0.16 (6) | +0.16 (16) | – | 27.3% | 27.3% | 19 |
| archivist | 211 | 0.27 | 2.97 | +0.43 (3) | +0.49 (17) | −0.17 (33) | 15.0% | 29.1% | 69 |
| dowser | 28 | 0.27 | 1.26 | +0.20 (7) | +0.18 (11) | −0.23 (2) | 38.9% | 32.9% | 1 |
| secret_claim | 153 | 0.25 | 5.13 | – | – | −0.14 (30) | – | – | 30 |
| confessor | 136 | 0.20 | 1.27 | +0.13 (10) | +0.17 (48) | −0.18 (11) | 17.2% | 23.6% | 40 |
| clerk | 136 | 0.13 | 1.34 | +0.09 (26) | +0.09 (37) | −0.17 (1) | 41.3% | 31.1% | 33 |
| claim | 15 | 0.13 | 0.14 | – | – | – | – | – | 0 |
| surveyor | 186 | 0.12 | 0.81 | +0.22 (3) | +0.17 (25) | −0.09 (29) | 10.7% | 29.2% | 56 |
| gift_hint | 36 | 0.12 | 0.41 | +0.06 (8) | +0.06 (16) | – | 33.3% | 33.3% | 6 |
| seer | 4 | 0.11 | 0.15 | – | +0.14 (2) | – | 0.0% | 16.7% | 1 |
| registrar | 11 | 0.08 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| archivist | 37.5% / 31.8% (8) | – | 0.0% / 27.4% (12) | – | 25.3% of 75 | 35.9% of 39 | 6 (−0.13) / 0 | 2 (−0.07) / 0 |
| surveyor | 10.7% / 29.2% (28) | – | – | – | 34.9% of 83 | – | 19 (−0.07) / 0 | – |
| rumormonger | 33.3% / 28.9% (30) | – | 16.7% / 25.0% (6) | – | 28.1% of 32 | 20.5% of 39 | 5 (−1.39) / 5 (+0.91) | 1 (−0.19) / 6 (+1.25) |
| secret_claim | – | – | – | – | – | 28.3% of 106 | – | 0 / 17 (+1.17) |
| confessor | 0.0% / 32.1% (12) | – | 21.7% / 21.4% (46) | – | 50.0% of 18 | 16.7% of 12 | 2 (−0.16) / 0 | 5 (−0.15) / 1 (+0.99) |
| clerk | 41.3% / 31.1% (63) | – | – | – | 4.0% of 25 | – | 13 (−0.08) / 2 (+0.20) | – |
| monitor | 0.0% / 19.3% (5) | – | – | – | 23.1% of 26 | – | 5 (−1.83) / 0 | – |
| gravedigger | 27.3% / 27.3% (22) | – | – | – | – | – | 4 (−0.08) / 0 | – |
| gift_hint | 33.3% / 33.3% (24) | – | – | – | – | – | 6 (−0.41) / 0 | – |
| dowser | 38.9% / 32.9% (18) | – | – | – | 22.2% of 9 | – | 0 / 0 | – |
| claim | – | – | – | – | – | – | 0 / 9 (+0.13) | 0 / 6 (+0.13) |
| registrar | – | – | – | – | – | – | 11 (−0.08) / 0 | – |
| seer | – | – | 0.0% / 16.7% (2) | – | – | – | – | 0 / 1 (+0.05) |
| sighting | 100.0% / 33.3% (1) | – | – | – | – | – | 0 / 0 | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| core:alibix4+claimx2+confessor+dowserx2+lamplighterx2+rumormongerx2+sightingx3 | 9 | 1.63 | 4.42 | – | – | – | – | – | 0 |
| core:alibix3+archivist+claimx2+clerk+confessor+dowserx2+gravedigger+lamplighterx3+refusal+rumormongerx2+secret_claim+sightingx4+surveyor+trace | 9 | 1.61 | 5.04 | – | – | – | – | – | 1 |
| core:claimx3+clerk+confessor+dowserx2+rumormongerx2 | 9 | 1.32 | 4.49 | – | – | – | – | – | 2 |
| core:archivist+claimx2+confessor+dowserx2+rumormongerx2 | 9 | 1.27 | 4.06 | – | – | – | – | – | 1 |
| core:alibi+confessorx2+dowserx2+lamplighterx3+registrarx3+rumormonger+sightingx5+trace | 9 | 1.08 | 1.91 | – | – | −0.47 (1) | – | – | 1 |
| core:dowserx2+registrarx2 | 1 | 1.02 | 1.02 | – | – | – | – | – | 1 |
| core:alibix2+nightwatchx2+registrarx2+rumormonger+sighting+surveyor | 9 | 0.97 | 2.48 | +0.63 (2) | +0.60 (2) | – | 50.0% | 40.0% | 1 |
| core:archivist+claimx2+confessor+rumormongerx2 | 9 | 0.90 | 4.06 | – | – | – | – | – | 3 |
| item:alibix5+lamplighter+nightwatch+sightingx2 | 9 | 0.84 | 2.05 | – | – | −0.55 (1) | – | – | 0 |
| item:alibix4+lamplighterx3+refusal+sightingx5+trace | 9 | 0.83 | 2.50 | – | – | – | – | – | 2 |
| item:alibix4+lamplighter+nightwatch+sightingx3 | 9 | 0.83 | 2.26 | – | – | −0.37 (1) | – | – | 0 |
| item:alibix2+lamplighter+nightwatch+sightingx2 | 9 | 0.83 | 1.98 | – | – | −0.53 (1) | – | – | 0 |
| item:alibi+lamplighter+nightwatch+sightingx2 | 8 | 0.82 | 2.21 | – | – | −0.33 (1) | – | – | 0 |
| core:alibix2+augur+confessor+locationx4+sightingx3+surveyor | 8 | 0.82 | 2.65 | – | +0.39 (2) | – | 0.0% | 0.0% | 1 |
| core:alibix4+confessor+gravedigger+lamplighterx3+refusal+sightingx5+trace | 8 | 0.80 | 2.35 | – | +0.58 (1) | – | 0.0% | 0.0% | 0 |
| item:alibix3+lamplighterx3+refusal+sightingx4+trace | 9 | 0.80 | 2.19 | – | – | – | – | – | 3 |
| item:alibi+lamplighterx3+sightingx5+trace | 7 | 0.78 | 3.94 | +0.18 (1) | – | – | 100.0% | 50.0% | 1 |
| item:alibix2+lamplighter+nightwatch+sightingx3 | 9 | 0.78 | 2.19 | – | – | −0.25 (1) | – | – | 0 |
| item:dowserx2 | 215 | 0.77 | 3.46 | +1.09 (10) | +0.40 (27) | −0.58 (23) | 27.0% | 25.8% | 67 |
| item:alibix3+lamplighter+nightwatch+sightingx2 | 9 | 0.76 | 2.25 | – | – | −0.42 (1) | – | – | 0 |
| item:alibi+lamplighterx3+sightingx4+trace | 7 | 0.76 | 3.68 | +0.33 (1) | +0.33 (1) | – | 50.0% | 50.0% | 0 |
| core:alibix2+augur+confessor+locationx2+registrarx2+rumormonger+sightingx4+surveyor | 9 | 0.72 | 1.58 | – | +0.75 (1) | – | 0.0% | 0.0% | 1 |
| item:alibix2+sightingx4 | 18 | 0.71 | 2.23 | – | – | −0.42 (2) | – | – | 2 |
| core:alibix2+archivist+lamplighter+monitor+nightwatch+registrarx2+sightingx3 | 8 | 0.67 | 1.29 | – | – | −0.06 (1) | – | – | 0 |
| item:claimx2+rumormongerx2 | 134 | 0.63 | 5.80 | – | – | −0.26 (17) | – | – | 25 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:archivist+registrar+surveyor | 15 | 0.33 | 1.09 | – | – | – | – | – | 0 |
| npc:archivist+clerk+confessor+lamplighterx3+sighting | 11 | 0.18 | 0.59 | +0.12 (2) | – | – | 100.0% | 50.0% | 4 |
| player:contextx5+dowser+location+registrar+trace | 13 | 0.16 | 0.40 | – | – | – | – | – | 5 |
| npc:confessorx2+registrar | 4 | 0.09 | 0.14 | – | +0.07 (3) | – | 0.0% | 21.7% | 0 |
| npc:archivist+confessor | 1 | 0.09 | 0.09 | – | – | – | – | – | 0 |
| player:archivist+dowser+location | 17 | 0.08 | 0.12 | +0.10 (2) | +0.07 (2) | – | 50.0% | 35.0% | 7 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: 10 NPCs, bot insight 1.0: 41 (first 100001, 100002, 100003, 100004, 100005, 100007, 100008, 100009, 100010, 100011)
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 73.0 | 166.2 | 214.1 |

Slowest seeds: 100000 (10 NPCs bot, 214 s), 100044 (10 NPCs bot, 166 s), 100045 (10 NPCs bot, 73 s), 100006 (10 NPCs bot, 64 s), 100026 (10 NPCs bot, 37 s)

