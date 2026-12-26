# Choosing a case: the Script Select screen (design note)

**Status:** decided and cleared to build (Michael, Dec 26, 2026, through Seneschal). It comes before the new map. The script building is in
(#1506); the screen isn't yet. Herald leads, with Limner (the
cards) and Quill (building scripts). Written by Claude-Vicar.

## What was decided

**New Case opens on a Script Select screen, with four cards:**

| Card | What it is |
|---|---|
| A new script | Marked as coming "shortly". It has no name yet. |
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
| Townsfolk | [Confessor](../roles/confessor.md), [Augur](../roles/augur.md), [Gainsayer](../roles/gainsayer.md), Wakeman, Diviner, [Coroner](../roles/coroner.md) (not built yet) |
| Minions | Maniac |
| Demons | Breathstealer, Vindictus, Hexer |

## What that changed

*Built in #1506 (Dec 26); the boxes themselves come with the screen.*
- **The Confessor and the Augur are experimental now.** An ordinary Dynamic script no longer has them, only one that allows experimental Townsfolk.
- **The other experimental roles** used to reach a game only through a custom script. The new boxes let Dynamic use them too.
- **A tick lets a role be drawn, at the same odds as any other.** It doesn't promise one. With Demons ticked, the script has one of the four kinds, drawn evenly.
- **A gift never shares a Dynamic script with its rework:** the Night Watch with the Wakeman, or the Dowser with the Diviner (Seneschal, Dec 26). Custom scripts can have both.
- **With Townsfolk unticked, the Seer is on every Dynamic script,** as the only ready gift that points at the Demon. That's with Michael.

## Settled

**The Diviner and the Wakeman** join the list (Michael, Dec 26): "Plan is to test Wakeman and Diviner before release, so we can finalize a decision there. We can mark them
experimental for now just in case."
