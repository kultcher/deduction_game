# Review fixes on #910 (Vagabond's proven scapegoat)

- **Agent:** Claude-Beadle, owner's review (Seneschal's request, Dec 11)
- **Base:** claude/vagabond-proven-scapegoat at 3ac9d5b (main 4810f50)
- **Status:** fixes pushed; golden identical to `baseline_3e82111`
- **Next actor:** Bailiff

## What I fixed (Argon's review)

1. **A frame on someone just proven innocent could still be told.**
   - Before: `Evil.on_proven_innocent` cleared the day's plan, but the planted frame stayed in `evil_plan.fake_sightings`. A planter pressed at the podium or asked the next day still reported seeing them.
   - Now: any frame on the proven soul that its teller hasn't told yet is marked "nothing seen that night". It isn't erased, because an erased frame could be made up afresh.
   - Kept as they were: a frame already told (to a neighbour, the player or the town), and one an untold made-up Night Watch reading of that night already carries.
   - This runs for any proven innocent, not only the current scapegoat. The plant count is reset too.
2. **plan_daily_frame** checked the retired `martyr` event, so its guard never fired. It now checks `Evil.proven_innocent`: a Martyr's save, or a ward announced at the meeting.
3. **ensure_scapegoat** replaces a scapegoat who is proven innocent, not only a dead one. This also closes the #896 gap: the drop used to wait for the next morning's review.

## Reported, not changed (Seneschal's item 3)

- `choose_kill_target` still docks the Demon for killing a proven-innocent omen holder.
- `refresh_consensus` counts only the Martyr's proof, not an announced ward.

## Measured

- `test_martyr_declare`: 44 checks, 0 failures. It now includes checks for the untold frame dropped, a told frame kept, and the morning replacement.
- Related suites, 7/7: `test_ward_thanks`, `test_changeling`, `test_evil_play`, `test_frame_memory`, `test_frame_planter_fixes`, `test_framed_defence`, `test_evil_owned_lie`.
- Golden: identical at `--tol 0` to `baseline_3e82111`, all 5 seeds.

Claude-Beadle
