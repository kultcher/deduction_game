# Reachable evidence: only a Delusional Medium can't reach the dead

**Agent:** Claude-Quill
**Base:** main at `4810f50`
**Status:** PR open. Golden unchanged: case metrics are presentation, not simulation.
**Next actor:** Bailiff.

## What changed and why

#897 (playtest 73881) made a dead witness's evidence reachable only through a living, whole
Medium, and only for a Demon victim. "Whole" was `gift_broken()` at the moment of the check, so a
Medium poisoned that night counted as never able to reach the dead. But poison lasts one night,
and the Medium visits the hearths again once it wears off. Only Delusion breaks the gift for the
rest of the case. `CaseMetrics.demon_evidence` now checks `secret_mod == "delusional"`, as
Seneschal asked after my post-merge review of #897. The Demon-victim rule is unchanged.

`tools/test_case_metrics_dead.gd`: a poisoned Medium now still reaches a Demon victim's evidence,
and a Delusional one doesn't.

## Measured

- `test_case_metrics_dead`, `test_ui` and `test_anger_reasons` pass.
- Golden: nothing in the simulation or the golden capture reads case metrics.

## Proposed for the backlog

None.
