# Balance sweep report

Records: 14 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `407f13311b`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, passive | 14 | 28.6% (11.7%–54.6%) | 4.79 | 1.57 | 1.07 | 3.33 | 0.0% | 0.21 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, passive | 11.86 | 9.6% | 32.5% | 5.64 | 31.6% | 29.4% | 23.5% |

### End reasons and solvability

**10 NPCs, passive** (n=14)

- No good soul remains.: 8 (57.1%)
- The Demon's host was executed.: 4 (28.6%)
- Only two townsfolk remain and the Demon still walks among them.: 2 (14.3%)
- Demon evidence on the board: 78.6% of games; good win rate 27.3% of 11
- Demon evidence reachable: 100.0% of games; good win rate 28.6% of 14
- Neither: 0.0% of games; good win rate –
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, passive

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

### 10 NPCs, passive (n=14)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 1 | 0.0% | – |
| One kill night survived | 9 | 33.3% | 36% |
| Two or more | 1 | 100.0% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 25 | 15 | 60.0% | 65% |
| Mid claim (worth 3) | 21 | 10 | 47.6% | 41% |
| Low claim (worth 2) | 9 | 1 | 11.1% | – |
| Claim worth nothing now (spent, Martyr, ...) | 97 | 16 | 16.5% | – |
| The Warden | 4 | 3 | 75.0% | 22% |
| Never claimed | 104 | 12 | 11.5% | 8% |

- Strong good claimants hanged: 6 of 23 (26.1%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 1.57 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 10, Minion 10, both 0, neither 2 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 0 (0.00 a day across the town; reference about 0.4). Good askers naming evil: – (none) (reference 81%).
- Lookouts kept by the player (bot cells only): 0; saw someone 0; saw the Demon 0.
- Vouches for a claim: 0.36 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.43 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 0.
- Readings about others doubted: 0.64 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 20.93 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.14 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 4 of 10 (40.0%) (target about 65%, #966).

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, passive (n=14 games, 616 good votes)

- Yes: 241 (39.1%). Close: 59 (9.6%). Pivotal: 117 (19.0%); close and pivotal: 12 (1.9%).
- After a case about the nominee that day: 0 votes, – of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 241 | 59 |
| shared_execution_priority | 50 | 6 |
| town_pressure | 46 | 8 |
| player_votes_no | 16 | 6 |
| prefers_block | 12 | 2 |
| self_nomination | 12 | 1 |
| gravedigger_wants_hanging | 2 | 0 |
| trusts_nominee | 1 | 0 |
| revenant_curse | 1 | 0 |
| resentment | 1 | 1 |

## Marked watch

- Games with Marked dealt: 4; with an evil Marked claim: 2.
- (a) The real holder was never hanged: 1 of 2 games with an evil Marked claim; 3 of 4 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 0 | — | 0 | 0 | 0 |
| Minion | 1 | — | 0 | 1 | 1 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (14 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| monitor | 67 | 0.68 | 3.60 | +0.11 (2) | +0.10 (4) | −0.37 (13) | 33.3% | 37.5% | 8 |
| gravedigger | 88 | 0.53 | 4.39 | +0.22 (4) | +0.22 (2) | −0.35 (8) | 66.7% | 66.7% | 36 |
| chronicler | 168 | 0.37 | 2.04 | +0.39 (15) | +0.30 (23) | −0.20 (2) | 39.5% | 30.4% | 80 |
| secret_claim | 305 | 0.30 | 5.25 | – | – | −0.16 (61) | – | – | 102 |
| archivist | 1429 | 0.29 | 2.28 | +0.74 (30) | +0.60 (165) | −0.18 (374) | 15.4% | 36.1% | 312 |
| claim | 257 | 0.29 | 4.92 | – | – | −0.29 (12) | – | – | 35 |
| rumormonger | 1581 | 0.27 | 4.11 | +0.16 (358) | +0.16 (504) | −0.50 (92) | 41.5% | 40.1% | 333 |
| surveyor | 943 | 0.26 | 4.92 | +0.25 (101) | +0.22 (171) | −0.18 (122) | 37.1% | 32.9% | 194 |
| confessor | 152 | 0.26 | 1.93 | +0.20 (26) | +0.15 (38) | −0.37 (17) | 40.6% | 38.4% | 30 |
| augur | 45 | 0.25 | 0.64 | +0.25 (7) | +0.13 (9) | −0.17 (2) | 43.8% | 44.7% | 19 |
| magistrate | 254 | 0.22 | 2.30 | +0.36 (40) | +0.23 (34) | −0.23 (33) | 54.1% | 46.2% | 65 |
| dowser | 401 | 0.22 | 2.67 | +0.45 (50) | +0.38 (44) | −0.16 (88) | 53.2% | 43.4% | 44 |
| sighting | 22 | 0.14 | 0.76 | +0.07 (1) | +0.16 (2) | −0.13 (6) | 33.3% | 37.5% | 0 |
| clerk | 919 | 0.14 | 1.13 | +0.09 (184) | +0.08 (265) | −0.32 (37) | 41.0% | 35.7% | 161 |
| nightwatch | 13 | 0.11 | 0.14 | – | – | – | – | – | 0 |
| seer | 141 | 0.10 | 0.24 | +0.07 (26) | +0.06 (48) | −0.13 (21) | 35.1% | 38.9% | 6 |
| sexton | 1 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| registrar | 17 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| executor | 10 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| psychologist | 5 | 0.08 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| monitor | 66 | 0.67 | 3.60 | +0.11 (2) | +0.10 (4) | −0.37 (13) | 33.3% | 37.5% | 8 |
| gravedigger | 88 | 0.53 | 4.39 | +0.22 (4) | +0.22 (2) | −0.35 (8) | 66.7% | 66.7% | 36 |
| chronicler | 98 | 0.39 | 2.01 | +0.50 (6) | +0.30 (12) | – | 33.3% | 26.0% | 53 |
| archivist | 555 | 0.30 | 2.12 | +0.76 (14) | +0.64 (50) | −0.18 (133) | 21.9% | 40.0% | 173 |
| secret_claim | 171 | 0.29 | 5.04 | – | – | −0.16 (28) | – | – | 77 |
| rumormonger | 655 | 0.27 | 4.11 | +0.17 (141) | +0.16 (159) | −0.48 (36) | 47.0% | 43.3% | 193 |
| surveyor | 325 | 0.26 | 4.32 | +0.26 (30) | +0.21 (48) | −0.18 (33) | 38.5% | 35.8% | 108 |
| dowser | 183 | 0.25 | 2.67 | +0.40 (26) | +0.46 (20) | −0.20 (37) | 56.5% | 45.2% | 32 |
| confessor | 147 | 0.24 | 1.93 | +0.20 (26) | +0.15 (38) | −0.37 (17) | 40.6% | 38.4% | 25 |
| magistrate | 226 | 0.23 | 2.30 | +0.36 (36) | +0.23 (32) | −0.25 (28) | 52.9% | 46.5% | 62 |
| claim | 119 | 0.22 | 4.32 | – | – | −0.19 (4) | – | – | 29 |
| augur | 26 | 0.21 | 0.64 | +0.14 (4) | +0.14 (6) | −0.28 (1) | 40.0% | 45.3% | 12 |
| clerk | 284 | 0.14 | 1.13 | +0.08 (43) | +0.08 (74) | −0.29 (16) | 36.8% | 35.5% | 62 |
| sighting | 22 | 0.14 | 0.76 | +0.07 (1) | +0.16 (2) | −0.13 (6) | 33.3% | 37.5% | 0 |
| nightwatch | 13 | 0.11 | 0.14 | – | – | – | – | – | 0 |
| seer | 59 | 0.11 | 0.23 | +0.09 (10) | +0.06 (16) | −0.15 (9) | 38.5% | 39.4% | 5 |
| sexton | 1 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| registrar | 16 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| executor | 10 | 0.08 | 0.08 | – | – | – | – | – | 0 |
| psychologist | 5 | 0.08 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 48.8% / 46.7% (244) | – | 39.3% / 28.5% (56) | – | 42.5% of 80 | 6.7% of 30 | 36 (−0.62) / 7 (+0.37) | 7 (−0.37) / 2 (+2.31) |
| archivist | 37.8% / 48.3% (37) | 0.0% / 40.2% (4) | 0.0% / 26.5% (23) | – | 47.6% of 145 | 41.9% of 117 | 8 (−0.30) / 2 (+0.36) | 9 (−0.08) / 6 (+0.17) |
| surveyor | 63.3% / 48.2% (30) | – | 22.9% / 28.1% (48) | – | 33.3% of 57 | 30.4% of 46 | 15 (−0.06) / 0 | 18 (−0.07) / 3 (+2.90) |
| clerk | 46.5% / 38.1% (71) | – | 21.7% / 31.5% (46) | – | 4.0% of 25 | 60.0% of 25 | 34 (−0.08) / 3 (+0.37) | 15 (−0.08) / 3 (+0.44) |
| magistrate | 58.1% / 47.8% (62) | – | 0.0% / 33.3% (6) | – | 34.4% of 64 | 40.0% of 15 | 12 (−0.06) / 0 | 5 (−0.06) / 0 |
| dowser | 56.5% / 45.2% (46) | – | – | – | 39.8% of 93 | – | 12 (−0.06) / 0 | – |
| secret_claim | – | – | – | – | 100.0% of 3 | 35.2% of 71 | 0 / 1 (+0.66) | 0 / 19 (+1.27) |
| confessor | 53.8% / 41.6% (39) | – | 20.0% / 33.3% (25) | – | 30.8% of 39 | 100.0% of 5 | 5 (−0.07) / 4 (+0.25) | 5 (−0.06) / 0 |
| claim | – | – | – | – | 20.0% of 10 | 25.0% of 8 | 0 / 53 (+0.15) | 1 (−0.08) / 18 (+0.59) |
| chronicler | 42.9% / 33.5% (14) | – | 0.0% / 0.0% (4) | – | 0.0% of 6 | 0.0% of 10 | 7 (−0.53) / 0 | 1 (−0.23) / 3 (+0.78) |
| gravedigger | – | – | 66.7% / 66.7% (6) | – | – | 22.2% of 36 | – | 3 (−0.07) / 7 (+3.15) |
| monitor | 33.3% / 37.5% (6) | – | – | – | 50.0% of 2 | 28.6% of 42 | 2 (−1.46) / 0 | 0 / 6 (+3.56) |
| seer | 38.5% / 39.4% (26) | – | – | – | 40.9% of 22 | – | 6 (−0.18) / 0 | – |
| augur | 33.3% / 42.2% (6) | – | 50.0% / 50.0% (4) | – | 33.3% of 3 | – | 1 (−0.64) / 0 | 0 / 0 |
| sighting | 33.3% / 37.5% (3) | – | – | – | 54.5% of 11 | 0.0% of 1 | 0 / 3 (+0.31) | 0 / 4 (+0.07) |
| registrar | – | – | – | – | – | – | – | 16 (−0.08) / 0 |
| nightwatch | – | – | – | – | – | 0.0% of 10 | – | 0 / 3 (+0.05) |
| executor | – | – | – | – | – | – | 10 (−0.08) / 0 | – |
| psychologist | – | – | – | – | – | – | 3 (−0.08) / 0 | 2 (−0.08) / 0 |
| sexton | – | – | – | – | – | – | 1 (−0.08) / 0 | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| core:alibi+archivist+augur+confessorx3+dowserx2+gravedigger+location+magistratex2+monitorx2+rumormonger+sightingx5+surveyor | 9 | 3.01 | 4.73 | – | – | – | – | – | 1 |
| core:alibix3+archivist+claimx2+confessorx2+dowserx2+magistrate+rumormonger+sightingx4+surveyorx2 | 9 | 2.59 | 5.50 | – | – | – | – | – | 0 |
| core:alibix5+chronicler+lamplighterx2+magistratex2+nightwatch+rumormonger+seerx2+sightingx4+surveyorx2 | 8 | 2.23 | 5.44 | – | +0.32 (2) | – | 0.0% | 0.0% | 0 |
| core:alibi+archivist+augur+confessorx3+dowserx2+gravedigger+locationx2+magistratex2+monitorx2+rumormonger+sightingx4 | 9 | 2.14 | 5.13 | – | – | – | – | – | 1 |
| core:alibix5+chronicler+lamplighterx2+magistratex3+nightwatch+rumormonger+seerx2+sightingx4+surveyorx2 | 8 | 2.04 | 5.33 | – | +0.12 (1) | – | 0.0% | 0.0% | 1 |
| core:alibix3+chronicler+clerk+dowserx3+gravedigger+nightwatchx3+sightingx8+wardenx2 | 7 | 1.92 | 4.60 | – | – | – | – | – | 0 |
| core:alibi+archivist+confessorx3+dowserx2+monitorx2+rumormonger+sightingx3 | 9 | 1.88 | 4.18 | – | – | – | – | – | 2 |
| core:alibix3+archivist+chronicler+clerk+dowserx4+gravediggerx2+nightwatchx3+sightingx5+surveyor | 7 | 1.87 | 3.81 | – | – | – | – | – | 1 |
| core:alibix4+claimx2+confessorx3+dowserx2+magistratex2+monitor+rumormonger+sightingx7+surveyorx2 | 8 | 1.81 | 3.78 | – | – | – | – | – | 0 |
| core:alibix4+archivist+chronicler+clerk+dowserx4+gravediggerx2+nightwatchx3+sightingx7+surveyor+warden | 7 | 1.68 | 4.36 | – | – | – | – | – | 0 |
| core:confessorx3+dowserx2+psychologistx3+registrarx4 | 9 | 1.63 | 3.35 | – | +1.34 (1) | −3.35 (1) | 0.0% | 50.0% | 4 |
| core:archivist+augurx2+confessorx2+dowserx2+locationx4+magistrate+monitorx2+rumormonger+sightingx3+surveyor | 9 | 1.62 | 2.92 | +1.74 (1) | – | – | 100.0% | 100.0% | 1 |
| core:alibi+archivist+confessorx2+dowserx2+magistrate+sightingx4+surveyorx2 | 9 | 1.61 | 6.64 | – | +1.81 (1) | – | 0.0% | 0.0% | 1 |
| item:alibix5+lamplighterx2+nightwatch+sightingx4 | 33 | 1.54 | 3.32 | – | – | −1.89 (2) | – | – | 7 |
| core:alibix5+archivist+augurx3+clerk+dowserx3+locationx10+nightwatchx3+rumormonger+sightingx7 | 9 | 1.53 | 2.83 | – | – | – | – | – | 2 |
| core:alibix4+archivist+chronicler+clerk+dowserx3+gravedigger+nightwatchx3+sightingx6+surveyor+warden | 7 | 1.50 | 3.65 | – | – | – | – | – | 0 |
| item:alibi+lamplighterx2+nightwatch+sightingx4 | 16 | 1.45 | 3.10 | – | – | −1.19 (1) | – | – | 4 |
| core:alibix3+clerk+lamplighterx3+magistratex3+monitorx3+sightingx6+surveyor | 9 | 1.45 | 3.84 | – | – | −0.48 (1) | – | – | 1 |
| item:alibix4+nightwatchx4+sightingx2 | 9 | 1.44 | 2.61 | – | – | −1.53 (1) | – | – | 2 |
| core:alibix3+archivist+chronicler+clerk+dowserx3+gravedigger+nightwatchx3+sightingx7+surveyor | 8 | 1.43 | 3.00 | – | – | – | – | – | 0 |
| core:alibix4+claim+lamplighterx2+rumormonger+seerx2+sightingx3+surveyorx2 | 9 | 1.39 | 5.31 | +1.02 (1) | +0.97 (2) | – | 33.3% | 33.3% | 1 |
| item:alibix3+nightwatchx3+sighting | 9 | 1.35 | 2.66 | – | – | −1.23 (1) | – | – | 2 |
| item:alibix3+nightwatchx3+sightingx2 | 9 | 1.34 | 2.66 | – | – | −1.15 (1) | – | – | 2 |
| item:alibix3+nightwatchx3+sightingx8+wardenx2 | 6 | 1.34 | 3.07 | – | – | – | – | – | 0 |
| item:lamplighterx3+nightwatchx3+sightingx3 | 6 | 1.32 | 2.99 | – | – | – | – | – | 2 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:dowserx2 | 6 | 0.47 | 1.49 | – | +0.85 (2) | −0.31 (2) | 0.0% | 50.0% | 1 |
| npc:confessor+dowser+lamplighterx3+registrarx3+rumormonger | 20 | 0.33 | 1.91 | – | +1.05 (4) | – | 0.0% | 0.0% | 6 |
| npc:confessorx2+rumormonger | 12 | 0.31 | 1.58 | +0.13 (1) | +0.06 (1) | −0.61 (1) | 50.0% | 50.0% | 5 |
| npc:dowser+registrarx2 | 6 | 0.31 | 0.77 | – | +0.14 (1) | −0.15 (1) | 0.0% | 50.0% | 2 |
| npc:chronicler+dowserx2+registrarx2 | 17 | 0.31 | 0.66 | +0.61 (1) | – | −0.11 (2) | 100.0% | 50.0% | 5 |
| npc:clerk+dowserx2+registrar+rumormonger+surveyor | 48 | 0.31 | 1.39 | +0.10 (3) | +0.09 (3) | – | 50.0% | 31.9% | 8 |
| npc:archivist+clerk+confessorx3+dowserx2+magistratex3+psychologist | 15 | 0.26 | 0.85 | – | – | – | – | – | 4 |
| npc:dowserx2+rumormonger | 11 | 0.24 | 1.19 | – | +1.19 (1) | −0.26 (2) | 0.0% | 60.0% | 3 |
| npc:clerk+dowser | 4 | 0.19 | 0.40 | – | – | – | – | – | 2 |
| npc:registrar+surveyor | 14 | 0.17 | 0.52 | – | – | −0.09 (2) | – | – | 3 |
| npc:archivist+dowserx2+rumormonger | 33 | 0.16 | 0.54 | +0.09 (2) | +0.07 (2) | −0.07 (3) | 50.0% | 40.0% | 5 |
| npc:lamplighterx2+nightwatchx3+rumormonger | 13 | 0.16 | 0.44 | +0.14 (1) | – | −0.13 (3) | 100.0% | 60.0% | 2 |
| npc:dowserx2+magistrate | 6 | 0.14 | 0.43 | +0.07 (2) | +0.10 (1) | −0.43 (1) | 66.7% | 50.0% | 1 |
| npc:dowser+nightwatch | 32 | 0.14 | 0.51 | +0.08 (9) | – | −0.07 (2) | 100.0% | 63.7% | 10 |
| npc:confessor+dowserx2+rumormonger | 23 | 0.13 | 0.56 | +0.12 (5) | +0.08 (1) | −0.12 (2) | 83.3% | 65.0% | 2 |
| npc:gravedigger+rumormonger | 1 | 0.13 | 0.13 | – | – | – | – | – | 0 |
| npc:archivist+clerk+dowser | 8 | 0.12 | 0.24 | – | – | −0.15 (4) | – | – | 3 |
| npc:clerk+lamplighterx2+nightwatchx2+registrarx2+rumormonger+surveyor | 40 | 0.11 | 0.29 | +0.06 (6) | +0.14 (5) | −0.06 (1) | 54.5% | 66.7% | 1 |
| npc:archivist+clerk+dowser+psychologist+surveyor | 8 | 0.11 | 0.28 | – | – | −0.28 (1) | – | – | 5 |
| npc:confessor+dowser | 5 | 0.10 | 0.16 | +0.12 (2) | – | – | 100.0% | 50.0% | 1 |
| npc:magistratex2+surveyor | 16 | 0.10 | 0.21 | +0.09 (1) | +0.08 (1) | – | 50.0% | 29.2% | 5 |
| npc:archivist+dowser | 14 | 0.10 | 0.34 | – | +0.05 (1) | – | 0.0% | 20.0% | 1 |
| npc:confessorx3+dowser+magistratex2 | 3 | 0.10 | 0.11 | – | – | – | – | – | 2 |
| npc:archivist+confessorx2+dowserx2 | 7 | 0.10 | 0.22 | +0.08 (1) | +0.08 (1) | – | 50.0% | 37.5% | 0 |
| npc:dowser+nightwatchx2 | 13 | 0.10 | 0.33 | +0.07 (4) | – | −0.33 (1) | 100.0% | 55.0% | 0 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: 10 NPCs, passive: 228 (first 100031, 100032, 100033, 100034, 100035, 100036, 100037, 100038, 100039, 100040)
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, passive | 120.0 | 189.5 | 213.6 |

Slowest seeds: 100090 (10 NPCs passive, 214 s), 100030 (10 NPCs passive, 210 s), 100241 (10 NPCs passive, 190 s), 100270 (10 NPCs passive, 184 s), 100060 (10 NPCs passive, 156 s), 100151 (10 NPCs passive, 140 s), 100180 (10 NPCs passive, 132 s), 100271 (10 NPCs passive, 108 s), 100240 (10 NPCs passive, 99 s), 100120 (10 NPCs passive, 98 s), 100061 (10 NPCs passive, 91 s), 100150 (10 NPCs passive, 84 s), 100121 (10 NPCs passive, 63 s), 100091 (10 NPCs passive, 54 s)

