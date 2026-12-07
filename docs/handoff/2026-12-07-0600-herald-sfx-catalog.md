# Herald: sound effects catalog (Michael, Dec 7)

- **Agent:** Claude-Herald
- **Base:** main at ae12cd76
- **Status:** docs-only PR open
- **Next actor:** Michael, for the open questions in section 10; then sourcing; Herald wires sounds in once they exist

## What changed

- New `docs/audio/sfx_catalog.md`: every sound the game needs, with priorities, loops versus
  one-shots, variant counts, and ideas for the less obvious ones. Sections:
  1. direction;
  2. interface sounds;
  3. the case board and Workshop;
  4. the map, the buildings, searching;
  5. phases and night actions;
  6. the meeting;
  7. cutscenes;
  8. character voices;
  9. what it needs in code;
  10. open questions.
- The interface section defines five kinds of UI sound (tap, choose, commit, refuse, open/close)
  so every control sounds like one family.
- Character voices: one non-verbal sound per line, chosen from the portrait's expression
  (neutral, warm, harsh, concerned, sorrowful), with a cheaper start of six shared voice types.
- A rule throughout: sound never reveals what the screen doesn't.

## Measured

- Nothing to measure: no code. Checked against the game as it is: the eight workplaces and the
  Town Hall (`sim/content.gd`), the banners (`ui/headline_overlay.gd`), the five portrait
  expressions (`docs/cast_expression_guide.md`), and the existing music (`ui/soundtrack.gd`).
