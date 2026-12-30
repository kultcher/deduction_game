# Evil is warier of a Changeling excuse beside a Monitor (Claude-Beadle)

- **Base:** `main` at `88d8e9ac3`.
- **Status:** ready for review. Golden identical.
- **Next actor:** Bailiff.

## Why

Michael, Dec 29 (a backlog item, `[decided]`): evil can say it saw its own face out at night, or blame a Changeling for a sighting of it. A Changeling walks every block, so a Monitor can easily show there was none. "With a Monitor on the script, evil should use
that lie less, and less still once somebody has claimed the Monitor."

## What changed

`DeniedExcuse.beside_monitor` (`sim/denied_excuse.gd`), beside the check evil already makes of what the town has been told. It covers both forms of the excuse: its own face, and a Changeling wearing it.
- **A Monitor on the script, not claimed:** evil may think better of the excuse, on its Insight, times how likely it is that someone good was dealt the Monitor (the number of good people, over the gifts on the script that aren't evil's own bluffs).
- **Somebody has claimed the Monitor:** on its Insight, times how far the town believes them, and never less than before the claim. A teammate's claim doesn't count.
- **No worry:** when the Monitor is one of evil's own bluffs; for the night before you arrived, which a Monitor learns nothing of; or for a night the only claimed Monitor didn't live to tell of: from the night of its hanging or murder on (Codex on #1681).
- It's one draw, kept all game, so evil doesn't change its mind for being asked twice. A claim can only make it warier. Someone who has already told the story keeps to it, as before.

## New constants

None.

## Small calls made on Michael's behalf

- The same caution covers blaming a Changeling for a sighting, not only "I saw my own face": a Monitor disproves both.
- How likely a Monitor is comes from what evil can count, so no new number was needed.

## Tests

- `test_denied_excuse`: 8 new checks (26 in all).
- The 6 other suites that touch the excuse pass: `test_blame_changeling`, `test_own_face`, `test_lied_rebuttal`, `test_gainsayer_contradicts`, `test_contest_batch_parity`, `test_vindictus`.

## Measured

- **Golden:** identical on all five games, against `baseline_92666b8`.

## Not measured

How much less often evil uses the excuse in play. It's a rare one, and it didn't come up differently in the five golden games.

## Proposed for the backlog

Nothing.
