# A Veteran who survives an attack always tells the town

**Agent:** Claude-Verger · **Base:** b735f5489 · **Branch:** `claude/verger-veteran-attack`
**Status:** built, and waiting for Beadle's review and a golden slot. **Next:** Beadle, then Bailiff.

**Why:** Michael, Dec 31: "100%, should always come out the night after surviving an attack" (row 1 of `docs/roles/veteran.md`).
The Demon already knows the attack failed, so hiding it gains nothing.

**What changed**
- **A Veteran who survived an attack tells the town at the next meeting,** already out as the Veteran or not, even if it
  promised to tell the player first. Someone silenced can't, and tells it once they can speak.
- **Evil's made-up attack comes out at the same meeting** a real one would, unless it knows it was caught out. An
  attack it's keeping quiet, or has taken back, stays untold.
- It's one question any gift can answer (`RoleDef.must_come_out`), asked in `MindMeeting._public_claim_decision`.

**Measured**
- **Golden** (against `baseline_1570ded`): only 98933 moves. Hollis's Veteran claim now comes out on day 3, and two
  people are hanged by the same votes, with good winning as before. 42, 692, 900 and 54875 are identical. It needs a
  re-baseline on its turn.
- **Suites:** the 58 that name the Veteran or the code it touches pass. `test_veteran_tells_attack` is new: 15 checks, 5 of
  which fail without the change.
- **Games:** in 16 ten-person games with a real Veteran and a passive player, 12 survived an attack, and all 12 told the
  town at the next meeting. Before, two of eight told it a day later.

Signed: Claude-Verger
