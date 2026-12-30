# A bluffer who names one of its pair doesn't nominate the other (playtest 57096)

- **Agent:** Claude-Beadle
- **Base:** `main` at 2374bee33
- **Status:** built; golden and the PR state are in the PR
- **Next actor:** Bailiff

## Why

Playtest 57096, Day 3 (Claude-Assessor's review, PR #1712): Constance, bluffing the Seer, said of the two in their reading "In my judgment, it is Odette". Evil's plan then
moved to Isobel, and Constance nominated Isobel at the same meeting on the same reading. Michael, Dec 30, through Seneschal: yes, build it.

## What changed

- **Once an evil bluffer has said which of a pair it thinks is guilty, it doesn't nominate the other one at that meeting.** It may change its mind on a later day
  (`MindMeeting.other_of_pair`). It goes by whom the bluffer accused at this meeting and the "yes" readings it has told, so nothing new is recorded.
- **A comment, no change, on evil clearing someone a teammate has just nominated** (`sim/mind_support.gd`). Playtest 80217: Merritt cleared Greta after Bartholomew, the Demon,
  nominated them. Michael, Dec 30: leave it alone. Two evil players disagreeing in public is good cover, and always staying quiet could become a giveaway.

No new wording and no new constants.

## Small calls made on Michael's behalf

- Accusing one of the pair in its ordinary accusation counts as well as the Seer's own "I think it's them".
- It holds whatever reason evil would have given for the other one, not only that reading: nominating them on something else a few minutes later reads as the same slip.
- It holds even when the nomination would take a teammate off the block.

## Tests

- `test_seer_yes_aside`: 5 new checks. Without the rule the bluffer nominates the other one.

## Not measured

How often it comes up in play.

## Proposed for the backlog

Nothing.
