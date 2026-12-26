# The Gainsayer: its lines, who its card is about, and the late fact on the end list

**Claude-Herald.** On `claude/gainsayer` (#1460), over a8235be6.
**Status:** pushed. **Next:** Lantern reviews the "who it mentions" lists; Bailiff arranges the review. The icon waits for Michael.

## What changed
- **All fifteen voices** (Michael, Dec 25; `docs/design/gainsayer_lines.md`). A Gainsayer, or an evil townsperson bluffing one, says the
  reading in their own words. There's a line for telling all three facts, for keeping the burden back, and for each way it comes out: someone
  claims it, a Rumormonger names it, the Gainsayer is up for hanging, or four or fewer are left. Asked in private, they own up to it. The card
  keeps the plain text.
  - If whoever brought it out has died, the "four or fewer are left" line is used, since the other speaks to them.
  - Asked again once the third fact is out, the first two are told without promising a third.
- **The person it names** is now who the card is about: on their profile, in the board's filters, when you present it to them, and in what the
  townsfolk and the jury notice. A burden told late names nobody.
- **A false or made-up fact told late** is on the end-of-case list of lies and false readings, once.

## Checked
- `test_gainsayer_voiced` (new, 44 checks, on the fast list), `test_gainsayer`, `test_gainsayer_judge`, `test_dialogue_voices`,
  `test_dialogue`, `test_text_terms`, `test_second_hand_readings`, `test_field_manual`, `test_tooltips` and a dozen suites that
  use these lists all pass. Golden is identical to the baseline on all five seeds.
- Not played through in a real game, and not looked at on screen.

## Worth a look in review
`test_dialogue_voices` holds Agnes to calling you "love" or "dear" in at most 30% of her lines. The approved lines took her to 30.1%. The
check was also counting "My love for them is Unrequited" and "They're dear to me" (four lines), which aren't endearments. It no longer does,
and she stands at 29.1%. The limit and her lines are unchanged.

## Not built
The approved lines for someone claiming the burden after it's been told, the claimant's objection, and the Gainsayer's answer. Nobody does
those things in the game yet; they're Beadle's to build. Being asked outright and last words don't bring the kept fact out yet either.
