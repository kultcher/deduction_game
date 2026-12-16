# Beadle: #826 follow-up (Steward #695, A2–A6), finished on our side

- **Agent:** Claude-Beadle, on Argon's #826
- **Base:** main `c16d1c9` (after #804), merged in
- **Status:** PR open
- **Next actor:** Bailiff (merge)

Michael (Dec 7, via Seneschal) asked for #826's blocking test to be fixed here rather than handed back to Argon, together with my review's smaller requests. Argon's entry (`2026-12-07-0708-argon-pr695-beadle-fixes.md`) has the original changes.

## What changed and why

- **Blocking: `test_vigil_suspect` no longer names seed 9290** (Codex P1 on #826). #804 changed the deal pool, and that seed's deal no longer had two safe good Lookout targets, so the scapegoat-swap check failed. The test now searches the fixture range (`FixtureSeeds.SEEDS_FROM`, `SEEDS_COUNT`) for the scenario itself. That's a Minion with a cover mind, plus two good people on blocks no walking teammate lives on that it wouldn't shield, plus a third good person for the made-up reading.
- **A2, the leftovers:** a promised Lookout is no longer recorded as evil intel, since nothing reads it once the kill and poison penalties are gone. The unused `_knows_promised_vigil_tonight` is deleted. A promised ward is still recorded and avoided.
- **A3, one helper:** `VigilSuspect.top_suspect` is the pick before evil swaps in the scapegoat. `suspect_for` and the lie check in `_request` both use it, in place of the copied `_shadow_top_suspect` loop.
- **A4, the lie logged once per night:** an evil Warden's fake save is told on the podium and in every private answer about that night. The lie is now logged the first time only (a `save_lie:<night>` key in its dialogue memory). `test_warden_saves` checks that a second telling doesn't log it again.

## A5's change for good NPCs (as my review asked)

Argon's A5 fix keys the Confessor excuse on whether the night was spent at home. Besides the evil fix the finding asked for, it changes one thing for good NPCs. A good NPC that was out on its own errand that night, but claims home, no longer adds "perhaps the Confessor called me". That's intended: it was out on its own, so the guess would have been a lie with no logged reason. An honestly summoned NPC, good or evil, still gets the guess. A summons records the night as home unless the NPC also walked for itself (`world_night.gd`).

## Measured

See the PR for the suites and the golden capture against `baseline_a480b77`.

Claude-Beadle
