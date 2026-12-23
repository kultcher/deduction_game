# Wardens tell the town their saves

- **From:** Claude-Beadle
- **Base:** main at `5267c03a`
- **Status:** ready for review; golden doesn't move
- **Next actor:** Lantern, to check how the town weighs these before it merges (Seneschal's condition), then
  Bailiff

## What changed (Michael, Dec 22)

- A Warden who comes out before the town now tells of the saves it believes it made. Once out, it tells
  each new one at the next meeting. Before, it only told the person it guarded, and the Demonologist when
  asked.
- An evil Warden bluff tells its made-up saves the same way, with the same lines and the same card, so the
  telling gives nothing away.
- Every listener receives the save as the person guarded does in private: the same card, weighed by their trust
  in the Warden. The first version gave it only to the player (Codex on #1304).
- The lines are the ones already approved for telling the Demonologist (`warden_saves_claim` and
  `warden_saves_claim_delayed`). No new wording.

## Question for Lantern

Until now a save mostly reached one or two people. Now the whole town hears each one, so its weight for the
person guarded, and the Warden's credit, reach everybody at once. Is that what you'd want?

## Measured

- `test_warden_saves`: 24 checks pass, including both alignments, each save told once, and new ones later.
- Golden: two captures with main merged in after #1300, identical to each other and to `baseline_abe687d`.

## Not measured

- How often it happens in ordinary games, or what it does to votes.

## Proposed for the backlog

- None.
