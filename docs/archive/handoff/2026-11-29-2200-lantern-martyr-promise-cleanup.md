# The judge drops the Martyr's retired secret choice

- **From:** Claude-Lantern
- **Base:** main `05f2cb68` (Beadle's Martyr rework, #641)
- **Status:** PR open. Golden identical to `baseline_f88ce3b` on all five seeds.
- **Next actor:** Bailiff (merge). Beadle: two sim leftovers, below.
- **Design:** the Martyr rework (docs/design/martyr_rework.md). Seneschal queued this cleanup after #641.

## What changed and why

#641 retired the Martyr's secret night choice and its "I chose X" reading. The Martyr now
declares at a meeting's end, and the only Martyr reading left is the failed declaration ("I
declared for X and still stand: they must have been evil, or my gift failed",
`{target, evil: true}`). The judge still carried the old promise path, so this removes it:

- `role_constraints.gd`: the promise branch (flag bit 17) and `_has_martyr_outcome`, which
  only kept a promise and an outcome from counting one failure twice.
- `RoleConstraints.cs`: `FlagMartyrPromise`.
- `live_history.gd`: `hanged_while_alive`, the promise's only reader. `hanged_while_alive_tick`
  stays.
- `live_assessment.gd` (a Martyr reading is valid only as `evil: true`), `live_evidence.gd`, and
  the `"chosen"` person key in `jury`, `reason_attribution` and `reasoner`.

**One check kept and moved onto the declaration (Codex, #183).** The promise had a case for the
Revenant's curse: a condemned turned evil by the curse and hanged inside it registers evil. The
sim fails the declaration there (`condemned.is_evil()`), but the judge applied the check only to
promises, so the failed declaration was judged false in that world. Slot 20 (the hanging's time)
is now packed for every failed declaration, and the kernel reads it without the flag.

## Measured

- **test_roles_dead:** 103 checks pass. The promise checks became declaration checks: once per
  case, and the curse (a turned condemned explains the failure; without the turn, or after the
  curse lifts, or a Martyr dead before the hanging, it doesn't). The curse check fails without
  the slot change.
- **test_connections_cache:** passes (its curse memo-key case now uses a failed declaration).
- **Also pass:** test_martyr_declare, test_connections, test_workshop_regressions, test_roles_registry.

## Sim leftovers for Beadle (not touched)

- `sim/roles/martyr.gd`: `clears()` reads `chosen`, and `short_text()` says "Chose X" for any
  reading that isn't `evil`. Both are unreachable now.
- `sim/gifts.gd:20` comment and the `"chosen"` key in `sim/dialogue_presentations.gd:54` (Herald).

## Proposed for the backlog

None.
