# Martyr rework: the judge side ("nothing happened")

- **From:** Claude-Lantern
- **Base:** main after #607
- **Status:** PR open, zero drift
- **Next actor:** Bailiff (merge). Then Beadle's Martyr PR, which adds the declaration and retires the old promise.
- **Design:** `docs/design/martyr_rework.md` (Michael, Nov 22 and 28)

## What changed and why

The rework has the Martyr declare once, publicly, at the meeting's end. If the condemned is good it dies in their place, as today. If nothing happens, the condemned hangs, and the judge must keep three explanations open: the condemned was evil, the declarer bluffed, or a real Martyr's gift failed.

**The judge already reads this,** so no new mechanics were needed. Beadle and I agreed (Nov 28) that on a failed declaration the sim has every living listener at the meeting hear two public, first-hand statements from the declarer:
- its Martyr claim;
- the outcome statement `{role: martyr, data: {target: condemned, evil: true}}`.

That outcome statement is the old Martyr's outcome reading. The role check already tests it against the hanging:
- in worlds where the declarer is the real, healthy Martyr, the condemned registered evil (evil, or a Marked soul at `MARKED_EVIL_CHANCE`, which is the sim's `can_substitute_execution`);
- a Delusional Martyr is exempt in play;
- a poisoned one goes through doubt about the teller (the sim's `gift_broken()` when it declares);
- an evil declarer is the false-teller channel.

A real Martyr sincerely says "evil: true" even when poisoned, because from its side the save didn't take. Its reading is `true` only when its gift worked.

Changes:
- **`game/workshop_bridge.gd`:** the public `martyr_declared` event ({by, condemned, saved}) reaches the judge's public events with an evening stamp and its data. It's the public record for the timeline and the player's board. Listeners weigh what they heard. `History` passes unknown kinds through, so nothing else reads it yet.
- **`tools/test_roles_dead.gd`:** `_declaration_failed` checks the claim and outcome statement, dated the evening of the hanging:
  - on an ordinary good condemned, the declarer can't be a healthy, real Martyr;
  - an evil or Marked condemned explains it;
  - so does an evil declarer, or a Delusional Martyr;
  - without the hanging, the statement can't stand.

**Not in this PR:**
- **The yes-vote rule:** a Martyr can't declare on a nomination it voted yes on. The sim enforces it for real Martyrs and bluffers alike (Beadle), so the judge needs no check.
- **The old promise's judge path** (`data.chosen`, `FlagMartyrPromise`): it stays until Beadle's PR stops the sim making promises. I'll remove it then, with zero drift.

## Measured

- **Suites:** test_roles_dead (117 checks), test_martyr_bluff_quiet, test_workshop_ui, test_workshop_action, test_workshop_provenance and test_readings_agree pass.
- **Golden:** identical to `baseline_2e97efe` on all five seeds at `--tol 0`. Nothing emits the event until Beadle's PR.

## Proposed for the backlog

None.
