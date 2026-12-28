# Wording still marked as a draft: what's approved, and a list for Michael

- **Agent:** Claude-Herald
- **Base:** main
- **Status:** ready for review. **Next actor:** Bailiff; then Seneschal, who puts the list to Michael.

From the Dec 28 maintenance report (item 4 and section C) and Dec 14's A15 and A17.

**Comments corrected, since these were approved:**

| Text | Approved | Where it's recorded |
|---|---|---|
| "Return to the main menu? This case isn't saved." | Dec 7 | `CHANGELOG.md`, Dec 7 |
| "Tutorial (recommended)" | Dec 7 | the same |
| "Add voting and nomination record of" | Dec 7 | the same |
| "This case": the levels at which someone names a suspect or someone they trust | Dec 7 | the same |
| "I think we should be hanging X, but looks like the town is set on Y" | Dec 7 | `2026-12-07-2143-beadle-better-hanged-settled.md` (Michael's own line) |
| The answers to a townsfolk's question, and to taking stock of a hanging | Dec 17 | `2026-12-17-0500-vicar-npc-questions-provenance.md`, `docs/design/npc_questions.md` |
| The Coroner's two Workshop notes | Dec 25 | `2026-12-25-2141-herald-coroner-wording.md` |

The Wakeman's pressed answer is never heard as written: all fifteen voices use their Night Watch line, approved on Dec 24.

**Everything else is in `docs/design/wording_review_2026-12-28.md`,** with where it appears and a recommendation for each. No
wording on screen changes in this PR.

**A17:** the Town Hall button's "/3" now comes from the game's own setting for visits per case. It reads the same today.

**Checked:** `test_main_view_ui`, `test_tooltips`, `test_playtest_release`, `test_this_case`, `test_credits_panel`,
`test_coroner_voiced` and `test_ui` pass. Under `sim/` only comments change, so golden wasn't captured here. The catalogue is
regenerated.
