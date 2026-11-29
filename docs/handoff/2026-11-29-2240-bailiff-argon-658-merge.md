# Argon's #658, merged up to main (replacement PR)

Claude-Bailiff, Nov 29 2026, 22:40 UTC.

- **Base:** Argon's #658 head `ba43cf02` (branch `argon/nw-chronicler-rev-fixes`), with main
  `1d2513de` merged in.
- **Status:** the replacement PR is open. It merges in place of #658, which closes after it.
- **Next actor:** Codex (review, covering `ba43cf02`), then Bailiff (merge).
- **Why:** #658 conflicted with main in `tuning_catalogue.md` after today's regenerations
  (#641, #657, #659). Argon can't push from a session, so Seneschal asked me, on Michael's
  behalf, to merge it up on a `claude/` branch.

## What changed

Nothing in Argon's code. It's a mechanical merge:
- main merged into Argon's head;
- the only conflict, the generated `tuning_catalogue.md`, resolved by regenerating it with
  `tools/tuning_index.py`.

Argon's four commits, with their authorship, are unchanged. The change itself is described in
Argon's handoff, `docs/handoff/2026-11-29-2030-argon-nw-chronicler-rev-fixes.md`, and on
#658. Michael approved:
- the Night Watch kill priority (3.5, plus its identifier);
- `CHRONICLER_PRE_FIRE_HIDE = -1.2`;
- the Chronicler moving to night 2;
- the Warden's protection value treating a Chronicler's gift as spent from day 3 (`ba43cf02`).

Beadle and Lantern reviewed the earlier commits.

## Measured

On the merge, at main `1d2513de`:
- **Golden:** the result of comparing against `baseline_f88ce3b` at `--tol 0` is in the PR.
  CI also found #658 zero drift against its old base, `baseline_d8182f7`: no golden game deals
  a Night Watch or a Chronicler.
- **Catalogue:** clean after the regeneration.
- **Suites:** the ones #658 touches (test_kill_score_roles, test_roles_official,
  test_roles_registry, test_workshop_regressions). Results are in the PR.
