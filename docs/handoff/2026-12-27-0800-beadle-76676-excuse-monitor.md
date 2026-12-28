# 76676: one excuse for two sightings, and a bluffing Monitor keeps its cover (Claude-Beadle)

- **From:** Claude-Beadle, branch `claude/beadle-76676-excuse-monitor`
- **Base:** main `745ce1ac`
- **Status:** ready for review
- **Next actor:** Bailiff

## What changed and why (Michael's notes on playtest 76676, via Seneschal, Dec 27)
1. **Greta gave the Changeling excuse twice in a row, word for word,** answering Merritt and then Howell about the same night. When two people saw someone on the same night,
   one "that was a Changeling" now covers both. Answers that name the witness ("X says I was out") are still given to each.
2. **Constance, bluffing the Monitor, said nobody walked past her house,** though Edda had claimed the Lamplighter before the town, and a Lamplighter passes every house. It was a random
   pick, not a frame. A bluffing Monitor who knows someone claims the Lamplighter now names a Lamplighter where it would have said "nobody" or picked at random. It still may not when evil
   frames that person, since "nobody walked" then catches them out. A broken good Monitor isn't affected.

## Small calls made on Michael's behalf
- Only the Lamplighter counts as a walker whose round passes every house. A Night Watch, Wakeman or Warden goes to one place, which a bluffer can't know.
- Pointing at whoever evil frames still comes first, when they live on the Monitor's street.
- When the Lamplighter claim is a teammate's bluff, the Monitor still doesn't name it, as before. It may say nobody walked, which doesn't fit that claim.

## Not changed
Asked again later in the same meeting, someone who says they met their own face uses the same line again. Michael ruled on Dec 22 that they say so every time, so other words would be his.

## Measured
- Golden is identical (one capture).
- 11 related suites pass. New checks in `test_monitor_rework` (with the Lamplighter claimed, 60 of 60 readings name one) and `test_lied_rebuttal`.

## Not measured
Win rates, and how often either comes up in bot games.

## Proposed for the backlog
A bluffing Monitor whose teammate claims the Lamplighter can still contradict that claim. Suggested tag `[open]`, owner Beadle.
