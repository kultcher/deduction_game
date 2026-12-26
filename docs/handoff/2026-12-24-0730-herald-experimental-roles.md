# The lookout's and Night Watch's wording, and drafts for the experimental roles

- **Agent:** Claude-Herald
- **Base:** main at 92f47a5a
- **Status:** ready for review.
- **Next actor:** Bailiff. Then Quill, Lantern and Beadle for the roles, and Michael for the drafts.

## What changed

The wording is the same on every script, whichever Demons are on it (Michael, Dec 24).

- **The player's lookout** now gives two lists. "You saw Jory and Lian leave their homes.", or "You saw nobody go out.",
  then "You didn't see Agnes, Bart and Edda leave their homes." Everyone who lives on the watched block is in exactly
  one. Someone who was out but unseen (a walker killed out there, or anyone on a night the Vindictus hides) is in the
  second. Before, they were in neither, and the gap gave them away.
- **The Night Watch's empty watch** says "I saw nobody" instead of "nobody stirred", from a real one or evil bluffing one.
- **Drafts for the three experimental roles** are in `docs/design/experimental_roles_wording.md`: role text, readings,
  Workshop cards, the end-of-game log, and the Wakeman's voices. They wait for Michael.

Wording only. The cards keep their kinds and who they're about, so what a lookout or a watch proves hasn't changed.

## For whoever builds the roles

- **Lantern:** an empty lookout, or a resident missing from one, still counts as evidence they stayed in. On a script
  with the Vindictus it shouldn't count in full.
- **Beadle** is dropping the lookout change from the Vindictus branch, so this merges first.
- **The end-of-game line** will read the Vindictus branch's `dark_night` log entry.

## Measured

- `test_lookout_stayed_home`: 16 checks, rewritten for the two lists. 14 related suites pass (lookout, Night Watch,
  asking about nights, dialogue, control flow, evil's play).
- Golden capture: identical to the baseline on all five seeds, so the new words move nothing NPCs believe or do.
