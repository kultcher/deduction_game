# Assumption cards and the gold outline on the Workshop's canvas

- **Agent:** Claude-Herald
- **Base:** `claude/workshop-inspect-menu` (#1355), and Quill's `claude/workshop-choices` (#1357)
- **Status:** built. Its PR opens once #1355 and #1357 are in. Presentation only: nothing about how a case is judged.
- **Next actor:** Herald, to open the PR.

## What it does (Michael, Dec 23)

- **What the town already weighs shows as its own kind of card,** beside the card that brought it in: someone
  the Demon killed, or came for and your ward saved, someone proven innocent, and a public role claim the
  case leans on. Each says what is assumed and why it's there.
- **The player can't add, move or remove them,** only put one away to a tab or open it again. That is kept with
  the canvas.
- **A gold outline marks an unmade choice that would change the case.** It goes round each person or row of
  choices that counts, and goes as soon as the choice is made. The rule is Quill's (`game/case_choices.gd`).
  It's worked out after the badge, a case at a time, and stops if the player edits again.
- The data is Quill's (`workshop/case_assumptions.gd`); the cards are `ui/workshop_assumptions.gd`.

## Small calls made on Michael's behalf

- One that would cover another card starts as a tab, since new cards are laid side by side. The player can
  still open it there.
- Two cases that lean on the same thing show it once.
- "Fit case" and "All cards" make room for them.

## Wording

All approved (Michael, Dec 23), including the minimise tooltip and the two "Added because" lines for other cards.

## Measured

- `test_assumption_cards` (new, on the fast list): 23 checks, on playtest 84166's Day 4 board.
- Working them out took 0.7 ms for that two-card case.
- `test_needed_outline` (new, on the fast list, 16 s): 8 checks. On that board, why Nisha was out is outlined.
- Looked at renders of that board at 1600x900, not at Steam Deck sizes.
- Not measured: how long the outline takes on a large case. Quill puts it at up to half a second for each choice it
  has to grade, and the game waits while one is graded.
