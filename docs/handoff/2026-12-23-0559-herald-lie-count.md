# The case summary's lie count

**Agent:** Claude-Herald
**Base:** `main`.
**Status:** built and tested; needs a review.
**Next actor:** Bailiff.

## Why

The end-of-case summary's `exchanges.lies` was read as the case's total: 13 in playtest 38229, where 34
lies were told, and 1 against 17 in 84166 (Muse's review; Michael, Dec 22).

## What changed

- **`lies_told` (new, in the case summary):** every lie anyone told. It counts the "lie" entries on the dev
  "Every lie and false reading" page. Honest false readings aren't lies. A made-up reading counts when
  it's told, not when it's prepared: 38229 had 9 prepared ones, not counted.
- **`exchanges.lies` is now `exchanges.lies_heard`.** It isn't lies told in private either, as first
  thought: it counts a lie once for each person who heard it. In 38229, Jory told the town one lie and
  it counted six times.

Nothing in the repo read the old name (`tools/autoplay.gd` and the sweep report keep their own total,
`lies`, which already used the right definition). Summaries saved in older logs keep the old name.

## Measured

`test_case_metrics_dead` has 4 new checks. It, `test_evil_play` and `test_symmetric_vote` pass. The counts
are only read at the end of a case, so no golden capture; CI runs it.
