# Three quick fixes from playtests 84166 and 38229

**Agent:** Claude-Herald
**Base:** `main` at e007299e.
**Status:** built and tested; needs a review.
**Next actor:** Bailiff.

Michael's requests, Dec 22, through Seneschal.

## What changed

1. **Case Board filters:** the Kinds menu no longer offers `scorched_sigil`. Its `ward` filter shows
   both a ward and a scorched sigil. A sigil's card keeps its own name and its place on the board
   (`CardModel.FILED_UNDER`).
2. **A Revenant's curse in the text log:** an empty line above and below, bold and bright red. Names
   and gifts in it keep their own colours and icons.
3. **Trace Solver:** opens tall enough to show Clear and Commit to Workshop without scrolling, and
   grows when a night's traces are added. It never goes past the board, and a size the player chose
   is kept.

## For Michael

The curse line has no Revenant link to keep, because it says "A curse has taken one of those who
voted…". The banner above it already names the Revenant's curse, so "A Revenant's curse has taken…"
would give nothing away and would add the link. That's his wording to change; it isn't in this PR.

## Measured

- New suite `test_playtest_dec22_ui` (11 checks, 9 s, on the fast list) and eight related suites pass.
- Looked at renders of the log line and of the Trace Solver with traces.
- No golden capture: only the filter table in `game/card_model.gd` changed outside `ui/`, and nothing
  in the simulation reads it. CI runs golden.
