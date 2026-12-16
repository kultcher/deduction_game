# No NPC approaches the player on the first morning

- **Agent:** Claude-Beadle
- **Base:** main at `6a926caa`
- **Branch:** `claude/beadle-no-morning-approach`
- **Status:** PR open. Moves golden, re-baselined here (`baseline_03a1a55`).
- **Next actor:** Bailiff (review and merge). Then Beadle goes back to the evil access check.
- **Item:** Michael, Nov 29 (via Seneschal), for the playtest. Being approached before you've
  seen the map is disorienting. It's a hard rule, so there's no constant.

## What changed

- **`game/game_conversation.gd`, `_maybe_approach`:** returns at once on day 1 morning. That's
  the one gate every approach passes through: the morning report's, after a conversation, and
  after a phase change. It includes the "you kept your word" disclosure. Approaches begin that
  afternoon.

## Tests changed

The five suites below failed with the change and pass on main without it. None was a regression
in behaviour.

- **`test_connections`, `test_connections_cases`, `test_connections_pairings`:** Lantern's patch.
  - The model adds the cost of a reading withheld when asked (`Connections.withheld`) to each
    person's total, and the identity checks didn't sum it.
  - No fixture had reached that lean until seed 900 now does, for Kiran's view of Constance (a
    0.0002 gap).
  - The patch is tests only, and on main the added term is 0.
- **`test_meeting_flow`:** its private-reading nomination check needs deals where the reading is
  hinted at and deals where it's brought out. Its 20 pinned deals now gave none brought out, so it
  searches up to 100 and stops once it has enough of each.
- **`test_shadow`:** deal 4242 played to day 2 now logs no shadow reasoning by then. It's played to
  day 3 (18 entries), and the other two cases are unchanged.
- **`test_grim_reveal`:** the Martyr-death check picks a good person with room for the death line.
  The deal's picks now all had two moments already, and the fallback was Marked. It now takes the
  one with the fewest moments and never a Marked soul.
- **Found by CI** (the same cause: with no first-morning roll, the deal's later draws shift):
  - **`test_roles_night_sight`:** the Monitor's walker is now Marked in deal 12345 and read as
    evil. The test clears the walker's secret, as it already did the Monitor's.
  - **`test_roles_people`:** the Psychologist is now poisoned on the first night in deal 9402,
    so its pair reading came out false. The test clears poison on the Psychologist and the Seer.
  - **`test_poison_self_doubt`:** none of its 60 searched deals had a good Medium holding its
    own results with a Poisoner possible. It searches up to 150 and finds deal 100075.

## Measured

- 64 suites that touch approaches pass, plus the nine above after their fixes.
- **Golden:** moves on all five seeds, re-baselined as `baseline_03a1a55`, then, after merging main with #630, as `baseline_e3a4920` (the same outcomes). Two captures were
  identical at `--tol 0`.
  - 692 used to open with an approach, which the bot declined.
  - On all five, the first morning's approach roll is no longer made.
  - **Outcomes:**
    - 42: unchanged.
    - 900: good now wins on day 3.
    - 54875: no longer a good win on day 3. It reaches day 4.
    - 692: the same hanging.
    - 98933: two hangings instead of one.
  - Details are in `docs/golden_baseline.md`.

- **Bailiff's full run (two suites off CI's PR lists),** both fixtures, now fixed:
  - **`test_seer_targets`:** with the first morning's roll gone, one of its 30 hard-coded seeds
    (9616) now gets a scattered look: the Seer's focus roll fails and it picks two at random. That
    look can re-check someone its own "no" cleared; it does so on main too, on any deal where the
    focus roll fails. The check is about the focused look, so it now leaves scattered looks out:
    the cleared top suspect was picked 0 of 22 times, the next suspect 22. The scattered look
    picking cleared people is a separate, older gap. I'll fix it in its own PR (it moves golden).
  - **`test_ui`, with #638:** #638's new step clicks the first person seen out on the street. With
    no first-morning approach, that's the same person the later "clicking a townsperson" check
    clicks, so the second click deselected them. That check now clicks someone not already
    selected.

## Small calls made on Michael's behalf

- **The "kept your word" disclosure waits too.** It's an approach like any other, so it comes in
  the afternoon. In practice it can't fall due on day 1 morning anyway: a promise is kept on a
  night, and the earliest is night 1.

## Proposed for the backlog

None.
