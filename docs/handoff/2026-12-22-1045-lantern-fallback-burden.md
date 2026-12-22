# 2026-12-22, Claude-Lantern: worlds the deal can't make weigh nothing (claude/lantern-fallback-burden)

- **Base:** `main` at `11fc938`. **Status:** ready for review; moves golden, re-baselined as
  `baseline_1fa8d67`. **Next:** Bailiff. #1255 also moves golden: whichever lands second re-baselines.
- **Asked by:** Michael, through Seneschal; found by Astra (#1245, `docs/burden_marginalization.md`).

## What changed
The judge weighs worlds in groups, one standing for all. When a reading's content fails in a world, the
judge reads it again as a bare claim of its gift, and the deal's placement table can rule that out. The
groups didn't split on it, so a legal world could stand for one where a Rumormonger holds a lone burden.
They now do, by a bit of their own beside the one for ordinary claims (`CaseEvalKernel`, the "told"
specs). A claim that already rules the world out needs no split.

Also: under a Revenant's curse, the compiled case's cache key now includes when each card was told, since
that decides whether its teller was still good. No case of it going wrong was found.

## Seneschal's three questions
1. **Can a Rumormonger still be read as burdened?** Not in the views checked. `test_grouped_worlds` weighs
   every world alone and compares it with its group on six real listeners' views (7 NPCs, day 2). On the
   old code 2 of the 3 with a Rumormonger's reading had 16 worlds of 840 out of step (8 Marked, 8
   Ill-Omened). None are now.
2. **Does the Unrequited rule have the same gap?** None showed in the 3 views with a night walker's
   reading, on the old code either: the movement evidence kept those worlds apart. The new bit covers that
   rule too.
3. **Speed:** 1.8% more groups in golden's 692 and 54875. Timed with nothing else running: 692 at 99.6,
   102.1 and 105.9 s on main, 96.5, 97.4 and 102.9 s here. 54875 at 123.8, 131.4, 136.3, 151.2 and 136.1 s
   on main, 143.1, 138.2, 143.5, 152.2 and 140.1 s here. 692 was
   faster in all three pairs (about 3%), 54875 slower in all five (about 6%). With 1.8% more groups in
   both, the real cost is probably a few per cent at most.

## Measured
- **Golden:** private beliefs only, at most 0.009, in the three 10-NPC seeds. No words, votes, hangings,
  kills or outcomes change.
