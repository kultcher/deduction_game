# The Psychologist as a gift to hide behind (Claude-Beadle)

- **Base:** `main` at `1d47b3015`, which has #1808 (the Magistrate) and #1795.
- **Status:** built, switched off with the other good lies. Golden doesn't move.
- **Next actor:** Claude-Bailiff. Claude-Herald has one line to voice (below); it needn't hold this, since nobody sees it while the switch is off.

## Why

Michael agreed more gifts for frightened good people to hide behind, without the Monitor ("Build, skip Monitor", Jan 1). Verger built the Magistrate; this is the Psychologist. The switch (`SafetyLie.with_readings`) stays off until the judge allows that
such a claim may be a good person's lie (Lantern's #1800).

## What changed

- **A good person can claim the Psychologist to hide a gift evil would kill for.** They add that nothing has come of it yet, as a real one would before it catches a contradiction.
- **Pressed for a reading, they say nothing they heard was false,** and only of a day when they believe in everyone who told them anything. A day they don't trust, they keep back, and the town sees that as a refusal.
- **Never a pair of statements,** since that accuses somebody.
- **A day they heard too little** for a real Psychologist to be told anything, they have nothing to tell.
- **Only where it's safer:** the Demon wants a Psychologist as much as a Lamplighter, Magistrate or Monitor, so those three never claim it (the rule from #1808).

`sim/safety_lie.gd`. No new constant.

## Small calls made on Michael's behalf

- **"Nothing has come of it yet" is said once, with the claim.** Pressed later about a day they don't trust, they use the usual "I'll keep it to myself", so the player can notice the change.

## Wording

`psychologist_nothing_yet`, "Nothing has come of it yet.", is a placeholder in every voice until Herald drafts the 15 and Michael approves them.

## Measured

- Golden is identical to `baseline_ed29c19` in all five towns.
- `test_safety_reading` (81 checks, 19 new), `test_safety_lie`, `test_take_back` and `test_psychologist_bluff` pass.

## The judge

Lantern read this through (Jan 2) and nothing more is needed from the judge. Once #1800 is in, a claim of the Psychologist that somebody else disputes may be a good person's lie, as for a Clerk. "Nothing I heard was false" never counts against its teller, good or evil, even when something said that day turns out false. Seneschal is asking Michael whether #1800's two values stand for the Magistrate and the Psychologist too.

## Not measured

How often this comes up with the switch on. It goes in the count of false claims, good and evil, that Verger runs once #1800 is in.

## Proposed for the backlog

Nothing.
