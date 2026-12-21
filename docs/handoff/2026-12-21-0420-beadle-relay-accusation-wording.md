# Passed-on reading worded as passed on, not "their Seer report" (playtest 73956, note 3)

**Agent:** Claude-Beadle · **Base:** main `787543d5` (#1187) · **Status:** PR open, ready for review
**Next actor:** Bailiff (review, merge); Michael/Herald on the wording (draft below)

## What changed and why

In playtest 73956 (Coroner #1189, note 3), Hollis accused Constance with "Their Seer report doesn't
fit the facts as I know them". Constance claimed Rumormonger. She had only passed on Odette's Seer
reading, and since Odette was alive and hadn't told the town, the reading reached Hollis with its
reader unnamed (Michael, Nov 28).

- **Why the doubt lands on Constance:** an unnamed relay is the teller's own fallible account by
  design (Quill, Nov 28; `workshop/live_assessment_cards.gd` `testimony_card`). Hollis couldn't
  know Odette was the reader, so he weighs it as Constance's word. That stays.
- **The bug was the wording:** `_report_why_pair` (`workshop/reason_attribution_whys.gd`) treated
  the teller as the gift's claimant. Now, for a card from `testimony_card`
  (`context_kind == "unattributed_report"`), the reason says it was passed on:
  - "the Seer reading they passed on doesn't fit the facts as I know them";
  - "Constance passed on that Hollis was the Scion, which doesn't fit the facts as I know them"
    (Executor, Gravedigger);
  - "… passed on a Gravedigger reading on X when no such hanging happened" (and the Executor
    equivalent).
- Readings told under the teller's own name keep their old wording.

**Wording is Michael's:** these lines are a draft, recommended because they say exactly what
happened with no new words. Herald may prefer to voice them.

## Measured

- `test_dialogue_fixes_accusations_votes`: 2 new checks (a passed-on Archivist reading and a
  passed-on Gravedigger reading), passing. `test_relay_lie_attribution`, `test_influence_attribution`
  pass.
- Golden: identical at `--tol 0` to `baseline_4b63662` on all five seeds.

Not covered: the cards are built by hand in the shape `testimony_card` returns, not from a played
relay.
