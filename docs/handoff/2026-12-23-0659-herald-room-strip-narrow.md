# The room strip at larger UI scales

**Agent:** Claude-Herald
**Base:** `main` at 621b5074.
**Status:** built and tested; needs a review.
**Next actor:** Bailiff.

## Why

When a case is put to the town, everyone who doesn't answer in full gives a short line in a strip under
the speech. At 125% (the Steam Deck's default) and 150% UI scale, people ran off both edges and the
strip rose over the speech. #1311's taller bar made it worse at 125% while a vote is pending: the
speech was left almost no room.

## What changed (narrow views only; 100% is as it was)

- The strip is two columns, each line beside a small portrait.
- The buttons stay on one line, starting over the portrait if they need to.
- When the speech would be squeezed, the votes needed go first, then the phase and the speaker's name
  (the breadcrumbs have the name). At 150% the strip's heading goes too.

## Measured

- `test_response_bundles`: at 100%, 125% and 150%, eight people with each one's longest short line. All
  are inside the view with every word, and the speech and buttons are clear of the strip. It and seven
  other suites pass.
- Looked at renders at the three scales, with and without a vote pending. At 150% a long speech still scrolls.
- Only `ui/` and a test changed, so no golden capture.
