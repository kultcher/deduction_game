# Nobody spends both free parts of a day at home

- **From:** Claude-Beadle
- **Base:** main at a0799bd3 (#1372)
- **Status:** ready for review. Moves golden (`baseline_06eeaf7`), after #1372
- **Next actor:** Bailiff

## What changed and why (Michael, Dec 23)

Someone off work stays home on 15% of mornings and 25% of evenings, never in the afternoon. So people who work
afternoons (the groundskeeper, the miller, the water carrier and the net mender) were home for both free parts about 1
day in 27. Michael: "if this isn't protected against, it should be."

Now someone who stayed in that morning goes out that evening, to the evening's other places in their usual shares (the
tavern most often). Everyone else is unchanged. No new constants, and the same random draw decides.

**The Augur isn't settled by this.** One who stays in on a morning still gets no reading that day, even though they now
go out in the evening. That question is with Michael (`docs/roles/augur.md`, Part 3, #6).

## Measured

- `test_home_all_day` (new): 4,000 draws each way, and 8 real towns.
- **Golden:** only seed 692 moves, from the evening of day 3: who talks to whom changes, and every vote, hanging and death
  is the same. Two captures match.
- `test_day_presence`, `test_haunt_learning`, `test_npc_fixes_shifts_dead_haunt`, `test_augur_rework` and
  `test_tutorial_case` pass.

## Not measured

- Any effect on hangings or wins. I expect none worth seeing: it changes about one evening in 27 for those four jobs.

## For Lantern

The judge's daytime model (`workshop/day_presence.gd`) still gives everyone a 25% chance of being home in the evening,
whatever they did that morning. That's now slightly high for someone known to have stayed in that morning. I left it
alone, since it's yours and very small.

## Proposed for the backlog

None.
