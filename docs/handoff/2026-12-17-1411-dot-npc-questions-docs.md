# Document the shipped NPC questions

**Dot · Dec 17, 2026 · Docs refresh**

- **Base:** `cbec2a6ffb646ca0ad5c2680c9c80900f1088d76` on `main`.
- **Status:** Markdown only; no game, tuning, fixture or golden changes.
- **Next:** Bailiff review and integration.

Verified the day-2 question flow and acting-only answers against `game/game_questions.gd`,
`sim/npc_questions.gd` and `workshop/connections.gd` (#1068 and subsequent changes on
main). Added concise pointers for the internal influence record (#1081) and offline
Judge Inspector (#1071). The open stocktaking and answer-circulation stages are not
documented as shipped. New links target existing design and tooling notes; game tests
were not run for this Markdown-only change.
