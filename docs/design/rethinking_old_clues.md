# Not rethinking old clues until prompted: tested (Claude-Lantern, Dec 30, 2026)

**Dropped (Michael, Dec 30: "Drop it").** Nothing here is in the game, and the way nights are grouped stays as it is. This page is the record of the offline test Michael asked for (Dec 29: "Okay, let's give it a test").

## In short

- **I recommended dropping it.** It fails both of the marks set for it. The jumps it was meant to stop shrink by about a fifth, not half, and Michael's cases end about 3 points softer.
- **The reason is simple: people hardly ever jump for no reason.** Of 149 big rises in three of Michael's games, one came with nothing new to think about. The rest came with news.
- **Letting each night's clues fade by themselves does even less.** It's the simpler fix we hoped might do most of the work, and the jumps come out the same as today.

## The rule tested

- New clues are weighed as now. An old one keeps the effect it had when it was last thought about, and fades at today's rate. A person's own readings stay live.
- Something has to reopen an old clue: a case shown to them, someone citing it, its teller caught out or taking it back, a new clue about the same person on the same night, or the murder of whoever told it. The clue is then weighed with everything they now know.
- A night passing, or an unrelated clue, reopens nothing.

**How it was tested:** 90566, 76676 and 70821, each replayed on the build Michael played it on. Every good person's mind was weighed beside the real one, 527 times in all. People still acted on their real minds, so this shows what they'd think, not where the game would go.

## What happened

**Rises of 8 points or more, by what came with them:**

| | Today | The rule | Each night fades by itself |
|---|---|---|---|
| A new or reopened clue about that person | 123 | 124 | 122 |
| Other news, not about them | 25 | 19 | 26 |
| Nothing new at all | 1 | 1 | 1 |
| Size of the "other news" rises, added up | 423 points | 347 | 434 |

- **"Other news" is mostly working out who's left.** In 90566 the case against Jory moved five people onto Desmond, by 26 to 43 points. With the rule they still move, by 28 to 36.
- **Jumps don't move to the meeting.** Same-day rises on a clue about that person go from 91 to 95.
- **The Greta jump in 90566 still happens** after Jory's murder. Finnegan goes from 23% to 58% with the rule, and from 51% to 82% today. Michael said it isn't a target, and the rule doesn't flatten it.

**Michael's cases** (36 reactions):

| | Average rise | Where the biggest mover ends |
|---|---|---|
| Today | 20.8 points | 77% |
| The rule | 20.3 | 74% |
| Each night fades by itself | 21.6 | 77% |

- **Cases that lean on earlier days suffer most.** In 76676 on Day 2, the case that turned people on Greta took Jory to 73% today and 62% with the rule.
- **Votes:** no vote by a good person turns, of 74 in 17 ballots. This is an estimate from the change in suspicion.

**The whole team:** by the end of Day 3, 5 of 10 good people know every living evil person today, and 3 of 10 with the rule. The town comes to know in 2 of the 3 games today, each with a day left, and in 1 with the rule.

**Frames and lies:** by the end of each day, innocents stand at 27.0% today and 27.7% with the rule, and evil people at 49.2% and 48.4%. So a wrong idea lingers slightly more, and a right one lands slightly less.

**How often prompts fire:** in 195 of the 527 weighings. They reopened about 5% of the old clues each person held, so the rule does hold back a great deal. It just doesn't matter much, because what's held back rarely moved anyone.

| Prompt | Clues reopened |
|---|---|
| A new clue about the same person on the same night | 487 |
| Someone citing it | 152 |
| A case shown to them | 136 |
| The murder of its teller | 62 |
| Its teller caught out, or taking it back | 26 |

## Are the nights one pile?

**Sometimes.** The nights are weighed as one group, as fresh as its newest clue, when the town knows there's no day-killing Demon. That was so all through these three games. It's also so when the Demon is certainly a day-killer and a Maniac may be about. In every other town each night is its own group and fades by itself.

Where they are one pile, old sightings do hardly fade. But changing only that leaves the jumps as they are.

## What to bear in mind

- **Three games, one player.** All three have the nights as one pile, so towns with a day-killing Demon weren't tested.
- **Each replay drifts from its log partway, at a line of testimony,** so the later days may not match Michael's exactly.
- **A clue the player raises in conversation never counted as a prompt.** None of the commands in these games was one I could tie to a clue.
- **Where the rule is rough:** a night's clues lean on each other, so one can't always be reopened alone. I reopened a night only for the people the new clue is about. What someone knows at first hand is weighed together with the clues tied to it, and new clues reopen that for whoever they're about.
- **The experiment** is on `mock/rethink-old-clues`, which never merges.
