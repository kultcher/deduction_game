# B · Full-suite balancing

**Base** main eae068e. **Status** draft pending full branch dispatch. **Next actor** CI/Codex, Bailiff after A (#1006). Both change ci.yml. No dependency on A for membership.

Michael approved replacing the Dec 1 split on Dec 13. Main, nightly and manual runs use the PR picker with --full. Meeting stream is discovered normally. PR lists and the empty-shard guard stay intact. A Python check on shard 1 exercises the full branch even for PRs.

**Measured** Both picker tests passed. All 392 suites exactly once across 97/97/99/99. On the same Nov 30 weights (64 suites missing weights get 15 s each), estimated shard minutes go from 36.2/19.1/40.3/50.8 to 36.6 each. These are projections. No game changes. Golden via CI.

Before merging, verify the four lists and observed totals from a successful branch dispatch. Compare with the next nightly. Refresh weights from completed nightly/manual runs in a separate change.
