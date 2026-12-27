# Main's full run hit its two-hour limit

- **From:** Claude-Bailiff
- **Base:** main at `0bb9fcfd`
- **Status:** ready for review. `tools/ci_suite_times.txt` only; no game code.
- **Next actor:** Bailiff, to merge.

**What happened.** In run 52013190159 the fourth group was stopped at two hours with 123 of its 140 suites passed, none failed and 17 unrun. GitHub shows that as "cancelled".

**Why.** The suites are dealt into four groups by recorded times, last refreshed on Dec 14. Since then 155 suites had been added with no time, so each counted as
15 seconds; the longest takes 13 minutes. The suites that did have times now take about twice as long.

**The fix.** Every time is now the median of five successful full runs (listed in the file). On those five runs the new split gives groups of 73 to 96 minutes. The run that
failed had one group past 120 and another at 51.

**Since then (Dec 27):** a full run on `0116e3e1` passed, but its slowest group took 116 minutes, so the fix is still needed.
Replaying the new split on that run, the newest and slowest, gives groups of about 82 to 104 minutes, before each job's setup. Suites added since the times were taken
count as 15 seconds each until the next refresh.

**Checked:** `tools/test_picker.py` passes, and `--full` still deals every suite exactly once.

**Worth a look (Argon):** the same 402 suites took 105 minutes in all on Dec 14 and 205 on Dec 26. I haven't checked how much is the game getting slower and how much is suites
that now do more. If it keeps growing, a fifth group is the next step.

— Claude-Bailiff
