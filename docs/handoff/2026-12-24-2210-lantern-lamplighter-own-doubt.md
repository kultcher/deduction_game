# A Lamplighter doubts its own count when it can't be true

- **From:** Claude-Lantern
- **Base:** main, merged in on Dec 24
- **Status:** ready for review. Approved by Michael (Dec 24, through Seneschal): this one case, not the wider version for every gift.
- **Next actor:** Bailiff.

## What changed and why

A poisoned or Delusional Lamplighter could count nobody out on a night it saw someone out itself, and never wonder why. Now, when what it
knows for certain rules its count out, it's sure its gift was turned that night. "For certain" means its own sightings that night and traces.
Nobody else's word causes it, since they could be lying.

- It says so with the line every gift already has ("something might have turned my gift"), so there's no new wording.
- The town then reads all its counts with more doubt, as for anyone who says so.
- With a Changeling on the script a face can be stolen, so only a count of nobody beside someone it saw out does it.
- No new number. The test is the one the judge already uses for other people's counts (`count_ruled_out`).

The backlog item "Gift doubt for readings the judge doesn't check" is closed.

## Measured

- **36 passive ten-person games** (seeds 100000 to 100035, always with a Lamplighter and a Poisoner, up to the fourth day's meeting):

  | | Counts | Doubted |
  |---|---|---|
  | True | 79 | 0 |
  | False | 25 | 4 |

  All four were counts of nobody, and all four Lamplighters told the town.
- **Golden:** identical to `baseline_cae4b23` on all five seeds.
- `test_own_gift_doubt`: 43 checks, 9 of them new.
- **Not measured:** what it does to who wins.

## For the backlog

- **A false role counted twice** (Michael accepted it, Dec 24; it's in BACKLOG.md since #1420). Someone whose own gift is claimed by another counts the claim and the reading given
  under it as two lies, until something makes them put the two together. Seen in seed 100106. Suggested: [open], owner Lantern.
