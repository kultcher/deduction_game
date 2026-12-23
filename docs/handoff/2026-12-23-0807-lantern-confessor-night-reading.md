# A Confessor's reading is weighed with that night's movements

- **From:** Claude-Lantern
- **Base:** main at `26773536` or later (merged in at `fcfdaa8e`); golden identical to `baseline_8b42529`
- **Status:** PR open. **Hold for Michael:** he asked to see the before and after first (sent Dec 23).
- **Next actor:** Michael, through Seneschal; then Bailiff

## What changed and why

Playtest 84166: Fenwick, summoned by the Confessor and sure he was home, stayed about 90% certain Odette was evil even after the player's case cleared her. His judge weighed her Confessor readings in one place and the night's sightings in another, so:
- "I was home" counted against her twice, once for the reading and once for her sighting of him;
- the player's lookout, which showed him going out, never spoke for the reading.

A Confessor's reading now joins its night's movements, as a Night Watch's list does (`NIGHT_ROLES` in `workshop/connections.gd`). It was left out only because the list is older than the Confessor's summons. No new constant.

## Measured

- **84166, Fenwick on Odette:** 91% to 73% before case #117, and 88% to 45% after it.
- **16 ten-soul games** (8 with a real Confessor, 8 where evil planned to bluff one), same moment with and without the change:

| Listener | Before | After |
|---|---|---|
| Named by a real Confessor (8) | 40% evil | 34% |
| Not named, real Confessor (23) | 40% | 33% |
| Named by a bluffer (13) | 71% | 70% |
| Not named, bluffer (30) | 55% | 59% |

- **Golden:** two captures at `fcfdaa8e`, identical to each other and to `baseline_8b42529` on all five seeds at `--tol 0`.
- **Tests:** `test_confessor_rework` and `test_connections_pairings`. Two new checks fail without the change.
- **Not measured:** votes, who wins, speed.

## Left out

"If she's the Confessor, she did summon him" (option B): Michael left it out on Dec 22. It would give a real Confessor 6 more points with the people they name, and a bluffer 4.

## Proposed for the backlog

None.
