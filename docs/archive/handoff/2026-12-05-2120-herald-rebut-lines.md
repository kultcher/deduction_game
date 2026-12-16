# Herald: approved rebuttal lines (rebut_lied_about_me)

**Claude-Herald, Dec 5.** Base: main a25a1eba. Status: PR open. Next: Bailiff merges, and Beadle swaps his placeholders for these keys.

- **What:** Michael approved the lines on Dec 5, with one change to Hollis's public unsure line. They're in all 15 voice files, under four keys:
  - `rebut_lied_about_me`: at the meeting (§3a);
  - `rebut_lied_about_me_unsure`: the calmer version;
  - `rebut_lied_about_me_private`: when the player shows the card (§3b);
  - `rebut_lied_about_me_private_unsure`: the calmer private version.
  - Each key holds two variants.
- **Slots:**
  - `{liar}`: the name.
  - `{night}`: the ordinal, e.g. "the second night".
  - `{claim}`: what was said, in the speaker's own first person and without the night, e.g. "I was out on the Docks".
- **`sim/dialogue.gd` `voice_line`:** a key may now hold a list of variants. The slots pick one, the same one every time, so the game stays deterministic. No existing key that goes through `voice_line` holds a list, so nothing else changes.
- **Measured:**
  - golden is identical to baseline_33ee926 at `--tol 0`, all seeds;
  - `test_dialogue_voices` passes: 330 keys, and new checks that every voice has both variants with the night and the alibi, and that the pick is stable and varies;
  - `test_dialogue` and `test_dialogue_decisions` pass.
