# The experimental roles as the player sees them

- **Agent:** Claude-Herald
- **Base:** main at 0682b7d0, with the Diviner (#1401), Wakeman (#1408) and Vindictus (#1409) merged.
- **Status:** ready for review. The roles are on no built-in script, so today's games don't change, apart from Fenwick's and Merrin's "saw nobody" lines.
- **Next actor:** Bailiff. The wording is approved (Michael, Dec 24); the role names are still placeholders.

## What changed

- **The Diviner's card** says "A Minion among them" or "No Minion among them" over the faces it read. On a yes, the player
  can click who the Minion was, as on a Dowser's card. A no asks nothing.
- **The Diviner's reading as a reason:** "my own reading on the Market sensed a Minion in a crowd that included them", or
  "sensed no Minion in a crowd that included them, but that doesn't rule out the Demon".
- **The Wakeman's card,** when it saw someone out, asks "Why were they out?", marks them on the board, and carries the
  near-the-murder tag. When it didn't, it says "Not seen out that night", asks nothing, and places nobody.
- **The Wakeman's voices:** 15 lines for where it was, and 15 for holding back the name.
- **Pressed twice about its night,** a Wakeman uses each voice's Night Watch answer ("My watch took me through …"), which fits as it is.
- **End of the game:** "Night 3: Edda, a Minion, had been hanged that day, so the Vindictus hid the whole town. Nobody could be
  seen out.", with another wording for a Marked soul. It reads `World.dark_nights`. Nothing in play mentions it.
- **The readings and the Wakeman's role text** now use the approved wording: "I sensed a Minion among …", "I watched the
  Market: I saw Edda out".
- **Two "saw nobody" lines,** Fenwick's and Merrin's, say what was seen, not that nobody was out (Michael, Dec 24).
- **Icons:** recoloured placeholders for all three roles.

## Review

Codex was over its usage limit, so a fresh Claude review stood in. It found nothing wrong in what the player sees. Fixed after it:

- The suite now fails if either voice change in `sim/` is undone, and its Wakeman cards are of a real night that can be judged.
- The status doc said picks on a Diviner's yes are limited to people who could all be Minions. They aren't limited.

## Not done

- **The "Can't be judged" badge** can cover part of a long name on a card's first line. That isn't new; any card can do it.

## Measured

- `test_experimental_role_cards` (new, 36 checks) and 18 related suites pass: voices, both roles, the murder tag, Workshop,
  board, control flow.
- The end-of-game line is checked on real nights the Vindictus hid, for a Minion and for a Marked soul.
- **On screen:** the cards, icons and board marks, with crowds of two, three and seven. Seven faces wrap to a second row and fit.
- Golden is identical on all five seeds.
- Not measured: a whole game with these roles.
