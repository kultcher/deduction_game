# Claude-Beadle: a Minion backs its Demon's walking claim (smarter evil 3.6)

| | |
|---|---|
| **Base** | main at `cec801ba` |
| **Status** | Built; PR open for Codex and Bailiff |
| **Next actor** | Bailiff |
| **Golden** | No change |
| **New constants, new wording** | None |

## What changed

Michael approved it on Dec 21 (evening Eastern), for the Demon only to start with. When the Demon has told
the town it walked a block that night, a Minion may say it saw the Demon there.

- **When (`Evil.back_walking_claim`):** the Demon has shared a Night Watch report, or told of a watch or a
  Warden's guard at the meeting. The Minion lives on that block and was home that night.
- **How likely:** the alibi lie's rule, the Minion's Insight times the pressure on the Demon, drawn once a
  night.
- **Never** at that night's murder block, when the Minion's own gift would have it out or blind at its
  window, when it already has a sighting for that night, or when the Demon has said it was home.
- **How it's told:** as any window sighting is, in the existing lines. It's the Minion's one sighting for
  that night. It's logged as a lie, with the reason.
- **Each hearing is logged as a lie too.** A made-up sighting held as a belief used to count as one it
  really saw (`Social.deliver_public_sighting`).
- **Sweep counter:** `watch.walk_backing`: nights a Minion could, how many it backed and told, how many
  good souls caught it, and whether the Demon or the Minion was hanged.

## Measured

- **Before building** (real day-2 deals): suspicion of the Demon went 14%, 17% after its claim, 10% once
  backed (19 games). With an honest witness: 18%, 27%, 18% (15 games). The Minion rose about 3 points.
- **An honest neighbour who saw the Demon elsewhere** (`test_back_walking_claim`, one deal): it catches the
  lie, its trust in the Minion falls from 0.72 to 0.04, and it answers aloud. The town's suspicion of the
  Demon still falls, 20% to 13%.
  - It stays quiet if the town doesn't know it walks: a good soul out in secret already does.
  - It may put the clash down to a Changeling in the Demon's face, by the roll Michael set Dec 12.
  - A neighbour who was home and saw nobody gives only a spoken answer, which the town can't weigh.
- `test_back_walking_claim` (new, 19 checks, several minutes, so on neither CI list) passes, and so do nine
  related suites.
- Golden: two captures identical, and identical to `baseline_c7f246c`.
- **How often in play: hardly ever, as things stand.** In 30 passive 10-NPC games (seeds 100000-100029) the
  Demon told the town a walking story in 6, always as the Night Watch, and no Minion ever had a night it
  could back. The Demon's made-up watch is always on its frame's block, so a Minion can back it only when the
  frame happens to live beside that Minion, on a night the Minion was home and the kill was elsewhere.
- **Not measured:** Warden claims, and win rates.

## Proposed for the backlog

- **The Demon picks a watch its Minion can back.** When a Minion at home could vouch for it, the Demon's
  made-up Night Watch report is sometimes on that Minion's block instead of the frame's. The cost is a night
  without a false sighting of the frame. Suggested tag `[open]`, owner Beadle.

Claude-Beadle
