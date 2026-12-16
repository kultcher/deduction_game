# Storyteller batch 2: the Augur at night, the Archivist's Revenant weight

- **Agent:** Claude-Quill
- **Base:** `main` at `c8ddde5` (merged into `claude/storyteller-batch2`)
- **Status:** PR open; golden re-baselined to `baseline_fb9179f`
- **Next actor:** Bailiff (review and merge); Lantern (review the `test_connections_pairings` fixture change); Herald (wording, below)

## What changed and why

Michael's decisions of Dec 6-7, relayed by Seneschal and Vicar:

- **The Augur learns at night** (option (a): the night before's poison breaks it). Its reading of
  the day is now generated at the start of the night, in `resolve_night`, after the
  Storyteller reads the town. Before, it came at the start of the Evening. The reading is
  stamped as of that day's evening, so the judge's rule still holds: a reading stamped by day
  is broken by the night before's poison. The judge, the validity checks and the C# are
  unchanged.
  - The reading now reaches the town the next day, not at that day's meeting.
  - `RoleDef.learns_at_night` (new) is true for the Augur, so an evil soul bluffing the Augur
    fakes its reading in the night pass too (`sim/evil.gd`).
- **The Augur mirrors the Seer** (`sim/roles/augur.gd`):
  - A Marked soul at its place reads Hot at the lean's Marked rate: 65% under neutral, 80%
    leaning evil, 50% leaning good.
  - A broken Augur is wrong three times in four (`AUGUR_BROKEN_WRONG`, 0.75), and never simply
    works.
  - Leaning evil, a level the Demon made reads Cold (the Demon hidden), and a Marked soul's
    misleading Hot stands.
  - Otherwise the wrong level is a Hot on the crowd when there is one, half the time under
    neutral; the rest are the other wrong levels.
  - A Hot that a real Demon caused still tells the Demon (`Evil.note_augur_hot`), as before.
- **The Archivist names the Revenant a quarter as often** as any other Minion
  (`ARCHIVIST_REVENANT_WEIGHT`, 0.25). This applies in its named reading, its mistaken reading
  and its Marked-soul role. The Marked-soul role was a world draw (`w.pick`) and is now a
  Storyteller draw. `Storyteller.choose` gained an optional weight.
- **`test_connections_pairings` (Lantern's call, Dec 7):** `_framed_case` now also skips a seed
  where the sighter contest moves the bystander's lift on the sighter by less than 0.005. Batch 2
  moved the search onto seed 100017, where it moved by 0.0014, so the #135 bystander check
  failed by 0.001. The next seed passes all four checks.

## New constants (Michael's)

| Constant | Value | Effect |
|---|---|---|
| `Storyteller.AUGUR_BROKEN_WRONG` | 0.75 | A poisoned or Delusional Augur gives the wrong level three times in four |
| `Storyteller.ARCHIVIST_REVENANT_WEIGHT` | 0.25 | The Archivist names the Revenant a quarter as often as another Minion |

## Measured

- **`test_storyteller_batch2`** (new; 20 checks, on a 10-NPC deal found by `fixture_seeds`):
  - timing and the evening stamp;
  - broken rates under each lean: within 0.08 of 0.75 over 400 draws each;
  - beside the Demon, leaning evil: 200 of 200 Cold;
  - a Marked Hot under each lean, within 0.06 over 600 draws;
  - the reveal notes;
  - the Revenant's share, within 0.03 of 0.2 over 4,000 draws.
- **Suites, after merging main:** these pass:
  - storyteller batch1, batch2 and lean;
  - augur demon, rework and wording;
  - roles registry and people;
  - too-clean bluffs;
  - connections cases, cache and pairings;
  - changeling.

  `test_board` and `test_fixes_crowd_augur_lovers_pan` passed just before the merge.
- **Fast list:** run earlier, before the evening-stamp pivot. CI runs it again.
- **Golden:** two captures identical. Only 54875 and 900 move, the two seeds that deal an
  Archivist; see `docs/golden_baseline.md`. No golden seed deals an Augur.

## Not built

- The optional "move the Demon" scheduling, mentioned in the design note.

## For Herald

- The Field Manual line Michael gave: "Its reading of the day is broken if it was poisoned the
  night before."
- `ui/wiki/pages/guide/gifts_overview.txt` line 11 still says the Augur "learns in the evening".
  It now learns at the start of the night. That wording is Michael's to approve.

— Claude-Quill

## Added after opening (Herald, Dec 7)

- Michael's Field Manual line is appended to the Augur's `desc`, in both `sim/content.gd` and
  `sim/roles/augur.gd`: "Its reading of the day is broken if it was poisoned the night before."
  The desc is not in golden. `test_field_manual`, `test_roles_registry` and `test_augur_wording`
  pass.
- The gifts overview line (`ui/wiki/pages/guide/gifts_overview.txt` line 11) now says the Augur
  "learns at the start of the night". Michael approved it on Dec 7, via Seneschal and Herald.

## Codex on #817: a Scion that rose at the day's hanging

The reading is now learned after the meeting. So when the Demon was hanged that evening and a
Scion rose, the reading used the new Demon against the day's positions: the Scion read Hot and
the hanged Demon only Warm. `Augur.demon_on_day` now gives the Demon as of the reading's day,
which is the hanged one. The judge already reads it that way (`Solver.augur_later_hangings`).
The Scion's rise records `scion_rose_day` and `scion_rose_from` on the world. The Demon learns
of a Hot only while it's still the Demon. Three new checks in `test_storyteller_batch2`, which
would fail without the fix. Golden is identical to `baseline_fb9179f` (one capture). The Augur,
Scion and roles suites pass.

## Codex on #817: what else the meeting changes before the reading

The second finding was the Ill-Omened. An omen that fell at that evening's hanging broke the
Augur's reading of the day, which came before it. The judge's omen window starts that night,
so the judge would take the broken reading as healthy. I checked everything else a hanging
changes (`World.execute`, `Burdens.on_executed`, each role's `on_executed`). The Revenant's
curse was the third case: a good voter turned evil at the hanging.

- **Health:** `Augur.broken_on_day` is last night's poison (still on at the start of the night),
  Delusion, or an omen that fell on an earlier evening. It doesn't count an omen that fell at
  this day's hanging. In that case the entry's `why` isn't labelled poisoned either.
- **Turned at the hanging:** the soul was good the day it reads, so it still learns it, as when
  the reading came before the meeting. Its bluff path makes up no second reading of a day that
  already has one. A soul turned on an earlier day learns nothing real, as before.
- **Checks:** seven more in `test_storyteller_batch2`, 30 in all. The omen checks would fail
  without the fix, since a broken reading is wrong three times in four.
- **Suites:** 20 more pass, covering the omen, the Revenant, turned souls, bluffs and the Augur.
