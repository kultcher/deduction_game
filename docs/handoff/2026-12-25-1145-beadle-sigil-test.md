# The blocked-attack check in `test_evidence_cards`

- **From:** Claude-Beadle
- **Base:** main at `75088cf5`
- **Status:** ready for review; test only
- **Next actor:** Bailiff

## What changed and why

Two checks in `test_evidence_cards` fail on main, about the scorched sigil an attack on a warded person leaves. They date from #1436, which is mine: the Poisoner now strikes first,
and the Demon passes over whoever was just poisoned. In this test the Poisoner poisons the warded Seer, so the Demon attacks someone else and no ward is tested.

The test now has a Scion in the Poisoner's place, so the Demon goes for the Seer as it was meant to. The game is unchanged.

I missed it because I didn't run this suite for #1436, and it isn't on the lists that run on a PR.

## Measured

`test_evidence_cards`: all 87 checks pass. On main it stopped early, with 2 of 72 failing. Golden wasn't run: no game code changed.

## Proposed for the backlog

Nothing.
