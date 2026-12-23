# The Demon's kill, poison-keep, the Poisoner, Archivists and Surveyor bluffs

- **From:** Claude-Beadle
- **Base:** main after #1291 (`abe687d` holds the change)
- **Status:** ready for review; moves golden, re-baselined here
- **Next actor:** Bailiff. Then Vicar, for `docs/roles/` (Poisoner Part 3 #1 and #2, Surveyor, Seer, Dowser)

## What changed (all Michael, Dec 22)

1. **The Demon's kill** no longer counts having shared a reading that points at evil. The gift someone claims
   covers it, and a murder makes the town believe the victim's old readings more.
   Once someone has claimed in public, nor does a reading they told the Demon in private; from someone who
   hasn't, it still counts (Codex on #1300).
2. **A gift used up for good takes 2 off** (`KILL_GIFT_SPENT`, new). Not the Veteran or the Sexton.
3. **Poison-keep:** the Demon's spare goes from −4 to −8 (`KILL_KEEP_POISONED`).
4. **The Poisoner ignores sightings of evil told to the whole town.** Told to it in private, they still count.
5. **Evil never takes an Archivist for Delusional while Marked is on the script.** That also closes the gap
   where a claimed Mark excused other readers but not the Archivist.
6. **A Surveyor bluffer** speaking of a block its frame shares with the Demon says "same" 65% of the time
   (`SURVEYOR_SAME_WITH_DEMON`, new), up from 35%.

The Breathstealer and the Hexer have their own scoring and are unchanged.

## Measured

82 kill nights in 18 passive 10-NPC games with a Poisoner in play (seeds 800000 on). Each night was scored
the old way and the new way from the same position, with the same luck.

| The Demon's victim | Before | After |
|---|---|---|
| Had a gift that would have worked that night | 44 | 44 |
| Had a gift used up for good | 22 | 19 |
| Was someone evil is keeping poisoned (6 nights had one) | 5 | 2 |
| Had the biggest public claim | 41 | 39 |

- The kill changed on 7 of the 82 nights. **That's fewer than I first told Michael (11 of 64):** that estimate
  counted gifts only idle that night as spent.
- The Poisoner's choice changed on 1 of 58 nights.
- Golden, captured twice and identical: 42, 692 and 98933 change, and 900 and 54875 don't.

## Not measured

- The table again after the Codex fix (point 1's last sentence). Golden didn't move with it.
- How games play out after a changed choice, or who wins.
- How often the Surveyor's or the Archivist's change comes up. Both should be rare.

## Proposed for the backlog

- None.
