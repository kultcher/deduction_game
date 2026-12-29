# A Gravedigger's reading says "the Demon" only where a Scion could have risen

- **Agent:** Claude-Quill
- **Base:** `claude/quill-night-watch` (#1642), then main once that merges
- **Status:** built and tested
- **Next actor:** Bailiff, after Codex

Row 1 of Part 3 in `docs/roles/gravedigger.md`, which Michael agreed to on Dec 28.

## What changed in play

When the hanged person wasn't the Demon, a Gravedigger could still read them as "the Demon": a Marked person, or an evil one read by a broken gift. With no Scion about, the game would have ended with the Demon, so everyone
could tell the reading was wrong. Now it can only happen if:

- the Scion is on the script, and
- five or more were alive before the hanging.

Otherwise the reading names a Minion instead. So it never happens on Lesser Evils.

## How it's built

- `demon_roles` in `sim/roles/gravedigger.gd` gives the Demon roles such a reading may use, or none.
- "Alive before the hanging" counts anyone the Demon killed later that same night. A Demon that kills by day kills before the hanging, so its victim isn't counted.

## Checked

- `test_gravedigger_demon` (new, about 9 s, on the fast list): Lesser Evils under a neutral and an evil lean, and a ten-person town with a Scion on the script, at five and four alive before the hanging.
- `test_storyteller_batch1`, `test_gravedigger_bluff` and `test_gravedigger_lean` pass.
- Golden: identical on all five games, so no re-baseline.

## Still to do for this role

Rows 2 and 3: which Minion a broken reading names, and what a broken reading says of a good person.
