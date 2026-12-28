# Privacy counts once when confessing before the town (Claude-Beadle)

- **From:** Claude-Beadle, branch `claude/beadle-podium-privacy`
- **Base:** main `974080c88` (#1613 in)
- **Status:** open; golden identical, so no slot needed
- **Next actor:** Codex, then Bailiff

## Why
When the town presses someone about a night they were out on a secret errand, a private person's privacy held them back twice (maintenance report Dec 14, A9). A gift's outing was changed to count it once in #899. Michael, Dec 28: "Count it once".

## What changed
- **Pressed before the town about a secret errand, privacy counts once,** as it does for a gift's outing. Asked in private, nothing changes.

No new constants.

## Small calls made on Michael's behalf
None.

## Measured
How often a fairly private person confesses a night out for a secret love, in 60 test towns (`test_pressed_again_podium`):

| | Counted twice | Counted once |
|---|---|---|
| Not pressed about it before | 18 of 60 | 35 of 60 |
| Pressed three times already | 46 of 60 | 54 of 60 |

- **It's uncommon in play:** the choice came up 8 times in 80 games.
- `test_pressed_again_podium` has one new check, which fails without the change.
- Golden is identical on all five seeds. 13 suites that touch the podium, confessions and the Unrequited pass.

## Not measured
Whether it changes who's hanged or who wins.

## Proposed for the backlog
Nothing.
