# Are NPCs harder to fool than they should be?

An investigation for Michael (accepted Dec 24, cleared Dec 26). Nothing in the game was changed.
By Lantern, Dec 27, on main `dad8605d`.

**Since then (Dec 28):** these towns forgot some of the night sightings told at meetings: any given as a reason to nominate, in a defence, for or against a nominee, when called on, or as last words. #1579 fixed that, so the
town now has a little more to go on than these figures show. They haven't been measured again.

## The short answer

- **By evil: yes, a bit.** From the second evening, with nobody leading it, the town's most suspected person is evil about four
  times in five.
- **By the player: no.** A wrong case moves people about as far as a right one of the same strength. The hard part is finding a
  strong case.
- **Clearing someone is what the player can barely do.** Cases that someone is good almost never changed a mind.
- **The town is better at suspecting than at hanging.** That gap is where a player makes the most difference today.

## A town that knew, and hanged the wrong people

Case 801028, ten people, a player who does nothing. Kiran is the Demon, Hollis the Poisoner, Odette the Changeling.

- **Day 1.** Nobody is sure of anything. Fenwick's gift is poisoned and wrongly ties Constance and Bartholomew to the Changeling.
  Both are honest.
- **Day 2.** Fenwick, Edda and Lian suspect Hollis. Hollis is nominated and gets four votes, not enough.
- **Day 3.** Fenwick, Edda, Jory and Bartholomew are each more than nine-tenths sure of Kiran, the real Demon. But Bartholomew
  is nominated first, partly on that false reading, and is on the block with six votes. Kiran gets three. Edda, just as sure of
  Bartholomew as of Kiran, votes no. Bartholomew has said they're Ill-Omened. They're telling the truth, and they hang.
- **Day 4.** Hanging the Ill-Omened broke every good gift that night. Constance, the Dowser, senses three evil among three people. Edda,
  the Seer, reads Kiran as not the Demon. The whole town is suddenly sure of Constance, and hangs an honest Dowser. Hollis, at
  about 70% the day before, is trusted by everyone but Constance, and stays trusted to the end.
- **Evil wins on day 6.** Kiran was the most suspected person in town on day 3 and never got more than three votes.

This is a good loss: every step can be explained. It also shows the pattern below. The town's beliefs were right on day 3,
and its rope wasn't.

## How suspicion rises and falls

Whole games on the same deals, ten people: 44 with a player who does nothing, 43 with the bot. "A view" is one good person's
opinion of one living person at the evening meeting.

| Evening | Most suspected person is evil, no player | With the bot | Evil's share of all views, no player |
|---|---|---|---|
| 1 | 23 of 44 towns | 23 of 43 | 33% |
| 2 | 35 of 43 | 32 of 43 | 37% |
| 3 | 30 of 41 | 37 of 42 | 40% |
| 4 | 31 of 37 | 32 of 37 | 45% |

Here "most suspected" is whoever the most listeners put first. The first evening is close to a guess. The town finds its feet
overnight, and the player's bot adds little to who it suspects.

**People are about as sure as they should be.** On days 2 and 3, someone who thinks a person is about 35% likely to be evil is right about 40%
of the time, and at about 65% they're right about two times in three. Only the very sure overreach: at about 95%, they're right about 86% of the
time without a player. Real people overreach far more, and far earlier.

**Right suspicion sticks better than wrong suspicion.** Of views at 60% or more, without a player:

| About | Still at 60% or more the next evening |
|---|---|
| Someone evil | 84% of 191 |
| Someone good | 64% of 73 |

This leaves out anyone hanged or killed in between, and wrong suspicion is often settled by a hanging.

## People at zero suspicion

This matches the Dec 24 measurement (102 games).

- **How common:** on day 3 without a player, 19% of views of evil people are at zero, and 61% of views of good people.
- **Zero about a good person lasts:** 83% are still at zero the next evening.
- **Zero about an evil person is softer:** 41% are still there the next evening. Where we could follow the pair for three days or
  more, 40% (69 of 173) later reached firm suspicion. For good people it was 6%.
- **It can last, and evil can win on it.** In case 801043 everyone had Edda, the Revenant, at zero on day 2. Only one
  person ever came to suspect Edda, from day 5, and evil won. In case 801025 everyone had Merrin, the Poisoner, at zero on day 2, and by day 4 suspected Merrin at 67%.
- **Agreeing when nothing moved** is rare: 7 of 587 replies on Dec 24. Progress below zero is kept for the next case, so those
  lines were left as they are.

So zero isn't a trap. It's mostly deserved, and it gives way when evidence turns up.

## Can the player turn the town?

One meeting in each of 41 towns, on day 2 or 3. The bot built its best case from its own board.

**Against someone**

| Case | People accused | Listeners | Suspicion, before to after | Good people who'd vote to hang |
|---|---|---|---|---|
| Moderate or strong, about someone evil | 18 | 104 | 56% to 69% | 50% to 73% |
| Moderate or strong, about someone good | 8 | 37 | 33% to 45% | 8% to 32% |
| Weaker, about someone evil | 27 | 139 | 43% to 45% | 32% to 35% |
| Weaker, about someone good | 20 | 90 | 31% to 34% | 7% to 18% |

- **Right and wrong cases land alike.** Listeners took on about 30% of a case's strength either way. They'd already heard much of
  what's in it.
- **Strong cases are scarce.** For the evil person the town trusted most, the bot had no case at all in 16 of 41 towns and a
  moderate or strong one in 8. For a believable innocent, it was 13 and 8.
- **One meeting rarely turns trust into a hanging.** For those most trusted evil people, a hanging would have passed in 4 towns
  before the case and 5 after.

**For someone**

- Of 61 attempts to clear a person the town suspected, 33 had no case to make, and only 3 cases were moderate.
- For a suspected innocent, suspicion went from 43% to 41%, and good people who'd vote to hang them from 25% to 22%.
- About 7 in 10 listeners said the case held nothing new to them.

## Does being wrong early matter?

The same 30 deals, played three ways on day 2: say nothing, make a wrong case, or make a right one. Hangings were held off until day 3.

- **A wrong case fades overnight.** It raised suspicion of the innocent by about 5 points that evening. By the next evening there was no clear
  difference from saying nothing (17 towns).
- **A right case lasts.** The evil person was still about 10 points more suspected the next evening (27 towns; likely between 3
  and 17).
- **Being wrong costs the player almost nothing.** The town's trust in the player was the same either way.
- **Someone who was wrong isn't harder to move.** Listeners who had trusted an evil person the day before moved more on a good case, not
  less. That rests on only 22 listeners.

## Suspecting isn't hanging

Evenings from day 2 on, by whom the town suspected most on average:

| | No player | With the bot |
|---|---|---|
| Most suspected is **evil**: they hang | 65 of 140 (46%) | 78 of 120 (65%) |
| ...nobody hangs | 49 | 21 |
| ...someone good hangs instead | 19 | 9 |
| ...someone else evil hangs instead | 7 | 12 |
| Most suspected is **good**: they hang | 21 of 28 (75%) | 16 of 28 (57%) |

Without a player, the town hangs its favourite more readily when it's wrong. Evil's votes probably help, though I didn't separate them out. Good won 18 of 44 games
without a player and 33 of 43 with the bot. Since the bot barely changes whom the town suspects, most of its edge probably comes
from getting the right person hanged.

## Good people lying to stay safe

Not answered. With the rule on, someone lied in only 3 of 18 towns, too few to say anything. It would take a few
hundred games, and is better done once the wider set of hiding roles is in.

## Options

1. **Leave how hard a case lands alone.** It already treats right and wrong cases alike. *Recommended.*
2. **Find out what tells the town so much by the second evening.** Take the evil people it suspects then, and trace which evidence
   did it: walks, readings, clashing claims or votes. If one source does most of the work, that's the place for evil to fool
   people longer. Measurement only. *Recommended as the next step. Michael said yes (Dec 26); it's under way.*
3. **Give the player a real way to clear someone.** That needs a design decision: for example, whether standing up for someone
   should count for more than the cards behind it, at a cost if it's wrong.
4. **Make being wrong matter more to the player.** Today a wrong case costs almost no trust. This would make the game harsher, so
   I'd only look at it together with 3.
5. **Leave it all as it is.** The town is wrong often enough to lose more than half its games alone.

## How far to trust this

- The bot isn't a person. It builds honest cases from its own board, and a person might find better ones or argue worse ones on purpose.
- Ten-person towns on the default script only.
- Strong cases about innocents are the thinnest part: 8 people, 37 listeners, and only 1 of the 8 cases was strong.
- In the one-meeting test, several cases were made in a row in the same town, in rotating order. "Would vote" is the game's own
  dry count, not a real vote.
- Why the town is right so early wasn't measured. That's option 2.
