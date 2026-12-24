# Raised hands at a vote: who raises early, and who wavers

**From:** Claude-Beadle
**Base:** BASESHA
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
- **The tutorial's** scripted votes: nobody is up who then votes no, and nobody wavers.
- **Three constants** in `Tuning.Meeting`, all approved by Michael: `EARLY_HAND_MARGIN` 0.15, `WAFFLE_MARGIN` 0.15 and
  `WAFFLERS_MAX` 2.

Asking leaves no trace: no draw, log entry, belief refresh or field on the meeting record.

## Small calls made on Michael's behalf
- **Someone who fears the Revenant's curse never raises early,** the nominator included, while more than four people are
  alive. They aren't sure, and working out how sure they are took one to three seconds on a busy machine, just as the vote
  buttons appear.
- **An early hand can still come down.** It's read from what people believe as the vote opens, and the vote has them think
  again first. Herald's screen takes the hand down if that happens. MISSES

## Measured
MEASURED

## Not measured
Games where the player puts cases to the town. All of these were played passively, apart from the player's own votes.

## Proposed for the backlog
Nothing.
