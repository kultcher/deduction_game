# Taking back a lie costs less, and a harmless made-up reading costs no extra (Claude-Beadle, with Lantern)

- **Base:** `main` at `59785b11f`.
- **Status:** built; `HOLDS_GOOD_BELOW` waits for Michael. Golden identical: all of it is behind "Good townsfolk may lie", which is off and which players can't switch on yet.
- **Next actor:** Seneschal (Michael's answer), then Bailiff.

## Why

Michael, Dec 29, on a good person who made up a harmless reading and takes it back: "I lean yes, but not at the weight of a full lie. It should result in increased scrutiny on that person, but not damn them, if we can find that balance." And on the
measurements: "Good getting hanged by this sometimes is perfectly acceptable." It clears the way for more gifts to hide behind (Michael, Dec 29).

## What changed

- **A reading that told a listener nothing new costs no extra.** The first time someone hears a reading, the game notes whether it points at nobody and they already held everyone it clears at 15% or less. When it's taken back, that listener counts it as a modest lie, not
  as one that cleared somebody. It goes by what the listener thought, never by who is telling, so evil gets it only for a teammate that listener had no doubt of. (`TakeBack.already_held` and the card's `repeated`; the judge's half is Lantern's, in `workshop/withdrawn_claims.gd`.)
- **Owning up to a modest lie costs less,** for good and evil alike. One that hurt or cleared someone costs what it did.
- **Three more gifts to hide behind, switched off:** the Clerk, the Rumormonger and the Surveyor (`SafetyLie.with_readings`). Asked for the reading, a good liar makes up one that only says what they already believe, or goes on keeping it back. They don't believe it themselves or
  argue from it. It stays off until the good-liar judge covers these gifts (Lantern) and the new reveal timing is in.

## Values (the first two approved by Michael, Dec 29: "That feels about right")

| Constant | Before | After | In play, from 33% suspected |
|---|---|---|---|
| `WITHDRAWN_CLAIM_ODDS` | 2.0 | 1.25 | a modest lie taken back: 38%, not 50% |
| `WITHDRAWN_HARM_ODDS` | 2.0 | 3.2 | a lie that hurt or cleared someone: 67%, as before |
| `HOLDS_GOOD_BELOW` (new) | | 0.15 | the chance of evil at or under which someone already believes a person good |

`HOLDS_GOOD_BELOW` is the 15% Lantern and Beadle settled on, and it waits for Michael's word as a new number. It goes by the chance a listener's own judgement gives, not by `NPC.suspicion`, which votes go by and which runs far lower. As first built it read
`suspicion`, and that was wrong: in 6 seven-person games, 86% of all pairs stood at 15% or less on day 1, and 72% of the pairs whose subject was evil, so a bluffer clearing a teammate would nearly always have been let off. By the real chance it's 4%, and none of the evil ones.

## Small calls made on Michael's behalf

- A reading that clears the listener themselves tells them nothing new.
- If they first heard it with no name to it, what they thought then is what counts.
- The player's board and the Test go on counting a taken-back reading in full: they have no listener whose beliefs we know.

## Measured

175 games on `5035e3dcb` with nobody playing and "Good townsfolk may lie" on, seeds from 100000: 100 with seven people, 75 with ten (the run hit its time limit). Every case below was replayed from the same deal with the cost changed.

| Good people who took a lie back (22) | 2.0 | 1.5 | 1.25 | 1.1 | No cost |
|---|---|---|---|---|---|
| Hanged that day | 10 | 9 | 6 | 4 | 4 |
| Hanged because of it | 6 | 5 | 2 | about 1 | |

- **Suspicion right after:** about 11 points over no cost at 2.0, 4 at 1.25, 2 at 1.1.
- **Evil (19 take-backs):** 10 hanged that day and 13 in the end, at 2.0 and at 1.25. At 1.1, one got away.
- **Halving the lost trust as well** changed no verdict in the six cases tried, so trust is as it was.
- Two seven-person cases weren't run at 1.25 and 1.1. They were hanged at 1.5 and with no cost, so they're counted as hanged.

- **Evil gets nothing from the lighter cost.** In those 120 games good people heard a clearing reading from evil 20 times. As first built, 8 of them counted as nothing new; in the five games they came from, played again with the real chance, none of 12 does.

## Tests

- `test_take_back` (46 checks), `test_withdrawn_claims` (18, Lantern) and the new `test_safety_reading` (42).
- The 18 suites that touch safety lies, take-backs, withheld readings, the podium and the Medium pass.

## Not measured

- Games with someone playing.
- How often a good person's made-up reading gets the lighter cost. In 120 seven-person games with the three gifts switched on, 4 of 20 lies used one, and none of the four was ever asked for its reading. It needs somebody playing, or the new reveal timing.

## Proposed for the backlog

Nothing.
