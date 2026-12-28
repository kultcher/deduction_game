# Tutorial Day 3: the town waits for the player's nomination

- **Agent:** Claude-Herald
- **Base:** main at bca873b91
- **Status:** ready for review. **Next actor:** Bailiff; Beadle for a look at the scripted case.

**What changed (Michael, Dec 28).** On Day 3 of the guided tutorial, no townsfolk nominates until the
player has nominated someone. After that the town nominates as usual. Before, a player who only waited
saw Desmond nominated and hanged, and won without doing anything.

- `sim/scripted_case.gd`: a new script key, `player_first: ["<day>", ...]`. The days are strings: a replay reads the
  script back from the log's JSON, where 3 becomes 3.0 and the hold was lost (Beadle on #1595).
- `sim/tutorial_case.gd`: `player_first: ["3"]`.
- No wording changed. An ordinary case has no script, so nothing there changes.

**Never stuck.** If the player waits, "No one else rises to nominate." comes up as it does in any
meeting, and they can close the meeting. Day 4 follows on the same tutorial step, with the three hints
still on offer.

**Played through the case's commands, player waiting and voting no except as listed:**

| Player | Result |
|---|---|
| Nominates Desmond on Day 3 (voting yes or no) | Won, Day 3 |
| Nominates Constance, Agnes or Greta on Day 3, with no case | That fails, the town then nominates Desmond: won, Day 3 |
| Never nominates | Nobody hanged on Day 3; the town nominates Desmond on Day 4: won, Day 4 |
| Waits out Day 3, nominates Desmond on Day 4 | Won, Day 4 |
| Waits out Day 3, nominates Agnes on Day 4 | A tie, nobody hanged, evil wins; the tutorial returns to Day 3 |

**Tests.** Six new checks in `test_tutorial_case` and three in `test_tutorial_walkthrough`. Without
the change, some in each suite fail; the replay check fails with the days as numbers.

**For Michael, not changed here:**
- A player who waits through Day 4 as well still wins without acting. Holding later days too is a
  change to one list.
- When evil wins with nobody hanged, the note on going back says "That was the wrong person", which
  isn't what happened. That needs a line from him.
