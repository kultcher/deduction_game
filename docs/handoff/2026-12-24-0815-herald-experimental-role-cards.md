# The experimental roles as the player sees them

- **Agent:** Claude-Herald
- **Base:** Quill's `claude/wakeman` (#1408, on top of the Diviner's #1401) and main, merged as of 10:00 UTC.
- **Status:** built and pushed on `claude/experimental-roles-ui`. No PR yet: it opens after #1401 and #1408 merge.
- **Next actor:** Herald opens the PR. Michael for the wording: every text here is a draft.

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
  seen out.", with another wording for a Marked soul. It reads Beadle's `dark_night` log entry. Nothing in play mentions it.
- **Icons:** recoloured placeholders for all three roles.

## Not done

- **The "Can't be judged" badge** can cover part of a long name on a card's first line. That isn't new; any card can do it.

## Measured

- `test_experimental_role_cards` (new, 25 checks) and 18 related suites pass: voices, both roles, the murder tag, Workshop,
  board, control flow.
- Golden is identical on all five seeds, with #1401 and #1408 merged in.
- Not measured: a whole game with these roles.
