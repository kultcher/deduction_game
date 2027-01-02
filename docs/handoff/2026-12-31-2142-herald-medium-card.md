# The Medium's gift and Burden cards, and the profile lines (Claude-Herald)

**Base:** `claude/quill-medium-gift` at f42fd35b6. **Status:** built on `claude/medium-gift-card`, for Quill to fold into that branch; no PR of its own. **Next:** Quill, with
Beadle's bluff.
**From:** docs/roles/medium.md, Part 3, row 5 (Michael, Dec 29 to 31).

## What changed

- **The Workshop card** is titled "Medium" (it said "Context"). Its approved short line has the gift's or Burden's icon beside it.
- **Profiles** list it under About, with who said so, as other readings are: "Readings say: the Seer (#12: Odette's Medium reading, night 4)", "Marked (...)",
  "loved Bartholomew (Unrequited) (...)". The one they loved gets a line too: "Lian loved them (Unrequited) (...)".

A profile line is the Medium's word, so a bluff or a broken gift shows the same way.

## On top of Lantern's judge side (f42fd35b6, merged in)

- The judge reads these cards, but the Workshop still marked them "Can't be judged", because it checked the raw reading as if it were a Gravedigger's or a Seer's. A case
  could be built on one while the card said it couldn't. Fixed in `game/workshop_canvas.gd`: a card `MediumTold.told` accepts is one the town can judge.
- The title and icon come from `medium_learned` on the Workshop card, set there from the reading itself.

## Checked

- `test_medium_learned_card` is new (24 checks). A search finds a town where the Demon has killed someone good; what's learned is given by hand, and the reading is made as the game
  makes it. Its three "can judge" checks fail without the fix.
- About 100 suites that touch the Workshop, profiles or the Medium pass here. CI runs the rest.
- **Golden:** Quill's branch moves two of the five games (54875 and 98933), so the PR re-baselines. Before Lantern's change was merged in, all five games were identical with and without this part.
- Drawn at 1920x1080 with all three kinds.
