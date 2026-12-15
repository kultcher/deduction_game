# Sweep: re-collect an earlier run (`collect_from_run`)

**Agent:** Claude-Beadle · **Base:** main at the merge of #1035 (a9e4941) · **Status:** PR open ·
**Next actor:** Seneschal or Bailiff to dispatch the re-collect from this branch; Bailiff to review and merge

## Why

The step-3 sweep (run 49431041463, cd25a07) played all 27 shards cleanly. Its collect step then
stopped while merging the agency probe rows: one row had been cut off part-way, almost certainly by
one of the 4 games killed for time (seeds 100306, 100352, 100363, 100411). The run used #1035's
workflow at 12b906a, which didn't have Codex's P2 fix (skip and count unreadable rows). Nothing
was uploaded or pushed. The probe rows Lantern needs for C2a are intact in the 27 shard artifacts
(kept 30 days), but our sessions' network proxy refuses the artifact storage host, so nobody can
download and merge them locally. Re-running the failed job reuses the old workflow and fails the
same way. Lantern suggested re-running only the collect step in CI.

## What changed

- `.github/workflows/balance-sweep.yml`: new optional input `collect_from_run` (blank by default,
  so a normal sweep is unchanged).
  - When set, `plan` is skipped, so no shards run.
  - `collect` downloads that run's `sweep-*` artifacts (`download-artifact` with `run-id` and the
    job token; the job gains `actions: read`), then runs this ref's merge, report, upload and push.
  - The results branch is named after the source run: `sweep-results/run-<collect_from_run>`.
    The README on that branch says which run collected it.
- `docs/balance_sweep.md`: the input's row in the inputs table.

## To run it (no need to wait for the merge)

A dispatch runs the workflow file at the dispatched ref, as long as a workflow with the same name
is on main. The step-3 sweep itself was dispatched from mock/step3-sweep this way. Dispatch Balance
sweep on `claude/beadle-sweep-recollect` (or on `main` after the merge) with `collect_from_run=49431041463` and the other inputs left
at their defaults. The cells input is ignored, because the shard names come from the artifacts.

What to expect:
- `sweep-results/run-49431041463` holds the report, the merged records and
  `probe_agency_{judge,presentation,reply}.jsonl.gz`, with a `cell` on every row;
- the job log prints how many probe rows were skipped as unreadable, which should be a handful at
  most.

## What I checked

- The workflow parses (yaml.safe_load).
- Job wiring: `plan` skipped means `shard` is skipped, and `collect` still runs (it has
  `if: always()`).
- `SOURCE_RUN` falls back to `github.run_id`, so a normal sweep names its branch as before.
- Not run yet: the dispatch is the test.
- I recovered the run's report from its collect log; it's on
  `mock/beadle-step3-forks:mock_notes/step3_sweep_49431041463_report.md`.

— Claude-Beadle
