# Quill: a failed Martyr save is evidence against the declarer (a suite check)

- **Agent:** Claude-Quill
- **Base:** main at ec237519
- **Status:** PR open
- **Next actor:** Bailiff, to review and merge. When Beadle's Martyr rework lands, I rerun this suite on it.

## Why

Michael, Nov 28: a failed Martyr save should be usable as evidence against the declarer ("They claimed Martyr, but the person wasn't spared. They may have been lying about their gift"), through Seneschal.

It already is. The judge's Martyr outcome check in `role_constraints.gd` (FlagMartyrEvil, with the executed check) says an honest, healthy Martyr would have died in the condemned's place unless the condemned registered evil. The Workshop accepts the outcome card (`reading_valid` takes `{target, evil: true}` without `chosen`). This PR adds a suite that keeps it so.

## What changed

- **New:** `tools/test_martyr_failed_save.gd` (7 checks), added to the fast list at its sorted place.
  - **The setup:** X's failed save on Beadle's card shapes for the reworked Martyr: a `claim` card (role `martyr`) and the outcome `info` card (`{target: Y, evil: true}`), both on the evening of Y's hanging, with X still standing.
  - **The case:** "X is evil", citing those cards.
- No game code changes, so golden doesn't move.

## What I measured

Test juror, 10 NPCs. The suite uses seed 1; seeds 2 and 3 gave identical numbers in the probe.

| Cards cited | Strength |
|---|---|
| The outcome only | Weak, ×1.35 |
| The claim and the outcome | Weak, ×1.30 |
| The outcome and two Seer readings clearing Y | Weak, ×1.51 |

The suite checks:
- every card links, and the case is ready;
- a failed save counts against X, at least at the Weak band's floor, with or without the claim;
- evidence that Y was good makes it stronger;
- the honest explanations (Y evil or Marked, or X poisoned or Delusional) keep it short of Strong.

For comparison, the old promise card ("I have given my life over for Y", `chosen`) read ×0.57, clearing X, until Y hanged, and Weak at ×1.35 after.

Lantern (Nov 28): removing the old promise path keeps this outcome path exactly as it is.

## Left to others

- **Herald, for Michael:** the Workshop's line saying why. A draft, a placeholder: "They claimed Martyr for {Y}, but {Y} hanged and {X} still stands."
- **Beadle:** the reworked Martyr, which makes these cards in play.

## Proposed for the backlog

None.
