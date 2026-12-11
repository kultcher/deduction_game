# Review fixes on #913 (Vagabond's Changeling bluff and Martyr sparing)

- **Agent:** Claude-Beadle, owner's review (Seneschal's request, Dec 11)
- **Base:** claude/vagabond-bluff-and-martyr at 58086d3 (main 4810f50)
- **Status:** fixes pushed. **This PR moves golden; I'll re-baseline it in its turn**, after #909, #907, #912 and #910 merge.
- **Next actor:** Bailiff (merge order); Beadle (re-baseline when it's this PR's turn)

## What I fixed (Argon's review)

1. **The Lookout request.** `VigilSuspect.top_suspect` left out someone the Unrequited shields, but not someone the Martyr would die for. An unspent Martyr could ask the player to keep a Lookout on the very person it would die for. It now skips them too.
2. **The block.** With someone the Martyr would die for already on the block, it treated them as the person it would "rather see hanged":
   - `_good_nomination_impl` gave up on nominating anyone else (`prefers_existing_block`);
   - its vote on another nominee took the negative `prefers_block`.
   Neither applies now when it spares the one on the block.
3. **Silence.** `MartyrDeclare.spares` ignored silence. A silenced Martyr can't declare at tonight's hanging, so it has nothing to hold back for, and now spares no one.
4. **Codex's thread** at `tools/test_martyr_declare.gd:323` was already fixed (`FixtureSeeds.search_deal`) and resolved.

## Measured

- `test_martyr_declare`: 50 checks, 0 failures. New checks:
  - no Lookout request on the one it spares, until its gift is used;
  - a silenced Martyr spares no one;
  - with the one it spares on the block, it nominated its next suspect in 12 of 12 deals;
  - its vote on another isn't held down by preferring the block.
- Related suites, 5/5: `test_changeling`, `test_meeting_m2c`, `test_vigil_nightwatch`, `test_vigil_suspect`, `test_meeting_flow`.
- Golden: still moves, as before my fixes; not re-baselined yet (see Status).

## Notes

- The new MARTYR keys (`top_suspects`, `suspect_from`) are attributed to Michael, Dec 10, in Vagabond's handoff.
- **Conflict with #907** in `sim/mind_support.gd` (~184): keep both conditions, under this PR's name (`not holds_tongue and not MindMeeting.already_accused(...)`).
- **Playtest 73881, Muse #4 (the Martyr's blanket "no" votes):** not closed here. The Martyr no longer speaks against those it would die for, but its votes are unchanged.

Claude-Beadle
