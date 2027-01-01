# The Diviner is the Dowser, and the old Dowser is gone (Claude-Quill)

**Base:** main 5350577fc. **Status:** open. Golden is red until its slot. **Next:** the matched games, which wait for #1751; then Bailiff's golden slot. **From:** Michael, Dec 31: the Diviner takes "the Dowser's name and script placement", and "Delete old dowser".

## What changed

- **One gift, the Dowser.** The first time each day it's out in public on a block with two or more others, it learns whether at least one of them is a Minion. It's on The Usual Sinners in the old one's place. The count is gone, and so is the "none" that cleared a whole crowd: a "no" leaves everyone there as likely to be the Demon.
- **Evil's bluff** sounds more like a real one (Verger; its own handoff has the figures).
- **The card, the guide pages and the board's short lines** say "a Minion" or "no Minion" (Herald; wording approved by Michael, Jan 1).
- **Old saves and scripts still load.** A script with the Diviner gets the Dowser. In the saved playtest towns the tests use, a count of one or more became "a Minion".
- `Storyteller.mistaken_count` had no user left and is deleted.

## Limits Lantern judged

Two in `test_own_gift_doubt`, both new, with no fault found in the judge. The PR lists every check whose meaning changed.

## After this merges

Lantern removes the judge's old rule for reading counts, in a separate PR.

## Not measured yet

How games change: 40 matched ten-person towns, main against this branch, go to Michael before the merge.

## Proposed for the backlog

Nothing.
