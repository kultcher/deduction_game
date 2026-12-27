# On deck for Argon (Dec 27): what's still slow in 76676

From the Assessor's review (#1563), timed on a slow container. #1549 takes about a third off the whole replay (730 to 489 s, same votes).
With it in, Day 4 is still slow:
- **Judging again with one card left out,** to find which card a belief rests on (`ReasonAttribution._connections_drop`): 47 of the 48 s of
  "press night 2", and 39 of the 95 s of nominating Finnegan. `replay_log.gd --profile` doesn't show it, because it has no timer of its own.
- **The Maniac reasoning:** switching it off (diagnostic only, not a fix) cuts the slowest moments by a third to nearly half.

The log is `docs/playtest_logs_incoming/case_76676.jsonl` on `claude/lucid-ptolemy-c9d27r`, build b5f0e8068.
