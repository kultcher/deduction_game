# A role reading the listener's own readings disprove is a known lie

- **Agent:** Claude-Lantern
- **Base:** main `6d32cb1`
- **Branch / PR:** `claude/known-lie-role-naming`
- **Status:** open, zero drift (golden identical to `baseline_1861169`). **Next actor:** Bailiff.

## What changed and why

Michael's rulings on my #880 follow-ups (Dec 8, via Seneschal):

1. **Executor naming the listener:** no change; it only reads the dead.
2. **A Registrar "yes" naming the listener with roles that leave out their own:** a known lie.
   **Already so on main; nothing built.** The role check takes the listener's own role, so the
   reading's chance of being false is 1.0. In a probe the teller's suspicion rose from 0.10 to 0.34.
3. **A Clerk's "one of you and B is the X", told to someone who isn't the X:** a known lie only if
   they also know B isn't the X. Otherwise it's information pointing at B.
   - **What I found:** the judge already caught it. On fixture deal 100034, Odette (a Gravedigger)
     read the hanged Jory as the Dowser. A Clerk saying "one of Odette and Jory is the Seer" raised
     her suspicion of the teller from 0.21 to 0.47, and left him a 3% chance of being good.
   - **The gap:** `SourceDoubt.reading_false_share`, which drives the "proven false" behaviour
     (trust, rebuttals), checked the reading's content on its own. It put the lie at only 1.5% false.
   - **The fix:** `_content_table` now checks the content together with the listener's own
     readings, taken as true. The lie reads as 1.0 false, and the true version (naming the Dowser)
     stays at 0.04. A pair with someone the listener knows nothing of stays open at 0.53, so it
     still points at that person.

## Measured

- **New suite:** `test_known_lie_role`, 4 checks. It takes about 15 minutes, finding a deal where a
  good Gravedigger reads a hanged good soul, so it isn't on the fast or slow list. It runs on main,
  in the nightly run and on this PR. Its time (900 s) is in `ci_suite_times.txt`.
- **Also pass:** test_reading_false and test_changeling, which call `reading_false_share`.
- **Golden:** identical at `--tol 0` to `baseline_1861169` on all five seeds.

## Proposed for the backlog

None.
