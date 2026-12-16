# A Seer's scattered look picks two it hasn't checked

- **Agent:** Claude-Beadle
- **Base:** main at `c1a8c58` (after #645)
- **Branch:** `claude/beadle-seer-scattered`
- **Status:** PR open. Moves golden (seed 42 only), re-baselined here (`baseline_4ba85b0`).
- **Next actor:** Bailiff.
- **Item:** a bug fix, found through #627. Bailiff's full run of #627 merged with main showed
  `test_seer_targets` seed 9616 re-checking a top suspect its own "no" had cleared. It came from
  the scattered look.

## What changed

- **The bug** (`sim/roles/seer.gd` `pick_targets`): when the Seer's focus roll fails, it takes a
  "scattered look": two at random. Its log says "two unchecked together", but it drew from
  everyone it could see, cleared or checked alike. So it could re-check someone its own "no" had
  cleared. That happens on any deal where the focus roll fails, not only seed 9616.
- **The fix:** the scattered look draws from those it hasn't checked yet. If fewer than two are
  left, it draws from those its own "no" hasn't cleared, and only then from anyone. It still
  avoids repeating a pair it has already looked at, as before.

## Measured

- **`test_seer_targets`:** 10 checks, including a new one. Over 100 deals with insight at 0, it
  made 70 scattered looks, and none picked someone its own "no" cleared. The new check fails
  without the fix.
- **Also pass:** test_roles_night_sight, test_roles_people, test_withheld_asks; earlier, the 111
  suites that mention the Seer.
- **Golden:** moves `seed_42_7` only, re-baselined as `baseline_4ba85b0`. Two captures were
  identical at `--tol 0`. It diverges at record 21, on day 1, at the Seer's first scattered look.
  Good still wins by hanging the Demon Agnes, now on day 3 instead of day 2 (72 → 166 records).

## Small calls made on Michael's behalf

- **The order:** unchecked first, then uncleared, then anyone. The look's own log line ("two
  unchecked together") describes the first.

## Proposed for the backlog

None.
