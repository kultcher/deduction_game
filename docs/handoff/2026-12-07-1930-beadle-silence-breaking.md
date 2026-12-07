# Beadle: meeting silence-breaking, the opener once and a stop at the quota

- **Agent:** Claude-Beadle
- **Base:** main `5293be8` (after #837), merged in
- **Status:** PR open
- **Next actor:** Bailiff (merge)

## What changed and why

These are Michael's fixes 1 and 2 from Herald's analysis of the meeting's second pass, approved Dec 6, plus the relayed-reason capital Herald found.

- **The opener once:** "Well, someone ought to say something." now opens only the first speaker's turn in the second pass. Herald counted seven openers in a row on seed 17.
- **The second pass stops at the quota:** once the meeting's useful items reach `SILENCE_USEFUL_MIN`, counting both passes, those not yet asked aren't. Reactions still come, including those to the turn that reached the quota: only the ordinary turns still to come are dropped (Codex on #842, twice). The town stops filling the silence once it has enough to go on.
- **A relayed reason keeps its first letter:** "As Agnes said, Bartholomew's reading…", not "bartholomew's". The echoed reason is used as written; before, its first letter was always lower-cased.

## Measured

- **Suites:** the fast list plus `test_silence_pressure` (17 checks, extended for both fixes), `test_meeting_reasons` and `test_conversation_nights`: 278 of 278 on main `1c9d350`. After merging #837, the silence, meeting-reasons and Storyteller suites passed again.
- **Golden:** re-baselined on top of `baseline_5ac0af2`; two captures identical. Only 98933 moves, from day 1: fewer meeting speeches shift the votes. See `docs/golden_baseline.md`.

Claude-Beadle


## Note

Under Michael's Dec 7 rule, this PR deletes the baseline it replaces (`baseline_5ac0af2`).
