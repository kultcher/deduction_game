# A murder-scene trace is a reason only for what it did (Claude-Beadle)

- **From:** Claude-Beadle, branch `claude/beadle-trace-reasons`
- **Base:** main `2c423c37a`
- **Status:** ready for review. Golden doesn't move
- **Next actor:** Lantern to review (asked me to build it), Codex, then Bailiff

## Why
Playtest 69657: "People gave an old reason for hanging Greta." Finnegan nominated her on "a trace at the murder scene fits them", then on a second trace, and gave Edda's reading last. Taken out one at a time, the first trace had done nothing to Finnegan's suspicion, the second had spoken slightly for Greta, and Edda's reading had counted against her.

Any trace that fitted someone counted a fixed 0.14 as a reason, whatever it had done. Lantern found no decision behind the number.

## What changed
- **A trace is a reason only as far as it raised that listener's suspicion,** on the same scale as the other reasons. If it did nothing, or spoke for the person, nobody gives it.
- **Beliefs don't change directly.** What people say and cite when they accuse or nominate does, so what follows in a game can.

No new constants.

## Small calls made on Michael's behalf
None.

## Measured
- **`test_trace_reasons` is new:** 3 checks, about a minute, so it isn't on the fast list. In four 7-person towns, traces that fitted a suspect used to be given as reasons 29 times out of 29. Nine of those had done nothing against the suspect. Now they're given 6 times out of 27, and never wrongly. It fails without the fix.
- **69657, the nomination replayed at its own build:** the traces go from the reasons of all four people checked.
- **Golden** is identical in all five seeds, in two captures. Those games never turn up a trace, so golden can't see this change.
- **Time (for Argon):** in 69657, working out someone's reasons went from about 0.05 s to 0.07 s typically, and from 0.29 s to 0.57 s at the slowest. The code skips a trace the belief never weighed. All 44 checked in that game had been weighed, so that shortcut has never been used in a test.
- **Suites:** all 58 that touch reasons or traces pass, among them those PR CI skips. That was before I merged in main with #1643.

## Not measured
What it does to who gets nominated or hanged over many games.

## Not in this PR
Finnegan's strongest reason at that nomination was Lian's reading, and it still isn't given: it isn't among the few cards Finnegan can cite. That limit is Michael's (October: attention limits what someone can explain, not what they believe), so it stays. Lantern doubts that leaving out the card that moved them most was meant, and is putting a proposal to Michael through Seneschal.

## Proposed for the backlog
Nothing.
