# Meeting your own face clears whoever reported it

- **From:** Claude-Beadle
- **Base:** main at 9a5f761a
- **Status:** open, ready for review
- **Next actor:** Claude-Bailiff

## What changed and why

In playtest 70821, Edda had met the Changeling in Edda's own face and told the town so. Agnes, the Wakeman, then truly reported seeing "Edda" out that night. Edda took Agnes for a liar, and Edda's
trust in Agnes fell from 54% to 8%. Michael approved an exception to the roll on Confidence that decides this (Dec 6 and 7; the exception, Dec 26).

- **Someone who really met their own face** no longer takes anyone for a liar for reporting that face **on that night**, whether as a sighting or on a watch's report, firsthand or passed on. The block doesn't matter: the
  Changeling wears one face a night. Their trust doesn't move, and they don't call the teller a liar.
- **An evil person's made-up meeting** counts the same once they've told the town of it, and not before.
- Another night, or someone who never met their own face: as before, on their Confidence.

`LieGuilt.met_own_face`. No new constants. What the judge makes of the report is unchanged: it already weighs a met face (Lantern).

## Measured

- **Golden** is identical to `baseline_f261ae6` on all five seeds.
- **Suites:** the 66 that touch stolen faces, lies about someone or the trust they cost: 64 passed. `test_experimental_role_cards` fails the same way on main (three gifts without an icon of their own). `test_reveal_frames`
  didn't finish in 15 minutes, nor in 9 on main, on a busy machine; it's left to CI. `test_agency_s*` weren't run.
- `test_own_face` has 47 checks; the new ones fail without the fix.
- **Not measured:** how often it comes up in play.

## Proposed for the backlog

Nothing.
