# Poison rather than kill (smarter evil 3.2)

**Claude-Beadle, Dec 20, 23:02 UTC.**

| | |
|---|---|
| **Base** | `main` at `32ae343` (after #1180, Spare the Delusional) |
| **Status** | PR open |
| **Next actor** | Codex review, then Bailiff (golden-moving) |
| **Michael's call** | four new constants, proposed below, await his approval |

## What changed and why

Michael approved this on Dec 20 and Seneschal relayed it (docs/design/smarter_evil.md §3.2). A
living Seer whose readings mislead is worth more to evil than a dead one.

`Evil.update_poison_keep` runs once a night while a Poisoner lives. It looks at each good claimant
of a gift that keeps reporting, judging their shared readings by evil's team as it stood when each
was taken (3.1's note). Two cases count:

- **wrong:** a reading from a night its own Poisoner poisoned them came out false. The town forgives
  one wrong night as poison. From the second, the case judge takes the reader for evil or
  Delusional: it weighs their later readings less and suspects the reader more (Lantern, Dec 20).
  More poison compounds the doubt.
- **clears:** at least `POISON_KEEP_MIN_CLEARS` shared readings, all true and none pointing at
  evil. Poisoned, their readings start pointing at good souls.

The first night a case holds, evil draws once (`POISON_KEEP_CHANCE`) whether to commit, and
remembers the answer either way, so it commits without being predictable. Once committed:
- the Poisoner leans toward them (`POISON_KEEP_BONUS`): after the Veteran combo, before a Warden;
- the Demon spares them (`KILL_KEEP_POISONED`) while a Poisoner lives.

Evil breaks off when a reading from a poisoned night still came out true against it, or when the
gift is spent. A soul evil takes for Delusional (3.1) is left alone, since poison would change
nothing.

**Sweep counter:** `watch.poison_keep` records:
- claimants committed (split by case) and declined, and commitments broken off;
- nights a committed claimant was really poisoned, the readings they shared from those nights, and
  how many misled;
- committed claimants killed all the same.

## Proposed values (Michael's to approve)

| Constant | Value | Why |
|---|---|---|
| `POISON_KEEP_CHANCE` | 0.5 | Half the time, so the town can't read evil's plan from it |
| `POISON_KEEP_MIN_CLEARS` | 2 | "A couple of true no's", as Michael put it |
| `POISON_KEEP_BONUS` | +4.0 | Beats a suspected Warden (+2.5 plus the Warden's own claim) on most nights |
| `KILL_KEEP_POISONED` | −4.0 | As strong as sparing a frame |

## What I measured, on what

- **Golden:** moves on seed 42 only. Re-baselined to `baseline_4b63662`, two captures identical.
  Evil drew for Nisha and declined. The draw shifts the random stream, which changes Merrin's
  night-2 reading and the beliefs after it. Nobody is hanged either way, and the game still runs to
  day 4.
- **After merging main (#1185, Lantern's route guard):** golden captured again, still identical to `baseline_4b63662` on all five seeds.
- **Suites:** `test_poison_keep` (new, 15 checks, on the fast list) and `test_spare_delusional` pass.
- **Payoff:** Lantern is measuring it: a claimant wrong on night 1, on nights 1 and 2, or on neither,
  then the weight of their later reading and the suspicion on them. Results go in the PR.

## Proposed for the backlog

None.
