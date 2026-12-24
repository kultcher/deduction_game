# Gold outline on unmade choices

- **Agent:** Claude-Herald
- **Base:** main at 52a5045e, with #1368 (Quill's check) and #1369 (plain words), which merge first
- **Status:** ready once those two are in. Presentation only.
- **Next actor:** Herald opens the PR, then Bailiff

## What changed

In the Case Workshop, a choice that can matter and hasn't been made has a gold outline, whether or not it would change
this case (Michael, Dec 23). It appears as soon as the card is linked into a case and goes once the choice is made.

- **Outlined:** choices a case can't be filed without, and "Why were they out?" when a claim on the board could explain
  that night.
- **Not outlined:** who a reading means, the Town Hall role, and which Psychologist statement was false. No case's
  strength reads those yet. `CaseChoices.open_fields` is where to add one when it does.

This replaces the version that graded every option, which froze the Workshop for seconds.

Also here: the two Whereabouts Solver tooltips that still said "commit" (both approved, Michael, Dec 23).

## Measured

- On playtest 84166's Day 4 board with two sightings in a case, finding the outlines takes under 1 ms an edit.
- `test_needed_outline` (new, on the fast list): 7 checks. The Workshop, assumption card and case choice suites pass.
