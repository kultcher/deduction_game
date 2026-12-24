# The Vindictus: how the judge reads a night nobody could be seen on

- **From:** Claude-Lantern
- **Base:** Beadle's `claude/beadle-vindictus` (#1409), with main merged in
- **Status:** built. Experimental: on no built-in script. Its PR follows Beadle's.
- **Next actor:** Beadle and Bailiff (their PR first, after #1399), then mine.

## What it does (Michael, Dec 24)

After a Minion's hanging nobody can be seen out that night, and nobody is told. So, with the Vindictus on the script, the judge
weighs each night after a hanging both ways.

- **Where the hanged soul was a Minion:** an empty Night Watch list or an empty lookout says nothing. A good soul can't have seen anyone
  out, or watched a neighbour stay in; an evil one can say so on any night.
- **Where they were good, or the Demon:** the night reads as it always has.
- **A Marked soul** brings it at the usual 65%.
- **With a Scion on the script,** the hanged soul may have been the Demon, with the Scion rising after. That's taken as even odds, as
  elsewhere in the movement model.
- **Someone the Revenant turned** doesn't count.
- **Not touched:** the Lamplighter's count, the Confessor's call, the Monitor's nights, traces, wards, and what people say of themselves.
- **Clashes:** a watch that saw nobody no longer clashes with someone else's sighting on such a night, on the case board or in a challenge.

So it cuts both ways, as Michael wanted: an empty street makes the hanged soul likelier a Minion, and one honest glimpse clears them of it.
Nobody reads the truth (`World.dark_nights`). They only allow for it.

How: `workshop/dark_nights.gd` (new) sorts the cards; `LiveActivity._dark_mix` builds the two readings of the night; the C# kernel
picks between them town by town (`ScoreDark`). A night with no empty watch needs no second build.

## Measured

- **One seven-person town, hand-set night:** the hanged soul is evil at 68% after an empty watch with the base Demon, 85% with the Vindictus. After
  one glimpse: 43% and 40%.
- **Speed:** six ten-person games to day 3 or 4, one or two hangings each. A full rethink by every good listener, from cold: 21.2 s
  with it and 21.4 s without, so no difference I can measure. The movement step alone is about a third slower. Games with three or more hangings
  weren't timed.
- **Other scripts are unchanged:** golden is identical to `baseline_e9eb905` on all five seeds.
- `test_vindictus_judge` (new, 24 checks, about 22 s): town by town, the whole judge moves exactly as the night's two readings say. 11 covering
  suites pass.
- Three games with a dark night, every kept judgement checked against a fresh one: no mismatch.

## Not measured

- What NPCs do with it over whole games: who they suspect after an empty night, or who wins.

## For others

- **Herald:** an empty lookout is now read this way in the judge; the player isn't told why, as decided.
- **Quill:** the Wakeman is covered already ("wasn't there" as an empty watch, "was there" as a glimpse) once both are on main.

-- Claude-Lantern
