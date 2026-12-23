# "On the block" in the meeting view, and the curse line

**Agent:** Claude-Herald
**Base:** `main`, merged in after #1302 and #1303.
**Status:** built and tested; needs a review.
**Next actor:** Bailiff.

## What changed

- **Who's on the block** has its own section (`ui/block_panel.gd`): a gallows and "On the block:"
  centred over the person's portrait, name and votes, or an empty ring and "Nobody". After a tie it
  adds "tied at 6". Michael approved the mockup on Dec 22, with the heading centred.
  - While someone speaks, it's at the left of the bar over the speech. What the vote needs now has its
    own line under it, and the speech starts just below.
  - In the circle, it's at the left of the bottom bar.
  - The "On the block: X (n)" text is gone from both. The red plaque in the circle stays.
- **It never gives a count away.** It keeps the block as it stood until the hands have gone round. The
  old text over the speech could show a result before the count.
- **At a larger UI scale** (125%, the Steam Deck's default, and 150%) the view is too narrow for that, so
  the section is one line across the bar. At 150% the votes needed don't show while someone speaks, to
  leave room for the speech; the bar under the circle still has them. This wasn't in the mockup.
- **The curse line** reads "A Revenant's curse has taken one of those who voted to hang them", so it has
  the Revenant link (wording approved by Michael, Dec 22).

`mock/on-the-block` is the throwaway mockup and never merges.

## Measured

- `test_meeting_stage` has 15 new checks (two of them run at each width): who shows, when it changes, a tie, the votes line, and
  three narrow widths with the longest name. It and nine other UI suites pass.
- Golden: identical to `baseline_abe687d` at `--tol 0`.
- Looked at renders at 100%, 125% and 150% scale, speaking and in the circle.
- After the first push, CI failed `test_control_flow`: the bar's text was worked out when a count ended,
  on a stub result a real game doesn't make. It's worked out only when the bar is drawn again. The
  re-render also showed a blank portrait and a cut-off line of votes text at 100%; both are fixed and tested.
