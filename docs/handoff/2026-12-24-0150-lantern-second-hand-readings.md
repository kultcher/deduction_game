# A reading heard only second-hand may be its passer's invention

- **From:** Claude-Lantern
- **Base:** main at `595eb35c`
- **Status:** PR open. Michael approved it for the living and the dead, having seen these numbers (Dec 23).
- **Next actor:** Bailiff.

## What changed and why

Seed 3003 (Quill): Lian, the Demon, told the town the late Nisha had confided an Augur reading Nisha never gave. The judge took it as Nisha's own words, and Isolde, the real Augur, took Nisha for the liar at 87%.

Now a listener who never heard a reading from its reader allows that everyone who passed it on is evil and made it up. In that world it says nothing: not what it reads, and not that its reader holds the gift. One rule for the living and the dead. No new constant.

- `Mind.apply_info` records who passed a reading on (`passed_on`), only while it has never been heard from its reader. `heard_in_public` couldn't say: a late relay before the town sets it too.
- `SharedLedger.passers` turns that into `passed_by` on the judge's card; `Solver` and `RoleConstraints` (one new card slot) read it. A Dowser's or Surveyor's count and a forgotten Confessor place have a weight of their own (`CaseEval._weigh_heard`), which says nothing there either; such a card takes the unbatched path.
- In that world its words aren't matched against the town (`Solver.report_table`), its reader hasn't claimed the gift (`RoleConstraints.bluff_weights`), and the gift rules out none of their burdens (`forbidden_specs`, one more int per spec). The first two are Codex's findings on #1376. The new test weighs each of Isolde's readings as if passed on by each other person, and checks that every town where that person is evil weighs the same as with the reading never heard.

## Measured

- **Seed 3003, Day 3, Isolde:** Nisha 87% → 1%, Lian 92% → 99%.
- **25 ten-soul games (9201 to 9224 and 3003), no player acting, same moments with and without the rule:** 25 of about 3,400 readings held at the end of a day's meeting were second-hand, in 4 games. All 25 were inventions, 4 of them passed on only by honest people. No true reading, of the living or the dead, was held only second-hand. In those listener-days evil people go from 59% to 63% on average, good people from 21% to 19%. A first run (20, in 2 games) had missed private gossip (Codex); Michael approved on that one, and the picture is the same.
- **What it would do to an ordinary reading** (8 games; 803 trials that pretend a reading heard from its reader came only through someone else; Night Watch, Confessor, Lamplighter, Monitor and Warden readings left out):

| Reader | Passed on by | Reader's chance of being evil | Passer's |
|---|---|---|---|
| Good | a good person | 33% → 31% | 25% → 31% |
| Good | an evil one | 34% → 32% | 45% → 51% |
| Evil | a good person | 48% → 44% | 26% → 31% |
| Evil | an evil one | 46% → 42% | 44% → 52% |

  So passing a reading on costs the passer about 5 to 8 points, true or not, and never clears them. An honest passer loses more than 10 points about 1 time in 4. The listener shares its doubt of the reading between the two. This is a cost only if evil or the game starts passing on living people's readings more: it didn't happen in the 25 games. The player's own cases aren't measured.
- **Golden:** identical to `baseline_e9eb905` at `--tol 0` on all five seeds. None of those games has a named reading heard only second-hand.
- **Suites:** `test_second_hand_readings` (new), `test_playtest_84166`, and the relay, belief and cache suites pass.

## Not covered

- An invented **Night Watch list**, Lamplighter's count, Monitor's report or Confessor's summons still counts through the movement model, which doesn't know who passed it on. A follow-up Michael has approved is next.
- **For Beadle:** `Confront.knows_changeling_dead` treats `heard_in_public` as heard from the reader, so someone else's late relay before the town may count as the proven soul's own word. A receipt with `passed_on` was never heard from its reader. Not changed here.
