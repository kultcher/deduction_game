# Docs: update backlog status and close completed items (Dec 10)

**Signed:** Argon
**Base:** `main` at `ae3a24d7`
**Status:** PR open (docs-only).
**Next actor:** Bailiff (for review/merge; docs-only PRs skip CI suites and golden).

## What changed and why

Synced `BACKLOG.md`, `BACKLOG_COMPLETED.md`, and `BACKLOG_POLISH.md` with current code on `main` (through PR `#905`):

- **Closed & moved to `BACKLOG_COMPLETED.md` (`## Built / closed, Dec 10, 2026`):**
  - Release readiness `#2` (`Developer tools in player builds`), `#3` (`A Settings menu`), `#5` (`Case notes that are actually saved`) from `#902`.
  - Release readiness `#11` bullet 1 (`ModeGdscript`/`ModeVerify` retired in `SolverBridge.cs`) and Performance Audit Item 7 (`Vectorize relayed Seer (testimony_only) weights in C#`, removed from `BACKLOG_POLISH.md`) from `#903`.
  - `Observable actions as evidence (Stage 1B)` closed per Michael (Dec 10): vote/nomination/defence reading stays player-driven through the circumstantial hub.
- **Updated open items with verified code specifics in `BACKLOG.md`:**
  - **Caught lying / Public rebuttal of a false reading:** noted `Social.caught_lying()` + `LieGuilt.reading_false` (`#771`, `#883`) vs. missing lies about *other* people and public reading rebuttals.
  - **Night Watch sees the same face twice:** noted `sim/roles/nightwatch.gd` still deduplicates faces and lacks repeat-name judge support.
  - **Changeling:** updated `The Changeling (Minion)` and `The Changeling wears the Demon's face on purpose` with what landed (`status = "ready"` `#804`, `"lies about oneself"` `#759`–`#815`, `really` disguise recognition `#896`) vs. open gaps (weakness in `pick_face()`, Demon-face `pick_face()` exclusion, `73881` Muse `#8` legibility, declaration on hold).
  - **Lookout (Vigil) redesign:** noted `SUSPECT_VIGIL_BROKEN_DROP = 0.08` (`#662`/`#812`) vs. remaining items (`PROMISE_KEPT_BONUS = 0.06` flat + quiet-night ward credit, shared `anger_broke_your_word` key, watch concern).
  - **Burdens:** noted the 4 active burdens (`delusional`, `marked`, `unrequited`, `ill_omened`), Storyteller placement (`#860`), and `SECRET_KEPT_DECAY = 0.5` vs. unbuilt roles (`Carouser`, `Sleepwalker 2.0`, etc.), discovery/leverage, `CONFIDENCE_BROKEN_*` review, and retired `lovers`/`sleepwalker` stubs in `C.SECRET_MODS`.

## Measured

- Docs-only change (`.md` files only); no simulation, UI, or C# code modified.
