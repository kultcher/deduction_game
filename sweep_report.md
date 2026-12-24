# Balance sweep report

Records: 497 games, 3 failed, 0 stuck (left out of the rates). Commit(s): `2bdf0d4f6f`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 497 | 63.0% (58.6%–67.1%) | 4.32 | 0.78 | 1.95 | 2.48 | 5.6% | 0.13 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 8.38 | 14.4% | 21.8% | 3.44 | 12.8% | 12.2% | 9.9% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=497)

- The Demon's host was executed.: 313 (63.0%)
- Only two townsfolk remain and the Demon still walks among them.: 126 (25.4%)
- No good soul remains.: 58 (11.7%)
- Demon evidence on the board: 99.8% of games; good win rate 62.9% of 496
- Demon evidence reachable: 76.5% of games; good win rate 60.8% of 380
- Neither: 0.2% of games; good win rate 100.0% of 1
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, bot insight 1.0

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| dowser | 188 | 72.3% | 309 | 57.3% | +15.1 (+6.6 to +23.5) **\*** |
| surveyor | 262 | 58.4% | 235 | 68.1% | -9.7 (-18.1 to -1.3) **\*** |
| gravedigger | 182 | 57.7% | 315 | 66.0% | -8.3 (-17.2 to +0.5) |
| chronicler | 100 | 57.0% | 397 | 64.5% | -7.5 (-18.3 to +3.3) |
| martyr | 110 | 57.3% | 387 | 64.6% | -7.3 (-17.7 to +3.1) |
| archivist | 263 | 65.8% | 234 | 59.8% | +6.0 (-2.6 to +14.5) |
| warden | 134 | 67.2% | 363 | 61.4% | +5.7 (-3.7 to +15.1) |
| clerk | 295 | 65.1% | 202 | 59.9% | +5.2 (-3.5 to +13.9) |
| augur | 111 | 59.5% | 386 | 64.0% | -4.5 (-14.8 to +5.8) |
| confessor | 129 | 59.7% | 368 | 64.1% | -4.4 (-14.2 to +5.3) |
| seer | 109 | 59.6% | 388 | 63.9% | -4.3 (-14.7 to +6.1) |
| veteran | 115 | 66.1% | 382 | 62.0% | +4.0 (-5.9 to +14.0) |
| nightwatch | 165 | 65.5% | 332 | 61.7% | +3.7 (-5.2 to +12.7) |
| monitor | 122 | 65.6% | 375 | 62.1% | +3.4 (-6.3 to +13.2) |
| rumormonger | 290 | 62.1% | 207 | 64.3% | -2.2 (-10.8 to +6.4) |
| medium | 159 | 61.6% | 338 | 63.6% | -2.0 (-11.1 to +7.2) |
| lamplighter | 142 | 64.1% | 355 | 62.5% | +1.5 (-7.8 to +10.9) |
| psychologist | 81 | 61.7% | 416 | 63.2% | -1.5 (-13.0 to +10.1) |
| sexton | 100 | 64.0% | 397 | 62.7% | +1.3 (-9.3 to +11.8) |
| executor | 83 | 63.9% | 414 | 62.8% | +1.1 (-10.3 to +12.4) |
| registrar | 240 | 63.3% | 257 | 62.6% | +0.7 (-7.8 to +9.2) |
| magistrate | 99 | 62.6% | 398 | 63.1% | -0.4 (-11.1 to +10.2) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling | 260 | 67.7% | 237 | 57.8% | +9.9 (+1.4 to +18.4) **\*** |
| revenant | 257 | 60.3% | 240 | 65.8% | -5.5 (-14.0 to +3.0) |
| poisoner | 239 | 61.1% | 258 | 64.7% | -3.6 (-12.1 to +4.9) |
| scion | 238 | 62.6% | 259 | 63.3% | -0.7 (-9.2 to +7.8) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 135 | 53.3% | 362 | 66.6% | -13.2 (-23.0 to -3.5) **\*** |
| ill_omened | 125 | 68.0% | 372 | 61.3% | +6.7 (-2.8 to +16.3) |
| marked | 126 | 67.5% | 371 | 61.5% | +6.0 (-3.6 to +15.6) |
| unrequited | 111 | 64.0% | 386 | 62.7% | +1.3 (-8.9 to +11.4) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 5 night-walkers | 83 | 72.3% | 414 | 61.1% | +11.2 (+0.5 to +21.9) **\*** |
| 3 night-walkers | 235 | 60.4% | 262 | 65.3% | -4.8 (-13.3 to +3.7) |
| 4 night-walkers | 179 | 62.0% | 318 | 63.5% | -1.5 (-10.4 to +7.4) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 295 | 3.3 | 10.2% | 10.2% | 95.6% |
| rumormonger | 290 | 3.5 | 7.9% | 13.4% | 97.2% |
| archivist | 263 | 3.0 | 14.8% | 15.2% | 97.0% |
| surveyor | 262 | 3.5 | 9.2% | 14.9% | 95.0% |
| registrar | 240 | 2.7 | 28.3% | 9.6% | 88.3% |
| dowser | 188 | 2.2 | 44.7% | 8.5% | 91.5% |
| gravedigger | 182 | 2.3 | 38.5% | 9.9% | 91.2% |
| nightwatch | 165 | 1.9 | 60.0% | 4.8% | 87.3% |
| medium | 159 | 2.7 | 27.0% | 11.3% | 84.9% |
| lamplighter | 142 | 2.2 | 41.5% | 7.7% | 78.2% |
| warden | 134 | 2.4 | 35.8% | 11.9% | 86.6% |
| confessor | 129 | 2.5 | 33.3% | 9.3% | 89.1% |
| monitor | 122 | 2.5 | 30.3% | 5.7% | 87.7% |
| veteran | 115 | 3.8 | 2.6% | 12.2% | 96.5% |
| augur | 111 | 2.6 | 29.7% | 5.4% | 87.4% |
| martyr | 110 | 3.1 | 10.9% | 8.2% | 90.0% |
| seer | 109 | 2.4 | 38.5% | 10.1% | 88.1% |
| chronicler | 100 | 3.1 | 15.0% | 13.0% | 79.0% |
| sexton | 100 | 2.8 | 22.0% | 16.0% | 78.0% |
| magistrate | 99 | 2.6 | 31.3% | 7.1% | 85.9% |
| executor | 83 | 2.6 | 28.9% | 9.6% | 85.5% |
| psychologist | 81 | 2.8 | 24.7% | 6.2% | 81.5% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 114 | 67 | 0.0% | 66.7% |
| surveyor | 103 | 17 | 3.9% | 63.1% |
| archivist | 95 | 22 | 4.2% | 62.1% |
| gravedigger | 92 | 22 | 2.2% | 65.2% |
| dowser | 86 | 25 | 0.0% | 68.6% |
| lamplighter | 85 | 57 | 0.0% | 69.4% |
| clerk | 83 | 22 | 2.4% | 65.1% |
| rumormonger | 83 | 18 | 6.0% | 67.5% |
| registrar | 72 | 15 | 1.4% | 79.2% |
| medium | 71 | 44 | 1.4% | 67.6% |
| nightwatch | 70 | 37 | 0.0% | 58.6% |
| magistrate | 68 | 14 | 0.0% | 66.2% |
| psychologist | 68 | 12 | 0.0% | 58.8% |
| seer | 65 | 22 | 0.0% | 52.3% |
| executor | 62 | 14 | 0.0% | 51.6% |
| warden | 58 | 52 | 1.7% | 72.4% |
| augur | 53 | 11 | 0.0% | 52.8% |
| chronicler | 52 | 17 | 0.0% | 69.2% |
| monitor | 36 | 9 | 0.0% | 69.4% |
| martyr | 20 | 0 | 5.0% | 55.0% |
| veteran | 10 | 0 | 0.0% | 90.0% |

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
| No kill night survived since the claim | 44 | 20.5% | – |
| One kill night survived | 201 | 41.8% | 36% |
| Two or more | 84 | 48.8% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 672 | 398 | 59.2% | 65% |
| Mid claim (worth 3) | 1021 | 444 | 43.5% | 41% |
| Low claim (worth 2) | 386 | 127 | 32.9% | – |
| Claim worth nothing now (spent, Martyr, ...) | 2860 | 382 | 13.4% | – |
| The Warden | 129 | 63 | 48.8% | 22% |
| Never claimed | 3032 | 246 | 8.1% | 8% |

- Strong good claimants hanged: 53 of 624 (8.5%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.78 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 134, Minion 143, both 0, neither 112 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 353 (0.16 a day across the town; reference about 0.4). Good askers naming evil: 252 of 292 (86.3%) (reference 81%).
- Lookouts kept by the player (bot cells only): 1348; saw someone 934; saw the Demon 489.
- Vouches for a claim: 0.39 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.39 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 63.
- Readings about others doubted: 0.60 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 27.33 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.07 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 220 of 348 (63.2%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 1775 kill choices (40 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 138 of 1735 (8.0%), and to spare its Demon frame in 346 of 1735 (19.9%).
- Evil reworking a made-up reading: 44 of 3106 (1.4%) of the checked readings (3157 made up, 51 never checked). Of the rest: kept 2654, slipped through unnoticed 188, held back 210, told true instead 10.
- "I lost the thread" in answer to a presented case: 743 of 15344 (4.8%) of fresh hearings ("that doesn't square with what I know": 102, apart).
- Spare the Delusional (smarter evil 3.1): evil took 129 kill candidates to be Delusional, 70 of 129 (54.3%) of them rightly; it saw through 70 of 364 (19.2%) of the real Delusional's candidacies. The spare changed the pick 18 times; 7 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 8 claimants poisoned (7 after a wrong poisoned reading, 1 after only true clears), declined 12, broke off 0. Kept poisoned 6 nights; of the 5 readings shared from them, 5 of 5 (100.0%) misled. Killed all the same while kept: 3.
- A failed kill's penalty lifted once its protector was gone: 9 candidacies; the Demon went back for them 4 times.
- Reading an unclaimed walker (smarter evil 3.5): 62 kill candidacies carried the walker bonus. Really a walking gift: 53 of 62 (85.5%); the Unrequited: 3; anything else: 6. The bonus changed the pick 24 times; 34 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 45 opportunities in 497 games (0.09 a game, 0.03 per evil soul); evil took 22 of 45 (48.9%). Told by gossip 10 times, at the meeting 19. Listeners noticed the swap 0 times (and an honest relay clashed 0 times).
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.184, good 0.106, evil/good 1.74× (target about 1.5×, #1106). Of all accusations: evil 1021 of 2804 (36.4%), good 1112 of 4316 (25.8%). Evil borrowed the town's reason: 979; held its tongue: 1149.
- The Revenant as evil's frame (#1107): dealt in 257 game(s); evil switched to it in 257 of 257 (100.0%); hanged in 129, with its curse ready in 122; evil won 102 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 749 of 18431 (4.1%) of good votes (3800 carried the preference); in 297 of 497 (59.8%) games.

**Case reach by badge** (each listener's first hearing of a presented case)

| Badge | Hearings | Accept / partial / reject | Mean move toward the claim | Moved against | Cards push against | Voted on the target that day | Voted yes | Of those votes, near the line |
|---|---|---|---|---|---|---|---|---|
| strong | 635 | 494 / 93 / 48 | +0.133 | 0.9% | 18.7% | 599 | 93.0% | 3.5% |
| damning | 22 | 9 / 12 / 1 | +0.065 | 4.5% | 13.6% | 22 | 100.0% | 0.0% |
| moderate | 1680 | 1009 / 431 / 240 | +0.098 | 2.4% | 13.9% | 1496 | 83.7% | 8.1% |
| weak | 4130 | 985 / 1530 / 1615 | +0.043 | 1.6% | 3.5% | 2587 | 61.4% | 12.0% |
| contradicts | 42 | 4 / 10 / 28 | +0.014 | 21.4% | 2.4% | 33 | 60.6% | 3.0% |
| ungraded | 2486 | 628 / 268 / 1590 | +0.024 | 10.1% | 0.0% | 2463 | 79.7% | 6.0% |
| none | 1664 | 159 / 583 / 922 | +0.021 | 6.6% | 1.9% | 1408 | 73.5% | 8.0% |

Near-the-line carry is a stand-in (no dry votes): of the listeners who voted on the case's target the same day, how many voted yes and how many sat within 0.05 of the line. It shows who was carried, not a before and after.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 97 | 491 | 5.06 |
| damning | 6 | 18 | 3.00 |
| moderate | 302 | 1320 | 4.37 |
| weak | 816 | 2420 | 2.97 |
| contradicts | 179 | 367 | 2.05 |
| none | 1758 | 3609 | 2.05 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| lamplighter | 340 | 33.2% | 14.4% |
| nightwatch | 289 | 10.0% | – |
| dowser | 281 | 43.4% | 27.3% |
| seer | 254 | 18.9% | 50.0% |
| gravedigger | 131 | 37.4% | – |
| surveyor | 106 | 29.2% | 50.0% |
| archivist | 97 | 0.0% | – |
| clerk | 84 | 2.4% | – |

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=497 games, 16482 good votes)

- Yes: 8088 (49.1%). Close: 1420 (8.6%). Pivotal: 2844 (17.3%); close and pivotal: 300 (1.8%).
- After a case about the nominee that day: 7231 votes, 5140 (71.1%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 7092 | 1315 |
| shared_execution_priority | 956 | 154 |
| town_pressure | 949 | 184 |
| prefers_block | 749 | 313 |
| player_votes_yes | 493 | 110 |
| self_nomination | 189 | 10 |
| player_votes_no | 113 | 34 |
| revenant_curse | 107 | 13 |
| gravedigger_wants_hanging | 54 | 11 |
| ill_omened_cost | 33 | 10 |
| trusts_nominee | 30 | 9 |
| resentment | 5 | 0 |
| distrusts_nominator | 4 | 3 |

## The belief model at the vote, and the killer's traces

For each good voter's ballot, the voter's chance that the nominee is evil as the judge weighs it and as the voter acts on it (after the acting squash, the badge lift and the player's words), from the refresh the vote read (tools/sweep_taps.gd). Killer traces: each searched kill scene's place-trace left by the killer, and whether the town could see that the killer fits it (their work, or a haunt the player had learned by the end; a passing walker's trace is left out).

### 10 NPCs, bot insight 1.0 (n=497 games, 16130 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.036, mean size 0.047. On opposite sides of even odds: 1036 (6.4%), the acting value the higher in 56.
- On evil nominees (9459 ballots): judge 0.689, acting 0.642.
- On good nominees (6671 ballots): judge 0.457, acting 0.434.
- Searched killer place-traces: 1459. The killer's match visible to the town: 906 (62.1%); only through a haunt no card shows: 553 (37.9%); no match at all: 0 (0.0%).

## Where rapport, credibility and NPC trust come from

Every change to the three values, by the event that made it (sim/value_tally.gd). Share of movement is the source's absolute change over the value's total; a source at 40% or more is flagged dominant, under 1% near zero. Bot and passive cells are separate: a passive player does almost nothing, so its rapport and credibility rows show the town's own drift, not "no effect". Credibility moves only at dawn, toward the track record's target; "track record: <kind>" is each kind of claim's exact share of that move, beside the pull toward the middle, the declaration offset and the clamp.

### 10 NPCs, bot insight 1.0 (n=497 games)

**Rapport (NPCs' trust in the player):** per game, net +0.456, total movement 1.888.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| the Demonologist nominated me | 20.6% | 2.59 | -0.1500 | -0.3884 |  |
| a civil conversation with the Demonologist | 17.8% | 8.41 | +0.0400 | +0.3362 |  |
| the Demonologist voted to hang me | 9.2% | 2.18 | -0.0800 | -0.1745 |  |
| the Demonologist voted to spare me | 7.6% | 3.60 | +0.0400 | +0.1437 |  |
| time softens past slights | 5.9% | 4.79 | +0.0233 | +0.1116 |  |
| the Demonologist spared <someone>, whom I trust | 5.0% | 1.58 | +0.0598 | +0.0947 |  |
| the Demonologist spared me | 4.5% | 0.57 | +0.1488 | +0.0841 |  |
| the Demonologist was proven right about <someone> | 4.3% | 0.72 | +0.1130 | +0.0818 |  |
| the Demonologist kept their word | 2.7% | 1.14 | +0.0447 | +0.0512 |  |
| the Demonologist overruled my nomination | 2.4% | 0.57 | -0.0802 | -0.0454 |  |
| shared their gift with the Demonologist | 2.3% | 1.47 | +0.0300 | +0.0442 |  |
| the presented reports support the argument | 2.1% | 2.01 | +0.0199 | +0.0402 |  |
| the Demonologist warded their door | 1.9% | 0.73 | +0.0500 | +0.0367 |  |
| the Demonologist agreed with me | 1.4% | 1.29 | +0.0200 | +0.0258 |  |
| the Demonologist's ward stopped the Demon at my door | 1.3% | 0.12 | +0.2000 | +0.0237 |  |
| the Demonologist offered to watch over me tonight | 1.2% | 0.77 | +0.0300 | +0.0231 |  |
| the Demonologist disagreed with me | 1.2% | 0.73 | -0.0300 | -0.0219 |  |
| the Demonologist offered to keep watch for me tonight | 1.1% | 0.69 | +0.0300 | +0.0206 |  |
| pressed with # questions today | 1.1% | 0.51 | -0.0404 | -0.0206 |  |
| the Demonologist took stock of <someone> as I do | 0.9% | 0.84 | +0.0200 | +0.0167 | near zero |
| apology: the Demonologist voted to hang me | 0.7% | 0.36 | +0.0391 | +0.0141 | near zero |
| grief: the Demonologist voted to hang <someone> | 0.7% | 0.12 | -0.1125 | -0.0140 | near zero |
| grief: the Demonologist nominated <someone> | 0.7% | 0.08 | -0.1654 | -0.0136 | near zero |
| the Demonologist took stock of <someone> otherwise | 0.6% | 0.39 | -0.0300 | -0.0118 | near zero |
| the Demonologist padded a case with thin circumstantial smears | 0.5% | 1.25 | -0.0078 | -0.0097 | near zero |
| apology: the Demonologist disagreed with me | 0.4% | 0.44 | +0.0150 | +0.0066 | near zero |
| apology: the Demonologist nominated me | 0.3% | 0.13 | +0.0375 | +0.0050 | near zero |
| the Demonologist backed hanging <someone>, an innocent friend | 0.2% | 0.07 | -0.0594 | -0.0039 | near zero |
| pressed again before the town about night #, when they were home | 0.2% | 0.09 | -0.0417 | -0.0037 | near zero |
| apology: the Demonologist overruled my nomination | 0.2% | 0.09 | +0.0391 | +0.0036 | near zero |
| apology: pressed with # questions today | 0.2% | 0.17 | +0.0208 | +0.0035 | near zero |
| the Demonologist broke my confidence at the meeting | 0.2% | 0.02 | -0.1452 | -0.0029 | near zero |
| the Demonologist broke their word | 0.1% | 0.02 | -0.0800 | -0.0019 | near zero |
| apology: grief: the Demonologist voted to hang <someone> | 0.1% | 0.04 | +0.0420 | +0.0017 | near zero |
| the Demonologist spared <someone>, whom I suspect | 0.1% | 0.01 | -0.1000 | -0.0012 | near zero |
| the Demonologist pressed me with evidence | 0.1% | 0.02 | -0.0605 | -0.0010 | near zero |
| the Demonologist kept my secret today | 0.0% | 0.03 | +0.0291 | +0.0008 | near zero |
| apology: grief: the Demonologist nominated <someone> | 0.0% | 0.02 | +0.0480 | +0.0008 | near zero |
| the Demonologist pressed me before the town without cause | 0.0% | 0.02 | -0.0300 | -0.0006 | near zero |
| the presented reports argue against the claim | 0.0% | 0.02 | -0.0200 | -0.0004 | near zero |
| apology: the Demonologist backed hanging <someone>, an innocent friend | 0.0% | 0.01 | +0.0300 | +0.0004 | near zero |
| apology: the Demonologist took stock of <someone> otherwise | 0.0% | 0.03 | +0.0150 | +0.0004 | near zero |
| apology: the Demonologist pressed me with evidence | 0.0% | 0.02 | +0.0230 | +0.0004 | near zero |
| apology: the Demonologist broke their word | 0.0% | 0.01 | +0.0400 | +0.0002 | near zero |
| apology: the Demonologist spared <someone>, whom I suspect | 0.0% | 0.00 | +0.0500 | +0.0001 | near zero |
| apology: pressed again before the town about night #, when they were home | 0.0% | 0.00 | +0.0317 | +0.0001 | near zero |

**Credibility (the player's track record):** per game, net +0.244, total movement 0.816.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| track record: nomination | 22.7% | 6.64 | +0.0223 | +0.1482 |  |
| track record: voted to hang | 20.0% | 9.65 | +0.0089 | +0.0857 |  |
| track record: presented case | 19.9% | 7.12 | -0.0022 | -0.0154 |  |
| pull toward the middle | 19.3% | 9.45 | -0.0093 | -0.0881 |  |
| track record: direct claim (accuse or defend) | 7.0% | 2.76 | +0.0159 | +0.0439 |  |
| track record: scorched sigil | 5.1% | 0.95 | +0.0437 | +0.0416 |  |
| track record: bare nomination | 4.3% | 1.52 | +0.0131 | +0.0200 |  |
| track record: answered a question | 0.9% | 0.53 | +0.0051 | +0.0027 | near zero |
| track record: took stock at the meeting | 0.8% | 0.47 | +0.0093 | +0.0044 | near zero |
| track record: said in conversation | 0.2% | 0.09 | +0.0086 | +0.0008 | near zero |

**NPCs' trust in each other:** per game, net -1.860, total movement 10.554.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| voted to hang me | 21.0% | 22.80 | -0.0972 | -2.2155 |  |
| agreement | 16.7% | 87.97 | +0.0200 | +1.7585 |  |
| nominated me | 12.9% | 6.03 | -0.2255 | -1.3596 |  |
| accused me | 12.2% | 13.11 | -0.0979 | -1.2838 |  |
| voted to spare me | 7.1% | 25.03 | +0.0300 | +0.7502 |  |
| reading confirmed (moderate) | 6.4% | 5.75 | +0.1178 | +0.6777 |  |
| accused me (sighting) | 5.8% | 1.89 | -0.3231 | -0.6098 |  |
| reading confirmed (known) | 4.2% | 2.27 | +0.1952 | +0.4427 |  |
| private share (gossip bond) | 3.2% | 16.94 | +0.0182 | +0.3088 |  |
| reading confirmed (small) | 2.9% | 5.10 | +0.0598 | +0.3050 |  |
| accused me (reading) | 2.8% | 0.93 | -0.3166 | -0.2943 |  |
| reading about others clashed with mine | 1.8% | 0.59 | -0.3210 | -0.1892 |  |
| hid an unrequited love | 1.5% | 0.52 | -0.2999 | -0.1569 |  |
| caught lying about another | 0.6% | 0.23 | -0.2795 | -0.0636 | near zero |
| confided in (listener) | 0.5% | 0.63 | +0.0796 | +0.0504 | near zero |
| confided in (teller) | 0.2% | 0.63 | +0.0399 | +0.0253 | near zero |
| grief: nominated a friend | 0.2% | 0.15 | -0.1091 | -0.0169 | near zero |
| warden save (warden) | 0.1% | 0.10 | +0.0910 | +0.0088 | near zero |
| warden save (saved) | 0.0% | 0.06 | +0.0755 | +0.0047 | near zero |
| warden save (withdrawn) | 0.0% | 0.02 | -0.0938 | -0.0015 | near zero |
| warden save (doubted) | 0.0% | 0.03 | -0.0474 | -0.0012 | near zero |

## Marked watch

- Games with Marked dealt: 126; with an evil Marked claim: 30.
- (a) The real holder was never hanged: 29 of 30 games with an evil Marked claim; 111 of 126 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 0 | — | 0 | 0 | 0 |
| Minion | 1 | -0.007 | 1 | 0 | 1 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (497 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 9273 | 0.50 | 4.61 | +0.54 (1327) | +0.36 (1761) | −0.43 (1124) | 43.0% | 33.3% | 1387 |
| gravedigger | 7707 | 0.32 | 5.16 | +0.18 (430) | +0.16 (732) | −0.21 (804) | 37.0% | 36.3% | 3240 |
| monitor | 4688 | 0.30 | 3.92 | +0.20 (451) | +0.17 (844) | −0.19 (504) | 34.8% | 33.6% | 1186 |
| archivist | 44743 | 0.29 | 5.89 | +0.61 (2134) | +0.57 (4010) | −0.19 (8828) | 34.7% | 34.2% | 11430 |
| veteran | 507 | 0.28 | 0.99 | +0.50 (44) | +0.40 (10) | −0.21 (41) | 81.5% | 44.9% | 255 |
| chronicler | 6256 | 0.27 | 3.52 | +0.33 (565) | +0.25 (651) | −0.21 (535) | 46.5% | 40.9% | 2770 |
| martyr | 2725 | 0.26 | 2.52 | – | – | −0.18 (513) | – | – | 1078 |
| rumormonger | 47917 | 0.24 | 5.33 | +0.14 (9184) | +0.13 (14921) | −0.37 (2174) | 38.1% | 35.6% | 11593 |
| augur | 624 | 0.22 | 2.15 | +0.18 (49) | +0.21 (89) | −0.16 (34) | 35.5% | 30.9% | 274 |
| magistrate | 4490 | 0.22 | 2.49 | +0.18 (421) | +0.14 (721) | −0.21 (468) | 36.9% | 36.7% | 1697 |
| surveyor | 38690 | 0.21 | 5.31 | +0.22 (4775) | +0.20 (7858) | −0.19 (4652) | 37.8% | 34.6% | 9438 |
| secret_claim | 20118 | 0.21 | 5.85 | – | – | −0.12 (3612) | – | – | 6411 |
| confessor | 9993 | 0.20 | 2.35 | +0.15 (1376) | +0.14 (3305) | −0.40 (760) | 29.4% | 30.3% | 2295 |
| sighting | 738 | 0.16 | 2.66 | +0.21 (44) | +0.14 (62) | −0.12 (130) | 41.5% | 31.6% | 16 |
| psychologist | 1764 | 0.15 | 1.37 | +0.38 (53) | +0.33 (101) | −0.10 (131) | 34.4% | 30.2% | 595 |
| claim | 6311 | 0.15 | 5.35 | – | – | −0.20 (123) | – | – | 322 |
| nightwatch | 362 | 0.14 | 1.22 | +0.23 (39) | +0.23 (51) | −0.11 (56) | 43.3% | 35.0% | 3 |
| gift_hint | 5294 | 0.14 | 0.41 | +0.06 (1061) | +0.06 (1940) | – | 35.4% | 34.7% | 742 |
| refusal | 26 | 0.13 | 0.18 | – | – | – | – | – | 0 |
| seer | 2632 | 0.12 | 5.89 | +0.09 (279) | +0.11 (721) | −0.10 (404) | 27.9% | 34.9% | 293 |
| clerk | 26238 | 0.11 | 4.96 | +0.07 (3917) | +0.07 (6801) | −0.20 (1630) | 36.5% | 33.5% | 5069 |
| registrar | 827 | 0.11 | 1.98 | +0.12 (33) | +0.13 (43) | −0.81 (4) | 43.4% | 40.1% | 56 |
| trace | 61 | 0.08 | 0.21 | +0.08 (9) | +0.09 (18) | −0.06 (5) | 33.3% | 39.5% | 14 |
| executor | 786 | 0.08 | 1.45 | +0.07 (2) | +0.07 (2) | −0.24 (2) | 50.0% | 50.0% | 23 |
| sexton | 39 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 6133 | 0.49 | 4.26 | +0.51 (812) | +0.37 (1263) | −0.44 (768) | 39.1% | 32.2% | 948 |
| gravedigger | 5589 | 0.32 | 4.53 | +0.17 (337) | +0.16 (583) | −0.22 (484) | 36.6% | 36.3% | 2475 |
| veteran | 354 | 0.29 | 0.99 | +0.53 (24) | +0.35 (9) | −0.20 (22) | 72.7% | 46.3% | 198 |
| archivist | 17888 | 0.28 | 5.13 | +0.61 (675) | +0.56 (1378) | −0.19 (2991) | 32.9% | 32.8% | 6149 |
| monitor | 3126 | 0.28 | 3.92 | +0.21 (328) | +0.18 (634) | −0.19 (306) | 34.1% | 33.2% | 813 |
| chronicler | 3565 | 0.28 | 3.08 | +0.35 (294) | +0.24 (344) | −0.22 (238) | 46.1% | 39.9% | 1755 |
| martyr | 1313 | 0.24 | 2.52 | – | – | −0.17 (196) | – | – | 624 |
| rumormonger | 18684 | 0.24 | 5.33 | +0.14 (2963) | +0.13 (4882) | −0.35 (764) | 37.8% | 35.6% | 6291 |
| augur | 396 | 0.23 | 2.15 | +0.21 (25) | +0.22 (51) | −0.18 (20) | 32.9% | 29.6% | 192 |
| surveyor | 14825 | 0.22 | 5.31 | +0.22 (1549) | +0.19 (2603) | −0.20 (1518) | 37.3% | 34.8% | 5066 |
| magistrate | 2955 | 0.21 | 2.49 | +0.19 (286) | +0.14 (503) | −0.24 (262) | 36.2% | 35.7% | 1192 |
| confessor | 7507 | 0.21 | 2.35 | +0.15 (1005) | +0.14 (2540) | −0.44 (543) | 28.3% | 29.7% | 1800 |
| secret_claim | 9392 | 0.20 | 5.75 | – | – | −0.11 (1372) | – | – | 3811 |
| sighting | 721 | 0.16 | 2.66 | +0.20 (42) | +0.14 (62) | −0.12 (127) | 40.4% | 31.6% | 16 |
| claim | 2836 | 0.16 | 5.33 | – | – | −0.19 (85) | – | – | 266 |
| psychologist | 1101 | 0.16 | 1.37 | +0.35 (32) | +0.32 (53) | −0.11 (73) | 37.6% | 29.9% | 408 |
| nightwatch | 355 | 0.14 | 1.22 | +0.23 (39) | +0.21 (48) | −0.11 (56) | 44.8% | 34.9% | 3 |
| gift_hint | 2058 | 0.13 | 0.41 | +0.06 (349) | +0.06 (670) | – | 34.2% | 34.3% | 454 |
| refusal | 26 | 0.13 | 0.18 | – | – | – | – | – | 0 |
| clerk | 9242 | 0.12 | 4.96 | +0.08 (1108) | +0.07 (2095) | −0.21 (507) | 34.6% | 32.2% | 2547 |
| seer | 1853 | 0.11 | 5.20 | +0.09 (163) | +0.12 (471) | −0.09 (296) | 25.7% | 33.1% | 207 |
| registrar | 500 | 0.11 | 1.98 | +0.13 (18) | +0.14 (28) | −0.81 (4) | 39.1% | 39.0% | 42 |
| executor | 376 | 0.09 | 1.45 | – | – | −0.24 (2) | – | – | 13 |
| trace | 61 | 0.08 | 0.21 | +0.08 (9) | +0.09 (18) | −0.06 (5) | 33.3% | 39.5% | 14 |
| sexton | 22 | 0.06 | 0.07 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 41.2% / 38.1% (6298) | – | 23.7% / 25.8% (1547) | – | 24.9% of 1911 | 30.2% of 958 | 986 (−0.66) / 232 (+0.32) | 271 (−0.27) / 190 (+1.17) |
| archivist | 47.3% / 36.6% (1392) | 0.0% / 36.8% (89) | 2.8% / 22.9% (572) | – | 33.5% of 6061 | 31.0% of 2336 | 449 (−0.16) / 93 (+0.37) | 130 (−0.10) / 113 (+0.44) |
| surveyor | 45.9% / 38.5% (2807) | 15.1% / 37.7% (73) | 19.7% / 26.3% (1272) | – | 29.7% of 3368 | 33.1% of 1256 | 501 (−0.06) / 15 (+0.23) | 220 (−0.07) / 20 (+1.12) |
| secret_claim | – | – | – | – | 42.0% of 1079 | 27.1% of 3395 | 0 / 301 (+0.55) | 0 / 806 (+0.94) |
| clerk | 43.8% / 36.1% (2040) | 19.6% / 32.4% (194) | 18.3% / 23.9% (969) | – | 14.4% of 1237 | 45.1% of 576 | 953 (−0.06) / 138 (+0.21) | 334 (−0.07) / 90 (+0.39) |
| confessor | 40.4% / 34.6% (1381) | 25.6% / 43.0% (43) | 20.6% / 26.2% (2121) | – | 27.3% of 845 | 52.2% of 502 | 191 (−0.17) / 118 (+0.27) | 348 (−0.12) / 49 (+0.36) |
| dowser | 49.6% / 34.8% (1380) | 10.0% / 38.0% (60) | 19.1% / 25.9% (635) | – | 23.1% of 2149 | 33.2% of 596 | 132 (−0.24) / 12 (+0.40) | 40 (−0.07) / 20 (+0.70) |
| gravedigger | 51.8% / 50.9% (479) | 27.0% / 27.0% (89) | 18.5% / 18.7% (352) | – | 29.9% of 1018 | 24.7% of 656 | 203 (−0.10) / 24 (+2.13) | 172 (−0.09) / 61 (+1.71) |
| chronicler | 55.1% / 46.3% (445) | – | 25.4% / 25.3% (193) | – | 33.7% of 492 | 23.0% of 313 | 168 (−0.35) / 37 (+0.27) | 98 (−0.30) / 64 (+1.00) |
| monitor | 38.7% / 36.5% (718) | 0.0% / 39.1% (13) | 21.6% / 22.5% (231) | – | 34.8% of 650 | 26.5% of 260 | 187 (−0.87) / 97 (+0.26) | 52 (−0.69) / 64 (+1.61) |
| magistrate | 49.7% / 42.4% (368) | 38.9% / 47.9% (18) | 23.8% / 29.1% (403) | – | 29.3% of 522 | 40.4% of 255 | 92 (−0.14) / 3 (+0.23) | 68 (−0.07) / 22 (+0.23) |
| claim | – | – | – | – | 41.1% of 107 | 28.9% of 142 | 44 (−0.07) / 1499 (+0.13) | 48 (−0.08) / 729 (+0.22) |
| gift_hint | 42.7% / 42.5% (384) | 60.0% / 65.7% (5) | 28.9% / 29.1% (630) | – | – | – | 288 (−0.32) / 0 | 286 (−0.33) / 0 |
| seer | 32.5% / 35.6% (465) | 44.4% / 36.8% (27) | 0.0% / 24.2% (142) | – | 35.7% of 677 | 29.9% of 87 | 129 (−0.17) / 19 (+0.65) | 1 (−0.05) / 33 (+0.16) |
| martyr | – | – | – | – | 34.4% of 479 | 50.0% of 6 | 18 (−0.06) / 110 (+0.58) | 0 / 2 (+0.39) |
| psychologist | 59.5% / 52.8% (37) | – | 20.8% / 12.3% (48) | – | 34.1% of 135 | 16.5% of 164 | 105 (−0.10) / 2 (+0.07) | 172 (−0.08) / 28 (+0.26) |
| sighting | 46.0% / 35.9% (63) | 100.0% / 33.3% (1) | 25.7% / 22.9% (35) | 60.0% / 37.5% (5) | 33.4% of 323 | 20.0% of 75 | 0 / 123 (+0.20) | 7 (−0.33) / 55 (+0.30) |
| registrar | 38.5% / 30.5% (26) | – | 40.0% / 50.0% (20) | – | 0.0% of 8 | 66.7% of 6 | 277 (−0.06) / 0 | 106 (−0.07) / 0 |
| augur | 41.5% / 35.0% (41) | – | 22.9% / 23.3% (35) | – | 27.0% of 37 | 25.6% of 39 | 14 (−0.65) / 7 (+0.20) | 19 (−0.34) / 12 (+0.45) |
| executor | – | – | – | – | – | 40.0% of 5 | 219 (−0.06) / 0 | 121 (−0.06) / 1 (+1.45) |
| nightwatch | 47.6% / 35.5% (82) | – | 0.0% / 25.0% (5) | – | 25.6% of 176 | 15.9% of 69 | 13 (−0.15) / 2 (+0.20) | 0 / 5 (+0.06) |
| veteran | 72.7% / 46.3% (33) | – | – | – | 23.2% of 95 | – | 28 (−0.45) / 0 | – |
| trace | – | – | – | 33.3% / 39.5% (27) | – | – | – | – |
| refusal | – | – | – | – | – | – | 0 / 6 (+0.18) | 0 / 20 (+0.11) |
| sexton | – | – | – | – | – | – | 20 (−0.06) / 0 | 2 (−0.05) / 0 |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| core:alibix3+augurx2+clerk+confessorx2+dowserx2+locationx7+martyr+monitorx3+psychologist+refusalx2+rumormonger+secret_claimx3+sightingx6+surveyor+trace | 18 | 2.63 | 8.78 | – | – | – | – | – | 0 |
| item:alibix2+lamplighter+nightwatchx4+refusal+sightingx5+trace | 18 | 2.34 | 5.95 | – | – | −2.93 (2) | – | – | 2 |
| item:alibix7+lamplighterx4+nightwatchx2+sightingx16+trace | 18 | 2.28 | 4.29 | – | – | – | – | – | 2 |
| item:alibix6+lamplighterx3+nightwatchx2+sightingx12 | 18 | 1.93 | 4.28 | – | – | – | – | – | 0 |
| item:alibix2+lamplighter+nightwatchx3+sightingx5 | 17 | 1.91 | 7.86 | – | – | −1.95 (1) | – | – | 1 |
| item:alibix5+lamplighterx2+nightwatchx2+sightingx11 | 27 | 1.90 | 4.53 | – | – | −1.15 (3) | – | – | 0 |
| item:alibix5+nightwatchx2+refusalx2+sightingx8+warden | 18 | 1.90 | 3.57 | – | – | −1.72 (2) | – | – | 4 |
| item:alibix2+lamplighter+nightwatchx3+sightingx4 | 35 | 1.89 | 5.71 | – | – | −1.91 (4) | – | – | 1 |
| item:alibix4+lamplighterx2+sightingx11+tracex2 | 18 | 1.86 | 4.89 | – | – | – | – | – | 4 |
| item:alibix4+lamplighterx3+nightwatchx3+sightingx6 | 18 | 1.85 | 5.50 | – | – | – | – | – | 2 |
| item:alibix3+nightwatchx3+sightingx5 | 17 | 1.83 | 8.47 | – | – | −3.06 (1) | – | – | 1 |
| core:alibix3+archivist+gravediggerx2+magistrate+monitor+nightwatchx2+refusalx3+registrarx4+rumormonger+sightingx7+trace | 18 | 1.82 | 3.65 | – | – | – | – | – | 2 |
| item:alibix2+lamplighterx3+nightwatch+refusalx4+sightingx8 | 18 | 1.81 | 4.31 | – | – | −1.49 (2) | – | – | 0 |
| item:alibix4+lamplighterx2+nightwatchx3+sightingx7 | 18 | 1.73 | 5.18 | +2.31 (1) | – | – | 100.0% | 33.3% | 3 |
| item:alibix4+nightwatchx2+refusalx2+sightingx6 | 18 | 1.72 | 3.32 | – | – | −1.80 (2) | – | – | 2 |
| item:alibix3+lamplighterx3+nightwatchx2+refusalx2+sightingx4+tracex2 | 27 | 1.70 | 2.73 | – | – | −1.51 (3) | – | – | 3 |
| item:alibix6+lamplighterx4+nightwatchx3+sightingx11 | 18 | 1.70 | 4.06 | – | – | – | – | – | 3 |
| item:alibix3+lamplighterx3+nightwatchx3+sightingx9+tracex2 | 18 | 1.67 | 4.57 | – | – | – | – | – | 4 |
| item:alibix5+coverage+lamplighter+nightwatchx5+refusal+sightingx2+tracex2 | 16 | 1.63 | 3.03 | – | – | – | – | – | 5 |
| item:alibix4+lamplighterx3+nightwatchx3+sightingx5+trace | 26 | 1.61 | 4.24 | – | – | −2.51 (1) | – | – | 1 |
| item:alibix7+nightwatchx2+refusal+sightingx6 | 18 | 1.61 | 3.19 | – | – | −1.81 (2) | – | – | 3 |
| item:alibix4+lamplighterx3+nightwatch+refusalx4+sightingx10 | 18 | 1.60 | 4.21 | – | – | −1.43 (2) | – | – | 0 |
| item:alibi+lamplighterx2+nightwatchx2+refusal+sightingx6+trace | 18 | 1.60 | 2.27 | – | – | −1.38 (4) | – | – | 0 |
| item:alibix6+nightwatchx3+refusal+sightingx5+trace | 24 | 1.59 | 4.58 | – | +0.29 (2) | −1.05 (2) | 0.0% | 41.7% | 4 |
| item:alibix5+lamplighterx3+nightwatchx3+sightingx6 | 27 | 1.57 | 5.03 | – | – | – | – | – | 6 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:chronicler+dowserx2+surveyor | 18 | 0.73 | 2.32 | +0.80 (4) | – | – | 100.0% | 66.7% | 6 |
| npc:archivist+claim+clerk+rumormonger+sighting | 15 | 0.41 | 1.66 | +1.03 (3) | – | −0.25 (3) | 100.0% | 77.8% | 1 |
| npc:chronicler+rumormonger+trace | 12 | 0.38 | 1.70 | +0.12 (1) | +0.38 (1) | – | 50.0% | 33.3% | 1 |
| npc:nightwatch+psychologistx3 | 17 | 0.37 | 1.96 | – | +0.11 (1) | – | 0.0% | 0.0% | 7 |
| npc:dowser+gravedigger+location+nightwatchx4+refusal+registrar+sighting | 17 | 0.37 | 1.52 | – | – | – | – | – | 5 |
| player:alibi+archivist+clerk+contextx2+trace | 12 | 0.37 | 0.77 | – | – | −0.05 (1) | – | – | 0 |
| npc:archivist+clerk+confessorx3+rumormonger+seerx2 | 13 | 0.36 | 1.33 | – | – | −0.36 (1) | – | – | 4 |
| npc:archivist+chronicler+confessorx3+nightwatchx3+registrar+rumormonger | 23 | 0.35 | 0.86 | +0.20 (1) | – | −0.21 (1) | 100.0% | 50.0% | 6 |
| npc:confessor+dowser+surveyor | 13 | 0.35 | 1.22 | +0.34 (1) | – | – | 100.0% | 33.3% | 5 |
| npc:chronicler+dowserx3 | 12 | 0.33 | 1.13 | +0.27 (1) | +0.23 (1) | – | 50.0% | 33.3% | 6 |
| npc:chronicler+clerk+dowserx2+executor+registrar+sighting | 15 | 0.31 | 0.88 | – | – | −0.14 (1) | – | – | 5 |
| npc:dowser+psychologistx2+rumormonger | 18 | 0.31 | 0.95 | +0.06 (1) | +0.60 (1) | −0.10 (2) | 50.0% | 50.0% | 4 |
| npc:confessor+nightwatch+rumormonger+sightingx2 | 57 | 0.31 | 1.89 | +0.08 (4) | – | −0.11 (7) | 100.0% | 47.5% | 8 |
| npc:chronicler+dowser+location+rumormonger+sighting | 20 | 0.30 | 2.27 | +0.27 (1) | +0.16 (2) | −0.13 (1) | 33.3% | 50.0% | 8 |
| npc:dowser+lamplighter+nightwatchx2+trace | 29 | 0.29 | 2.34 | +0.16 (1) | – | −0.08 (3) | 100.0% | 25.0% | 8 |
| npc:clerk+dowser+nightwatchx2 | 54 | 0.29 | 1.15 | +0.06 (2) | +0.14 (9) | −0.28 (8) | 18.2% | 29.1% | 4 |
| npc:archivist+registrar+rumormonger+seer+trace | 12 | 0.28 | 1.30 | – | – | −0.05 (1) | – | – | 4 |
| npc:dowser+magistrate+psychologist+surveyor | 36 | 0.27 | 1.73 | – | +0.12 (1) | −0.19 (3) | 0.0% | 25.0% | 8 |
| npc:dowser+rumormonger+surveyor | 61 | 0.27 | 1.62 | +0.13 (4) | +0.24 (5) | −0.27 (7) | 44.4% | 35.4% | 10 |
| npc:archivist+magistrate+registrar+rumormonger+secret_claim | 44 | 0.27 | 1.86 | – | – | −0.09 (7) | – | – | 7 |
| npc:gravedigger+seer | 10 | 0.26 | 1.22 | +0.05 (1) | +0.06 (2) | – | 33.3% | 33.3% | 3 |
| npc:confessor+registrarx3 | 26 | 0.26 | 0.87 | +0.43 (3) | +0.06 (2) | −0.51 (5) | 60.0% | 66.7% | 9 |
| npc:clerk+dowser+lamplighter+nightwatchx2+rumormonger | 13 | 0.26 | 0.74 | +0.32 (4) | – | – | 100.0% | 83.3% | 1 |
| npc:confessor+nightwatch+trace | 34 | 0.26 | 1.96 | +0.11 (3) | – | −0.10 (4) | 100.0% | 33.3% | 4 |
| player:alibi+contextx2+coverage+evening+location | 25 | 0.25 | 1.47 | – | – | −0.08 (2) | – | – | 15 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 3 — seeds 100386 (timeout), 100013 (timeout), 100306 (timeout)
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 391.4 | 787.5 | 1706.1 |

Slowest seeds: 100343 (10 NPCs bot, 1706 s), 100419 (10 NPCs bot, 1672 s), 100368 (10 NPCs bot, 1596 s), 100494 (10 NPCs bot, 1575 s), 100498 (10 NPCs bot, 1563 s), 100398 (10 NPCs bot, 1540 s), 100346 (10 NPCs bot, 1453 s), 100008 (10 NPCs bot, 1335 s), 100034 (10 NPCs bot, 1298 s), 100204 (10 NPCs bot, 1294 s), 100249 (10 NPCs bot, 1208 s), 100057 (10 NPCs bot, 1192 s), 100324 (10 NPCs bot, 1161 s), 100301 (10 NPCs bot, 1148 s), 100003 (10 NPCs bot, 1096 s), 100417 (10 NPCs bot, 1095 s), 100316 (10 NPCs bot, 1093 s), 100422 (10 NPCs bot, 1085 s), 100035 (10 NPCs bot, 1081 s), 100259 (10 NPCs bot, 1079 s)

