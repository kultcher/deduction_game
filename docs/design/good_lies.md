# Good NPCs lie tactically (design note)

**Status: approved to build (Michael, Dec 24, 2026), in the order of section 11, taking back a claim first. The town's half of step 1, taking a
claim back, is built (#1468), and so are safety lies (step 2, Dec 26), behind the switch.** Section 13 lists
what Michael decided at first, and section 14 what came after. New numbers still go to Michael. Written by Claude-Vicar, with Beadle's and Lantern's input. Facts about today's game were read from the code, not run. What's marked *proposed* is the
design's working detail, which the leads can adjust as they build. It builds on [secrets_rework.md](secrets_rework.md), sections 2 and 10.1.

---

## 1. What Michael wants (Dec 24)

- **"Two main reasons: baiting and safety."**
- **Confidence gates it:** "a Kiran is much more likely to bluff than an Isolde."
- **Baiting:** "currently mostly just for Veteran, but other roles might use it later." They claim a role the Demon most wants dead,
  so that it comes for them.
- **Safety:** another way to answer pressure, besides withholding. They claim a role the Demon cares less about, perhaps with a
  made-up reading, and claim their true role later.
- **To work out:**
  - what happens when someone makes up a role and a reading, then takes it back;
  - how the Demon judges whether a claim is true, bait or hiding;
  - a good bluffer sharing their true role in private, others keeping that secret, and evil reacting to it;
  - a way for evil, too, to back out of readings or bluffs when cornered.

**Already decided (Nov 18):** good lies are fairly uncommon, always have a logged reason, and pick the most harmless lie
available. Someone hiding for safety doesn't volunteer the lie.

**It can be switched off** (Dec 24): see section 12.

## 2. How it works today

- **A good person's claim is always true.** They can refuse, hint, or hide where they were, but never name a false gift.
- **Hardly anyone takes back a public claim.** It happens only in last words, when a condemned person whose claim wasn't their real answer
  corrects it. Evil swaps a bluff only before claiming it.
- **Evil sometimes double-claims on purpose,** taking a gift someone else has claimed. So not every double claim is one it wants to escape.
- **The judge can't make sense of a change** (Lantern confirms). Two different gifts claimed by one person, or one gift claimed by two, can't both
  be honest. So with nothing else changed, anyone who switched would look like a certain liar, and liars are evil. One part is ready:
  when you put a case to someone, only each person's latest public claim counts.
- **The real holder speaks up at once** when someone else claims their gift (Michael, Nov 19).
- **The Demon takes public claims at face value.** It doesn't notice a good person claiming one of evil's own bluffs, though it
  knows nobody good was dealt it (`docs/roles/general_rules.md`, already listed for Beadle).
- **What draws the Demon** (54 games, Dec 13): it picked someone claiming the Seer, Dowser or Night Watch on 63% of the nights they were
  alive, a spent first-night gift on 13%, and someone who had claimed nothing on 9%.

## 3. When two people claim one gift

**Michael isn't worried about losing the double claim as a tell** (Dec 24): "Evil needs the help", and good lies should be rare overall. A good
bluffer will sometimes claim another good person's gift by accident, "which is helpful".

**What the liar does next (*proposed*):** they nearly always back down when the real holder speaks up, because their lie is now hurting someone
good. It should happen at the same meeting, in reply: the real holder already moves up to speak next, and the liar can answer right
after (Beadle). Evil can back down too, so backing down doesn't prove anyone good.

**It keeps some of the tell.** The judge can see when each claim was made. If both people have had a meeting to give way in and neither did, a good
liar is very unlikely, and one of them is probably evil again. That's only as strong as the rule, so good liars have to back down in nearly every
case (Lantern).

## 4. Taking a claim back

Good and evil both need this, and it's useful without the rest, so it comes first.

**How it goes (*proposed*):**
- **They say so before the town,** name their new gift and give a reason: "I said I was the Martyr. I was frightened. I'm the
  Seer."
- **Everything told under the old gift falls.** The player's cards for it stay, marked as taken back, and nobody goes on weighing
  them as readings. Whoever a false reading harmed is relieved, and whoever it cleared loses that.
- **Once a game each.** A second change is just being caught.
- **It costs trust.** Most from people who acted on the lie, and least from anyone who already knew the truth.
- **It raises suspicion, but doesn't convict.** A lie is rare for someone good and ordinary for evil (Lantern). The town asks whether a frightened
  good person would have told that lie:

| Looks more honest | Looks more like evil |
|---|---|
| The old claim was modest and hurt nobody | The old claim accused someone, or cleared a suspect |
| The old reading only told you what you already believed (Michael, Dec 29) | |
| They came forward on their own | They were caught first |
| The new gift explains why they'd hide | The new gift happens to explain the very thing they were caught in |
| Someone they confided in backs them up | |

Lantern would have the judge start with the first and third rows, which it can read from the claims and sightings themselves. The second needs the game to
note why someone changed their claim. The fourth is that person's word, which a teammate can fake. Each row needs a number, for Michael to approve.

**How much it costs (Michael, Dec 29):** it should bring "increased scrutiny on that person, but not damn them", and "good getting hanged by this sometimes is perfectly acceptable". Owning up to a modest lie takes someone
from 33% suspected to 38%, and to 67% if the lie cleared or hurt someone. The second is for whoever it told something new: a reading that only said what a listener already believed (they held everyone it clears at 15% or less) costs what a
modest lie does. In 175 games with nobody playing, 22 good people took a lie back. At the first value, 50% in place of 38%, that decided 6 hangings; at this one, 2. Evil's 19 were hanged as often as before.

**When evil uses it (*proposed*, from Beadle):**
- it was seen out at night while claiming a gift that stays home;
- the real holder has claimed, and most of the town sides with them;
- or one of its readings has been proven false.

**What it changes to, in this order** (Michael, Dec 25, through Seneschal):
1. its safe spare bluff. There's usually only one;
2. once most of the town has claimed, a guess at a role nobody it knows of has claimed;
3. if it's out of other options, a deliberate double claim, at the same small chance it has elsewhere (5% per Minion per game).

A cunning evil does it early and a dull one late, but not just before a vote on them, when
it looks like panic. It costs evil something real: it gives up its made-up readings, so whoever it framed with them is freed. It
uses the same words as good, and gets the same one change a game, so neither gives it away.

**The hardest part to build (Beadle, from the code):** nothing today takes a withdrawn reading back out of what people believe, or undoes
the public accusation or clearing it made. About a dozen checks also ask whether anyone has ever claimed a gift, and would still
count a withdrawn one.

## 5. Baiting

**Who:** a confident Veteran, for now. The first attack on them fails, so they want it to come.

**How (*proposed*):**
1. They claim an ongoing gift the Demon wants dead, such as the Seer or Dowser.
2. If the Demon attacks, it fails, and they learn which block it came from. They then take the claim back and tell the town
   everything.
3. If it hasn't come after two nights with a kill, they take it back anyway.

### 5.1 It's volunteered

**"Baiting is a proactive opt-in"** (Michael, Dec 24). The Nov 18 rule, that a good liar doesn't volunteer the lie, covers safety lies only.

**An idea for later** (Michael, Dec 25; in BACKLOG_EXPLORATION.md, not cleared): a [Coroner](../roles/coroner.md) could lie about whom it chose, to trick the
Demon.

### 5.2 What makes it hard

- **The real Seer may be alive.** The liar can't know which gifts were dealt. On a 15-gift script with nothing claimed yet, a gift picked at random
  comes out like this:

  | | 7 people | 10 people |
  |---|---|---|
  | Someone good really holds it | 29% | 43% |
  | It's one of evil's bluffs, so evil knows it's a lie | 21% | 29% |
  | Neither | 50% | 29% |

- **It can flush out the real holder.** They speak up at once, and now the Demon knows who the Seer is. That's the worst outcome for good. The
  baiter can back down (section 3), but the harm is done.
- **Surviving looks bad.** The town already grows suspicious of a claimed Seer whom the Demon keeps leaving alive. That's why the bait
  should end after two kill nights.
- **It needs readings.** A Seer with nothing to say is odd by day 2. See section 7.
- **The Poisoner may get there first.** Under the new night order (#1436, not merged yet), the Demon passes over whoever was just
  poisoned, unless its only other choice is someone it expects to survive. So with a Poisoner in play, a baiting Veteran who claims the Seer may be
  poisoned and left alone. Next, a Poisoner and Demon who have talked will choose together (Michael, Dec 24). They may then
  poison one target and kill another, so bait can still work.

## 6. Safety

**Who:** a confident good person with a valuable gift, under pressure or nominated, who would otherwise refuse to say. A less confident one
withholds or gives in, as today.

**What they claim (*proposed*):**
- a gift the Demon has little reason to kill, with nothing to report. The Martyr is best, then the Sexton ("I haven't tolled it").
  The Veteran also works, though the Demon may take an interest;
- not usually a first-night gift *(replaced, Dec 26: see section 14)*. The Archivist, Clerk, Surveyor and Rumormonger all have something to tell on the first day, and
  it's nearly always about someone (Beadle);
- not one that anyone has claimed, as far as they know;
- one that fits what people saw. Someone seen out at night can't claim a gift that stays home.

**What it's for.** Saying nothing is already nearly as safe from the Demon as a modest claim (9% against 13% in section 2). So this
lie's real use is with **the town**: it answers the pressure without naming a gift the Demon wants.

**When they come clean (*proposed*):**
- they have a reading that matters, or someone good is about to hang for want of it;
- they're about to be hanged themselves;
- the real holder speaks up;
- four or fewer are left alive.

**How rare it is as first built** (Beadle, Dec 25; 60 games with the switch on and no player). A lie only ever replaces holding back, and good people lied in 1 game of 60.
Of 8 chances in 40 seven-person games, 2 had a gift the Demon wouldn't come for, 2 had been seen out with no modest gift to explain it, 2 didn't dare, and 2 lied. **Open, for
Michael:** leave it that rare, or let some confident people who would have named their real gift under pressure name a modest one instead. Beadle and Claude-Vicar recommend the
second. Evil took a claim back 10 times in 50 games, so if good people almost never do, a changed story still means evil.

**Decided (Michael, Dec 26):** the second, for a lie in about 1 game in 5 or 6. The chance is their confidence times `SAFETY_LIE_INSTEAD`. They name their real gift all the same
when someone else claims it, four or fewer are left, or they hold a reading the town needs.

**As built** (Beadle, Dec 26; 100 games with the switch on, no player, and `SAFETY_LIE_INSTEAD` at 1.0, approved by Michael, Dec 26):
- **How often:** 17 games of 100 had a lie, 11 of 60 with seven people and 6 of 40 with ten. There were 19 lies: 15 claimed the Martyr and 4 the Sexton.
- **How they end:** 4 were contradicted (3 by a sighting, 1 by someone claiming the same gift), 6 were taken back because the town didn't believe them, 3 were taken back for
  a new reading or because four were left, and 6 were never taken back.
- **The liars:** 7 were hanged, 10 were killed by the Demon and 2 survived. Played again with the switch off, the same 17 deals had the same winner every time, and 7 of the 19 were hanged.
- **What a changed claim says:** good people changed theirs 13 times and evil 18.
- **The gift is now drawn at random** from those that fit (Michael, Dec 26). In those games it was always the first that did, so nearly always the Martyr.

**Counted again** (Beadle, Dec 26) on the same 100 deals, with evil's new bluff rules (#1486), the random gift, and a dead person's claim counted as a rival's:
- **How often:** 21 games of 100 had a lie, 8 of 60 with seven people and 13 of 40 with ten. There were 21 lies: 9 claimed the Martyr, 8 the Veteran and 4 the Sexton.
- **How they end:** 5 were contradicted (4 by a sighting, 1 by someone claiming the same gift), 7 were taken back because the town didn't believe them, 4 were taken back to
  share a reading, and 5 were never taken back.
- **The liars:** 10 were hanged, 9 were killed by the Demon and 2 survived.
- **What a changed claim says:** good people changed theirs 16 times and evil 19. Of 28 false claims of these three gifts, 21 came from good people.

**More gifts to hide behind** (Michael, Dec 29; built, switched off). The Clerk, the Rumormonger and the Surveyor, whose reading is spent by the first day. They keep it back at first. Asked for it before the town, called on or in private, they make up one
that says only what they already believe, about people they hold at 15% or less, and keep to it; with none to be had, they go on keeping it back. It waits for the judge to allow that a claim of one may be a good person's lie (`SafetyLie.with_readings`), and
for the new [reveal timing](reveal_timing.md).

**The Magistrate** (Michael, Jan 1; built, switched off with the rest). A real one learns something after every meeting where a nomination counts, and everyone saw that nomination. So someone hiding behind it keeps those readings back until asked, then says "shared an
alignment" about each pair it believes in and goes on keeping back the rest. It never says "did not share", since that points at someone. A Lamplighter, Psychologist or Monitor never claims it, since the Demon wants a Magistrate just as much. The Monitor is left out (Michael, Jan 1).

**The Psychologist** (Michael, Jan 1; built, switched off with the rest). Claiming it, they add that nothing has come of it yet. Pressed for a reading, they say that nothing they heard was false, and only of a day when they believe in everyone who told them anything. They
keep back any other day they heard enough to be told of. They never give a pair of statements, since that accuses somebody. A Lamplighter, Magistrate or Monitor never claims it, for the same reason as above.

**A claimed Martyr has a job.** When someone good is about to hang, the town may ask why the Martyr doesn't step in. That's a fair way for the
player to catch the lie.

**Danger:** if they die first, the town believes the lie. A Gravedigger, a Coroner or a Medium could put that right, and so could
whoever they confided in. That's a good job for the confidant.

## 7. What a good liar may say about readings

**Decided (Michael, Dec 24):** made-up readings "should skew away from incriminating info". Michael sees the likelier problem as a good bluffer
clearing someone who is really evil.

**The rest (*proposed*):**
- **Clear only someone they already trust,** so a wrong clearing is an honest mistake about that person.
- **Prefer a gift that needs no reading,** or one whose reading names nobody.
- **Take it back** if someone good is about to hang because of it.

## 8. How the Demon judges a claim

**What evil knows for certain:** its own bluffs were never dealt to anyone good. A good person claiming one is lying, and evil knows it at once.

**That's a feature** (Michael, Dec 24: "Yep, I like that"). It's evil's fair answer to good lies, and it gives evil a decision (*the rest is
proposed*):
- **A valuable claim it knows is false** is probably bait. Leave them alone, or send the Poisoner first, as it does for a Veteran now.
- **A modest claim it knows is false** is probably hiding something. Move them up the list.
- **Speaking up has a price.** Evil can't say how it knows. The teammate holding that bluff could claim it, and dare the liar to back down.

Every Demon can do this, whatever its Insight, because it needs no judgement.

**Otherwise it guesses.** It weighs how confident the person is, whether they volunteered it, whether they were under pressure, and whether a
real holder stayed silent. It decides once for each claim, true, bait or hiding, and keeps to it, so the reveal can explain it (Beadle).
Insight decides how often it's right, so a dull Demon still takes the bait.

## 9. Telling someone the truth in private

- **Whom (*proposed*):** one person they trust, or the player at high rapport. They already sometimes confide a gift on the first day.
- **The secret is kept** by someone discreet who trusts them. A gossip may let it slip. The player's card is marked confidential, as
  today, and breaking it costs rapport.
- **It makes coming clean believable:** "They told me on the first day."
- **Evil can be the one they tell.** That's the risk that makes whom you trust matter. But today the Demon goes by the public claim whenever
  there is one, so it would hear "I'm really the Seer" and still act on "Martyr". **That changes** (Michael, Dec 24): where the two differ, evil
  goes by the private one.
- **Evil can fake it:** a teammate may back a changed claim with "they told me days ago". That's a lie like any other, and it can be caught.

## 10. What it does to the player

- **They lose certainty** that a good person's claim is true, and that a double claim means evil on the spot.
- **They keep** a weaker version of the double claim: one that both people stand by still usually means one is evil (section 3).
- **They gain** ways to work it out: who gives way when pressed, whether the lie hurt anyone, whether anyone was told, and what the Demon did about
  the claim. At the end, the reveal shows each good lie and its reason, as it does for evil.
- **It has to stay uncommon.** *Proposed* as a feel to aim for: a safety lie in about one game in three, and bait in about one in three of the games
  with a confident Veteran. Good people seldom refuse outright, so the chance to lie may not come up that often.
- **How often the chance comes up** (Beadle, Dec 25; 60 ordinary games with no player). A good person was nominated before claiming 79 times, and only 12 held back that day,
  or about once in 5 games. None of the 12 was hanged that day. So if a safety lie only ever replaced holding back, it would be rarer than one game in three. To reach that,
  some of the 67 who claimed would have to lie instead. This counts every gift, and doesn't cover being pressed without a nomination.
- **Words that need changing:** the tutorial, tooltips and counter-claim card, wherever they say or imply that two claims mean one is
  evil. Michael approves the wording.

## 11. Order of work

Taking a claim back is first (Michael, Dec 24). The rest is *proposed*.

1. **Taking a claim back,** for evil and good. Good would hardly use it yet, so it's mostly evil's until step 2.
2. **Safety,** with confiding, and evil acting on what it's told in private. Without that, confiding has no risk.
3. **The Demon weighs claims:** its own bluffs first, then the rest. It has to come before bait, or bait always works.
4. **Bait.**

Each step is measured before the next: how often it happens, how often it's caught, and what it does to double claims.

**A risk in step 1:** while only evil changes its claim, a change is proof of evil. So the switch (section 12) stays off for players until
step 2 is in.

**What it means for the judge (Lantern):**
- **A simple rate is enough.** When claims are in dispute, each possible town also allows a low chance that one of those people is a good liar. Their
  claim and readings then say nothing. It allows one good liar at a time, and at most two people in dispute.
- **Undisputed claims keep their weight,** but their readings get a small extra doubt, handled the way poison is now.
- **Speed:** a little extra work, and only when a claim is in dispute.
- **A new number for Michael, later:** how often a false claim comes from someone good. It should match what the game really does. As a guess, with a safety
  lie in one game in three, it's about one false claim in ten.

**As built (Lantern, Dec 26 and Jan 1; `workshop/good_liars.gd`), only with the switch on:**
- **Where a claimed Martyr, Sexton or Veteran can't be true,** a town where they're good isn't ruled out: they lied. One liar at a time. Nothing changes where the claim fits at least as well as a lie would. A claim that could be true but fits the rest badly can still be likelier a lie (Michael, Jan 1). In town 1002, Howell claims the Sexton while the Clerk's reading has Howell or Bartholomew as the Seer: a lie explains that without the reading being wrong.
- **The Clerk, Rumormonger and Surveyor** are allowed for in the same way, once good people may claim them (`SafetyLie.with_readings`).
- **Someone who stands by it** through a whole later meeting, after another claimed the same gift, gets no such allowance. A meeting they were silenced at doesn't count (Beadle).
- **A claim of one of these gifts no longer says they stay home at night.**
- **How much likelier evil is than someone good to have told the lie** (Michael, Jan 1): 4 times for the Martyr, Sexton and Veteran, and 10 for the Clerk, Rumormonger and Surveyor. What the real Martyr makes of someone
  else claiming the Martyr, from 44% beforehand:

  | Evil is likelier by | Switch off | 10 times | 4 times | 2.5 times | 1.5 times |
  |---|---|---|---|---|---|
  | Suspicion | over 99% | 88% | 75% | 66% | 54% |

- **Their readings** get a small extra doubt, as a gift that may have been poisoned does: 5 in 100 (Michael, Jan 1). Without it, a good liar whose made-up reading turns out wrong looks
  nearly certain to be evil in a town with no Poisoner or Delusion.

**How often it really happens** (Jan 1; nobody playing; the switch on and all six gifts allowed; 100 games, 60 of seven people and 40 of ten):

| False claims of | By someone good | By evil | Evil is likelier by, for each person |
|---|---|---|---|
| The Martyr, Sexton or Veteran | 14 | 4 | about the same, if anything less likely |
| The Clerk, Rumormonger or Surveyor | 7 | 43 | about 15 times |

Evil hardly ever claims the first three and often claims the others, hence the two values. People wouldn't know how rarely evil claims the first three, so that stays at 4. These are small counts.
None of the 7 good people had told a made-up reading by the end: they kept it back. A player who asks would hear more of them.

**What it costs in time** (Jan 1): nothing with the switch off. With it on and all six gifts allowed, thinking everything through from scratch took 18 to 42% longer from day 3 on in three
of four ten-person towns, and up to 6% longer in the fourth. The judge goes over the town again for each person who has claimed one of the gifts. Recheck only the towns a claim rules out before players get the switch
(speed work, so Argon's, once Michael says so).

**What else assumes good people never claim a false gift (Lantern; checked Jan 1):**

| Where | Now |
|---|---|
| Night movement: someone hiding a walking gift behind one that stays home | Done |
| Whoever really holds the gift, certain the other claimant is evil | Done |
| Readings of someone's gift (a Gravedigger's, a Coroner's, a Medium's, a Registrar's) that clash with a claim | Covered by the same rule. Tested with a Registrar's answer only |
| A Burden that the claimed gift never comes with, and the Town Hall record | Should be covered by the same rule. Not tested |
| The Psychologist: a good person's reading was taken as true but for poison or Delusion | Done, by the small extra doubt |
| Quiet nights: every living Veteran claimant counts as a full explanation | Left alone. It already counts an evil claimant in full (Michael, Dec 22) |
| The Confessor's excuse counts who hasn't claimed yet, so a Confessor hiding behind another gift is missed | Open, small. Michael expected to come back to it (Dec 21) |

## 12. The on/off switch

**Decided (Michael, Dec 24):** good people lying is a feature that can be switched on and off, and it's left out at first, "until a new
player is more comfortable with the base game flow".

**One switch for all of it, on both sides, taking back a claim included** (Michael agreed, Dec 24). If good people never change their story, anyone who
does is evil, so taking a claim back would hurt evil more than help it.

| | Off | On |
|---|---|---|
| Good people's claims | Always true, as today | May be bait or a safety lie |
| Taking back a public claim | Nobody, except in last words, as today | Good and evil |
| Evil spotting a claim to one of its own bluffs | Never comes up | Yes |
| The judge | The same as today, at the same speed (Lantern) | Allows for good liars |

- **What it costs:** with the switch off, evil caught out at night still can't move to a walking claim. That relief comes only with the
  switch on.
- **What it saves:** with the switch off, the game should play exactly as it does now, so nothing needs rebalancing for new players.
- **Everyone knows it's on.** The townsfolk weigh claims by it, and the player can see it during the case, because it changes what a claim is
  worth.

**The default: off,** and the game remembers your last choice, as it does for the Storyteller. The tutorial never uses it. After a few finished
cases, the game could suggest turning it on. Later, it could be one of the unlocks in the progression design.

**Where it lives: the New Case screen,** under the Storyteller's setting, chosen for each case and saved with it. It changes the rules of a
case, so it doesn't belong in the general Settings. Past Cases would show it. It has a tooltip explaining what it means, which Herald is
drafting. Draft name: **"Good townsfolk may lie"**, off or on.

## 13. What Michael decided (Dec 24, except where dated, through Seneschal)

1. **One switch** for all of it, off by default, on the New Case screen, with a tooltip explaining what it means (Herald drafts it).
2. **One change of claim a game each,** for good and evil alike.
3. **Evil acts on what it's told in private.** Where a private claim and a public one differ, evil goes by the private one. This isn't an
   exception to the Dec 23 rule, which "was only meant to be about kill priorities".
4. **Shielding a friend** is left out for now.
5. **Evil knows when its own bluffs are claimed** ("Yep, I like that").
6. **A weaker double claim is fine.** "Evil needs the help", and good lies should be rare overall.
7. **Made-up readings** skew away from incriminating anyone.
8. **Bait is volunteered.** Safety lies aren't.
9. **Approved to build in the order of section 11,** taking back a claim first. The switch stays hidden from players until safety lies are in.

10. **What evil changes its claim to:** its safe spare, then a guess at an unclaimed role, then rarely a double claim (Dec 25; section 4).

**The judge's numbers** are approved (Jan 1; section 11). Bait's is still to come.

## 14. Decided since (through Seneschal)

**Dec 26:**
- **More roles to hide behind,** chosen at random among those that fit. "They should prefer to avoid giving readings voluntarily, but make one up under pressure."
- **They also come clean** when someone good is about to hang because of their made-up reading.
- **Evil can back into bait:** "an evil who starts with a high-kill-priority bluff should also be able to back into a baiting type bluff (if there's no claimed Veteran)."
- **The Demon values killing a claimed Monitor a little less,** since it names nobody. Built (#1499), in every game.
- **`SAFETY_LIE_INSTEAD` 1.0 is approved.** Someone's confidence is the chance that they lie.

**Jan 1: "Build, skip Monitor",** on Beadle's two plans. None of this is built yet.

*The details are from Beadle's plans. Michael may have been shown a shorter version.*

*The Psychologist, as a gift to hide behind:*
- **They never give a pair of statements,** since that accuses somebody.
- **Mostly they say nothing has come of it yet,** as a real one does before catching a contradiction.
- **Pressed, they say "nothing I heard was false",** and only of a day when they trust everyone they heard from. Otherwise they keep it back.
- **The Monitor is left out.**

*Baiting:*
- **Who:** a confident Veteran, in about 1 in 3 games that have one.
- **When:** at the first or second day's meeting, with six or more alive, before anyone presses them.
- **What they claim:** a Seer, Dowser or Augur that nobody has claimed. Never one that a Town Hall record and a claim they've heard rule out, since everyone else would know it was false too.
- **Their made-up readings** only say that people they trust look good.
- **A real holder** may keep quiet before the town and tell you in private. Calmer, more discreet people do that, and others speak up at once. It happens only with the switch on. They can't know whether the other claimant is baiting or evil, and neither can you.
- **They back down** as soon as somebody speaks up for the gift, once they've been attacked, or after two nights with a kill and no attack.
- **The Demon judges the claim once.** It knows at once if the gift is one of evil's spare bluffs. Otherwise it guesses by its Insight, and the reveal says what it thought.
- **Evil's version:** rarely, and once a game at most, a Minion caught in a false claim says it was bait, if nobody has claimed the Veteran.

*Still to go to Michael:* every new line (Herald drafts them), and any new number besides the 1 in 3, such as how the judge weighs bait.

**Jan 1: the judge** takes a false claim as likelier to come from someone evil:
- **4 times** for the Martyr, Sexton and Veteran ("Yes to both");
- **10 times** for the Clerk, Rumormonger and Surveyor. A reading from someone who claims one of those also gets a 5 in 100 doubt.

**Jan 1: with the switch off,** evil never claims one gift in private and another in public, as good people can't. See [private_and_public_claims.md](private_and_public_claims.md).

**Not confirmed yet:** showing players the switch before baiting is in. It was recommended to Michael. It would come once the first gifts, a fresh count and the wording are done, and Michael has played with it on. Seneschal will ask again before it's shown.
