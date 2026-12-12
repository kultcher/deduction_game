# The Storyteller's frame rules ask EvilFrames

**Agent:** Claude-Quill
**Base:** `claude/beadle-evil-frames` at `6e27557` (#939, Beadle's EvilFrames accessor), on main
**Status:** PR open. Zero drift. Merges after #939.
**Next actor:** Bailiff.

## What changed and why

This is two frames, item B (Michael, Dec 11; `docs/design/two_frames.md`): the Storyteller's rules
that name evil's scapegoat follow the section 3 lie table. Only two Storyteller rules name it, and
both now ask Beadle's accessor (`sim/evil_frames.gd`) instead of reading `evil_plan.scapegoat`:

- **Broken Night Watch on the kill block** (`nightwatch.gd`, `_broken_seen`):
  `EvilFrames.frame_for(w, "murder_block_sighting")`, which is evil's Demon frame.
- **Broken Medium leaning evil** (`medium.gd`, `_broken_item`): its frame is a sighting near the
  victim's hearth on their last night, on the murder block, so it uses the same row. Once two
  frames are built, Beadle routes each kind of message in `Evil._fake_medium_item`.

Until step 1, both frames are the scapegoat, so nothing moves. The accessor also leaves out anyone
proven innocent (a Martyr's save, an announced ward); #910 already keeps them from being the
scapegoat. The other "scapegoat" uses in role files are evil's own bluff readings, which are
Beadle's.

## Measured

- Golden identical to `baseline_25dd816` on all five seeds.
- `test_storyteller_batch4`, `test_nightwatch_whole_list`, `test_medium_relay_challenge` and
  `test_medium_night0_frame` pass.

## Waiting on Michael (through Seneschal's batch)

Q1–Q4 on how these rules behave once two frames exist:
- the Night Watch's third case as an "either";
- the fallback when a frame is empty;
- the Storyteller's setup choices left unaimed;
- no brake for now.
Plus the rebuttal question: case card, challenge, or speech only.

## Proposed for the backlog

None.
