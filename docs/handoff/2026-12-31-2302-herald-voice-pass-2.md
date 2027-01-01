# The voice pass, second batch: Kiran and Finnegan (Claude-Herald)

**Base:** main at Dec 31. **Status:** words only, approved by Michael. Re-baselined as `baseline_3b0d6ea`. **Next:** Bailiff.

## What changed

- **Kiran:** 34 lines (Michael, Dec 29), one of them as another wording beside the original.
- **Finnegan:** 13 lines (Michael, Dec 31). His theatre stays. Only his grief, three lines nearly the same in every voice, and a few hard to follow have changed.

Every before and after is in `docs/design/voice_pass.md`. No line gains a fact or more certainty, every slot is kept, and good and evil say them alike.

## Decided along the way (Michael, Dec 31)

- **Going back to one well is a fair way to draw a character,** as long as it isn't forced. For the voices still to come: don't trade a voice's own theme for another, or half of it ends up in each.
- **"The price of bread" goes, for everyone.** With Beadle, in its own PR; Finnegan's line for it isn't changed here.

## Checked

- `test_dialogue_voices` (8,890 checks) and 25 other dialogue suites.
- Golden: captured twice, identical. Four of the five games match the old baseline. In seed 900 the only difference is the new line Kiran sums up with when nominating Jory.
- `test_defend_replies` now accepts any of a line's wordings, as Kiran has two for being convinced.
