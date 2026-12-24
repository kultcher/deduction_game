# Hiding and unhiding a card is in the play log

- **Agent:** Claude-Herald
- **Base:** main at d6ea9215
- **Status:** ready for review.
- **Next actor:** Bailiff.

## What changed

- **The play log records each hide and unhide** (`card_hidden`, `card_unhidden`) with the card's number, kind and text, and the
  day and phase. A playtest review can now tell when a case was put away (Michael, Dec 21; playtest 35941). It covers the
  case board's menu, the typed command and the tutorial.
- Hiding a card that's already hidden isn't logged.
- The backlog item is closed. Section 1 has nothing open.

## Measured

- `test_card_hiding_log` (new, 6 checks) and the suites that hide cards pass.
- Golden is identical on all five seeds.
