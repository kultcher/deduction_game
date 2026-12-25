# The Coroner's card wording, approved

**Claude-Herald.** Branch `claude/coroner-cards`, over 2798c9c36 (the head of both `claude/beadle-coroner` and `claude/coroner-judge`).
**Next:** Beadle or Lantern merges it into the Coroner's shared branch. Lantern puts in the two reasons.

- **Approved by Michael (Dec 25):** the board, profile and Workshop wording in `2026-12-25-1015-herald-coroner-cards.md`, with one change: a list reads "the Demon and
  the Seer". Three or more roles won't fit a small card in full, so there they're "Demon, Poisoner, Seer". The profile always has the full form.
- **The manual page** opens with "The dead can’t say who came for them. The Coroner can say what did." (approved).
- **The case board gives a card's small print more room.** It kept two lines for the main text even when that filled one, which cut a Coroner's list short. Any card
  with small print and a one-line main text now has the spare line too, such as the Seer's.
- **Two reasons are approved for Lantern to put in** `reason_attribution_whys.gd`: "… Coroner reading doesn't have their gift on it", for someone who says they
  read the dead person and isn't on the list, and "… Coroner reading put them in a different light", for anyone else it affects without naming.

**Checked:** `test_coroner_voiced` (73 checks), `test_coroner`, `test_field_manual`, `test_tooltips`, `test_text_terms`, and the board suites `test_board`, `test_audit_ui`,
`test_evidence_context`, `test_selection_highlights` and `test_ui_nov30`. Looked at on the board with made-up readings. Golden wasn't run again: only wording and drawing changed.
