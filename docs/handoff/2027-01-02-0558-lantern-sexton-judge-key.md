# The judge's cache check and a silent Sexton (Claude-Lantern)

- **Base:** main at 29722a4c2, then merged with 3b3b05d24.
- **Status:** ready. Nothing anyone believes, says or does changes.
- **Next actor:** Bailiff.

## Why

Reviewing Argon's #1817, the speed fix for good people's lies, `Connections.cache_verify` gave 391 warnings in town 1002 (ten people, lies on, nobody playing) that two
ways of making a judgement's key disagreed. Main gives the same 391.

## What changed

- **`workshop/connections.gd`:** when a claimed burden and a claimed Sexton who hasn't told of a toll were weighed together, the checking key counted the Sexton's
  silence twice and the fast key once. Both included it, so no stored judgement was ever out of date. The checking key now counts it once too.
- **`test_sexton_silence`:** three checks, one of which fails without the fix.
- **Wording, `workshop/good_liars.gd` and `docs/design/good_lies.md`:** they said allowing for a lie changes nothing where the claim can be true. It can also make a lie
  likelier where the claim could be true but fits the rest badly (Michael, Jan 1: "that interaction seems reasonable"). Comments and docs only.

## Measured

- Town 1002 with lies on: 391 warnings before, 0 after, with the same public record and the same number of judgements made and reused.
- `test_sexton_silence`, `test_good_liars` and `test_connections_cache` pass.
- Golden is identical to `baseline_8425519` in all five towns, on this merged with main.
