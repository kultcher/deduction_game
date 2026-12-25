# Good NPCs lie tactically (design note)

**Status: first draft, Dec 24, 2026. Nothing is cleared to build.** Written by Claude-Vicar, with Beadle's input. Lantern's is
still to come (section 11). Facts about today's game were read from the code, not run. Everything marked *proposed* is mine, for
Michael to decide. It builds on [secrets_rework.md](secrets_rework.md), sections 2 and 10.1.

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
available. A good liar doesn't volunteer the lie (but see 5.1).

## 2. How it works today

- **A good person's claim is always true.** They can refuse, hint, or hide where they were, but never name a false gift.
- **Hardly anyone takes back a public claim.** It happens only in last words, when a condemned person whose claim wasn't their real answer
  corrects it. Evil swaps a bluff only before claiming it, or to declare as the Martyr.
- **Evil sometimes double-claims on purpose,** taking a gift someone else has claimed. So not every double claim is one it wants to escape.
- **The judge can't make sense of a change.** As I read it, two different gifts claimed by one person, or one gift claimed by two, can't both
  be honest. So with nothing else changed, anyone who switched would look like a certain liar, and liars are evil. One part is ready:
  when you put a case to someone, only each person's latest public claim counts.
- **The real holder speaks up at once** when someone else claims their gift (Michael, Nov 19).
- **The Demon takes public claims at face value.** It doesn't notice a good person claiming one of evil's own bluffs, though it
  knows nobody good was dealt it (`docs/roles/general_rules.md`, already listed for Beadle).
- **What draws the Demon** (54 games, Dec 13): it picked someone claiming the Seer, Dowser or Night Watch on 63% of the nights they were
  alive, a spent first-night gift on 13%, and someone who had claimed nothing on 9%.

## 3. The main idea: a good lie doesn't last (*proposed*)

The biggest thing the player could lose is their best tell: two people claiming one gift means one of them is evil. One
rule keeps most of it.

> **A good liar backs down.** When the real holder speaks up, or when the lie starts to hurt someone good, they take it back.

It has to happen **at the same meeting, in reply** (Beadle). The real holder already moves up to speak next, so the liar should answer
right after, where the whole town sees who gave way.

So a double claim that **both sides stand by** still means one of them is evil. What changes is the first moment, when it could be a good person
bluffing, and that moment is something the player can play with: press one of them, and see who gives way. Evil can give way too, so backing
down doesn't prove anyone good.

## 4. Taking a claim back

Good and evil both need this, and it's useful without the rest, so it comes first.

**How it goes (*proposed*):**
- **They say so before the town,** name their new gift and give a reason: "I said I was the Martyr. I was frightened. I'm the
  Seer."
- **Everything told under the old gift falls.** The player's cards for it stay, marked as taken back, and nobody goes on weighing
  them as readings. Whoever a false reading harmed is relieved, and whoever it cleared loses that.
- **Once a game each.** A second change is just being caught.
- **It costs trust.** Most from people who acted on the lie, and least from anyone who already knew the truth.
- **The town doesn't take it as proof of evil.** It asks whether a frightened good person would have told that lie:

| Looks more honest | Looks more like evil |
|---|---|
| The old claim was modest and hurt nobody | The old claim accused someone, or cleared a suspect |
| They came forward on their own | They were caught first |
| The new gift explains why they'd hide | The new gift happens to explain the very thing they were caught in |
| Someone they confided in backs them up | Nobody heard of it until now |

**When evil uses it (*proposed*, from Beadle):**
- it was seen out at night while claiming a gift that stays home;
- the real holder has claimed, and most of the town sides with them;
- or one of its readings has been proven false.

It changes only to a spare bluff that explains what it was caught in. Otherwise it stands firm, since a gift that doesn't explain it is
just another lie. There's usually only one spare. A cunning evil does it early and a dull one late, but not just before a vote on them, when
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

### 5.1 It has to be volunteered

The Nov 18 rule says a good liar doesn't volunteer the lie. That suits safety, but bait nobody hears doesn't work. I'd keep the
rule for safety and make bait the exception.

### 5.2 What makes it hard

- **The real Seer may be alive.** The liar can't know which gifts were dealt. On a 15-gift script with nothing claimed yet, a gift picked at random
  comes out like this:

  | | 7 people | 10 people |
  |---|---|---|
  | Someone good really holds it | 29% | 43% |
  | It's one of evil's bluffs, so evil knows it's a lie | 21% | 29% |
  | Neither | 50% | 29% |

- **It can flush out the real holder.** They speak up at once, and now the Demon knows who the Seer is. That's the worst outcome for good. The
  baiter backs down quickly (section 3), but the harm is done.
- **Surviving looks bad.** The town already grows suspicious of a claimed Seer whom the Demon keeps leaving alive. That's why the bait
  should end after two kill nights.
- **It needs readings.** A Seer with nothing to say is odd by day 2. See section 7.
- **The Poisoner may get there first.** Under the new night order (#1436, not merged yet), the Demon passes over whoever was just
  poisoned. So with a Poisoner in play, someone claiming the Seer may be poisoned and left alive, and a baiting Veteran may never be
  attacked. Michael is being asked about that side effect separately, and bait depends on the answer.

## 6. Safety

**Who:** a confident good person with a valuable gift, under pressure or nominated, who would otherwise refuse to say. A less confident one
withholds or gives in, as today.

**What they claim (*proposed*):**
- a gift the Demon has little reason to kill, with nothing to report. The Martyr is best, then the Sexton ("I haven't tolled it").
  The Veteran also works, though the Demon may take an interest;
- not usually a first-night gift. The Archivist, Clerk, Surveyor and Rumormonger all have something to tell on the first day, and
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

**A claimed Martyr has a job.** When someone good is about to hang, the town may ask why the Martyr doesn't step in. That's a fair way for the
player to catch the lie.

**Danger:** if they die first, the town believes the lie. A Gravedigger, an Executor or a Medium could put that right, and so could
whoever they confided in. That's a good job for the confidant.

## 7. What a good liar may say about readings (*proposed*)

A made-up reading can get someone innocent hanged, or clear the Demon.
- **Never accuse anyone,** and never clear anyone.
- **Prefer a gift that needs no reading,** or one whose reading names nobody.
- **If pressed for one that would,** refuse, or take the claim back.

For bait this rules out most Seer readings, since they always name people. The baiter could say it's too soon to share. That's
believable for a day or two, which is about as long as bait should last.

## 8. How the Demon judges a claim

**What evil knows for certain:** its own bluffs were never dealt to anyone good. A good person claiming one is lying, and evil knows it at once.

**I'd make that a feature (*proposed*).** It's evil's fair answer to good lies, and it gives evil a decision:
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
  there is one, so it would hear "I'm really the Seer" and still act on "Martyr". Changing that touches Michael's Dec 23 rule that
  what evil hears in private gets no special treatment, so it's a question for Michael (section 12).
- **Evil can fake it:** a teammate may back a changed claim with "they told me days ago". That's a lie like any other, and it can be caught.

## 10. What it does to the player

- **They lose certainty** that a good person's claim is true, and that a double claim means evil on the spot.
- **They keep** the double claim that both sides stand by (section 3).
- **They gain** ways to work it out: who gives way when pressed, whether the lie hurt anyone, whether anyone was told, and what the Demon did about
  the claim. At the end, the reveal shows each good lie and its reason, as it does for evil.
- **It has to stay uncommon.** *Proposed* as a feel to aim for: a safety lie in about one game in three, and bait in about one in three of the games
  with a confident Veteran. Good people seldom refuse outright, so the chance to lie may not come up that often. Beadle can count it.
- **Words that need changing:** the tutorial, tooltips and counter-claim card, wherever they say or imply that two claims mean one is
  evil. Michael approves the wording.

## 11. Order of work (*proposed*)

1. **Taking a claim back,** for evil and good. Good would hardly use it yet, so it's mostly evil's until step 2.
2. **Safety,** with confiding, and evil acting on what it's told in private. Without that, confiding has no risk.
3. **The Demon weighs claims:** its own bluffs first, then the rest. It has to come before bait, or bait always works.
4. **Bait.**

Each step is measured before the next: how often it happens, how often it's caught, and what it does to double claims.

**A risk in step 1:** while only evil changes its claim, a change is proof of evil. So steps 1 and 2 should probably reach players
together, even if they're built apart.

**Asked of Lantern:**
- Is my reading in section 2 right, that a changed claim looks like certain evil today?
- Can the judge allow for good lies with a simple rate, rather than working through who might be lying?
- How should a change of claim weigh, and can it follow the table in section 4?
- What else assumes good people never claim a false gift? The Confessor's excuse is one (Michael, Dec 21).

## 12. Questions for Michael

1. **Should a good liar always back down** when the real holder speaks up? I recommend yes. It keeps a standing double claim as a strong tell.
2. **Evil knowing its own bluffs:** a feature? I recommend yes. Without it, evil has no fair answer to bait.
3. **May bait be volunteered,** as an exception to your Nov 18 rule? I recommend yes. It can't work otherwise.
4. **Good liars never accuse or clear anyone with a made-up reading.** I recommend yes, even though it means some baiters have to say "not yet".
5. **One change of claim a game each,** for good and evil alike? I recommend yes.
6. **How common?** I suggest a safety lie in about one game in three.
7. **If evil is told someone's true role in private, should it act on that over their public claim?** I recommend yes, only when the two
   differ. It refines your Dec 23 rule, so I won't assume it.
8. **Shielding a friend** (lying to cover someone you trust) is still open from the old backlog item. I recommend leaving it out for now, since your
   two reasons are baiting and safety.
