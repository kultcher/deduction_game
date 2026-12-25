# Balance sweep report

Records: 500 games, 0 failed, 0 stuck (left out of the rates). Commit(s): `e3c3973f24`.

## Win rate by cell

| Cell | n | Good wins (95% CI) | Avg days | Wrongful exec/game | Evil exec/game | First evil exec (day) | Evil exec on day 1 | Good walkers hanged/game |
|---|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 500 | 65.6% (61.3%–69.6%) | 4.37 | 0.76 | 1.91 | 2.54 | 3.8% | 0.12 |

### Vote shape

Unanimous: every NPC voter but the nominee voted yes. Evil nominations: by someone evil at case start; carried = put on the block.

| Cell | Votes/game | Unanimous | Only the nominator | Evil noms/game | Evil noms carried | Evil noms on good targets carried | ...hanged |
|---|---|---|---|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 8.61 | 9.7% | 25.0% | 3.47 | 10.9% | 10.3% | 8.7% |

### End reasons and solvability

**10 NPCs, bot insight 1.0** (n=500)

- The Demon's host was executed.: 328 (65.6%)
- Only two townsfolk remain and the Demon still walks among them.: 118 (23.6%)
- No good soul remains.: 54 (10.8%)
- Demon evidence on the board: 99.6% of games; good win rate 65.5% of 498
- Demon evidence reachable: 75.8% of games; good win rate 63.6% of 379
- Neither: 0.4% of games; good win rate 100.0% of 2
- Deal fallback (guarantees or night-walker band not met): 0 games

## Role effects

Good win rate with and without each feature dealt, per cell. Sorted by absolute difference; **\*** marks a 95% interval that excludes zero. Features dealt in fewer than 30 games (or missing from fewer than 30) are left out. These are associations, not causes: roles travel with the deal rules.

### 10 NPCs, bot insight 1.0

**Town gifts**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| nightwatch | 167 | 73.7% | 333 | 61.6% | +12.1 (+3.6 to +20.6) **\*** |
| confessor | 129 | 57.4% | 371 | 68.5% | -11.1 (-20.9 to -1.3) **\*** |
| sexton | 100 | 72.0% | 400 | 64.0% | +8.0 (-2.0 to +18.0) |
| magistrate | 99 | 59.6% | 401 | 67.1% | -7.5 (-18.2 to +3.2) |
| augur | 112 | 59.8% | 388 | 67.3% | -7.4 (-17.7 to +2.8) |
| dowser | 190 | 70.0% | 310 | 62.9% | +7.1 (-1.4 to +15.5) |
| rumormonger | 292 | 63.0% | 208 | 69.2% | -6.2 (-14.6 to +2.1) |
| chronicler | 100 | 70.0% | 400 | 64.5% | +5.5 (-4.6 to +15.6) |
| lamplighter | 143 | 69.2% | 357 | 64.1% | +5.1 (-4.0 to +14.1) |
| psychologist | 81 | 61.7% | 419 | 66.3% | -4.6 (-16.1 to +6.9) |
| seer | 110 | 69.1% | 390 | 64.6% | +4.5 (-5.4 to +14.3) |
| martyr | 111 | 62.2% | 389 | 66.6% | -4.4 (-14.6 to +5.7) |
| registrar | 242 | 64.0% | 258 | 67.1% | -3.0 (-11.3 to +5.3) |
| medium | 160 | 67.5% | 340 | 64.7% | +2.8 (-6.1 to +11.7) |
| gravedigger | 183 | 63.9% | 317 | 66.6% | -2.6 (-11.3 to +6.1) |
| surveyor | 264 | 64.4% | 236 | 66.9% | -2.6 (-10.9 to +5.8) |
| warden | 137 | 67.2% | 363 | 65.0% | +2.1 (-7.1 to +11.4) |
| monitor | 122 | 66.4% | 378 | 65.3% | +1.0 (-8.6 to +10.7) |
| archivist | 264 | 65.2% | 236 | 66.1% | -1.0 (-9.3 to +7.4) |
| clerk | 296 | 65.9% | 204 | 65.2% | +0.7 (-7.8 to +9.2) |
| executor | 83 | 65.1% | 417 | 65.7% | -0.6 (-11.9 to +10.6) |
| veteran | 115 | 66.1% | 385 | 65.5% | +0.6 (-9.2 to +10.5) |

**Minions**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| poisoner | 240 | 63.7% | 260 | 67.3% | -3.6 (-11.9 to +4.8) |
| changeling | 262 | 67.2% | 238 | 63.9% | +3.3 (-5.0 to +11.7) |
| scion | 240 | 66.7% | 260 | 64.6% | +2.1 (-6.3 to +10.4) |
| revenant | 258 | 64.7% | 242 | 66.5% | -1.8 (-10.1 to +6.5) |

_One demon type in every game: no demon comparison._

**Secrets**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| delusional | 135 | 57.0% | 365 | 68.8% | -11.7 (-21.3 to -2.1) **\*** |
| ill_omened | 127 | 71.7% | 373 | 63.5% | +8.1 (-1.1 to +17.4) |
| marked | 126 | 68.3% | 374 | 64.7% | +3.5 (-5.9 to +13.0) |
| unrequited | 112 | 66.1% | 388 | 65.5% | +0.6 (-9.4 to +10.6) |

**Night-walkers dealt (including the Demon)**

| | With (n) | Win with | Without (n) | Win without | Difference (95% CI) |
|---|---|---|---|---|---|
| 3 night-walkers | 235 | 61.7% | 265 | 69.1% | -7.4 (-15.7 to +1.0) |
| 5 night-walkers | 85 | 70.6% | 415 | 64.6% | +6.0 (-4.7 to +16.7) |
| 4 night-walkers | 180 | 68.3% | 320 | 64.1% | +4.3 (-4.3 to +12.9) |

**Town gifts in play: fate**

| Gift | Dealt | Avg death day | Killed by the Demon nights 1–2 | Executed while good | Claimed publicly |
|---|---|---|---|---|---|
| clerk | 296 | 3.7 | 7.4% | 9.8% | 94.6% |
| rumormonger | 292 | 3.6 | 7.2% | 13.7% | 93.8% |
| surveyor | 264 | 3.5 | 8.0% | 13.3% | 92.4% |
| archivist | 264 | 3.5 | 6.8% | 13.6% | 95.1% |
| registrar | 242 | 2.6 | 36.0% | 12.0% | 79.3% |
| dowser | 190 | 2.3 | 41.6% | 13.2% | 87.4% |
| gravedigger | 183 | 2.0 | 46.4% | 9.3% | 81.4% |
| nightwatch | 167 | 2.1 | 50.3% | 3.0% | 79.0% |
| medium | 160 | 2.4 | 36.9% | 8.1% | 76.9% |
| lamplighter | 143 | 2.4 | 26.6% | 11.2% | 83.2% |
| warden | 137 | 2.6 | 34.3% | 9.5% | 85.4% |
| confessor | 129 | 2.6 | 34.9% | 10.1% | 86.8% |
| monitor | 122 | 2.6 | 31.1% | 7.4% | 83.6% |
| veteran | 115 | 3.7 | 6.1% | 9.6% | 96.5% |
| augur | 112 | 2.3 | 40.2% | 7.1% | 75.0% |
| martyr | 111 | 2.8 | 7.2% | 9.9% | 85.6% |
| seer | 110 | 2.5 | 35.5% | 10.0% | 82.7% |
| chronicler | 100 | 2.6 | 25.0% | 7.0% | 70.0% |
| sexton | 100 | 2.5 | 25.0% | 9.0% | 72.0% |
| magistrate | 99 | 2.4 | 31.3% | 7.1% | 80.8% |
| executor | 83 | 2.4 | 31.3% | 12.0% | 78.3% |
| psychologist | 81 | 2.5 | 35.8% | 8.6% | 77.8% |

**Evil bluffs claimed**

| Bluff | Times claimed | By the Demon | Contested | Bluffer executed |
|---|---|---|---|---|
| confessor | 125 | 68 | 0.0% | 80.0% |
| surveyor | 110 | 22 | 0.9% | 66.4% |
| rumormonger | 98 | 23 | 9.2% | 73.5% |
| registrar | 91 | 21 | 1.1% | 80.2% |
| medium | 91 | 53 | 1.1% | 64.8% |
| archivist | 87 | 20 | 3.4% | 57.5% |
| nightwatch | 85 | 47 | 0.0% | 55.3% |
| clerk | 83 | 19 | 1.2% | 59.0% |
| dowser | 82 | 22 | 0.0% | 64.6% |
| lamplighter | 77 | 49 | 0.0% | 61.0% |
| psychologist | 74 | 15 | 0.0% | 56.8% |
| augur | 65 | 17 | 0.0% | 38.5% |
| gravedigger | 64 | 15 | 1.6% | 62.5% |
| seer | 59 | 17 | 1.7% | 59.3% |
| chronicler | 57 | 19 | 0.0% | 68.4% |
| magistrate | 53 | 10 | 0.0% | 62.3% |
| warden | 51 | 45 | 0.0% | 70.6% |
| executor | 51 | 6 | 0.0% | 45.1% |
| monitor | 47 | 9 | 2.1% | 61.7% |
| martyr | 15 | 0 | 6.7% | 46.7% |

**Role pairs** (n ≥ 200 both ways, |difference| ≥ 10 points)

_None._

## Counters: evil's bluffs and Minions against the good roles dealt

Each size and player, with every Storyteller setting and build pooled. A deal played more than once counts once, as the average of its games. Pairs need 30 deals on each side. Listed: under a 1% chance of a gap this big if the pair did nothing, and for a bluff, as clearly apart from what the role does to evil's other bluffs. **\***: it holds up against the number of pairs compared (about 1 marked pair in 10 would be chance). An unmarked pair is a lead to check, not a finding. Every pair is in the summary JSON.

### 10 NPCs, bot insight 1.0

500 games of 500 deals.

**Evil's public bluff against a good role dealt: the bluffer hanged**

90 pairs compared; 0 listed, where chance alone would list about 0.9 at most; 0 marked.

**Evil's public bluff against a good role dealt: good won**

90 pairs compared; 0 listed, where chance alone would list about 0.9 at most; 0 marked.

**Minion against a good role dealt: good won**

88 pairs compared; 1 listed, where chance alone would list about 0.9 at most; 0 marked.

| Minion | Good role | Both dealt (deals) | Expected from each apart | Difference (95% CI) | Role alone (deals) | Minion alone (deals) |
|---|---|---|---|---|---|---|
| scion | magistrate | 72.3% (47) | 44.6% | +27.7 (+6.9 to +48.5) | 48.1% (52) | 65.3% (193) |

## Does the player matter? Paired seeds

Same seed and size means the same script and deal, so each bot game has a passive twin.

| Size | Bot cell | Paired games | Bot wins, passive loses | Passive wins, bot loses | Both win | Both lose |
|---|---|---|---|---|---|---|

## Watch list (Michael, Dec 13)

The items under "Watch in the next sweeps" in docs/balance_sweep.md, with the reference figure where there is one. Claim worth is the public record's (Evil.public_claim_value), the Warden kept apart. Records from before the watch are skipped.

### 10 NPCs, bot insight 1.0 (n=500)

**Spared suspicion**

| Demon frame on a surviving strong good claimant | Claimant-days | Framed | Reference |
|---|---|---|---|
| No kill night survived since the claim | 45 | 20.0% | – |
| One kill night survived | 289 | 39.8% | 36% |
| Two or more | 164 | 45.1% | 49% |

| The Demon's pick per kill night, living good | Exposed | Killed | Rate | Reference |
|---|---|---|---|---|
| Strong claim (worth 4+) | 761 | 332 | 43.6% | 65% |
| Mid claim (worth 3) | 929 | 389 | 41.9% | 41% |
| Low claim (worth 2) | 360 | 109 | 30.3% | – |
| Claim worth nothing now (spent, Martyr, ...) | 2895 | 342 | 11.8% | – |
| The Warden | 152 | 66 | 43.4% | 22% |
| Never claimed | 3060 | 419 | 13.7% | 8% |

- Strong good claimants hanged: 62 of 585 (10.6%); reference 3 of 67 (4%).

**Two frames**

- Wrongful hangings: 0.76 a game (reference 1.07 a game after #974). The frame evil held on the hanged that day: Demon 153, Minion 107, both 0, neither 121 (reference: the Demon frame hanged 17 times in 30 games).

**New behaviours**

- Lookout asks: 388 (0.18 a day across the town; reference about 0.4). Good askers naming evil: 277 of 317 (87.4%) (reference 81%).
- Lookouts kept by the player (bot cells only): 1364; saw someone 943; saw the Demon 473.
- Vouches for a claim: 0.34 a game; window alibis for the nominee: 0.01 a game; other exonerations: 0.39 a game.
- Vouches caught (someone saw the subject out): 2, in 3 catches; lies about another rebutted at the meeting: 41.
- Readings about others doubted: 0.56 a game.
- Confronting a secret: 1.49 a game (575 honest answers, 169 evil denials, 0 admissions of the Mark). Lies: 29.45 a game, of which confrontation denials 0.34 a game.
- Evil alibi lies: 0.06 a game.

**Bluffs**

- The Demon bluffing the only walking gift in its pool: 226 of 365 (61.9%) (target about 65%, #966).

**Evil's second thoughts, lost threads and the block (Michael, Dec 20)**

- The Demon changing its kill: of 1809 kill choices (41 unpredictable, not tested), the pick changed because the kill would lend credence to a reading against it in 164 of 1768 (9.3%), and to spare its Demon frame in 383 of 1768 (21.7%).
- Evil reworking a made-up reading: 40 of 3250 (1.2%) of the checked readings (3291 made up, 41 never checked). Of the rest: kept 2792, slipped through unnoticed 192, held back 218, told true instead 8. Lies that did little against the frame but were kept to shield a teammate: 9.
- "I lost the thread" in answer to a presented case: 30 of 15539 (0.2%) of fresh hearings ("that doesn't square with what I know": 73, apart).
- Spare the Delusional (smarter evil 3.1): evil took 24 kill candidates to be Delusional, 13 of 24 (54.2%) of them rightly; it saw through 13 of 342 (3.8%) of the real Delusional's candidacies. The spare changed the pick 8 times; 8 taken for Delusional were killed all the same.
- Poison rather than kill (smarter evil 3.2): evil committed to keeping 31 claimants poisoned (26 after a wrong poisoned reading, 5 after only true clears), declined 29, broke off 1. Kept poisoned 41 nights; of the 36 readings shared from them, 32 of 36 (88.9%) misled. Killed all the same while kept: 3.
- A failed kill's penalty lifted once its protector was gone: 3 candidacies; the Demon went back for them 1 times.
- Reading an unclaimed walker (smarter evil 3.5): 53 kill candidacies carried the walker bonus. Really a walking gift: 44 of 53 (83.0%); the Unrequited: 4; anything else: 5. The bonus changed the pick 13 times; 19 of those candidates were killed.
- A reading invented for the dead (smarter evil 3.3): 86 opportunities in 500 games (0.17 a game, 0.06 per evil soul); evil took 37 of 86 (43.0%). Told by gossip 15 times, at the meeting 32. Listeners noticed the swap 1 times (and an honest relay clashed 0 times).
- Contesting a relayed dead reading (Michael, Dec 21) in 500 games: evil answered a true relay 1 times (the town sided with the teller 2, the answer 2, neither 0). Evil had 1 chances to answer a true relay and took 1.
- Backing the Demon's walking claim (Michael, Dec 22) in 500 games: the Demon told the town a walking story in 66; a Minion had 29 nights it could back one and backed 3, telling the town of 2. Good souls caught it lying 0 times. In games with a backing the Demon was hanged in 1 and the backer in 1.
- A faked quiet night (Michael, Dec 22) in 500 games: evil held a Warden or Veteran bluff in 69, had 38 nights it could fake, and faked 16 (Warden 15, Veteran 1; 11 the Demon's own bluff). The bluffer claimed the gift in 16, was hanged within two days in 6, and evil won 9. The good's mean suspicion of the bluffer went 0.18 -> 0.21 from the fake to the end, and their trust 0.56 -> 0.27.
- Bare accusations ("something's off", no reason) per living NPC-evening: evil 0.188, good 0.132, evil/good 1.42× (target about 1.5×, #1106). Of all accusations: evil 1063 of 3113 (34.1%), good 1421 of 5304 (26.8%). Evil borrowed the town's reason: 1088; held its tongue: 1557.
- The Revenant as evil's frame (#1107): dealt in 258 game(s); evil switched to it in 258 of 258 (100.0%); hanged in 108, with its curse ready in 106; evil won 91 of those games (reference: switched in 10 of 10, hanged with the curse in 3 of 10, Dec 19).
- The block preference costing a yes: 711 of 19018 (3.7%) of good votes (4022 carried the preference); in 298 of 500 (59.6%) games.

**Case reach by badge** (each listener's first hearing of a presented case)

| Badge | Hearings | Accept / partial / reject | Mean move toward the claim | Moved against | Cards push against | Voted on the target that day | Voted yes | Of those votes, near the line |
|---|---|---|---|---|---|---|---|---|
| strong | 1015 | 793 / 137 / 85 | +0.182 | 0.9% | 18.0% | 972 | 91.4% | 2.8% |
| damning | 41 | 25 / 14 / 2 | +0.142 | 2.4% | 22.0% | 34 | 100.0% | 0.0% |
| moderate | 1656 | 1024 / 378 / 254 | +0.126 | 1.8% | 7.0% | 1410 | 79.6% | 7.5% |
| weak | 3729 | 630 / 1451 / 1648 | +0.034 | 2.9% | 3.2% | 2136 | 56.4% | 11.9% |
| contradicts | 70 | 6 / 17 / 47 | +0.009 | 12.9% | 0.0% | 51 | 64.7% | 11.8% |
| ungraded | 2568 | 1191 / 165 / 1212 | +0.042 | 13.8% | 0.0% | 2543 | 80.8% | 5.2% |
| none | 1792 | 155 / 559 / 1078 | +0.020 | 4.9% | 2.2% | 1439 | 74.2% | 7.6% |

Near-the-line carry is a stand-in (no dry votes): of the listeners who voted on the case's target the same day, how many voted yes and how many sat within 0.05 of the line. It shows who was carried, not a before and after.

**NPC nominations by grade** (the badge their cited cards earn; none = bare or never graded)

| Grade | Nominations | Yes votes drawn | Per nomination |
|---|---|---|---|
| strong | 112 | 530 | 4.73 |
| damning | 6 | 30 | 5.00 |
| moderate | 328 | 1311 | 4.00 |
| weak | 751 | 1961 | 2.61 |
| contradicts | 176 | 317 | 1.80 |
| none | 1859 | 3645 | 1.96 |

**Evil's made-up readings that come out true** (the latest version of each)

| Faked gift | Judged | True | A random answer would be |
|---|---|---|---|
| nightwatch | 346 | 15.0% | – |
| lamplighter | 339 | 32.4% | 14.3% |
| dowser | 276 | 37.3% | 27.1% |
| seer | 216 | 16.2% | 50.0% |
| surveyor | 110 | 25.5% | 50.0% |
| archivist | 92 | 0.0% | – |
| clerk | 84 | 4.8% | – |
| gravedigger | 80 | 35.0% | – |

## How good votes were decided

Each good voter's margin (score minus need) from the vote tally's own parts (tools/vote_attribution.gd). Close: within 0.05 of the line. Pivotal: one vote either way would have changed the tally's outcome. "Decided by" counts the votes a single term flips on its own when removed (a vote can count under several). After a case: the voter heard a case about that nominee the same day.

### 10 NPCs, bot insight 1.0 (n=500 games, 17001 good votes)

- Yes: 7999 (47.1%). Close: 1381 (8.1%). Pivotal: 2991 (17.6%); close and pivotal: 283 (1.7%).
- After a case about the nominee that day: 7295 votes, 5122 (70.2%) of them yes.

| Decided by (removing it alone flips the vote) | Votes | Pivotal votes |
|---|---|---|
| suspicion | 7496 | 1552 |
| shared_execution_priority | 947 | 181 |
| prefers_block | 711 | 281 |
| town_pressure | 584 | 137 |
| player_votes_yes | 396 | 102 |
| self_nomination | 209 | 6 |
| player_votes_no | 111 | 26 |
| revenant_curse | 91 | 20 |
| ill_omened_cost | 41 | 11 |
| gravedigger_wants_hanging | 39 | 6 |
| trusts_nominee | 21 | 7 |
| distrusts_nominator | 12 | 11 |
| resentment | 10 | 0 |

## The belief model at the vote, and the killer's traces

For each good voter's ballot, the voter's chance that the nominee is evil as the judge weighs it and as the voter acts on it (after the acting squash, the badge lift and the player's words), from the refresh the vote read (tools/sweep_taps.gd). Killer traces: each searched kill scene's place-trace left by the killer, and whether the town could see that the killer fits it (their work, or a haunt the player had learned by the end; a passing walker's trace is left out).

### 10 NPCs, bot insight 1.0 (n=500 games, 16692 good ballots read)

- Acting value minus the judge's on the nominee: mean -0.033, mean size 0.045. On opposite sides of even odds: 963 (5.8%), the acting value the higher in 66.
- On evil nominees (9770 ballots): judge 0.694, acting 0.654.
- On good nominees (6922 ballots): judge 0.446, acting 0.424.
- Searched killer place-traces: 1457. The killer's match visible to the town: 895 (61.4%); only through a haunt no card shows: 562 (38.6%); no match at all: 0 (0.0%).

## Where rapport, credibility and NPC trust come from

Every change to the three values, by the event that made it (sim/value_tally.gd). Share of movement is the source's absolute change over the value's total; a source at 40% or more is flagged dominant, under 1% near zero. Bot and passive cells are separate: a passive player does almost nothing, so its rapport and credibility rows show the town's own drift, not "no effect". Credibility moves only at dawn, toward the track record's target; "track record: <kind>" is each kind of claim's exact share of that move, beside the pull toward the middle, the declaration offset and the clamp.

### 10 NPCs, bot insight 1.0 (n=500 games)

**Rapport (NPCs' trust in the player):** per game, net +0.513, total movement 1.948.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| the Demonologist nominated me | 20.8% | 2.70 | -0.1500 | -0.4056 |  |
| a civil conversation with the Demonologist | 17.6% | 8.59 | +0.0400 | +0.3435 |  |
| the Demonologist voted to hang me | 8.5% | 2.06 | -0.0800 | -0.1650 |  |
| the Demonologist voted to spare me | 7.8% | 3.82 | +0.0399 | +0.1527 |  |
| time softens past slights | 5.8% | 5.13 | +0.0221 | +0.1134 |  |
| the Demonologist spared <someone>, whom I trust | 5.0% | 1.64 | +0.0599 | +0.0984 |  |
| the Demonologist spared me | 4.3% | 0.56 | +0.1489 | +0.0831 |  |
| the presented reports support the argument | 4.1% | 4.04 | +0.0200 | +0.0807 |  |
| the Demonologist was proven right about <someone> | 3.4% | 0.58 | +0.1135 | +0.0663 |  |
| the Demonologist kept their word | 2.8% | 1.26 | +0.0436 | +0.0551 |  |
| the Demonologist overruled my nomination | 2.3% | 0.56 | -0.0808 | -0.0452 |  |
| shared their gift with the Demonologist | 2.2% | 1.42 | +0.0300 | +0.0425 |  |
| the Demonologist warded their door | 1.9% | 0.76 | +0.0500 | +0.0380 |  |
| the Demonologist agreed with me | 1.4% | 1.37 | +0.0200 | +0.0274 |  |
| the Demonologist's ward stopped the Demon at my door | 1.3% | 0.13 | +0.1999 | +0.0256 |  |
| the Demonologist offered to watch over me tonight | 1.3% | 0.84 | +0.0300 | +0.0251 |  |
| the Demonologist offered to keep watch for me tonight | 1.2% | 0.76 | +0.0300 | +0.0229 |  |
| the Demonologist disagreed with me | 1.0% | 0.66 | -0.0300 | -0.0199 |  |
| pressed with # questions today | 0.9% | 0.44 | -0.0412 | -0.0182 | near zero |
| the Demonologist took stock of <someone> as I do | 0.8% | 0.81 | +0.0200 | +0.0162 | near zero |
| apology: the Demonologist voted to hang me | 0.8% | 0.38 | +0.0394 | +0.0148 | near zero |
| grief: the Demonologist nominated <someone> | 0.7% | 0.08 | -0.1614 | -0.0129 | near zero |
| the Demonologist took stock of <someone> otherwise | 0.6% | 0.40 | -0.0300 | -0.0120 | near zero |
| the Demonologist padded a case with thin circumstantial smears | 0.6% | 1.49 | -0.0076 | -0.0113 | near zero |
| grief: the Demonologist voted to hang <someone> | 0.5% | 0.09 | -0.1133 | -0.0102 | near zero |
| apology: the Demonologist nominated me | 0.4% | 0.20 | +0.0375 | +0.0077 | near zero |
| apology: the Demonologist disagreed with me | 0.3% | 0.41 | +0.0150 | +0.0062 | near zero |
| the Demonologist broke my confidence at the meeting | 0.2% | 0.03 | -0.1699 | -0.0044 | near zero |
| pressed again before the town about night #, when they were home | 0.2% | 0.10 | -0.0392 | -0.0038 | near zero |
| apology: the Demonologist overruled my nomination | 0.2% | 0.08 | +0.0400 | +0.0031 | near zero |
| apology: pressed with # questions today | 0.1% | 0.12 | +0.0224 | +0.0027 | near zero |
| the Demonologist backed hanging <someone>, an innocent friend | 0.1% | 0.04 | -0.0600 | -0.0026 | near zero |
| the Demonologist spared <someone>, whom I suspect | 0.1% | 0.02 | -0.1000 | -0.0022 | near zero |
| the Demonologist broke their word | 0.1% | 0.03 | -0.0800 | -0.0021 | near zero |
| the presented reports argue against the claim | 0.1% | 0.07 | -0.0200 | -0.0014 | near zero |
| apology: grief: the Demonologist voted to hang <someone> | 0.1% | 0.03 | +0.0445 | +0.0014 | near zero |
| apology: grief: the Demonologist nominated <someone> | 0.1% | 0.03 | +0.0484 | +0.0014 | near zero |
| the Demonologist kept my secret today | 0.0% | 0.02 | +0.0321 | +0.0008 | near zero |
| apology: the Demonologist took stock of <someone> otherwise | 0.0% | 0.04 | +0.0150 | +0.0006 | near zero |
| apology: the Demonologist broke their word | 0.0% | 0.01 | +0.0400 | +0.0004 | near zero |
| the Demonologist pressed me before the town without cause | 0.0% | 0.01 | -0.0300 | -0.0004 | near zero |
| apology: the Demonologist spared <someone>, whom I suspect | 0.0% | 0.01 | +0.0500 | +0.0003 | near zero |
| apology: the Demonologist backed hanging <someone>, an innocent friend | 0.0% | 0.01 | +0.0300 | +0.0002 | near zero |
| the Demonologist pressed me with evidence | 0.0% | 0.00 | -0.0630 | -0.0001 | near zero |
| apology: pressed again before the town about night #, when they were home | 0.0% | 0.00 | +0.0189 | +0.0001 | near zero |
| apology: the Demonologist pressed me before the town without cause | 0.0% | 0.00 | +0.0150 | +0.0000 | near zero |
| apology: the Demonologist pressed me with evidence | 0.0% | 0.00 | +0.0126 | +0.0000 | near zero |

**Credibility (the player's track record):** per game, net +0.241, total movement 0.809.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| track record: nomination | 22.9% | 6.65 | +0.0210 | +0.1393 |  |
| track record: voted to hang | 20.0% | 9.28 | +0.0100 | +0.0926 |  |
| pull toward the middle | 19.7% | 9.48 | -0.0102 | -0.0967 |  |
| track record: presented case | 18.9% | 7.11 | -0.0009 | -0.0065 |  |
| track record: direct claim (accuse or defend) | 6.9% | 2.82 | +0.0128 | +0.0360 |  |
| track record: scorched sigil | 4.7% | 0.89 | +0.0423 | +0.0377 |  |
| track record: bare nomination | 4.5% | 1.71 | +0.0146 | +0.0249 |  |
| track record: took stock at the meeting | 1.1% | 0.57 | +0.0121 | +0.0068 |  |
| track record: answered a question | 0.8% | 0.52 | +0.0059 | +0.0031 | near zero |
| track record: said in conversation | 0.6% | 0.33 | +0.0115 | +0.0038 | near zero |

**NPCs' trust in each other:** per game, net -2.100, total movement 10.144.

| Source | Share of movement | Times per game | Mean change per event | Net change per game | |
|---|---|---|---|---|---|
| voted to hang me | 20.5% | 21.48 | -0.0970 | -2.0841 |  |
| agreement | 17.4% | 88.14 | +0.0200 | +1.7622 |  |
| nominated me | 13.4% | 6.08 | -0.2230 | -1.3554 |  |
| accused me | 12.9% | 13.46 | -0.0974 | -1.3116 |  |
| voted to spare me | 8.2% | 27.59 | +0.0300 | +0.8269 |  |
| accused me (sighting) | 5.9% | 1.78 | -0.3352 | -0.5952 |  |
| reading confirmed (moderate) | 4.4% | 5.64 | +0.0792 | +0.4464 |  |
| reading confirmed (known) | 3.6% | 2.47 | +0.1475 | +0.3650 |  |
| private share (gossip bond) | 3.5% | 17.68 | +0.0183 | +0.3232 |  |
| accused me (reading) | 3.1% | 0.98 | -0.3218 | -0.3167 |  |
| reading confirmed (small) | 1.9% | 4.78 | +0.0399 | +0.1908 |  |
| hid an unrequited love | 1.8% | 0.67 | -0.2725 | -0.1826 |  |
| reading about others clashed with mine | 1.7% | 0.55 | -0.3128 | -0.1720 |  |
| caught lying about another | 0.7% | 0.15 | -0.4683 | -0.0721 | near zero |
| confided in (listener) | 0.5% | 0.67 | +0.0796 | +0.0532 | near zero |
| confided in (teller) | 0.3% | 0.67 | +0.0400 | +0.0267 | near zero |
| grief: nominated a friend | 0.1% | 0.12 | -0.1123 | -0.0139 | near zero |
| warden save (warden) | 0.1% | 0.08 | +0.0931 | +0.0078 | near zero |
| warden save (saved) | 0.0% | 0.06 | +0.0817 | +0.0047 | near zero |
| warden save (withdrawn) | 0.0% | 0.02 | -0.1000 | -0.0018 | near zero |
| passed on a dead soul's reading that clashed with what they told me | 0.0% | 0.00 | -0.5320 | -0.0011 | near zero |
| warden save (doubted) | 0.0% | 0.01 | -0.0500 | -0.0006 | near zero |

## Marked watch

- Games with Marked dealt: 126; with an evil Marked claim: 33.
- (a) The real holder was never hanged: 27 of 33 games with an evil Marked claim; 107 of 126 Marked games in all.
- (b) After the holder's hanging, the evil claimer:

| Claimer | n | Mean change in town's evil chance | Hanged | Survived | Evil won |
|---|---|---|---|---|---|
| Demon | 0 | — | 0 | 0 | 0 |
| Minion | 2 | -0.118 | 1 | 1 | 1 |

## Evidence impact

After-meeting log-odds swings (`|lean| >= 0.05`) across good living NPCs (500 games recorded). Positive leans push toward evil; evil precision is the share of positive leans (about the living) targeting true evil, and chance is what random pushes would give (the evil share among each listener's living others). Leans about the dead are counted apart.

### Single-evidence kinds (card-days: counted at every meeting while held)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 8999 | 0.46 | 3.97 | +0.44 (1371) | +0.34 (1988) | −0.40 (1022) | 40.8% | 33.1% | 1348 |
| gravedigger | 5796 | 0.29 | 4.32 | +0.18 (299) | +0.16 (470) | −0.19 (656) | 38.9% | 37.9% | 2499 |
| chronicler | 6780 | 0.28 | 4.48 | +0.33 (516) | +0.26 (785) | −0.22 (465) | 39.7% | 33.8% | 3030 |
| archivist | 45749 | 0.28 | 4.72 | +0.62 (2281) | +0.55 (4124) | −0.18 (9156) | 35.6% | 35.5% | 11840 |
| monitor | 4731 | 0.27 | 4.65 | +0.23 (461) | +0.20 (901) | −0.16 (480) | 33.8% | 32.4% | 1086 |
| augur | 809 | 0.25 | 4.56 | +0.21 (64) | +0.27 (111) | −0.16 (57) | 36.6% | 35.7% | 350 |
| rumormonger | 49545 | 0.25 | 5.64 | +0.14 (9495) | +0.13 (15354) | −0.39 (2325) | 38.2% | 35.9% | 11993 |
| martyr | 2980 | 0.24 | 5.07 | – | – | −0.16 (496) | – | – | 1185 |
| veteran | 1949 | 0.23 | 2.46 | +0.36 (162) | +0.32 (122) | −0.18 (226) | 57.0% | 44.5% | 816 |
| surveyor | 40418 | 0.22 | 5.20 | +0.23 (5113) | +0.21 (8269) | −0.18 (4666) | 38.2% | 34.1% | 9847 |
| magistrate | 3573 | 0.21 | 2.35 | +0.27 (318) | +0.16 (553) | −0.22 (432) | 36.5% | 35.9% | 1285 |
| secret_claim | 19251 | 0.20 | 5.85 | – | – | −0.11 (3720) | – | – | 6535 |
| alibi | 263 | 0.19 | 0.83 | +0.09 (7) | +0.10 (13) | −0.20 (61) | 35.0% | 39.1% | 5 |
| confessor | 45 | 0.17 | 1.03 | +0.11 (4) | +0.10 (20) | −0.46 (6) | 16.7% | 28.6% | 6 |
| claim | 6373 | 0.15 | 5.64 | – | – | −0.22 (149) | – | – | 292 |
| refusal | 3 | 0.15 | 0.15 | – | – | – | – | – | 0 |
| nightwatch | 460 | 0.15 | 1.50 | +0.34 (40) | +0.25 (55) | −0.10 (91) | 42.1% | 35.4% | 0 |
| psychologist | 1892 | 0.15 | 2.57 | +0.33 (71) | +0.32 (90) | −0.11 (148) | 44.1% | 33.7% | 626 |
| sighting | 375 | 0.14 | 3.03 | +0.19 (20) | +0.15 (16) | −0.10 (77) | 55.6% | 34.0% | 0 |
| gift_hint | 4506 | 0.14 | 0.41 | +0.06 (870) | +0.06 (1667) | – | 34.3% | 33.1% | 647 |
| clerk | 24292 | 0.11 | 5.24 | +0.07 (3761) | +0.07 (6094) | −0.20 (1449) | 38.2% | 34.2% | 4538 |
| seer | 2368 | 0.10 | 3.48 | +0.09 (218) | +0.10 (721) | −0.09 (368) | 23.2% | 33.3% | 204 |
| registrar | 830 | 0.09 | 1.33 | +0.14 (21) | +0.12 (57) | −0.39 (18) | 26.9% | 35.8% | 81 |
| trace | 31 | 0.08 | 0.22 | +0.12 (6) | +0.07 (8) | −0.05 (2) | 42.9% | 35.6% | 2 |
| executor | 799 | 0.07 | 1.08 | – | – | – | – | – | 12 |
| sexton | 15 | 0.06 | 0.07 | – | – | – | – | – | 0 |
| lamplighter | 13 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds (once per card, listener and target)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| dowser | 6202 | 0.45 | 3.97 | +0.43 (899) | +0.35 (1418) | −0.38 (723) | 38.8% | 32.2% | 914 |
| gravedigger | 4107 | 0.30 | 4.32 | +0.18 (202) | +0.16 (335) | −0.19 (407) | 37.6% | 36.7% | 1878 |
| chronicler | 3797 | 0.29 | 4.48 | +0.34 (259) | +0.26 (398) | −0.24 (207) | 39.4% | 34.2% | 1860 |
| archivist | 17870 | 0.27 | 4.39 | +0.61 (717) | +0.53 (1372) | −0.18 (3004) | 34.3% | 34.6% | 6316 |
| monitor | 3611 | 0.26 | 4.65 | +0.23 (355) | +0.19 (712) | −0.16 (360) | 33.3% | 31.2% | 854 |
| augur | 411 | 0.25 | 4.56 | +0.28 (25) | +0.27 (49) | −0.13 (19) | 33.8% | 33.2% | 207 |
| rumormonger | 18857 | 0.25 | 5.64 | +0.15 (2997) | +0.13 (4966) | −0.37 (752) | 37.6% | 35.5% | 6323 |
| martyr | 1550 | 0.24 | 4.77 | – | – | −0.16 (200) | – | – | 713 |
| veteran | 1190 | 0.23 | 2.46 | +0.40 (67) | +0.30 (65) | −0.17 (117) | 50.8% | 44.7% | 607 |
| surveyor | 15210 | 0.22 | 4.28 | +0.22 (1539) | +0.20 (2750) | −0.19 (1490) | 35.9% | 33.4% | 5271 |
| magistrate | 2924 | 0.21 | 2.35 | +0.26 (245) | +0.16 (451) | −0.20 (350) | 35.2% | 34.4% | 1034 |
| secret_claim | 9250 | 0.20 | 5.74 | – | – | −0.12 (1464) | – | – | 3860 |
| alibi | 262 | 0.19 | 0.83 | +0.09 (7) | +0.10 (13) | −0.20 (61) | 35.0% | 39.1% | 5 |
| confessor | 45 | 0.17 | 1.03 | +0.11 (4) | +0.10 (20) | −0.46 (6) | 16.7% | 28.6% | 6 |
| claim | 2739 | 0.16 | 5.64 | – | – | −0.20 (83) | – | – | 206 |
| refusal | 3 | 0.15 | 0.15 | – | – | – | – | – | 0 |
| psychologist | 1211 | 0.15 | 2.57 | +0.37 (39) | +0.29 (61) | −0.11 (87) | 39.0% | 29.4% | 445 |
| nightwatch | 460 | 0.15 | 1.50 | +0.34 (40) | +0.25 (55) | −0.10 (91) | 42.1% | 35.4% | 0 |
| sighting | 374 | 0.14 | 3.03 | +0.19 (20) | +0.15 (16) | −0.10 (77) | 55.6% | 34.0% | 0 |
| gift_hint | 1773 | 0.13 | 0.41 | +0.06 (293) | +0.06 (607) | – | 32.6% | 31.4% | 377 |
| clerk | 8378 | 0.12 | 3.90 | +0.08 (1057) | +0.07 (1834) | −0.21 (491) | 36.6% | 33.8% | 2141 |
| seer | 1834 | 0.11 | 3.48 | +0.09 (160) | +0.11 (543) | −0.09 (293) | 22.8% | 32.5% | 149 |
| registrar | 532 | 0.09 | 1.26 | +0.16 (11) | +0.12 (27) | −0.40 (7) | 28.9% | 35.0% | 48 |
| trace | 31 | 0.08 | 0.22 | +0.12 (6) | +0.07 (8) | −0.05 (2) | 42.9% | 35.6% | 2 |
| executor | 358 | 0.07 | 0.57 | – | – | – | – | – | 6 |
| sexton | 10 | 0.06 | 0.07 | – | – | – | – | – | 0 |
| lamplighter | 13 | 0.06 | 0.06 | – | – | – | – | – | 0 |

### Single-evidence kinds by teller (once per card)

Precision is the share of a kind's pushes toward evil that landed on someone evil; chance is what random pushes would give. "Clears evil" is the share of its clearing leans that cleared someone evil. Both count only the people a card names: its lean on its own teller is shown apart ("on itself": how many listeners it cleared or pushed its teller with, and the mean lean), since a plausible reading clears whoever tells it. Teller classes: a good teller (its gift may still have been poisoned on a night), a Delusional one, an evil one, and public cards with no teller. Records from before Dec 6 count the teller among the named, and show "on itself" as a dash.

| Evidence | Good teller: precision / chance (n) | Delusional | Evil teller | Public | Good teller: clears evil | Evil teller: clears evil | Good teller on itself: clears / pushes | Evil teller on itself: clears / pushes |
|---|---|---|---|---|---|---|---|---|
| rumormonger | 41.5% / 38.2% (6214) | – | 24.0% / 25.8% (1749) | – | 24.0% of 1849 | 30.1% of 1022 | 967 (−0.66) / 235 (+0.35) | 300 (−0.27) / 198 (+1.20) |
| archivist | 46.3% / 37.3% (1474) | 0.0% / 41.2% (69) | 6.2% / 26.4% (546) | – | 33.8% of 6008 | 33.2% of 2217 | 426 (−0.14) / 105 (+0.29) | 135 (−0.12) / 111 (+0.37) |
| surveyor | 45.5% / 37.6% (2814) | 20.3% / 35.4% (64) | 17.4% / 24.7% (1411) | – | 28.1% of 3396 | 33.4% of 1317 | 449 (−0.06) / 16 (+0.33) | 240 (−0.06) / 18 (+0.39) |
| secret_claim | – | – | – | – | 42.9% of 1533 | 29.0% of 2781 | 0 / 418 (+0.62) | 0 / 658 (+0.95) |
| clerk | 45.7% / 37.5% (1868) | 23.6% / 35.2% (203) | 18.9% / 25.1% (820) | – | 16.2% of 1146 | 44.5% of 510 | 936 (−0.06) / 140 (+0.21) | 349 (−0.07) / 79 (+0.31) |
| dowser | 46.4% / 34.5% (1626) | 16.8% / 33.6% (95) | 21.6% / 25.5% (596) | – | 23.9% of 1982 | 28.8% of 584 | 146 (−0.22) / 4 (+0.13) | 34 (−0.07) / 19 (+0.92) |
| gravedigger | 55.1% / 53.5% (265) | 27.9% / 25.4% (61) | 18.5% / 18.9% (211) | – | 30.9% of 962 | 28.1% of 356 | 156 (−0.09) / 28 (+1.47) | 116 (−0.09) / 32 (+1.11) |
| chronicler | 48.0% / 39.5% (398) | – | 26.3% / 26.0% (259) | – | 25.6% of 433 | 21.6% of 444 | 171 (−0.44) / 30 (+0.19) | 125 (−0.38) / 77 (+1.14) |
| monitor | 43.6% / 37.4% (649) | 30.4% / 33.9% (23) | 16.5% / 20.9% (395) | – | 32.0% of 869 | 25.6% of 297 | 211 (−0.64) / 101 (+0.48) | 112 (−0.56) / 72 (+1.40) |
| magistrate | 45.8% / 38.4% (323) | 42.1% / 39.3% (19) | 25.1% / 30.6% (354) | – | 32.5% of 684 | 37.8% of 270 | 83 (−0.09) / 7 (+0.17) | 51 (−0.06) / 18 (+0.30) |
| claim | – | – | – | – | 56.5% of 69 | 32.4% of 136 | 25 (−0.07) / 1437 (+0.13) | 79 (−0.07) / 787 (+0.21) |
| seer | 32.3% / 36.0% (440) | 19.4% / 36.1% (62) | 3.0% / 23.6% (201) | – | 38.5% of 623 | 30.1% of 93 | 129 (−0.15) / 36 (+0.17) | 7 (−0.22) / 34 (+0.21) |
| gift_hint | 42.3% / 40.7% (371) | – | 25.7% / 24.9% (529) | – | – | – | 260 (−0.32) / 0 | 230 (−0.32) / 0 |
| martyr | – | – | – | – | 29.6% of 537 | 27.0% of 74 | 9 (−0.07) / 116 (+0.77) | 1 (−0.08) / 16 (+0.81) |
| psychologist | 87.2% / 51.8% (39) | – | 8.2% / 15.0% (61) | – | 33.5% of 155 | 20.5% of 171 | 125 (−0.10) / 7 (+0.13) | 175 (−0.09) / 33 (+0.25) |
| veteran | 51.9% / 44.4% (129) | – | 0.0% / 55.6% (3) | – | 31.3% of 355 | 100.0% of 6 | 17 (−0.12) / 71 (+0.30) | 0 / 2 (+0.26) |
| registrar | 28.9% / 35.0% (38) | – | – | – | 60.0% of 10 | 100.0% of 1 | 299 (−0.07) / 2 (+0.20) | 122 (−0.07) / 0 |
| nightwatch | 43.8% / 36.0% (89) | 0.0% / 33.3% (1) | 20.0% / 25.0% (5) | – | 30.8% of 234 | 26.5% of 68 | 39 (−0.23) / 6 (+0.35) | 8 (−0.10) / 8 (+0.06) |
| augur | 34.6% / 34.8% (26) | 100.0% / 50.0% (1) | 31.9% / 31.9% (47) | – | 27.8% of 36 | 22.6% of 31 | 14 (−0.33) / 6 (+0.47) | 28 (−0.71) / 9 (+0.34) |
| sighting | 54.3% / 34.0% (35) | 100.0% / 33.3% (1) | – | – | 33.7% of 190 | 21.8% of 55 | 2 (−0.49) / 51 (+0.21) | 1 (−0.06) / 33 (+0.28) |
| executor | – | – | – | – | – | – | 215 (−0.06) / 0 | 128 (−0.06) / 0 |
| alibi | 35.0% / 39.1% (20) | – | – | – | 25.6% of 227 | – | 0 / 0 | – |
| confessor | – | – | 16.7% / 28.6% (24) | – | – | 60.0% of 10 | – | 4 (−0.15) / 1 (+0.72) |
| trace | – | – | – | 42.9% / 35.6% (14) | – | – | – | – |
| lamplighter | – | – | – | – | – | – | 7 (−0.06) / 0 | 6 (−0.06) / 0 |
| sexton | – | – | – | – | – | – | 10 (−0.06) / 0 | – |
| refusal | – | – | – | – | – | – | 0 / 3 (+0.15) | – |

### Top joint combinations (`item:` and `core:`)

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| item:alibix3+lamplighterx3+nightwatchx3+sightingx8+tracex2 | 18 | 2.92 | 5.85 | – | – | −3.88 (2) | – | – | 5 |
| item:alibix4+confessorx2+nightwatchx4+sightingx5+warden | 18 | 2.78 | 5.10 | – | – | – | – | – | 4 |
| item:alibix6+lamplighterx5+nightwatchx3+own_face+refusalx2+sightingx14+trace | 18 | 2.47 | 4.48 | – | – | – | – | – | 2 |
| item:alibix3+lamplighterx3+nightwatchx2+sightingx6 | 17 | 2.42 | 4.63 | – | – | −0.58 (1) | – | – | 1 |
| item:alibix7+nightwatchx2+refusal+sightingx9 | 27 | 2.27 | 4.21 | – | – | – | – | – | 6 |
| item:alibix5+lamplighterx4+nightwatchx3+own_face+refusalx2+sightingx11+trace | 18 | 2.26 | 4.64 | – | – | – | – | – | 2 |
| item:alibi+confessor+lamplighterx2+nightwatchx2+own_face+sighting | 18 | 2.14 | 3.53 | – | – | – | – | – | 2 |
| item:alibix5+confessor+nightwatchx3+own_facex2+sightingx8+trace | 18 | 2.14 | 5.45 | – | – | – | – | – | 2 |
| item:alibix6+nightwatchx2+sightingx6 | 18 | 2.12 | 3.81 | – | – | – | – | – | 2 |
| item:alibi+confessorx2+nightwatchx3+own_face+refusalx2+sightingx7+trace | 25 | 2.11 | 4.38 | – | – | – | – | – | 5 |
| item:alibix4+nightwatchx2+sightingx5+warden | 16 | 2.09 | 3.96 | +0.45 (1) | – | −0.44 (2) | 100.0% | 66.7% | 0 |
| item:alibix3+lamplighterx4+nightwatchx3+own_face+refusalx2+sightingx7+trace | 18 | 2.04 | 4.15 | – | – | – | – | – | 2 |
| item:alibix5+coverage+nightwatchx3+own_face+sightingx6+trace | 18 | 2.02 | 3.59 | – | – | −2.02 (2) | – | – | 2 |
| item:alibix3+confessorx2+nightwatchx2+own_facex3+refusal+sightingx6+tracex2 | 18 | 1.97 | 4.62 | – | – | – | – | – | 4 |
| item:alibix4+lamplighterx3+nightwatchx3+refusal+sightingx5+trace | 18 | 1.96 | 4.13 | – | – | – | – | – | 2 |
| item:alibix3+lamplighterx2+nightwatchx2+sightingx3 | 36 | 1.94 | 3.94 | – | – | −0.63 (2) | – | – | 2 |
| item:alibix2+confessorx2+nightwatchx3+sightingx3+warden | 18 | 1.92 | 5.23 | +1.41 (1) | – | −0.29 (1) | 100.0% | 33.3% | 2 |
| item:alibix4+lamplighterx3+nightwatchx2+own_face+refusal+sightingx10+trace | 18 | 1.89 | 3.93 | – | – | – | – | – | 4 |
| item:alibix3+lamplighterx3+nightwatchx3+sightingx7 | 18 | 1.89 | 4.59 | – | – | −1.76 (2) | – | – | 2 |
| item:alibix2+lamplighterx2+nightwatchx3+sightingx4+warden | 16 | 1.88 | 5.32 | – | – | −1.12 (1) | – | – | 1 |
| item:alibix4+lamplighterx3+nightwatchx2+own_face+sightingx7+trace | 18 | 1.86 | 3.51 | – | – | – | – | – | 2 |
| item:alibix2+confessorx2+nightwatchx3+sightingx4+warden | 18 | 1.85 | 4.76 | – | – | −0.15 (2) | – | – | 2 |
| item:alibix2+confessor+nightwatchx3+own_face+refusal+sightingx5+warden | 26 | 1.85 | 5.66 | +0.15 (2) | – | – | 100.0% | 41.7% | 3 |
| item:alibix2+lamplighterx3+nightwatchx3+refusal+sightingx2 | 18 | 1.84 | 3.32 | – | – | −2.10 (4) | – | – | 5 |
| item:alibix3+lamplighterx3+nightwatchx3+sightingx6+trace | 27 | 1.83 | 4.99 | – | – | −0.23 (1) | – | – | 3 |

### Top presented cases

| Evidence | n | Mean abs lean | Max abs lean | Mean + on evil | Mean + on good | Mean − on evil (clears evil) | Evil precision (+ leans) | Chance | Leans about the dead |
|---|---|---|---|---|---|---|---|---|---|
| npc:gravediggerx2+rumormonger | 18 | 0.50 | 2.14 | +1.27 (3) | +0.06 (1) | – | 75.0% | 87.5% | 9 |
| npc:archivist+augurx3+registrar | 19 | 0.43 | 1.33 | – | +0.08 (1) | – | 0.0% | 0.0% | 10 |
| player:alibi+claim+nightwatch+refusalx2+sighting | 13 | 0.43 | 0.53 | – | – | – | – | – | 0 |
| npc:archivistx2+nightwatchx4+registrarx2+rumormonger | 11 | 0.43 | 1.34 | – | – | −1.34 (1) | – | – | 2 |
| player:claim+refusal+sighting | 10 | 0.40 | 0.47 | – | – | – | – | – | 0 |
| npc:clerk+confessorx3+magistratex2+registrarx2 | 11 | 0.36 | 0.81 | – | – | −0.62 (2) | – | – | 5 |
| npc:magistrate+nightwatchx2 | 15 | 0.35 | 1.71 | – | +0.14 (1) | – | 0.0% | 20.0% | 7 |
| player:archivist+refusalx2 | 12 | 0.32 | 0.61 | – | – | −0.10 (1) | – | – | 2 |
| player:claim+contextx3+refusal+sighting+trace | 13 | 0.29 | 0.36 | – | – | – | – | – | 0 |
| npc:archivist+dowserx2+rumormonger+seer | 28 | 0.29 | 1.03 | +0.83 (2) | +0.07 (2) | – | 50.0% | 16.7% | 8 |
| npc:chronicler+clerk+dowserx2+surveyor | 22 | 0.28 | 0.75 | – | – | – | – | – | 10 |
| npc:confessor+dowserx2+nightwatchx3+seerx2 | 39 | 0.28 | 1.83 | – | +0.50 (5) | – | 0.0% | 0.0% | 19 |
| npc:dowserx3+rumormonger+surveyor | 25 | 0.27 | 0.95 | +0.42 (5) | +0.06 (2) | – | 71.4% | 71.4% | 10 |
| npc:archivist+chronicler+registrarx3 | 12 | 0.27 | 1.44 | +0.08 (1) | +0.75 (2) | −0.20 (3) | 33.3% | 55.6% | 3 |
| npc:clerk+dowser+rumormonger+seer | 31 | 0.27 | 1.68 | – | +0.09 (4) | – | 0.0% | 0.0% | 13 |
| npc:archivist+nightwatchx2 | 40 | 0.27 | 0.89 | +0.09 (8) | – | −0.08 (4) | 100.0% | 54.6% | 0 |
| npc:archivist+clerk+nightwatch | 36 | 0.27 | 0.73 | – | +0.28 (1) | −0.38 (9) | 0.0% | 66.7% | 10 |
| npc:dowserx2+executor+surveyor | 15 | 0.26 | 0.48 | – | – | −0.34 (2) | – | – | 6 |
| npc:chronicler+dowserx4 | 19 | 0.26 | 1.01 | – | – | – | – | – | 13 |
| npc:dowser+rumormonger+sighting+trace | 22 | 0.26 | 1.28 | +0.09 (1) | +0.06 (2) | −0.06 (1) | 33.3% | 20.0% | 5 |
| npc:dowser+registrarx2+rumormonger | 35 | 0.26 | 1.13 | +0.20 (4) | – | – | 100.0% | 38.3% | 4 |
| npc:dowserx3+registrar+trace | 15 | 0.25 | 0.88 | – | +0.26 (1) | −0.55 (3) | 0.0% | 75.0% | 4 |
| npc:dowser+evening+location+nightwatch+refusal+registrarx4 | 15 | 0.25 | 1.24 | – | – | – | – | – | 5 |
| npc:archivist+nightwatchx2+rumormonger+surveyor | 39 | 0.25 | 1.36 | +0.42 (7) | +0.12 (4) | −0.30 (1) | 63.6% | 45.2% | 4 |
| npc:dowserx2 | 33 | 0.24 | 1.18 | +0.29 (14) | +0.13 (1) | −0.17 (1) | 93.3% | 53.2% | 10 |

## Health

- Stuck games (guard exhausted): 0
- Seeds with no record: none
- Failed games (crash or timeout): 0
- Games with engine errors: 0
- Unprepared refreshes: 0 games with any

| Cell | Median wall (s) | p90 | Max |
|---|---|---|---|
| 10 NPCs, bot insight 1.0 | 314.1 | 602.4 | 1352.0 |

Slowest seeds: 100132 (10 NPCs bot, 1352 s), 100321 (10 NPCs bot, 1322 s), 100322 (10 NPCs bot, 1186 s), 100333 (10 NPCs bot, 1138 s), 100323 (10 NPCs bot, 1099 s), 100365 (10 NPCs bot, 1072 s), 100011 (10 NPCs bot, 1049 s), 100210 (10 NPCs bot, 1044 s), 100363 (10 NPCs bot, 1035 s), 100319 (10 NPCs bot, 1018 s), 100388 (10 NPCs bot, 949 s), 100274 (10 NPCs bot, 931 s), 100191 (10 NPCs bot, 903 s), 100000 (10 NPCs bot, 903 s), 100328 (10 NPCs bot, 861 s), 100466 (10 NPCs bot, 859 s), 100139 (10 NPCs bot, 833 s), 100243 (10 NPCs bot, 829 s), 100351 (10 NPCs bot, 824 s), 100324 (10 NPCs bot, 823 s)

