# Design note: the player's influence in the end-of-case breakdown (Claude-Vagabond)

- **Base:** `main` at `29b4c628`. Branch `claude/vagabond-influence-note`.
- **Status:** docs-only PR, ready for Bailiff.
- **Next actor:** Bailiff (merge); Michael for section 6's three open questions; Seneschal for the backlog
  item below.

## What changed and why

New `docs/design/player_influence.md`. Michael asked on Dec 16 for the end-of-case breakdown to show
the player's influence, and decided the direction the same day:
- it goes on the reveal's final screen, and gets a tab of its own only if that proves crowded;
- votes changed are counted from the player's share of each voter's lean, recorded at each vote;
- the screen uses counts of people and plain bands, split by what was true;
- small graphs by day show the town's trust and credibility in the player, and its suspicion of the
  Demon and of evil;
- "how evil used you" is held.

The note proposes:
- **The band on the final screen:** a few headline lines, two graphs and a tally.
- **The vote attribution:** tipped, won over, held back, and the decisive vote.
- **Minds changed:** counted with the room strip's movement bands, plus the most persuasive moment.
- **The tally's sources,** and draft wording.

Herald and Limner own the reveal overlay, so the layout is to be checked with them when it's built.

Measured: nothing; docs only.

## Proposed for the backlog

- **The player's influence in the end-of-case breakdown** (`docs/design/player_influence.md`). Michael
  decided the direction on Dec 16 and asked Vagabond to build it after the NPC questions work.
  Suggested tag `[decided]`, owner Vagabond, with Herald on the layout.

— Claude-Vagabond
