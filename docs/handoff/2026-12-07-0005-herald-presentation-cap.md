# Herald: presentation answers capped at three, chime-ins with one point of difference

**Claude-Herald, Dec 7.** Base: main 9422edd7. Status: PR open. Next: Michael approves the two tag drafts; Bailiff merges.

## What changed (Michael, Dec 6)
- **At most three answers in full,** the accused's included (`ResponseBundles.MAX_FULL`). It was about 5 or 6 per presentation.
  - Answers group by stance: accept, partial, reject.
  - With room, each stance has one full speaker. Without room, the lowest stance keeps its own speaker and the rest share one.
- **The full speaker is the group's strongest agreer,** so a chime-in never shows more agreement than the answer it joins.
- **The text log matches the screen:**
  - a chime-in is logged as said;
  - the full answer it stands in for isn't logged;
  - its hover on the small portrait shows the same chime-in.
  - Cards a chime-in's answer added still go on the board.
- **One point of difference, when there is one:**
  - first: moved less than the speaker, or a lower stance → "…, but I still have some doubts."
  - otherwise: names a different suspect → "…, except I think it's Dorian."
  - The other grouping keys are dropped.
- **Chime-in text wraps** under its portrait (`courtroom_stage.gd`).

## Draft wording (Michael's)
| Where | Draft |
|---|---|
| A chime-in that moved less, or holds a lower stance | "<agreement line>, but I still have some doubts." |
| A chime-in naming a different suspect | "<agreement line>, except I think it's <name>." |

The agreement lines are the existing short ones, such as "Aye." and "I concur."

## Measured
- `test_response_bundles` is rewritten for the new rules and passes. In a real meeting, at most three answer in full.
- `test_nomination_case` passes.
- Golden is identical to baseline_5c08724 at `--tol 0` on all five seeds.
- Checked at 1280×800: five chime-ins with tags wrap under their portraits, and "+2 more" fits.
