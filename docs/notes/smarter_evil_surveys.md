# Smarter evil: the three surveys (Dec 18)

Claude-Beadle, Dec 18, for the smarter-evil item ([docs/design/smarter_evil.md](../design/smarter_evil.md),
section 2; Michael's rulings of Dec 18). It surveys what is built and measures before anything is
built. Code references are to `main` at 7f387cb. Lantern contributed the judge's side (section 1.4).
Quill measured how often evil's made-up readings come out true (section 1.6). Lantern measured
whether a bus buys evil trust in passive play (section 2.7). Its bot-game half follows when it lands.

Contents:

1. Evil sometimes tells the truth: what's built, and the gaps.
2. Throwing a teammate under the bus: what happens, and what's missing.
3. Bare accusations: evil against good, measured.
4. Small things found on the way.

---

## 1. Evil sometimes tells the truth

**In short:** there is no general "an evil reading is true some share of the time" rule. Truth
comes from two places: a deliberate *blend* lean, where evil copies the truth to look like a good
soul, and per-gift fabrication rules that keep a lie close to the truth. Evil is already careful
about *when* it lies: it holds or reworks a lie that would be caught, and takes it back when its gift
could have been turned. What's missing is the other half of the Dec 18 wish: no gift earns trust
with true readings first and saves its lie for a moment that matters.

### 1.1 Deliberate truth: the blend lean

`Evil.blend_chance` (`sim/evil.gd`, ~line 1001; `BLUFF_BLEND_PROB` 0.35) decides whether an evil
bluffer blends with what a good holder would say or disrupts. Where blending means telling the truth:

- **Gravedigger / Executor:** the true role of a dead teammate.
- **Gravedigger:** confirming a hanged good soul's claim.
- **Clerk:** confirming an early claimer.
- **Confessor:** vouching for the good soul it trusts most.
- **Taking stock** (`sim/taking_stock.gd`): blending says what the town's good souls mostly think,
  agreeing with a true Minion's hanging included.

### 1.2 "Stay close to the truth" in each gift's lie

- **Augur:** the true level, unless the reading frames someone or covers a teammate.
- **Dowser:** the true count a quarter of the time in a crowd of four or more.
- **Night Watch:** the true walkers, less its teammates.
- **Lamplighter:** within one of the truth.

### 1.3 Timing that already exists

- **Fabrication check:** a lie that would be caught is held back quietly (`hold_until`) or reworked.
- **Rechecks:** `recheck_lies` looks at past lies again as the case moves.
- **Taking back:** a liar whose gift could have been turned disowns its lies (`_boxed_in_lies`,
  `_boxed_in_gift_doubt`). It never clears the Demon frame this way.
- **Brakes** on how hard a frame is pushed.
- **Fixed day rules:**
  - the Seer frames on night 0, on odd nights, or with five or fewer alive;
  - the Surveyor, Archivist, Clerk, Executor and Rumormonger lie from night 0;
  - the Chronicler lies on night 2.

### 1.4 How the judge reads a reading that may be true (Lantern)

Today an evil teller's readings carry no information in the worlds where the teller is evil: the
judge drops the reading there. So a reading can only clear or implicate its teller.

A rule of "true with chance t" would mix the reading in those worlds at
t′ = (t − chance) / (1 − chance), the way `_doubted_role_fits` already does for doubted roles. That
means:

- a C# change to the role check;
- one rate per gift, which are new constants and so Michael's call.

Lantern's figures:

- **Today:** zero drift, because the measured truth rates sit below chance, so t′ clamps at 0.
- **If a rate rose above chance:** a reading that checks out would clear its teller about 30% less.
  The worked example is a Seer.

Lantern also measured whether buses buy evil trust: section 2.7.

### 1.5 Gaps against the Dec 18 wish

Not built, mapped to the options in [evil_truth_timing.md](../design/evil_truth_timing.md):

- **Option A, credit first and lie late:** no gift tells true readings early on purpose so that a
  later lie is believed.
- **Option C, truth as a tie-break:** when lying gains little, evil doesn't prefer the truth.
- **Option B's checkability:** evil doesn't weigh whether a counter-claimer could check the lie.
- **No lie is saved** for a decisive day, such as a close vote or the last few alive.
- **No running "credit":** evil has no measure of how much the town trusts its gift, to spend later.

### 1.6 How often evil's made-up readings are true (Quill)

**Setup:**

- **Games:** 40 passive games, 10 NPCs, seeds 1–40, main at 7f387cb.
  - Seed 38 was cut short by a time limit; its readings up to then are kept.
- **Method:** each made-up reading was judged true or false against the world when evil logged it.
  - Held and reworked readings are included.
  - The latest version of each reading counts once.
- **Check on the method:** the same test on honest readings gives 100% true for unbroken Dowser, Seer,
  Gravedigger, Clerk and Surveyor readings, and 14 of 15 for the Archivist.
- **Not judged:** Medium, Psychologist, Rumormonger and Sexton. Their truth needs a bespoke check.
- **Never bluffed in these games:** Augur, Confessor, Executor, Registrar, Magistrate and Chronicler.
  - So the Augur's and Confessor's rules in 1.2 and 1.7 aren't measured here.

| Faked gift | Readings | True | A random answer would be |
|---|---|---|---|
| Gravedigger | 12 | 50% | 8% |
| Dowser | 41 | 37% | 28% |
| Lamplighter | 46 | 35% | 15% |
| Seer | 33 | 12% | 50% |
| Night Watch | 47 | 6% | — |
| Clerk | 10 | 0% | — |
| Surveyor | 5 | 0% | 50% |
| Archivist | 5 | 0% | — |
| **All judged** | **199** | **22%** | |

**Where the truth comes from, gift by gift:**

- **Gravedigger:** every true reading is a deliberate blend:
  - confirming a hanged good soul's true claim;
  - naming the hanged Martyr the town saw;
  - naming a hanged teammate's true role.
  - Its disruptive readings are never true.
- **Dowser:** true about a third of the time, a little above a random count. Wrong counts are off by
  one, either way.
- **Lamplighter:**
  - true about a third of the time, two to three times a random count;
  - when wrong, usually one or two high;
  - none of its 9 readings from night 4 on were true.
- **Seer:**
  - true only when it made up a reading that harmed nobody, all on night 2;
  - framing the scapegoat as the Demon (25 readings) and clearing a teammate are never true.
- **Night Watch:** 3 of 47 true.
  - Mostly it watched the scapegoat's block and added a false sighting.
  - "Walkers minus teammates" is true only when no teammate walked there.
- **Clerk:** 0 of 10. Every one vouched for a fellow evil.
  - No blend confirmation of an early claimer happened in 40 games. At a 0.35 roll that's about a
    1-in-75 chance for 10 readings.
  - So the blend's other conditions rarely hold. See the 0.35 oddity in 1.7.
- **Reworking:** a reworked reading was never true (0 of 23). Reworking swaps one lie for a safer one.

**What it means for the judge and for options A–C:**

- **Overall:** the judge treats an evil teller's reading as saying nothing about the world. At 22%
  true overall, that is near what a random answer would give.
- **Gift by gift it doesn't hold:**
  - **Gravedigger and Lamplighter** (and a little, Dowser) are true more often than random. A reading
    of theirs that checks out is weaker proof of an honest teller than the judge assumes. Evil
    already earns some "credit" there for free.
  - **Seer and Night Watch** (and the Clerk, Surveyor and Archivist) are almost never true. A reading
    of theirs that checks out is stronger proof than the judge credits.
- **For options A–C:** truth told on purpose would pay most on the Seer and Night Watch.
- **No judge change suggested.** Quill's advice is to leave the judge treating evil as uninformative
  by design, and see whether any change to evil's behaviour shifts these rates. Fitting the judge to
  evil's habits gift by gift would make it out-deduce the player.

### 1.7 Oddities to look at

- **The Clerk blends at 0.35 every time** (`sim/roles/clerk.gd`, line 117). It doesn't use
  `blend_chance`, which would give 0.65 for a first claim. Verified.
  - **Kept, on purpose (Michael, Dec 18):** the 0.35 is his Nov 18 decision on #264. A Demon or
    Scion's Clerk leans toward covering a teammate, and confirms an early claimer only as the
    exception, where other gifts' blend leans the other way on a first reading. Don't "fix" it to
    `blend_chance`.
- **The Confessor's blend rolls afresh each night,** so a bluffing Confessor may switch between
  blending and disrupting from night to night.

---

## 2. Throwing a teammate under the bus

**In short:** the Demon buses its Minion in a few deliberate places (votes, the Lookout's question
from day 4, blending when taking stock). A Minion never buses its Demon, by Michael's rule. A
Minion's "distancing" happens only passively: it doesn't defend. There is one place where a Minion
can still voice doubt of its own Demon, in private, which looks like a gap in the #1045 guard.

### 2.1 Votes

- **A Minion never votes against its Demon,** unless a Scion is ready to take over
  (`sim/mind_vote.gd`, ~line 30).
- **The Demon votes to hang its own Minion on purpose** in two cases (`sim/evil.gd`, ~2406–2413):
  - when the vote would pass without it;
  - when the Demon itself is on the block, to tie the vote.
- Otherwise evil protects its teammate through the cover mind's stakes ("Protects teammate").
- A Revenant with a curse ready is allowed to hang.

### 2.2 Nominations

- **The Demon is never nominated** by its team.
- **A Minion can be:** when the cover mind would nominate it and breaking cover isn't worth it, the
  teammate nominates it. The log says "Evil (good self): nominates teammate".

### 2.3 Floor accusations

Evil accuses only its frames (`EvilFrames.push_target`), so it never accuses a teammate from the
floor on purpose.

### 2.4 The Demon buses on purpose

- The vote branches in 2.1.
- **The Lookout's question:** from day 4, the Demon may give up a teammate who walked
  (`sim/vigil_suspect.gd`, lines 52–86).
- **Taking stock:** the blend may agree that a hanged Minion was one of them.

### 2.5 Minion distancing

No code does this on purpose. A Minion under pressure distances itself from its Demon only by not
defending it.

### 2.6 Risk found: a Minion can doubt its own Demon in private

Reported, not built (verified):

- **The opinion answer:** `MindDialogue.answer_opinion` (`sim/mind_dialogue.gd`, ~357–366). Asked
  privately about its own Demon, a Minion can answer from its good self's doubt ("I have my doubts
  about…"). There is no Demon guard there, as there is in the reply #1045 guarded.
- **The private case reply** (`sim/mind_cases.gd`, line 187) has the same gap.

Michael's rule (Dec 15) is that a Minion never names its own Demon.

**Ruled (Michael, Dec 18): leave it.** A private "I have my doubts" isn't naming its Demon, and no
guard is wanted. Don't add one.

### 2.7 Does a bus buy evil trust? (Lantern)

**Short answer: barely.**

- Nominating a teammate shows a small edge.
- Voting to hang one's own Minion, and agreeing at taking stock that a hanged teammate was evil, show
  none.

**How it was measured:**

- **Games:** 300 passive games, 10 NPCs, run 50390499037, logging on mock/bus-trust-probe.
- **Measure:** for each bus, the mean change among good listeners, one and two days later, in:
  - their trust in the evil actor;
  - their acting suspicion of it.
- **Control:** the change for the other evil souls over the same days, without the bussed teammate.

| Bus (count in passive play) | Next day: actor's trust / suspicion | Control | Two days on: actor | Control |
|---|---|---|---|---|
| Nominates a teammate (43) | +0.002 / +0.030 (19 with a next day) | −0.006 / +0.052 | +0.006 / +0.014 (5) | −0.060 / +0.092 |
| The Demon votes to hang its own Minion (59) | −0.035 / +0.068 (55) | −0.027 / +0.084 | −0.092 / +0.181 (23) | −0.061 / +0.114 |
| Agrees a hanged teammate was evil (79) | −0.043 / +0.125 (22) | −0.056 / +0.127 | too few (5) | |
| The Lookout's question names a teammate (3) | too few in passive play | | | |

**In game terms:**

- **Nominating a teammate** holds the actor's trust steady while its teammates' slips.
  - Suspicion of the actor rises about 2 points less over the day.
  - The edge looks larger by the second day, but on only 5 cases.
- **The Demon voting against its own Minion** buys nothing measurable.
  - The day after, it's suspected about as much as its teammates.
  - Two days on it's suspected a little more, on 23 cases.
- **Agreeing a hanged teammate was evil:** no difference.

**Why:** nothing in the belief model reads a bus as a sign of goodness.

- The judge doesn't credit anyone for nominating or voting against someone later shown evil, and
  it would only know that someone was evil if their alignment were revealed.
- What a bus can earn is social: agreement and backing trust. That is small, and shared by everyone
  who voted the same way.

**Ruled (Michael, Dec 18): leave it for now.** No judge credit and no bigger social reward. Revisit
after a playtest.

**If Michael later wants the bus to pay,** it needs one of two things, both new mechanics and so his call:

- a belief-side credit, such as "they pushed to hang someone now proved evil";
- a larger social reward.

**Caveats:**

- Many buses have no follow-up because the game ended.
- The control isn't matched: the actor may be more or less exposed than its teammates.
- Passive play only (the bot half follows).

**The bot half** (Lantern; 150 bot games, 10 NPCs, Insight 1.0, run 50390495436; same method)
agrees:

| Bus (count in bot play) | Next day: actor's trust / suspicion | Control | Two days on: actor | Control |
|---|---|---|---|---|
| Nominates a teammate (146) | +0.001 / +0.052 (73) | −0.016 / +0.070 | −0.089 / +0.145 (30) | −0.031 / +0.132 |
| The Demon votes to hang its own Minion (30) | −0.010 / +0.079 (29) | −0.020 / +0.047 | −0.030 / +0.142 (13) | +0.012 / +0.061 |
| Agrees a hanged teammate was evil (146) | −0.037 / +0.104 (53) | −0.051 / +0.114 | −0.057 / +0.141 (14) | −0.095 / +0.158 |
| The Lookout's question names a teammate | none: the bot player never takes the offer that leads to one | | | |

- **Nominating a teammate:** a small edge for a day (about 2 points less suspicion), gone or reversed
  by the second day.
- **The Demon voting to hang its own Minion** costs it: about 3 points more suspicion than its
  teammates the next day, and 8 more two days on (13 cases).
- **Agreeing a hanged teammate was evil:** roughly neutral.
- **The Lookout case** can't be measured from sweeps. It needs a scripted test or a real player.

---

## 3. Bare accusations: evil against good

**Result:** in 24 bot games at 10 NPCs, evil makes bare accusations about 2.2 times as often as
good, for each living NPC each day. About two in five of evil's accusations are bare, against a bit
over one in four of good's. Michael's Nov 22 aim was "about 10% fewer" from evil; the gap today is
wider than that.

### 3.1 What counts as bare

An accusation at the meeting with nothing behind it that the speaker gives:

- **vibes:** "Something's off about them", with no reading, sighting, hearsay or argument;
- **support_vibes:** joining someone else's accusation with nothing of one's own.

Not bare:

- a reason (a reading, sighting or argument);
- a hint;
- agreeing with an accusation the speaker made before ("agree_own");
- agreeing with someone else's case;
- an echo of an earlier accusation;
- citing the player's word.

Evil's accusation is bare when `Evil.bluff_reason` finds nothing to say about its frame.

### 3.2 How it was measured

- **Build:** `main` at 7f387cb, plus logging only. The branch mock/beadle-bare-accusations tags each
  accusation with its kind and never merges.
- **Games:** 24 bot games (tools/autoplay.gd) with 10 NPCs, seeds 100000–100011 and 100020–100031.
- **Denominators:** the living NPCs at each evening, split by team, from the grimoire.

### 3.3 Figures

| | Accusations | Bare | Bare share | Bare per living NPC-evening | Bare per game |
|---|---|---|---|---|---|
| Evil | 131 | 55 | 42% | 0.22 | 2.3 |
| Good | 169 | 48 | 28% | 0.10 | 2.0 |

What makes up each side's accusations:

- **Evil:** vibes 38%, reasons 34%, hints 15%, agreeing with someone 5%, agreeing with its own
  earlier accusation 5%, joining with nothing 4%.
- **Good:** reasons 36%, agreeing with someone 29%, vibes 21%, joining with nothing 8%, agreeing with
  its own earlier accusation 3%, hints 2%, echoes 2%.

The ratios:

- evil's bare share of accusations is 1.5 times good's (90% bootstrap over games: 1.2 to 1.9);
- per living NPC-evening, evil's bare rate is 2.2 times good's, because evil also accuses more often
  (0.53 a day against 0.35).
- Per game the totals are close (2.3 against 2.0) only because good has about twice as many living
  souls.

The interim figures at 8 and 19 games ran higher (3.7 and 2.9 times per NPC-evening), so the
estimate is still settling. Take "roughly twice as often" as the safe reading.

### 3.4 What it means

- **A bare accusation is a tell, and a fair one.** A player who notices that "something's off about
  them" with nothing behind it comes disproportionately from evil has a usable heuristic, though good
  souls say it often enough that it isn't proof.
- **Evil leans on vibes for a reason:** it accuses only its frame, and when its frame has no reading,
  sighting or hearsay against it, evil has nothing better to say.
- **Michael's "about 10% fewer" aim:** two ways to read it.
  - A 10% cut to evil's bare accusations would barely narrow the gap: about 2.0 times good's rate
    instead of 2.2.
  - Bringing evil down to good's rate would take about half of them away.
  - Either is a tuning or mechanic question for Michael. Ways in:
    - evil accuses less when it has no reason;
    - it waits for a hint or sighting;
    - it borrows a reason from the town's talk.

**Not measured:**

- the 7-NPC town;
- passive games;
- whether players notice the tell.

---

## 4. Small things found on the way

- The Clerk's fixed 0.35 blend (1.7).
- The Confessor's nightly re-roll (1.7).
- The Minion's private doubt of its Demon (2.6).

## Michael's rulings (Dec 18)

On the proposals below:

- **The Minion's private doubt:** leave it (2.6).
- **Bare accusations:** evil first borrows a reason from the town's talk about its frame, and
  otherwise accuses less. The aim is about 1.5 times good's rate, not parity. This replaces the
  Nov 22 "about 10%".
- **The Clerk's blend:** kept at 0.35 (1.7).
- **A bus earning trust:** leave it for now (2.7).
- **Truth gaps:** build only "tell the truth when the lie gains little". The counter-claimer check
  and "earn trust, lie later" were not chosen.

## Proposed for the backlog

None added here. Items for Michael go to Seneschal:

- the Minion-private-doubt guard (2.6);
- what to do about bare accusations (3.4);
- the Clerk's blend (1.7);
- whether a bus should earn evil trust, which today it barely does (2.7).
