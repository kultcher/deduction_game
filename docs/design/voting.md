# Voting: hands, tactics and peer pressure (design note)

**Status (Jan 1): steps 1 and 2 are built.** Peer pressure is left out (Michael). The rest is exploratory. Every part that changes a vote needs testing before
it goes in: "we don't want to mess with the sim too much without more testing."

**Step 1 is built (Dec 24; #1390, #1396):** the raised hands, waiting, waffling and the two tallies. No vote changes. **Step 2, tactical voting, is
built** (Michael approved it Jan 1), with Beadle, after [Beadle's test](#what-the-test-showed-jan-1). Step 3, peer pressure, is left out (Michael, Jan 1: "Leave out peer pressure"). It and step 4 are in BACKLOG_EXPLORATION.md.

Written by Claude-Vicar from a conversation with Michael, Dec 23. Owners: **Beadle** (the votes), with **Herald** (the
tally, the hands and the lines). Lines marked *(proposed)* are Vicar's and wait for Michael.

---

## 1. What we're after

At a real table, a vote is something you watch. Some people put a hand up at once and keep it there. Some wait until the
count has almost reached them. Some waver. And some vote tactically: they want somebody hanged today, so they'll help put
a person on the block, but they drop their hand if there are already enough votes and they have someone better in mind.

**Mostly presentation (Michael).** The aim is a vote that looks like that, with small and tested changes to who votes how.

---

## 2. How voting works today

Read from the code at `8eb0f311` (`sim/mind_vote.gd`, `sim/world_meeting.gd`, `sim/evil.gd`, `ui/meeting_view.gd`).

**The order of things**
1. The player votes first, and everyone knows that vote before deciding.
2. The count goes clockwise from the seat after the nominee. The nominee goes last and always votes no.
3. Every vote is settled before the animation starts. The hand then replays the result at half a second a seat, with up to
   three speech bubbles. Nobody raises a hand early.

**What a good person weighs**
- **For hanging:** their own suspicion (the biggest part); how useful the hanging would be; a grudge; the town's
  accusations so far, less any defences; and the player's yes, by how credible they find the player.
- **Against:** the player's no, at about two-thirds the strength of a yes; distrust of the nominator; suspecting whoever is
  already on the block at least as much (a big penalty); fear of the Revenant's curse; a claimed Ill-Omened.
- **Their bar:** lower for the confident, with paranoia and with each death; higher on day 1.
- **Fixed votes:** a nominator nearly always backs their own nomination. Someone planning a Martyr declaration votes no.
- **Insight** plays no direct part. **Composure** counts only through paranoia.

**Votes don't press on other voters.** A good person never looks at the count. The only pressure from the town is from what
was said before the vote.

**Strong trust in the nominee** blunts the town's talk and the player's yes, but never the evidence.

**Evil does watch the count,** and works out who is still to vote.
- **What it wants:** to hang its own frames, or a good nominee while a teammate is on the block. It joins a vote against a
  good person once the votes counted, leaving out the player's, are within two of the usual threshold. That ignores whoever
  is on the block, so it can pile onto a vote that still won't put anyone there. Otherwise it wants a yes 35% to 55% of the
  time, to look natural. It protects teammates, though a Demon may join a vote on its own Minion that will pass anyway.
- **What it does:** where its good self would vote differently, it votes as its good self unless breaking cover is worth it.
  It breaks cover more readily when its vote could decide things.
- **Fixed votes:** evil votes no on the Demon, unless a Scion could take over. An evil nominator votes yes on a good nominee
  of its own. If it spoke up for someone at that meeting it votes no, unless it's saving its Demon.

**Afterwards:** the nominee trusts yes-voters less, and people who voted the same way trust each other a little more. A
vote changes nobody's view of who is guilty.

---

## 3. Two tallies

At every step the game knows, and shows, two numbers (Michael):
- **Hands up:** people who have raised a hand before the count reaches them.
- **Votes counted:** the votes the count has passed. These can't be taken back.

---

## 4. How a vote plays out

1. **Hands go up.** When the vote opens, the people who are sure raise their hands over two or three seconds (Michael).
   The player can wait and watch before choosing, or vote at once.
2. **The player votes.** Everyone locks into their stance at that moment (Michael).
3. **The count goes round.** The undecided raise a hand as it nears them or waver. A tactical voter's stance is
   conditional, "yes, unless there are already enough", and it settles when the count reaches them.

**Rules that keep this sound** *(proposed)*
- **An early hand is someone who would vote yes whatever the player does.** So the player's vote never has to pull a raised
  hand down, and it sways the rest exactly as it does today.
- **The clock is only for show.** Who raises early is settled when the vote opens. Voting at once or waiting a minute gives
  the same result, so a case still replays from its seed.
- **Only hands for hanging go up.** A firm no looks like anyone who's waiting.

**What the player gains:** a look at who is sure, before voting. Clemency can also be used at this point, so the player
can see how a vote is shaping before sparing someone. That makes Clemency a little stronger. *(To check in play.)*

---

## 5. Who does what

How committed someone is comes from their suspicion, their Confidence and their Insight (Michael).

| Behaviour | Who | Changes votes? |
|---|---|---|
| **Commits early** | Well past their bar. Confidence makes it likelier. | No |
| **Waits for the count** | Everyone in between | No |
| **Waffles** | Very close to their bar, either way. Low Composure shows it: a hand half up, then down. High Composure hides it (Michael). | No |
| **Votes tactically** | Would much rather hang someone who can still be nominated. Insight makes it likelier. | Yes |
| **Bends to the room** | Close to their bar, with many hands up or none | Yes |

**Settings (Michael, Dec 23), from Beadle's proposals.** The unit is how far someone's case for hanging is past their own bar.
- **An early hand:** 0.15 past it, the looser of the settings offered. In 167 votes in 16 games that gave 1.5 early hands a
  vote: 3.8 on votes that reached the number and 0.7 on votes that fell short, with none up in half of all votes.
- **A waffler:** within 0.15 of it either way, and at most the two closest people.
- **The nominator's hand is up from the start** and never waffles, unless they're going to vote no.

**Who waffles.** Michael suggested the people in range of the "almost voted the other way" lines. That range is wider than
it sounds: in 32 votes from six test games it took in about 7 votes in 10, because the game only ever gives the line to the
closest voter. **Aim for about one waffler a vote (Michael, Dec 23).** In the same votes, that's roughly the closest tenth
of voters in a ten-person town.

---

## 6. Tactical voting (Michael, Dec 23)

**Someone votes tactically when there's a substantial gulf between the nominee, whom they'd vote to hang, and their top
suspect, who hasn't been nominated yet.** Insight scales it: a duller person mostly votes straightforwardly.

**Michael's example** (the numbers are only illustrative). Hollis suspects Jory at 65% and Nisha at 90%.
- Jory is short of votes: Hollis votes for him, to get someone on the block.
- Jory already has enough, and Nisha hasn't been nominated: Hollis takes his hand down.
- Nisha has already been nominated today: Hollis commits to Jory.

**How "enough" is counted** (as built, Jan 1)
- They count **votes already cast, plus the early hands still ahead of them.** A tactical voter never raises a hand early, so
  those hands nearly always become votes. Now and then somebody with a hand up thinks again as the count reaches them. If that leaves the nominee short,
  whoever dropped out puts their hand back up.
- "Enough" means the number that puts the nominee on the block, including beating whoever is there now.
- So dropping out **never saves the nominee**. It keeps their total low, which makes them easier to beat, or to tie, with a
  later nomination. A tie clears the block, so now and then a drop will end in no hanging at all.

**Who never drops out** (as built, Jan 1)
- The nominator.
- Anyone, once nobody is left who could still nominate their suspect that day.
- Evil, to save its hand for one of its own, or while one of its own is on the block.

**How big a gap (Michael, Dec 23).** Insight sets it: a sharp person acts on a gap of about 5 points, an average one on 10,
and a dull one on 20 or more.

**How often it could happen.** Beadle counted 24 ten-person games with no player: 255 votes, 69 of which reached the number.

| Gap of at least | Drop-outs | In how many games |
|---|---|---|
| 5 points | 9 | 8 of 24 |
| 10 points | 6 | 5 of 24 |
| 20 points | 3 | 2 of 24 |

So with Insight setting the gap, about once every four games. The nominee still had enough votes every time, and never more
than one person dropped out of the same vote. If voters counted only votes already cast, it would have happened twice.

### What the test showed (Jan 1)

Beadle tried it in ten-person games with the test player. Votes where everyone but the nominee said yes fell from 52 to 40. Hangings and
wins barely moved. **Michael approved it for how a vote feels,** not for balance.

---

## 7. Peer pressure (Michael, Dec 23: to investigate; left out, Jan 1)

- Someone just short of yes who sees many hands already up may go over.
- Someone just over the line who sees nobody committed may decide on no.

**How it could work** *(proposed)*
- It looks at the early hands once, at the moment the player votes and everyone locks in. It doesn't build seat by seat, so
  where someone stands in the ring doesn't matter and one wobble can't run round the circle.
- It's measured against the number needed. About half that many hands is neutral, fewer leans to no, more leans to yes.
- Only people close to their bar feel it. Confidence resists it, and strong trust in the nominee blunts it, as it already
  blunts the town's talk.
- It pulls less than the player's own vote does.

**What to watch**
- **Pile-ons.** On Dec 21 Michael weakened the pull of the town's accusations, because about one hanging in three carried
  only through the pile-on. This mustn't bring that back. The test: how often everyone but the nominee votes yes, and how
  many hangings carry only because of it.
- **Counting the same thing twice.** The town's accusations already push people toward yes, and those accusers will often be
  the early hands.
- **Evil's hands count too.** Evil could learn to raise early to start a rush. That's a good trick for later, not for the
  first version.

---

## 8. Wanting a hanging (Michael: an option, not decided)

Someone who isn't convinced by the nominee might still vote yes while the count is short, because they want *somebody*
hanged today. Michael would like this as an option.

**Today's game has no such feeling.** Two things come near it: a good Gravedigger leans slightly toward any hanging, and
everyone's bar falls a little with each death.

**What it might be made of** *(proposed)*
- fear: Paranoia, which already grows with each death
- time: few days left, or nobody hanged yet today and few nominations to come
- the Gravedigger's lean, as one source among several and not a rule of its own

It would never apply to someone the voter trusts or knows to be good. It adds hangings, which the other parts don't, so it
comes last. It would need new constants, which are Michael's to approve.

---

## 9. Evil *(proposed)*

- **Evil raises, waits and waffles as its good self would,** so its manner doesn't give it away. It never raises early and
  then votes no.
- **It drops out when its good self would,** unless its plans need the vote.
- Its other rules stay as they are.

---

## 10. What else a dropped vote touches *(proposed)*

- **It draws less attention from evil.** Voting to hang an evil soul makes someone more of a threat when the Demon picks a
  victim, so dropping out spares them that.
- **It counts as a no** in the record, the nomination card and the Revenant's curse.
- **It earns no warmth.** Today the nominee, and the others who voted no, trust a no-voter a little more. Someone who lowered
  a hand only for tactics hasn't stood up for anyone.
- **Telling the player "I'll vote to hang them" and then dropping out** needs an explanation, so that person always gets
  their line.
- **"Votes changed" on the grim reveal** has to know about early hands and dropped votes, or it will credit the player wrongly.
- **The tutorial's votes are scripted.** Its hands follow the script.

---

## 11. Lines

Someone who drops out says why, in the same bubbles and within the same limit of three. **Michael approved these stock
wordings (Dec 23).** Herald writes the voices, and those go to Michael as drafts.

| When | Line |
|---|---|
| Drops out, and has accused their suspect in public, today or before | "That's enough for {nominee} without me. I'm saving my hand for {suspect}." |
| Drops out, and has never accused them in public | "There are votes enough already. There's another I'd sooner see up there." |
| Votes yes only to put someone on the block | "It's not {nominee} I'd choose, but somebody must answer for this today." |
| Goes over the line with the room | "I wasn't sure. But so many of you are." |
| Falls back with nobody else committed | "I'd thought to vote for it, but I'll not stand alone in this." |

**Naming the suspect is an accusation.** The town hears it and weighs it, and the player learns whom to nominate next. So a
voter names their suspect only if they've already accused them in public, on this day or an earlier one (Michael, Dec 23).

---

## 12. Order of work *(proposed)*

Each step is its own change, and Michael sees the result before the next.

1. **Hands, waiting and waffling, with the two tallies.** Presentation only: no vote changes, and golden stays the same.
2. **Tactical voting,** with its lines. Built (Michael, Jan 1; `sim/tactical_vote.gd`).
3. ~~**Peer pressure,** first as a trial on a branch.~~ Left out for now (Michael, Jan 1).
4. **Wanting a hanging,** if Michael still wants it after 2 and 3.

**Tests for 2 to 4:** the same games with and without the change, for towns of seven and ten, with and without a player.
Report hangings per game and how many were good people, how often each behaviour happened, votes where everyone but the
nominee said yes, days with nobody hanged, and who won.

---

## 13. Still to settle

- Everything marked *(proposed)* above.

**Settled by Michael, Dec 23:** when a voter names their suspect, how many people waffle, how
big a gap makes a voter tactical, and the lines in section 11.
