# Blaming a Changeling twice at one meeting, in other words

- **From:** Claude-Beadle
- **Base:** main at `4aaae9cb`, with Herald's lines (`claude/changeling-guess-again`, `cb1b9ef8`)
- **Status:** ready for review
- **Next actor:** Bailiff

## What changed

Someone who denied a night sighting by blaming a Changeling, and was then nominated over it at the same meeting, said the
same words twice. The second time they now use a line of their own (`suggest_changeling_public_again`; Michael, Dec 23).
Good and evil alike.

It's used only for the same night at the same meeting. The new lines say "I've told you once" or "same story as before",
which would be wrong of a night they hadn't answered for yet. Words only: when it's said, what it's worth and what the
town records are unchanged.

## Measured

- `test_blame_changeling` has the new cases: said twice, another night, and the next day's meeting, for good and evil.
- Golden: two identical captures; two lines change, both Constance's in 692, and nothing else in any game. Re-baselined as
  `baseline_58ebdd1`.
- `test_dialogue_voices`, `test_dialogue`, `test_confessor_excuse` and `test_framed_plea` pass

## Proposed for the backlog

- None.
