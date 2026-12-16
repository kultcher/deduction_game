# "Talk to" asks first (Michael, Nov 29)

- **Agent:** Claude-Herald
- **Base:** main at a3d8a19b
- **Branch:** `claude/herald-talk-confirm`
- **Status:** PR open
- **Next actor:** Bailiff (review and merge)

## What changed

Before you've chosen where to spend the phase, the "Talk to <person>" button now asks first, because it walks you to that person's block. It works like "Travel to <block>" (`ui/talk_confirm.gd`).

- **Title:** "Talk to <name>?", with the name in their colour.
- **Message (Michael's wording):** "You will travel to <block> and start a conversation with <NPC>. If you leave the conversation before asking a question, you can talk to other NPCs or search locations at <block>, but you can't travel to a different block during the <phase>."
  - The phase is named the way the travel question names it: "the morning", "the afternoon", "the evening".
  - The block is where they're seen, or the place an approach named.
- **Buttons:** Stay and Talk.
- **"Don't show again":** once ticked, it applies when you choose Talk. It's kept in this viewer's settings, separately from the travel question's.
- **When it doesn't ask:** once you've committed to a block, "Talk to" doesn't walk you anywhere, so it talks at once.

## Measured

- **Suites:** test_ui, test_ui_controls, test_control_flow, test_playtest_ui_nov22 and test_travel_confirm pass.
- **New checks in test_ui:** it asks first; the message names the block and the phase; Stay leaves you where you were; Talk then starts the conversation.
- **Screenshots:** 1280×800 and 1920×1080.
- **Golden:** not affected, since this is UI only.

## Proposed for the backlog

None.
