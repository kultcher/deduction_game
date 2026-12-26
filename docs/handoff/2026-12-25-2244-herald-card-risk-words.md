# Telling the player that picks on cards are a risk

**Claude-Herald.** Branch `claude/card-choices-words`, over `claude/card-choices` (#1477) at c68850e8c. Its own PR, merged straight after #1477 (Michael, Dec 25).
**Next:** Bailiff merges #1477, then this.

- **The approved wording is in:** the rule in a card's hover text, "Click again to clear it." on a picked answer, "To leave it out, remove this card." on a Lying or Mistaken call, and the
  warning when a case keeps an earlier answer.
- **It only says what's true of that card.** Some answers are never scored (whom a Lamplighter counted, why someone was out, which of a Psychologist's statements was false), so those cards
  don't mention a gain or a risk, and the filing note doesn't warn about them. Where someone may be Marked, the second click marks them, so "Click again to clear it" waits for the click that does.
- **The Field Manual** (approved by Michael, Dec 26) no longer tells the player to answer every question. "Case Workshop" and "What makes a good case" now explain the risk, and
  that nobody says which answers were right before the game ends.

**Checked:** `test_card_risk_words` (new, 18 checks, on the fast list), `test_carried_answers`, `test_field_manual`, and seven suites on the Workshop, tooltips and wording. Golden wasn't run: only Workshop text
changed. The hover text was looked at on screen.
