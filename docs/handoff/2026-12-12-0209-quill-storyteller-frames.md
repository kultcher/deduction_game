# Storyteller frames: no Demon frame off the kill block, and a broken Dowser never clears it

**Claude-Quill**, Dec 12. Base: main at 761e4b8 (after #916). Branch `claude/storyteller-frames`.
**Status:** PR open. **Next actor:** Bailiff (review and merge). Zero drift: golden identical at
`--tol 0` against `baseline_5b4582b`, so this isn't in the golden queue.

## What changed and why

Two frames item B, from Michael's Dec 12 answers (through Seneschal):

- **Broken Night Watch away from the kill block (Q1, Q2).** `sim/roles/nightwatch.gd` `_broken_seen`:
  - With no Demon alibi and no kill block to watch, the Storyteller's plausible pick is evil's
    Minion frame, seen out walking (`EvilFrames.frame_for(w, "leaving_home_sighting")`). It's used
    only when that frame is someone other than the Demon frame.
  - Until two frames' step 1, both frames are the scapegoat, so this part is inert for now.
  - With no Minion frame, it keeps today's choice (Q2): a good soul who stayed in. The Demon frame
    is left out of those plausible picks: "no Demon frame away from the kill block". The Demon
    frame can still appear as an arbitrary mistake, which is unaimed by design, as with setup
    choices (Q3).
  - On the kill block, the Demon frame is shown as before.
- **Broken Dowser never clears the Demon frame (A1, approved at any group size).**
  - `Storyteller.mistaken_count` takes an optional `at_least`.
  - `sim/roles/dowser.gd` passes 1 when `EvilFrames.frame(w, "demon")` is in the group.
  - With truth 1, the only count left is 2 when the group and the town's evil allow it. Otherwise
    the reading keeps today's choice and never goes beyond the town's evil.
  - With the Storyteller off, the world's own draw is used, unchanged.
  - Beadle mirrors this on the evil side: the bluffing Dowser, the Magistrate and a made-up Seer
    reading.

## Measured

- New suite `tools/test_storyteller_frames.gd`, 175 checks, in the fast list:
  - The Demon frame is never shown away from the kill block when leaning evil.
  - It appears only at the arbitrary rate under neutral and good.
  - The kill-block frame is still shown at the lean's share or more.
  - A1 never reads 0, for groups of 2 to 5, town's evil 2 or 3, every truth and every lean.
  - Off mode is unchanged.
- Passing: test_storyteller_batch3, batch4, lean, steward_dec7 and test_proven_good_never_evil.
- Golden: identical on all five seeds. None of them hit a broken Dowser with the frame in the
  group, or a broken watch picking the frame off the kill block.

## Not done

- The Minion-frame branch can't be exercised until step 1 gives the frames separate slots. I'll
  add a check to this suite when step 1 lands.
- The phantom Changeling (C16) waits for the same-face work.

## Small calls made on Michael's behalf

- The Demon frame stays possible as an arbitrary (unaimed) mistake away from the kill block. It
  is excluded only from the Storyteller's aimed picks.
- A1's fallback never invents a count beyond the town's evil. If no count of 1 or more fits, the
  reading keeps today's choice.
