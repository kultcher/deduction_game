# A sighting your own eyes contradict, split by cause (for "caught lying about others")

**Claude-Lantern**, Dec 12. Base: main `ba1ba01`. Status: PR open. Next actor: CI and Codex, then Bailiff. Golden-identical. Beadle wires it in on his "caught lying about others" PR, which merges after this one.

## What changed

- **`SourceDoubt.sighting_false_share(view, card, listener, known)`**, one entry point for both of Beadle's catches (Michael, Dec 12: a sighting your own eyes contradict is less than a hard fact under a Changeling, and no catch at all for a walking Lamplighter or Sexton). `known` is the listener's contradicting fact: `{"kind": "home"}` ("lied about me": the sighting names the listener on a night it knows it spent at home) or `{"kind": "seen", "who": Y, "block": B}` ("lied about others": the listener saw Y on block B that night, and the sighting puts Y elsewhere). It returns `{}` when nothing contradicts the card, else:
  - `p_false`: the sighting is false but for the listener's own error;
  - `honest_share`: the listener's judge of the teller, the sighting counted (the share of worlds where the teller is good);
  - `face_share`: the part of that only a Changeling's stolen face explains (the same judgement with the face taken away);
  - `walker_share`: 1 where Y has claimed the Lamplighter, or the Sexton with a toll told for that night; else 0 (Michael's no-catch case). The judge's worlds don't say who holds which gift, so a Lamplighter or Sexton Y hasn't claimed is the sim's truth, on Beadle's side;
  - `mistake_share`: the rest of the honest share (the teller's honest error, a summons and the like).
- **Behaviour asks it through the game's hook,** as "lied about me" does: `LieGuilt.reading_false(w, n, teller, {"kind": "sighting", "day": night, "block": told_block, "who": Y, "known": known})`. `WorkshopOwnership.reading_false` builds the sighting of Y into the listener's own plan, applies its source doubt, and calls the new entry point. An entry without `known` asks the old question (a sighting of the listener), unchanged.
- The judge step of the existing "lied about me" scorer (`_sighting_false_share`) moved into `_honest_and_face`, which both cases call; that path's answers are unchanged.
- No new constant, no change to what anyone believes: nothing in play calls the new entry point yet.

## The Changeling question behind it

Michael asked (Dec 12) whether the stolen face weighs too much when a good NPC is told it was seen out on a night it knows it was home. Traced on ten built cases: the face gets exactly the model's own figure (0.040 against 0.042). The lie barely costs the teller because the sighter contest (Nov 11) has a liar tell a sighting about as often as an honest sighter would, and a possible Changeling makes the honest rate about as large. Michael kept the judge as it is (option 1, Dec 12: "60% suspicion is plenty").

## Measured

- `test_sighting_false_share` (new, on the fast list): 13 checks pass, including through the hook. Seed 100000: Kiran saw Edda on the docks on night 1, and Lian says the square. Honest share 0.033, of which 0.017 is the stolen face; 0 face with no Changeling on the script; walker 1, honest 0.10, once Edda claims the Lamplighter.
- `test_lied_about_me`, `test_reading_false` and `test_changeling` pass.
- Golden: two captures (before and after the hook), each identical to `baseline_57817fe` at `--tol 0`.
