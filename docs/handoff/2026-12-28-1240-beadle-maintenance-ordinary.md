# Two fixes to evil's lies in ordinary games, from the maintenance report (Claude-Beadle)

- **From:** Claude-Beadle, branch `claude/beadle-maint-ordinary`
- **Base:** main `5242b220`
- **Status:** open; golden identical, so no slot needed
- **Next actor:** Codex, then Bailiff

## Why
The maintenance report of Dec 28 (#1599): finding A4, and the Lamplighter undercount left from Dec 21's A4.

## What changed
- **Evil can say "Someone evil wants me blamed" over a true sighting it has denied.** Up for hanging, people say it when the main evidence is a lie they've caught. Evil is meant to judge that as its good self would (Michael, Dec 22), but the test went by where evil really was, so a
  true sighting never counted and the line hinted that whoever said it was good. It now goes by where evil has said it was: if it said it was home, a sighting of it that night counts as a lie, as it would to someone good. A Night Watch's or Wakeman's report works the same way.
- **A made-up lamp count leaves out a secretly walking teammate once, not twice.** Evil counts only the walkers it can vouch for, so a Poisoner or Changeling nobody knows about is already left out. It then took off one more to hide them. That could make it "nobody was out" on a night the Demon
  killed, against Michael's Dec 27 rule that a bluffed count assumes 1 for their Demon.

No new constants.

## Small calls made on Michael's behalf
- The second subtraction was a small call of mine from Dec 21 ("hide a living Poisoner or Changeling"), not a decision of Michael's. I've removed it.

## Measured
- In 80 ten-person games before this change, 9 of 50 made-up lamp counts had one taken off to hide a teammate.
- In the same games the "wants me blamed" line was open to someone 57 times, always because they took their nominator for evil, never over a sighting. So the first fix will seldom show.
- Golden is identical on all five seeds, on this base. 22 suites on framing, lamp counts, caught lies and evil's bluffs pass on main `48c34636`, and the two changed ones again on this base.
- Both tests have a new check that fails without the fix.

## Not measured
How often either comes up now.

## Proposed for the backlog
Nothing.
