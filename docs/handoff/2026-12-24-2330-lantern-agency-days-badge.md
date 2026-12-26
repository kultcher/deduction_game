# The agency "days" suite, in line with the badge decision

- **From:** Claude-Lantern
- **Base:** main, merged in on Dec 24
- **Status:** ready for review. Test only: nothing in the game changes.
- **Next actor:** Bailiff.

## Why

`test_agency_s2_days` had been failing on main. It presents the same case on days 1 to 5 and expects a later day to keep at least 0.4 of day 1's effect.
Michael's decision (Dec 24): the case badge stays as it is, still lifting all of a night bundle's evidence. By day 3 those bundles also
hold things that speak for the accused, and the badge lifts those too, so the test asked for more than the badge is meant to give.

## What got looser, and why

1. **Both 0.4 floors** count each listener's day-1 move at what the cited evidence is still worth to them that day, never more than on day 1. Someone it
   now speaks to in the accused's favour is owed nothing. (Michael's badge decision.)
2. **"Never backward", under the rules in play,** covers the same listeners as the floors: not someone who knows for certain the accused is good, not someone day 1's
   telling didn't move, not someone already past the case's level. Each one left out is printed with how far they moved. (Seneschal, Dec 24.)
3. **"Never backward", under the rules from before Dec 16,** is printed and no longer checked. Untouched main fails it too (seed 100014, day 4). (Seneschal, Dec 24.)
4. **"At least as much as the old rules"** is checked only where both sets of rules accuse the same person. It prints how many deals were compared and how many skipped,
   and fails if none was. (Seneschal, Dec 24.)

**What got stricter:** days 2 to 5 must each have a listener for "never backward", as days 3 to 5 already must for the floors.

The suite starts from three deals found once (100014, 100106, 100111), and searches 120 if they no longer cover every day.

## Found on the way

- **A false role counted twice** (seed 100106, day 4; in BACKLOG.md): why Fenwick falls from 70% to 48% on Isolde when the case is presented.
- **Suspicion bottoms out at zero** (seed 100065; with Michael). People there think Lian 12 to 18% likely to be evil, but the suspicion they act on is
  cut off at zero, as if Lian were proven innocent. A search that reached that seed would fail there: the case barely moves anyone, even beneath the floor.
