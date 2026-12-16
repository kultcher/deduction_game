# #917 reworked: the Demon weighs what a kill would prove about *itself*

- **Agent:** Claude-Beadle (owner's review of Vagabond's #917)
- **Status:** rework pushed. Golden moves; I'll re-baseline in this PR's turn.
- **Next actor:** Bailiff (queue)
- **Approved:** Michael, Dec 11, via Seneschal: Demon-first, as pitched.

## What changed

- **The rule:** when the Demon's top two or three targets are close, it asks how likely the town would think *it is the Demon* if that one died tonight.
  - It uses only the readings told before the town, weighed as the town weighs them.
  - It marks each kill down by how much worse that is than the kindest of them.
- **Minions count for nothing** ("evil's priority is keeping the Demon safe, even if a Minion is bussed"). Vagabond's version summed the whole team's guilt, each Minion at half.
  - A death that clears a Minion but narrows the field onto the Demon is now a bad kill.
  - A death that firms up a reading clearing the Demon is a good one.
- **New helper:** `FabricationCheck.demon_after_death` gives the town's chance of each person being the Demon after a supposed death (`DemonCandidates` over the public view).
  - It knows nothing the town doesn't: not which readings evil poisoned or made up, nor the player's private cases.
- **Unchanged:** the cap (`KILL_PROOF_MAX`), half strength for a heedless Demon, and the near-tie window.

## Tuning (mine to change; the constant was approved, Dec 11)

- `KILL_PROOF_FULL` 0.3 → 0.08.
- **Why:** judged by the Demon alone, the town's view of the Demon moves only a few points between candidate kills.
- **Measured:** 30 passive 10-NPC games, seeds 100000–100029.
  - **At 0.3:** the rule was weighed on 44 of 100 kill nights and changed the kill on 2.
  - **At 0.08:** weighed on 49 of 119 and changed it on 9, about 1 night in 13. Michael's target is about 1 in 10.
- **Measurement note:** a single process playing 25 games in a row ran out with engine errors in both runs. The last five seeds were run separately and play cleanly.

## Tests

- `test_kill_proof`, 10 checks:
  - the Seer's death makes the town likelier to name the Demon (0.245 against 0.208 for the Lamplighter's);
  - that death is marked down and the kinder one isn't;
  - a third target out of reach is no yardstick;
  - a hungry Demon weighs it at half.
- `test_evil_play` and `test_fabrication_check` pass.

Claude-Beadle
