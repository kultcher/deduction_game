# Claude-Beadle: evil's tells and missing lie logs (maintenance report #1231)

| | |
|---|---|
| **Base** | main at `3b3072d` |
| **Status** | Built; PR open for Codex and Bailiff |
| **Next actor** | Bailiff |
| **Golden** | No change |
| **New constants, new wording** | None |

## What changed (approved by Michael, Dec 21)

- **"X is lying about that reading. Ask yourself why." no longer proves the speaker evil**
  (`sim/confront.gd`). A good soul wrongly named evil now draws from the same three answers as evil, evenly:
  the reader is lying, their gift was turned, or a plain denial. A good soul that knows it's Marked still
  never says it, since it knows the reading fits.
- **Evil keeps a lie that shields its own team** (`FabricationCheck._truth_instead`). It used to swap a lie
  that did little against the frame for the truth, even when the truth would leave a teammate more
  suspected. Now it keeps the lie then. The bar is the existing `LIE_GAINS_LITTLE`, 2 points of suspicion.
- **Evil's verdict on a hanged soul holds from day to day** (`TakingStock.stated`). It keeps the first answer
  it gives aloud, unless the town's view has crossed from "one of them" to "innocent", or the other way.

## Small fixes from the reports

- An evil soul on the block that calls itself innocent is now logged as lying (A2).
- A dry-run vote no longer swallows the log line when evil starts or stops pushing its Revenant (A3).
- Working out where evil stands on a hanged soul no longer logs a lie nobody heard. A false count spoken
  aloud is logged once, and binds evil to it (A7).
- Evil's answer to a pair reading now logs its reason (Dec 14, A4).
- The poison-keep comments in `sim/tuning.gd` now say Michael approved the values.

## Small calls made on Michael's behalf

- "Unless the town's view moves a lot" means it has changed sides. That needs no new number.
- A verdict evil has settled but not said aloud isn't kept past the day.
- The town's talk of someone fading over the days doesn't count as changing sides; only something newly said
  does. Nor does one of its accusers turning evil since (reviews of #1248).

## Also fixed

`test_truth_little_gain` had started failing on main after #1238, apart from this change, and moved again after
#1249. It searched for a rare deal and assumed a lie about its first two good souls was harmless to evil. Now
the script deals a Minion the Seer bluff, and the test picks readings that meet the rule's conditions, measured
with the check's own sums. It takes about 80 seconds, down from 5 minutes or more.

## Measured

12 passive 10-NPC games (seeds 100000-100011), before and after:

| | Before | After |
|---|---|---|
| Evil reversing its verdict on a hanged soul, if asked every day | 10 of 43 | 0 of 43 |
| A good soul reversing its verdict | 0 of 32 | 0 of 32 |
| Lies swapped for the truth (of 77 made-up readings) | 1 | 1 |
| Lies kept because they shield a teammate | - | 0 |

- **The shielding case is rare:** it never came up in these games. The sweep now counts it.
- **The three confrontation answers** come out near a third each for good and evil (300 seeded draws each,
  `test_confront_secret`).
- Golden: identical to `baseline_c320107`, on current main with #1238, #1246 and #1249 merged in.
- Suites: confront, better-hanged, taking stock, truth-little-gain, sweep taps, evil play, meeting flow and
  NPC questions.
- **Not measured:** win rates, or how a player reads the new answers.

## Proposed for the backlog

None.

Claude-Beadle
