# Balance sweep report

Records: 497 games, 3 failed, 0 stuck (left out of the rates). Commit(s): `3b3072d51b`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 497 | 67.4% (63.2%–71.4%) | 4.30 | 0.72 | 2.00 | 2.50 | 4.6% | 0.12 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 8.26 | 13.2% | 22.6% | 3.44 | 11.6% | 10.6% | 8.6% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=497)

- The Demon's host was executed.: 335 (67.4%)
- Only two townsfolk remain and the Demon still walks among them.: 130 (26.2%)
- No good soul remains.: 32 (6.4%)
- Demon evidence on the board: 99.8% of games; good win rate 67.3% of 496
- Demon evidence reachable: 75.1% of games; good win rate 66.0% of 373
- Neither: 0.2% of games; good win rate 100.0% of 1
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, bot insight 1.0

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| dowser | 188 | 78.2% | 309 | 60.8% | +17.4 (+9.3 to +25.4) **\*** |
| nightwatch | 165 | 75.2% | 332 | 63.6% | +11.6 (+3.2 to +20.0) **\*** |
| magistrate | 97 | 58.8% | 400 | 69.5% | -10.7 (-21.5 to +0.0) |
| confessor | 128 | 60.2% | 369 | 69.9% | -9.8 (-19.4 to -0.1) **\*** |
| seer | 109 | 60.6% | 388 | 69.3% | -8.8 (-19.0 to +1.5) |
| executor | 83 | 60.2% | 414 | 68.8% | -8.6 (-20.0 to +2.8) |
| monitor | 121 | 72.7% | 376 | 65.7% | +7.0 (-2.2 to +16.3) |
| martyr | 111 | 62.2% | 386 | 68.9% | -6.7 (-16.9 to +3.4) |
| chronicler | 100 | 63.0% | 397 | 68.5% | -5.5 (-16.0 to +5.0) |
| surveyor | 262 | 65.3% | 235 | 69.8% | -4.5 (-12.7 to +3.7) |
| rumormonger | 292 | 69.2% | 205 | 64.9% | +4.3 (-4.1 to +12.7) |
| gravedigger | 180 | 65.0% | 317 | 68.8% | -3.8 (-12.4 to +4.9) |
| psychologist | 81 | 70.4% | 416 | 66.8% | +3.5 (-7.4 to +14.5) |
| sexton | 100 | 65.0% | 397 | 68.0% | -3.0 (-13.4 to +7.4) |
| lamplighter | 142 | 69.0% | 355 | 66.8% | +2.3 (-6.8 to +11.3) |
| warden | 135 | 68.9% | 362 | 66.9% | +2.0 (-7.2 to +11.2) |
| medium | 160 | 68.8% | 337 | 66.8% | +2.0 (-6.8 to +10.8) |
| veteran | 115 | 68.7% | 382 | 67.0% | +1.7 (-8.0 to +11.4) |
| registrar | 242 | 66.9% | 255 | 67.8% | -0.9 (-9.1 to +7.3) |
| augur | 112 | 67.0% | 385 | 67.5% | -0.6 (-10.5 to +9.3) |
| archivist | 262 | 67.6% | 235 | 67.2% | +0.3 (-7.9 to +8.6) |
| clerk | 294 | 67.3% | 203 | 67.5% | -0.1 (-8.5 to +8.2) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling | 260 | 71.5% | 237 | 62.9% | +8.7 (+0.4 to +16.9) **\*** |
| poisoner | 240 | 65.0% | 257 | 69.6% | -4.6 (-12.9 to +3.6) |
| scion | 237 | 65.8% | 260 | 68.8% | -3.0 (-11.3 to +5.2) |
| revenant | 257 | 66.9% | 240 | 67.9% | -1.0 (-9.2 to +7.3) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| ill_omened | 126 | 76.2% | 371 | 64.4% | +11.8 (+2.9 to +20.7) **\*** |
| delusional | 135 | 60.0% | 362 | 70.2% | -10.2 (-19.7 to -0.7) **\*** |
| unrequited | 112 | 61.6% | 385 | 69.1% | -7.5 (-17.6 to +2.6) |
| marked | 124 | 71.8% | 373 | 66.0% | +5.8 (-3.4 to +15.1) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 5 night-walkers | 85 | 77.6% | 412 | 65.3% | +12.4 (+2.4 to +22.3) **\*** |
| 4 night-walkers | 178 | 62.4% | 319 | 70.2% | -7.9 (-16.6 to +0.8) |
| 3 night-walkers | 234 | 67.5% | 263 | 67.3% | +0.2 (-8.0 to +8.5) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 294 | 3.3 | 9.5% | 10.5% | 95.6% |
| rumormonger | 292 | 3.5 | 7.2% | 12.0% | 97.6% |
| surveyor | 262 | 3.2 | 11.1% | 13.0% | 94.3% |
| archivist | 262 | 2.9 | 15.6% | 14.1% | 95.0% |
| registrar | 242 | 2.7 | 29.3% | 9.5% | 88.8% |
| dowser | 188 | 2.2 | 46.3% | 8.5% | 92.6% |
| gravedigger | 180 | 2.4 | 38.3% | 9.4% | 91.7% |
| nightwatch | 165 | 1.9 | 60.0% | 5.5% | 85.5% |
| medium | 160 | 2.6 | 27.5% | 11.9% | 88.8% |
| lamplighter | 142 | 2.0 | 44.4% | 7.0% | 79.6% |
| warden | 135 | 2.4 | 34.8% | 8.1% | 85.9% |
| confessor | 128 | 2.4 | 35.9% | 8.6% | 93.0% |
| monitor | 121 | 2.6 | 28.1% | 3.3% | 87.6% |
| veteran | 115 | 4.2 | 3.5% | 7.8% | 94.8% |
| augur | 112 | 2.6 | 30.4% | 3.6% | 88.4% |
| martyr | 111 | 3.0 | 9.9% | 9.0% | 91.0% |
| seer | 109 | 2.2 | 43.1% | 6.4% | 89.0% |
| chronicler | 100 | 3.0 | 11.0% | 12.0% | 86.0% |
| sexton | 100 | 2.8 | 23.0% | 13.0% | 75.0% |
| magistrate | 97 | 2.9 | 22.7% | 7.2% | 90.7% |
| executor | 83 | 2.8 | 24.1% | 10.8% | 88.0% |
| psychologist | 81 | 2.6 | 24.7% | 7.4% | 81.5% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 116 | 68 | 0.0% | 68.1% |
| surveyor | 104 | 17 | 3.8% | 65.4% |
| archivist | 97 | 22 | 4.1% | 60.8% |
| gravedigger | 93 | 22 | 2.2% | 66.7% |
| dowser | 86 | 25 | 0.0% | 68.6% |
| clerk | 84 | 22 | 2.4% | 72.6% |
| rumormonger | 84 | 18 | 7.1% | 70.2% |
| lamplighter | 83 | 57 | 0.0% | 67.5% |
| medium | 71 | 44 | 1.4% | 64.8% |
| registrar | 70 | 15 | 1.4% | 74.3% |
| nightwatch | 69 | 36 | 0.0% | 65.2% |
| psychologist | 68 | 12 | 0.0% | 55.9% |
| magistrate | 66 | 14 | 0.0% | 74.2% |
| seer | 65 | 22 | 0.0% | 64.6% |
| executor | 61 | 14 | 0.0% | 60.7% |
| warden | 59 | 52 | 1.7% | 74.6% |
| augur | 54 | 11 | 0.0% | 51.9% |
| chronicler | 52 | 17 | 0.0% | 71.2% |
| monitor | 37 | 9 | 0.0% | 73.0% |
| martyr | 22 | 0 | 0.0% | 68.2% |
| veteran | 10 | 0 | 0.0% | 60.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|

## Watch list (Michael, Dec 13)

The items under "Watch in the next sweeps" in docs/balance_sweep.md, with the reference figure where there is one. Claim worth is the public record's (Evil.public_claim_value), the Warden kept apart. Records from before the watch are skipped.

### 10 NPCs, bot insight 1.0 (n=497)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 39 | 15.4% | – |
| One kill night survived | 216 | 38.0% | 36% |
| Two or more | 88 | 52.3% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 685 | 399 | 58.2% | 65% |
| Mid claim (worth 3) | 1052 | 447 | 42.5% | 41% |
| Low claim (worth 2) | 352 | 113 | 32.1% | – |
| Claim worth nothing now (spent, Martyr, ...) | 2798 | 357 | 12.8% | – |
| The Warden | 132 | 67 | 50.8% | 22% |
| Never claimed | 3019 | 230 | 7.6% | 8% |

- Strong good claimants hanged: 47 of 630 (7.5%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.72 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 126, Minion 118, both 0, neither 113 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 371 (0.17 a day across the town; reference about 0.4). Good askers naming evil: 265 of 297 (89.2%) (reference 81%).
- Lookouts kept by the player (bot cells only): 1319; saw someone 891; saw the Demon 453.
- Vouches for a claim: 0.34 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.33 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 47.
- Readings about others doubted: 0.60 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 27.05 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.07 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 220 of 348 (63.2%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 1746 kill choices (45 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 136 of 1701 (8.0%), and to spare its Demon frame in 351 of 1701 (20.6%).
- Evil reworking a made-up reading: 56 of 3049 (1.8%) of the checked readings (3101 made up, 52 never checked). Of the rest: kept 2580, slipped through unnoticed 192, held back 214, told true instead 7.
- "I lost the thread" in answer to a presented case: 633 of 15234 (4.2%) of fresh hearings ("that doesn't square with what I know": 103, apart).
- Spare the Delusional (smarter evil 3.1): evil took 110 kill candidates to be Delusional, 60 of 110 (54.5%) of them rightly; it saw through 60 of 369 (16.3%) of the real Delusional's candidacies. The spare changed the pick 13 times; 6 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 10 claimants poisoned (10 after a wrong poisoned reading, 0 after only true clears), declined 12, broke off 0. Kept poisoned 7 nights; of the 6 readings shared from them, 6 of 6 (100.0%) misled. Killed all the same while kept: 4.
- A failed kill's penalty lifted once its protector was gone: 6 candidacies; the Demon went back for them 5 times.
- Reading an unclaimed walker (smarter evil 3.5): 65 kill candidacies carried the walker bonus. Really a walking gift: 57 of 65 (87.7%); the Unrequited: 2; anything else: 6. The bonus changed the pick 21 times; 28 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 36 opportunities in 497 games (0.07 a game, 0.02 per evil soul); evil took 21 of 36 (58.3%). Told by gossip 11 times, at the meeting 19. Listeners noticed the swap 0 times (and an honest relay clashed 0 times).
- Contesting a relayed dead reading (Michael, Dec 21) in 497 games: no answers. Evil had 0 chances to answer a true relay and took 0.
- Backing the Demon's walking claim (Michael, Dec 22) in 497 games: the Demon told the town a walking story in 68; a Minion had 21 nights it could back one and backed 3, telling the town of 3. Good souls caught it lying 0 times. In games with a backing the Demon was hanged in 0 and the backer in 2.
- A faked quiet night (Michael, Dec 22) in 497 games: evil held a Warden or Veteran bluff in 74, had 44 nights it could fake, and faked 18 (Warden 17, Veteran 1; 13 the Demon's own bluff). The bluffer claimed the gift in 18, was hanged within two days in 7, and evil won 5. The good's mean suspicion of the bluffer went 0.17 -> 0.33 from the fake to the end, and their trust 0.50 -> 0.24.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.201, good 0.119, evil/good 1.68× (target about 1.5×, #1106). Of all accusations: evil 1099 of 2814 (39.1%), good 1258 of 4538 (27.7%). Evil borrowed the town's reason: 958; held its tongue: 1170.
- The Revenant as evil's frame (#1107): dealt in 257 game(s); evil switched to it in 257 of 257 (100.0%); hanged in 107, with its curse ready in 100; evil won 85 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 719 of 18482 (3.9%) of good votes (4030 carried the preference); in 290 of 497 (58.4%) games.

**Case reach by badge** (each listener's first hearing of a presented case)

| Badge | Hearings | Accept / partial / reject | Mean move toward the claim | Moved against | Cards push against | Voted on the target that day | Voted yes | Of those votes, near the line |
|---|---|---|---|---|---|---|---|---|
| strong | 1156 | 927 / 148 / 81 | +0.185 | 1.5% | 16.6% | 1105 | 91.0% | 3.4% |
| damning | 29 | 18 / 9 / 2 | +0.133 | 0.0% | 6.9% | 29 | 100.0% | 0.0% |
| moderate | 1869 | 1155 / 459 / 255 | +0.121 | 1.8% | 9.8% | 1657 | 80.1% | 7.5% |
| weak | 3413 | 510 / 1377 / 1526 | +0.031 | 1.5% | 3.2% | 2000 | 52.3% | 11.0% |
| contradicts | 44 | 4 / 13 / 27 | +0.025 | 4.5% | 4.5% | 37 | 75.7% | 2.7% |
| ungraded | 2487 | 1215 / 162 / 1110 | +0.046 | 10.1% | 0.0% | 2456 | 83.0% | 4.6% |
| none | 1718 | 172 / 556 / 990 | +0.020 | 6.5% | 2.9% | 1414 | 76.4% | 7.7% |

Near-the-line carry is a stand-in (no dry votes): of the listeners who voted on the case's target the same day, how many voted yes and how many sat within 0.05 of the line. It shows who was carried, not a before and after.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 133 | 616 | 4.63 |
| damning | 5 | 23 | 4.60 |
| moderate | 351 | 1391 | 3.96 |
| weak | 668 | 1741 | 2.61 |
| contradicts | 160 | 313 | 1.96 |
| none | 1755 | 3528 | 2.01 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| lamplighter | 333 | 31.2% | 14.4% |
| nightwatch | 298 | 11.7% | – |
| dowser | 280 | 36.8% | 27.6% |
| seer | 237 | 16.9% | 50.0% |
| gravedigger | 125 | 44.8% | – |
| surveyor | 106 | 29.2% | 50.0% |
| archivist | 98 | 0.0% | – |
| clerk | 85 | 3.5% | – |

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=497 games, 16605 good votes)

- Yes: 7936 (47.8%). Close: 1299 (7.8%). Pivotal: 2709 (16.3%); close and pivotal: 259 (1.6%).
- After a case about the nominee that day: 7281 votes, 5139 (70.6%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 7445 | 1292 |
| shared_execution_priority | 976 | 173 |
| prefers_block | 719 | 256 |
| town_pressure | 559 | 116 |
| player_votes_yes | 445 | 105 |
| self_nomination | 191 | 6 |
| revenant_curse | 95 | 19 |
| player_votes_no | 82 | 15 |
| gravedigger_wants_hanging | 42 | 4 |
| ill_omened_cost | 21 | 3 |
| trusts_nominee | 18 | 6 |
| distrusts_nominator | 10 | 5 |
| resentment | 4 | 2 |

## The belief model at the vote, and the killer's traces

For each good voter's ballot, the voter's chance that the nominee is evil as the judge weighs it and as the voter acts on it (after the acting squash, the badge lift and the player's words), from the refresh the vote read (tools/sweep_taps.gd). Killer traces: each searched kill scene's place-trace left by the killer, and whether the town could see that the killer fits it (their work, or a haunt the player had learned by the end; a passing walker's trace is left out).

### 10 NPCs, bot insight 1.0 (n=497 games, 16268 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.032, mean size 0.045. On opposite sides of even odds: 961 (5.9%), the acting value the higher in 62.
- On evil nominees (9677 ballots): judge 0.698, acting 0.658.
- On good nominees (6591 ballots): judge 0.445, acting 0.424.
- Searched killer place-traces: 1432. The killer's match visible to the town: 873 (61.0%); only through a haunt no card shows: 559 (39.0%); no match at all: 0 (0.0%).

## Where rapport, credibility and NPC trust come from

Every change to the three values, by the event that made it (sim/value_tally.gd). Share of movement is the source's absolute change over the value's total; a source at 40% or more is flagged dominant, under 1% near zero. Bot and passive cells are separate: a passive player does almost nothing, so its rapport and credibility rows show the town's own drift, not "no effect". Credibility moves only at dawn, toward the track record's target; "track record: <kind>" is each kind of claim's exact share of that move, beside the pull toward the middle, the declaration offset and the clamp.

### 10 NPCs, bot insight 1.0 (n=497 games)

**Rapport (NPCs' trust in the player):** per game, net +0.494, total movement 1.945.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| the Demonologist nominated me | 20.7% | 2.68 | -0.1500 | -0.4020 |  |
| a civil conversation with the Demonologist | 17.3% | 8.41 | +0.0400 | +0.3362 |  |
| the Demonologist voted to hang me | 8.6% | 2.10 | -0.0800 | -0.1677 |  |
| the Demonologist voted to spare me | 7.1% | 3.47 | +0.0399 | +0.1384 |  |
| time softens past slights | 5.5% | 4.84 | +0.0223 | +0.1079 |  |
| the Demonologist spared <someone>, whom I trust | 5.2% | 1.69 | +0.0600 | +0.1012 |  |
| the Demonologist spared me | 4.5% | 0.60 | +0.1485 | +0.0884 |  |
| the presented reports support the argument | 4.4% | 4.26 | +0.0200 | +0.0851 |  |
| the Demonologist was proven right about <someone> | 4.3% | 0.74 | +0.1127 | +0.0839 |  |
| the Demonologist kept their word | 2.6% | 1.18 | +0.0430 | +0.0509 |  |
| the Demonologist overruled my nomination | 2.5% | 0.60 | -0.0809 | -0.0483 |  |
| shared their gift with the Demonologist | 2.3% | 1.48 | +0.0300 | +0.0445 |  |
| the Demonologist warded their door | 2.0% | 0.76 | +0.0500 | +0.0380 |  |
| the Demonologist agreed with me | 1.3% | 1.30 | +0.0200 | +0.0259 |  |
| the Demonologist offered to watch over me tonight | 1.2% | 0.75 | +0.0300 | +0.0225 |  |
| the Demonologist offered to keep watch for me tonight | 1.1% | 0.74 | +0.0298 | +0.0220 |  |
| the Demonologist disagreed with me | 1.1% | 0.72 | -0.0300 | -0.0217 |  |
| pressed with # questions today | 1.0% | 0.50 | -0.0402 | -0.0200 |  |
| the Demonologist's ward stopped the Demon at my door | 1.0% | 0.10 | +0.1998 | +0.0193 | near zero |
| the Demonologist took stock of <someone> as I do | 0.8% | 0.81 | +0.0200 | +0.0163 | near zero |
| grief: the Demonologist voted to hang <someone> | 0.7% | 0.11 | -0.1120 | -0.0128 | near zero |
| apology: the Demonologist voted to hang me | 0.6% | 0.31 | +0.0392 | +0.0122 | near zero |
| grief: the Demonologist nominated <someone> | 0.6% | 0.08 | -0.1573 | -0.0120 | near zero |
| the Demonologist took stock of <someone> otherwise | 0.5% | 0.35 | -0.0300 | -0.0106 | near zero |
| the Demonologist padded a case with thin circumstantial smears | 0.5% | 1.27 | -0.0074 | -0.0094 | near zero |
| apology: the Demonologist nominated me | 0.4% | 0.20 | +0.0375 | +0.0073 | near zero |
| apology: the Demonologist disagreed with me | 0.3% | 0.43 | +0.0150 | +0.0065 | near zero |
| the Demonologist spared <someone>, whom I suspect | 0.3% | 0.05 | -0.1000 | -0.0050 | near zero |
| the Demonologist backed hanging <someone>, an innocent friend | 0.2% | 0.07 | -0.0600 | -0.0042 | near zero |
| apology: the Demonologist overruled my nomination | 0.2% | 0.10 | +0.0384 | +0.0038 | near zero |
| pressed again before the town about night #, when they were home | 0.2% | 0.08 | -0.0407 | -0.0034 | near zero |
| apology: pressed with # questions today | 0.2% | 0.16 | +0.0201 | +0.0032 | near zero |
| the Demonologist broke my confidence at the meeting | 0.2% | 0.02 | -0.1488 | -0.0030 | near zero |
| the Demonologist broke their word | 0.1% | 0.03 | -0.0800 | -0.0024 | near zero |
| apology: grief: the Demonologist voted to hang <someone> | 0.1% | 0.04 | +0.0431 | +0.0017 | near zero |
| the presented reports argue against the claim | 0.1% | 0.05 | -0.0200 | -0.0011 | near zero |
| the Demonologist pressed me before the town without cause | 0.0% | 0.03 | -0.0300 | -0.0009 | near zero |
| the Demonologist kept my secret today | 0.0% | 0.02 | +0.0363 | +0.0008 | near zero |
| apology: the Demonologist took stock of <someone> otherwise | 0.0% | 0.04 | +0.0150 | +0.0007 | near zero |
| the Demonologist pressed me with evidence | 0.0% | 0.01 | -0.0543 | -0.0007 | near zero |
| apology: the Demonologist spared <someone>, whom I suspect | 0.0% | 0.01 | +0.0464 | +0.0007 | near zero |
| apology: grief: the Demonologist nominated <someone> | 0.0% | 0.01 | +0.0461 | +0.0006 | near zero |
| apology: the Demonologist backed hanging <someone>, an innocent friend | 0.0% | 0.02 | +0.0300 | +0.0005 | near zero |
| apology: the Demonologist broke their word | 0.0% | 0.01 | +0.0367 | +0.0004 | near zero |
| apology: the Demonologist pressed me with evidence | 0.0% | 0.01 | +0.0203 | +0.0002 | near zero |
| apology: the Demonologist broke my confidence at the meeting | 0.0% | 0.00 | +0.0540 | +0.0001 | near zero |
| apology: the Demonologist pressed me before the town without cause | 0.0% | 0.00 | +0.0113 | +0.0000 | near zero |
| apology: pressed again before the town about night #, when they were home | 0.0% | 0.00 | +0.0184 | +0.0000 | near zero |

**Credibility (the player's track record):** per game, net +0.222, total movement 0.795.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| track record: nomination | 24.1% | 6.69 | +0.0205 | +0.1372 |  |
| track record: voted to hang | 19.8% | 9.20 | +0.0074 | +0.0680 |  |
| pull toward the middle | 19.2% | 9.12 | -0.0085 | -0.0779 |  |
| track record: presented case | 18.6% | 6.56 | -0.0010 | -0.0063 |  |
| track record: direct claim (accuse or defend) | 7.8% | 2.83 | +0.0126 | +0.0357 |  |
| track record: scorched sigil | 4.4% | 0.80 | +0.0443 | +0.0353 |  |
| track record: bare nomination | 4.1% | 1.52 | +0.0134 | +0.0202 |  |
| track record: took stock at the meeting | 1.0% | 0.50 | +0.0119 | +0.0060 | near zero |
| track record: answered a question | 0.7% | 0.44 | +0.0050 | +0.0022 | near zero |
| track record: said in conversation | 0.3% | 0.16 | +0.0075 | +0.0012 | near zero |

**NPCs' trust in each other:** per game, net -2.123, total movement 10.031.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| voted to hang me | 21.3% | 21.95 | -0.0972 | -2.1346 |  |
| agreement | 17.8% | 89.38 | +0.0200 | +1.7867 |  |
| nominated me | 13.0% | 5.85 | -0.2226 | -1.3010 |  |
| accused me | 12.9% | 13.25 | -0.0977 | -1.2941 |  |
| voted to spare me | 7.7% | 25.71 | +0.0300 | +0.7706 |  |
| accused me (sighting) | 6.1% | 1.83 | -0.3352 | -0.6130 |  |
| reading confirmed (moderate) | 4.6% | 5.78 | +0.0793 | +0.4585 |  |
| private share (gossip bond) | 3.4% | 17.13 | +0.0183 | +0.3138 |  |
| reading confirmed (known) | 3.3% | 2.25 | +0.1476 | +0.3321 |  |
| accused me (reading) | 3.1% | 0.92 | -0.3357 | -0.3100 |  |
| reading confirmed (small) | 1.9% | 4.69 | +0.0400 | +0.1876 |  |
| reading about others clashed with mine | 1.9% | 0.59 | -0.3145 | -0.1867 |  |
| hid an unrequited love | 1.3% | 0.48 | -0.2781 | -0.1349 |  |
| caught lying about another | 0.7% | 0.16 | -0.4487 | -0.0713 | near zero |
| confided in (listener) | 0.5% | 0.63 | +0.0796 | +0.0504 | near zero |
| confided in (teller) | 0.3% | 0.63 | +0.0400 | +0.0253 | near zero |
| grief: nominated a friend | 0.1% | 0.13 | -0.1138 | -0.0147 | near zero |
| warden save (warden) | 0.1% | 0.10 | +0.0937 | +0.0092 | near zero |
| warden save (saved) | 0.1% | 0.07 | +0.0735 | +0.0055 | near zero |
| warden save (doubted) | 0.0% | 0.03 | -0.0476 | -0.0013 | near zero |
| warden save (withdrawn) | 0.0% | 0.01 | -0.1000 | -0.0010 | near zero |

## Marked watch

- Games with Marked dealt: 124; with an evil Marked claim: 25.
- (a) The real holder was never hanged: 22 of 25 games with an evil Marked claim; 112 of 124 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 0 | — | 0 | 0 | 0 |
| Minion | 2 | -0.224 | 0 | 2 | 2 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (497 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 10346 | 0.49 | 4.60 | +0.53 (1436) | +0.35 (1970) | −0.41 (1196) | 42.2% | 32.1% | 1672 |
| gravedigger | 8314 | 0.31 | 4.53 | +0.18 (465) | +0.15 (942) | −0.21 (887) | 33.0% | 32.3% | 3532 |
| monitor | 4142 | 0.30 | 4.72 | +0.22 (404) | +0.17 (813) | −0.21 (430) | 33.2% | 30.7% | 967 |
| archivist | 45097 | 0.29 | 4.76 | +0.61 (2144) | +0.57 (4175) | −0.19 (8783) | 33.9% | 33.6% | 11258 |
| veteran | 608 | 0.28 | 1.39 | +0.65 (40) | +0.69 (20) | −0.16 (63) | 66.7% | 60.9% | 322 |
| chronicler | 6447 | 0.26 | 4.54 | +0.31 (600) | +0.22 (739) | −0.22 (472) | 44.8% | 37.6% | 2872 |
| rumormonger | 49689 | 0.24 | 5.10 | +0.14 (9346) | +0.14 (15462) | −0.38 (2209) | 37.7% | 35.1% | 12153 |
| martyr | 2607 | 0.24 | 2.52 | – | – | −0.16 (454) | – | – | 970 |
| augur | 910 | 0.22 | 2.15 | +0.22 (59) | +0.22 (122) | −0.15 (66) | 32.6% | 35.6% | 434 |
| surveyor | 38872 | 0.22 | 5.31 | +0.22 (4711) | +0.20 (7986) | −0.18 (4612) | 37.1% | 34.3% | 9555 |
| confessor | 10661 | 0.22 | 2.43 | +0.16 (1397) | +0.15 (3252) | −0.37 (817) | 30.0% | 30.7% | 2540 |
| secret_claim | 20013 | 0.20 | 5.85 | – | – | −0.11 (3369) | – | – | 6625 |
| magistrate | 4867 | 0.20 | 2.54 | +0.21 (406) | +0.13 (801) | −0.19 (470) | 33.6% | 32.4% | 1874 |
| psychologist | 1740 | 0.16 | 1.83 | +0.36 (41) | +0.34 (93) | −0.12 (143) | 30.6% | 27.9% | 517 |
| sighting | 609 | 0.16 | 2.87 | +0.15 (34) | +0.16 (46) | −0.12 (121) | 42.5% | 33.7% | 11 |
| nightwatch | 442 | 0.15 | 1.34 | +0.26 (44) | +0.27 (64) | −0.11 (71) | 40.7% | 34.1% | 0 |
| claim | 6600 | 0.15 | 5.66 | – | – | −0.20 (148) | – | – | 371 |
| gift_hint | 5286 | 0.14 | 0.41 | +0.06 (998) | +0.06 (2024) | – | 33.0% | 32.3% | 675 |
| clerk | 26512 | 0.11 | 4.96 | +0.07 (3990) | +0.07 (7019) | −0.20 (1585) | 36.2% | 33.2% | 4970 |
| seer | 2776 | 0.11 | 7.97 | +0.09 (283) | +0.11 (722) | −0.09 (424) | 28.2% | 34.7% | 372 |
| refusal | 27 | 0.11 | 0.16 | – | – | – | – | – | 0 |
| trace | 53 | 0.08 | 0.21 | +0.09 (7) | +0.09 (17) | −0.06 (7) | 29.2% | 37.2% | 9 |
| registrar | 751 | 0.08 | 0.85 | +0.09 (14) | +0.08 (18) | −0.40 (14) | 43.8% | 56.2% | 32 |
| executor | 785 | 0.07 | 0.94 | – | +0.06 (1) | – | 0.0% | 33.3% | 10 |
| lamplighter | 19 | 0.06 | 0.06 | – | – | – | – | – | 0 |
| sexton | 19 | 0.06 | 0.07 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 6498 | 0.50 | 4.25 | +0.52 (837) | +0.37 (1336) | −0.43 (736) | 38.5% | 30.7% | 1104 |
| gravedigger | 5694 | 0.30 | 4.53 | +0.18 (318) | +0.16 (695) | −0.21 (477) | 31.4% | 31.1% | 2584 |
| monitor | 2991 | 0.28 | 4.72 | +0.22 (313) | +0.16 (658) | −0.21 (272) | 32.2% | 30.0% | 721 |
| archivist | 18071 | 0.28 | 4.76 | +0.64 (670) | +0.55 (1407) | −0.18 (2961) | 32.3% | 32.0% | 6177 |
| veteran | 395 | 0.28 | 1.39 | +0.61 (22) | +0.65 (10) | −0.18 (33) | 68.8% | 67.0% | 239 |
| chronicler | 3900 | 0.27 | 4.27 | +0.33 (292) | +0.22 (430) | −0.22 (250) | 40.4% | 34.2% | 1877 |
| rumormonger | 19011 | 0.25 | 5.10 | +0.15 (2863) | +0.14 (5017) | −0.35 (744) | 36.3% | 34.2% | 6523 |
| augur | 495 | 0.23 | 2.15 | +0.25 (28) | +0.24 (54) | −0.17 (30) | 34.1% | 37.0% | 264 |
| martyr | 1390 | 0.23 | 2.52 | – | – | −0.16 (199) | – | – | 608 |
| confessor | 7758 | 0.22 | 2.43 | +0.16 (987) | +0.15 (2478) | −0.41 (558) | 28.5% | 29.7% | 1909 |
| surveyor | 14684 | 0.22 | 5.31 | +0.22 (1416) | +0.19 (2595) | −0.18 (1463) | 35.3% | 33.5% | 5136 |
| secret_claim | 9704 | 0.20 | 5.68 | – | – | −0.11 (1296) | – | – | 4039 |
| magistrate | 3458 | 0.20 | 2.54 | +0.19 (293) | +0.14 (587) | −0.20 (294) | 33.3% | 32.3% | 1386 |
| psychologist | 1096 | 0.16 | 1.80 | +0.41 (29) | +0.30 (53) | −0.12 (76) | 35.4% | 27.0% | 369 |
| sighting | 602 | 0.16 | 2.87 | +0.15 (33) | +0.16 (46) | −0.12 (120) | 41.8% | 33.7% | 11 |
| claim | 2964 | 0.16 | 5.31 | – | – | −0.20 (98) | – | – | 301 |
| nightwatch | 429 | 0.16 | 1.34 | +0.26 (44) | +0.27 (64) | −0.11 (67) | 40.7% | 34.1% | 0 |
| gift_hint | 2034 | 0.13 | 0.41 | +0.06 (304) | +0.06 (719) | – | 29.7% | 29.5% | 415 |
| clerk | 9187 | 0.12 | 4.96 | +0.08 (1064) | +0.08 (2086) | −0.20 (469) | 33.8% | 31.3% | 2520 |
| seer | 1852 | 0.11 | 7.97 | +0.09 (162) | +0.12 (479) | −0.09 (285) | 25.3% | 32.6% | 226 |
| refusal | 27 | 0.11 | 0.16 | – | – | – | – | – | 0 |
| registrar | 455 | 0.08 | 0.85 | +0.11 (6) | +0.09 (5) | −0.37 (9) | 54.5% | 68.2% | 26 |
| trace | 53 | 0.08 | 0.21 | +0.09 (7) | +0.09 (17) | −0.06 (7) | 29.2% | 37.2% | 9 |
| executor | 375 | 0.07 | 0.94 | – | +0.06 (1) | – | 0.0% | 33.3% | 8 |
| sexton | 11 | 0.06 | 0.07 | – | – | – | – | – | 0 |
| lamplighter | 19 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 39.6% / 36.6% (6362) | – | 22.7% / 24.1% (1518) | – | 24.4% of 1932 | 27.9% of 977 | 1006 (−0.69) / 237 (+0.29) | 256 (−0.31) / 200 (+1.26) |
| archivist | 46.5% / 36.2% (1423) | 0.0% / 34.9% (82) | 1.4% / 21.2% (572) | – | 32.9% of 6172 | 30.6% of 2366 | 461 (−0.15) / 92 (+0.28) | 115 (−0.09) / 124 (+0.36) |
| surveyor | 43.5% / 37.2% (2766) | 12.2% / 36.1% (82) | 17.5% / 24.5% (1163) | – | 29.8% of 3351 | 30.0% of 1194 | 504 (−0.06) / 14 (+0.25) | 209 (−0.06) / 28 (+0.85) |
| secret_claim | – | – | – | – | 40.1% of 1219 | 24.2% of 3332 | 0 / 313 (+0.62) | 0 / 801 (+0.93) |
| clerk | 43.4% / 35.6% (1941) | 23.7% / 34.8% (198) | 17.3% / 22.3% (1011) | – | 13.0% of 1219 | 41.9% of 583 | 971 (−0.06) / 139 (+0.22) | 355 (−0.07) / 89 (+0.36) |
| confessor | 40.4% / 35.1% (1373) | 38.3% / 42.5% (47) | 20.2% / 25.8% (2045) | – | 27.7% of 896 | 47.9% of 572 | 242 (−0.21) / 103 (+0.44) | 422 (−0.19) / 47 (+0.86) |
| dowser | 49.1% / 33.3% (1427) | 7.2% / 33.0% (69) | 19.5% / 24.8% (677) | – | 21.6% of 2255 | 30.4% of 588 | 139 (−0.24) / 12 (+0.52) | 44 (−0.07) / 15 (+0.54) |
| gravedigger | 46.2% / 45.3% (411) | 29.2% / 29.2% (120) | 19.3% / 19.4% (482) | – | 31.9% of 1049 | 23.5% of 537 | 198 (−0.12) / 30 (+1.59) | 184 (−0.11) / 33 (+1.78) |
| chronicler | 46.7% / 39.5% (503) | – | 26.0% / 22.0% (219) | – | 30.5% of 570 | 21.7% of 351 | 183 (−0.40) / 45 (+0.27) | 84 (−0.28) / 68 (+1.00) |
| magistrate | 46.9% / 38.9% (420) | 38.7% / 47.2% (31) | 19.6% / 24.8% (429) | – | 29.0% of 656 | 32.2% of 295 | 116 (−0.12) / 7 (+0.26) | 69 (−0.07) / 31 (+0.26) |
| monitor | 39.5% / 35.3% (656) | 22.2% / 34.3% (9) | 17.0% / 18.6% (306) | – | 31.1% of 614 | 27.0% of 263 | 163 (−0.88) / 95 (+0.34) | 58 (−0.61) / 69 (+1.56) |
| claim | – | – | – | – | 52.1% of 117 | 25.0% of 148 | 37 (−0.07) / 1557 (+0.13) | 81 (−0.08) / 723 (+0.23) |
| gift_hint | 38.8% / 38.9% (340) | – | 25.2% / 24.9% (683) | – | – | – | 300 (−0.31) / 0 | 285 (−0.33) / 0 |
| seer | 32.5% / 34.3% (455) | 31.8% / 41.5% (44) | 0.0% / 24.3% (142) | – | 35.5% of 670 | 33.8% of 71 | 137 (−0.17) / 22 (+0.50) | 1 (−0.05) / 26 (+0.11) |
| martyr | – | – | – | – | 29.7% of 522 | 41.5% of 41 | 19 (−0.07) / 117 (+0.64) | 0 / 10 (+0.57) |
| psychologist | 56.7% / 40.5% (30) | – | 23.1% / 19.3% (52) | – | 25.9% of 147 | 19.7% of 193 | 97 (−0.10) / 6 (+0.11) | 168 (−0.08) / 30 (+0.31) |
| sighting | 42.4% / 35.5% (66) | 100.0% / 33.3% (1) | 14.3% / 14.3% (7) | 60.0% / 37.5% (5) | 33.3% of 300 | 22.2% of 63 | 0 / 74 (+0.27) | 4 (−0.63) / 46 (+0.31) |
| augur | 40.0% / 44.7% (40) | – | 28.6% / 29.7% (42) | – | 37.5% of 56 | 26.5% of 34 | 19 (−0.49) / 14 (+0.23) | 17 (−0.59) / 9 (+0.31) |
| registrar | 54.5% / 68.2% (11) | – | – | – | 75.0% of 12 | 0.0% of 2 | 273 (−0.06) / 4 (+0.21) | 113 (−0.07) / 0 |
| nightwatch | 44.1% / 35.5% (93) | – | 20.0% / 25.0% (15) | – | 26.5% of 215 | 16.7% of 60 | 29 (−0.21) / 3 (+0.34) | 11 (−0.28) / 3 (+0.06) |
| veteran | 68.8% / 67.0% (32) | – | – | – | 34.4% of 90 | 40.0% of 5 | 26 (−0.42) / 0 | 3 (−0.47) / 0 |
| executor | – | – | 0.0% / 33.3% (1) | – | – | – | 238 (−0.06) / 0 | 109 (−0.06) / 0 |
| trace | – | – | – | 29.2% / 37.2% (24) | – | – | – | – |
| refusal | – | – | – | – | – | – | 0 / 8 (+0.14) | 0 / 19 (+0.10) |
| lamplighter | – | – | – | – | – | – | 10 (−0.06) / 0 | 9 (−0.06) / 0 |
| sexton | – | – | – | – | – | – | 11 (−0.06) / 0 | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibix6+lamplighterx3+nightwatchx3+sightingx9+tracex2 | 17 | 2.74 | 5.04 | – | – | – | – | – | 4 |
| item:alibix5+nightwatchx2+sightingx10 | 18 | 2.66 | 4.07 | – | – | −2.71 (2) | – | – | 0 |
| item:alibix2+lamplighterx4+nightwatchx3+refusalx4+sightingx4 | 17 | 2.49 | 4.48 | – | – | – | – | – | 5 |
| item:alibix3+nightwatchx2+refusal+sightingx3+trace | 34 | 2.44 | 4.84 | – | – | −2.87 (4) | – | – | 4 |
| item:alibix2+lamplighter+nightwatchx3+refusal+sightingx4+trace | 17 | 2.38 | 6.47 | – | – | – | – | – | 0 |
| item:alibix8+nightwatchx3+sightingx6+trace | 18 | 2.34 | 5.05 | – | – | – | – | – | 2 |
| item:alibix10+nightwatchx4+refusal+sightingx8+trace | 18 | 2.33 | 4.79 | – | +0.27 (1) | – | 0.0% | 0.0% | 4 |
| item:alibix6+nightwatchx3+refusal+sightingx7+trace | 18 | 2.30 | 5.23 | – | – | −1.43 (2) | – | – | 4 |
| item:alibix3+lamplighterx2+nightwatchx2+sightingx6 | 18 | 2.28 | 5.06 | – | – | −1.82 (1) | – | – | 2 |
| core:chronicler+clerk+dowserx3+lamplighter+nightwatchx2+refusal+registrarx2+rumormonger+sightingx5+surveyor+tracex2 | 18 | 2.25 | 5.13 | – | – | – | – | – | 0 |
| item:alibix6+lamplighterx2+nightwatchx2+sightingx11 | 26 | 2.24 | 3.99 | – | – | – | – | – | 0 |
| item:alibix5+lamplighterx3+nightwatchx3+sightingx4+trace | 36 | 2.24 | 5.01 | – | – | – | – | – | 8 |
| core:alibix5+archivist+clerk+dowserx2+gravedigger+nightwatchx2+rumormonger+sightingx9+trace+veteran | 18 | 2.23 | 4.96 | – | – | – | – | – | 2 |
| item:alibix5+lamplighterx4+nightwatchx3+sightingx5+tracex2 | 18 | 2.16 | 4.23 | – | – | – | – | – | 4 |
| item:alibix7+nightwatchx4+refusal+sightingx7+tracex2 | 18 | 2.11 | 4.99 | – | – | – | – | – | 4 |
| item:alibix2+lamplighterx3+nightwatchx3+refusal+sightingx3+trace | 17 | 2.06 | 4.90 | – | – | −2.15 (2) | – | – | 3 |
| item:alibix4+nightwatchx3+refusal+sightingx6+trace | 18 | 2.05 | 3.37 | – | – | – | – | – | 5 |
| item:alibix2+lamplighterx2+nightwatchx3+refusalx2+sightingx7+trace | 18 | 2.05 | 4.44 | – | – | – | – | – | 2 |
| item:alibix3+lamplighter+nightwatchx2+refusal+sightingx2 | 18 | 1.95 | 4.65 | – | – | −0.67 (2) | – | – | 2 |
| item:alibix5+nightwatchx2+sightingx6 | 18 | 1.93 | 3.64 | – | – | −2.12 (3) | – | – | 2 |
| item:alibix4+nightwatchx4+refusalx2+sightingx8 | 18 | 1.91 | 3.03 | – | – | −2.52 (2) | – | – | 0 |
| item:alibix4+nightwatchx2+sightingx7 | 18 | 1.90 | 4.42 | – | – | −2.45 (2) | – | – | 1 |
| item:alibix4+nightwatchx4+sightingx4+trace | 27 | 1.89 | 8.16 | – | – | −2.17 (3) | – | – | 2 |
| item:alibix5+nightwatchx4+refusal+sightingx5 | 25 | 1.88 | 3.74 | – | +2.80 (2) | −2.60 (2) | 0.0% | 50.0% | 1 |
| item:alibix6+nightwatch+refusal+sightingx12+tracex2 | 17 | 1.87 | 5.63 | – | – | – | – | – | 2 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:chronicler+dowserx4+registrar | 13 | 0.82 | 3.71 | – | – | – | – | – | 5 |
| player:claim+contextx4+refusal+sightingx2+trace | 10 | 0.58 | 1.27 | – | – | – | – | – | 0 |
| player:claim+contextx3+seer+sighting+trace | 11 | 0.54 | 1.50 | +0.06 (1) | +0.06 (2) | – | 33.3% | 31.7% | 0 |
| player:claim+contextx4+coverage+nightwatch+trace | 10 | 0.48 | 0.71 | – | – | – | – | – | 3 |
| npc:dowserx2+magistrate+rumormonger | 17 | 0.46 | 1.94 | – | +0.07 (1) | – | 0.0% | 0.0% | 6 |
| player:claim+nightwatch+sighting | 13 | 0.46 | 0.82 | – | – | – | – | – | 0 |
| player:alibi+claim+nightwatch+refusalx2+sighting | 13 | 0.42 | 0.53 | – | – | – | – | – | 0 |
| npc:archivist+gravedigger+rumormonger | 10 | 0.40 | 1.70 | – | – | −0.37 (2) | – | – | 2 |
| npc:lamplighterx2+nightwatchx2+rumormonger | 36 | 0.38 | 2.06 | +0.27 (6) | +0.14 (1) | – | 85.7% | 39.5% | 2 |
| npc:magistrate+sighting | 13 | 0.37 | 1.04 | +0.81 (1) | +0.18 (1) | – | 50.0% | 41.7% | 7 |
| npc:archivist+augurx4+nightwatchx2+rumormonger | 14 | 0.36 | 0.88 | +0.16 (1) | – | −0.05 (1) | 100.0% | 100.0% | 7 |
| npc:confessorx3+dowser | 11 | 0.36 | 1.42 | – | – | −0.65 (1) | – | – | 4 |
| npc:dowser+rumormonger+seerx2 | 16 | 0.34 | 1.62 | – | – | −0.21 (2) | – | – | 5 |
| npc:dowser+lamplighter+nightwatchx2+trace | 34 | 0.34 | 3.17 | +0.10 (4) | – | −0.06 (1) | 100.0% | 23.8% | 8 |
| npc:confessor+magistrate+registrar+trace | 26 | 0.34 | 1.25 | +0.08 (1) | +0.24 (3) | −0.41 (5) | 25.0% | 41.7% | 5 |
| npc:clerk+dowser+nightwatchx2 | 39 | 0.33 | 1.60 | +0.07 (1) | +0.12 (8) | −0.28 (6) | 11.1% | 16.7% | 5 |
| npc:archivist+dowser+executor+nightwatchx3+registrar+rumormonger+seer | 57 | 0.33 | 2.08 | +0.24 (3) | – | −0.23 (1) | 100.0% | 66.7% | 12 |
| npc:dowser+rumormonger+sighting | 37 | 0.32 | 1.43 | – | +0.08 (1) | −0.17 (18) | 0.0% | 75.0% | 0 |
| player:alibi+archivist+confessor+refusal | 20 | 0.30 | 1.01 | – | +0.07 (2) | −0.06 (2) | 0.0% | 33.3% | 3 |
| npc:chronicler+magistrate | 14 | 0.29 | 1.48 | +0.60 (4) | +0.07 (1) | −0.14 (1) | 80.0% | 33.3% | 4 |
| npc:archivist+chronicler+confessorx2+nightwatchx3+registrarx2 | 18 | 0.29 | 0.85 | +0.12 (1) | – | −0.53 (1) | 100.0% | 66.7% | 5 |
| player:contextx3+dowser+sighting+trace | 18 | 0.28 | 0.68 | – | +0.06 (7) | – | 0.0% | 23.3% | 9 |
| player:claim+clerk+refusal+sighting | 17 | 0.28 | 0.49 | – | – | −0.06 (1) | – | – | 0 |
| player:context+dowser+refusal+registrar+sighting | 15 | 0.28 | 0.81 | – | +0.19 (2) | – | 0.0% | 12.5% | 1 |
| npc:archivist+clerk+confessorx2+dowserx2+executor+gravedigger | 24 | 0.28 | 1.24 | +0.56 (4) | – | – | 100.0% | 41.7% | 2 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 3 — seeds 100132 (timeout), 100057 (timeout), 100068 (timeout)
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 361.3 | 743.7 | 1492.8 |

Slowest seeds: 100304 (10 NPCs bot, 1493 s), 100190 (10 NPCs bot, 1412 s), 100301 (10 NPCs bot, 1342 s), 100241 (10 NPCs bot, 1311 s), 100274 (10 NPCs bot, 1282 s), 100282 (10 NPCs bot, 1281 s), 100268 (10 NPCs bot, 1181 s), 100150 (10 NPCs bot, 1159 s), 100210 (10 NPCs bot, 1136 s), 100294 (10 NPCs bot, 1136 s), 100158 (10 NPCs bot, 1126 s), 100450 (10 NPCs bot, 1102 s), 100078 (10 NPCs bot, 1097 s), 100073 (10 NPCs bot, 1068 s), 100121 (10 NPCs bot, 1050 s), 100074 (10 NPCs bot, 1036 s), 100046 (10 NPCs bot, 1031 s), 100215 (10 NPCs bot, 1029 s), 100119 (10 NPCs bot, 1021 s), 100162 (10 NPCs bot, 1020 s)

