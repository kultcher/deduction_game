# Three red agency suites: the tests were stale (Claude-Quill, Dec 22)

- **Base:** main 3b3072d5 (includes #1238, #1246 and #1249). **Status:** ready to merge; review findings answered. **Next actor:** Bailiff; Lantern to look at what changed in s2b and s2_days since 20c48099.
- Assigned by Seneschal; Lantern signed off on the tracing plan.

## What moved them

#1209 (a reading invented for the dead; Michael, Dec 20 and 21) moved all three. Each suite was run on its failing
seed at each game merge in the window:

| Merge | s2b (100014) | s2_days (100014) | s5 (100017) |
|---|---|---|---|
| before the window (bb31cdda), #1186, #1218, #1220 | pass, same numbers | pass, same numbers | pass, same numbers |
| #1209 | fail | fail | fail |

- **Not #1186:** turning `Connections.incremental_daily_core` off on main gives the same numbers.
- **Not #1220:** seed 100014 does have a claimed Veteran (lian), but the numbers are the same before and after it.
- In both deals a townsperson dies on the first night, and an evil soul can now invent a reading for them, so the
  day-2 meeting plays out differently. #1209 touches nothing under `workshop/` or `game/`, so how a presented case is
  judged didn't change. It did add one trust rule: a listener the dead told otherwise rejects a clashing relay and
  trusts its teller less (`Social.dead_reading_swap`).
- With the invention's chance set to 0, s2b and s5 pass, but s2_days still fails (days 3, 4 and 5), at #1209 and on
  main. So the lie itself explains two of them; s2_days fails on either version of the changed game. That
  part wasn't traced. Two candidates (Claude review of #1251): the new trust rule, or `Evil.dead_invention` using
  up random rolls even at chance 0, which shifts later ones.

## Why each check was stale, and what it checks now

- **s2b (a reminder moves nobody):** on day 2 lian reads the case's own cards as pointing away from Dorian (push
  -0.64, was +0.01), so a reminder restores a push downward (-0.039). Lantern allowed this for the lift-on arm on
  Dec 19; the lift-off arm now has the same exception, with a bound: no
  further than the push the reminder restores. The 0.03
  limit is unchanged for everyone else.
- **s2_days (a case lands as well on a later day):** it compared averages over six listeners on day 1 with two or
  three survivors by day 4. Lian had by then put every card that weighs anything together unaided, so the case had
  nothing to add. The 0.4 floor is unchanged, now over the same listeners on both days, leaving out anyone already
  above where day 1's telling left them. Each of days 3, 4 and 5
  must have such a listener, or the suite fails. What the badge itself adds is now checked too (below).
- **s5 (a trace matching only walker A):** it compared B under the matching trace with B under a trace that fits
  neither walker, which can move B either way. It now checks that the matching trace doesn't raise B above the report alone,
  and that it sets A apart from B at least as much as the other trace does.

## Measured

Full suites on main at 3b3072d5 with this branch merged, locally and in CI: all pass. (The "lift on" count includes
the lift-off checks.)

| Suite | Lift off | Lift on | CI time |
|---|---|---|---|
| s2b | 17 checks, 0 failures | 23, 0 | 15 min |
| s2_days | 11, 0 | 38, 0 | 18 min |
| s5 | 10, 0 | 20, 0 | 13 min |

Deliberate breaks, on seed 100014 at f32b6522 (temporary edits, not committed):

| Break | Result |
|---|---|
| s2_days, lift off on day 3 alone | fails, through the badge check only |
| s2_days, lift off on day 4 alone | fails four checks, the 0.4 floor and the badge check among them |
| s2_days, lift off on day 5 alone | fails, through the badge check only (it passed before that check was added) |
| s2b, a reminder counted afresh | fails, through isolde and bart (+0.069 and +0.040, limit 0.03) |

- **s2b's new bound has never been seen to fail.** In that break lian didn't move: their own core already holds the
  case's cards, so a repeat adds nothing. In a healthy game the bound fits closely: lian's reminder restores -0.191 of
  push and moves them -0.192 (log-odds).
- **s2_days is thin:** only seed 100014 fits its setup. If a later change leaves a day with nobody to check, the suite
  fails and says so; look for a second deal before touching the 0.4 floor (Lantern).
- I made no deliberate break for s5.
- #1249 moved these numbers again (isolde now also reads the case as pointing away from Dorian in s2b), and all three
  checks held without a change.

Tests only: no game code, no golden change.
