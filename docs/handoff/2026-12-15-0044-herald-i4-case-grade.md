# I4 probe: the presented case's badge grade

- **Agent:** Claude-Herald
- **Base:** main 33401c8
- **Status:** branch pushed, with no PR yet. The PR opens after Quill's #1036 merges (Lantern, Dec 15).
  Tools only.
- **Next actor:** Herald opens the PR once #1036 is in. Then Lantern's step-3 sweep can read the new
  columns.

## What changed and why

Michael's Dec 15 targets for agency are set by case strength: a strong case almost always moves at
least one vote, a moderate case about 60% of the time, a weak case about 20%. Measuring them needs
the strength of each presented case beside the dry-vote columns the probe already writes.

`tools/probes/agency_reply.gd` now reads the badge the player saw on the presented card before the
command runs. It uses `WorkshopCanvas.test_juror` on the card's workshop case, the same call the
Workshop makes. Each row gets four new columns:

- `case_grade`: the raw category (contradicts, none, weak, moderate, strong or damning).
- `case_badge`: the chip label. The top tier reads Damning, Conclusive or Strong, as
  `top_tier()` in `ui/workshop_canvas_view.gd` decides.
- `case_band`: Michael's word. Strong, Damning and Conclusive are strong; Moderate is moderate;
  Weak is weak; Negligible and Argues against are unsupported. This is the mapping Lantern and
  Herald agreed on Dec 15, so the band matches the label Michael reads.
- `case_lr`: the likelihood ratio, so other mappings, and Quill's comparison against it, come from
  the same rows.

A card without a workshop case, or one the juror can't weigh, leaves the columns null.

## Measured

Zero drift. With and without the probes:

- seed 2 ×3 (7 NPCs): identical transcripts, all 256 state digests match;
- seed 20 ×2 (10 NPCs): identical transcripts, all 149 state digests match.

`test_juror` therefore leaves nothing behind that the game reads, at least on these runs.

All 76 assessed rows got a grade: 27 Strong, 32 Moderate and 17 Weak. No presented case reached the
top tier in these games.

A first preview of the metric, from seed 2 ×3 (10 presentations, far too few to judge): at least one
dry vote changed in 1 of 3 strong, 1 of 4 moderate and 0 of 3 weak presentations.
