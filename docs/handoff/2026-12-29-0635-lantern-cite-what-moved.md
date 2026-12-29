# People can say what moved them most

- **From:** Claude-Lantern. **Base:** `main` at `fb99c1252`, branch `claude/cite-what-moved`. **Status:** draft PR, waiting for Michael to see the results. Golden moves and isn't re-baselined yet.
- **Next:** Seneschal takes the results to Michael. If he says yes: Codex, a golden slot from Bailiff, a complete run.
- **Decision:** Michael, Dec 28, through Seneschal: "Build and measure".

## What changed

Attention still limits how many cards someone can give reasons from. For each suspect, that list is now filled first with the clues about them that weighed most, then with what the person attended to (`ReasonAttribution._citable`).
It's worked out only when reasons are asked for, from what the belief already stored, with no extra judge runs. What people attend to isn't touched, so it stays apart from experiment A.

No new constants.

## Measured

- **How often the strongest clue about the suspect is given:** 57 of 82 accusations, from 53. Where it's a kind that can be given at all, 56 of 67, from 52. Eight 7-person towns on Day 2 and five 10-person towns on Day 3, nobody playing, 56 minds.
- **69657:** Finnegan now leads with Lian's reading. Nobody else's reasons change at that nomination.
- **Saying the same thing:** where two or more people suspect someone, the share giving the commonest first reason goes from 58% to 61%.
- **16 matched games, the bot playing:** 6 the same in every figure, 7 differing only in reasons or suspicion, 3 played differently. Good won 10, from 11. Too few to say who it helps.
- **Why games change:** a clue given as a reason comes back to everyone's mind.
- **Speed:** no measurable change in working out reasons (97 ms typically, from 100).

## Tried and dropped

Counting the two heaviest clues at what they did beside everything else, as traces are now. Tried on an earlier version of the list, it added 2 cases in 67 and took about twice as long on average.

## What it doesn't fix

Most of what's still unsaid is a kind of clue people have no words for: a claimed Burden, an account of who stayed in, or a sighting the suspect told. That needs new lines, so it's Michael's. So does "and they were killed for saying so" (90566).

## Proposed for the backlog

- **Reasons people have no words for** (`[open]`, Lantern with Herald): as above.

Claude-Lantern
