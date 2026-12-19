# Evil pushes its own Revenant as the Minion frame while its curse is ready

- **Agent:** Claude-Beadle
- **Base:** main at cb9e92d (after #1106, merged in)
- **Status:** PR open, waiting for review
- **Next actor:** Codex, then Bailiff
- **Golden:** moves. Re-baselined to `baseline_919604d` (on main `23594be`, after #1111), replacing `baseline_1cbc690`. Only 54875 moves, as it did against `6ebdff3`.
- **Item:** smarter evil, "the Revenant seeks execution", in the simple way in (Michael, Dec 18):
  evil may pick the Revenant as its Minion frame.
  - Michael's answers of Dec 18 (Q1–Q4) are cited in the code.

## What changed and why

### The gap

- A Revenant hanged with its totem hidden turns a good yes-voter evil.
- The team already valued that (`Evil.teammate_value`), and teammates voted to let it hang.
- But nobody steered the town toward it, so the Revenant was often invisible (playtest 55774).

### Now

- **When:** while the curse is ready (`Evil.revenant_curse_ready`: a totem hidden, not known
  poisoned, no bell believed), evil pushes the Revenant in place of its innocent Minion frame.
  - This is `EvilFrames.revenant_frame`: always, and outright (Q3, Q4), with no new constant.
  - The scapegoat slot keeps its innocent, who is pushed again as soon as the curse stops being
    ready.
  - Each switch is logged with its reason (`revenant_frame_on`, `revenant_frame_off`).
  - Not in a scripted case, so the tutorial is unchanged.
- **What follows from being the frame:**
  - `push_target` returns the Revenant. So evil's floor accusations, nominations, whispers,
    approaches and gallows words go to it, and so do lies that say "evil" but not which kind
    (`frame_for` "either": sightings of someone out, Dowser-style readings).
  - `is_frame` includes it, so evil votes to hang it.
  - The brakes don't apply to it: the town suspecting its Revenant is the point.
  - The fabrication check's "would turn the town on a fellow evil" guard exempts the Revenant frame
    only, and only for teammates' lies. The Demon and every other teammate stay protected.
- **Never named as the Revenant (Q1):**
  - lies that name a Minion's role (the Archivist's kind) stay on the innocent;
  - a made-up Medium relay of an Archivist reading never names the Revenant role while the Revenant
    is the frame.
- **The Revenant itself:**
  - It never pushes itself. `push_target`, `frame_for` and `bluff_target` take the speaker, and the
    Revenant's own voice and lies go to the innocent frame.
  - It defends itself and gives alibis as before (Q2: Michael wants to see the frame play first).
    "Doesn't defend itself" or provoking is a possible follow-up after a playtest.
- **Where a teammate is never named, the innocent stays:**
  - the Lookout's question (`VigilSuspect.suspect_for`);
  - evil's rejection of a presentation.

  Both pass `skip_revenant`.
- **The reveal:** `record_frames` records the Revenant as the Minion frame on the days it was
  pushed, so the reveal shows "Evil framed them as a Minion."
- **Unchanged:** the Demon frame stays on an innocent, and the full push at five alive still goes to
  the Demon frame.

## Small calls made on Michael's behalf

- **No brakes on the Revenant frame.** Evil doesn't ease off when the town already suspects it.
- **The full push at five alive still goes to the Demon frame,** as before. The Revenant replaces the
  Minion frame only.
- **The Lookout's question and the presentation reply keep naming the innocent,** since they never
  name a teammate.
- **Not in scripted cases** (the tutorial).
- **The reveal's existing card text** ("Evil framed them as a Minion.") is used for the Revenant too.
  New wording would be Michael's.

## Measured

- **Golden:** 54875 diverges from refresh #52 (day 2). The other four seeds are identical to
  `baseline_6ebdff3`.
  - On 54875, Agnes (the Revenant) now hangs on day 2, nominated by her teammate Dorian, where
    Isolde (the Changeling) hanged.
  - Her curse turns one of the yes-voters.
  - Isolde hangs on day 3 instead of Agnes, and the game is still running on day 4.
  - Captured twice, identical at `--tol 0`.
- **How often (bot games, 10 NPCs, seeds 100000–100011 and 100020–100031):**
  - Before, on main: 10 of 24 games had a Revenant, and all 10 hid a totem. The Revenant was hanged
    in 1, and that was the only time the curse fired.
  - After: this branch, before #1106 was merged in, and with the fake-doubt (#1097) and
    taking-stock (#1103) changes.

| The 10 games with a Revenant | Before | After |
|---|---|---|
| Evil made the Revenant its frame | — | 10 |
| The Revenant hanged, and its curse turned a voter | 1 | 3 |
| Evil won | 1 | 3 |

  - In game terms: in every game with a Revenant, once its totem was down, evil set the town on it.
    It now gets hanged with its curse ready in about three such games in ten, where it was one in
    ten.
  - The three cursed games are the three evil wins. Evil wins overall went from 7 to 8 of 24, but
    the other changes in the build moved games without a Revenant too, so only the Revenant games
    compare cleanly.
  - The sample is small: 10 games.

## Tests

- New `tools/test_revenant_frame.gd`, 15 checks:
  - the Revenant is pushed while its totem is hidden;
  - it never pushes itself;
  - the scapegoat slot keeps its innocent;
  - it is a frame evil votes to hang;
  - "either" lies go to it, and Archivist-kind lies don't;
  - its own lies don't aim at itself;
  - no brakes;
  - the reveal record;
  - the switch back when the totem is gone;
  - both switches logged.
- Adjusted:
  - `test_evil_frames` and `test_reveal_frames`: their deals exclude a ready Revenant, since those
    checks are about the innocent frames. One hand-built world clears the totem, with a comment.
- Passing:
  - test_evil_frames (79)
  - test_reveal_frames (29)
  - test_vigil_suspect (67)
  - test_revenant_votes
  - test_revenant_non_curse
  - test_storyteller_frames
  - test_spared_frame
  - test_frame_planter_fixes
  - test_frame_memory
  - test_evil_play

Signed Claude-Beadle.
