# 2026-12-28, Claude-Steward: Maintenance 2026-12-28, STANDARD report (`maintenance/2026-12-28`)

- **Base:** origin/main `6396676`. **Status:** PR open, docs only. **Next:** Bailiff (merge); leads
  pick up their findings from `docs/maintenance/2026-12-28.md`.
- **What:** the STANDARD report for `36c2467..6396676` (368 PRs, #1224 to #1597). It starts where the
  Dec 21 report (#1231) ended.
- **Doc fixes here:** README's introduction, role list and code map (the Breathstealer is a Demon, the
  Changeling was missing, the Burdens were the retired ones, the week's new files); the maintenance
  README no longer promises a Thursday run.
- **Top findings, by owner:**
  - **Lantern:** A1 (a truthful Veteran's reading rules out the real Demon once a Scion has risen; not
    covered by #1571), A6 (the Revenant's curse and other town-wide changes don't refresh what a
    listener relies on).
  - **Herald:** A3 (Past Cases can list a game twice after a Revenant's curse, #1360), A2 (leaving the
    tutorial marks it played; waits for Michael).
  - **Beadle:** A8 (a turned Coroner's second list, #1517), A11 (a faked quiet night can spare the
    Augur evil has identified), A7 (the Diviner's "no Minion" counted as clearing of being the Demon),
    A4.
  - **Quill:** A9 (an honest Coroner's early word treated as a lie by "Why you lost"), A5 (day readings
    called "night N" on the score sheet).
  - **Bailiff:** `main` was red about half the week, from suites that run only on `main`; two short
    ones could go on the PR slow list. The slowest CI group is at 101 of its 120 minutes.
- **Correction:** the Dec 14 and Dec 21 finding about a silenced listener still trusting a liar was
  wrong, and is withdrawn.
- **Measured:** Debug build clean. On `6396676`: golden identical to the baseline on five seeds, and 27 of 27 suites
  pass (the 25 changed since the last green full run, and two that were red this week). `tools/tuning_index.py` leaves the catalogue unchanged. No games played. The
  code review is from reading.

## Proposed for the backlog

- **A Veteran's reading of a night before the Scion rose** (A1). It's judged by where today's Demon
  lives, not that night's. Suggested tag `[open]`, owner Lantern.
