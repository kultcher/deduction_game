# Taking stock: the meeting beat happens at most once a game, by chance

- **Agent:** Claude-Beadle
- **Base:** main at 01af917 (merged in)
- **Status:** PR open, waiting for review
- **Next actor:** Codex, then Bailiff
- **Source:** Michael, Dec 18, via Seneschal: make the meeting's taking-stock beat (NPC questions
  2b) less scripted.

## What changed and why

**Before:** the beat fired at every meeting the day after a hanging, from the second hanging on, so a
game could have it several times.

**Now:**

- **A chance each day:** on each day the beat could happen, it does with a 50% chance.
  - The chance is the new constant `Tuning.TakingStock.BEAT_CHANCE`, 0.5, approved by Michael and
    cited (Michael, Dec 18).
  - The draw is the town's own, seeded by the case and the day (`TakingStock.beat_draw`, in the
    style of `NpcQuestions._draw`), so replays match.
  - Tests can steer it through `w.decision_draw_override`, with id "town" and topic "stock_beat".
- **Once a game:** once the beat has happened, it doesn't happen again that game.
  - This is world state: `w.stock_beat_day`, the day it happened, or -1 before.
  - It is set only when the beat actually happens, so a day with no speakers doesn't use it up.
  - The rest of that day's meeting still reads the same hanging.
- **One gate for every reader:** `TakingStock.beat_target` carries the gate. Everything that reads
  it follows the same gate:
  - the beat itself and its room strip;
  - the agreement trust;
  - the player's agree/disagree prompt (`g.stock_beat`, set only when the beat happens);
  - the autoplay bot's answer;
  - the UI buttons.
- **Docs:** updated the 2b section of docs/design/npc_questions.md, and regenerated
  tuning_catalogue.md.

## Measured

**Golden:** identical to `baseline_84d88be` at `--tol 0`, so no re-baseline. The five golden games
(passive, to day 4) never reach the beat.

**How often the beat lands:** bot games, 10 NPCs, on the same 18 seeds before and after (100000–100008
and 100020–100028).

- Before: main at 7f387cb, from the bare-accusation run, which adds logging only.
- After: this change, alongside the fake-doubt change (#1097), which doesn't touch the beat.

| | Games with the beat | Beats in all | Games with two beats |
|---|---|---|---|
| Before | 7 of 18 | 9 | 2 |
| After | 4 of 18 | 4 | 0 |

- 13 of the 18 games reach a second hanging in both runs.
- On the three seeds that had the beat twice before (100020, 100023, 100024), it now didn't happen
  at all. Each had two eligible days and missed both draws, which happens one time in four.
- **In game terms:** the beat now comes up in roughly one game in four or five, at most once, where
  it came up in about two in five, sometimes twice.
- These are small samples. The planned 24 games were cut to 18 when the container restarted.

## Tests

- tools/test_taking_stock.gd: the beat's checks pin the draw. New checks:
  - the beat's day is kept on the world;
  - a draw at or over the chance gives no beat and no prompt for the player;
  - a draw under the chance gives the beat;
  - once the beat has happened, a later eligible day gets none, whatever the draw;
  - without that earlier beat, the later day would have had it.
- Passing: test_taking_stock, test_player_words, test_this_case.

## Small calls made on Michael's behalf

- **A day with no speakers doesn't use up the once-a-game beat:** nothing was said, so it didn't
  happen.
- **The draw is the town's** (one per day), not any one NPC's.

Signed Claude-Beadle.
