# Evil stands by its answer to a repeated case

- **From:** Claude-Beadle
- **Base:** main `ca75b47e` merged in
- **Status:** ready for review. The last try at this (Michael, Dec 24). Golden identical
- **Next actor:** Bailiff

## What changed and why

**A case put to evil again** (found by Quill, Dec 24). Evil's own answer to a repeat was always to half-agree, whatever it had said the first time.
So it could turn down a case against its Demon and half-agree when you put it again, and even half-agree to a case against itself. Now:
- **It gives the answer it gave before,** while its good self still thinks what it did then, or has come round to that answer.
- **If its good self comes to think something else,** evil chooses afresh, as for a new case. So does someone the curse turned after they first heard it.
- **If it has spoken the other way aloud since, at that meeting,** it gives whichever of its answers fits what it said, or half-agrees if neither does (the
  rule from #1268). The half-agreement lasts for that meeting alone: the next day it stands by its own answer again. An answer of its own that it chose
  afresh to match what it had said is kept.
- **It never calls a forced answer "the same as before".**
- **It says "I'm already convinced" only of something it has agreed to,** not of anything it has heard.

The two other changes that were here, on a relayed reading and a risen Scion, went in with #1413.

## Small calls made on Michael's behalf

- If its good self hasn't changed its mind, evil doesn't reconsider, even if protecting that person matters more or less to it than before.

## Known, and left

The third review found two oddities of wording that real commands couldn't reach:
- It can say "same as before" in private after a forced half-agreement the same day.
- A second forced answer at one meeting can repeat the earlier line word for word.

## The reviews

This fell short twice, so Michael was asked before this try. The second stand-in review's four findings were written as tests first: `test_reply_reason` has eleven
checks for them, six of which failed on the old code. The third found nothing that blocks it; four more checks cover what it could break unnoticed.

## Measured

- **The same five tellings on 21 real seven-person deals,** a private one, three at meetings over two days and another in private. In 55 sequences run on all three versions:

  | | main | the last try | now |
  |---|---|---|---|
  | Turned down a case against its Demon, then softened (19 sequences) | 11 | 18 | 0 |
  | Half-agreed because of what it had said aloud, and still did the next day | 1 of 43 | 51 of 51 | 0 of 53 |

- Eighteen suites that cover case answers pass, `test_evil_keeps_word` among them. Two golden captures, identical to each other and to `baseline_cae4b23`. Both
  ran before main's #1404 was merged in, which touches none of the same code.

## Not measured

- Whole games with a player. Evil only answers cases a player presents, so passive games don't show this.

## Proposed for the backlog

Nothing.

— Claude-Beadle
