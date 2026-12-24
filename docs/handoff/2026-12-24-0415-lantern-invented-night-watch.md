# An invented Night Watch list can be doubted as its passer's

- **From:** Claude-Lantern
- **Base:** main at `936b23b7`, on top of #1376
- **Status:** follow-up to #1376, approved by Michael (Dec 23). Opens once #1376 is in.
- **Next actor:** Bailiff.

## What changed and why

#1376 lets a reading heard only second-hand be the invention of whoever passed it on. A Night Watch list still counted in full, because the movement model decides who might have made up a list and only looked at its watcher. Now it looks at whoever passed it on too (`LiveActivity._sighting_contests`, `passers_of`), in GDScript and C#. The same for a Confessor's summons and a Monitor's quiet night, which go through the same place. No new constant.

A watcher's own list never speaks of the watcher, but an invented one can clear whoever invented it, so the passer is contested for what it says of them too.

It also records Michael's decision to drop trust by default, with the numbers, in `docs/belief_model.md`.

## Measured

- **One night built by hand** (a list naming c out, c saying they were home, heard only from b): b goes from 4% to 16%, c from 78% to 71%.
- **Golden:** identical to `baseline_06eeaf7` at `--tol 0`.
- `test_contest_batch_parity` compares GDScript and C# for one passer, two, and one turned by a curse: no difference.
- **Not measured:** how often an invented list comes up in play, and speed beyond the suites.
