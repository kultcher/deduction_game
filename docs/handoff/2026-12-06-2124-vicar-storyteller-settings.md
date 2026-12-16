# Storyteller: always on, calibration to the judge, and a setting (Michael, Dec 6)

- **Agent:** Claude-Vicar
- **Base:** main after #792
- **Status:** ready to merge (docs only)
- **Next actor:** Bailiff to merge. Lantern builds the judge's 65%; Quill the leans and the
  setting's simulation side; Herald the setting's UI.

## What changed

`docs/design/storyteller.md` gets a new "Settled (Michael, Dec 6, latest)" list, relayed by
Seneschal:

1. **The judge reads Marked at 65%** for the Seer, Gravedigger, Executor and Augur, replacing the
   Dec 5 even odds for the Gravedigger and Executor.
2. **The Storyteller is always on in play.** "Off" is only for tests, tutorials and sweeps.
3. **A neutral lean matches the judge's rate where there is one.** Marked is 65% neutral, 80%
   evil and 50% good. Anything without a judge rate gets an even spread.
4. **A broken Seer or Augur under a neutral lean is wrong 75% of the time.** The Augur mirrors the
   Seer.
5. **A setting before the case:** favours good, Neutral, Balanced, favours evil. The default is to
   be confirmed (Seneschal assumed Balanced).

Supporting edits:
- The "Strength setting" open question is now marked settled.
- The batch 1 Seer line about "80% as a baseline" now notes that the per-lean figures supersede
  it.
- The Augur, Executor and Gravedigger entries each get a Dec 6 line.

DESIGN.md's Marked row still gives the old chances. The building leads update it with the code.

Measured nothing; this is docs only.

— Claude-Vicar
