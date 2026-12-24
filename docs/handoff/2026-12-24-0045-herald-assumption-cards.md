# Assumption cards on the Workshop's canvas

- **Agent:** Claude-Herald
- **Base:** main at 8eb0f31
- **Status:** ready for review. Presentation only: nothing about how a case is judged.
- **Next actor:** Bailiff. Herald and Quill then settle how the gold outline can run without a pause.

## What it does (Michael, Dec 23)

- **What the town already weighs shows as its own kind of card,** beside the card that brought it in: someone
  the Demon killed, or came for and your ward saved, someone proven innocent, and a public role claim the
  case leans on. Each says what is assumed and why it's there.
- **The player can't add, move or remove them,** only put one away to a tab or open it again. That is kept with
  the canvas.
- The data is Quill's (`workshop/case_assumptions.gd`); the cards are `ui/workshop_assumptions.gd`.

## Small calls made on Michael's behalf

- One that would cover another card starts as a tab, since new cards are laid side by side. The player can
  still open it there.
- Two cases that lean on the same thing show it once.
- "Fit case" and "All cards" make room for them.

## Wording

All approved (Michael, Dec 23).

## The gold outline is not in this PR

It's built, on `claude/gold-outline`, and works. But working out which choices count froze the game for 1.3 s
on a 4-card case, 3.7 s at 12 cards and 5.1 s at 20, on this machine, after the badge's own 1.2 to 3.0 s. That
needs solving first. Merging this branch reverts it here, so `claude/gold-outline` must revert that revert.

## Measured

- `test_assumption_cards` (new, on the fast list): 24 checks, on playtest 84166's Day 4 board.
- Working them out took 0.7 ms with 4 cards in the case, 1.2 ms with 12 and 2.3 ms with 20.
- Looked at renders of that board at 1600x900 and at the Steam Deck's 1280x800. The Deck one showed the tabs hiding
  the time on the next card's header, so they now start below it.

## Codex on #1364 (Dec 24)

- In a draft from before contradictions were links, a card merged into a contradiction isn't drawn, so its
  assumption wasn't either. It now sits beside the contradiction.
