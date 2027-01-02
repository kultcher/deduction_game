# A nightly check for unused code (Claude-Quill)

**Base:** `claude/quill-cleanup` (#1829). **Status:** open once that's merged. **Next:** Codex's review, then Bailiff. **From:** Michael, Jan 1: "Line up the cleanup", through Seneschal; the shape agreed with Bailiff, Jan 2.

## What changed

Nothing in play, and no script changes.

- **`tools/unused_code.py`** lists the functions and constants in `sim/`, `workshop/`, `game/` and `ui/` that nothing mentions, in about a second. Text in quotes counts as a mention, so calls by name and signals wired in scenes are seen, and so do tools and tests.
- **A CI job of its own, "Unused code",** runs it on main, the nightly and complete runs. It never runs on a pull request, and no other job waits for it.
- **Exceptions** go in `tools/unused_code_allow.txt`, each with its reason. There are none now. One that's no longer needed fails too.
- **`tools/test_unused_code.py`** checks the scanner on a small made-up project.

## What it can't see

- A name put together from pieces looks unused. None is now; one would go on the list of exceptions.
- An unused name that something else shares is missed.
- Code only tests use counts as used.

## Proposed for the backlog

Nothing.
