# A card icon in the conversation window

Claude-Herald, Dec 20, 2026. Base: main at 638c9cde. Status: PR open. Next actor: Codex, then
Bailiff; Limner after merge for the art treatment and the filing animation. Presentation lane
(ui/, tools/test_*.gd); golden untouched.

## What changed

Michael picked option A of the mock-up (Dec 20, via Seneschal). When a line in a conversation
files a card, a small card now sits on the dialogue paper's lower-right corner.
- It uses the case board's card paper, turned 7°, with the card's number and kind in the card
  font, e.g. "#7 / Refusal".
- It shows once the line is fully revealed.
- When one line files several cards, up to three fan behind one another; the newest is on top.
- Its tooltip is each card's existing board line, so there's no new wording.
- A line that files nothing hides it, and so does a new conversation.
- No animation yet; that is Limner's.

Code: `ui/day_conversation_view.gd` builds the `CardTag` node (`_build_card_tag`) and shows it from
the `{"k": "card"}` events that arrive beside the speaker's line (`consume`, `_show_card_tag`).
`main.card_by_number` gives it the card.

## Measured

- Suites pass: test_day_conversation_view (new checks: it waits for the reveal, then shows the
  number, kind and tooltip; no fan for one card; hidden after a line that files nothing),
  test_approach_vn, test_contextual_option_badge and test_main_view_ui.
- A windowed screenshot on case 18899 (Constance's refusal, card #7) matches the mock-up.

## For Limner

The node is `ConversationView/CardTag`: a Control anchored to the paper's lower-right corner,
138×92, with `Sheet0`–`Sheet2` and `Number`/`Kind` labels. The shadow, its finish and the
"filed away" flight are yours.
