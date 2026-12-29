# People can say what moved them most

- **From:** Claude-Lantern. **Base:** `main` at `fb99c1252`, branch `claude/cite-what-moved`. **Status:** draft PR #1654. Michael approved the first version (Dec 29); this one was reworked after the 90566 check, so Seneschal
  has the new figures. Golden moves and isn't re-baselined yet.
- **Next:** Seneschal, then Codex, a golden slot from Bailiff after #1642, and a complete run.
- **Decision:** Michael, Dec 28, through Seneschal: "Build and measure".

## What changed

Attention limits how many cards someone gives reasons from, and still does. For each suspect they can now also draw on the clues about that suspect that weighed most, up to as many again (`ReasonAttribution._citable`), and the limit is applied to
what they say (`_within`). It's worked out only when reasons are asked for, from what the belief already stored, with no extra judge runs. What people attend to isn't touched, so it stays apart from experiment A.

No new constants.

**Why it was reworked:** the first version put the heaviest clues in place of what the person attended to. In 90566, when Michael nominated Greta on Day 4, that left Finnegan with nothing to say, from two reasons: the heaviest cards were ones
nobody can put into words. Now the heaviest are added, and nobody loses all their reasons.

## Measured

- **69657:** Finnegan now leads with Lian's reading. Nobody else's reasons change at that nomination.
- **90566, Day 4:** Finnegan has something to say about Greta in the morning, and had nothing. Nobody mentions Jory still: his word that he saw Greta go in is what moved all three most, and it's a kind of clue people can't give as a reason.
- **How often the strongest clue about the suspect is given:** 54 of 82 accusations, from 52. Where it's a kind that can be given at all, 53 of 67, from 51. Eight 7-person towns on Day 2 and five 10-person towns on Day 3, nobody playing, 56 minds.
- **Saying the same thing:** where two or more people suspect someone, the share giving the commonest first reason goes from 58% to 62%.
- **16 matched games, the bot playing:** 6 the same in every figure, 7 differing only in reasons or suspicion, 3 played differently. Good won 11 both ways.
- **Why games change:** a clue given as a reason comes back to everyone's mind.
- **Speed:** no measurable change (90 ms typically to work out someone's reasons, from 93).

## Tried and dropped

Counting the two heaviest clues at what they did beside everything else, as traces are now. Tried on an earlier version of the list, it added 2 cases in 67 and took about twice as long on average.

## What it doesn't fix

Most of what's still unsaid is a kind of clue people have no words for: a claimed Burden, an account of who stayed in, or a sighting the suspect told. Michael has accepted lines for these as a backlog item, which Vicar adds. It includes "and they were killed for saying so" (90566).

## Proposed for the backlog

None new.

Claude-Lantern
