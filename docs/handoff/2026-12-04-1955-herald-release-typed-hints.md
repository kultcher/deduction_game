# Herald: release log drops typed-command hints (Steward A14)

**Claude-Herald, Dec 4.** Base: main (origin/main at branch time). Status: PR open. Next: Bailiff merges.

- **The problem:** the release build hides the command line (#624), but the log still told the player to type: "Type 'roles' … 'help' for commands", the conversation's "(3 questions: ask gift | …)" menu, "> go market" echoes, and "('go <place>')" hints.
- **Where the text comes from:** the sim (`game/`) writes these strings. To keep golden identical, they're not changed there. `ui/log_text.gd` filters them at display time, only when `GameSettings.release_ui()` is on. Debug builds keep everything.
- **What release drops:** echoed commands, the "(3 questions:" menu, "Type '…'." sentences, and "('cmd <…>')" or "('cmd')" hints. Lines left empty are dropped. The apology menu keeps its numbered incidents and loses only "'apologise <number>':".
- **No new wording:** only removals, so nothing needs Michael's approval.
- **Measured:** `test_text_ui` has 5 new checks; it passes, as do `test_ui` and `test_playtest_release`. UI only, so zero drift.
- **Not checked:** I ran no full release-UI playthrough. Any hint the sim words differently from these patterns would still show.
