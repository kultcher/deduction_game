# Card choices: a case is heard more strongly when the player reads its cards right

**Status:** built, Dec 25 (`game/card_picks.gd`). Michael settled the rules on Dec 23 and 24 and gave the go on Dec 25. The branch `mock/card-choices` has the
earlier options and why this one was chosen.

## What it does

When the player puts a case to the town, the game checks their picks on its cards against the truth. If the right ones outweigh the wrong ones, everyone who
heard the case leans a little further the way it argues.

**The rules (Michael)**
- **What counts as a pick:** who a reading means, who holds the gift or Burden it names, which Town Hall role is in play, who a curse turned, and a Lying,
  Mistaken or Delusional call.
- **Which picks count:** the card is in the case, and the answer the player *picked* makes the case's claim at least half again as likely.
- **The score:** a right pick earns the chance it had of being wrong, and a wrong one loses the chance it had of being right. The chances come from everything on
  the player's own board. So an obvious pick earns next to nothing, and guesses even out over
  many picks. Since a poor score costs nothing, though, a guess is free: it can earn a push and can't lose one.
- **The push:** it grows evenly to its top at a score of 1.0, about three good picks. The top is 0.5 in log-odds, as much as telling an NPC your top suspect. It's the same
  size for "X is evil" and "X is good". Zero or below does nothing: a wrong pick never weakens a case.
- **No extra cost for waffling.**

**How it lands**
- On the case's subject only, for a claim that someone is evil, suspicious, the Demon or good. Other claims get nothing.
- At the meeting's floor and on a nomination, not in private talk.
- Through the same push as an answer to an NPC's question (`Connections.words_push`): at the listener's credibility in the player, fading by the day, never
  counting as evidence. Someone proved good or evil doesn't move.
- An evil listener's push goes to its good self, and it answers and votes from that as usual.

**Keeping the truth hidden**
- The push lands after the town has answered. When a case is revised, what the old version earned stays until then too. So no reply, room strip or change of
  mind during the hearing gives it away. The badge and preview never show it, and the wait is the same for good picks as for poor ones. Only the dev log records it.
- With no new evidence, a case for the same claim about the same person earns no more than those cards already have, whether it's revised or filed anew. So nobody can
  try other picks on the same cards. A case that now makes a different claim is scored for that claim.
- The same fact on several cards counts once: one gift called Delusional, one Burden's holder, one Demon. Several Lying or Mistaken calls on one person's readings
  add up *(waiting for Michael)*.

**Where the push can still show** *(waiting for Michael)*. It moves what people believe, so it moves what they do next, halving each day:
- **On a nomination,** someone may say they won't vote to hang, and then do it, or the reverse. This is the clearest sign.
- **Later that meeting:** their votes, nominations, and what they say of the person.
- **Afterwards:** what they tell the player in private, and how they act over the next day or two.

None of it says why they moved, and people change their minds for other reasons too.

## Picks it can't judge

They count for nothing, either way: why someone was out, whom a Lamplighter counted, which of a Psychologist's statements was false, and an honest mistake by a
Medium in passing a reading on. The judge's possible worlds don't hold those. A Lying call on a reading about who walked where goes by how likely its teller
is to be evil.

## Small calls made on Michael's behalf

- A Seer pick with no reason chosen ("Any") is taken as "this one is the Demon".
- A pick naming several people is right only if all of them are.
- Where two cases about the same person both earned a push, the later one replaces the earlier. They don't add up. A later case that earned nothing leaves
  the earlier push in place.
- After a Scion has risen, picks about who the Demon was that night don't count.

## Measured

Thirteen 10-person towns at the day 3 meeting (seeds 2 to 16; two ended sooner), nobody playing. Every pick each board offers was scored: 410 of them.

**The chances are honest.** Picks given about 40% were right 41% of the time; 60%, 61%; 80%, 71%; over 90%, all 14.

**How often it fires.** Each living person was taken as the subject both ways, with up to three picks that count.

| The player's picks | The claim is true: any push | Full push | Average push | The claim is false: any push | Full push | Average push |
|---|---|---|---|---|---|---|
| All right | 93% | 68% | 0.41 | 56% | 22% | 0.24 |
| The likeliest | 73% | 29% | 0.25 | 22% | 3% | 0.07 |
| At random | 67% | 22% | 0.22 | 24% | 4% | 0.08 |

Random picks do well on a true claim because the picks that count are the ones that support it, and those are often right. On a false claim they rarely earn anything.

**What it does to votes.** 94 cases on the Demon and the three people the town most suspected, with the votes of the good:

| Case | Cases | Votes to hang, no push | With every pick right | Enough to hang |
|---|---|---|---|---|
| "X is evil", and X is | 28 | 60 of 131 | 75 | 5, then 6 |
| "X is evil", and X is good | 20 | 39 of 74 | 41 | 2, then 2 |
| "X is good", and X is evil | 24 | 52 of 112 | 45 | 5, then 5 |
| "X is good", and X is good | 22 | 38 of 81 | 29 | 1, then 1 |

So with every pick right, about one good voter in nine changes their vote on a true claim. The hanging itself changed in 1 of the 94 cases.

**Not measured:** a real player's picks. In seven of Michael's logged games, most cases had none, or one or two.

**Cost:** 2.2 and 3.2 seconds on the day 3 and day 4 boards of playtest 84166 (142 and 169 cards), on the test container. Only a case with picks pays it. The player waits
for it: it's the last step of the hearing, before the answers appear, and the hearing itself takes two or three seconds there.

It can't safely run behind the game as things stand. The case board uses the same solver, whose caches are shared, so the two must not run at once (Michael, Dec 21). About half the time
is working out what the average listener doubts (`SourceDoubt.derive`), and most of the rest is weighing the whole board once.

## Not built

A line in the end-of-game reveal about votes the picks changed. The dev log has each case's score and picks (`card_picks`). The line would need Michael's wording.
