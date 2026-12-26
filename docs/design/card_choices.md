# Card choices: a case is heard more strongly when the player reads its cards right

**Status:** built, Dec 25 (`game/card_picks.gd`). Michael settled the rules on Dec 23 to 25, the cost of a wrong pick last. The branch `mock/card-choices` has the
earlier options and why this one was chosen.

## What it does

When the player puts a case to the town, the game checks their picks on its cards against the truth. If the right ones outweigh the wrong ones, everyone who
heard the case leans a little further the way it argues. If the wrong ones do, it loses some of what it did. An answer left blank does nothing: it's the free
option, and choosing to narrow things down is a risk for a reward (Michael, Dec 25).

**The rules (Michael)**
- **What counts as a pick:** who a reading means, who holds the gift or Burden it names, which Town Hall role is in play, who a curse turned, and a Lying,
  Mistaken or Delusional call.
- **Which picks count:** the card is in the case, and the answer the player *picked* makes the case's claim at least half again as likely.
- **The score:** a right pick earns the chance it had of being wrong, and a wrong one loses the chance it had of being right. The chances come from everything on
  the player's own board. So an obvious pick earns next to nothing, and a wrong long shot costs little.
- **The push:** it grows evenly to its top at a score of 1.0, about three good picks (confirmed Dec 25). The top is 0.5 in log-odds, as much as telling an NPC your top
  suspect. It's the same size for "X is evil" and "X is good".
- **A poor score** (Michael, Dec 25): it pushes the other way by the same measure, but no further than the case itself moved each listener. So wrong picks can undo
  a case and never turn anyone against it. The cost stands if the case is put again.
- **One judgement counts once:** several Lying calls on one person (Michael, Dec 25), one gift called Delusional, one Burden's holder. It's right only if all of them are.
- **No extra cost for waffling.**
- **Several cases about one person** (Michael, Dec 26: "Keep the rest"). A new case takes over only the picks it repeats: each pick counts once, however many cases tell it.
  The earlier case keeps what its other picks earned or cost, fading as usual. So does one that shares no picks with it. Their bonuses together never push past the top, and the costs come off after that, by one full push at most. So a wrong pick
  always costs something, however much other cases have earned (Michael, Dec 26). A revision still
  replaces its old version completely.
- **No ground is undone twice.** Each case's cost is limited to the ground that case won with that listener. A repeated pick stays with the first case that told it, and if that
  one is taken back, what's left of its ground goes with its wrong picks to the cases that still tell them.
- **One thing said on different cards by two cases** is still one judgement, as within a case: wrong if either is wrong.

**How it lands**
- On the case's subject only, for a claim that someone is evil, suspicious, the Demon or good. Other claims get nothing.
- At the meeting's floor and on a nomination, not in private talk.
- Through the same push as an answer to an NPC's question (`Connections.words_push`): at the listener's credibility in the player, fading by the day, never
  counting as evidence. Someone proved good or evil doesn't move.
- An evil listener's push goes to its good self, and it answers and votes from that as usual.

**Keeping the truth hidden**
- The push lands after the town has answered. When a case is revised, what the old version earned stays until then too. So no reply, room strip or change of
  mind during the hearing gives it away. The badge and preview never show it, and the wait is the same for good picks as for poor ones. Only the dev log records it.
- With no new evidence, a case for the same claim about the same person is worth only the picks still in it with the answers they had, each as it was first judged,
  whether it's revised or filed anew. Taking a card out, or clearing its answer, takes what it earned or cost with it, and putting it back brings that back. An answer added
  or changed on cards already heard is worth nothing, so nobody can try other picks on them. (Until Dec 26 such a case took the earlier one's whole score, so a removed card
  kept its bonus or its penalty: Astra's review.) A case that now makes a different claim is scored for that claim.

**Where the push can still show** (Michael accepts it, Dec 25). It moves what people believe, so it moves what they do next, halving each day:
- **On a nomination,** someone may say they won't vote to hang, and then do it, or the reverse. This is the clearest sign.
- **Later that meeting:** their votes, nominations, and what they say of the person.
- **Afterwards:** what they tell the player in private, and how they act over the next day or two.

None of it says why they moved, and people change their minds for other reasons too.

A patient player can test one pick: take it out of the case, put it back with no new evidence, and compare how people act each time. That follows from the rule
that a cleared answer takes its worth with it. It costs a hearing each time, and shows only as the push does above.

## A known gap

A wrong pick undoes only what its own case did, so the player can win the ground with a blank case first and then file a separate one with the picks. The wrong ones then cost
only as much as the second case moved people by itself, while the right ones pay in full.
- **At the meeting,** the second case needs a card that's new to the claim, or its picks are worth nothing. This spares everyone who heard the first.
- **In private,** it needs no new card, and spares the one listener who was shown the blank case.

It takes deliberate effort, so it's left alone (Seneschal's call, Dec 26; Michael has been told and hasn't ruled on it). Showing people the case itself first, or revising the blank one,
spares nothing.

A second, smaller one: two cases tell the same wrong pick, only the first won any ground, and the first is revised to drop the pick. The second then costs nothing for it. That
follows from the rules: the ground still belongs to the revision, and a wrong pick undoes only what its own case won.

## Picks it can't judge

They count for nothing, either way: why someone was out, whom a Lamplighter counted, which of a Psychologist's statements was false, and an honest mistake by a
Medium in passing a reading on. The judge's possible worlds don't hold those. A Lying call on a reading about who walked where goes by how likely its teller
is to be evil.

## Small calls made on Michael's behalf

- A Seer pick with no reason chosen ("Any") is taken as "this one is the Demon".
- A pick naming several people is right only if all of them are.
- After a Scion has risen, picks about who the Demon was that night don't count.
- Whom a reading calls a Minion or the Demon goes by the time it tells of, as the gifts do. A Scion was a Minion until it rose, and isn't one after (Astra's review, Dec 26).
- A card heard again beside new evidence is judged again with it, and that later judgement is the one a revision keeps.
- A repeated pick is worth what it was judged at the last time it was told, and fades from then.
- A wrong pick undoes only what its own case has done to a listener, in public or in private, and less if a revision has given ground.

## What counts as wrong

A pick counts, right or wrong, only if it's one the case leans on: the answer makes the claim at least half again as likely. A wrong one is one of those that isn't true.
- **Untrue, but it doesn't bear on the claim:** nothing.
- **It argues against the player's own case:** nothing, true or not. Counting those as the wrong ones instead was considered, but nobody guesses against their own case, and the
  guesses that prop one up would have stayed free.
- **The game can't judge it:** nothing.

About a third of the answers on offer count for any one claim.

## Measured

Twenty-one ten-person towns at the day 3 meeting (seeds 1 to 23; two ended sooner), nobody playing: 199 cases on the Demon and the people the town most suspected, each as
"X is evil" and "X is good", with up to three picks that count. Every wrong pick below is by script.

**The chances are honest.** Over 13 of those towns, picks given about 40% were right 41% of the time; 60%, 61%; 80%, 71%; over 90%, all 14.

**How often a case gains or loses, and the average push:**

| The player's picks | The claim is true: gains / loses | Average | The claim is false: gains / loses | Average |
|---|---|---|---|---|
| Blank | never / never | 0 | never / never | 0 |
| All right | 95% / never | +0.40 | 47% / never | +0.21 |
| The likeliest | 78% / 20% | +0.20 | 20% / 80% | -0.15 |
| At random | 77% / 21% | +0.21 | 22% / 78% | -0.05 |

At half the cost, picking at random on a false claim comes out about even (+0.01).

**What wrong picks do to the votes,** with every pick wrong (good voters' votes to hang):

| Claim | Blank | Half the cost | The same | The same, but can't backfire |
|---|---|---|---|---|
| "X is evil", and X is | 119 of 252 | 115 | 112 | 107 (from 111 of 242) |
| "X is evil", and X is good | 50 of 177 | 43 | 39 | 48 (from 49 of 169) |
| "X is good", and X is evil | 106 of 228 | 110 | 123 | 99 (from 98 of 218) |
| "X is good", and X is good | 44 of 184 | 48 | 48 | 46 (from 44 of 176) |

The last column is a second run on 20 of the towns. Hangings barely move: with every pick wrong, at most one outcome changed in each row.

**Why there's a limit.** Without it, wrong picks do more than weaken a case: at the same cost, 65% of those who heard a false claim ended up further from it than before
the player spoke, against 16% with the limit. That also gives the truth away. Defend someone evil with bad picks, and the votes against them go up.

**With every pick right,** votes to hang went from 119 to 139 of 252 for the guilty, and from 44 to 34 of 184 for the innocent. Two more of the guilty would hang.

**Not measured:** a real player's picks. In seven of Michael's logged games, most cases had none, or one or two.

**Cost:** 2.2 and 3.2 seconds on the day 3 and day 4 boards of playtest 84166 (142 and 169 cards), on the test container. Only a case with picks pays it. Settling every
listener afterwards adds about three quarters of a second, the same whatever the score and however the case is told. The player waits for it: it's the last step of the hearing, before the answers appear, and the hearing itself takes two or three seconds there.

It can't safely run behind the game as things stand. The case board uses the same solver, whose caches are shared, so the two must not run at once (Michael, Dec 21). About half the time
is working out what the average listener doubts (`SourceDoubt.derive`), and most of the rest is weighing the whole board once.

## What the player is told (approved by Michael, Dec 25; built by Herald)

- **On a card with something to answer,** in its hover text: "You can leave this blank, and nothing changes. A right answer makes your case land harder; a wrong one can make
  it land softer." Only where an answer can be scored, so not on a Lamplighter's card, or for why someone was out or which of a Psychologist's statements was false.
- **On an answer already picked:** "Click again to clear it." Where the person may be Marked, the second click says that instead, so the line waits until the next click
  really does clear it. On a Lying or Mistaken call: "To leave it out, remove this card."
- **On filing a case that keeps an earlier answer:** "This case keeps your earlier answer: Dorian's Dowser reading (Edda). If it's wrong, it can weaken this case. Clear it on the
  card to leave it out." With several, "If one is wrong, it can weaken this case. Clear them on the card to leave them out."

- **In the Field Manual** (approved Dec 26), where two passages told the player to answer every question: "Case Workshop" explains the gamble, which answers carry no risk, and that
  nobody will tell you which were right before the game ends. "What makes a good case" says to answer when you have a reason to.

## The reveal line (wording approved by Michael, Dec 25)

Where the picks changed how good townsfolk voted on the person the case was about, the end-of-game reveal says so, one line for each vote and each way:
- "Day 3   You read the cards right, and it won you Lian's vote to hang Agnes."
- "Day 3   You read the cards right, and it won you two votes to spare Jory."
- "Day 4   You read the cards wrong, and it lost you Edda's vote to hang Dorian."

All of them are in the details, and the latest is among the short stories. It's worked out at the ballot (`Attribution.picks_effect`): the same vote, with everything
else the player did still in place.
