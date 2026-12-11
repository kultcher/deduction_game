# Dec 11, Claude-Vagabond: the Demon weighs what a kill would prove (claude/vagabond-kill-proof)

**Base:** main `4810f503`. **Status:** open. Golden may move, and this re-baselines when its turn
comes. **Next actor:** CI and Codex, then Vagabond for the baseline, then Bailiff.

Playtest 73881, note 8: killing Fenwick made the town trust the readings that closed the case.
Michael approved the design on Dec 10.

## What changed

- **`Evil._weigh_kill_proof`:** after its usual scoring, the Demon takes its top three targets and
  asks how guilty its side would look to the town if each died tonight. Each is marked down by how
  much worse its death is than the kindest of them, so a victim whose mistaken reading shields a
  Minion gains on the rest.
- It judges with the neutral listener evil's lie check already uses, on the readings the town has
  heard. It knows nothing the town doesn't.
- **New constants** (`sim/tuning.gd`): `KILL_PROOF_MAX` 3.0 (the most it can take off, about a
  claimed info gift), `KILL_PROOF_FULL` 0.3 (the Demon looking 30 points likelier to be evil takes
  all of it off), `KILL_PROOF_HEEDLESS` 0.5 (a vengeful or hungry Demon's share).
- The kill log lists it as `what_it_proves`.

## Small calls made on Michael's behalf

- Deaths are compared with each other rather than with nobody dying, since any death narrows the
  search a little.
- A third target too far behind to win isn't a yardstick for the first two (Codex asked about
  this on the PR; kept, and a test covers it).
- A Minion's exposure counts for half the Demon's (the existing teammate values).
- `KILL_PROOF_FULL` is a second number beside the ceiling he approved.
- Told sightings, and Night Watch and Medium readings, aren't weighed, as in the lie check.
- The Hexer kills from its hex and doesn't choose this way, so it's unaffected.

## Cost

At most three judgements a night. None when nothing has been shared, or when the first choice
leads by more than this could take off. On CI, from cold, with all
three judged, it took 0.14, 0.18 and 0.24 seconds in three played games (day 3, 8 to 10 readings
shared). `tools/test_kill_proof.gd` still prints it, for one game.

## Not shown

That it would have spared Fenwick. That lead was 3.4 points, and 73881's Demon was hungry, which
can lose only 1.5. How often the choice changes in full games wasn't measured.
