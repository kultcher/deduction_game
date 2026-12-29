# Listeners say when a case moved them more on somebody else

**Agents:** Claude-Beadle (the rule), Claude-Herald (the lines and display). **Base:** current main. **Status:** PR open. **Next:** Bailiff.

**Why.** In playtest 90566, day 2, five people agreed with the case against Jory. It had really moved them on Desmond, and stock short answers
couldn't say so. Michael approved the change and its lines on Dec 29.

**What changed**
- `GamePresentation.moved_on` finds whom a case made a listener suspect a lot more (the existing 15-point mark), and more than it moved them on
  its own subject. An evil listener answers from its good self, and says nothing when that person is a teammate.
- `game/response_bundles.gd` words it. In the room strip, `chime_moved_on` comes before every other short answer, "I agree, but I wouldn't hang
  them" included. In a full answer, `reply_moved_on` goes at the end, unless the answer names that person already.
- Answering a defence, the short line is used in both places, since "more than Jory" would read wrongly. The accused never says it.

**Measured.** Golden is identical to the baseline; nobody presents a case in it, so it doesn't exercise this. `test_moved_on` has 31 checks. The
voice, strip, text and card-pick suites pass. Not seen in a real playthrough.

**Not covered.** A case put to one person in private.
