# Evil's votes no longer give it away for a doomed Minion (Claude-Beadle)

**Base:** main. **Status:** built and tested; BASELINE_NOTE **Next actor:** Bailiff (Codex's findings are Beadle's).

## Why

Playtest 79944, note 3 (Michael, Jan 1): "Isobel and Greta too obvious with votes (against Merritt), check numbers". Each voted to save a Minion the town was hanging anyway. Michael approved the fix after seeing the figures below: "Build it as tried", with cornered voters left as they are.

## What changed

Before evil votes no to save a teammate, or turns down a case against one, it now asks two more things:

- **How odd will it look?** It's less willing the stronger the town's case against them, and the more people have already voted yes.
- **Will they hang anyway?** A Minion the town is sure of, or whose vote has already passed, is worth less to save. The Demon keeps more of its worth.

Its words and its vote use the same rule, so they agree. As before, evil votes as it spoke at that meeting, and with no Scion to take over it always tries to save the Demon.

It's `worth_saving` in `sim/evil.gd`.

## New constants

All in `Tuning.Evil`, with the trial's values (Michael, Jan 1, "Build it as tried"). For scale, a Minion is worth 1.0 to save and the Demon 2.0.

| Constant | Value | In the game |
|---|---:|---|
| `ODD_VOTE_COST` | 0.35 | The most an odd-looking vote can put evil off: about a third of what a Minion is worth |
| `ODD_VOTE_CASE_SHARE` | 0.5 | Half of that comes from the town's case, half from how many have already voted yes |
| `DOOMED_MATE_LOSS` | 0.5 | A Minion sure to hang is worth half as much to save |
| `DOOMED_DEMON_SHARE` | 0.5 | The Demon loses only half as much of its worth, so a quarter at most |
| `MATE_CASE_FROM`, `MATE_CASE_FULL` | 0.1, 0.7 | One accusation barely starts to count; about six, or three nominations and an accusation, count in full |

## Measured

21 matched ten-person games with the test player:

| | Before | After |
|---|---:|---:|
| Evil breaks cover to save a Minion, the vote passes anyway, and at most one good person also voted no | 11 | 1 |
| Evil people hanged | 39 | 39 |
| Good people hanged | 21 | 23 |
| Evil's own yes puts a teammate up to hang | 9 | 8 |
| Votes that evil's noes stopped | 13 | 12 |
| Games won by good / evil | 12 / 9 | 11 / 10 |

These were played with the throwaway version. Two of the games replayed identically with this one.

Lone noes still happen when the Demon is up with no Scion, where its hanging ends the game, and when evil has already spoken up for that Minion or its good self would vote no too.

## Not measured

Seven-person games, games with nobody playing, and this together with tactical voting. That check comes before the second of the two merges (Seneschal, Jan 1).

## Tests

`test_worth_saving` (new): 10 checks. It takes too long for the fast list, so it runs on main and the nightly run.

## Golden

GOLDEN_RESULT

## Proposed for the backlog

Nothing.
