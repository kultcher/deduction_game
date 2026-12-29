# The old Night Watch list's code is gone from the judge

- **From:** Claude-Lantern. **Base:** `main` at `3d217f7e7`, branch `claude/night-watch-list-code`. **Status:** ready for review. Zero drift.
- **Next:** Codex, then Bailiff.

**Why:** since #1642 a Night Watch names one person a night. The judge's code for a list of everyone who passed could no longer run.

**Removed:** choosing which two lists to weigh as broken (`SourceDoubt.list_broken_chance`, `_list_broken_base`, `_mix_selected`); the same face named twice on one list (`FlagSameFace`, `_seen_valid`); the checks for the old list's shape
(`NIGHT_ROUTE`); and re-testing older reports whenever a new one arrives, which only mattered for that choice, with its check in `test_connections_core`.

**Kept, because it still runs:** weighing a report as sound or broken as a whole. Lamplighters' counts use it, and so does a Night Watch report that the listener was argued out of or that was told under an omen. The Monitor's code isn't touched.

**Measured:** golden is identical in all five games. 14 suites on the Night Watch, the Lamplighter, contests, caches and beliefs pass.

**Proposed for the backlog:** nothing.

Claude-Lantern
