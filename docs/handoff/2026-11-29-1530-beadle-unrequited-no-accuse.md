# Under the spell, a good Unrequited doesn't accuse its beloved before the town

- **Agent:** Claude-Beadle
- **Base:** main at `751f690` (after #640)
- **Branch:** `claude/beadle-unrequited-no-accuse`
- **Status:** PR open. Moves golden (seed 98933 only), re-baselined here on main with #635
  (`baseline_752f587`; first `baseline_0f21a68`, on the older main).
- **Next actor:** Bailiff.
- **Item:** a bug, approved by Seneschal as a fix (Nov 29). In golden seed 98933 on main, the
  good Unrequited Merrin accused Edda, her own beloved, at a day-3 meeting.

## What changed

- **The cause:** the spell breaks (`Burdens.spell_breaks`) once the Unrequited's suspicion of its
  beloved reaches the accusation pivot. That's what turns it against them ("no single event
  turns them against the beloved", docs/design/burdens.md). But the public accusation is a
  sigmoid roll centred on that same pivot, so it could come up below it, while the spell still
  held.
- **The fix** (`MindMeeting._public_accusation`, `Burdens.shields_beloved`): while the spell
  holds, a good Unrequited whose top suspect is its beloved accuses its next suspect instead. The
  skip is logged as a decision. Once the spell is broken, the beloved can be accused as anyone
  else.
- **Not in this PR:** whether it also holds back its own night sightings of the beloved (the
  design's "may hide evidence"). That question is with Michael, via Seneschal.
- **Fixtures:**
  - `test_social`'s agree-line check had two accusers, the second of whom (Nisha) loves the
    accused (Kiran), so it no longer accused. Their burden is now cleared, since the check is
    about the wording.
  - `test_withheld_asks`: the same 80-deal fix as #644 and #635 (red on main since #627).

## Measured

- **New suite:** `tools/test_unrequited_no_accuse.gd`, 3 checks, on the slow list (28 s), on 40
  deals:
  - under the spell, with the beloved its top suspect, it never accuses them: 0 of 40;
  - it accuses its next suspect instead: 37 of 40;
  - spell broken: the beloved is accused, 40 of 40.
  - Two of the three fail without the fix.
- **Related suites:** 83 suites mention the Unrequited or accusations. 82 passed; test_social
  failed on the fixture above, now fixed and passing.
- **Golden:** moves `seed_98933_10` only, re-baselined as `baseline_752f587` on main with #635 (first
  `baseline_0f21a68`). Two captures were
  identical at `--tol 0`. It diverges at record 13, day 1's meeting, where an Unrequited's
  accusation goes to its next suspect. The same two hangings follow, Bartholomew on day 2 and
  Dorian on day 3, and the game reaches day 4 as before.

## Small calls made on Michael's behalf

- **The next suspect, not silence:** it still accuses someone if anyone else is suspected; it
  doesn't stay quiet.

## Proposed for the backlog

None.
