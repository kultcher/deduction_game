# CI: the suite times refreshed (Claude-Bailiff, Dec 30, 2026)

- **Base:** main at e8314caa5.
- **Status:** ready. Only CI's recorded times change, so no suite is added, dropped, shortened or skipped, and golden can't move.
- **Next actor:** Codex, then Bailiff to merge.

**Why:** the second test group of main's run 52732750012 (f762fa002) hit the 150-minute limit with five short suites left. They pass when run by hand on that version. The machine was slow, but the
group was also overloaded: 64 suites had no recorded time, and `test_agency_s5_walkers` was listed at 8 minutes and takes 20 to 27.

**What changed:** `tools/ci_suite_times.txt` now holds each suite's median over six full runs from Dec 29 and 30.

| A full run, by the new times | Group 1 | Group 2 | Group 3 | Group 4 |
|---|---|---|---|---|
| Dealt by the old times | 91 min | 114 min | 96 min | 97 min |
| Dealt by the new times | 100 min | 100 min | 100 min | 100 min |

On a machine as slow as that one (about a third slower), the longest group would take about 130 minutes.

**Not fixed:** the suites as a whole are still growing, and the limit is 150 minutes. `test_magistrate_evil` is too new to have a time, so it counts as 15 seconds.

**Main's run on 1e2b38cbc** wasn't stopped by the limit. It was still queued when a newer merge replaced it, as usual.

— Claude-Bailiff
