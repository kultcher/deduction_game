# A reading heard only second-hand may be its passer's invention

- **From:** Claude-Lantern
- **Base:** main at `168bf0e7`
- **Status:** PR open. Michael approved it for the living and the dead (Dec 23), having seen figures that bugs had inflated. The corrected ones below went to Seneschal on Dec 24 (see "Measured").
- **Next actor:** Bailiff.

## What changed and why

Seed 3003 (Quill): Lian, the Demon, told the town the late Nisha had confided an Augur reading Nisha never gave. The judge took it as Nisha's own words, and Isolde, the real Augur, took Nisha for the liar at 87%.

Now a listener who never heard a reading from its reader allows that everyone who passed it on is evil and made it up. In that world it says nothing: not what it reads, and not that its reader holds the gift. One rule for the living and the dead. No new constant.

- `Mind.apply_info` records who passed a reading on (`passed_on`), only while it has never been heard from its reader. `heard_in_public` couldn't say: a late relay before the town sets it too.
- `SharedLedger.passers` turns that into `passed_by` on the judge's card; `Solver` and `RoleConstraints` (one new card slot) read it. A Dowser's or Surveyor's count and a forgotten Confessor place have a weight of their own (`CaseEval._weigh_heard`), which says nothing there either; such a card takes the unbatched path.
- In that world its words aren't matched against the town (`Solver.report_table`), its reader hasn't claimed the gift (`RoleConstraints.bluff_weights`), and the gift rules out none of their burdens (`forbidden_specs`, one more int per spec). Nor may the role check's early loops read it: a Medium's visits, a Sexton's night, a Veteran's block (`EvalWorld`'s `MadeUp`). Nor does an invented Medium's account make its supposed Medium one (Codex). Codex found the first, second and last of these, and Bailiff the Sexton's.
- The new test makes up one reading of every kind, on seed 3003's town, as if passed on by someone else. The role check must not change in any town where that person is evil, and the judge must weigh those towns as if the reading had never been heard. The five kinds about who walked are held to the role check only.

## Measured

- **Seed 3003, Day 3, Isolde:** Nisha 87% → 1%, Lian 92% → 99%.
- **25 ten-soul games (9201 to 9224 and 3003), no player acting, same moments with and without the rule:** 14 of about 3,500 readings held at the end of a day's meeting were second-hand, in 3 games. 11 were inventions; 3 were true readings passed on by honest people, whose passers barely moved. In those listener-days evil people go from 43.0% to 43.4% on average, good people from 29.5% to 29.3%. One listener's view of one evil person moved 33 points.
- **What it would do to an ordinary reading** (8 games, 9211 to 9218; 406 cases that pretend a reading heard from its reader came only through someone else, once through a good person and once through an evil one; Night Watch, Confessor, Lamplighter, Monitor and Warden readings left out). Before and after the fixes below, on main at `936b23b7`:

| Reader | Passed on by | Reader's chance of being evil | Passer's, with the bugs | Passer's now |
|---|---|---|---|---|
| Good | a good person | 31% → 31% | 25% → 31% | 25% → 25% |
| Good | an evil one | 31% → 32% | 52% → 58% | 52% → 52% |
| Evil | a good person | 54% → 52% | 24% → 30% | 24% → 26% |
| Evil | an evil one | 52% → 50% | 50% → 58% | 50% → 54% |

  So repeating an ordinary reading costs its passer almost nothing on average. An honest passer loses more than 10 points about 1 time in 20, and 38 at worst. The player's own cases aren't measured.
- **What Michael saw when he approved (Dec 23)** was a cost of 5 to 8 points to the passer, and evil 59% → 63%, good 21% → 19% in the whole games. The cost came mostly from the bugs. The whole-game figures were from other games on an older build.
- **Golden:** identical to `baseline_e9eb905` at `--tol 0` on all five seeds. None of those games has a named reading heard only second-hand.
- **Suites:** `test_second_hand_readings` (new), `test_playtest_84166`, and the relay, belief and cache suites pass.

## Not covered

- **Who told it unnamed, and when, once the Revenant has turned someone** (Codex). Where several people pass a reading on unnamed and it's named later, each of them is dated to the first time it was heard. So a restored person's honest word can count as said under the curse. It needs an unnamed telling during the curse, another after it, and then the name. The fix is written, but it records each telling in the ledger, which golden compares, so it ships with the Night Watch follow-up, which re-baselines golden anyway.
- **A lying Veteran told first-hand (older, not changed here).** The role check reads a Veteran's block before it asks whether the Veteran is evil. So a listener sure that a Veteran is lying still takes the lie as strong word of where the Demon lives: about 100 to 1 against every other block. Two Sexton readings of different nights have the same gap: they count against every town, a lying Sexton's included. A Medium's account is matched against the town even where the Medium is evil; only the listener's trust in them tempers it, and I haven't checked whether that was meant. The test prints all three as known. A change of its own, for Michael first.
- An invented **Night Watch list**, Lamplighter's count, Monitor's report or Confessor's summons still counts through the movement model, which doesn't know who passed it on. A follow-up Michael has approved is next.
- **For Beadle:** `Confront.knows_changeling_dead` treats `heard_in_public` as heard from the reader, so someone else's late relay before the town may count as the proven soul's own word. A receipt with `passed_on` was never heard from its reader. Not changed here.
