# Three slow suites find their towns sooner (Claude-Beadle)

- **From:** Claude-Beadle, branch `claude/beadle-suite-deals`
- **Base:** main `5ac17720`
- **Status:** open; tests only, no golden
- **Next actor:** Codex, then Bailiff

## Why
Bailiff, Dec 28 (through Seneschal). Since evil's bluff rules changed the deals (#1486), three suites search many more towns before one fits. `test_agency_s5_walkers` also ran out of towns and tested two where it wants three.

## What changed
- **`test_agency_s5_walkers`:** the script forces a Scion and a Revenant, who stay in at night. The suite needs the Demon to be the first night's killer and to leave one trace, but a Maniac kills in the Demon's place and
  leaves two. It now fails if it doesn't find all three towns; before, one was enough.
- **`test_hexer_list`:** forces the Seer as well as the Hexer, and looks at the first day's meeting instead of the second. It wants a Seer who hasn't claimed, and many have by day 2.
- **`test_stayed_in`:** the first town's evil all stay in at night (the Hexer, a Scion and a Revenant), and a town where none of them shares a block with someone suitable isn't played.
- **`tools/fixture_seeds.gd`:** `search` and `play_to_meeting` take an optional `dealt`, a look at the town as dealt. One it turns down isn't played, which is where a search's time goes. Nothing changes for suites that don't pass it.

No check is dropped. Every search is by setup only.

## Small calls made on Michael's behalf
None.

## Measured
All three pass here, on a busy machine, so the times aren't comparable with CI's.

| | Towns searched, before → now |
|---|---|
| `test_agency_s5_walkers` | 107 games and 2 fits → 21 towns and 3 fits under each of its two rules |
| `test_hexer_list` | 42 → 1 |
| `test_stayed_in` | 12 → not counted; 31 s in all |

The earlier counts are Bailiff's. `tools/ci_suite_times.txt` will be updated from this PR's own CI run.

## Not measured
Lantern hasn't been asked about the walkers suite: what it compares is the same, only who else is evil has changed.

## Proposed for the backlog
Nothing.
