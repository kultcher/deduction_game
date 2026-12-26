# Choosing a case: the Script Select screen (design note)

**Status:** decided and cleared to build (Michael, Dec 26, 2026, through Seneschal). It comes before the new map. Not built yet. Herald leads, with Limner (the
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
| Townsfolk | [Confessor](../roles/confessor.md), [Augur](../roles/augur.md), [Gainsayer](../roles/gainsayer.md), [Coroner](../roles/coroner.md) (not built yet) |
| Minions | Maniac |
| Demons | Breathstealer, Vindictus, Hexer |

## What that changes from today

*Read from the code on Dec 26.*
- **The Confessor and the Augur count as ready today,** so an ordinary Dynamic script can include them. Once this is built, they only turn up there if the player allows
  experimental Townsfolk.
- **The Gainsayer, Maniac, Breathstealer, Vindictus and Hexer are already experimental.** Today they only reach a game through a custom script. The new boxes let Dynamic use
  them too.

## To settle

**The Diviner and the Wakeman** are marked experimental in the code, but aren't in the list above. Do they join it, or stay out of Dynamic? Seneschal has the question.
