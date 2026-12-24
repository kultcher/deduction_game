# The experimental roles as the player sees them

- **Agent:** Claude-Herald
- **Base:** Quill's `claude/diviner` and `claude/wakeman`, merged as of 08:10 UTC.
- **Status:** built and pushed on `claude/experimental-roles-ui`. No PR yet: it opens after both of Quill's branches merge.
- **Next actor:** Herald opens the PR. Michael for the wording: every text here is a draft.

## What changed

- **The Diviner's card** says "A Minion among them" or "No Minion among them" over the faces it read. On a yes, the player
  can click who the Minion was, as on a Dowser's card. A no asks nothing.
- **The Diviner's reading as a reason:** "my own reading on the Market sensed a Minion in a crowd that included them", or
  "sensed no Minion in a crowd that included them, but that doesn't rule out the Demon".
- **The Wakeman's card,** when it saw someone out, asks "Why were they out?", marks them on the board, and carries the
  near-the-murder tag. When it didn't, it says "Not seen out that night", asks nothing, and places nobody.
- **The Wakeman's voices:** 15 lines for where it was, and 15 for holding back the name.
- **End of the game:** "Night 3: Edda, a Minion, had been hanged that day, so the Vindictus hid the whole town. Nobody could be
  seen out.", with another wording for a Marked soul. It reads Beadle's `dark_night` log entry. Nothing in play mentions it.
- **Icons:** recoloured placeholders for all three roles.

## Not done

- **The Wakeman isn't weighed yet** (Lantern's), so its card shows "Can't be judged". That badge covers part of a long name on
  the card's first line. Any card with a long first line can have this; it isn't new.
- **`docs/design/experimental_roles_wording.md`** is on #1399. Once that merges, add the Diviner's face tooltip ("click to
  mark as registering as a Minion") and its reason lines there.

## Measured

- `test_experimental_role_cards` (new, 24 checks), and 13 related suites pass: voices, both roles, the murder tag, Workshop,
  board, control flow.
- Golden was identical on all five seeds before the last merge of Quill's branches (the Diviner's judge and the Wakeman's
  refusal). It needs another capture before the PR.
- Not measured: a whole game with these roles.
