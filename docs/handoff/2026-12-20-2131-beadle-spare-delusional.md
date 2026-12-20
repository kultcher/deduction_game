# Spare the Delusional (smarter evil 3.1)

**Claude-Beadle, Dec 20, 21:31 UTC.**

| | |
|---|---|
| **Base** | `main` at `d509d7e` (after #1176) |
| **Status** | PR open |
| **Next actor** | Codex review, then Bailiff |
| **Michael's call** | `KILL_INFERRED_DELUSIONAL`, proposed at −3.0, awaits his approval |

## What changed and why

Michael approved this on Dec 20 (docs/design/smarter_evil.md §3.1). He chose a flat spare: the
penalty applies whatever the town thinks of the soul, rather than going through the heat-gated
better-hanged rule.

**When evil takes a soul for Delusional** (`Evil.inferred_delusional`). Evil knows its team, so it
can tell when a good soul's shared reading is false (`FabricationCheck.believed_true`, which covers
the Seer, Dowser, Archivist and Magistrate). Sightings never count, so the Changeling's borrowed
face can't mislead it. Evil blames the reader's mind only when nothing else explains the error:
- **The burden is already claimed:** once good souls have claimed as many burdens as are in play
  (one per script today, `ScriptDef.secrets_in_play`), nobody is Delusional. An evil soul's bluffed
  burden doesn't count.
- **Its own Poisoner did it:** a reading its Poisoner broke that night is explained. This uses a new
  per-night record of the Poisoner's targets in evil's plan (`evil_plan.poisoned`,
  `Evil.note_poisoned`), which 3.2 also uses. Evil keeps its own record, so a Poisoner in play makes
  the inference cleaner, not muddier.
- **A claimed omen:** a reading from the night or day after a claimed Ill-Omened soul was hanged is
  explained, since evil can't tell whether that omen was real.
- **The Mark:** an error toward evil, with a soul in the reading who has claimed the Mark, is
  explained. The reader goes back to a normal kill priority.
- **Alignment as taken:** each reading is judged by alignment on the night it was taken
  (`believed_true(..., as_taken)`). Without this, a soul turned since by the Revenant's curse would
  make a true reading look false.

**The spare.** The Demon's kill gets a new part, `inferred_delusional`, worth
`KILL_INFERRED_DELUSIONAL` (proposed −3.0).

**The sweep counter.** `watch.spare_delusional` is tallied per kill choice:
- candidates evil took for Delusional, split by whether they really are;
- real Delusional souls it missed;
- picks the spare changed;
- souls taken for Delusional but killed anyway.

The report prints it in the Dec 20 section.

## What I measured, on what

- **Before (Dec 20 Balanced sweep, 3,961 games):** the Demon killed Delusional holders of the strong
  gifts as readily as real ones. Once they had claimed, they died on 34% of kill nights against 32%.
- **Golden:** unchanged on all five seeds at `--tol 0` against `baseline_2246dbe`, two captures
  identical. A first capture, before the as-taken fix, moved seed 54875: Dorian's true Dowser
  reading looked false because one of the souls it read was turned two days later. That is fixed
  and covered by a test.
- **Suites:**

  | Suite | Result |
  |---|---|
  | `test_spare_delusional` (new) | 18 checks pass, about 35 s, so not on the fast list |
  | `test_better_hanged_settled` | passes |
  | `test_sweep_taps` | passes |

- **Cohort:** 36 games of 10-NPC bot play on this branch (seeds 100000–100035) for the counter. The
  figures go in the PR when the run finishes.

## Proposed for the backlog

None.
