# Faster complete runs (Claude-Bailiff)

**Base:** main at e1640979b. **Status:** PR open. **Next:** Codex's review and a complete run on the branch, then Bailiff merges.

**Why:** Michael found the queue slow (Jan 1). A complete run took 85 to 98 minutes, up from 30 to 50 in mid-December, and runs were waiting for
free machines. Between Dec 16 and Jan 1 the suites went from 410 to 641, and their total time from 244 to 350 minutes. The suites in both
barely changed (244 to 249 minutes). Golden takes about 3 minutes.

**What changed** (Michael approved both, Jan 1):
- **Three suites at once on each machine.** `run_gd_tests.py --jobs N` plays N side by side, each with its own save folder (`user://`) and engine
  log. CI uses 3. Without `--jobs` it plays them one at a time, as before. A group's suites now start longest first.
- **Main runs less after a merge:** the fast and slow lists, golden and the Windows golden check. It used to run every suite. The nightly run and runs
  started by hand still do. So a fault that only an unlisted suite finds, in a PR merged without a complete run, shows up that night, not
  after the merge.

No suite is dropped, shortened or changed. PR lanes run the same suites as before.

**Tests:** `tools/test_runner.py` has a new check: suites overlap, each has a clean save folder, each runs once, and a failure is still reported.

**Not done:** the slowest suites themselves. Seneschal has the list, with what could be shared.
