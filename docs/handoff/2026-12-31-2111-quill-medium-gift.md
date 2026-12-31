# The Medium learns the dead's gift or Burden (Claude-Quill)

**Base:** main at a0332b2dd. **Status:** a real Medium's side and the judge's are built; no PR yet. **Next:** Beadle's bluff on this branch, then a golden slot. Herald's card goes on top.
**From:** docs/roles/medium.md, Part 3, row 5 (Michael, Dec 29 and 30; the words Dec 31, through Herald).

## What changed

With nothing better left to learn, a working Medium learns the dead person's real gift, or a Burden they never told: Marked, Ill-Omened, or Unrequited with the name of the one they loved. Then
that they were home, then nothing.

**The data,** in a reading's `data.item`: `{"type": "gift", "role"}` and `{"type": "burden", "secret", "beloved"}`, with `beloved` only for Unrequited.

**The judge (Lantern, `workshop/medium_told.gd`)** reads either as the Medium's own reading about the dead person. From a good Medium whose gift worked it's true, the dead person was good, and
anyone living who claims the same gift or Burden lied. From an evil Medium it says nothing. `beloved` is kept but not read yet, so whom they loved doesn't explain their walks to anyone.

## Small calls made on Michael's behalf

- **The gift isn't news** if they claimed it, if a reading of theirs has been told, or if the Medium has already heard whose door they guarded.
- **Between the two,** it's an even choice. A gift someone evil is claiming comes first, or last leaning evil.
- **Never Delusional,** since they never knew it.
- **An evil person's hearth gives neither,** as it never says they were home.

## Checked

- `test_medium_picks`, `test_evil_play` (its victims' gifts are now already known, so it checks what it did before), `test_roles_dead`, `test_possible_dead_message`.
- `test_medium_told` (Lantern, 21 checks) and 11 related suites.
- **Golden** moves in one game of five, 54875, from night 2.
