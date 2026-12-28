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
CI's times (from this PR's run on `425aedfe`), against `tools/ci_suite_times.txt` before:

| | Before | Now | Towns searched, before → now |
|---|---|---|---|
| `test_hexer_list` | 140 s | 9 s | 42 → 1 |
| `test_stayed_in` | 42 s | 21 s | 12 → not counted |
| `test_agency_s5_walkers` | 575 s | 466 s | 107 games and 2 fits → 21 towns and 3 fits under each of its two rules |

The earlier counts are Bailiff's. The walkers suite tests more than it did, since every fitting town is played three times over, so it saves less time. `test_hexer_list` joins the fast list.

## Not measured
In one of the walkers suite's towns (100003) suspicion of A doesn't move in any arm, so it proves little. Lantern agreed to leave it in: leaving it out would be choosing towns by their result.

## Proposed for the backlog
Nothing.
