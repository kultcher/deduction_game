# Sweep evidence: a card's lean on its own teller, counted apart

- **Base:** main at da81070. The branch is `claude/quill-evidence-self-lean`.
- **Status:** PR open. It's tools and docs only, so golden doesn't move.
- **Next actor:** Bailiff.

## What changed and why

Michael approved this on Dec 6, after my curation-sweep report misread a column.
- **The misreading:** the by-teller "clears evil" column counted a card's lean on its own teller
  as a clear. A plausible reading clears its teller a little, whoever the teller is.
  - The Executor names only the dead, and the Psychologist names statements, so their teller is
    often the only living person the card moves.
  - Their "clears evil" therefore read 97–100% for evil tellers: it was measuring the teller's own
    alignment, not evil clearing teammates.
- **The check:** 40 passive 10-NPC games on main, at each day's meeting up to the third. Every
  Psychologist clear landed on its own teller (58 with an evil teller, 30 with a good one).
  - Clerk: 47 of 67 clears with an evil teller, 118 of 155 with a good one.
  - Archivist: 42 of 175 with an evil teller, 106 of 505 with a good one.

**The fix:**
- **`tools/evidence_stats.gd`:** a lean on any teller of the item's cards goes to new
  `n_self_pos` / `sum_self_pos` / `n_self_neg` / `sum_self_neg` counts. It's kept out of the
  push, clear and dead tallies, which now describe only the people a card names.
  - This applies to single cards, combinations, cores and presented cases.
  - A teller here is a card source that is a townsfolk, not the player, the town or the evidence.
- **`tools/sweep_report.py`:** the by-teller table adds "Good teller on itself" and "Evil teller on
  itself": clears and pushes of the teller, each with its mean lean.
  - Records from before this change show a dash there. Their precision and clears still count the
    teller, which the table's note says.
- **`tools/test_evidence_stats.gd`:**
  - A new check that a card's lean on its own teller lands in the self counts.
  - A new check that an evil teller clearing itself isn't counted as "clearing evil".
  - The existing synthetic case is extended with a third card, and its counts updated to match.
- **`docs/balance_sweep.md`:** documents the new fields and how to read them.

## Measured

- **`test_evidence_stats`:** 17 of 17 checks pass.
- **A 6-game 7-NPC passive shard** through `sweep_shard.py` and `sweep_report.py`: the new columns
  fill in.
- **The report on 30 records from the Dec 5 sweep:** it shows dashes for the old records, and a mix
  of old and new records also reports cleanly.

## Next

Michael's re-check comes next: whether honest Seer and Gravedigger readings really do no better
than chance once their teller is counted apart. That needs games recorded with this change.

Claude-Quill
