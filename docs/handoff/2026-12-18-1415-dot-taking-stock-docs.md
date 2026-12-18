# Document shipped stocktaking

**Dot · Dec 18, 2026 · Docs refresh**

- **Runtime checked:** `9f765f90495a84e128c8d54ccc39eababdd06262` on `main`.
- **Scope:** Markdown only, in the existing NPC questions PR #1082.
- **Next:** Existing review and integration; no gameplay tests run.

Compared the merged private and public stocktaking paths (#1072 and #1073) in
`sim/taking_stock.gd`, `sim/npc_questions.gd` and `game/game_meeting.gd`. Kept the
private acting nudge, count-only rapport, and public track-record effects distinct.
Also documented the one-ask clarification (#1085) and floor-speech exception (#1080).
Answer circulation and the influence breakdown are not described as shipped.
