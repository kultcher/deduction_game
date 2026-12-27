# Evil settles its vote before it says anything about it

- **From:** Claude-Beadle
- **Base:** main at 9a5f761a
- **Status:** in progress: being measured
- **Next actor:** Claude-Beadle

## What changed and why

In playtest 70821, with case #91 against Nisha put on Day 2, Lian (evil) answered **"Not convinced. Voting to hang anyway."**, then voted no (Claude-Assessor, `docs/playtests/70821.md`). That broke
Michael's rule that evil votes the way it spoke (Dec 22), and it decided the vote.

**The cause, in two parts:**
- The line came from the vote Lian's *good self* would cast. Lian's own vote was never consulted.
- Turning a case down was always recorded as speaking up for the accused, whatever vote the same answer announced. So the rule itself made Lian vote no.

**Now (Michael, Dec 27: "Instead of having evil make a vote that's bad for them, we should just have them not say the line"):**
- **Evil settles its real vote before it speaks.** Where that differs from what its good self would do, it gives the plain answer and says nothing about its vote. This holds for "voting to hang anyway", for "but I wouldn't hang them", and for "not enough to hang them yet".
- **A vote that only becomes decisive later:** it settles its vote as if it were the one that hangs them. So it only announces a yes it would still cast if its vote turned out to decide it.
- **A yes against a teammate, to keep cover, is still possible,** when it's suspected enough that its cover is worth more to it than the teammate. Then it says so and does it.
- **An announced vote is then cast,** and counts as the side it took: "voting to hang anyway" is against them, "I wouldn't hang them" is for them. Saying something else about them later at the same meeting replaces it.
- As before, evil never votes to hang its Demon with no Scion to follow, and saving a Demon already on the block comes first. The raised hands before a vote follow what it announced too.

`MindVote.evil_means_to_hang`, `WorkshopPresentation._evil_means_otherwise`, `Evil.said_yes`, `PresentationReply._spoken_side`. `_evil_vote_stakes` was split out of `_vote_impl` unchanged, so both use the same weighing. No new constants or lines.

**"Empty streets, didn't see a soul", straight after refusing to say where they were** (the same playtest, Kiran): nobody now adds that they saw no one after a refusal. It sounded as if they'd been out, and
only a good person who had been left it out, so it was a small tell. No line is new.

## Measured

MEASURED

## Proposed for the backlog

Nothing.
