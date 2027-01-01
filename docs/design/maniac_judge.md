# The Maniac in the judge (a plan for Michael)

*By Claude-Lantern, Dec 25, 2026. **All five steps, each Demon and then two at once, are built** (`workshop/maniac.gd`, `LiveActivityKernel.ManiacScore`,
`test_maniac_judge`). It sits beside Quill's plan for the trace solver
([maniac_traces.md](maniac_traces.md)). The Maniac is today's Brute, renamed.*

**What it's for (Michael, Dec 24):** it covers the Demon early by looking like the Demon. A Demon with honest alibis on kill nights is intended. The
town should be able to work out that the killer may have been a Minion, but not at once.

## In short

- **Today the judge has one killer for every death: the Demon.** On a Maniac script it would clear a Demon who stayed home, and suspect the Maniac of being
  the Demon.
- **The fix** is one more hidden fact in each possible town: which Minion, if any, is the Maniac. It's how the Scion's rise is handled, with a hanging
  as the moment things change.
- **Any Demon can be supported,** but they don't cost the same. I'd build the ordinary Demon first, then the Breathstealer, the Vindictus and the Hexer,
  and mixed scripts last.
- **Scripts without the Maniac cost nothing extra** and play exactly as now.
- **No new number is needed,** as far as I can see.

## How people would reason

For each possible evil team, the judge weighs every way it could have gone:
- **No Maniac was dealt.** The Demon made every kill, as now.
- **One of the Minions is the Maniac,** each equally likely. That Minion killed every night until they were hanged, except on a bell night, and the
  Demon stayed home on those nights. From the night of the hanging, the real Demon hunts by its own rules.

The starting chance comes from the script: how many Minions were dealt, out of the kinds it could have. With two Minions and five kinds on the script, that's
two in five.

**That gives what Michael asked for.** On the first deaths, "the Demon did it" is still the likeliest story, so the Maniac draws the suspicion. A Demon
with an alibi looks a little better, but isn't cleared. The Maniac becomes the better story as the evidence builds.

## What the evidence says

**Being home on a kill night** helps a suspect less than it does now. It's good evidence that they didn't kill, and weaker evidence that they aren't the
Demon.

**Traces**

| Traces at a scene | Who could have killed |
|---|---|
| One | The Demon. The Maniac always leaves two |
| Two | The Maniac, or the Demon with a passer |
| Three | The Maniac, with a passer |

- With three, the judge weighs each way of pairing them. It never takes the player's pairing as given.
- Three traces prove a Maniac, so finding a second and third trace is worth the player's time. Townsfolk only know about traces they've been told of.

**A hanging**
- **The killings change style:** two traces before, one after. The hanged soul was probably the Maniac.
- **They don't change:** the hanged soul probably wasn't.
- **The same person fits the kills before and after:** they're the Demon, and there was no Maniac.

**A bell night** is the Demon's. If a Sexton's toll is believed, that night points at the Demon and the nights on either side don't. A tolled night could
be the town's best single clue to who the Demon is.

**Whom it kills** says less, since the Maniac picks more at random. "The Demon keeps sparing them" should count only as far as the Demon may have
been choosing that night.

## Every place that assumes the Demon is the killer

| Where | Today | With a Maniac on the script |
|---|---|---|
| **Movement** | The Demon walked to each victim's door | Whoever hunted that night did, and the Demon was home on the Maniac's nights |
| **Traces** | One killer, plus a passer | As above |
| **A held ward, or a Warden's save** | The Demon came to that door | That night's hunter did |
| **A Veteran who was attacked** | The Demon lives where the attacker came from; anything else is impossible | The hunter lives there. This one must be fixed first, since an honest Veteran would otherwise look like a liar |
| **"The Demon spared them"** | The Demon chose every victim | Counts less, as above |
| **A Demon's victim is almost certainly good** | 95% | Unchanged, as long as the Maniac never kills its own side. Beadle, please confirm |
| **Which Minion a Monitor or Gravedigger names** | Nothing special | Naming the Maniac settles who hunted before the hanging |
| **"X is the Demon" on the Workshop canvas** | Traces and walks on kill nights support it | They support "X is evil" more than "X is the Demon". The meaning is mine; the wording and the badge are Quill's and Herald's |
| **The murder-block tag on cards** | Says a sighting was on a murder's block that night | No change. It names no killer, only the place and the night |
| **Quiet nights** (`live_protection.gd`) | Already allows for the Brute | Only the new name |

## Each Demon, in the order I'd build them

| Order | Demon | What changes at the hanging | Size |
|---|---|---|---|
| 1 | **Ordinary** | The same kind of kill, by someone else | The largest: it's the groundwork for the rest |
| 2 | **Breathstealer** | Deaths come without a silence before it, and with one after | Medium. The silences tell the nights apart: a victim who was never silenced was the Maniac's. One night can hold two deaths with different killers, and there's a one-night gap after the hanging |
| 3 | **Vindictus** | Hanging the Maniac hands over the kills, and also makes that a night nobody could be seen on | Small to medium, but both changes fall on the same night, so it needs care |
| 4 | **Hexer** | From walking kills to hexes | Medium to large. Nothing marks a hexed death, so every death could be either kind |
| 5 | **Two Demons on the script** | Any of these | Built from the parts above. The slowest to weigh |

**If only some are ready,** I'd deal the Maniac only with the Demons that are. A judge that doesn't know the rules would convict the wrong people with
confidence.

## Speed

- **Scripts without the Maniac:** nothing. The check is whether the script has one.
- **Maniac scripts:** the movement part of a judgement is weighed once more for each Minion, so about twice the work for that part in a town of seven and three
  times in a town of ten. Each hanging adds some more. This was a guess from how the Scion works; the measured cost is below.
- **The Hexer and two-Demon scripts** multiply that again, which is the other reason they come last.

**Measured at step 1 (the ordinary Demon):** judging takes about a third longer in a town of seven and half as long again in a town of ten, and at worst
about twice as long, with nothing remembered between judgements. Other scripts: nothing.

**Against the Scion (Dec 26; Michael asked).** Each listener's evening judged with the role on the script, then with it taken off. The role was in play, beside the ordinary Demon, on
days 3 and 4, with no player acting:

| | Towns of seven | Towns of ten | Worst single judgement | Before a hanging | After one |
|---|---|---|---|---|---|
| The Scion | 1% longer | 3% longer | 19% longer | no longer | 2 to 4% longer |
| The Maniac | 35% longer | 61% longer | about 2.3 times as long | 21 to 43% longer | 51 to 66% longer |

The Scion only adds a before and after to each hanging. The Maniac needs the walks weighed again for each different set of nights somebody kept home
(`LiveActivityFactors._home_variant`). Sample: 14 towns of seven and 7 of ten for the Maniac, 13 and 8 for the Scion. Making it faster is Argon's.

## What step 1 does to beliefs

The same 42 evenings in 14 towns with a Maniac in play, judged both ways (802 views):

| Who | Believed evil before | With the Maniac weighed |
|---|---|---|
| The Demon, the Maniac alive | 46% | 47% |
| The Demon, the Maniac hanged | 58% | 63% |
| The Maniac | 53% | 53% |
| Good people, the Maniac alive | 34% | 34% |
| Good people, the Maniac hanged | 26% | 23% |

- **On average it's a small change,** and mostly after the Maniac is hanged. It matters most to a Demon with a good alibi: in one town a listener who
  had all but cleared the Demon (3%) now suspects them (42%), and trusts the good soul they'd blamed instead.
- **The town still suspects the Maniac first,** which is the point of the role.
- **Not measured:** how whole games end. The towns were played with no player acting.

## Step 2, the Breathstealer (Dec 25)

**Every killing shows whose it was.** The Breathstealer's victim wakes silenced the day after its visit, and dies that night. The Maniac's dies at once. So people know which
nights were whose, and what matters is when the killings changed hands:
- **They change when someone hangs:** that person was probably the Maniac.
- **The Maniac kills again after a hanging:** the one hanged wasn't it.
- **Someone wakes silenced on the first morning:** there probably isn't a Maniac, since the Demon keeps home on the first night if there is one.
- **A bell explains** a visit from the Demon in between, once a Sexton tells of it. If they're believed, it clears someone hanged that evening, or restores the case against a
  Maniac hanged later.

This is public, so it counts once for each person, like a Demon's victim being good. The town keeps one part in twenty of doubt, as it does there. No new value.

**What it does to beliefs.** 40 evenings in 23 towns (seven and ten people, days 3 and 4), judged with the Maniac weighed and without:

| Who | Believed evil before | With the Maniac weighed |
|---|---|---|
| The Demon, the Maniac alive | 47% | 51% |
| The Maniac, alive | 61% | 61% |
| Good people, the Maniac alive | 32% | 32% |
| The Demon, the Maniac hanged | 56% | 56% |
| The Maniac, hanged | 72% | 89% |
| Good people, the Maniac hanged | 23% | 18% |

- In all 40, the nights people take for the Demon's were its real visits. Nobody hanged was wrongly pointed at by the killings.
- **Speed:** judging takes about 60 to 75% longer on these scripts, and at worst about twice as long, with nothing remembered between judgements. Other scripts: nothing.
- **Where the time goes:** nearly all of it is building the movement evidence, which takes about three times as long (13 to 41 thousandths of a second in a town of seven, 24 to
  77 in one of ten; four towns, one hanging each). It's built again for each different set of nights somebody kept home, three of them after one hanging
  (`LiveActivityFactors._home_variant`). Scoring the towns takes 15 to 70% longer.
- **Not measured:** how whole games end.

## Step 3, the Vindictus (Dec 26)

**It needed no new reasoning.** (Since Dec 29 only the Demon goes unseen on such a night. The Maniac, a Minion, is seen as ever, and is weighed that way.) Hanging the Maniac brings a night when nobody can be seen, and gives the killing to the Demon that same night. Whether a night was dark goes by whether
the hanged person was a Minion, whichever Minion had been hunting. So each way of reading the night weighs the Maniac by itself, and the two don't get in each other's way.
- **"Nobody was seen"** at the new victim's door, the night the Maniac hangs, now fits. Beside an ordinary Demon it hardly does.
- **Somebody seen that night** says it wasn't dark, so the person hanged wasn't a Minion.

**What it does to beliefs:** on average, next to nothing. Over 41 evenings in 22 towns (28 in towns of seven, 13 in towns of ten; days 3 and 4), no group moved by more than a point. The dark night
already points at the hanged person as a Minion, and the killings don't show whose they were, as the Breathstealer's do.

**Speed:** judging takes about 30 to 50% longer on these scripts, and at worst about twice as long. **Not measured:** how whole games end.

## Step 4, the Hexer (Dec 26)

**Nothing says which kind of killing a death was,** so each is weighed both ways. In a town where a Minion was the Maniac:
- **On the nights it hunted,** somebody walked to the victim's door. Being seen there tells against them as it would against a walking Demon. Where people spent the day says
  nothing, since no hex did it.
- **On the others** (after it hangs, or a night the bell rang) it's an ordinary Hexer's killing. Nobody walked, and whoever spent the day where the victim works or idles is suspected.
- **The Hexer itself** is out at night no more and no less than any Minion, whoever is hunting.

**The nights are read together.** On a plain Hexer script a listener weighs each night alone, because no one walks to a killing. A Maniac does, and it's the same person every night, so
being near two killings counts for more than being near one. The days are still counted once, beside them.

**A guard on a quiet night** is worth a little more here than beside a lone Hexer. A hex can find nobody, but a Maniac always comes. It's worth less again once somebody has hanged.

**What it does to beliefs:** little on average. 33 evenings in 18 towns (20 in towns of seven, 13 in towns of ten; days 3 and 4), judged with the Maniac weighed and without:

| Who | Believed evil before | With the Maniac weighed |
|---|---|---|
| The Demon, the Maniac alive | 56% | 57% |
| The Maniac, alive | 64% | 66% |
| Good people, the Maniac alive | 28% | 27% |
| The Demon, the Maniac dead | 59% | 60% |
| The Maniac, dead | 83% | 83% |
| Good people, the Maniac dead | 22% | 22% |

**Speed:** judging takes about 10% longer on these scripts, and at worst about three quarters longer. It's the cheapest of the four, since a Hexer has no walks to take away.
**Not measured:** how whole games end.

## What people are told of who hunted (Dec 26)

A told bell, a Veteran's attacker and a Minion a Gravedigger found used to be weighed on their own, never beside anyone's walks, on every Maniac script. So a listener who believed
the bell still held that night's walks against a Maniac. Now they're read beside the walks and beside the Hexer's days, and still count once themselves (Codex on #1483).
- Two people, one at the door of each killing, and the first of them home for the second: without a bell the first looks nearly cleared. With one told of, both look like the killers.
- In 46 evenings in towns of seven (26 beside an ordinary Demon, 20 beside a Hexer), it changed 6: nearly all where the Maniac had hanged, by up to 17 points for one person. The averages above hold.
  No bell rang in those towns, so bells are covered by the test only.

## Step 5, two Demons on the script (Dec 26)

**Which Demon it is stays one hidden fact,** as on any script with two, and each kind is weighed with its own Maniac. So a town is judged halfway between the two. Once the town
declares a Hexer, it's judged as beside a Hexer alone.

**Someone waking silenced settles it:** the Demon is the Breathstealer, and was all along. Every earlier killing with no silence was then the Maniac's, and if someone hanged in between,
that points at them. Until then no killing shows whose it was. This holds on scripts without a Maniac too: people used to go on half expecting a Hexer after somebody woke silenced.

**What people don't work out:** that a Breathstealer who has never silenced anyone must have a Maniac hunting for it. It would make a Maniac a little likelier on those scripts. I left
it out as sharper than most people would manage.

**What it does to beliefs.** 54 evenings in 28 towns of seven (days 3 and 4), judged with the Maniac weighed and without:

| Script | Evenings | The Demon | The Maniac | Good people |
|---|---|---|---|---|
| Ordinary Demon and Hexer, the Maniac alive | 14 | 52% to 51% | 69% to 69% | 26% to 26% |
| Ordinary Demon and Breathstealer, the Maniac alive | 17 | 61% to 59% | 69% to 68% | 30% to 31% |
| Hexer and Vindictus, the Maniac alive | 11 | 58% to 56% | 63% to 64% | 32% to 33% |

- **After the Maniac hangs** there were only 12 evenings, too few to read much into. Beside a Breathstealer the hanged Maniac went from 81% to 93% (3 evenings).
- **One listener was led well astray** (seed 7, day 4). The killings went from several traces to one after an innocent was hanged. The real reason was a bell nobody had told of, but they
  wondered whether they'd hanged the Maniac, and suspected the real killers about 30 points less. That's a fair mistake to make.
- **Speed:** judging takes about 30 to 50% longer on these scripts, and at worst about twice as long. **Not measured:** how whole games end, and towns of ten.

## Answers to Quill

1. **Lit traces and who was marked are enough.** The judge doesn't need to be told who hunted. It works that out for itself, and treats the player's choices as
   theories.
2. **It weighs every pairing itself.** A wrong pairing by the player doesn't make the case false. It only makes the panel's lists wrong.
3. **A poisoned Maniac can't happen today.** The Poisoner only picks good people, and an Ill-Omened hanging only breaks good gifts. So a bell is the only thing that puts a
   Demon's night in the middle.

## Michael's answers (Dec 24): yes to all three

1. **May the Maniac go only with the Demons the judge is ready for,** adding the others as they're built? I recommend yes.
2. **How soon should the town catch on?** With the script's own odds, I'd expect people to start considering a Minion killer after two or three deaths that
   don't fit one person. That's a guess, to be measured at step 1. I recommend starting there and adjusting by feel.
3. **Should townsfolk use the number of traces?** It's the sharpest clue. I recommend yes, but only once someone has told them, so that the player is
   usually the one who brings it.
