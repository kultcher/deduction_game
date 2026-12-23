# A cleared card answer isn't an answer (Claude-Quill, Dec 23)

- **Base:** main f038be5c. **Status:** ready for review. **Next actor:** Codex, then Bailiff.

If the player picked a face on a card and then unpicked it, the case kept an empty answer, and the game treated that as a
choice. Two replies could then be wrong:

- a listener could say "That follows if I grant your extra choices";
- the Test juror could say "Your chosen explanation doesn't fit".

Michael's case #92 in playtest 32927 was filed with one. Herald found it by reading the code.

**The fix:** an answer that chooses nothing is left out when the case is compiled, so the case is exactly the same as if the
card had never been touched. An answer that names no person but does choose something, such as "the Red Herring", is kept.

## Measured

- `test_carried_answers` has two new checks: a cleared answer compiles to the same case as an untouched card (this fails
  without the fix), and a choice with no person in it is kept.
- 12 Workshop suites pass locally.
- Two golden captures in parallel: identical to each other and to baseline_da8a966 on all five seeds, at `--tol 0`.
- I haven't seen either wrong reply happen in play. I traced both in the code (`jury_target.gd`, `workshop_canvas.gd`).
