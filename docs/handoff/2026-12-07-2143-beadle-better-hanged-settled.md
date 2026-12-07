# Better hanged than killed, and a near-unanimous vote settles the block (Michael, Dec 6)

- **Agent:** Claude-Beadle
- **Base:** main with #842, #846, #849 and #851
- **Status:** PR open. Golden unchanged (identical to `baseline_7f772c1`), so there is no re-baseline.
- **Next actor:** Bailiff. Michael: watch `KILL_BETTER_HANGED`.

Part of Michael's Dec 6 systems batch. The Warden-over-Veteran and once-a-day Town Hall parts
went in #846; the Revenant votes come in a separate PR.

## What changed

**1. Better hanged than killed (`sim/evil.gd`).** When the Demon picks its kill, someone the town
is on the way to hanging is worth less to it. "On the way" means one of:
- they have claimed a burden before the town (a public `burden_claims` entry);
- a shared Rumormonger reading names them.

That person's score drops by `KILL_BETTER_HANGED` × the town's heat on them (`room_heat`). The
drop is −1.5 at heat 0.5, like a known Ill-Omened holder's. Below `KILL_BETTER_HANGED_MIN_HEAT`
(0.35) nothing changes, so a trusted gift-holder stays a target. The term is logged as
`better_hanged` in the kill choice's parts.

**2. A near-unanimous vote settles the block (`sim/mind_meeting.gd`).** Once whoever is on the
block had `NOMINATION_SETTLED_SHARE` (0.8) of the voters (the living and the Demonologist), a
good NPC needs `NOMINATION_SETTLED_DAMP` (0.3) more conviction than usual to put up a rival. Evil
rescuing its Demon isn't affected.

This hold is the last of the nomination gates. An NPC that would rather hang whoever is on
the block, or that waits a day on a lie told about it, wouldn't have nominated the rival anyway,
so it records no wish (Codex on #854). An evil member's wish comes from its good self (the
shadow nomination), so it never says it wants its Demon or a teammate hanged; a wish against a
good soul it may voice, as cover (Codex on #854).

An NPC that wanted someone else hanged but held back says so, once a meeting, when the
nominations run out. It uses Michael's line, under voice key `settled_on_block`:

> "I think we should be hanging X, but looks like the town is set on Y."

**Constants (all four new, approved by Michael):**

| Constant | Value | Note |
|---|---|---|
| `KILL_BETTER_HANGED` | −3.0 | Michael finds this a bit strong, so it is one to watch |
| `KILL_BETTER_HANGED_MIN_HEAT` | 0.35 | |
| `NOMINATION_SETTLED_SHARE` | 0.8 | |
| `NOMINATION_SETTLED_DAMP` | 0.3 | |

`tuning_catalogue.md` is regenerated.

## Measured

- **Fast suites:** all 280 pass on main with #842 and #851 merged (Linux), including the new
  `tools/test_better_hanged_settled.gd` (10 checks, in the fast list).
- **After the Codex fix, with #849 merged in:** the new test (now 13 checks),
  `test_silence_pressure` and `test_meeting_reasons` all pass.
- **Golden:** two captures were identical to each other, and to `baseline_1b60fa1` on all five
  seeds, at `--tol 0`. After the Codex fix and #849, a capture is identical to `baseline_7f772c1`
  on all five. Neither rule changes a golden game:
  - no golden Demon faces a heated burden claimant at a kill;
  - no golden meeting has a rival nomination held back by a settled block.
- **How often the Demon passes someone over:** an 80-game passive run (seeds 100000–100079, 10
  NPCs) is in progress. Interim, after 10 games:
  - of 35 kill nights, the term applied on 4 and changed the Demon's pick on 1;
  - the final count follows in a separate handoff when the run ends.

## Not measured

- How often the settled block holds back a nomination in real play. Passive play rarely brings a
  near-unanimous vote, so this needs an active-player run.

Claude-Beadle
