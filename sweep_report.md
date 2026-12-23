# Balance sweep report

Records: 499 games, 1 failed, 0 stuck (left out of the rates). Commit(s): `f52cdfa8fa`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 499 | 69.7% (65.6%–73.6%) | 4.27 | 0.71 | 2.00 | 2.47 | 4.6% | 0.12 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 8.21 | 13.2% | 22.3% | 3.42 | 11.8% | 10.6% | 8.7% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=499)

- The Demon's host was executed.: 348 (69.7%)
- Only two townsfolk remain and the Demon still walks among them.: 117 (23.4%)
- No good soul remains.: 34 (6.8%)
- Demon evidence on the board: 99.8% of games; good win rate 69.7% of 498
- Demon evidence reachable: 74.3% of games; good win rate 67.9% of 371
- Neither: 0.2% of games; good win rate 100.0% of 1
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, bot insight 1.0

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| dowser | 189 | 80.4% | 310 | 63.2% | +17.2 (+9.4 to +25.0) **\*** |
| executor | 83 | 60.2% | 416 | 71.6% | -11.4 (-22.8 to -0.0) **\*** |
| seer | 110 | 61.8% | 389 | 72.0% | -10.2 (-20.3 to -0.0) **\*** |
| confessor | 129 | 62.8% | 370 | 72.2% | -9.4 (-18.9 to +0.1) |
| magistrate | 98 | 62.2% | 401 | 71.6% | -9.3 (-19.9 to +1.2) |
| warden | 136 | 76.5% | 363 | 67.2% | +9.3 (+0.6 to +17.9) **\*** |
| nightwatch | 166 | 75.3% | 333 | 67.0% | +8.3 (+0.1 to +16.6) **\*** |
| martyr | 111 | 64.0% | 388 | 71.4% | -7.4 (-17.4 to +2.6) |
| monitor | 122 | 74.6% | 377 | 68.2% | +6.4 (-2.6 to +15.5) |
| veteran | 115 | 73.9% | 384 | 68.5% | +5.4 (-3.9 to +14.7) |
| rumormonger | 292 | 71.9% | 207 | 66.7% | +5.3 (-3.0 to +13.5) |
| registrar | 242 | 67.4% | 257 | 72.0% | -4.6 (-12.7 to +3.4) |
| gravedigger | 182 | 67.6% | 317 | 71.0% | -3.4 (-11.8 to +5.0) |
| surveyor | 264 | 68.2% | 235 | 71.5% | -3.3 (-11.4 to +4.7) |
| psychologist | 81 | 71.6% | 418 | 69.4% | +2.2 (-8.5 to +13.0) |
| sexton | 100 | 68.0% | 399 | 70.2% | -2.2 (-12.4 to +8.0) |
| clerk | 295 | 69.2% | 204 | 70.6% | -1.4 (-9.6 to +6.7) |
| lamplighter | 143 | 70.6% | 356 | 69.4% | +1.2 (-7.6 to +10.1) |
| archivist | 263 | 69.2% | 236 | 70.3% | -1.1 (-9.2 to +6.9) |
| medium | 160 | 69.4% | 339 | 69.9% | -0.5 (-9.2 to +8.1) |
| chronicler | 100 | 70.0% | 399 | 69.7% | +0.3 (-9.7 to +10.4) |
| augur | 112 | 69.6% | 387 | 69.8% | -0.1 (-9.8 to +9.5) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling | 261 | 72.0% | 238 | 67.2% | +4.8 (-3.3 to +12.9) |
| scion | 239 | 68.2% | 260 | 71.2% | -3.0 (-11.0 to +5.1) |
| poisoner | 240 | 68.8% | 259 | 70.7% | -1.9 (-10.0 to +6.2) |
| revenant | 258 | 69.8% | 241 | 69.7% | +0.1 (-8.0 to +8.1) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| ill_omened | 127 | 80.3% | 372 | 66.1% | +14.2 (+5.8 to +22.6) **\*** |
| delusional | 135 | 62.2% | 364 | 72.5% | -10.3 (-19.7 to -0.9) **\*** |
| unrequited | 112 | 62.5% | 387 | 71.8% | -9.3 (-19.4 to +0.7) |
| marked | 125 | 73.6% | 374 | 68.4% | +5.2 (-3.9 to +14.2) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 5 night-walkers | 85 | 76.5% | 414 | 68.4% | +8.1 (-2.0 to +18.2) |
| 4 night-walkers | 179 | 66.5% | 320 | 71.6% | -5.1 (-13.6 to +3.4) |
| 3 night-walkers | 235 | 69.8% | 264 | 69.7% | +0.1 (-8.0 to +8.2) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 295 | 3.3 | 9.2% | 10.5% | 95.6% |
| rumormonger | 292 | 3.5 | 6.8% | 11.6% | 97.6% |
| surveyor | 264 | 3.3 | 10.2% | 13.3% | 94.3% |
| archivist | 263 | 2.9 | 16.0% | 13.3% | 94.7% |
| registrar | 242 | 2.7 | 29.8% | 9.1% | 88.4% |
| dowser | 189 | 2.1 | 47.1% | 8.5% | 92.1% |
| gravedigger | 182 | 2.4 | 38.5% | 9.3% | 90.7% |
| nightwatch | 166 | 1.9 | 59.6% | 5.4% | 85.5% |
| medium | 160 | 2.7 | 26.9% | 13.1% | 89.4% |
| lamplighter | 143 | 2.0 | 44.1% | 6.3% | 79.7% |
| warden | 136 | 2.4 | 36.0% | 6.6% | 86.8% |
| confessor | 129 | 2.4 | 35.7% | 10.1% | 93.0% |
| monitor | 122 | 2.7 | 26.2% | 4.1% | 86.9% |
| veteran | 115 | 3.9 | 3.5% | 7.0% | 94.8% |
| augur | 112 | 2.6 | 27.7% | 3.6% | 88.4% |
| martyr | 111 | 3.0 | 10.8% | 9.0% | 90.1% |
| seer | 110 | 2.2 | 42.7% | 6.4% | 89.1% |
| sexton | 100 | 2.8 | 23.0% | 13.0% | 73.0% |
| chronicler | 100 | 3.0 | 12.0% | 11.0% | 85.0% |
| magistrate | 98 | 2.9 | 23.5% | 7.1% | 90.8% |
| executor | 83 | 2.9 | 24.1% | 10.8% | 88.0% |
| psychologist | 81 | 2.5 | 24.7% | 7.4% | 81.5% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 117 | 69 | 0.0% | 69.2% |
| surveyor | 104 | 17 | 3.8% | 65.4% |
| archivist | 97 | 22 | 4.1% | 59.8% |
| gravedigger | 92 | 22 | 2.2% | 68.5% |
| dowser | 86 | 25 | 0.0% | 70.9% |
| clerk | 85 | 22 | 2.4% | 70.6% |
| rumormonger | 84 | 18 | 7.1% | 71.4% |
| lamplighter | 83 | 57 | 0.0% | 67.5% |
| medium | 71 | 44 | 1.4% | 64.8% |
| registrar | 71 | 15 | 1.4% | 76.1% |
| nightwatch | 70 | 37 | 0.0% | 62.9% |
| psychologist | 69 | 12 | 0.0% | 56.5% |
| seer | 65 | 22 | 0.0% | 64.6% |
| magistrate | 65 | 14 | 0.0% | 72.3% |
| executor | 61 | 14 | 0.0% | 59.0% |
| warden | 59 | 52 | 1.7% | 74.6% |
| augur | 54 | 11 | 0.0% | 53.7% |
| chronicler | 53 | 17 | 0.0% | 71.7% |
| monitor | 37 | 9 | 0.0% | 70.3% |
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

### 10 NPCs, bot insight 1.0 (n=499)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 42 | 16.7% | – |
| One kill night survived | 218 | 37.2% | 36% |
| Two or more | 89 | 51.7% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 685 | 395 | 57.7% | 65% |
| Mid claim (worth 3) | 1056 | 449 | 42.5% | 41% |
| Low claim (worth 2) | 354 | 112 | 31.6% | – |
| Claim worth nothing now (spent, Martyr, ...) | 2767 | 344 | 12.4% | – |
| The Warden | 133 | 69 | 51.9% | 22% |
| Never claimed | 3020 | 229 | 7.6% | 8% |

- Strong good claimants hanged: 49 of 633 (7.7%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.71 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 110, Minion 131, both 0, neither 112 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 366 (0.17 a day across the town; reference about 0.4). Good askers naming evil: 261 of 293 (89.1%) (reference 81%).
- Lookouts kept by the player (bot cells only): 1307; saw someone 888; saw the Demon 448.
- Vouches for a claim: 0.32 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.33 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 48.
- Readings about others doubted: 0.60 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 27.06 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.07 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 222 of 350 (63.4%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 1732 kill choices (44 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 129 of 1688 (7.6%), and to spare its Demon frame in 350 of 1688 (20.7%).
- Evil reworking a made-up reading: 57 of 3044 (1.9%) of the checked readings (3098 made up, 54 never checked). Of the rest: kept 2577, slipped through unnoticed 186, held back 220, told true instead 4. Lies that did little against the frame but were kept to shield a teammate: 9.
- "I lost the thread" in answer to a presented case: 618 of 15262 (4.0%) of fresh hearings ("that doesn't square with what I know": 96, apart).
- Spare the Delusional (smarter evil 3.1): evil took 113 kill candidates to be Delusional, 58 of 113 (51.3%) of them rightly; it saw through 58 of 357 (16.2%) of the real Delusional's candidacies. The spare changed the pick 13 times; 5 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 9 claimants poisoned (9 after a wrong poisoned reading, 0 after only true clears), declined 13, broke off 0. Kept poisoned 4 nights; of the 3 readings shared from them, 3 of 3 (100.0%) misled. Killed all the same while kept: 3.
- A failed kill's penalty lifted once its protector was gone: 8 candidacies; the Demon went back for them 5 times.
- Reading an unclaimed walker (smarter evil 3.5): 63 kill candidacies carried the walker bonus. Really a walking gift: 54 of 63 (85.7%); the Unrequited: 2; anything else: 7. The bonus changed the pick 21 times; 27 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 37 opportunities in 499 games (0.07 a game, 0.02 per evil soul); evil took 20 of 37 (54.1%). Told by gossip 12 times, at the meeting 18. Listeners noticed the swap 0 times (and an honest relay clashed 0 times).
- Contesting a relayed dead reading (Michael, Dec 21) in 499 games: no answers. Evil had 0 chances to answer a true relay and took 0.
- Backing the Demon's walking claim (Michael, Dec 22) in 499 games: the Demon told the town a walking story in 71; a Minion had 27 nights it could back one and backed 6, telling the town of 3. Good souls caught it lying 0 times. In games with a backing the Demon was hanged in 2 and the backer in 2.
- A faked quiet night (Michael, Dec 22) in 499 games: evil held a Warden or Veteran bluff in 72, had 43 nights it could fake, and faked 17 (Warden 16, Veteran 1; 13 the Demon's own bluff). The bluffer claimed the gift in 17, was hanged within two days in 7, and evil won 5. The good's mean suspicion of the bluffer went 0.17 -> 0.33 from the fake to the end, and their trust 0.50 -> 0.24.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.202, good 0.119, evil/good 1.70× (target about 1.5×, #1106). Of all accusations: evil 1103 of 2803 (39.4%), good 1256 of 4536 (27.7%). Evil borrowed the town's reason: 964; held its tongue: 1162.
- The Revenant as evil's frame (#1107): dealt in 258 game(s); evil switched to it in 258 of 258 (100.0%); hanged in 108, with its curse ready in 101; evil won 78 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 753 of 18474 (4.1%) of good votes (4120 carried the preference); in 294 of 499 (58.9%) games.

**Case reach by badge** (each listener's first hearing of a presented case)

| Badge | Hearings | Accept / partial / reject | Mean move toward the claim | Moved against | Cards push against | Voted on the target that day | Voted yes | Of those votes, near the line |
|---|---|---|---|---|---|---|---|---|
| strong | 1187 | 956 / 149 / 82 | +0.188 | 1.6% | 16.2% | 1140 | 91.6% | 3.1% |
| damning | 35 | 19 / 13 / 3 | +0.117 | 0.0% | 20.0% | 34 | 100.0% | 0.0% |
| moderate | 1864 | 1130 / 464 / 270 | +0.117 | 1.9% | 9.3% | 1650 | 80.3% | 7.3% |
| weak | 3377 | 503 / 1369 / 1505 | +0.031 | 1.3% | 3.3% | 1965 | 52.7% | 10.6% |
| contradicts | 45 | 1 / 15 / 29 | +0.016 | 4.4% | 6.7% | 38 | 57.9% | 7.9% |
| ungraded | 2498 | 1207 / 162 / 1129 | +0.045 | 10.2% | 0.0% | 2468 | 82.9% | 4.2% |
| none | 1735 | 181 / 572 / 982 | +0.021 | 7.2% | 2.8% | 1440 | 76.1% | 7.6% |

Near-the-line carry is a stand-in (no dry votes): of the listeners who voted on the case's target the same day, how many voted yes and how many sat within 0.05 of the line. It shows who was carried, not a before and after.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 130 | 603 | 4.64 |
| damning | 7 | 36 | 5.14 |
| moderate | 342 | 1365 | 3.99 |
| weak | 690 | 1755 | 2.54 |
| contradicts | 159 | 311 | 1.96 |
| none | 1732 | 3515 | 2.03 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| lamplighter | 331 | 31.1% | 14.4% |
| nightwatch | 294 | 12.6% | – |
| dowser | 277 | 35.7% | 27.6% |
| seer | 236 | 15.7% | 50.0% |
| gravedigger | 118 | 44.1% | – |
| surveyor | 106 | 29.2% | 50.0% |
| archivist | 98 | 0.0% | – |
| clerk | 86 | 3.5% | – |

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=499 games, 16603 good votes)

- Yes: 7932 (47.8%). Close: 1259 (7.6%). Pivotal: 2724 (16.4%); close and pivotal: 244 (1.5%).
- After a case about the nominee that day: 7314 votes, 5173 (70.7%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 7466 | 1309 |
| shared_execution_priority | 966 | 171 |
| prefers_block | 753 | 279 |
| town_pressure | 561 | 112 |
| player_votes_yes | 439 | 105 |
| self_nomination | 189 | 5 |
| revenant_curse | 91 | 19 |
| player_votes_no | 74 | 13 |
| gravedigger_wants_hanging | 40 | 3 |
| ill_omened_cost | 19 | 1 |
| trusts_nominee | 17 | 5 |
| distrusts_nominator | 10 | 6 |
| resentment | 3 | 2 |

## The belief model at the vote, and the killer's traces

For each good voter's ballot, the voter's chance that the nominee is evil as the judge weighs it and as the voter acts on it (after the acting squash, the badge lift and the player's words), from the refresh the vote read (tools/sweep_taps.gd). Killer traces: each searched kill scene's place-trace left by the killer, and whether the town could see that the killer fits it (their work, or a haunt the player had learned by the end; a passing walker's trace is left out).

### 10 NPCs, bot insight 1.0 (n=499 games, 16276 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.033, mean size 0.045. On opposite sides of even odds: 960 (5.9%), the acting value the higher in 62.
- On evil nominees (9686 ballots): judge 0.699, acting 0.659.
- On good nominees (6590 ballots): judge 0.444, acting 0.422.
- Searched killer place-traces: 1428. The killer's match visible to the town: 871 (61.0%); only through a haunt no card shows: 557 (39.0%); no match at all: 0 (0.0%).

## Where rapport, credibility and NPC trust come from

Every change to the three values, by the event that made it (sim/value_tally.gd). Share of movement is the source's absolute change over the value's total; a source at 40% or more is flagged dominant, under 1% near zero. Bot and passive cells are separate: a passive player does almost nothing, so its rapport and credibility rows show the town's own drift, not "no effect". Credibility moves only at dawn, toward the track record's target; "track record: <kind>" is each kind of claim's exact share of that move, beside the pull toward the middle, the declaration offset and the clamp.

### 10 NPCs, bot insight 1.0 (n=499 games)

**Rapport (NPCs' trust in the player):** per game, net +0.491, total movement 1.932.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| the Demonologist nominated me | 20.7% | 2.67 | -0.1500 | -0.4001 |  |
| a civil conversation with the Demonologist | 17.3% | 8.38 | +0.0400 | +0.3351 |  |
| the Demonologist voted to hang me | 8.6% | 2.09 | -0.0800 | -0.1669 |  |
| the Demonologist voted to spare me | 7.1% | 3.43 | +0.0399 | +0.1370 |  |
| time softens past slights | 5.5% | 4.73 | +0.0226 | +0.1068 |  |
| the Demonologist spared <someone>, whom I trust | 5.3% | 1.69 | +0.0600 | +0.1015 |  |
| the Demonologist spared me | 4.5% | 0.59 | +0.1489 | +0.0877 |  |
| the presented reports support the argument | 4.4% | 4.24 | +0.0200 | +0.0847 |  |
| the Demonologist was proven right about <someone> | 4.3% | 0.74 | +0.1127 | +0.0831 |  |
| the Demonologist kept their word | 2.6% | 1.15 | +0.0431 | +0.0497 |  |
| the Demonologist overruled my nomination | 2.5% | 0.59 | -0.0809 | -0.0478 |  |
| shared their gift with the Demonologist | 2.3% | 1.49 | +0.0300 | +0.0448 |  |
| the Demonologist warded their door | 1.9% | 0.75 | +0.0500 | +0.0375 |  |
| the Demonologist agreed with me | 1.3% | 1.30 | +0.0200 | +0.0260 |  |
| the Demonologist offered to watch over me tonight | 1.1% | 0.73 | +0.0300 | +0.0220 |  |
| the Demonologist disagreed with me | 1.1% | 0.73 | -0.0300 | -0.0219 |  |
| the Demonologist offered to keep watch for me tonight | 1.1% | 0.73 | +0.0299 | +0.0217 |  |
| pressed with # questions today | 1.0% | 0.50 | -0.0402 | -0.0201 |  |
| the Demonologist's ward stopped the Demon at my door | 1.0% | 0.10 | +0.1999 | +0.0200 |  |
| the Demonologist took stock of <someone> as I do | 0.8% | 0.79 | +0.0200 | +0.0158 | near zero |
| apology: the Demonologist voted to hang me | 0.6% | 0.31 | +0.0392 | +0.0122 | near zero |
| grief: the Demonologist voted to hang <someone> | 0.6% | 0.10 | -0.1124 | -0.0115 | near zero |
| grief: the Demonologist nominated <someone> | 0.6% | 0.07 | -0.1591 | -0.0115 | near zero |
| the Demonologist took stock of <someone> otherwise | 0.5% | 0.35 | -0.0300 | -0.0105 | near zero |
| the Demonologist padded a case with thin circumstantial smears | 0.5% | 1.22 | -0.0074 | -0.0091 | near zero |
| apology: the Demonologist nominated me | 0.4% | 0.20 | +0.0375 | +0.0074 | near zero |
| apology: the Demonologist disagreed with me | 0.3% | 0.43 | +0.0150 | +0.0065 | near zero |
| the Demonologist spared <someone>, whom I suspect | 0.2% | 0.05 | -0.1000 | -0.0046 | near zero |
| the Demonologist backed hanging <someone>, an innocent friend | 0.2% | 0.07 | -0.0600 | -0.0042 | near zero |
| pressed again before the town about night #, when they were home | 0.2% | 0.09 | -0.0407 | -0.0038 | near zero |
| apology: the Demonologist overruled my nomination | 0.2% | 0.09 | +0.0380 | +0.0033 | near zero |
| apology: pressed with # questions today | 0.2% | 0.15 | +0.0203 | +0.0031 | near zero |
| the Demonologist broke my confidence at the meeting | 0.2% | 0.02 | -0.1488 | -0.0030 | near zero |
| the Demonologist broke their word | 0.1% | 0.04 | -0.0800 | -0.0029 | near zero |
| apology: grief: the Demonologist voted to hang <someone> | 0.1% | 0.04 | +0.0447 | +0.0016 | near zero |
| the presented reports argue against the claim | 0.1% | 0.06 | -0.0200 | -0.0011 | near zero |
| the Demonologist pressed me before the town without cause | 0.0% | 0.03 | -0.0300 | -0.0009 | near zero |
| the Demonologist pressed me with evidence | 0.0% | 0.02 | -0.0530 | -0.0009 | near zero |
| the Demonologist kept my secret today | 0.0% | 0.02 | +0.0363 | +0.0008 | near zero |
| apology: grief: the Demonologist nominated <someone> | 0.0% | 0.02 | +0.0446 | +0.0007 | near zero |
| apology: the Demonologist spared <someone>, whom I suspect | 0.0% | 0.01 | +0.0464 | +0.0007 | near zero |
| apology: the Demonologist took stock of <someone> otherwise | 0.0% | 0.04 | +0.0150 | +0.0006 | near zero |
| apology: the Demonologist backed hanging <someone>, an innocent friend | 0.0% | 0.02 | +0.0300 | +0.0006 | near zero |
| apology: the Demonologist broke their word | 0.0% | 0.01 | +0.0367 | +0.0004 | near zero |
| apology: the Demonologist pressed me with evidence | 0.0% | 0.01 | +0.0197 | +0.0003 | near zero |
| apology: pressed again before the town about night #, when they were home | 0.0% | 0.01 | +0.0201 | +0.0001 | near zero |
| apology: the Demonologist pressed me before the town without cause | 0.0% | 0.00 | +0.0113 | +0.0000 | near zero |

**Credibility (the player's track record):** per game, net +0.218, total movement 0.787.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| track record: nomination | 23.8% | 6.60 | +0.0204 | +0.1344 |  |
| track record: voted to hang | 19.3% | 9.06 | +0.0077 | +0.0699 |  |
| pull toward the middle | 19.1% | 9.05 | -0.0083 | -0.0748 |  |
| track record: presented case | 19.0% | 6.68 | -0.0014 | -0.0091 |  |
| track record: direct claim (accuse or defend) | 8.1% | 2.89 | +0.0123 | +0.0355 |  |
| track record: scorched sigil | 4.4% | 0.78 | +0.0445 | +0.0348 |  |
| track record: bare nomination | 4.3% | 1.56 | +0.0120 | +0.0187 |  |
| track record: took stock at the meeting | 1.0% | 0.48 | +0.0117 | +0.0057 | near zero |
| track record: answered a question | 0.7% | 0.44 | +0.0045 | +0.0019 | near zero |
| track record: said in conversation | 0.3% | 0.16 | +0.0079 | +0.0013 | near zero |

**NPCs' trust in each other:** per game, net -2.088, total movement 9.997.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| voted to hang me | 21.2% | 21.78 | -0.0972 | -2.1173 |  |
| agreement | 17.8% | 89.06 | +0.0200 | +1.7805 |  |
| accused me | 12.9% | 13.19 | -0.0977 | -1.2888 |  |
| nominated me | 12.8% | 5.78 | -0.2222 | -1.2840 |  |
| voted to spare me | 7.7% | 25.60 | +0.0300 | +0.7673 |  |
| accused me (sighting) | 6.1% | 1.81 | -0.3393 | -0.6126 |  |
| reading confirmed (moderate) | 4.6% | 5.80 | +0.0793 | +0.4595 |  |
| private share (gossip bond) | 3.4% | 17.08 | +0.0183 | +0.3123 |  |
| reading confirmed (known) | 3.4% | 2.30 | +0.1477 | +0.3403 |  |
| accused me (reading) | 3.1% | 0.93 | -0.3332 | -0.3085 |  |
| reading about others clashed with mine | 1.9% | 0.59 | -0.3223 | -0.1912 |  |
| reading confirmed (small) | 1.9% | 4.72 | +0.0400 | +0.1886 |  |
| hid an unrequited love | 1.4% | 0.49 | -0.2847 | -0.1386 |  |
| caught lying about another | 0.7% | 0.16 | -0.4458 | -0.0706 | near zero |
| confided in (listener) | 0.5% | 0.63 | +0.0796 | +0.0502 | near zero |
| confided in (teller) | 0.3% | 0.63 | +0.0400 | +0.0252 | near zero |
| grief: nominated a friend | 0.1% | 0.12 | -0.1127 | -0.0138 | near zero |
| warden save (warden) | 0.1% | 0.10 | +0.0967 | +0.0099 | near zero |
| warden save (saved) | 0.1% | 0.08 | +0.0766 | +0.0063 | near zero |
| warden save (doubted) | 0.0% | 0.03 | -0.0474 | -0.0012 | near zero |
| warden save (withdrawn) | 0.0% | 0.01 | -0.1000 | -0.0012 | near zero |

## Marked watch

- Games with Marked dealt: 125; with an evil Marked claim: 27.
- (a) The real holder was never hanged: 23 of 27 games with an evil Marked claim; 113 of 125 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 0 | — | 0 | 0 | 0 |
| Minion | 3 | +0.021 | 1 | 2 | 3 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (499 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 10304 | 0.49 | 4.60 | +0.53 (1421) | +0.35 (1938) | −0.42 (1184) | 42.3% | 32.1% | 1693 |
| monitor | 4119 | 0.30 | 4.72 | +0.21 (393) | +0.18 (812) | −0.21 (455) | 32.6% | 30.7% | 942 |
| gravedigger | 8485 | 0.30 | 4.53 | +0.18 (469) | +0.15 (1003) | −0.21 (903) | 31.9% | 31.2% | 3593 |
| archivist | 45029 | 0.29 | 4.76 | +0.61 (2098) | +0.57 (4208) | −0.19 (8822) | 33.3% | 33.5% | 11147 |
| veteran | 656 | 0.27 | 1.39 | +0.67 (43) | +0.66 (20) | −0.16 (63) | 68.3% | 58.4% | 350 |
| chronicler | 6376 | 0.26 | 4.54 | +0.30 (566) | +0.21 (741) | −0.22 (466) | 43.3% | 36.7% | 2856 |
| rumormonger | 49598 | 0.25 | 5.10 | +0.14 (9289) | +0.14 (15484) | −0.38 (2225) | 37.5% | 35.0% | 12098 |
| martyr | 2792 | 0.23 | 2.52 | – | – | −0.15 (496) | – | – | 1010 |
| augur | 931 | 0.22 | 2.15 | +0.20 (62) | +0.21 (131) | −0.16 (68) | 32.1% | 35.3% | 436 |
| surveyor | 39291 | 0.22 | 5.31 | +0.22 (4766) | +0.20 (8131) | −0.19 (4644) | 37.0% | 34.2% | 9649 |
| confessor | 10756 | 0.21 | 2.43 | +0.15 (1404) | +0.15 (3298) | −0.37 (828) | 29.9% | 30.5% | 2531 |
| secret_claim | 19826 | 0.20 | 5.85 | – | – | −0.11 (3378) | – | – | 6510 |
| magistrate | 4986 | 0.20 | 3.40 | +0.21 (409) | +0.14 (786) | −0.19 (498) | 34.2% | 32.7% | 1911 |
| psychologist | 1849 | 0.16 | 1.83 | +0.33 (49) | +0.34 (95) | −0.12 (154) | 34.0% | 30.2% | 573 |
| sighting | 612 | 0.16 | 2.87 | +0.15 (35) | +0.16 (46) | −0.12 (121) | 43.2% | 33.7% | 11 |
| nightwatch | 444 | 0.16 | 1.34 | +0.26 (45) | +0.27 (64) | −0.11 (72) | 41.3% | 34.1% | 0 |
| claim | 6538 | 0.15 | 5.66 | – | – | −0.20 (142) | – | – | 367 |
| gift_hint | 5348 | 0.14 | 0.41 | +0.06 (1025) | +0.06 (2050) | – | 33.3% | 32.6% | 669 |
| clerk | 26538 | 0.11 | 4.96 | +0.07 (3992) | +0.07 (7053) | −0.20 (1571) | 36.1% | 33.0% | 4956 |
| seer | 2739 | 0.11 | 7.97 | +0.09 (276) | +0.11 (708) | −0.09 (422) | 28.0% | 34.4% | 360 |
| refusal | 27 | 0.11 | 0.16 | – | – | – | – | – | 0 |
| trace | 53 | 0.08 | 0.21 | +0.09 (7) | +0.09 (17) | −0.06 (7) | 29.2% | 37.2% | 9 |
| registrar | 725 | 0.07 | 0.69 | +0.06 (10) | +0.07 (16) | −0.42 (10) | 38.5% | 51.9% | 21 |
| executor | 777 | 0.07 | 0.94 | – | +0.06 (1) | – | 0.0% | 33.3% | 10 |
| sexton | 16 | 0.06 | 0.08 | – | – | – | – | – | 0 |
| lamplighter | 19 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 6426 | 0.50 | 4.25 | +0.52 (823) | +0.37 (1302) | −0.43 (727) | 38.7% | 30.7% | 1109 |
| gravedigger | 5677 | 0.30 | 4.53 | +0.18 (318) | +0.16 (731) | −0.21 (467) | 30.3% | 30.0% | 2576 |
| monitor | 2990 | 0.28 | 4.72 | +0.22 (307) | +0.17 (659) | −0.20 (285) | 31.8% | 30.0% | 711 |
| archivist | 18045 | 0.28 | 4.76 | +0.64 (661) | +0.55 (1404) | −0.18 (2970) | 32.0% | 31.8% | 6136 |
| veteran | 418 | 0.27 | 1.39 | +0.64 (22) | +0.60 (10) | −0.17 (33) | 68.8% | 64.6% | 252 |
| chronicler | 3896 | 0.26 | 4.27 | +0.30 (275) | +0.22 (436) | −0.22 (244) | 38.7% | 33.2% | 1885 |
| rumormonger | 19052 | 0.25 | 5.10 | +0.15 (2859) | +0.14 (5038) | −0.35 (750) | 36.2% | 34.1% | 6543 |
| augur | 517 | 0.23 | 2.15 | +0.23 (32) | +0.23 (63) | −0.17 (31) | 33.7% | 36.4% | 268 |
| martyr | 1465 | 0.22 | 2.52 | – | – | −0.15 (220) | – | – | 618 |
| confessor | 7909 | 0.22 | 2.43 | +0.15 (1007) | +0.15 (2537) | −0.41 (567) | 28.4% | 29.6% | 1924 |
| surveyor | 14764 | 0.22 | 5.31 | +0.22 (1405) | +0.19 (2613) | −0.19 (1477) | 35.0% | 33.4% | 5195 |
| magistrate | 3551 | 0.20 | 3.40 | +0.19 (297) | +0.14 (588) | −0.20 (313) | 33.6% | 32.6% | 1413 |
| secret_claim | 9686 | 0.20 | 5.68 | – | – | −0.11 (1331) | – | – | 3963 |
| claim | 2955 | 0.16 | 5.31 | – | – | −0.19 (95) | – | – | 299 |
| sighting | 605 | 0.16 | 2.87 | +0.15 (34) | +0.16 (46) | −0.12 (120) | 42.5% | 33.7% | 11 |
| psychologist | 1162 | 0.16 | 1.80 | +0.38 (30) | +0.29 (55) | −0.12 (83) | 35.3% | 28.9% | 405 |
| nightwatch | 431 | 0.16 | 1.34 | +0.26 (45) | +0.27 (64) | −0.11 (68) | 41.3% | 34.1% | 0 |
| gift_hint | 2073 | 0.13 | 0.41 | +0.06 (319) | +0.06 (731) | – | 30.4% | 30.2% | 422 |
| clerk | 9179 | 0.12 | 4.96 | +0.07 (1068) | +0.08 (2088) | −0.20 (451) | 33.8% | 31.0% | 2520 |
| seer | 1838 | 0.11 | 7.97 | +0.09 (159) | +0.12 (474) | −0.09 (285) | 25.1% | 32.4% | 220 |
| refusal | 27 | 0.11 | 0.16 | – | – | – | – | – | 0 |
| trace | 53 | 0.08 | 0.21 | +0.09 (7) | +0.09 (17) | −0.06 (7) | 29.2% | 37.2% | 9 |
| executor | 372 | 0.07 | 0.94 | – | +0.06 (1) | – | 0.0% | 33.3% | 8 |
| registrar | 429 | 0.07 | 0.54 | +0.05 (2) | +0.06 (3) | −0.39 (5) | 40.0% | 60.0% | 15 |
| sexton | 8 | 0.06 | 0.08 | – | – | – | – | – | 0 |
| lamplighter | 19 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 39.4% / 36.5% (6383) | – | 22.6% / 24.2% (1514) | – | 24.5% of 1939 | 28.2% of 973 | 1007 (−0.70) / 233 (+0.30) | 255 (−0.30) / 205 (+1.24) |
| archivist | 46.4% / 36.0% (1403) | 0.0% / 35.7% (85) | 1.7% / 21.0% (577) | – | 32.9% of 6176 | 30.4% of 2387 | 446 (−0.15) / 93 (+0.28) | 129 (−0.09) / 120 (+0.36) |
| surveyor | 42.9% / 36.8% (2771) | 12.2% / 36.1% (82) | 17.8% / 25.0% (1165) | – | 29.9% of 3349 | 30.7% of 1202 | 510 (−0.06) / 14 (+0.25) | 212 (−0.06) / 27 (+0.89) |
| secret_claim | – | – | – | – | 39.3% of 1305 | 24.7% of 3306 | 0 / 328 (+0.62) | 0 / 784 (+0.94) |
| clerk | 43.4% / 35.4% (1956) | 23.7% / 34.8% (198) | 17.2% / 21.7% (1002) | – | 12.9% of 1223 | 40.1% of 569 | 976 (−0.06) / 140 (+0.22) | 346 (−0.07) / 92 (+0.35) |
| confessor | 40.1% / 34.9% (1400) | 38.3% / 42.5% (47) | 20.4% / 25.7% (2097) | – | 27.9% of 914 | 46.6% of 592 | 243 (−0.21) / 109 (+0.44) | 432 (−0.19) / 49 (+0.85) |
| dowser | 49.4% / 33.5% (1410) | 7.2% / 33.0% (69) | 18.9% / 24.5% (646) | – | 21.7% of 2256 | 30.3% of 555 | 145 (−0.24) / 12 (+0.52) | 43 (−0.07) / 13 (+0.55) |
| gravedigger | 45.6% / 44.6% (390) | 29.2% / 29.2% (120) | 19.5% / 19.6% (539) | – | 31.5% of 1070 | 24.4% of 468 | 197 (−0.12) / 30 (+1.59) | 192 (−0.11) / 29 (+1.47) |
| chronicler | 44.7% / 38.4% (488) | – | 25.6% / 21.7% (223) | – | 30.7% of 557 | 20.6% of 355 | 193 (−0.38) / 39 (+0.27) | 89 (−0.28) / 67 (+0.92) |
| magistrate | 47.6% / 39.2% (412) | 44.8% / 49.4% (29) | 19.8% / 25.5% (444) | – | 28.8% of 705 | 33.2% of 301 | 116 (−0.12) / 11 (+0.21) | 69 (−0.07) / 35 (+0.28) |
| monitor | 38.9% / 35.2% (651) | 22.2% / 34.3% (9) | 17.0% / 18.6% (306) | – | 32.6% of 625 | 27.0% of 263 | 164 (−0.88) / 97 (+0.34) | 58 (−0.61) / 69 (+1.56) |
| claim | – | – | – | – | 51.4% of 107 | 26.7% of 150 | 35 (−0.07) / 1555 (+0.13) | 80 (−0.08) / 729 (+0.23) |
| gift_hint | 39.7% / 39.6% (360) | 100.0% / 75.0% (2) | 25.3% / 25.1% (688) | – | – | – | 305 (−0.31) / 0 | 285 (−0.33) / 0 |
| seer | 32.4% / 34.1% (447) | 31.8% / 41.5% (44) | 0.0% / 24.3% (142) | – | 35.5% of 671 | 33.8% of 71 | 134 (−0.17) / 24 (+0.46) | 1 (−0.05) / 26 (+0.11) |
| martyr | – | – | – | – | 30.8% of 536 | 34.1% of 88 | 18 (−0.07) / 118 (+0.62) | 0 / 20 (+0.42) |
| psychologist | 54.5% / 44.0% (33) | – | 23.1% / 19.3% (52) | – | 27.2% of 151 | 20.2% of 208 | 100 (−0.11) / 6 (+0.11) | 173 (−0.08) / 30 (+0.31) |
| sighting | 43.3% / 35.5% (67) | 100.0% / 33.3% (1) | 14.3% / 14.3% (7) | 60.0% / 37.5% (5) | 33.2% of 301 | 22.2% of 63 | 0 / 75 (+0.26) | 4 (−0.63) / 46 (+0.31) |
| augur | 37.2% / 42.2% (43) | – | 30.8% / 31.7% (52) | – | 37.9% of 58 | 26.5% of 34 | 20 (−0.48) / 14 (+0.22) | 17 (−0.59) / 11 (+0.30) |
| nightwatch | 44.7% / 35.5% (94) | – | 20.0% / 25.0% (15) | – | 26.9% of 216 | 16.7% of 60 | 29 (−0.21) / 3 (+0.34) | 11 (−0.28) / 3 (+0.06) |
| registrar | 40.0% / 60.0% (5) | – | – | – | 100.0% of 5 | 0.0% of 2 | 271 (−0.06) / 3 (+0.14) | 114 (−0.07) / 0 |
| veteran | 68.8% / 64.6% (32) | – | – | – | 31.3% of 99 | 40.0% of 5 | 26 (−0.40) / 1 (+0.06) | 3 (−0.47) / 0 |
| executor | – | – | 0.0% / 33.3% (1) | – | – | – | 235 (−0.06) / 0 | 109 (−0.06) / 0 |
| trace | – | – | – | 29.2% / 37.2% (24) | – | – | – | – |
| refusal | – | – | – | – | – | – | 0 / 8 (+0.14) | 0 / 19 (+0.10) |
| lamplighter | – | – | – | – | – | – | 10 (−0.06) / 0 | 9 (−0.06) / 0 |
| sexton | – | – | – | – | – | – | 8 (−0.06) / 0 | – |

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
| item:alibix5+nightwatchx2+sightingx9+trace | 18 | 2.13 | 4.34 | – | – | – | – | – | 5 |
| item:alibix7+nightwatchx4+refusal+sightingx7+tracex2 | 18 | 2.11 | 4.99 | – | – | – | – | – | 4 |
| item:alibix4+nightwatchx4+sightingx5+trace | 18 | 2.09 | 3.76 | – | – | −1.73 (2) | – | – | 1 |
| item:alibix2+lamplighterx3+nightwatchx3+refusal+sightingx3+trace | 17 | 2.06 | 4.90 | – | – | −2.15 (2) | – | – | 3 |
| item:alibix4+nightwatchx4+sightingx8+trace | 18 | 1.97 | 5.03 | – | – | −1.90 (1) | – | – | 3 |
| item:alibix5+nightwatchx2+sightingx6 | 18 | 1.93 | 3.64 | – | – | −2.12 (3) | – | – | 2 |
| item:alibix4+nightwatchx4+refusalx2+sightingx8 | 18 | 1.91 | 3.03 | – | – | −2.52 (2) | – | – | 0 |
| item:alibix4+nightwatchx2+sightingx7 | 18 | 1.90 | 4.42 | – | – | −2.45 (2) | – | – | 1 |
| item:alibix6+nightwatch+refusal+sightingx12+tracex2 | 17 | 1.87 | 5.63 | – | – | – | – | – | 2 |
| item:alibix3+lamplighterx2+nightwatchx2+sightingx3 | 32 | 1.86 | 3.23 | – | – | – | – | – | 3 |
| item:alibix4+nightwatchx3+refusal+sightingx6+trace | 26 | 1.82 | 3.37 | – | – | – | – | – | 6 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:chronicler+dowserx4+registrar | 13 | 0.82 | 3.71 | – | – | – | – | – | 5 |
| player:claim+contextx4+refusal+sightingx2+trace | 10 | 0.58 | 1.27 | – | – | – | – | – | 0 |
| player:claim+contextx3+seer+sighting+trace | 11 | 0.54 | 1.50 | +0.06 (1) | +0.06 (2) | – | 33.3% | 31.7% | 0 |
| player:claim+contextx4+coverage+nightwatch+trace | 10 | 0.48 | 0.71 | – | – | – | – | – | 3 |
| player:claim+nightwatch+sighting | 13 | 0.46 | 0.82 | – | – | – | – | – | 0 |
| player:alibi+claim+nightwatch+refusalx2+sighting | 13 | 0.42 | 0.53 | – | – | – | – | – | 0 |
| npc:archivist+gravedigger+rumormonger | 10 | 0.40 | 1.70 | – | – | −0.37 (2) | – | – | 2 |
| npc:magistrate+sighting | 13 | 0.37 | 1.04 | +0.81 (1) | +0.18 (1) | – | 50.0% | 41.7% | 7 |
| npc:archivist+augurx4+nightwatchx2+rumormonger | 14 | 0.36 | 0.88 | +0.16 (1) | – | −0.05 (1) | 100.0% | 100.0% | 7 |
| npc:confessorx3+dowser | 11 | 0.36 | 1.42 | – | – | −0.65 (1) | – | – | 4 |
| npc:dowser+rumormonger+seerx2 | 16 | 0.34 | 1.62 | – | – | −0.21 (2) | – | – | 5 |
| npc:confessor+magistrate+registrar+trace | 26 | 0.34 | 1.25 | +0.08 (1) | +0.24 (3) | −0.41 (5) | 25.0% | 41.7% | 5 |
| npc:clerk+dowser+nightwatchx2 | 39 | 0.33 | 1.60 | +0.07 (1) | +0.12 (8) | −0.28 (6) | 11.1% | 16.7% | 5 |
| npc:archivist+dowser+executor+nightwatchx3+registrar+rumormonger+seer | 57 | 0.33 | 2.08 | +0.24 (3) | – | −0.23 (1) | 100.0% | 66.7% | 12 |
| npc:dowser+rumormonger+sighting | 41 | 0.33 | 1.43 | +0.14 (1) | +0.08 (1) | −0.18 (19) | 50.0% | 87.5% | 1 |
| npc:archivist+nightwatch+trace | 12 | 0.32 | 0.56 | +0.35 (1) | +0.16 (2) | – | 33.3% | 16.7% | 2 |
| player:alibi+archivist+confessor+refusal | 20 | 0.30 | 1.01 | – | +0.07 (2) | −0.06 (2) | 0.0% | 33.3% | 3 |
| npc:chronicler+magistrate | 14 | 0.29 | 1.48 | +0.60 (4) | +0.07 (1) | −0.14 (1) | 80.0% | 33.3% | 4 |
| npc:archivist+chronicler+confessorx2+nightwatchx3+registrarx2 | 18 | 0.29 | 0.85 | +0.12 (1) | – | −0.53 (1) | 100.0% | 66.7% | 5 |
| player:contextx3+dowser+sighting+trace | 18 | 0.28 | 0.68 | – | +0.06 (7) | – | 0.0% | 23.3% | 9 |
| player:claim+clerk+refusal+sighting | 17 | 0.28 | 0.49 | – | – | −0.06 (1) | – | – | 0 |
| player:context+dowser+refusal+registrar+sighting | 15 | 0.28 | 0.81 | – | +0.19 (2) | – | 0.0% | 12.5% | 1 |
| npc:archivist+clerk+confessorx2+dowserx2+executor+gravedigger | 24 | 0.28 | 1.24 | +0.56 (4) | – | – | 100.0% | 41.7% | 2 |
| npc:nightwatch+seerx2+trace | 25 | 0.28 | 1.10 | – | +0.15 (4) | −0.24 (2) | 0.0% | 21.2% | 4 |
| npc:confessor+nightwatchx2+registrar+rumormonger | 26 | 0.28 | 1.28 | – | – | −0.09 (5) | – | – | 2 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 1 — seeds 100057 (timeout)
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 311.3 | 666.1 | 1670.4 |

Slowest seeds: 100190 (10 NPCs bot, 1670 s), 100068 (10 NPCs bot, 1627 s), 100013 (10 NPCs bot, 1585 s), 100032 (10 NPCs bot, 1381 s), 100158 (10 NPCs bot, 1279 s), 100012 (10 NPCs bot, 1267 s), 100014 (10 NPCs bot, 1255 s), 100035 (10 NPCs bot, 1145 s), 100027 (10 NPCs bot, 1140 s), 100162 (10 NPCs bot, 1117 s), 100157 (10 NPCs bot, 1110 s), 100008 (10 NPCs bot, 1104 s), 100304 (10 NPCs bot, 1051 s), 100096 (10 NPCs bot, 1037 s), 100132 (10 NPCs bot, 1001 s), 100274 (10 NPCs bot, 952 s), 100295 (10 NPCs bot, 947 s), 100316 (10 NPCs bot, 942 s), 100450 (10 NPCs bot, 921 s), 100301 (10 NPCs bot, 906 s)

