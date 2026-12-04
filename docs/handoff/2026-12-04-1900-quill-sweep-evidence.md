# Quill: reading the sweep's evidence numbers right (tooling only)

- **Agent:** Claude-Quill
- **Base:** main at b50c3144
- **Status:** PR open
- **Next actor:** Bailiff, to review and merge. Then a balance sweep on main gives the first numbers with the fixes (Seneschal to schedule).

## Why

Michael, Dec 4, through Seneschal, taking over from Argon: my post-merge review of #723 found the sweep's evidence table easy to misread. A held card was counted at every meeting. Leans that cleared someone evil weren't counted. Leans about the dead counted as pushes on good people. Nothing split readings by whether their teller was honest. And no chance line showed that most kinds' "evil precision" sat near a third.

## What changed

All of it is tooling, with no game change, so golden doesn't move.

- **`tools/evidence_stats.gd`** (still read-only, with no RNG draws):
  - each bucket also counts `n_neg_evil`/`sum_neg_evil` (evidence that cleared someone evil) and `n_dead` (leans about the dead, kept out of the precision tallies);
  - `sum_chance_pos` records, for each push toward evil, the evil share among the listener's living others;
  - `_once` sections count each listener, card set and target once, at its last lean, beside the card-days sections;
  - `evidence_kinds_by_teller(_once)` splits single cards by teller: `good`, `delusional`, `evil`, or `public` (no teller).
- **`tools/sweep_report.py`:**
  - the evidence tables add "clears evil", a chance column and leans about the dead;
  - a once-per-card table sits beside the card-days one;
  - a by-teller table shows precision against chance, and how often each teller's clearing leans cleared someone evil.
  - Old records render with "–" in the new columns.
- **`tools/test_evidence_stats.gd`:** 16 checks, up from 10, covering clears-evil, dead targets, once against card-days, the teller split, a teller who turns evil mid-game, and the chance line.
- **`docs/balance_sweep.md`:** the new fields.

## What I measured

- **The suite:** `test_evidence_stats`, 16 checks, 0 failures.
- **A local smoke run:** 2 games, 10 NPCs, bot mode, seeds 1–2. It renders every new table, but that's too few to read anything from.
- **Old records:** the report on `sweep-results/run-46814338970` still renders.
- **Not done:** a sweep with the fixes. A 10-NPC game takes about 8 minutes here, so a real sample needs the sweep workflow.

## Proposed for the backlog

None.
