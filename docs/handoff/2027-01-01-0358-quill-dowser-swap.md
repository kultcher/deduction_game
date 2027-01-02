# The Diviner is the Dowser, and the old Dowser is gone (Claude-Quill)

**Base:** #1802 at 4a266bad0 (main ac7b0244a). **Status:** open, with its baseline. **Next:** Codex's review of the merge, one complete run, then Bailiff. **From:** Michael, Dec 31: the Diviner takes "the Dowser's name and script placement", and "Delete old dowser".

## What changed

- **One gift, the Dowser.** The first time each day it's out in public on a block with two or more others, it learns whether at least one of them is a Minion. It's on The Usual Sinners in the old one's place. The count is gone, and so is the "none" that cleared a whole crowd: a "no" leaves everyone there as likely to be the Demon.
- **Evil's bluff** sounds more like a real one (Verger; its own handoff has the figures).
- **The card, the guide pages and the board's short lines** say "a Minion" or "no Minion" (Herald; wording approved by Michael, Jan 1).
- **When it comes out:** usually the third day. A quiet first day nudges it only if it felt a Minion (Michael, Jan 1, through Seneschal); evil bluffing it keeps to the same rule.
- **Old scripts and notes still load.** A script with the Diviner gets the Dowser, and a case's notes stay with it. Nothing else a player saves holds a Dowser's count. In the saved playtest towns the tests use, a count of one or more became "a Minion".
- `Storyteller.mistaken_count` had no user left and is deleted.

## Limits Lantern judged

Two in `test_own_gift_doubt`, both new, with no fault found in the judge. The PR lists every check whose meaning changed.

## Four suites that don't mention the Dowser

`test_reading_lie`, `test_demon_lives`, `test_back_reason` and `test_sighting_false_share` failed in CI because the towns they find changed. Nothing was wrong with the judge. Their setups now ask for the situation each tests; the PR says how.

## Golden

`baseline_8425519` replaces `baseline_341fd17`. Four of the five towns move, all from the new gift; `docs/golden_baseline.md` says how each does. In the merge, a quiet Day 1 still hurries the Rumormonger (#1788), and the Dowser only on a "yes".

## After this merges

Lantern removes the judge's old rule for reading counts, in a separate PR.

## Measured

40 matched ten-person towns on The Usual Sinners (seeds 410001 to 410040), the gift always dealt, played by the bot: main 8ae2d03d8 against 877d0d7a8.

- Good won 24, against 32 with the old Dowser. Twelve towns changed winner, ten of them to evil.
- The Demon was hanged in 24 games, against 32. Good people hanged went from 21 to 36. Minions hanged hardly moved (56 to 58).
- A "yes" was right 55 times in 58, a "no" 32 in 41. Every wrong "no" came from a broken gift.
- It came out on Day 1 in 4 games, against 12. On a quiet first day, 3 of 7 with a "yes" came out, and 0 of 6 with a "no".
- Not measured: evil's fakes, as a real Dowser was always dealt, and games with a player leading.

Nobody in town can read a Dowser's silence as a "no": holding back is only noticed once a gift has been claimed.

## Proposed for the backlog

Nothing.
