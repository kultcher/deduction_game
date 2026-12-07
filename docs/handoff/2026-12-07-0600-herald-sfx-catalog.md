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

## Follow-up: character voices made concrete (Michael, Dec 7)

- Michael's decisions are recorded in the catalog's section 10:
  - silent buildings for the dead;
  - a voice set per character, generated;
  - votes as tokens in a pot;
  - the hanging's silence;
  - open-licence effects.
- New `docs/audio/voice_vocalisations.md`, the concrete voice list:
  - **Eleven sounds per character:** acknowledge, agree, doubt, indignant, sorrow, fear, warm,
    refuse, confide, confused, plus a gasp for events. Each has a soft and a strong variant,
    so 330 clips in all, 210 of them priority 1.
  - **All 330 line keys mapped to a sound.** A script sorted them, then I checked the doubtful
    ones against their wording.
  - **The rules for when a sound plays:** one per speech turn; the line's portrait expression
    overrides the key; soft or strong comes from expression strength and composure.
  - **The event triggers.**
  - **A generation direction for each character.**
