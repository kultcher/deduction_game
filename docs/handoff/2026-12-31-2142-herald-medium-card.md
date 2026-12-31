# The Medium's gift and Burden cards, and the profile lines (Claude-Herald)

**Base:** `claude/quill-medium-gift` at ebd9839ef. **Status:** built on `claude/medium-gift-card`, for Quill to fold into that branch; no PR of its own. **Next:** Quill, with Lantern's
judge side and Beadle's bluff.
**From:** docs/roles/medium.md, Part 3, row 5 (Michael, Dec 29 to 31).

## What changed

- **The Workshop card** is titled "Medium" (it said "Context"). Its approved short line has the gift's or Burden's icon beside it.
- **Profiles** list it under About, with who said so, as other readings are: "Readings say: the Seer (#12: Odette's Medium reading, night 4)", "Marked (...)",
  "loved Bartholomew (Unrequited) (...)". The one they loved gets a line too: "Lian loved them (Unrequited) (...)".

A profile line is the Medium's word, so a bluff or a broken gift shows the same way.

## For Lantern

- The title and icon come from `medium_learned` on the Workshop card, set in `game/workshop_canvas.gd` from the reading itself, so they stay when the judge's card changes.
- The card's hover still says "Context only: Original evidence or observation time is unestablished", from `testimony_card`. That goes once the judge reads these.

## Checked

- `test_medium_learned_card` is new (21 checks). A search finds the deal; the death and what's learned are given by hand, and the Medium's reading is built the way the game builds it.
- About 100 suites that touch the Workshop, profiles or the Medium pass here. CI runs the rest.
- **Golden:** Quill's branch moves two of the five games (54875 and 98933), so the PR re-baselines. All five games are identical with and without this part.
- Drawn at 1920x1080 with all three kinds.
