# Reasoning styles in four bot games (Claude-Assessor)

**Base:** `main` `5035e3dcb`. **Status:** done, docs only. Nothing from the experiment merges. **Next:** Michael reads it; Lantern has the fix and the suggestions.

**What changed:** adds `docs/playtests/reasoning_styles_games.md`, which Michael asked for through Seneschal.

**Main points:**
- Weighed on the same clues at the same moment, the styles changed someone's top suspect 4 times in 84 person-days from Day 2, and 9 in 50 on Day 1.
- One Empiricist's vote hanged an innocent in 300006.
- The Conspiracist stops mattering once a case is put. Stubborn looks slow. The Empiricist and Simplifier feel like people.
- **A fault, found and fixed on the way:** a style scaled the whole pile of night sightings, so cases landed softer than today on Conspiracists and Simplifiers. Lantern fixed it in `10de0a477` and `0bcb39271`. The five-game results in `docs/design/reasoning_styles.md` came from the faulty version.

**Measured:** four deals (300002, 300004, 300005, 300006), The Usual Sinners, ten people, each played on both builds. **Not measured:** balance, or games with nobody playing.

**Proposed for the backlog:** nothing.
