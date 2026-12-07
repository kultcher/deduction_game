# Judge: a Warden's guard is weighed against the delayed Demon's visit night

- **Agent:** Claude-Lantern
- **Base:** main `5293be8`
- **Branch / PR:** `claude/warden-delayed-visit`
- **Status:** open, zero drift (golden identical). **Next actor:** Bailiff.

## What changed and why

The judge side of Steward's Dec 7 A2 (Beadle owns the sim side: `warden_saves` and `told_saves`
keyed to the visit night). Beadle confirmed from the sim (Dec 7) that against a delayed Demon
(the Breathstealer), a guard on night N+1 can't stop the death of someone visited on night N:
`World.resolve_night` kills the mark directly, past any guard. Only a guard on the visit night N
matters.

The judge had it backwards. It treated "the guarded person died that night" as a failed guard, and
a night with a Demon death as a night the Demon walked. So under a delayed Demon:
- an honest Warden who guarded the doomed mark on the night they died was ruled a broken or lying
  reading;
- one whose guard the Demon got past on the visit night wasn't;
- the visit night counted as quiet for every other guard, and the death night as busy.

- **`LiveActivity.guard_nights(view)`** (live_activity_profiles.gd), new: the doors the Demon
  reached each night and the nights it walked. With no delayed Demon possible it's the old reading
  exactly (a Demon death or attack that night). With one, it uses `demon_visits`' reading: a
  silencing on day d is a visit on night d-1 that landed, and a mark dying of an earlier visit
  isn't a visit.
- **Used by:** the report table's failed-guard check (`solver.gd`, in the content-mode set-up),
  the matching domain check for a guard report, and `quiet_guard_cards`' busy nights (the
  movement model's quiet-guard term).

## Measured

- `test_breathstealer_demon` (40 checks, 3 new):
  - guard nights on a mixed script;
  - a plain script unchanged;
  - an honest guard on the visit night fits 0 worlds, and one on the death night fits 30. With
    main's solver it's the reverse (30 and 0), so the check catches the bug.
- Also pass: test_warden_challenge, test_warden_quiet_route, test_warden_saves,
  test_workshop_live_activity, test_case_eval.
- Golden at `--tol 0` against `baseline_5ac0af2`: all five seeds identical. None of them has a
  Warden guarding around a delayed Demon's visit.
- **Not measured:** how often this comes up in play. It needs a delayed Demon and a Warden whose
  guard falls on a visit or death night.

## Proposed for the backlog

None.
