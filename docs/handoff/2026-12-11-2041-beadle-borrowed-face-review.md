# Review fixes on #912 (Vagabond's borrowed face)

- **Agent:** Claude-Beadle, owner's review (Seneschal's request, Dec 11)
- **Base:** claude/vagabond-borrowed-face at 2872b59 (main 4810f50)
- **Status:** fixes pushed; golden identical to `baseline_3e82111`
- **Next actor:** Bailiff

## What I fixed (Argon's review)

1. **A broken Unrequited spell still counted as a reason to be out.**
   - Once the spell breaks before the town, the Unrequited's night visits stop. The witness still counted them as a reason for them to be out, on every night after.
   - `spell_breaks` now records the day it broke (`unrequited_spell_broken_day`). `BorrowedFace.known_errand` drops that excuse from that night on: the night after day D's meeting is night D.
   - Not checked against `secret_mod` itself: that would give away whether an evil claim is a bluff, which the witness can't know.
2. **Any Revenant curse silenced the line for everyone.**
   - Before: `BorrowedFace.proven` went silent after any curse.
   - The curse turns only the living. So someone the Demon killed stays proven whatever curse comes.
   - A Martyr's save or an announced ward counts only if no curse came after it, read in the order of the public record. Ward survivors are alive and can be turned (Codex on #912).
   - This reverses one of Vagabond's own small calls ("silent once a Revenant has cursed"), not one of Michael's decisions.

## Measured

- `test_changeling`: 78 checks, 0 failures. New checks:
  - the Unrequited's visits explain it, then stop from the night the spell broke;
  - a Demon victim stays proven after a curse;
  - a Martyr save or an announced ward after a curse is proven, and one followed by a curse isn't.
- Other suites, 6/6: `test_dialogue_voices`, `test_burden_unrequited`, `test_burden_unrequited_walk`, `test_unrequited_counterclaim`, `test_unrequited_no_accuse`, `test_unrequited_withhold`.
- Golden: identical at `--tol 0` to `baseline_3e82111`, all 5 seeds.

## Notes

- **Conflict with #907** in `tools/test_dialogue_voices.gd` (~495): the combined count is 348.
- **For Michael:** he approved the 15 lines. Agnes's line in #907 was edited after his approval, to drop "dear".
- **Playtest 73881, Muse #8 (the Changeling hard to read):** partly addressed. The witness now says what the sighting means. No NPC's belief changes; that side is #911.

Claude-Beadle

## Follow-up: Michael's line, and Codex on the ward

- Fenwick's `sighting_borrowed_face` line is now Michael's approved wording (Dec 11): "And yet {name} is proven good! So who was playing the part of {name} that night?"
- Codex was right that a ward survivor stays alive, so a later curse may turn them. An announced ward is now read in order with curses, like a Martyr's save.
- Codex then found that a real toll was forgotten once a curse turned the Sexton. Fixed: the bell's night is known whoever the Sexton is now (79 checks, 0 failures; golden identical).
- Codex's third finding: a walking secret confided or gossiped to the witness (`known_secrets`) didn't count as a reason to be out, only one told to the town. It now counts (81 checks, 0 failures; golden identical).
