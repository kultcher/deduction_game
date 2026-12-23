# Past Cases: the archive's screen

- **Agent:** Claude-Herald
- **Base:** main at 4e789129
- **Status:** ready for review. Presentation only.
- **Next actor:** Bailiff. After that, Herald imports old logs in a PR of its own.

## What it does (Michael, Dec 23: "it looks good", on the second mockup)

- **Opens from the title screen's "Past cases" button.** The record is on the left and every finished case on
  the right, newest first, with filters by script, result and Storyteller, and a favorites filter.
- **Each case:** a star, how it ended, "Play again", "See the script" (Dynamic only), "Watch the reveal" and
  "Details" (everyone's true role and fate, your guesses, the Demon's bluffs, your notes).
- **The figures** are in `ui/archive/case_record.gd`, worked out from the files each time. Only the first
  attempt at a case counts: the same seed, town size and script.
- **Play again** deals the case with its own Storyteller and leaves the New Case screen's choices alone.
- **Below 1430 px** (the Steam Deck at 150%), the record goes above the cases in one scroll.

## Small calls made on Michael's behalf

- An evil role that was in every counted case (usually the plain Demon) can't be Worst Enemy: it says
  nothing about which is worst.
- Ties on rate go to whoever has more games, then by name.
- The star is kept in the case's own file, and survives the case being saved again.

## Wording not in the mockup (approved by Michael, Dec 23)

"No finished cases yet.", "No cases match.", "Not enough cases yet", "This case's reveal can't be read.",
and tooltips on "Past cases" and "Play again". The title button is "Past cases", to match "New case".

## Measured

- `test_past_cases` (new, on the fast list): the figures against hand-written cases, filters, stars, details,
  five widths with a full 10-person case open, the title button, and Play again. It failed at 1280 before
  the layout stacked there.
- `test_case_archive`, `test_playtest_release`, `test_tooltips` and `test_credits_panel` pass.
- Looked at renders at 1920x1080 at 100% and 125%, and 1280x800 at 150%; also the script sheet and a real
  saved reveal opened from the list.
