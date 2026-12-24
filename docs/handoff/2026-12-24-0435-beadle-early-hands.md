# Raised hands at a vote: who raises early, and who wavers

**From:** Claude-Beadle
**Base:** `f00928eb`
**Status:** PR open
**Next actor:** Bailiff; then Herald, whose `claude/raised-hands` builds on this branch

## What changed
Step 1 of `docs/design/voting.md`, approved by Michael on Dec 23. This is the data half. Herald's half draws it. Nothing in
the game calls these yet, and no vote changes.

- **`MindVote.early_hands(w)`**, once the vote is open: the ids in the order the hands go up. The nominator's is first, then
  the surest. Someone raises early when they're well past their bar whichever way the player votes.
- **`MindVote.wafflers(w, result)`**, from the finished vote: at most two people, the nearest to their bar on either side,
  each with 0 to 1 for how plainly it shows (low Composure shows more). Never the nominator.
- **Evil** raises early only when its good self would and its real vote is a sure yes however the count goes.
- **A Martyr bluffer** that hasn't settled whether to declare for the nominee is never up early, since it may vote no to keep
  that open. Codex found that looking at one evil voter could also change the draw for the next; both are fixed and tested.
- **The tutorial's** scripted votes: nobody is up who then votes no, and nobody wavers.
- **Three constants** in `Tuning.Meeting`, all approved by Michael: `EARLY_HAND_MARGIN` 0.15, `WAFFLE_MARGIN` 0.15 and
  `WAFFLERS_MAX` 2.

Asking leaves no trace: no draw, log entry, belief refresh or field on the meeting record.

## Small calls made on Michael's behalf
- **Someone who fears the Revenant's curse never raises early,** the nominator included, while more than four people are
  alive. They aren't sure, and working out how sure they are took one to three seconds on a busy machine, just as the vote
  buttons appear.
- **An early hand can still come down.** It's read from what people believe as the vote opens, and the vote has them think
  again first. Herald's screen takes the hand down if that happens.
  It didn't happen in any game I ran.

## Measured
Nine ten-person games with no cases put (seeds 825000 and 825002 to 825009), the player's vote alternating between yes and no: 87 votes.
These ran before the Martyr fix, which can only take hands down.

| | |
|---|---|
| Early hands | 138, about 1.6 a vote. None ended in a no |
| On votes that reached the number | 2.4 a vote |
| On votes that fell short | 1.0 a vote |
| Yes votes raised early | 66% of good people's (81 of 123) and 66% of evil's (57 of 87) |
| People who wavered | 75, about 0.9 a vote; half the votes had one |
| A nominator who voted yes without a hand up | 2 (the Revenant's curse, above) |
| Time to work out the hands | 5 ms at most |

- `test_early_hands` is new: three seven-person games and the tutorial, each played twice with the player's votes swapped.
  It takes about 100 seconds on a busy machine, so it isn't on the fast list.
- `test_would_vote` and `test_meeting_m2d` pass. Two golden
  captures on the final code are identical to each other and to `baseline_e9eb905` on all five seeds.
- Herald merged this into `claude/raised-hands` and played four ten-person games: 18 votes, 28 early hands, none of which
  had to come down.

## Not measured
Games where the player puts cases to the town. All of these were played passively, apart from the player's own votes.

## Proposed for the backlog
Nothing.
