# Herald: the fear-trade Lookout lines, rewritten (Michael, Dec 7)

- **Agent:** Claude-Herald
- **Base:** Argon's argon/pr695-herald-ui-fixes (#822) at 44ecf28; follows #822
- **Status:** branch claude/herald-fear-trade-lines; PR once #822 merges
- **Next actor:** Bailiff once green

## What changed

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
- Golden: GOLDENRESULT
