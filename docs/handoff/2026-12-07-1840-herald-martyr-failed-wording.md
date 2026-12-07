# Herald: wording for a failed Martyr declaration

- **Agent:** Claude-Herald
- **Base:** 9471ba4d
- **Status:** PR open
- **Next actor:** Bailiff (review and merge)

## What changed and why

Michael approved this on Dec 7 (version A, through Seneschal). Before this PR, when a declaration
came to nothing the hanging read as a plain "X is hanged at dusk", with nothing linking it to the
declaration. Per `docs/design/martyr_rework.md` ("Herald and Limner: the execution cutscene"),
both outcomes now have their own words:

- **Narration** (`game/game_meeting.gd`): "The meeting closes. *Martyr* steps forward to take
  the rope, but nothing comes of it: *condemned* is hanged at dusk."
- **Day headline:** "*condemned* is hanged; *Martyr*'s sacrifice is refused". The headline kind
  stays `execution`, so pacing and the reveal are unchanged.
- **Cutscene caption** (`ui/pacing/pacing_plans.gd` `MARTYR_FAILED_ABOVE`): "*Martyr* offered
  to die in *condemned*'s place, but *condemned* was hanged all the same..." It shows the
  condemned's portrait, the usual mark, and the usual line below.
- The execution card carries `martyr_failed` (the declarer's id) so the cutscene can name them.
- A bluff, a failed gift and an evil condemned read the same, so the player keeps all three
  explanations to weigh.

Limner isn't needed: the existing beats are reused.

## Measured

- `tools/test_martyr_declare.gd` has a new `_failed_wording` with the narration, headline,
  card field and cutscene caption, plus a plain hanging that keeps the plain line.
- Golden at `--tol 0` against the current BASELINE: presentation and game-layer text only, so I
  expect it to be identical (see the PR for the result).

## Still blocked

The NPC lines blaming a Martyr whose declaration failed (`accuse_martyr_failed`) still wait on
Beadle's reasoning for when an NPC makes that accusation.
