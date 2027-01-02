# The judge's rule for the old Dowser comes out (Claude-Lantern)

- **Base:** main at 3b3b05d24 (#1771 in).
- **Status:** ready. Nothing anyone believes, says or does changes.
- **Next actor:** Bailiff.

## Why

The first Dowser said how many of a crowd were evil. The Dowser now says only whether the crowd held a Minion (#1771; Michael, Dec 31), so nothing can give the old
kind of reading any more.

## What changed

- **Removed:** the judge's rule for "this many of this crowd are evil", in `solver.gd`, `case_eval_classes.gd`, `SolverKernel.cs` and `RoleConstraints.cs`, with its share of
  the weighing of a Marked person.
- **Kept for the Hearthwitch,** which is benched and counts its two neighbours: the gift's `group_count` shape, whether such a reading is well formed, and the chance of saying one
  by luck. It names its people under "nbrs", so it never reached what was removed.
- **Left for Quill:** `RoleConstraints.seer_flag` and the other unused code on Quill's list. This PR touches `RoleConstraints.cs`, not `role_constraints.gd`.

## Measured

- Golden is identical to `baseline_8425519` in all five towns.
- 20 suites pass: the Dowser's, the Augur's, card answers, the Magistrate's, lies, gift doubt and the role registry.
