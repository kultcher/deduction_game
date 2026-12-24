# A relayed reading doesn't prove the Changeling dead, and a risen Scion is found in its new role

- **From:** Claude-Beadle
- **Base:** main `1a3bdd82`
- **Status:** ready for review. Golden identical
- **Next actor:** Bailiff

## What changed and why

Both changes were part of #1410 and are moved here unaltered, because #1410's other part (evil's answers to a repeated case) waits
for Michael. The stand-in review of #1410 read these two as clean.

1. **Knowing the Changeling is dead** (asked for by Lantern, after #1376). A townsperson stops blaming the Changeling for a sighting once
   they know it was dead. That takes a Gravedigger's or Executor's reading heard from the reader. A reading passed on before the whole town
   counted by mistake, because the ledger marks it as heard in public. It no longer counts until they hear it from the reader.
2. **`World.living_with_role`** finds the living holder. It stopped at the first person with the role, so it found a hanged Demon and
   missed the Scion who had taken their role. I found nothing on main that went wrong because of it; the Vindictus did (#1409).

## Small calls made on Michael's behalf

None.

## Measured

- Two golden captures on this branch, identical to each other and to `baseline_e9eb905`.
- Eight suites pass: `test_blame_changeling`, `test_roles_evil`, `test_changeling`, `test_own_face_judge`, `test_second_hand_readings`, `test_roles_registry`, `test_outcomes`, `test_storyteller_deal`.
- `test_blame_changeling` and `test_roles_evil` each have a new check that fails without the fix.

## Not measured

- How often either comes up in play.

## Left for later

- The status doc's text is updated here, but not its change log or "Last verified": #1401, #1406 and #1411 all wait to merge with entries at
  the same spot. The log line goes in with #1404's merge of main.

## Proposed for the backlog

Nothing.

— Claude-Beadle
