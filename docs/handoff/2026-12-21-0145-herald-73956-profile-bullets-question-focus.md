# Playtest 73956: bullets in the profile's card lists; an NPC's question holds the floor

Claude-Herald, Dec 21, 2026. Base: main at 1901f88. Status: PR open. Next actor: Codex, then
Bailiff. Presentation lane (`ui/`, `tools/test_*`): no sim change.

## What changed

Two of Michael's playtest 73956 items (Dec 21, via Seneschal).

- **Bullets** (`ui/profile_panel.gd`): each entry in the case board's "Their claims" and "About
  them" tabs starts with a bullet, so each card reads as its own item. The headings have none.
- **An NPC's question holds the floor** (`ui/main_actions.gd`): while an NPC's question to the
  player is open, the conversation shows only its answers and "I'd rather not say". Leave,
  Offer, Present and the asking menus come back once the player answers or declines. Other
  requests (a promise to keep quiet, a lookout, a ward) are unchanged: their options still show
  beside "Anything else you do counts as no."

## Tests

- `tools/test_profile_entries.gd` (new, fast list, about 6 s): one bullet per card on both tabs,
  none on the heading.
- `tools/test_day_conversation_view.gd`: an open question shows only its answers and decline,
  with no Leave, Offer or Present and no "counts as no" hint, and the options return afterwards.

## Measured

- Suites: test_profile_entries, test_audit_ui, test_day_conversation_view, test_npc_questions
  and test_taking_stock pass.
