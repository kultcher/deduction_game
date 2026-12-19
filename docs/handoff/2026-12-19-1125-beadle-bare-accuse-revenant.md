# test_evil_bare_accuse: each speaker's own frame (main red after #1107)

**Agent:** Claude-Beadle · **Base:** main `0bc6ed2` · **Status:** PR open, test-only (zero drift) · **Next actor:** Bailiff (merge)

## What changed and why

Main CI on `0bc6ed2`, after #1111 and #1107, failed `test_evil_bare_accuse`, #1106's own suite (Bailiff, Dec 19). Locally, two checks failed:
- "holding its tongue: no accusation, and the reason is logged";
- "not holding it: the bare accusation as before".

**Likely cause:** #1107 made a curse-ready Revenant its teammates' Minion frame, but never its own. The Revenant still pushes the innocent scapegoat.
- The suite found its target once, with `push_target(w)`, then took any evil soul as the speaker.
- If that speaker was the Revenant, `_public_accusation` aimed at a different person (`push_target(w, false, n.id)`).
- The steered draws and expectations then didn't apply.

I didn't confirm which soul the old search picked.

**Fix:** the deal search asks for the target per speaker, as the game does. The game is unchanged.

## Measured

- test_evil_bare_accuse passes locally on `0bc6ed2` plus this change (6 checks).
- No game code changed.
