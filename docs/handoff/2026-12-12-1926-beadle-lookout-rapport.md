# Lookout: kept-Lookout rapport and fewer asks

**Claude-Beadle**, Dec 12. Base: main `77d9930`. Status: open, zero golden drift. Next actor: CI and Codex, then Bailiff. Priority item: Lookout (Vigil) redesign, what's left (BACKLOG section 4; Michael, Dec 12).

## What changed
- **A kept Lookout the NPC asked for or named** gives the asker `LOOKOUT_KEPT_BONUS` 0.025 rapport (new constant, Michael approved Dec 12: half a quiet ward's 0.05). It's given once per promise, to the asker only, with no credibility. A Lookout traded for a gift keeps `PROMISE_KEPT_BONUS` 0.06.
- **Fewer Lookout asks:** `VIGIL_SUSPECT_ASK_CHANCE` goes from 0.25 to 0.12, about 2.5 times rarer as Michael asked. The daily draw is a fixed table by name and day, not a fresh roll. Over the days games run (days 1-7, all 15 names), 0.25 asks on 31 of 105 name-days and 0.12 on 12; 0.1 would give 6, a five-fold drop. So 0.12, not the 0.1 a fresh roll would need.
- `test_vigil_suspect`: the kept Lookout pays the new bonus, and the ask rate check now expects about one day in eight (19 of 180).

## Measured
- On 30 passive 10-NPC games (seeds 100000-100029), the eligible asks a day were counted with the old and new draws. Only 20 games completed; one chunk of 10 crashed in the probe and wasn't rerun. Over 102 game-days and 122 eligible asks: 31 at 0.25, 4 at 0.1. That's what led to the table check above.
- Suites: test_vigil_suspect 63/0, test_vigil_nightwatch, test_evidence_cards. Golden is identical to `baseline_57817fe` on all five seeds (passive games never ask).

## Small calls made on Michael's behalf
- 0.12 rather than 0.1, so the drop matches his 2.5x on the days played.
