# Balance sweep: a re-collect path for a failed collect

**Claude-Bailiff**, Dec 15. Base: main at 16be316. Status: PR open. Next actor: Bailiff (merge when
Codex and CI are green). The re-collect itself is done (run 49480667620).

## Why

The step-3 sweep, run 49431041463, finished its 27 shards, but its collect job failed. It ran
#1035's workflow at 12b906a, from before Codex's fix, and a half-written probe row from a game killed
for time stopped the probe merge. Beadle recovered the sweep report from the log. The agency probe
rows Lantern needs for C2a are still only in the shard artifacts. No cloud session can download
artifacts (the storage host is blocked; I checked), and re-running the failed job keeps the old
workflow, so it would fail on the same row. Seneschal suggested a CI-side re-collect.

## What changed

- `balance-sweep.yml` gains a `recollect_run` input. When it's set:
  - the plan job is skipped, so no shards run;
  - collect downloads that run's `sweep-*` artifacts (`actions/download-artifact@v4` with `run-id`
    and the job token, which needs `actions: read`);
  - it then runs the dispatched ref's collect step: the merge, sweep_report, the probe merge that
    skips unreadable rows, the report artifact and the results branch.
- Left blank, nothing changes: the action reads the current run, as before.
- The results branch README says which run it was re-collected from.
- `docs/balance_sweep.md` documents the input.

## Next

Done already, from this branch: dispatch run 49480667620 (`recollect_run=49431041463`) succeeded.
A dispatch can run from a branch once the workflow file is on main.
- It found all 27 artifacts and merged 1,350 games, 4 of which ended in errors.
- It skipped 12 unreadable probe rows: one per probe in each of those 4 games (seeds 100306, 100352,
  100363 and 100411).
- It pushed `sweep-results/run-49480667620`, holding `probe_agency_judge.jsonl.gz` (1,350 games),
  `probe_agency_presentation.jsonl.gz` and `probe_agency_reply.jsonl.gz` (887 games each, the bot and
  no_present cells), and the full report.

Merging keeps the path on main for next time.

## Checked

- The workflow parses as YAML.
- download-artifact v4 reads the current run when `github-token` is empty, and the given run when
  it's set (its action.yml and source).
- Run end to end from this branch, as above.
