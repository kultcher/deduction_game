# Balance sweep report

Records: 498 games, 2 failed, 0 stuck (left out of the rates). Commit(s): `a4e27e03a1`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 498 | 63.5% (59.1%–67.6%) | 4.37 | 0.80 | 1.93 | 2.50 | 4.8% | 0.12 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 8.52 | 12.9% | 21.8% | 3.55 | 13.5% | 12.8% | 10.6% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=498)

- The Demon's host was executed.: 316 (63.5%)
- Only two townsfolk remain and the Demon still walks among them.: 128 (25.7%)
- No good soul remains.: 54 (10.8%)
- Demon evidence on the board: 99.8% of games; good win rate 63.4% of 497
- Demon evidence reachable: 74.9% of games; good win rate 61.9% of 373
- Neither: 0.2% of games; good win rate 100.0% of 1
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, bot insight 1.0

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| dowser | 189 | 74.1% | 309 | 57.0% | +17.1 (+8.8 to +25.5) **\*** |
| gravedigger | 183 | 56.8% | 315 | 67.3% | -10.5 (-19.3 to -1.6) **\*** |
| confessor | 129 | 55.8% | 369 | 66.1% | -10.3 (-20.1 to -0.5) **\*** |
| magistrate | 98 | 56.1% | 400 | 65.2% | -9.1 (-20.0 to +1.7) |
| veteran | 115 | 70.4% | 383 | 61.4% | +9.1 (-0.6 to +18.7) |
| nightwatch | 166 | 69.3% | 332 | 60.5% | +8.7 (-0.0 to +17.5) |
| martyr | 110 | 57.3% | 388 | 65.2% | -7.9 (-18.3 to +2.5) |
| warden | 136 | 69.1% | 362 | 61.3% | +7.8 (-1.5 to +17.0) |
| executor | 83 | 57.8% | 415 | 64.6% | -6.7 (-18.3 to +4.8) |
| surveyor | 263 | 60.5% | 235 | 66.8% | -6.4 (-14.8 to +2.1) |
| monitor | 121 | 67.8% | 377 | 62.1% | +5.7 (-4.0 to +15.4) |
| registrar | 241 | 61.0% | 257 | 65.8% | -4.8 (-13.2 to +3.7) |
| sexton | 99 | 66.7% | 399 | 62.7% | +4.0 (-6.4 to +14.4) |
| chronicler | 100 | 61.0% | 398 | 64.1% | -3.1 (-13.7 to +7.6) |
| medium | 159 | 61.6% | 339 | 64.3% | -2.7 (-11.8 to +6.4) |
| archivist | 263 | 64.6% | 235 | 62.1% | +2.5 (-6.0 to +11.0) |
| clerk | 295 | 64.4% | 203 | 62.1% | +2.3 (-6.3 to +11.0) |
| seer | 110 | 62.7% | 388 | 63.7% | -0.9 (-11.2 to +9.3) |
| psychologist | 81 | 64.2% | 417 | 63.3% | +0.9 (-10.5 to +12.3) |
| lamplighter | 142 | 64.1% | 356 | 63.2% | +0.9 (-8.5 to +10.2) |
| rumormonger | 291 | 63.2% | 207 | 63.8% | -0.5 (-9.1 to +8.0) |
| augur | 112 | 63.4% | 386 | 63.5% | -0.1 (-10.2 to +10.1) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling | 260 | 69.2% | 238 | 57.1% | +12.1 (+3.7 to +20.5) **\*** |
| revenant | 256 | 60.9% | 242 | 66.1% | -5.2 (-13.6 to +3.3) |
| scion | 240 | 61.3% | 258 | 65.5% | -4.3 (-12.7 to +4.2) |
| poisoner | 240 | 62.1% | 258 | 64.7% | -2.6 (-11.1 to +5.8) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 134 | 54.5% | 364 | 66.8% | -12.3 (-22.0 to -2.6) **\*** |
| ill_omened | 126 | 70.6% | 372 | 61.0% | +9.6 (+0.2 to +19.0) **\*** |
| marked | 126 | 69.0% | 372 | 61.6% | +7.5 (-2.0 to +17.0) |
| unrequited | 112 | 59.8% | 386 | 64.5% | -4.7 (-14.9 to +5.6) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 5 night-walkers | 84 | 76.2% | 414 | 60.9% | +15.3 (+5.1 to +25.6) **\*** |
| 4 night-walkers | 180 | 58.9% | 318 | 66.0% | -7.1 (-16.0 to +1.7) |
| 3 night-walkers | 234 | 62.4% | 264 | 64.4% | -2.0 (-10.5 to +6.5) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 295 | 3.4 | 10.2% | 12.5% | 94.9% |
| rumormonger | 291 | 3.5 | 7.2% | 14.8% | 97.3% |
| archivist | 263 | 3.0 | 14.4% | 15.2% | 95.8% |
| surveyor | 263 | 3.4 | 10.6% | 16.0% | 95.1% |
| registrar | 241 | 2.6 | 27.4% | 10.8% | 88.0% |
| dowser | 189 | 2.1 | 46.0% | 9.5% | 93.1% |
| gravedigger | 183 | 2.4 | 35.5% | 10.9% | 90.2% |
| nightwatch | 166 | 1.8 | 64.5% | 5.4% | 87.3% |
| medium | 159 | 2.7 | 28.3% | 9.4% | 87.4% |
| lamplighter | 142 | 2.1 | 40.1% | 7.7% | 80.3% |
| warden | 136 | 2.5 | 33.1% | 12.5% | 86.0% |
| confessor | 129 | 2.5 | 38.0% | 7.8% | 89.9% |
| monitor | 121 | 2.5 | 30.6% | 3.3% | 87.6% |
| veteran | 115 | 3.9 | 2.6% | 8.7% | 94.8% |
| augur | 112 | 2.8 | 30.4% | 9.8% | 90.2% |
| seer | 110 | 2.3 | 38.2% | 7.3% | 90.9% |
| martyr | 110 | 3.0 | 9.1% | 9.1% | 90.0% |
| chronicler | 100 | 2.9 | 16.0% | 13.0% | 81.0% |
| sexton | 99 | 2.9 | 25.3% | 8.1% | 77.8% |
| magistrate | 98 | 2.7 | 26.5% | 9.2% | 89.8% |
| executor | 83 | 2.8 | 25.3% | 12.0% | 88.0% |
| psychologist | 81 | 2.8 | 24.7% | 4.9% | 77.8% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 114 | 67 | 0.0% | 66.7% |
| surveyor | 103 | 17 | 3.9% | 66.0% |
| archivist | 96 | 22 | 4.2% | 63.5% |
| gravedigger | 92 | 22 | 2.2% | 68.5% |
| dowser | 85 | 25 | 0.0% | 70.6% |
| clerk | 84 | 22 | 2.4% | 61.9% |
| lamplighter | 84 | 58 | 0.0% | 65.5% |
| rumormonger | 83 | 18 | 6.0% | 68.7% |
| medium | 72 | 44 | 1.4% | 68.1% |
| registrar | 71 | 15 | 1.4% | 76.1% |
| nightwatch | 70 | 37 | 0.0% | 58.6% |
| psychologist | 68 | 12 | 0.0% | 54.4% |
| magistrate | 68 | 14 | 0.0% | 63.2% |
| seer | 65 | 22 | 0.0% | 52.3% |
| executor | 63 | 14 | 0.0% | 54.0% |
| warden | 58 | 52 | 1.7% | 65.5% |
| augur | 55 | 11 | 0.0% | 47.3% |
| chronicler | 52 | 17 | 0.0% | 65.4% |
| monitor | 37 | 9 | 0.0% | 78.4% |
| martyr | 22 | 0 | 4.5% | 72.7% |
| veteran | 10 | 0 | 0.0% | 50.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling + demon | 260 | 69.2% | 238 | 57.1% | +12.1 (+3.7 to +20.5) |

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|

## Watch list (Michael, Dec 13)

The items under "Watch in the next sweeps" in docs/balance_sweep.md, with the reference figure where there is one. Claim worth is the public record's (Evil.public_claim_value), the Warden kept apart. Records from before the watch are skipped.

### 10 NPCs, bot insight 1.0 (n=498)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 39 | 10.3% | – |
| One kill night survived | 219 | 37.9% | 36% |
| Two or more | 97 | 54.6% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 714 | 416 | 58.3% | 65% |
| Mid claim (worth 3) | 1033 | 444 | 43.0% | 41% |
| Low claim (worth 2) | 394 | 109 | 27.7% | – |
| Claim worth nothing now (spent, Martyr, ...) | 2829 | 390 | 13.8% | – |
| The Warden | 142 | 68 | 47.9% | 22% |
| Never claimed | 3026 | 243 | 8.0% | 8% |

- Strong good claimants hanged: 56 of 638 (8.8%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.80 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 139, Minion 137, both 0, neither 124 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 383 (0.18 a day across the town; reference about 0.4). Good askers naming evil: 270 of 321 (84.1%) (reference 81%).
- Lookouts kept by the player (bot cells only): 1371; saw someone 933; saw the Demon 486.
- Vouches for a claim: 0.39 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.43 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 40.
- Readings about others doubted: 0.57 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 27.46 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.08 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 221 of 349 (63.3%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 1800 kill choices (42 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 140 of 1758 (8.0%), and to spare its Demon frame in 368 of 1758 (20.9%).
- Evil reworking a made-up reading: 51 of 3143 (1.6%) of the checked readings (3195 made up, 52 never checked). Of the rest: kept 2675, slipped through unnoticed 189, held back 219, told true instead 9.
- "I lost the thread" in answer to a presented case: 655 of 15309 (4.3%) of fresh hearings ("that doesn't square with what I know": 104, apart).
- Spare the Delusional (smarter evil 3.1): evil took 118 kill candidates to be Delusional, 64 of 118 (54.2%) of them rightly; it saw through 64 of 364 (17.6%) of the real Delusional's candidacies. The spare changed the pick 15 times; 8 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 8 claimants poisoned (7 after a wrong poisoned reading, 1 after only true clears), declined 13, broke off 0. Kept poisoned 6 nights; of the 5 readings shared from them, 5 of 5 (100.0%) misled. Killed all the same while kept: 2.
- A failed kill's penalty lifted once its protector was gone: 12 candidacies; the Demon went back for them 5 times.
- Reading an unclaimed walker (smarter evil 3.5): 58 kill candidacies carried the walker bonus. Really a walking gift: 51 of 58 (87.9%); the Unrequited: 1; anything else: 6. The bonus changed the pick 22 times; 33 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 44 opportunities in 498 games (0.09 a game, 0.03 per evil soul); evil took 24 of 44 (54.5%). Told by gossip 16 times, at the meeting 24. Listeners noticed the swap 0 times (and an honest relay clashed 0 times).
- Contesting a relayed dead reading (Michael, Dec 21) in 498 games: no answers. Evil had 0 chances to answer a true relay and took 0.
- A faked quiet night (Michael, Dec 22) in 498 games: evil held a Warden or Veteran bluff in 74, had 49 nights it could fake, and faked 18 (Warden 16, Veteran 2; 13 the Demon's own bluff). The bluffer claimed the gift in 18, was hanged within two days in 6, and evil won 8. The good's mean suspicion of the bluffer went 0.12 -> 0.22 from the fake to the end, and their trust 0.52 -> 0.19.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.188, good 0.111, evil/good 1.69× (target about 1.5×, #1106). Of all accusations: evil 1058 of 2898 (36.5%), good 1177 of 4497 (26.2%). Evil borrowed the town's reason: 1044; held its tongue: 1144.
- The Revenant as evil's frame (#1107): dealt in 256 game(s); evil switched to it in 256 of 256 (100.0%); hanged in 119, with its curse ready in 110; evil won 100 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 702 of 18691 (3.8%) of good votes (3894 carried the preference); in 291 of 498 (58.4%) games.

**Case reach by badge** (each listener's first hearing of a presented case)

| Badge | Hearings | Accept / partial / reject | Mean move toward the claim | Moved against | Cards push against | Voted on the target that day | Voted yes | Of those votes, near the line |
|---|---|---|---|---|---|---|---|---|
| strong | 653 | 499 / 98 / 56 | +0.125 | 1.8% | 16.1% | 612 | 90.7% | 6.2% |
| damning | 18 | 7 / 11 / 0 | +0.051 | 0.0% | 16.7% | 18 | 100.0% | 0.0% |
| moderate | 1837 | 1056 / 483 / 298 | +0.098 | 2.2% | 13.4% | 1607 | 78.3% | 10.5% |
| weak | 3930 | 980 / 1478 / 1472 | +0.044 | 1.3% | 3.1% | 2463 | 59.9% | 11.3% |
| contradicts | 54 | 7 / 7 / 40 | +0.011 | 11.1% | 0.0% | 38 | 65.8% | 5.3% |
| ungraded | 2417 | 683 / 225 / 1509 | +0.027 | 9.2% | 0.0% | 2387 | 80.4% | 8.2% |
| none | 1736 | 149 / 561 / 1026 | +0.020 | 6.7% | 2.1% | 1439 | 72.1% | 8.8% |

Near-the-line carry is a stand-in (no dry votes): of the listeners who voted on the case's target the same day, how many voted yes and how many sat within 0.05 of the line. It shows who was carried, not a before and after.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 104 | 545 | 5.24 |
| damning | 15 | 48 | 3.20 |
| moderate | 355 | 1449 | 4.08 |
| weak | 782 | 2142 | 2.74 |
| contradicts | 182 | 340 | 1.87 |
| none | 1773 | 3652 | 2.06 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| lamplighter | 344 | 32.6% | 14.5% |
| nightwatch | 303 | 14.2% | – |
| dowser | 283 | 37.5% | 27.6% |
| seer | 248 | 21.0% | 50.0% |
| gravedigger | 127 | 42.5% | – |
| surveyor | 106 | 29.2% | 50.0% |
| archivist | 97 | 0.0% | – |
| clerk | 85 | 4.7% | – |

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=498 games, 16723 good votes)

- Yes: 8024 (48.0%). Close: 1493 (8.9%). Pivotal: 2916 (17.4%); close and pivotal: 297 (1.8%).
- After a case about the nominee that day: 7285 votes, 5055 (69.4%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 7572 | 1432 |
| shared_execution_priority | 1089 | 185 |
| prefers_block | 702 | 281 |
| town_pressure | 632 | 134 |
| player_votes_yes | 572 | 124 |
| self_nomination | 186 | 1 |
| revenant_curse | 100 | 9 |
| player_votes_no | 89 | 21 |
| gravedigger_wants_hanging | 48 | 8 |
| ill_omened_cost | 38 | 11 |
| trusts_nominee | 22 | 8 |
| resentment | 14 | 4 |
| distrusts_nominator | 4 | 3 |

## The belief model at the vote, and the killer's traces

For each good voter's ballot, the voter's chance that the nominee is evil as the judge weighs it and as the voter acts on it (after the acting squash, the badge lift and the player's words), from the refresh the vote read (tools/sweep_taps.gd). Killer traces: each searched kill scene's place-trace left by the killer, and whether the town could see that the killer fits it (their work, or a haunt the player had learned by the end; a passing walker's trace is left out).

### 10 NPCs, bot insight 1.0 (n=498 games, 16394 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.035, mean size 0.047. On opposite sides of even odds: 998 (6.1%), the acting value the higher in 68.
- On evil nominees (9626 ballots): judge 0.691, acting 0.647.
- On good nominees (6768 ballots): judge 0.456, acting 0.433.
- Searched killer place-traces: 1477. The killer's match visible to the town: 891 (60.3%); only through a haunt no card shows: 586 (39.7%); no match at all: 0 (0.0%).

## Where rapport, credibility and NPC trust come from

Every change to the three values, by the event that made it (sim/value_tally.gd). Share of movement is the source's absolute change over the value's total; a source at 40% or more is flagged dominant, under 1% near zero. Bot and passive cells are separate: a passive player does almost nothing, so its rapport and credibility rows show the town's own drift, not "no effect". Credibility moves only at dawn, toward the track record's target; "track record: <kind>" is each kind of claim's exact share of that move, beside the pull toward the middle, the declaration offset and the clamp.

### 10 NPCs, bot insight 1.0 (n=498 games)

**Rapport (NPCs' trust in the player):** per game, net +0.448, total movement 1.928.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| the Demonologist nominated me | 20.6% | 2.65 | -0.1500 | -0.3979 |  |
| a civil conversation with the Demonologist | 17.6% | 8.47 | +0.0400 | +0.3387 |  |
| the Demonologist voted to hang me | 9.4% | 2.26 | -0.0800 | -0.1810 |  |
| the Demonologist voted to spare me | 7.4% | 3.59 | +0.0399 | +0.1433 |  |
| time softens past slights | 6.2% | 5.06 | +0.0235 | +0.1189 |  |
| the Demonologist spared <someone>, whom I trust | 5.0% | 1.61 | +0.0600 | +0.0965 |  |
| the Demonologist spared me | 4.5% | 0.58 | +0.1490 | +0.0859 |  |
| the Demonologist was proven right about <someone> | 4.3% | 0.74 | +0.1126 | +0.0832 |  |
| the Demonologist kept their word | 2.7% | 1.19 | +0.0434 | +0.0516 |  |
| the Demonologist overruled my nomination | 2.4% | 0.58 | -0.0809 | -0.0469 |  |
| shared their gift with the Demonologist | 2.3% | 1.48 | +0.0300 | +0.0445 |  |
| the presented reports support the argument | 2.2% | 2.08 | +0.0200 | +0.0415 |  |
| the Demonologist warded their door | 2.0% | 0.76 | +0.0500 | +0.0378 |  |
| the Demonologist agreed with me | 1.3% | 1.21 | +0.0200 | +0.0242 |  |
| the Demonologist offered to watch over me tonight | 1.2% | 0.77 | +0.0300 | +0.0231 |  |
| the Demonologist offered to keep watch for me tonight | 1.2% | 0.74 | +0.0299 | +0.0223 |  |
| the Demonologist disagreed with me | 1.2% | 0.74 | -0.0300 | -0.0222 |  |
| the Demonologist's ward stopped the Demon at my door | 1.1% | 0.11 | +0.1990 | +0.0212 |  |
| pressed with # questions today | 1.1% | 0.51 | -0.0410 | -0.0208 |  |
| grief: the Demonologist voted to hang <someone> | 1.0% | 0.16 | -0.1117 | -0.0184 | near zero |
| the Demonologist took stock of <someone> as I do | 0.8% | 0.80 | +0.0200 | +0.0160 | near zero |
| grief: the Demonologist nominated <someone> | 0.8% | 0.09 | -0.1751 | -0.0151 | near zero |
| apology: the Demonologist voted to hang me | 0.7% | 0.35 | +0.0391 | +0.0136 | near zero |
| the Demonologist took stock of <someone> otherwise | 0.5% | 0.35 | -0.0300 | -0.0104 | near zero |
| the Demonologist padded a case with thin circumstantial smears | 0.5% | 1.27 | -0.0074 | -0.0094 | near zero |
| apology: the Demonologist nominated me | 0.4% | 0.18 | +0.0375 | +0.0069 | near zero |
| apology: the Demonologist disagreed with me | 0.3% | 0.44 | +0.0150 | +0.0065 | near zero |
| the Demonologist backed hanging <someone>, an innocent friend | 0.2% | 0.07 | -0.0600 | -0.0043 | near zero |
| pressed again before the town about night #, when they were home | 0.2% | 0.09 | -0.0445 | -0.0041 | near zero |
| apology: the Demonologist overruled my nomination | 0.2% | 0.09 | +0.0398 | +0.0037 | near zero |
| apology: pressed with # questions today | 0.2% | 0.16 | +0.0214 | +0.0034 | near zero |
| the Demonologist broke my confidence at the meeting | 0.1% | 0.02 | -0.1533 | -0.0028 | near zero |
| apology: grief: the Demonologist voted to hang <someone> | 0.1% | 0.06 | +0.0394 | +0.0023 | near zero |
| the Demonologist broke their word | 0.1% | 0.03 | -0.0800 | -0.0022 | near zero |
| the Demonologist spared <someone>, whom I suspect | 0.1% | 0.02 | -0.1000 | -0.0022 | near zero |
| the Demonologist kept my secret today | 0.0% | 0.02 | +0.0343 | +0.0008 | near zero |
| the Demonologist pressed me before the town without cause | 0.0% | 0.03 | -0.0300 | -0.0008 | near zero |
| apology: grief: the Demonologist nominated <someone> | 0.0% | 0.02 | +0.0381 | +0.0008 | near zero |
| apology: the Demonologist backed hanging <someone>, an innocent friend | 0.0% | 0.02 | +0.0300 | +0.0005 | near zero |
| the Demonologist pressed me with evidence | 0.0% | 0.01 | -0.0646 | -0.0005 | near zero |
| the presented reports argue against the claim | 0.0% | 0.02 | -0.0200 | -0.0005 | near zero |
| apology: the Demonologist took stock of <someone> otherwise | 0.0% | 0.03 | +0.0150 | +0.0004 | near zero |
| apology: the Demonologist broke their word | 0.0% | 0.01 | +0.0400 | +0.0003 | near zero |
| apology: the Demonologist pressed me with evidence | 0.0% | 0.01 | +0.0206 | +0.0001 | near zero |
| apology: pressed again before the town about night #, when they were home | 0.0% | 0.00 | +0.0300 | +0.0001 | near zero |
| apology: the Demonologist pressed me before the town without cause | 0.0% | 0.00 | +0.0150 | +0.0000 | near zero |

**Credibility (the player's track record):** per game, net +0.235, total movement 0.822.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| track record: nomination | 23.2% | 6.82 | +0.0209 | +0.1424 |  |
| track record: voted to hang | 20.2% | 9.85 | +0.0086 | +0.0845 |  |
| track record: presented case | 19.8% | 7.10 | -0.0007 | -0.0050 |  |
| pull toward the middle | 19.7% | 9.60 | -0.0095 | -0.0909 |  |
| track record: direct claim (accuse or defend) | 6.9% | 2.67 | +0.0147 | +0.0392 |  |
| track record: scorched sigil | 4.1% | 0.81 | +0.0422 | +0.0340 |  |
| track record: bare nomination | 3.9% | 1.47 | +0.0154 | +0.0225 |  |
| track record: took stock at the meeting | 0.9% | 0.49 | +0.0079 | +0.0039 | near zero |
| track record: answered a question | 0.9% | 0.54 | +0.0044 | +0.0024 | near zero |
| track record: said in conversation | 0.3% | 0.15 | +0.0115 | +0.0018 | near zero |

**NPCs' trust in each other:** per game, net -2.211, total movement 10.123.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| voted to hang me | 21.5% | 22.44 | -0.0970 | -2.1775 |  |
| agreement | 17.5% | 88.63 | +0.0200 | +1.7716 |  |
| nominated me | 13.4% | 6.04 | -0.2243 | -1.3557 |  |
| accused me | 13.0% | 13.47 | -0.0976 | -1.3145 |  |
| voted to spare me | 7.7% | 26.08 | +0.0300 | +0.7817 |  |
| accused me (sighting) | 5.8% | 1.76 | -0.3340 | -0.5868 |  |
| reading confirmed (moderate) | 4.5% | 5.76 | +0.0792 | +0.4557 |  |
| private share (gossip bond) | 3.4% | 17.05 | +0.0183 | +0.3119 |  |
| reading confirmed (known) | 3.3% | 2.29 | +0.1477 | +0.3381 |  |
| accused me (reading) | 3.0% | 0.96 | -0.3128 | -0.3015 |  |
| reading confirmed (small) | 1.9% | 4.83 | +0.0399 | +0.1930 |  |
| reading about others clashed with mine | 1.7% | 0.56 | -0.3036 | -0.1713 |  |
| hid an unrequited love | 1.6% | 0.57 | -0.2791 | -0.1580 |  |
| caught lying about another | 0.6% | 0.15 | -0.4387 | -0.0652 | near zero |
| confided in (listener) | 0.5% | 0.63 | +0.0796 | +0.0502 | near zero |
| confided in (teller) | 0.2% | 0.63 | +0.0400 | +0.0252 | near zero |
| grief: nominated a friend | 0.2% | 0.18 | -0.1085 | -0.0200 | near zero |
| warden save (warden) | 0.1% | 0.10 | +0.0942 | +0.0091 | near zero |
| warden save (saved) | 0.1% | 0.07 | +0.0815 | +0.0056 | near zero |
| warden save (doubted) | 0.0% | 0.02 | -0.0472 | -0.0011 | near zero |
| warden save (withdrawn) | 0.0% | 0.01 | -0.1000 | -0.0010 | near zero |

## Marked watch

- Games with Marked dealt: 126; with an evil Marked claim: 28.
- (a) The real holder was never hanged: 27 of 28 games with an evil Marked claim; 114 of 126 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 0 | — | 0 | 0 | 0 |
| Minion | 1 | -0.195 | 0 | 1 | 1 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (498 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 9854 | 0.52 | 4.60 | +0.57 (1370) | +0.36 (1833) | −0.43 (1230) | 42.8% | 32.9% | 1442 |
| veteran | 608 | 0.32 | 2.31 | +0.62 (59) | +0.62 (25) | −0.18 (69) | 70.2% | 57.5% | 310 |
| monitor | 4425 | 0.31 | 4.33 | +0.20 (469) | +0.18 (796) | −0.20 (469) | 37.1% | 33.2% | 1074 |
| archivist | 45299 | 0.29 | 5.89 | +0.61 (2221) | +0.57 (4119) | −0.19 (8969) | 35.0% | 34.3% | 11440 |
| gravedigger | 8051 | 0.29 | 4.53 | +0.17 (489) | +0.15 (820) | −0.20 (844) | 37.4% | 36.8% | 3455 |
| chronicler | 6261 | 0.27 | 3.67 | +0.30 (595) | +0.24 (709) | −0.22 (479) | 45.6% | 39.2% | 2828 |
| rumormonger | 48422 | 0.24 | 4.81 | +0.14 (9389) | +0.14 (15097) | −0.38 (2219) | 38.3% | 35.9% | 11660 |
| martyr | 2786 | 0.24 | 2.52 | – | – | −0.16 (483) | – | – | 1065 |
| augur | 892 | 0.24 | 2.25 | +0.18 (64) | +0.24 (111) | −0.15 (65) | 36.6% | 36.3% | 417 |
| surveyor | 38507 | 0.21 | 5.31 | +0.22 (4871) | +0.20 (7881) | −0.18 (4626) | 38.2% | 34.9% | 9301 |
| confessor | 10300 | 0.21 | 2.35 | +0.15 (1427) | +0.14 (3310) | −0.40 (796) | 30.1% | 31.1% | 2467 |
| secret_claim | 20932 | 0.21 | 5.85 | – | – | −0.12 (3772) | – | – | 6941 |
| magistrate | 4530 | 0.20 | 2.47 | +0.23 (458) | +0.13 (709) | −0.21 (445) | 39.2% | 36.7% | 1797 |
| sighting | 721 | 0.16 | 2.66 | +0.19 (44) | +0.14 (62) | −0.13 (125) | 41.5% | 31.5% | 13 |
| psychologist | 1694 | 0.15 | 1.28 | +0.33 (50) | +0.32 (85) | −0.11 (101) | 37.0% | 23.4% | 556 |
| claim | 6613 | 0.15 | 5.66 | – | – | −0.19 (171) | – | – | 466 |
| refusal | 23 | 0.14 | 0.18 | – | – | – | – | – | 0 |
| nightwatch | 433 | 0.14 | 1.25 | +0.24 (42) | +0.26 (58) | −0.10 (64) | 42.0% | 33.7% | 0 |
| gift_hint | 5679 | 0.13 | 0.41 | +0.06 (1170) | +0.06 (2106) | – | 35.7% | 35.3% | 883 |
| clerk | 26925 | 0.11 | 4.96 | +0.07 (4069) | +0.07 (7114) | −0.20 (1674) | 36.4% | 33.5% | 5160 |
| seer | 2687 | 0.11 | 5.90 | +0.09 (290) | +0.11 (720) | −0.09 (411) | 28.7% | 35.2% | 327 |
| executor | 800 | 0.08 | 2.61 | – | +0.13 (2) | −0.23 (8) | 0.0% | 0.0% | 38 |
| registrar | 746 | 0.08 | 2.06 | +0.16 (8) | +0.14 (11) | −0.07 (8) | 42.1% | 38.2% | 35 |
| trace | 56 | 0.08 | 0.21 | +0.09 (7) | +0.09 (17) | −0.06 (7) | 29.2% | 37.2% | 9 |
| sexton | 30 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 6358 | 0.51 | 4.25 | +0.52 (811) | +0.38 (1309) | −0.44 (801) | 38.3% | 31.6% | 983 |
| veteran | 386 | 0.30 | 2.31 | +0.57 (28) | +0.55 (15) | −0.18 (45) | 65.1% | 64.8% | 224 |
| gravedigger | 5488 | 0.29 | 4.53 | +0.18 (326) | +0.16 (559) | −0.20 (490) | 36.8% | 36.4% | 2530 |
| monitor | 3049 | 0.28 | 4.14 | +0.20 (338) | +0.18 (637) | −0.20 (289) | 34.7% | 32.1% | 753 |
| archivist | 17951 | 0.28 | 5.14 | +0.63 (703) | +0.55 (1384) | −0.18 (2982) | 33.7% | 33.0% | 6213 |
| chronicler | 3672 | 0.27 | 3.67 | +0.31 (280) | +0.24 (391) | −0.24 (257) | 41.7% | 36.2% | 1800 |
| augur | 485 | 0.25 | 2.14 | +0.23 (26) | +0.23 (48) | −0.15 (28) | 35.1% | 34.7% | 257 |
| rumormonger | 18709 | 0.25 | 4.81 | +0.15 (3030) | +0.13 (4974) | −0.37 (749) | 37.9% | 35.7% | 6208 |
| martyr | 1340 | 0.23 | 2.52 | – | – | −0.16 (186) | – | – | 613 |
| surveyor | 14688 | 0.21 | 5.31 | +0.22 (1512) | +0.19 (2568) | −0.18 (1543) | 37.1% | 34.9% | 5029 |
| confessor | 7620 | 0.21 | 2.35 | +0.15 (1016) | +0.14 (2539) | −0.42 (563) | 28.6% | 30.1% | 1878 |
| magistrate | 3162 | 0.21 | 2.47 | +0.25 (305) | +0.14 (506) | −0.23 (282) | 37.6% | 34.7% | 1298 |
| secret_claim | 9800 | 0.20 | 5.76 | – | – | −0.11 (1453) | – | – | 4097 |
| claim | 2972 | 0.17 | 5.66 | – | – | −0.20 (96) | – | – | 351 |
| sighting | 704 | 0.16 | 2.66 | +0.18 (42) | +0.14 (62) | −0.13 (122) | 40.4% | 31.5% | 13 |
| psychologist | 984 | 0.15 | 1.28 | +0.36 (34) | +0.29 (43) | −0.13 (39) | 44.2% | 21.0% | 358 |
| nightwatch | 417 | 0.15 | 1.25 | +0.24 (42) | +0.26 (58) | −0.10 (60) | 42.0% | 33.7% | 0 |
| refusal | 23 | 0.14 | 0.18 | – | – | – | – | – | 0 |
| gift_hint | 2195 | 0.13 | 0.41 | +0.06 (390) | +0.06 (742) | – | 34.5% | 34.6% | 486 |
| clerk | 9437 | 0.12 | 4.96 | +0.08 (1132) | +0.08 (2148) | −0.21 (522) | 34.5% | 32.2% | 2614 |
| seer | 1833 | 0.11 | 5.20 | +0.09 (168) | +0.12 (474) | −0.09 (288) | 26.2% | 33.5% | 216 |
| executor | 434 | 0.10 | 2.61 | – | +0.13 (2) | −0.23 (8) | 0.0% | 0.0% | 38 |
| registrar | 453 | 0.09 | 2.06 | +0.16 (8) | +0.14 (11) | −0.07 (5) | 42.1% | 38.2% | 26 |
| trace | 56 | 0.08 | 0.21 | +0.09 (7) | +0.09 (17) | −0.06 (7) | 29.2% | 37.2% | 9 |
| sexton | 21 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 41.1% / 38.1% (6467) | – | 24.3% / 25.6% (1537) | – | 25.8% of 1913 | 28.9% of 885 | 1032 (−0.66) / 229 (+0.32) | 253 (−0.26) / 185 (+1.04) |
| archivist | 47.6% / 37.0% (1446) | 0.0% / 37.4% (70) | 2.5% / 22.5% (571) | – | 33.6% of 6071 | 31.0% of 2305 | 467 (−0.16) / 91 (+0.40) | 108 (−0.11) / 113 (+0.41) |
| surveyor | 45.9% / 39.1% (2758) | 15.2% / 36.3% (79) | 18.9% / 25.4% (1243) | – | 31.1% of 3336 | 32.0% of 1284 | 493 (−0.06) / 18 (+0.19) | 213 (−0.06) / 26 (+0.91) |
| secret_claim | – | – | – | – | 40.4% of 1236 | 28.6% of 3332 | 0 / 326 (+0.57) | 0 / 809 (+0.94) |
| clerk | 44.3% / 36.7% (2019) | 24.0% / 34.1% (204) | 17.8% / 23.4% (1057) | – | 15.1% of 1229 | 44.8% of 598 | 980 (−0.06) / 144 (+0.22) | 358 (−0.07) / 85 (+0.37) |
| confessor | 41.4% / 36.2% (1392) | 31.0% / 40.3% (42) | 20.1% / 25.9% (2121) | – | 29.2% of 847 | 52.0% of 525 | 195 (−0.15) / 114 (+0.27) | 366 (−0.12) / 38 (+0.44) |
| dowser | 48.8% / 34.3% (1395) | 9.8% / 37.5% (61) | 18.7% / 25.4% (664) | – | 23.0% of 2243 | 32.6% of 635 | 131 (−0.25) / 11 (+0.50) | 48 (−0.07) / 18 (+0.74) |
| gravedigger | 47.6% / 46.6% (473) | 39.8% / 40.3% (98) | 19.7% / 19.7% (314) | – | 32.0% of 1003 | 24.8% of 617 | 166 (−0.14) / 32 (+1.24) | 163 (−0.09) / 32 (+1.48) |
| chronicler | 46.0% / 39.8% (448) | – | 33.2% / 29.0% (223) | – | 34.5% of 516 | 24.5% of 322 | 162 (−0.41) / 44 (+0.29) | 84 (−0.31) / 73 (+0.87) |
| magistrate | 52.9% / 41.0% (384) | 35.5% / 46.1% (31) | 23.0% / 27.6% (396) | – | 29.9% of 591 | 35.8% of 268 | 86 (−0.15) / 1 (+0.41) | 70 (−0.07) / 20 (+0.26) |
| monitor | 40.5% / 37.0% (662) | 22.2% / 34.3% (9) | 22.4% / 21.2% (304) | – | 34.2% of 593 | 25.4% of 299 | 164 (−0.84) / 98 (+0.26) | 58 (−0.78) / 71 (+1.56) |
| claim | – | – | – | – | 49.1% of 108 | 26.9% of 160 | 33 (−0.07) / 1525 (+0.13) | 66 (−0.08) / 729 (+0.23) |
| gift_hint | 42.5% / 42.8% (466) | 72.7% / 75.0% (11) | 28.1% / 28.1% (655) | – | – | – | 293 (−0.32) / 0 | 267 (−0.32) / 0 |
| seer | 33.8% / 35.8% (455) | 34.1% / 40.8% (41) | 0.0% / 24.4% (146) | – | 35.8% of 656 | 31.8% of 88 | 128 (−0.17) / 17 (+0.41) | 1 (−0.05) / 29 (+0.14) |
| martyr | – | – | – | – | 29.9% of 478 | 38.8% of 49 | 12 (−0.06) / 104 (+0.55) | 0 / 14 (+0.54) |
| psychologist | 57.1% / 29.6% (35) | – | 33.3% / 13.9% (42) | – | 19.2% of 104 | 11.7% of 162 | 100 (−0.11) / 2 (+0.32) | 150 (−0.08) / 27 (+0.36) |
| sighting | 46.0% / 35.7% (63) | 100.0% / 33.3% (1) | 25.7% / 22.9% (35) | 60.0% / 37.5% (5) | 33.1% of 311 | 20.0% of 75 | 0 / 121 (+0.20) | 7 (−0.33) / 55 (+0.30) |
| augur | 47.4% / 40.9% (38) | – | 22.2% / 28.1% (36) | – | 34.6% of 52 | 26.3% of 38 | 22 (−0.69) / 12 (+0.31) | 21 (−0.51) / 9 (+0.28) |
| registrar | 47.1% / 38.0% (17) | – | 0.0% / 40.0% (2) | – | 25.0% of 20 | 0.0% of 5 | 254 (−0.07) / 2 (+0.42) | 114 (−0.07) / 1 (+0.42) |
| executor | – | – | 0.0% / 0.0% (2) | – | 47.1% of 17 | 0.0% of 2 | 239 (−0.06) / 0 | 120 (−0.07) / 0 |
| nightwatch | 45.9% / 35.3% (85) | – | 20.0% / 25.0% (15) | – | 26.2% of 195 | 14.1% of 64 | 26 (−0.19) / 8 (+0.19) | 13 (−0.22) / 11 (+0.06) |
| veteran | 65.1% / 64.8% (43) | – | – | – | 49.4% of 83 | 57.1% of 7 | 25 (−0.50) / 0 | 4 (−0.55) / 0 |
| trace | – | – | – | 29.2% / 37.2% (24) | – | – | – | – |
| refusal | – | – | – | – | – | – | 0 / 6 (+0.18) | 0 / 17 (+0.13) |
| sexton | – | – | – | – | – | – | 20 (−0.06) / 0 | 1 (−0.06) / 0 |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibix2+lamplighterx4+nightwatchx3+refusalx2+sightingx10+trace | 18 | 2.72 | 4.53 | – | – | −4.25 (1) | – | – | 2 |
| item:alibix2+lamplighterx5+nightwatchx3+refusalx2+sightingx13+trace | 18 | 2.66 | 4.68 | – | – | −4.04 (1) | – | – | 2 |
| core:archivist+dowserx4+gravediggerx2+registrarx3+rumormonger+seerx2 | 16 | 2.41 | 6.07 | – | – | −0.66 (2) | – | – | 4 |
| item:lamplighterx3+nightwatchx3+refusalx2+sightingx4 | 16 | 2.37 | 5.25 | – | – | – | – | – | 4 |
| item:alibix8+nightwatchx3+sightingx6+trace | 18 | 2.35 | 5.25 | – | – | – | – | – | 2 |
| core:alibi+chronicler+clerk+dowserx3+lamplighter+nightwatchx2+registrarx2+rumormonger+sightingx6+surveyor+tracex2 | 17 | 2.33 | 5.14 | – | – | – | – | – | 0 |
| item:alibi+lamplighterx3+nightwatchx2+refusalx2+sightingx9+trace | 18 | 2.26 | 4.21 | – | – | −3.27 (2) | – | – | 2 |
| item:alibix6+lamplighterx3+nightwatch+sightingx11+trace | 27 | 2.24 | 4.38 | – | – | – | – | – | 0 |
| item:alibix6+lamplighterx3+nightwatchx2+sightingx12 | 18 | 2.18 | 5.02 | – | – | – | – | – | 0 |
| item:alibix5+lamplighterx2+nightwatchx2+sightingx11 | 27 | 2.18 | 5.24 | – | – | −1.38 (3) | – | – | 0 |
| item:alibix2+lamplighter+nightwatchx3+refusal+sightingx4 | 18 | 2.17 | 6.30 | – | – | −2.33 (2) | – | – | 0 |
| core:alibix5+archivist+clerk+dowserx2+gravedigger+nightwatchx2+rumormonger+sightingx9+trace+veteran | 18 | 2.15 | 4.74 | – | – | – | – | – | 2 |
| item:alibi+lamplighterx3+nightwatchx2+refusalx2+sightingx7+trace | 27 | 2.05 | 4.38 | – | – | −3.55 (3) | – | – | 3 |
| item:alibix5+nightwatchx3+refusalx2+sightingx10 | 18 | 1.99 | 4.86 | – | – | −1.07 (2) | – | – | 2 |
| item:alibix5+coverage+lamplighterx3+nightwatchx3+sightingx4+trace | 18 | 1.98 | 5.13 | – | – | – | – | – | 3 |
| item:alibix5+nightwatchx3+refusalx2+sightingx9 | 18 | 1.88 | 4.84 | +0.10 (1) | – | −0.13 (1) | 100.0% | 50.0% | 4 |
| item:alibix4+nightwatchx2+refusalx2+sightingx6+tracex2 | 16 | 1.79 | 4.70 | – | – | – | – | – | 0 |
| item:alibix6+nightwatchx4+sightingx10+trace | 18 | 1.74 | 4.52 | – | – | – | – | – | 2 |
| item:alibix3+lamplighterx4+nightwatchx2+sightingx4+trace | 17 | 1.73 | 4.47 | – | – | −1.08 (1) | – | – | 5 |
| item:alibi+lamplighterx2+nightwatchx2+refusal+sightingx4+trace | 17 | 1.73 | 3.97 | – | – | −1.68 (3) | – | – | 2 |
| item:alibix9+lamplighterx2+nightwatchx4+sightingx7+trace | 18 | 1.70 | 3.56 | – | – | – | – | – | 4 |
| item:alibix5+nightwatchx2+refusal+sightingx8+tracex2 | 18 | 1.68 | 3.78 | – | – | −1.36 (2) | – | – | 1 |
| item:alibix4+lamplighterx3+nightwatchx2+refusal+sightingx6+trace | 18 | 1.67 | 2.90 | – | – | −1.54 (1) | – | – | 3 |
| item:alibix3+lamplighter+nightwatchx2+refusal+sightingx2 | 18 | 1.67 | 4.30 | – | – | −0.59 (2) | – | – | 2 |
| item:alibi+lamplighterx2+nightwatchx3+refusalx2+sightingx2+trace | 17 | 1.67 | 4.49 | – | – | −1.17 (2) | – | – | 0 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:dowser+magistrate+rumormonger | 25 | 0.48 | 1.94 | – | +0.07 (1) | – | 0.0% | 0.0% | 9 |
| npc:clerk+locationx2+refusal+trace | 16 | 0.45 | 1.52 | +0.66 (4) | – | – | 100.0% | 100.0% | 8 |
| npc:confessorx2+dowserx2+rumormonger | 16 | 0.43 | 1.24 | – | +0.50 (2) | −0.31 (1) | 0.0% | 12.5% | 6 |
| npc:archivist+claim+clerk+rumormonger+sighting | 15 | 0.42 | 1.66 | +1.05 (3) | – | −0.25 (3) | 100.0% | 77.8% | 1 |
| player:claim+contextx4+coverage+nightwatch+trace | 11 | 0.42 | 0.75 | – | – | −0.05 (1) | – | – | 2 |
| npc:dowser+martyr | 10 | 0.41 | 1.51 | – | – | −0.55 (1) | – | – | 4 |
| npc:lamplighterx2+nightwatchx2+rumormonger | 27 | 0.38 | 1.50 | +0.22 (6) | +0.11 (1) | – | 85.7% | 39.5% | 1 |
| npc:augur+confessor+magistrate+rumormonger+sighting | 42 | 0.34 | 1.75 | +0.22 (5) | +0.09 (2) | −0.29 (5) | 71.4% | 64.3% | 8 |
| npc:chronicler+dowserx3 | 12 | 0.33 | 1.13 | +0.27 (1) | +0.24 (1) | – | 50.0% | 33.3% | 6 |
| npc:confessor+monitorx2+rumormonger+surveyor | 22 | 0.33 | 1.66 | – | +0.11 (1) | – | 0.0% | 33.3% | 9 |
| npc:archivist+confessorx3+dowserx2+nightwatchx4+registrarx2+rumormonger+seerx2 | 41 | 0.30 | 2.08 | +0.40 (2) | +0.12 (1) | – | 66.7% | 66.7% | 6 |
| npc:archivist+clerk+lamplighterx3+sighting+surveyor | 14 | 0.30 | 1.08 | +0.10 (1) | +0.09 (2) | – | 33.3% | 25.0% | 2 |
| npc:archivist+chronicler+sighting | 15 | 0.29 | 1.05 | – | – | −0.21 (1) | – | – | 5 |
| player:context+dowser+location+rumormonger | 15 | 0.29 | 0.71 | +0.70 (2) | +0.12 (1) | – | 66.7% | 33.3% | 6 |
| npc:archivist+clerk+confessorx2+evening+executorx2+rumormonger | 19 | 0.29 | 0.84 | +0.26 (1) | – | – | 100.0% | 100.0% | 9 |
| npc:dowser+lamplighter+nightwatchx2+trace | 34 | 0.29 | 2.43 | +0.10 (4) | – | −0.05 (1) | 100.0% | 23.8% | 9 |
| npc:archivist+magistrate+registrar+rumormonger+secret_claim | 65 | 0.28 | 1.68 | +0.14 (2) | +0.08 (1) | −0.12 (9) | 66.7% | 38.9% | 14 |
| player:alibi+contextx2+coverage+evening+location | 16 | 0.28 | 1.45 | – | – | −0.12 (1) | – | – | 11 |
| npc:chronicler+confessor+rumormonger | 11 | 0.28 | 1.33 | +0.74 (3) | +0.09 (1) | – | 75.0% | 45.8% | 1 |
| player:dowserx2+locationx2 | 21 | 0.27 | 0.96 | +0.90 (2) | +0.10 (1) | −0.50 (1) | 66.7% | 25.0% | 9 |
| npc:confessor+lamplighter+nightwatchx2 | 18 | 0.27 | 1.81 | +0.08 (2) | +0.07 (2) | – | 50.0% | 36.7% | 3 |
| npc:confessor+dowser+registrar+surveyor | 79 | 0.27 | 1.31 | – | +0.24 (16) | – | 0.0% | 0.0% | 13 |
| npc:archivist+augurx2+dowserx2+executorx2+gravedigger+sighting | 17 | 0.26 | 1.25 | – | +0.10 (2) | – | 0.0% | 0.0% | 5 |
| npc:clerk+dowserx3+registrarx2+rumormonger+sighting | 26 | 0.26 | 1.29 | – | – | – | – | – | 12 |
| player:archivist+nightwatch+refusal | 10 | 0.26 | 0.58 | – | +0.05 (1) | – | 0.0% | 40.0% | 2 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 2 — seeds 100386 (timeout), 100012 (timeout)
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 366.4 | 776.3 | 1599.7 |

Slowest seeds: 100177 (10 NPCs bot, 1600 s), 100013 (10 NPCs bot, 1533 s), 100057 (10 NPCs bot, 1522 s), 100032 (10 NPCs bot, 1518 s), 100301 (10 NPCs bot, 1489 s), 100075 (10 NPCs bot, 1482 s), 100132 (10 NPCs bot, 1415 s), 100008 (10 NPCs bot, 1404 s), 100343 (10 NPCs bot, 1256 s), 100174 (10 NPCs bot, 1213 s), 100430 (10 NPCs bot, 1166 s), 100241 (10 NPCs bot, 1158 s), 100096 (10 NPCs bot, 1147 s), 100037 (10 NPCs bot, 1143 s), 100098 (10 NPCs bot, 1131 s), 100189 (10 NPCs bot, 1113 s), 100077 (10 NPCs bot, 1109 s), 100157 (10 NPCs bot, 1084 s), 100159 (10 NPCs bot, 1043 s), 100418 (10 NPCs bot, 1006 s)

