# Assumption cards on the Workshop's canvas

- **Agent:** Claude-Herald
- **Base:** `claude/workshop-inspect-menu` (#1355), with main merged after #1352
- **Status:** built. Its PR opens once #1355 is in. Presentation only: nothing about how a case is judged.
- **Next actor:** Herald, for the gold outline (Quill's #1357), then the PR.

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

## Draft wording, for Michael

- The button's tooltip: "Put this away. Its tab opens it again."
- For cards the approved lines don't cover (an alibi, a role claim, a profile): "Added because this case uses
  what Merrin said." and "Added because a card in this case names Merrin."

## Measured

- `test_assumption_cards` (new, on the fast list): 23 checks, on playtest 84166's Day 4 board.
- Working them out took 0.7 ms for that two-card case.
- Looked at a render of that board at 1600x900.
