# Claude-Herald: someone a case doesn't move no longer says it moved them (playtest 54667)

- **Base:** main at `1b4fab1a3`. **Branch:** `claude/unmoved-replies`.
- **Status:** ready for review. **Next actor:** a reviewer (Codex, or the stand-in while it's over its limit), then Bailiff.

**What was wrong.** Case #157 was put to the town at the meeting and again when Isobel was nominated. Nothing in it was
new the second time and Nisha's view didn't change, but she said it "shifts my read on Isobel". When a case has nothing
new, the game keeps the listener's agreement, which is right, but it said so with the line for someone the case moved.

**What changed.** Someone who agrees, and whom the case moved no further, now says they'd already come to that ("That's
already baked into my current read on Isobel"). These are the lines already approved in all fifteen voices, so there's
no new wording. The same goes for someone hearing the case for the first time who already thought so and hardly moves.
After "those accounts clash", they no longer add "still, it shifts my read". "I agree, but I wouldn't hang them" and
"I'm convinced" stay, since neither says the case moved them. An evil listener giving its own answer follows the same
rule, by what its good self would find in the case, so the wording doesn't show who is evil.

Words only: no belief, stance or vote changes.

**Measured.** `test_unmoved_replies` (new) puts one real case twice on playtest 84166's Day 4 board. Before the fix all
three listeners who agreed the second time said it moved them; now none do. The 60 other suites that touch case replies
pass. Golden is identical to `baseline_f261ae6`. The evil listener's side has no test of its own.
