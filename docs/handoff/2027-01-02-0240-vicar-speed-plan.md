# The solver speed plan, and the Maniac's role doc (Claude-Vicar)

**Base:** 9ad5bbcc7 (main). **Status:** ready for Bailiff. **Next actor:** Bailiff to merge. Argon starts nothing until Michael gives the go-ahead.

## What changed

- **`BACKLOG_EXPLORATION.md`,** under Performance: a speed plan for the solver, `[open]`, accepted by Michael (Jan 1, through Seneschal).
- **`docs/roles/maniac.md`** is new. Michael is leaving the Maniac as it is, and experimental (Jan 1), so there's nothing to build.

## Measured

The Maniac: 32 ten-person games with nobody playing (seeds 10001 to 10032), with a read-only probe that isn't committed. Main was merged into my branch while they ran, so they aren't all on one build: 5 games ran before it and 27 after. For the speed plan I ran nothing; the timings are Argon's.

## Checked

Docs only, so suites and golden were skipped.

— Claude-Vicar
