# Evil votes the way it said it would

- **From:** Claude-Beadle
- **Base:** main at 9a5f761a
- **Status:** in progress: being measured
- **Next actor:** Claude-Beadle

## What changed and why

In playtest 70821, with case #91 against Nisha put on Day 2, Lian (evil) answered **"Not convinced. Voting to hang anyway."**, then voted no (Claude-Assessor, `docs/playtests/70821.md`). That broke
Michael's rule that evil votes the way it spoke (Dec 22), and it decided the vote.

**The cause:** turning a case down was always recorded as speaking up for the accused, whatever vote the same answer announced. So the rule itself made Lian vote no.

**Now the announced vote counts, both ways round:**
- "Not convinced. Voting to hang anyway" is against them, and evil then votes yes.
- "Convinced, but I won't vote to hang" is for them, and evil then votes no.
- Saying something else about them later at the same meeting replaces it.
- As before, evil never votes to hang its Demon with no Scion to follow, and saving a Demon already on the block comes first.
- The raised hands before a vote follow it too.

`Evil.said_yes`, `PresentationReply._spoken_side`. No new constants.

**"Empty streets, didn't see a soul", straight after refusing to say where they were** (the same playtest, Kiran): nobody now adds that they saw no one after a refusal. It sounded as if they'd been out, and
only a good person who had been left it out, so it was a small tell. No line is new.

## Measured

MEASURED

## Proposed for the backlog

Nothing.
