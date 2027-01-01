# Choosing a case: the Script Select screen (design note)

**Status:** decided by Michael and built (both Dec 26, 2026): the script building (#1506), the new script (#1510) and the screen (#1513). Two choices are
greyed out for now: experimental Burdens and the Demon count. By Herald, with Limner (the cards) and Quill (building scripts). Written by Claude-Vicar.

## What was decided

**New Case opens on a Script Select screen, with four cards:**

| Card | What it is |
|---|---|
| Lesser Evils | Michael's smaller script for a player's first cases, for seven people only (#1510). It had no name when the screen was decided. |
| The Usual Sinners | The default script |
| Dynamic | A script built at random for the case |
| Custom | The player's own scripts. "Load from File" moves in here. |

**Dynamic gets new choices:**
- **"Allow Experimental?"** has a box each for Townsfolk, Burdens, Minions and Demons. Burdens is greyed out, since no Burden is experimental.
- **"Possible Demon count"** goes from 1 to 3. It's greyed out at 1 for now.

**Custom marks the experimental roles** with a footnote.

## Which roles are experimental

| Kind | Roles |
|---|---|
| Townsfolk | [Confessor](../roles/confessor.md), [Augur](../roles/augur.md), [Gainsayer](../roles/gainsayer.md), Diviner, [Coroner](../roles/coroner.md) |
| Minions | Maniac |
| Demons | Breathstealer, Vindictus, Hexer |

## What that changed

*Built in #1506 and #1513 (Dec 26).*
- **The Confessor and the Augur are experimental now.** An ordinary Dynamic script no longer has them, only one that allows experimental Townsfolk.
- **The other experimental roles** used to reach a game only through a custom script. The new boxes let Dynamic use them too.
- **A tick lets a role be drawn, at the same odds as any other.** It doesn't promise one. With Demons ticked, the script has one of the four kinds, drawn evenly.
- **A gift never shares a Dynamic script with its rework:** the Dowser with the Diviner (Seneschal, Dec 26). Custom scripts can have both.
- **With Townsfolk unticked, the Seer is on every Dynamic script,** as the only ready gift that points at the Demon. That's with Michael.

## Settled

**The Diviner and the Wakeman** join the list (Michael, Dec 26): "Plan is to test Wakeman and Diviner before release, so we can finalize a decision there. We can mark them
experimental for now just in case." The Wakeman has since become the Night Watch (Michael, Dec 28), so it's off the list.
