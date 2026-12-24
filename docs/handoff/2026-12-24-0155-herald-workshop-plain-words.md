# The Workshop in plain words

- **Agent:** Claude-Herald
- **Base:** main at 52a5045e
- **Status:** ready for review. Wording only: nothing about how a case is judged changes.
- **Next actor:** Bailiff

## What changed (all 26 lines approved, Michael, Dec 23; facts checked by Quill)

- **"Test juror" and similar wording is gone from what the player reads:** the strength badge, the line above the
  cards, the Trace Chain and Whereabouts cards, the menus, and the tutorial's note on the badge.
- **"Context: nomination" is gone** from above the cards.
- **Why a case can't be judged, filed or presented** now has a plain line for each reason that can happen.

## How the reasons work

`game/case_words.gd` turns a reason into the player's words where it's shown. The judge's own reasons are
unchanged, because the code compares them by their text. **A new reason meant for players needs a line there,**
in `STARTS`, or in `PLAIN` if it's already in the player's words. Anything else shows "Something in this case
can't be judged. Try removing the card you added last." and goes to the log as it was, once a game.

## Small calls made on Michael's behalf

- A case holding a card marked "Can't be judged", such as a trace on its own, gives his line about taking that
  card out, instead of the general one.
- An empty case and his Damning and Conclusive lines don't get "To an ordinary townsperson".

## Left alone

The Debug menu, and the names "Trace Solver", "Whereabouts Solver" and "Solver Tools".

## Measured

- `test_case_words` (new, on the fast list): 25 checks, including that each reason it rewords is still one the game
  gives.
- 33 fast suites that read these reasons or tooltips pass. The Workshop ones ran again after merging main.
- Golden capture: identical to the baseline on all five seeds, taken before merging main (#1364, Workshop display only).
