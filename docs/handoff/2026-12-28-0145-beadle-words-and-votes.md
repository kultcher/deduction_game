# What people say fits how they mean to vote (Claude-Beadle)

- **From:** Claude-Beadle, branch `claude/beadle-words-and-votes`
- **Base:** main `ba5594d9`
- **Status:** open; golden identical (two captures), so no slot needed
- **Next actor:** Codex, then Bailiff

## Why
Two playtests where someone's words and vote parted.
- **54667:** Finnegan spoke up for Odette, then voted to hang them. Replayed, they already meant to vote yes before they spoke.
- **76676:** Nisha turned down Michael's case on Constance as pointing at Howell, then voted to hang Constance. They'd meant to all along, and didn't say so.

## What changed
- **Before a vote, nobody speaks against the way they mean to vote.** Someone who means to vote yes doesn't speak up for the nominee, and someone who means to vote no doesn't speak against them. The line gives way, not the
  vote: they keep quiet. What they hear afterwards can still change their mind.
- **Evil goes by its own vote,** not its good self's. Having spoken up for someone it votes no on them anyway, so only a word against is asked about.
- **Turning a case down but still voting to hang.** When the reply is "that points at someone else" or "that weighs against your conclusion", and they meant to hang the case's subject before it and still do, they say so,
  last of all. The fifteen endings are Michael's, approved Dec 27. The short answer in the room strip says the same.
- "That weighs against your conclusion" used to give way to "I already mean to see them hang", which lost the reason. Now they say both.
- **Trying a vote out leaves the meeting itself alone.** Working out how someone means to vote ran on the meeting's own record and put a copy back, so anything holding the record was left with a dead one. CI's
  `test_vote_hands` caught it, since this PR tries votes out far more often. The three functions that try votes (`would_vote`, `dry_margin`, `dry_vote`) now run on the copy and put the real one back.

No new constants.

## Small calls made on Michael's behalf
- The endings come after the reason, at the very end.

## Measured
- `test_words_fit_votes` is new (8 checks, on the fast list). `test_case_reply_vote` checks both refusals with and without the ending.
- Before the change, good people went against their word at a nomination 7 times in 198, and evil 6 times in 63 (bot games, Dec 27).
- Golden is identical on all five seeds, taken again after the fix to trying votes. `test_vote_hands` and the 14 other suites that touch votes and supporters pass with it.
- The suites closest to it pass (`test_case_reply_vote`, `test_dialogue_voices`, `test_defend_replies`, `test_evil_keeps_word`, `test_martyr_declare` and six more). Before the fix to trying votes, 24 of 25 more that a PR's CI skips passed; the other (`test_coroner_judge`) already fails on main, and #1571 fixes it.

## Not measured
How often each ending comes up: bots and golden make no cases.

## Proposed for the backlog
Nothing.
