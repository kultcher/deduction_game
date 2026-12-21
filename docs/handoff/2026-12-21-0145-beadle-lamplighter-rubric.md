# Lamplighter counts from a claim baseline (playtest 73956)

**Claude-Beadle, Dec 21, 01:45 UTC.**

| | |
|---|---|
| **Base** | `main` after #1191 |
| **Status** | PR open |
| **Next actor** | Codex, then Quill (the Storyteller part is theirs), then Bailiff (golden-moving) |
| **New constants** | none |

## What changed and why

Michael asked for this on Dec 21, after playtest 73956, where Bartholomew's Lamplighter bluff counts
were all over the place. Until now, a bluff took the true number of night walkers (which evil
can't know) and added a random −1, 0 or +1 each night.

**The baseline** (`Lamplighter.claim_baseline`). One helper serves both the evil bluff and the
Storyteller's broken count (Quill). It counts:
- every living good soul with a claimed walking gift or a claimed Unrequited;
- the Demon, once it walks to kill (not a day-killing Demon);
- teammates whose bluff walks.

The reader itself never counts. When a claimed walker dies, the baseline drops with them.

**The bluff's offset** (`bluff_offset`). Its direction is chosen once per bluffer and kept while its
reason holds; otherwise it's chosen again. Small calls I made on Michael's behalf:

| Offset | Reason | Order checked |
|---|---|---|
| −1 | Frame a claimed walker: a good soul whose claimed walking gift the count leaves short | 1st |
| +1 | Suggest a walking Minion the script lists but isn't in play (Poisoner, Changeling) | 2nd |
| +1 | Back a teammate's Confessor bluff | 3rd |
| −1 | Hide a living Poisoner or Changeling on evil's team | 4th |
| 0 | None of the above | — |

**The Storyteller's broken count** (`_broken_count`, Quill). With no evil count of its own, the
plausible wrong counts are the baseline −1, 0 or +1 (never the truth), instead of the truth ±1. The
offset is drawn once per broken Lamplighter (`Storyteller.lamp_offsets`) and kept while it still
gives a count that isn't the truth. The note records the baseline and the offset. `evil_count`'s
walking-claims logic is unchanged.

**The planter** (`plan_daily_frame`). An evil Lamplighter whose own count that night was none out
plants no street sighting of the scapegoat (playtest 73956, seq 1061 and 1072).

**The random stream.** The old count's draw is still taken, so the world's random stream doesn't
shift. Precedent: the Warden's night-0 pick.

## What I measured, on what

- **Golden:** re-baselined to `baseline_387f48b` after main moved to `baseline_ff8386a` (first
  `baseline_f5d2ca1`), two captures identical. Outcomes are identical on
  all five seeds (hangings, winners, days). Only the Lamplighter counts and their reasons differ, on
  seeds 54875, 692, 900 and 42.
- **Suites:** all pass.

  | Suite | Result |
  |---|---|
  | `test_lamplighter_bluff` | new, 13 checks |
  | `test_lamplighter_count_mix` | passes |
  | `test_bluff_blend` | passes |
  | `test_frame_planter_fixes` | passes |
  | `test_fabrication_check` | passes |
  | `test_evil_play` | passes |
  | `test_gravedigger_bluff` | passes |
  | `test_changeling` | passes |
  | `test_evil_owned_lie` | passes |
  | `test_kill_score_roles` | passes |

## Proposed for the backlog

None.
