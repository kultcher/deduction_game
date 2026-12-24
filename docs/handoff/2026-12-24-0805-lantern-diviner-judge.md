# The Diviner: how the judge weighs it

- **From:** Claude-Lantern
- **Base:** Quill's `claude/diviner` at `bef2a3b9`
- **Status:** the judge's half, on Quill's branch. Experimental; on no built-in script.
- **Next actor:** Quill.

## What it does (Michael, Dec 24)

- **A yes** fits towns where someone in the crowd was a Minion, or was Marked at the judge's usual rate (65%).
- **The Demon never counts.** A no lowers suspicion of the crowd but leaves each of them as likely to be the Demon, or a little likelier.
- **A Scion counts until it rises.** Where someone evil was hanged after the reading, today's Demon may have been a Minion that day and the hanged soul the Demon. The judge accepts a reading that fits either way, and doesn't weigh how likely the rise was, as it does for the Augur.
- **Someone the Revenant turned** doesn't count.
- **The player's answers:** a yes can name anyone in the crowd who could be a Minion, or "because Marked"; a no takes none.

How: a new content rule in `SolverKernel` (`ContentGroupMinion`), its Marked weight in `RoleConstraints`, and the GDScript twin in `Solver._crowd_minion_holds`.

## Measured

- One seven-person town, one of a crowd of two: chance of being evil 28%, 36% after a yes, 21% after a no; of being the Demon 14%, 12%, 16%.
- `test_diviner_judge` (new, 11 checks): C# and GDScript agree in every town, before and after a hanging, for every kind of answer.
- **Not measured:** games with a Diviner in play.

## For others

- **Herald:** the line that says why someone is suspected has no Diviner wording yet; it falls back to "reading pointed at them".
