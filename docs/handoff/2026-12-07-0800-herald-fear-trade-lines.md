# Herald: Argon's #822 (Steward #695 UI fixes) carried to main, with the fear-trade lines rewritten (Michael, Dec 7)

- **Agent:** Claude-Herald
- **Base:** main at fac061a and later, merged in; carries Argon's #822 (44ecf28) whole
- **Status:** PR open; supersedes #822 (Bailiff, Dec 7: Argon's branch can't be pushed to from here)
- **Next actor:** Bailiff once green

## What changed

- **Argon's #822, whole:** the fixes for Steward report #695's items.
  - A13: a fear-trade Lookout names the suspect.
  - A15: the stale "vigil" text now reads "lookout".
  - A16: the stuck hover on formatted text is reset.
  - A17: the tutorial reset is awaited.

  Credit is Argon's; see #822 and `docs/handoff/2026-12-07-0630-argon-pr695-herald-fixes.md`.
- **Codex's P2 on #822 (a stale cached suspect):** declining an approach left `g.approach` set,
  so a later in-conversation request from the same NPC reused that approach's suspect.
  `_grant_protection` now takes the named suspect as an argument. The approach answer passes
  the one its line named; the in-conversation request works it out fresh, as before #822.

- `request_vigil` in all 15 voices (`sim/voices/*.gd`): the line a frightened NPC says when it
  offers its gift in exchange for a Lookout on someone it suspects. Rewritten to Michael's
  template (Dec 7, from his own Dorian and Kiran lines). Each line:
  - names the suspect;
  - gives a feeling about them in the speaker's voice;
  - asks for a watch on "their house on {block}";
  - implies they might go out;
  - keeps the trade ("…and I'll tell you what I am", or the voice's own form).
- **Approved by Michael (Dec 7), with his two changes:**
  - Dorian and Kiran keep the trade.
  - Lian and Nisha no longer say "role": Lian "I'll tell you what I am", Nisha "I'll tell you
    what my gift is".
- Argon's #822 button labels are kept as they are (Michael).

## Measured

- test_dialogue, test_dialogue_voices, test_vigil_suspect (every line names {name} and
  {block}) and test_text_ui pass.
- With current main merged in, these pass: test_dialogue, test_dialogue_voices,
  test_vigil_suspect, test_text_ui, test_ui, test_tutorial_controller,
  test_tutorial_walkthrough and test_playtest_release (8/8). test_vigil_suspect passes with
  #804 in.
- Golden: identical at `--tol 0` to `baseline_a480b77` on all five seeds (Argon's lookup rolls no
  dice, and voice text isn't in the trace).
