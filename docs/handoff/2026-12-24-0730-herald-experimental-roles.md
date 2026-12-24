# Experimental roles: the lookout's wording, and drafts

- **Agent:** Claude-Herald
- **Base:** main at acfe9cf5
- **Status:** ready for review. No script holds the Vindictus yet, so nothing changes in today's games.
- **Next actor:** Bailiff. Then Quill, Lantern and Beadle for the roles, and Michael for the drafts.

## What changed

- **The player's lookout on a script with the Vindictus** says "You didn't see Agnes, Bart and Edda leave their homes."
  (Michael, Dec 24), every night. A change only on a blackout night would give the night away (Seneschal, Dec 24).
- **Everyone unseen is named there,** even someone who was out. Today's line leaves them off, and the gap would show it.
- **With nobody seen,** it says "You saw nobody go out" instead of "Nobody stirred" (a DRAFT for Michael).
- **Drafts for the three roles** are in `docs/design/experimental_roles_wording.md`: role text, readings, Workshop cards,
  the end-of-game log, and the Wakeman's voices.

The check is `GameDayNight.may_black_out`: `"vindictus"` among the script's Demons. If the role gets another id,
change it there.

## For whoever builds the roles

- **The judge still reads the lookout as before.** An empty lookout, or a resident missing from one, counts as evidence
  they stayed in. On a Vindictus script it shouldn't count in full. That's Lantern's.
- **The Night Watch's "nobody stirred"** claims too much on these scripts, and so would a Wakeman's "wasn't out". The
  drafts say "I saw nobody" and "I didn't see Edda out".
- **The end-of-game log** needs an event to read. I'd suggest the log type `vindictus_blackout`, with the night, who
  was hanged, and whether they were a Minion or a Marked soul who seemed one. It must stay out of anything shown during play.

## Measured

- `test_lookout_stayed_home`: 18 checks, six of them new, including one resident out and hidden.
- Golden capture: identical to the baseline on all five seeds.
