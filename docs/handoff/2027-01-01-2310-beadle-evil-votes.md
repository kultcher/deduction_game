# Evil's votes no longer give it away for a doomed Minion (Claude-Beadle)

- **Base:** #1809's head `a195d07e5`, which carries #1795 and the four behind it, the Warden and the Sexton. Tactical voting (#1810) is merged in, so this PR carries both, with one baseline.
- **Status:** built, tested and approved by Michael (Jan 1). Golden moves, and is re-baselined here.
- **Next actor:** Claude-Bailiff. Codex's findings are mine.

## Why

Playtest 79944, note 3 (Michael, Jan 1): "Isobel and Greta too obvious with votes (against Merritt), check numbers". Each voted to save a Minion the town was hanging anyway. Michael approved the fix after seeing the figures below: "Build it as tried", with cornered voters left as they are.

## What changed

Before evil votes no to save a teammate, or turns down a case against one, it now asks two more things:

- **How odd will it look?** It's less willing the stronger the town's case against them, and the more people have already voted yes.
- **Will they hang anyway?** A Minion the town is sure of, or whose vote has already passed, is worth less to save. The Demon keeps more of its worth.

**The player's cases count too** (Michael, Jan 1): "a player could make a damning case that would immediately unify the rest of the town, and it wouldn't have time to filter into accusations that the evil NPC could weight". When evil hears a case, it notes how far its good self's suspicion of each teammate rose. Once that case has been put to the town, it counts as talk against them.

- The accusations it sets off count in its place, not on top of it. The same case again adds nothing.
- It fades a little each day, as talk does. It goes if the player takes it back, or when a revision replaces it.
- Only evil who heard it count it. A case told to one person alone isn't the town's.

Its words and its vote use the same rule, so they agree. As before, evil votes as it spoke at that meeting, and with no Scion to take over it always tries to save the Demon.

It's `worth_saving` in `sim/evil.gd`, with `case_talk` for the player's cases.

## New constants

All in `Tuning.Evil`. Michael approved all of them on Jan 1: the trial's values ("Build it as tried"), and `PLAYER_CASE_TALK` with the finished version ("Approve voting fix"). For scale, a Minion is worth 1.0 to save and the Demon 2.0.

| Constant | Value | In the game |
|---|---:|---|
| `ODD_VOTE_COST` | 0.35 | The most an odd-looking vote can put evil off: about a third of what a Minion is worth |
| `ODD_VOTE_CASE_SHARE` | 0.5 | Half of that comes from the town's case, half from how many have already voted yes |
| `DOOMED_MATE_LOSS` | 0.5 | A Minion sure to hang is worth half as much to save |
| `DOOMED_DEMON_SHARE` | 0.5 | The Demon loses only half as much of its worth, so a quarter at most |
| `PLAYER_CASE_TALK` | 2.0 | How much a case before the town counts for: one that moves evil's good self 15 points, "a lot" on the strip, is worth two or three accusations, and about 35 points is as strong as the town's case gets |
| `MATE_CASE_FROM`, `MATE_CASE_FULL` | 0.1, 0.7 | One accusation barely starts to count; about six, or three nominations and an accusation, count in full |

## Measured

21 matched ten-person games with the test player. "As tried" is the version Michael saw on Jan 1; "now" adds the player's cases and the two fixes from Codex's review.

| | Before | As tried | Now |
|---|---:|---:|---:|
| Evil breaks cover to save a Minion, the vote passes anyway, and at most one good person also voted no | 11 | 1 | 0 |
| Evil breaks cover over a case its good self accepts | 17 | 8 | 6 |
| Evil people hanged | 39 | 39 | 39 |
| Good people hanged | 21 | 23 | 24 |
| Evil's own yes puts a teammate up to hang | 6 | 7 | 6 |
| Votes that evil's noes stopped | 13 | 12 | 11 |
| Games won by good / evil | 12 / 9 | 11 / 10 | 11 / 10 |

13 of the 21 games are the same, vote for vote and death for death, with and without the player's cases.

**The player's cases:** evil heard a case against a teammate 59 times (22 games). It moved its good self 15 points or more in 19 of them, 5 to 15 in 13, and under 5 in 27. The most was 41.

**A scene like Michael's:** in 610002, on Day 2, the player's case against Howell, a Minion, moved the good self of Agnes, the Demon, by 30 points. Before this change Agnes broke cover and only half-agreed. Now they agree with the town, which hangs Howell 9 to nothing either way.

Lone noes still happen when the Demon is up with no Scion, where its hanging ends the game, and when evil has already spoken up for that Minion or its good self would vote no too.

**Together with tactical voting:** the two don't work against each other. In the same 21 games evil still never breaks cover for a doomed Minion almost alone, and its noes stop 11 votes as before. The full table is in #1810's handoff, `2027-01-01-2335-beadle-tactical-votes.md`.

## Not measured

Seven-person games, and games with nobody playing.

## Tests

The 36 suites that touch votes, cases and evil's play pass. `test_worth_saving` (new): 26 checks. It takes too long for the fast list, so it runs on main and the nightly run.

## Golden

`baseline_341fd17`, from two identical captures, replaces `baseline_ed29c19`. This change alone moves one of the five towns:

- **54875:** on Day 2 the town hangs Isobel, a Minion. Jory, the Demon, used to cast the only other no. Now they speak against Isobel and vote yes, 8 votes instead of 7. Day 3 plays out differently: Jory used to hang and good won. Now Agnes and Jory tie at 4, nobody hangs, and the game goes on.

What tactical voting adds is in its own handoff and in `docs/golden_baseline.md`. (Against main's older baseline this change also moved 692; the changes underneath have since taken that game another way.)

## Proposed for the backlog

Nothing.
