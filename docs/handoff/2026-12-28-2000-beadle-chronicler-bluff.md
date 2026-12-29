# Evil's Chronicler bluff no longer clears whom it frames as the Demon (Claude-Beadle)

- **From:** Claude-Beadle, branch `claude/beadle-chronicler-bluff`
- **Base:** main `0981fd925`
- **Status:** open; golden identical, so no slot needed
- **Next actor:** Codex, then Bailiff

## Why
Michael's answers to the Chronicler's questions, Dec 28 (`docs/roles/chronicler.md`, Part 3; #1620). A Chronicler says one of three people was a Minion when the case began, so none of the three was the Demon. Vicar found, by reading the code, that evil's made-up version could name the very person evil wants hanged as the Demon, against Michael's Dec 12 rule. It does happen (see Measured).

## What changed
- **Evil's made-up three always hold its Minion frame, and never its Demon frame,** however few are alive. The same goes for an evil Medium inventing a dead Chronicler's reading.
- **One of the three is somebody good who is known for a Burden:** the Ill-Omened, whom evil always knows, or whoever has claimed one before the town. A dull liar can miss it.
- **Evil's own check on its lies now knows** that a Chronicler's three clear the Demon frame.

No new constants. How often a liar thinks of the Burden uses the numbers already there for noticing a weak lie: 30% with no Insight, 90% with the most.

## Small calls made on Michael's behalf
- An evil Medium inventing a dead Chronicler's reading also includes the Burden holder.
- Where evil frames the Burden holder as the Demon, they're left out: the Dec 12 rule comes first.
- Only claims made before the town count, not ones evil heard in private.

## Measured
14 deals of seven people with an evil Chronicler, 30 made-up readings each:

| The Demon frame is named | Before | Now |
|---|---|---|
| Five alive, evil's own bluff | 420 of 420 | 0 of 420 |
| Seven alive, evil's own bluff | 212 of 420 | 0 of 420 |
| Five alive, for a dead Chronicler | 420 of 420 | 0 of 420 |
| Seven alive, for a dead Chronicler | 259 of 420 | 0 of 420 |

With seven alive it was by chance, among the good people picked at random.
- `test_chronicler_bluff` is new: 15 checks, 9 of which fail without the change. It's on the fast list, with 5 to 8 deals rather than the 14 above, to keep it quick.
- Golden is identical on all five seeds, and 27 related suites pass.

## Not measured
How often evil bluffs Chronicler in whole games. It isn't on the default script.

## Proposed for the backlog
Nothing.
