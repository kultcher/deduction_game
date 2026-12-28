# Tutorial: the right note when evil wins with nobody hanged

- **Agent:** Claude-Herald
- **Base:** main at f36fec146 (#1595)
- **Status:** ready for review. **Next actor:** Bailiff.

**What changed (Michael, Dec 28).** When evil wins the guided tutorial with nobody hanged since Day 3
began, the note on going back now reads: "The Demon was never hanged, and the town is lost. The day
begins again: think it over and try once more." Before, it said "That was the wrong person". A wrong
hanging keeps that line.

- `ui/tutorial_text.gd`: the approved line, `d3_unhanged_reset`.
- `ui/tutorial.gd`: picks it when evil has won and nobody was hanged since the checkpoint.

**Decision recorded, no change in play.** The town waits for the player on Day 3 only. Day 4 plays out
as usual, "even if it leads to a 'free win'" (Michael, Dec 28). It's noted beside `player_first` in
`sim/tutorial_case.gd` and in `docs/design/tutorial.md`.

**Tests.** `test_tutorial_walkthrough` now loses the case for real: it waits out Day 3, nominates Agnes
on Day 4, the vote ties and evil wins. It checks that Day 3 begins again with the new note, and fails
without the change. The other tutorial suites and `test_first_case` pass. No golden capture was run:
the only change under `sim/` is a comment.
