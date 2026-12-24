# Balance sweep report

Records: 497 games, 3 failed, 0 stuck (left out of the rates). Commit(s): `0e8f00b1e5`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 497 | 62.6% (58.2%–66.7%) | 4.31 | 0.80 | 1.95 | 2.48 | 5.6% | 0.14 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 8.33 | 14.5% | 22.2% | 3.44 | 12.9% | 12.3% | 10.1% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=497)

- The Demon's host was executed.: 311 (62.6%)
- Only two townsfolk remain and the Demon still walks among them.: 129 (26.0%)
- No good soul remains.: 57 (11.5%)
- Demon evidence on the board: 99.8% of games; good win rate 62.5% of 496
- Demon evidence reachable: 76.1% of games; good win rate 60.3% of 378
- Neither: 0.2% of games; good win rate 100.0% of 1
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, bot insight 1.0

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| dowser | 187 | 72.2% | 310 | 56.8% | +15.4 (+7.0 to +23.9) **\*** |
| gravedigger | 181 | 56.9% | 316 | 65.8% | -8.9 (-17.8 to -0.0) **\*** |
| archivist | 263 | 66.5% | 234 | 58.1% | +8.4 (-0.1 to +16.9) |
| augur | 110 | 56.4% | 387 | 64.3% | -8.0 (-18.4 to +2.4) |
| surveyor | 263 | 58.9% | 234 | 66.7% | -7.7 (-16.2 to +0.7) |
| nightwatch | 166 | 67.5% | 331 | 60.1% | +7.3 (-1.5 to +16.2) |
| medium | 160 | 58.1% | 337 | 64.7% | -6.6 (-15.8 to +2.6) |
| martyr | 111 | 57.7% | 386 | 64.0% | -6.3 (-16.7 to +4.0) |
| chronicler | 100 | 58.0% | 397 | 63.7% | -5.7 (-16.5 to +5.0) |
| warden | 135 | 66.7% | 362 | 61.0% | +5.6 (-3.8 to +15.0) |
| seer | 109 | 58.7% | 388 | 63.7% | -4.9 (-15.4 to +5.5) |
| rumormonger | 289 | 60.6% | 208 | 65.4% | -4.8 (-13.4 to +3.7) |
| sexton | 100 | 66.0% | 397 | 61.7% | +4.3 (-6.2 to +14.7) |
| clerk | 295 | 64.1% | 202 | 60.4% | +3.7 (-5.0 to +12.4) |
| registrar | 241 | 64.3% | 256 | 60.9% | +3.4 (-5.1 to +11.9) |
| confessor | 128 | 60.2% | 369 | 63.4% | -3.3 (-13.1 to +6.5) |
| psychologist | 81 | 60.5% | 416 | 63.0% | -2.5 (-14.1 to +9.1) |
| veteran | 115 | 64.3% | 382 | 62.0% | +2.3 (-7.7 to +12.3) |
| lamplighter | 142 | 64.1% | 355 | 62.0% | +2.1 (-7.3 to +11.5) |
| monitor | 121 | 63.6% | 376 | 62.2% | +1.4 (-8.5 to +11.3) |
| magistrate | 99 | 61.6% | 398 | 62.8% | -1.2 (-11.9 to +9.5) |
| executor | 83 | 62.7% | 414 | 62.6% | +0.1 (-11.3 to +11.5) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling | 261 | 68.2% | 236 | 56.4% | +11.8 (+3.4 to +20.3) **\*** |
| revenant | 258 | 58.9% | 239 | 66.5% | -7.6 (-16.1 to +0.9) |
| poisoner | 238 | 61.3% | 259 | 63.7% | -2.4 (-10.9 to +6.2) |
| scion | 237 | 61.6% | 260 | 63.5% | -1.9 (-10.4 to +6.7) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 134 | 52.2% | 363 | 66.4% | -14.2 (-23.9 to -4.4) **\*** |
| ill_omened | 126 | 69.0% | 371 | 60.4% | +8.7 (-0.8 to +18.2) |
| marked | 126 | 65.1% | 371 | 61.7% | +3.4 (-6.3 to +13.0) |
| unrequited | 111 | 64.9% | 386 | 61.9% | +2.9 (-7.2 to +13.1) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 5 night-walkers | 84 | 73.8% | 413 | 60.3% | +13.5 (+3.0 to +24.0) **\*** |
| 3 night-walkers | 234 | 58.1% | 263 | 66.5% | -8.4 (-16.9 to +0.1) |
| 4 night-walkers | 179 | 63.1% | 318 | 62.3% | +0.9 (-8.0 to +9.7) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 295 | 3.3 | 10.2% | 10.5% | 95.6% |
| rumormonger | 289 | 3.5 | 8.0% | 13.8% | 97.2% |
| archivist | 263 | 3.0 | 14.8% | 14.4% | 97.0% |
| surveyor | 263 | 3.4 | 9.5% | 16.0% | 95.1% |
| registrar | 241 | 2.6 | 29.0% | 9.5% | 88.4% |
| dowser | 187 | 2.2 | 44.9% | 9.1% | 91.4% |
| gravedigger | 181 | 2.4 | 37.6% | 11.0% | 91.2% |
| nightwatch | 166 | 1.9 | 59.6% | 6.0% | 87.3% |
| medium | 160 | 2.7 | 26.9% | 11.9% | 85.0% |
| lamplighter | 142 | 2.2 | 41.5% | 8.5% | 78.2% |
| warden | 135 | 2.5 | 35.6% | 12.6% | 86.7% |
| confessor | 128 | 2.4 | 33.6% | 9.4% | 89.1% |
| monitor | 121 | 2.5 | 29.8% | 5.8% | 87.6% |
| veteran | 115 | 3.9 | 2.6% | 12.2% | 96.5% |
| martyr | 111 | 3.0 | 10.8% | 7.2% | 90.1% |
| augur | 110 | 2.6 | 30.9% | 5.5% | 87.3% |
| seer | 109 | 2.4 | 38.5% | 10.1% | 88.1% |
| sexton | 100 | 2.7 | 22.0% | 15.0% | 78.0% |
| chronicler | 100 | 3.1 | 15.0% | 13.0% | 79.0% |
| magistrate | 99 | 2.6 | 30.3% | 7.1% | 85.9% |
| executor | 83 | 2.6 | 28.9% | 10.8% | 85.5% |
| psychologist | 81 | 2.7 | 24.7% | 6.2% | 81.5% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 115 | 68 | 0.0% | 66.1% |
| surveyor | 103 | 17 | 3.9% | 63.1% |
| archivist | 95 | 22 | 4.2% | 64.2% |
| gravedigger | 92 | 22 | 2.2% | 64.1% |
| dowser | 86 | 25 | 0.0% | 67.4% |
| lamplighter | 84 | 57 | 0.0% | 69.0% |
| clerk | 83 | 21 | 2.4% | 67.5% |
| rumormonger | 83 | 18 | 6.0% | 67.5% |
| registrar | 72 | 15 | 1.4% | 77.8% |
| medium | 71 | 44 | 1.4% | 66.2% |
| nightwatch | 70 | 37 | 0.0% | 55.7% |
| psychologist | 69 | 12 | 0.0% | 59.4% |
| magistrate | 68 | 14 | 0.0% | 67.6% |
| seer | 65 | 22 | 0.0% | 52.3% |
| executor | 62 | 14 | 0.0% | 48.4% |
| warden | 58 | 52 | 1.7% | 70.7% |
| augur | 53 | 11 | 0.0% | 52.8% |
| chronicler | 51 | 17 | 0.0% | 68.6% |
| monitor | 36 | 9 | 0.0% | 69.4% |
| martyr | 20 | 0 | 5.0% | 55.0% |
| veteran | 10 | 0 | 0.0% | 90.0% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

| Pair | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| changeling + demon | 261 | 68.2% | 236 | 56.4% | +11.8 (+3.4 to +20.3) |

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
| No kill night survived since the claim | 43 | 18.6% | – |
| One kill night survived | 195 | 43.1% | 36% |
| Two or more | 82 | 50.0% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 661 | 393 | 59.5% | 65% |
| Mid claim (worth 3) | 1018 | 443 | 43.5% | 41% |
| Low claim (worth 2) | 380 | 125 | 32.9% | – |
| Claim worth nothing now (spent, Martyr, ...) | 2857 | 385 | 13.5% | – |
| The Warden | 131 | 63 | 48.1% | 22% |
| Never claimed | 3031 | 246 | 8.1% | 8% |

- Strong good claimants hanged: 56 of 622 (9.0%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.80 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 136, Minion 148, both 0, neither 114 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 356 (0.17 a day across the town; reference about 0.4). Good askers naming evil: 252 of 298 (84.6%) (reference 81%).
- Lookouts kept by the player (bot cells only): 1343; saw someone 930; saw the Demon 485.
- Vouches for a claim: 0.39 a game; window alibis for the nominee: 0.00 a game; other exonerations: 0.39 a game.
- Vouches caught (someone saw the subject out): 0, in 0 catches; lies about another rebutted at the meeting: 58.
- Readings about others doubted: 0.62 a game.
- Confronting a secret: 0.00 a game (0 honest answers, 0 evil denials, 0 admissions of the Mark). Lies: 26.94 a game, of which confrontation denials 0.00 a game.
- Evil alibi lies: 0.07 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 221 of 348 (63.5%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 1770 kill choices (40 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 134 of 1730 (7.7%), and to spare its Demon frame in 352 of 1730 (20.3%).
- Evil reworking a made-up reading: 44 of 3102 (1.4%) of the checked readings (3155 made up, 53 never checked). Of the rest: kept 2655, slipped through unnoticed 192, held back 202, told true instead 9.
- "I lost the thread" in answer to a presented case: 746 of 15262 (4.9%) of fresh hearings ("that doesn't square with what I know": 101, apart).
- Spare the Delusional (smarter evil 3.1): evil took 123 kill candidates to be Delusional, 64 of 123 (52.0%) of them rightly; it saw through 64 of 353 (18.1%) of the real Delusional's candidacies. The spare changed the pick 14 times; 6 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 8 claimants poisoned (7 after a wrong poisoned reading, 1 after only true clears), declined 11, broke off 0. Kept poisoned 5 nights; of the 4 readings shared from them, 4 of 4 (100.0%) misled. Killed all the same while kept: 3.
- A failed kill's penalty lifted once its protector was gone: 9 candidacies; the Demon went back for them 4 times.
- Reading an unclaimed walker (smarter evil 3.5): 62 kill candidacies carried the walker bonus. Really a walking gift: 53 of 62 (85.5%); the Unrequited: 3; anything else: 6. The bonus changed the pick 24 times; 34 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 45 opportunities in 497 games (0.09 a game, 0.03 per evil soul); evil took 22 of 45 (48.9%). Told by gossip 10 times, at the meeting 19. Listeners noticed the swap 0 times (and an honest relay clashed 0 times).
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.183, good 0.106, evil/good 1.72× (target about 1.5×, #1106). Of all accusations: evil 1015 of 2805 (36.2%), good 1115 of 4304 (25.9%). Evil borrowed the town's reason: 1005; held its tongue: 1135.
- The Revenant as evil's frame (#1107): dealt in 258 game(s); evil switched to it in 258 of 258 (100.0%); hanged in 130, with its curse ready in 123; evil won 106 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 742 of 18314 (4.1%) of good votes (3782 carried the preference); in 295 of 497 (59.4%) games.

**Case reach by badge** (each listener's first hearing of a presented case)

| Badge | Hearings | Accept / partial / reject | Mean move toward the claim | Moved against | Cards push against | Voted on the target that day | Voted yes | Of those votes, near the line |
|---|---|---|---|---|---|---|---|---|
| strong | 622 | 482 / 92 / 48 | +0.133 | 1.0% | 18.5% | 586 | 93.0% | 3.6% |
| damning | 22 | 9 / 12 / 1 | +0.065 | 4.5% | 13.6% | 22 | 100.0% | 0.0% |
| moderate | 1708 | 1018 / 439 / 251 | +0.097 | 2.3% | 13.3% | 1518 | 84.1% | 8.0% |
| weak | 4111 | 975 / 1543 / 1593 | +0.043 | 1.5% | 3.5% | 2563 | 61.3% | 12.2% |
| contradicts | 44 | 4 / 12 / 28 | +0.015 | 22.7% | 2.3% | 35 | 62.9% | 2.9% |
| ungraded | 2456 | 631 / 264 / 1561 | +0.024 | 9.5% | 0.0% | 2431 | 80.3% | 6.2% |
| none | 1627 | 153 / 574 / 900 | +0.021 | 6.6% | 1.8% | 1383 | 74.0% | 8.2% |

Near-the-line carry is a stand-in (no dry votes): of the listeners who voted on the case's target the same day, how many voted yes and how many sat within 0.05 of the line. It shows who was carried, not a before and after.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 103 | 509 | 4.94 |
| damning | 3 | 10 | 3.33 |
| moderate | 298 | 1334 | 4.48 |
| weak | 817 | 2411 | 2.95 |
| contradicts | 185 | 375 | 2.03 |
| none | 1742 | 3545 | 2.04 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| lamplighter | 327 | 32.7% | 14.3% |
| nightwatch | 293 | 10.2% | – |
| dowser | 283 | 42.4% | 27.4% |
| seer | 254 | 18.5% | 50.0% |
| gravedigger | 132 | 37.1% | – |
| surveyor | 106 | 29.2% | 50.0% |
| archivist | 97 | 0.0% | – |
| clerk | 84 | 2.4% | – |

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=497 games, 16374 good votes)

- Yes: 8044 (49.1%). Close: 1422 (8.7%). Pivotal: 2818 (17.2%); close and pivotal: 300 (1.8%).
- After a case about the nominee that day: 7174 votes, 5119 (71.4%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 7034 | 1279 |
| town_pressure | 961 | 191 |
| shared_execution_priority | 955 | 155 |
| prefers_block | 742 | 318 |
| player_votes_yes | 484 | 107 |
| self_nomination | 184 | 7 |
| player_votes_no | 111 | 35 |
| revenant_curse | 108 | 15 |
| gravedigger_wants_hanging | 53 | 10 |
| ill_omened_cost | 34 | 10 |
| trusts_nominee | 31 | 9 |
| resentment | 5 | 0 |
| distrusts_nominator | 4 | 3 |

## The belief model at the vote, and the killer's traces

For each good voter's ballot, the voter's chance that the nominee is evil as the judge weighs it and as the voter acts on it (after the acting squash, the badge lift and the player's words), from the refresh the vote read (tools/sweep_taps.gd). Killer traces: each searched kill scene's place-trace left by the killer, and whether the town could see that the killer fits it (their work, or a haunt the player had learned by the end; a passing walker's trace is left out).

### 10 NPCs, bot insight 1.0 (n=497 games, 16024 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.036, mean size 0.047. On opposite sides of even odds: 1039 (6.5%), the acting value the higher in 59.
- On evil nominees (9379 ballots): judge 0.688, acting 0.642.
- On good nominees (6645 ballots): judge 0.458, acting 0.435.
- Searched killer place-traces: 1456. The killer's match visible to the town: 890 (61.1%); only through a haunt no card shows: 566 (38.9%); no match at all: 0 (0.0%).

## Where rapport, credibility and NPC trust come from

Every change to the three values, by the event that made it (sim/value_tally.gd). Share of movement is the source's absolute change over the value's total; a source at 40% or more is flagged dominant, under 1% near zero. Bot and passive cells are separate: a passive player does almost nothing, so its rapport and credibility rows show the town's own drift, not "no effect". Credibility moves only at dawn, toward the track record's target; "track record: <kind>" is each kind of claim's exact share of that move, beside the pull toward the middle, the declaration offset and the clamp.

### 10 NPCs, bot insight 1.0 (n=497 games)

**Rapport (NPCs' trust in the player):** per game, net +0.455, total movement 1.872.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| the Demonologist nominated me | 20.5% | 2.56 | -0.1500 | -0.3839 |  |
| a civil conversation with the Demonologist | 17.9% | 8.36 | +0.0400 | +0.3343 |  |
| the Demonologist voted to hang me | 9.2% | 2.15 | -0.0800 | -0.1719 |  |
| the Demonologist voted to spare me | 7.7% | 3.61 | +0.0399 | +0.1443 |  |
| time softens past slights | 5.7% | 4.72 | +0.0227 | +0.1073 |  |
| the Demonologist spared <someone>, whom I trust | 5.1% | 1.58 | +0.0598 | +0.0946 |  |
| the Demonologist spared me | 4.4% | 0.56 | +0.1488 | +0.0832 |  |
| the Demonologist was proven right about <someone> | 4.4% | 0.73 | +0.1124 | +0.0825 |  |
| the Demonologist kept their word | 2.7% | 1.12 | +0.0450 | +0.0504 |  |
| the Demonologist overruled my nomination | 2.4% | 0.56 | -0.0801 | -0.0448 |  |
| shared their gift with the Demonologist | 2.3% | 1.46 | +0.0300 | +0.0439 |  |
| the presented reports support the argument | 2.2% | 2.02 | +0.0199 | +0.0403 |  |
| the Demonologist warded their door | 2.0% | 0.74 | +0.0500 | +0.0370 |  |
| the Demonologist agreed with me | 1.4% | 1.29 | +0.0200 | +0.0257 |  |
| the Demonologist offered to watch over me tonight | 1.2% | 0.76 | +0.0300 | +0.0229 |  |
| the Demonologist's ward stopped the Demon at my door | 1.2% | 0.11 | +0.2000 | +0.0225 |  |
| pressed with # questions today | 1.1% | 0.53 | -0.0402 | -0.0214 |  |
| the Demonologist disagreed with me | 1.1% | 0.71 | -0.0300 | -0.0214 |  |
| the Demonologist offered to keep watch for me tonight | 1.1% | 0.69 | +0.0300 | +0.0206 |  |
| the Demonologist took stock of <someone> as I do | 0.9% | 0.81 | +0.0200 | +0.0163 | near zero |
| grief: the Demonologist nominated <someone> | 0.8% | 0.08 | -0.1756 | -0.0148 | near zero |
| grief: the Demonologist voted to hang <someone> | 0.8% | 0.13 | -0.1128 | -0.0145 | near zero |
| apology: the Demonologist voted to hang me | 0.7% | 0.35 | +0.0392 | +0.0138 | near zero |
| the Demonologist took stock of <someone> otherwise | 0.6% | 0.39 | -0.0300 | -0.0116 | near zero |
| the Demonologist padded a case with thin circumstantial smears | 0.5% | 1.20 | -0.0078 | -0.0094 | near zero |
| apology: the Demonologist disagreed with me | 0.4% | 0.44 | +0.0150 | +0.0066 | near zero |
| apology: the Demonologist nominated me | 0.2% | 0.12 | +0.0375 | +0.0046 | near zero |
| the Demonologist backed hanging <someone>, an innocent friend | 0.2% | 0.07 | -0.0594 | -0.0039 | near zero |
| pressed again before the town about night #, when they were home | 0.2% | 0.09 | -0.0425 | -0.0037 | near zero |
| apology: pressed with # questions today | 0.2% | 0.18 | +0.0205 | +0.0037 | near zero |
| apology: the Demonologist overruled my nomination | 0.2% | 0.09 | +0.0387 | +0.0037 | near zero |
| the Demonologist broke my confidence at the meeting | 0.1% | 0.02 | -0.1387 | -0.0025 | near zero |
| the Demonologist broke their word | 0.1% | 0.02 | -0.0800 | -0.0018 | near zero |
| apology: grief: the Demonologist voted to hang <someone> | 0.1% | 0.04 | +0.0420 | +0.0017 | near zero |
| the Demonologist spared <someone>, whom I suspect | 0.1% | 0.01 | -0.1000 | -0.0012 | near zero |
| apology: grief: the Demonologist nominated <someone> | 0.0% | 0.02 | +0.0465 | +0.0008 | near zero |
| the Demonologist pressed me with evidence | 0.0% | 0.01 | -0.0593 | -0.0008 | near zero |
| the Demonologist kept my secret today | 0.0% | 0.03 | +0.0291 | +0.0008 | near zero |
| the Demonologist pressed me before the town without cause | 0.0% | 0.02 | -0.0300 | -0.0006 | near zero |
| apology: the Demonologist took stock of <someone> otherwise | 0.0% | 0.03 | +0.0150 | +0.0005 | near zero |
| the presented reports argue against the claim | 0.0% | 0.02 | -0.0200 | -0.0004 | near zero |
| apology: the Demonologist backed hanging <someone>, an innocent friend | 0.0% | 0.01 | +0.0300 | +0.0004 | near zero |
| apology: the Demonologist pressed me with evidence | 0.0% | 0.01 | +0.0214 | +0.0003 | near zero |
| apology: the Demonologist broke their word | 0.0% | 0.01 | +0.0400 | +0.0002 | near zero |
| apology: the Demonologist spared <someone>, whom I suspect | 0.0% | 0.00 | +0.0500 | +0.0002 | near zero |
| apology: pressed again before the town about night #, when they were home | 0.0% | 0.00 | +0.0317 | +0.0001 | near zero |

**Credibility (the player's track record):** per game, net +0.245, total movement 0.814.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| track record: nomination | 23.0% | 6.63 | +0.0226 | +0.1501 |  |
| track record: voted to hang | 20.0% | 9.56 | +0.0091 | +0.0867 |  |
| track record: presented case | 19.8% | 7.11 | -0.0022 | -0.0155 |  |
| pull toward the middle | 19.3% | 9.40 | -0.0094 | -0.0885 |  |
| track record: direct claim (accuse or defend) | 7.0% | 2.71 | +0.0164 | +0.0445 |  |
| track record: scorched sigil | 4.8% | 0.89 | +0.0440 | +0.0391 |  |
| track record: bare nomination | 4.3% | 1.50 | +0.0132 | +0.0198 |  |
| track record: answered a question | 0.9% | 0.52 | +0.0049 | +0.0026 | near zero |
| track record: took stock at the meeting | 0.8% | 0.47 | +0.0102 | +0.0048 | near zero |
| track record: said in conversation | 0.2% | 0.09 | +0.0091 | +0.0009 | near zero |

**NPCs' trust in each other:** per game, net -1.836, total movement 10.510.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| voted to hang me | 21.0% | 22.72 | -0.0973 | -2.2102 |  |
| agreement | 16.7% | 87.65 | +0.0200 | +1.7520 |  |
| nominated me | 12.9% | 5.99 | -0.2258 | -1.3530 |  |
| accused me | 12.2% | 13.10 | -0.0979 | -1.2816 |  |
| voted to spare me | 7.1% | 24.81 | +0.0300 | +0.7435 |  |
| reading confirmed (moderate) | 6.5% | 5.76 | +0.1178 | +0.6785 |  |
| accused me (sighting) | 5.7% | 1.83 | -0.3247 | -0.5952 |  |
| reading confirmed (known) | 4.2% | 2.28 | +0.1952 | +0.4458 |  |
| private share (gossip bond) | 3.2% | 16.88 | +0.0182 | +0.3077 |  |
| reading confirmed (small) | 2.9% | 5.10 | +0.0598 | +0.3055 |  |
| accused me (reading) | 2.7% | 0.91 | -0.3126 | -0.2843 |  |
| reading about others clashed with mine | 1.9% | 0.61 | -0.3215 | -0.1953 |  |
| hid an unrequited love | 1.5% | 0.53 | -0.2997 | -0.1574 |  |
| caught lying about another | 0.6% | 0.22 | -0.2832 | -0.0610 | near zero |
| confided in (listener) | 0.5% | 0.63 | +0.0796 | +0.0503 | near zero |
| confided in (teller) | 0.2% | 0.63 | +0.0399 | +0.0252 | near zero |
| grief: nominated a friend | 0.2% | 0.16 | -0.1094 | -0.0174 | near zero |
| warden save (warden) | 0.1% | 0.10 | +0.0914 | +0.0092 | near zero |
| warden save (saved) | 0.0% | 0.07 | +0.0755 | +0.0050 | near zero |
| warden save (withdrawn) | 0.0% | 0.02 | -0.0938 | -0.0015 | near zero |
| warden save (doubted) | 0.0% | 0.03 | -0.0476 | -0.0013 | near zero |

## Marked watch

- Games with Marked dealt: 126; with an evil Marked claim: 31.
- (a) The real holder was never hanged: 29 of 31 games with an evil Marked claim; 110 of 126 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 1 | +0.007 | 0 | 1 | 1 |
| Minion | 1 | -0.007 | 1 | 0 | 1 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (497 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 9336 | 0.50 | 4.61 | +0.56 (1320) | +0.36 (1759) | −0.43 (1137) | 42.9% | 33.1% | 1415 |
| gravedigger | 7809 | 0.32 | 5.16 | +0.18 (425) | +0.16 (717) | −0.21 (833) | 37.2% | 36.5% | 3293 |
| archivist | 44593 | 0.29 | 5.89 | +0.60 (2160) | +0.57 (3980) | −0.19 (8800) | 35.2% | 34.2% | 11344 |
| monitor | 4486 | 0.29 | 3.92 | +0.20 (456) | +0.17 (851) | −0.18 (477) | 34.9% | 33.7% | 1108 |
| veteran | 524 | 0.28 | 0.99 | +0.49 (47) | +0.40 (10) | −0.21 (42) | 82.5% | 48.1% | 267 |
| chronicler | 6048 | 0.27 | 3.52 | +0.33 (530) | +0.25 (641) | −0.22 (505) | 45.3% | 40.4% | 2717 |
| martyr | 2835 | 0.26 | 2.52 | – | – | −0.17 (538) | – | – | 1131 |
| rumormonger | 47570 | 0.24 | 5.33 | +0.14 (9149) | +0.13 (14805) | −0.37 (2165) | 38.2% | 35.7% | 11484 |
| augur | 626 | 0.22 | 2.15 | +0.18 (48) | +0.21 (89) | −0.16 (34) | 35.0% | 31.2% | 280 |
| magistrate | 4460 | 0.21 | 2.49 | +0.18 (420) | +0.14 (735) | −0.21 (453) | 36.4% | 36.9% | 1702 |
| surveyor | 38827 | 0.21 | 5.31 | +0.22 (4788) | +0.20 (7861) | −0.19 (4671) | 37.9% | 34.6% | 9469 |
| secret_claim | 20230 | 0.21 | 5.85 | – | – | −0.12 (3618) | – | – | 6491 |
| confessor | 9904 | 0.21 | 2.35 | +0.15 (1356) | +0.14 (3282) | −0.41 (755) | 29.2% | 30.3% | 2285 |
| sighting | 732 | 0.16 | 2.66 | +0.21 (44) | +0.14 (62) | −0.12 (128) | 41.5% | 31.6% | 15 |
| psychologist | 1721 | 0.15 | 1.37 | +0.38 (53) | +0.33 (98) | −0.11 (122) | 35.1% | 29.8% | 577 |
| claim | 6188 | 0.15 | 5.35 | – | – | −0.21 (116) | – | – | 287 |
| nightwatch | 362 | 0.14 | 1.22 | +0.23 (39) | +0.23 (51) | −0.11 (56) | 43.3% | 35.0% | 3 |
| gift_hint | 5214 | 0.14 | 0.41 | +0.06 (1068) | +0.06 (1900) | – | 36.0% | 35.4% | 715 |
| refusal | 26 | 0.13 | 0.18 | – | – | – | – | – | 0 |
| seer | 2628 | 0.12 | 5.89 | +0.09 (285) | +0.11 (721) | −0.09 (389) | 28.3% | 34.8% | 296 |
| clerk | 26000 | 0.11 | 4.96 | +0.07 (3916) | +0.07 (6749) | −0.20 (1603) | 36.7% | 33.5% | 4984 |
| registrar | 817 | 0.10 | 1.98 | +0.12 (28) | +0.14 (33) | −0.81 (4) | 45.9% | 42.4% | 54 |
| trace | 61 | 0.08 | 0.21 | +0.08 (9) | +0.09 (18) | −0.06 (5) | 33.3% | 39.5% | 14 |
| executor | 758 | 0.08 | 1.45 | +0.08 (1) | – | −0.24 (2) | 100.0% | 100.0% | 22 |
| sexton | 38 | 0.06 | 0.08 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 6147 | 0.49 | 4.26 | +0.52 (805) | +0.37 (1250) | −0.44 (775) | 39.2% | 32.1% | 965 |
| gravedigger | 5655 | 0.31 | 4.53 | +0.17 (337) | +0.16 (581) | −0.21 (501) | 36.7% | 36.3% | 2511 |
| archivist | 17915 | 0.28 | 5.13 | +0.61 (685) | +0.55 (1368) | −0.19 (3008) | 33.4% | 32.7% | 6146 |
| veteran | 364 | 0.28 | 0.99 | +0.52 (26) | +0.35 (9) | −0.20 (23) | 74.3% | 49.8% | 205 |
| chronicler | 3503 | 0.28 | 3.32 | +0.35 (274) | +0.25 (338) | −0.23 (231) | 44.8% | 39.1% | 1749 |
| monitor | 3070 | 0.28 | 3.92 | +0.21 (329) | +0.18 (631) | −0.19 (297) | 34.3% | 33.2% | 789 |
| martyr | 1376 | 0.25 | 2.52 | – | – | −0.17 (212) | – | – | 662 |
| rumormonger | 18638 | 0.24 | 5.33 | +0.14 (2972) | +0.13 (4871) | −0.35 (767) | 37.9% | 35.8% | 6265 |
| augur | 398 | 0.22 | 2.15 | +0.20 (24) | +0.22 (51) | −0.18 (20) | 32.0% | 30.2% | 198 |
| surveyor | 14903 | 0.22 | 5.31 | +0.22 (1557) | +0.19 (2595) | −0.20 (1521) | 37.5% | 34.7% | 5099 |
| magistrate | 2942 | 0.21 | 2.49 | +0.19 (287) | +0.14 (511) | −0.25 (253) | 36.0% | 36.0% | 1199 |
| confessor | 7358 | 0.21 | 2.35 | +0.15 (983) | +0.14 (2479) | −0.44 (534) | 28.4% | 29.7% | 1781 |
| secret_claim | 9622 | 0.20 | 5.75 | – | – | −0.11 (1418) | – | – | 3904 |
| sighting | 715 | 0.16 | 2.66 | +0.20 (42) | +0.14 (62) | −0.12 (125) | 40.4% | 31.6% | 15 |
| claim | 2775 | 0.16 | 5.33 | – | – | −0.19 (77) | – | – | 235 |
| psychologist | 1076 | 0.15 | 1.37 | +0.34 (31) | +0.32 (52) | −0.11 (68) | 37.3% | 29.2% | 401 |
| nightwatch | 355 | 0.14 | 1.22 | +0.23 (39) | +0.21 (48) | −0.11 (56) | 44.8% | 34.9% | 3 |
| gift_hint | 2028 | 0.13 | 0.41 | +0.06 (357) | +0.06 (652) | – | 35.4% | 35.3% | 441 |
| refusal | 26 | 0.13 | 0.18 | – | – | – | – | – | 0 |
| clerk | 9214 | 0.12 | 4.96 | +0.08 (1119) | +0.07 (2100) | −0.21 (506) | 34.8% | 32.3% | 2512 |
| seer | 1860 | 0.11 | 5.20 | +0.09 (168) | +0.11 (476) | −0.09 (286) | 26.1% | 33.4% | 214 |
| registrar | 505 | 0.11 | 1.98 | +0.13 (18) | +0.14 (27) | −0.81 (4) | 40.0% | 39.7% | 42 |
| executor | 377 | 0.09 | 1.45 | +0.08 (1) | – | −0.24 (2) | 100.0% | 100.0% | 20 |
| trace | 61 | 0.08 | 0.21 | +0.08 (9) | +0.09 (18) | −0.06 (5) | 33.3% | 39.5% | 14 |
| sexton | 21 | 0.06 | 0.07 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 41.4% / 38.3% (6300) | – | 23.5% / 25.6% (1543) | – | 25.3% of 1904 | 29.9% of 955 | 987 (−0.66) / 228 (+0.32) | 266 (−0.28) / 190 (+1.16) |
| archivist | 48.0% / 36.4% (1397) | 0.0% / 36.7% (88) | 2.6% / 23.0% (568) | – | 33.5% of 6093 | 31.4% of 2350 | 443 (−0.16) / 92 (+0.35) | 129 (−0.10) / 112 (+0.43) |
| surveyor | 46.0% / 38.5% (2809) | 16.2% / 38.4% (74) | 19.9% / 26.2% (1269) | – | 29.7% of 3409 | 32.8% of 1258 | 511 (−0.06) / 16 (+0.22) | 222 (−0.07) / 20 (+1.12) |
| secret_claim | – | – | – | – | 41.6% of 1134 | 27.3% of 3467 | 0 / 295 (+0.56) | 0 / 822 (+0.92) |
| clerk | 44.0% / 36.3% (2049) | 19.6% / 32.4% (194) | 18.3% / 23.9% (976) | – | 14.5% of 1235 | 45.3% of 569 | 950 (−0.06) / 139 (+0.21) | 335 (−0.07) / 91 (+0.37) |
| confessor | 40.7% / 34.7% (1337) | 25.6% / 43.0% (43) | 20.6% / 26.3% (2082) | – | 27.3% of 823 | 52.9% of 490 | 186 (−0.17) / 118 (+0.27) | 343 (−0.13) / 46 (+0.36) |
| dowser | 49.6% / 34.5% (1373) | 5.5% / 38.4% (55) | 19.3% / 26.2% (627) | – | 23.2% of 2166 | 33.2% of 596 | 136 (−0.24) / 12 (+0.40) | 40 (−0.07) / 20 (+0.70) |
| gravedigger | 51.6% / 50.8% (496) | 23.8% / 23.8% (84) | 18.0% / 18.2% (338) | – | 30.0% of 1040 | 25.1% of 674 | 199 (−0.10) / 24 (+2.13) | 176 (−0.10) / 55 (+1.91) |
| chronicler | 52.8% / 44.9% (415) | – | 27.9% / 26.8% (197) | – | 34.0% of 474 | 22.7% of 309 | 160 (−0.35) / 36 (+0.28) | 99 (−0.31) / 64 (+0.99) |
| monitor | 39.0% / 36.6% (716) | 0.0% / 39.1% (13) | 21.6% / 22.5% (231) | – | 34.7% of 626 | 26.5% of 260 | 181 (−0.87) / 97 (+0.26) | 52 (−0.69) / 64 (+1.61) |
| magistrate | 49.2% / 42.6% (374) | 38.9% / 47.9% (18) | 23.6% / 29.5% (406) | – | 29.2% of 490 | 40.3% of 258 | 89 (−0.14) / 3 (+0.23) | 71 (−0.07) / 22 (+0.23) |
| claim | – | – | – | – | 37.9% of 95 | 29.1% of 141 | 43 (−0.07) / 1486 (+0.13) | 48 (−0.08) / 726 (+0.22) |
| gift_hint | 43.5% / 43.2% (421) | 60.0% / 65.7% (5) | 29.3% / 29.3% (583) | – | – | – | 293 (−0.32) / 0 | 274 (−0.33) / 0 |
| seer | 32.9% / 35.4% (459) | 39.5% / 41.2% (43) | 0.0% / 24.2% (142) | – | 34.9% of 673 | 29.9% of 87 | 131 (−0.17) / 16 (+0.74) | 1 (−0.05) / 33 (+0.16) |
| martyr | – | – | – | – | 36.4% of 497 | 50.0% of 6 | 21 (−0.06) / 114 (+0.61) | 0 / 2 (+0.39) |
| psychologist | 60.0% / 52.5% (35) | – | 20.8% / 12.3% (48) | – | 33.6% of 122 | 16.5% of 164 | 107 (−0.10) / 2 (+0.07) | 167 (−0.08) / 28 (+0.26) |
| sighting | 46.0% / 35.9% (63) | 100.0% / 33.3% (1) | 25.7% / 22.9% (35) | 60.0% / 37.5% (5) | 33.3% of 318 | 20.0% of 75 | 0 / 123 (+0.20) | 7 (−0.33) / 55 (+0.30) |
| registrar | 40.0% / 31.5% (25) | – | 40.0% / 50.0% (20) | – | 0.0% of 8 | 66.7% of 6 | 283 (−0.06) / 0 | 106 (−0.07) / 0 |
| augur | 38.9% / 34.6% (36) | – | 25.6% / 26.0% (39) | – | 29.4% of 34 | 25.6% of 39 | 14 (−0.65) / 5 (+0.20) | 22 (−0.35) / 11 (+0.49) |
| executor | 100.0% / 100.0% (1) | – | – | – | – | 40.0% of 5 | 218 (−0.06) / 0 | 115 (−0.06) / 1 (+1.45) |
| veteran | 74.3% / 49.8% (35) | – | – | – | 24.0% of 96 | – | 28 (−0.45) / 0 | – |
| nightwatch | 47.6% / 35.5% (82) | – | 0.0% / 25.0% (5) | – | 25.6% of 176 | 15.9% of 69 | 13 (−0.15) / 2 (+0.20) | 0 / 5 (+0.06) |
| trace | – | – | – | 33.3% / 39.5% (27) | – | – | – | – |
| refusal | – | – | – | – | – | – | 0 / 6 (+0.18) | 0 / 20 (+0.11) |
| sexton | – | – | – | – | – | – | 19 (−0.06) / 0 | 2 (−0.05) / 0 |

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
| item:alibix6+nightwatchx3+refusal+sightingx5+trace | 16 | 1.75 | 4.58 | – | +0.29 (2) | −1.05 (2) | 0.0% | 41.7% | 2 |
| item:alibix4+lamplighterx2+nightwatchx3+sightingx7 | 18 | 1.73 | 5.18 | +2.31 (1) | – | – | 100.0% | 33.3% | 3 |
| item:alibix4+nightwatchx2+refusalx2+sightingx6 | 18 | 1.72 | 3.32 | – | – | −1.80 (2) | – | – | 2 |
| item:alibix3+lamplighterx3+nightwatchx2+refusalx2+sightingx4+tracex2 | 27 | 1.70 | 2.73 | – | – | −1.51 (3) | – | – | 3 |
| item:alibix3+lamplighterx3+nightwatchx3+sightingx9+tracex2 | 18 | 1.67 | 4.57 | – | – | – | – | – | 4 |
| item:alibix4+lamplighterx3+nightwatchx3+sightingx5+trace | 26 | 1.61 | 4.24 | – | – | −2.51 (1) | – | – | 1 |
| item:alibix7+nightwatchx2+refusal+sightingx6 | 18 | 1.61 | 3.19 | – | – | −1.81 (2) | – | – | 3 |
| item:alibix4+lamplighterx3+nightwatch+refusalx4+sightingx10 | 18 | 1.60 | 4.21 | – | – | −1.43 (2) | – | – | 0 |
| item:alibi+lamplighterx2+nightwatchx2+refusal+sightingx6+trace | 18 | 1.60 | 2.27 | – | – | −1.38 (4) | – | – | 0 |
| item:alibi+lamplighterx3+nightwatchx2+refusalx2+sightingx3 | 18 | 1.54 | 3.34 | – | – | – | – | – | 2 |
| item:alibix3+lamplighterx3+nightwatchx2+refusalx2+sightingx5+tracex2 | 18 | 1.53 | 2.38 | – | – | – | – | – | 2 |
| item:alibix9+nightwatchx3+sightingx9 | 17 | 1.50 | 2.27 | – | – | – | – | – | 2 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:alibi+clerk+confessor+dowserx4+magistratex2+monitorx3+refusal+sighting | 16 | 0.50 | 2.43 | +2.43 (1) | – | – | 100.0% | 100.0% | 2 |
| npc:archivist+claim+clerk+rumormonger+sighting | 15 | 0.41 | 1.66 | +1.03 (3) | – | −0.25 (3) | 100.0% | 77.8% | 1 |
| npc:chronicler+rumormonger+trace | 12 | 0.38 | 1.70 | +0.12 (1) | +0.38 (1) | – | 50.0% | 33.3% | 1 |
| npc:nightwatch+psychologistx3 | 17 | 0.37 | 1.96 | – | +0.11 (1) | – | 0.0% | 0.0% | 7 |
| npc:dowser+gravedigger+location+nightwatchx4+refusal+registrar+sighting | 17 | 0.37 | 1.52 | – | – | – | – | – | 5 |
| player:alibi+archivist+clerk+contextx2+trace | 12 | 0.37 | 0.77 | – | – | −0.05 (1) | – | – | 0 |
| npc:archivist+clerk+confessorx3+rumormonger+seerx2 | 13 | 0.36 | 1.33 | – | – | −0.36 (1) | – | – | 4 |
| npc:archivist+chronicler+confessorx3+nightwatchx3+registrar+rumormonger | 23 | 0.35 | 0.86 | +0.20 (1) | – | −0.21 (1) | 100.0% | 50.0% | 6 |
| npc:confessor+dowser+surveyor | 13 | 0.35 | 1.22 | +0.34 (1) | – | – | 100.0% | 33.3% | 5 |
| npc:chronicler+dowserx3 | 12 | 0.33 | 1.13 | +0.27 (1) | +0.23 (1) | – | 50.0% | 33.3% | 6 |
| npc:dowser+psychologistx2+rumormonger | 18 | 0.31 | 0.95 | +0.06 (1) | +0.60 (1) | −0.10 (2) | 50.0% | 50.0% | 4 |
| npc:confessor+nightwatch+rumormonger+sightingx2 | 57 | 0.31 | 1.89 | +0.08 (4) | – | −0.11 (7) | 100.0% | 47.5% | 8 |
| npc:chronicler+dowser+location+rumormonger+sighting | 20 | 0.30 | 2.27 | +0.27 (1) | +0.16 (2) | −0.13 (1) | 33.3% | 50.0% | 8 |
| npc:clerk+dowser+nightwatchx2 | 54 | 0.29 | 1.15 | +0.06 (2) | +0.14 (9) | −0.28 (8) | 18.2% | 29.1% | 4 |
| npc:archivist+locationx2+martyr+nightwatch+rumormonger+secret_claim+sighting | 19 | 0.29 | 0.95 | – | – | −0.31 (1) | – | – | 5 |
| npc:archivist+registrar+rumormonger+seer+trace | 12 | 0.28 | 1.30 | – | – | −0.05 (1) | – | – | 4 |
| npc:dowser+magistrate+psychologist+surveyor | 36 | 0.27 | 1.73 | – | +0.12 (1) | −0.19 (3) | 0.0% | 25.0% | 8 |
| npc:dowser+rumormonger+surveyor | 61 | 0.27 | 1.62 | +0.13 (4) | +0.24 (5) | −0.27 (7) | 44.4% | 35.4% | 10 |
| npc:archivist+magistrate+registrar+rumormonger+secret_claim | 44 | 0.27 | 1.86 | – | – | −0.09 (7) | – | – | 7 |
| npc:gravedigger+seer | 10 | 0.26 | 1.22 | +0.05 (1) | +0.06 (2) | – | 33.3% | 33.3% | 3 |
| npc:confessor+registrarx3 | 26 | 0.26 | 0.87 | +0.43 (3) | +0.06 (2) | −0.51 (5) | 60.0% | 66.7% | 9 |
| npc:dowser+nightwatchx2 | 29 | 0.26 | 0.96 | – | +0.27 (3) | −0.17 (1) | 0.0% | 0.0% | 18 |
| npc:confessor+nightwatch+trace | 34 | 0.26 | 1.96 | +0.11 (3) | – | −0.10 (4) | 100.0% | 33.3% | 4 |
| npc:clerk+confessorx3+trace | 16 | 0.25 | 0.94 | +0.10 (1) | +0.23 (1) | – | 50.0% | 25.0% | 5 |
| player:archivist+dowser+sightingx2 | 24 | 0.25 | 1.39 | +0.09 (8) | – | – | 100.0% | 31.2% | 8 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 3 — seeds 100306 (timeout), 100013 (timeout), 100494 (timeout)
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 405.8 | 783.7 | 1658.4 |

Slowest seeds: 100301 (10 NPCs bot, 1658 s), 100419 (10 NPCs bot, 1564 s), 100343 (10 NPCs bot, 1522 s), 100204 (10 NPCs bot, 1372 s), 100057 (10 NPCs bot, 1372 s), 100008 (10 NPCs bot, 1357 s), 100346 (10 NPCs bot, 1299 s), 100300 (10 NPCs bot, 1233 s), 100034 (10 NPCs bot, 1190 s), 100368 (10 NPCs bot, 1151 s), 100386 (10 NPCs bot, 1104 s), 100003 (10 NPCs bot, 1083 s), 100035 (10 NPCs bot, 1065 s), 100068 (10 NPCs bot, 1058 s), 100417 (10 NPCs bot, 1031 s), 100230 (10 NPCs bot, 1029 s), 100478 (10 NPCs bot, 1016 s), 100296 (10 NPCs bot, 1006 s), 100324 (10 NPCs bot, 1002 s), 100028 (10 NPCs bot, 998 s)

