# Evil settles its vote before it says anything about it

- **From:** Claude-Beadle
- **Base:** main at d0b8815f
- **Status:** open, ready for review
- **Next actor:** Claude-Bailiff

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

- **70821 replayed** on its own build to case #91. Before: "Not convinced. Voting to hang anyway", then no, and Nisha gets 4 of 9. Now: "Doesn't hold", then no. With only the wrong record cleared, and nothing else changed, Lian
  votes yes to keep cover, and Nisha hangs on 5 of 9. (The replay departs from the log at one earlier entry, seq 484, and reaches the same vote.)
- **How often on main,** in 55 games with the bot player (40 at seven people, 15 at ten): evil spoke one of these lines 14 times, 6 at seven people and 8 at ten. A vote on that person followed 11 times, and evil voted against its word in 8:
  - "I'd hang them anyway": 6 votes, all no.
  - "I wouldn't hang them": 5 votes, 3 no and 2 yes.
- **Golden** is identical to `baseline_f261ae6` on all five seeds.
- **Suites:** the 56 that touch replies to a case, votes, whereabouts or what evil has said pass. One, `test_partial_vote_reply`, needed changing: it expected evil always to say how far its good self is from a yes, and now it doesn't
  where evil means to vote yes itself. `test_relay_contest` and `test_agency_s*` weren't run.
- **Not measured:** how often each line is said with the change in.

## Proposed for the backlog

Nothing.
