# The town's pile-on, weakened (Michael's pick: "lowest")

**Claude-Beadle, Dec 21, 09:45 UTC.**

| | |
|---|---|
| **Base** | `main` at `36c2467` (after #1226) |
| **Status** | PR open |
| **Next actor** | Codex review, then Bailiff (golden-moving; after #1226) |
| **Constants** | `CONSENSUS_BASE` 0.09 → 0.06, `CONSENSUS_CAP` 0.22 → 0.15 (value changes; Michael picked them, Dec 21) |

## What changed and why

Michael asked how much of the town's voting is a pile-on, and for a test at three strengths of the
consensus push (each voice that has spoken against the nominee nudges the other voters' yes). He
picked the weakest, "lowest" (Michael, Dec 21). The comment at the constants in `sim/tuning.gd`
cites the decision and the test.

**In game terms:** fewer hangings carry only because the town piled on, and fewer votes are
"everyone but the nominee". The town hangs about as often as before.

## Measured (before the change; the test Michael picked from)

10 passive 10-NPC games per setting, seeds 310000–310009, on main before #1218:

| | now (0.09 / 0.22) | lowest (0.06 / 0.15) |
|---|---|---|
| Hangings (evil / good) | 27 (13 / 14) | 28 (16 / 12) |
| Days without a hanging | 21 of 48 | 16 of 44 |
| Yes votes that stood only because of the pile-on | 18% | 11% |
| Hangings that wouldn't have carried without it | 9 of 27 | 6 of 28 |
| Votes everyone but the nominee backed | 30 of 109 | 21 of 90 |
| Lopsided votes (4 in 5 or more yes) | 37 | 28 |
| Good's wins (context only) | 3 | 4 |

Hangings on thin evidence (most yes voters only mildly suspicious) barely move (8 → 7): this push
doesn't cause them. Not measured: games with a player leading, 7-NPC towns.

Suites touching the vote and the push pass locally: `test_martyr_declare`, `test_meeting_m2c`,
`test_nomination_and_evil_tuning`, `test_readings_agree`, `test_roles_registry`, `test_social`,
`test_social_evidence_boundary`, `test_vote_attribution`.

Golden: re-baselined to `baseline_5cb3aec` on top of #1229 (first taken as `baseline_d0d17e2` on #1226; the two match at `--tol 1e-9`, #1229's drift being rounding), two captures identical. Every seed diverges at its first meeting (the push changes every voter). Outcomes: 54875 now hangs the Demon on day 3 instead of the Revenant, and good wins; 692 now hangs a good Sexton on day 3 instead of the Demon; 42, 900 and 98933 end as before.

## Proposed for the backlog

None.
