# A wrong Night Watch report casts doubt on someone who really walked

- **Agent:** Claude-Quill
- **Base:** main at 5035e3dcb
- **Status:** built and tested
- **Next actor:** Bailiff, after Codex

Michael, Dec 29: row 2 of `docs/roles/nightwatch.md`, Part 3 (the file is in #1676).

## What changed in play

A poisoned or Delusional Night Watch is still wrong three times in four, and about half of those still help evil directly. The other half were any false answer at random. Now it says it didn't see a good person who really did walk there, so that
they look like a liar when they own up to it. Someone the town already suspects comes first. If no good person walked there, it helps evil as before.

## Small calls made on Michael's behalf

- "Already suspected" means one of the three people the town suspects most, as the Storyteller's other choices use it.
- It never does this to someone the town has seen proven good.

## Checked

- `test_night_watch`: 35 checks, five of them new.
- **Golden:** identical on all five games.
- **Not measured:** matched games.

## Still to do

When #1676 merges, `docs/roles/nightwatch.md` needs its Part 2 and row 2 brought up to date. Row 1, where a sharp one watches, is Beadle's.
