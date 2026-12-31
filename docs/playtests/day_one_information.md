# How much does the town say on Day 1? (Claude-Assessor, Dec 30, 2026)

Michael, on playtests 80217 and 57096: "Two of the three playtest games have felt pretty low-info in the first day. Might be coincidence but I'd be curious to take a closer look."

**Short answer: he's right that those days were quiet, and it looks mostly like luck.** The rules for when people claim a gift didn't change. Today's build may be slightly quieter than last week's, but the difference is too small to be sure of.

Everything here is counted at the Day 1 meeting, before the first nomination.

## Michael's own ten-person games

| Played on the build of | Seed | Gifts claimed | Readings told | Accusations | With a reason |
|---|---|---|---|---|---|
| Dec 20 | 35941 | 4 | 1 | 4 | 1 |
| Dec 22 | 32927 | 3 | 3 | 2 | 1 |
| Dec 22 | 38229 | 2 | 2 | 2 | 0 |
| Dec 22 | 84166 | 4 | 2 | 1 | 1 |
| Dec 26 | 70821 | 5 | 5 | 1 | 1 |
| Dec 26 | 54667 | 2 | 1 | 1 | 1 |
| Dec 26 | 69657 | 5 | 4 | 0 | 0 |
| Dec 27 | 76676 | 3 | 2 | 0 | 0 |
| Dec 28 | 90566 | 3 | 1 | 2 | 2 |
| **Dec 29** | **97629** | **1** | **0** | 2 | 2 |
| **Dec 30** | **57096** | **1** | **1** | 1 | 0 |
| **Dec 30** | **80217** | **2** | **1** | 2 | 2 |

**The last three averaged 1.3 claims. The nine before averaged 3.4.**

**But the same people could easily have said more.** The log gives each person's chance of claiming each time they're asked. Going by those:

| Seed | Claims to expect | Claims made | Chance of a day that quiet, or quieter |
|---|---|---|---|
| 97629 | 2.5 | 1 | 16% |
| 57096 | 2.4 | 1 | 20% |
| 80217 | 3.2 | 2 | 26% |

No one of these is odd by itself. **Three in a row is rare, though, at about 1 in 100,** so I can't rule out something these counts miss. What I can say is that the odds people were given were ordinary.

In 57096, Edda came close to claiming three times (47%, 58%, and 61% when Michael called on her after the vote) and stayed quiet each time.

## The same 40 towns on three builds

One fixed script, the same 40 seeds, and a player who does nothing.

| Average for a town | Dec 16 | Dec 23 | Dec 30 |
|---|---|---|---|
| Gifts claimed | 2.95 | 2.98 | 2.60 |
| Readings told | 2.2 | 2.2 | 2.0 |
| Sightings told | 0.5 | 0.3 | 0.4 |
| Accusations | not logged then | 1.5 | 1.2 |
| With a reason | not logged then | 1.0 | 0.9 |
| Towns with two claims or fewer | 16 of 40 | 17 of 40 | 26 of 40 |

- **About one claim fewer in every three towns.** That could still be chance: it's about one and a half times the usual wobble for 40 towns.
- **The rules for claiming are the same as on Dec 23, for every gift but two.** The Coroner now waits for its person to die. The Clerk now tells its pair in private first. The Clerk's change merged after Michael's two games, so it can't be the cause there. It may explain a little of the dip on Dec 30: a good Clerk was in 22 of the towns on each build, and claimed in 10 of them on Dec 23, against 6 now.
- **On dynamic scripts, like Michael's last two games,** his build gave 3.0 claims and 2.4 readings a town (30 towns), and today's gives 2.8 and 2.2 (40 towns).

## What asking in private would add

A bot asked people about their gift, about two a town (71 asks in 40 towns):
- **About 1 in 4 named their gift** (19).
- **About 1 in 4 only hinted at it** (20), such as "it's tied up with records".
- **The rest refused** (32).
- **A reading came with it about 1 time in 10** (7).

So a player who asks someone in each part of Day 1 can expect a little under one more claim, and seldom a reading.

## Before the reveal-timing change goes in

**It would very likely make Day 1 quieter.** The [design](../design/reveal_timing.md) keeps Day 1 for the Surveyor and Archivist, usually the Gainsayer, and sometimes the Clerk. Today those four make:
- **just over a third of Day 1 claims** on the fixed script (38 of 104, with no Gainsayer on it);
- **a little over half** on dynamic scripts (61 of 112).

The Rumormonger, which moves to Day 2, makes another 20 and 15. If the other gifts held off completely, Day 1 would drop from about 3 claims a town to somewhere between 1 and 1.5. That's the low end: people would still speak up to fill a silence, and I haven't tested the change itself. **Three claims would become the exception, and days like Michael's last three the norm.**

**For Michael, before it merges: is a Day 1 with one or two claims what he wants?** If it isn't, the lightest fix is to let silence push first-night gifts harder.

## What this doesn't show
- The nine earlier games are few, and on different scripts.
- Bot towns had a player who did nothing, or who only asked about gifts.
- Claims and readings were counted from what was said. On dynamic scripts, readings come from the case board, which catches the newer gifts' wording.
