# Raised hands at a vote: the screen

- **Agent:** Claude-Herald
- **Base:** main at 60d11081, which has #1390 (Beadle's: who is sure and who wavers)
- **Status:** ready for review. Presentation only: no vote changes.
- **Next actor:** Bailiff

## What changed (docs/design/voting.md, step 1; mockup approved with one change, Michael, Dec 23)

- **A hand icon by each voter,** with no arm, popping in with a quick bounce (Michael, Dec 23).
- **When the vote is the player's to cast,** those who are sure go up over about two seconds. The player can watch, or
  vote at once, which brings those hands up together.
- **During the count,** the undecided raise a hand a little before the count reaches them. Someone wavering shows a
  smaller hand, larger the lower their Composure, and takes it down again, or goes to full size for a yes.
- **Two tallies:** "Hands up" and "Votes counted". A hand leaves the first for the second as it's counted.
- **Reduced motion:** the icons appear and go with no bounce. **Clicking to finish** leaves only the votes to hang up.

`ui/vote_hands.gd` says how big each icon is at each moment, and `ui/meeting_view.gd` draws it. An early hand that ends
in a no comes down as the count reaches it, and a hand already up never wavers (both asked for by Beadle).

## Measured

- `test_vote_hands` (new, on the fast list): 30 checks, on three votes set up in the suite, cast both ways, and one called off by Clemency.
- 18 votes in four ten-person games: the hands up at the end always matched the votes to hang. 28 went up early and
  none came down. About one person a vote wavered (20). Working out the early hands took at most 13 ms.
- The guided tutorial plays through (`test_tutorial_walkthrough`), and the meeting stage and callout suites pass.
