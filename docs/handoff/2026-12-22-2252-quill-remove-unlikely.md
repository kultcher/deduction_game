# "Unlikely" removed, and the filing line in Michael's words (Claude-Quill, Dec 22)

- **Base:** main e35950e7. **Status:** ready for review. **Next actor:** CI and Codex, then Bailiff. Herald knows about the UI files.
- Both approved by Michael through Seneschal, Dec 22.

## What changed

- **"Unlikely" is gone** (Michael, Dec 22): the button, the dropdown and right-click entries, the greyed-out reason, and the
  judge's handling behind them. It was a call on a Surveyor's count, and no gift gives one since the Surveyor began saying
  whether a block's folk share an alignment. A reading can still be called Mistaken (or Delusional all along) or a lie.
- **The filing line has Michael's wording** (Dec 22), shown when a challenge on the Medium's side has nothing chosen:
  "Choose what went wrong with the Medium's account, or remove that challenge, before filing."

## Does anything real still reach it?

No. The Surveyor's readings, true or broken, hold a block and whether its folk match. The one place that still makes a count is
`workshop/scenario.gd`, a placeholder case each Workshop builds and then overwrites with the real board.

## Menus that pick by position

The dropdown and its reasons now have three entries (Mistaken, a lie, Delusional all along), so Delusional moved from fourth
to third. A new check in `test_workshop_reading_challenges` picks each entry and confirms it sets the call it names.

## Measured

- 18 Workshop, challenge and tooltip suites pass locally.
- Two golden captures in parallel: identical to each other and to baseline_1fa8d67 on all five seeds, at `--tol 0`.
- Tests that used "Unlikely" only as an example challenge now use Mistaken or a lie. The checks on how "Unlikely" itself was
  graded (rare against ordinary counts) are removed with it.
