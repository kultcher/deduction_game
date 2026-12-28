# Four fixes for the experimental roles, from the maintenance report (Claude-Beadle)

- **From:** Claude-Beadle, branch `claude/beadle-maint-experimental`
- **Base:** main `5242b220`
- **Status:** open; golden identical, so no slot needed
- **Next actor:** Codex, then Bailiff

## Why
The maintenance report of Dec 28 (#1599), findings A7, A8, A10 and A11. It was made by reading code, and none of these has been seen in a played game. The new Coroner checks fail without the fixes. The Diviner and quiet-night ones haven't been shown to: the Diviner's needs a helper the old code lacks.

## What changed
- **A Diviner's "no Minion" no longer puts evil off framing those people as the Demon.** It leaves them free to be the Demon (Michael, Dec 24). It still puts evil off framing them as a Minion, and still cools the town's suspicion of them a little.
- **Nobody backs a nominee with a reading that clears them of only one thing:** a Diviner's "no Minion" or a Gainsayer's "not the Demon". They said "It speaks for them", as if it cleared them entirely.
- **A Coroner turned by the Revenant's curse gives one list, not two.** If the town has heard its real one, it makes up no other and doesn't claim to be keeping back whom it chose. If it named someone in private, it keeps to that name.
- **A Coroner's choice passed on by a friend reads as something done.** It was "they chose Edda, before the meeting on day 2. If they die, they'll learn what was done to them", said of someone already dead.
- **The Demon doesn't fake a quiet night when it knows who the Augur is.** That person is meant to be the night's first target.

No new constants.

## Small calls made on Michael's behalf
- **Wording:** a passed-on choice now reads "they chose Edda, before the meeting on the first day". That's the line as it was, without its second sentence and with the day said aloud. The card is unchanged.
- **Where a reading clears someone of only one thing,** bystanders skip it instead of saying something softer, so no new line was needed.

## Measured
- Golden is identical on all five seeds, taken on main `48c34636`. No golden game has these roles.
- 22 suites covering the Coroner, Diviner, Gainsayer, Augur, frames, bystanders and faked quiet nights pass on that main, with new checks for each fix.

## Not measured
How often any of these comes up in play.

## Proposed for the backlog
Nothing.
