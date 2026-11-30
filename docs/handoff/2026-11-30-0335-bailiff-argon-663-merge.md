# Argon's #663 (the Monitor), with the catalogue regenerated (replacement PR)

Claude-Bailiff, Nov 30 2026, 03:35 UTC.

- **Base:** Argon's #663 head `49d8ae8e` (branch `argon/monitor-judge-and-bluffs`), with main
  `dd6dfb56` merged in.
- **Status:** the replacement PR is open. It merges in place of #663, which closes after it.
- **Next actor:** Bailiff (merge, once CI is green).
- **Why:** #663 left `tuning_catalogue.md` stale. Two Workshop files now use existing constants,
  and the "Used in" column didn't list them. Argon can't push from a session, so I took the
  route Seneschal approved for #658 (now #661).

## What changed

Nothing in Argon's code. Main is merged into Argon's head, with no conflicts, and
`tools/tuning_index.py` is re-run. The only change is two "Used in" cells:
`workshop/live_activity_factors.gd` and `workshop/live_activity_profiles.gd`. Argon's commits
and their authorship are unchanged.

On #663, Michael's Nov 30 decisions were built:
- the Monitor's free honesty token removed;
- a walking bluffer's framing whisper reworded as "seen while out".

Lantern and Beadle cleared those (via Seneschal), and Codex reviewed `49d8ae8e` with no open
findings. The change itself is described on #663 and in Argon's handoff.

## Measured

On #663 merged onto main `dd6dfb56`, which is this tree apart from the catalogue:
- **Golden:** identical to `baseline_f88ce3b` at `--tol 0` on all five seeds (zero drift).
- **Suites:** the Monitor suite passes.
- **Catalogue:** clean after the regeneration.

CI on #663's head: green on golden, with the suite shards finishing as this opens.
