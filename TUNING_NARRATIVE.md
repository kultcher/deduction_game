# How the town thinks, in plain language

How No Saints at Sundown's social and evidence systems push on one another. Use
[DESIGN.md](DESIGN.md) for rules and design intent, [the belief model](docs/belief_model.md)
for the deduction details, and [the tuning catalogue](tuning_catalogue.md) for knob
ownership. The current code wins if prose and implementation disagree.

**Refresh baseline:** main at `9fa3d92` (Dec 16, 2026). This pass focuses on the
links between evidence, what the town acts on, case presentation and votes; older
worked examples outside those paths are explanatory, not a line-by-line tuning audit.

**Reading the numbers.** Throughout, **low / mid / high** for a trait means **0.2 / 0.5 /
0.8**. Suspicion, rapport and trust are internal scales, not probabilities: a suspicion of
0.6 is "quite suspicious", not "60% likely to be evil". Worked figures are illustrations
calculated from the formulas, not measurements from play.

For tuning declarations that look unused in the generated index, see the
[tuning usage audit](docs/tuning_usage_audit.md) before removing anything.

---

## 1. What an NPC carries around

Every townsperson has five fixed **traits**, rolled once per case around their cast
baseline:

- **Privacy** guards information about themselves (their gift, their whereabouts, their
  secrets). It's the main brake on disclosure.
- **Discretion** governs passing on information about others: sightings, opinions, rumours.
  A busybody is low (Michael, Dec 18: Gossip renamed Discretion and turned over).
- **Confidence** decides how hard they defend a hunch, how readily they nominate and vote,
  and whether they lie boldly or stonewall when cornered.
- **Insight** decides how much of what they hold they cite and explain when they give
  reasons. (In the earlier belief model it also limited what they believed; see
  section 4.)
- **Composure** hides their feelings and nerves, and damps pressure, fear and the dread of
  mounting deaths.

On top of those, each NPC tracks things that change during the case:

- **Rapport with you** (`n.trust`, 0 to 1): how they feel about you. It decides whether
  they open up, agree to requests and approach you.
- **Credibility** (`n.credibility`, 0.1 to 0.9, starting at 0.5): how much your word counts
  with them. It's earned by being right, not by being pleasant.
- **Trust in each other NPC** (0 to 1): friendships and rivalries. This tilts how they
  read evidence about that person, and who they talk to.
- **Suspicion of each other NPC** (0 to 1.5): the personalized acting score that feeds
  speech and decisions, not the judge's estimate or a vote prediction.
- **Pressure** (from 0, no fixed ceiling): accusations, nominations and presses pile it on;
  it decays by 40% each night. Pressure loosens tongues.
- **Paranoia**: 0.07 per death so far, reduced by up to 60% for a composed NPC. It lowers
  the bar for nominating and voting late in the game.

### How decisions become dice rolls

Most choices (disclose a gift, accept an approach, speak at the meeting) add several named
influences into a score, then turn the score into a chance with one curve. A score of 0 is
a coin flip; +0.25 is about 73%, +0.5 about 88%, +1 about 98%; negative scores mirror
that. Every roll, with its parts and the number actually drawn, appears in the live
decision inspector (Debug ▸ Rolls) and the dev log.

Some decisions aren't rolls but plain comparisons: a vote is yes when the voter's score
reaches their need, and a disclosure tier is set by which band the openness score falls
in.

---

## 2. How a case starts

- **Rapport with you** starts around **0.425**, with a little jitter (−0.05 to +0.1),
  clamped to 0.1–0.9. Privacy no longer lowers starting rapport: it does its work later,
  at disclosure.
- **Trust between NPCs** starts at 0.5 ± 0.05. Friends (rolled per pair) get +0.25,
  rivals −0.25. The Unrequited starts with high trust in their beloved.
- **Suspicion** starts at a flat **0.1** of everyone. Friendships and rivalries don't
  touch it directly: they live in trust, and trust enters belief through the prior
  (section 4).
- **Credibility** starts at 0.5 for everyone.

Before evidence, the ordinary starting suspicion is intentionally flat. The deal,
relationships and first-night readings soon separate the listeners' views. The
**Storyteller** scores legal deals and selects among legal, plausible reading outcomes
for participating gifts. Balanced reads the town on the early nights; Friendly and
Spiteful keep a side preference. It can shape uncertainty that the rules permit, but
doesn't feed its private rationale into the judge. See [Storyteller](docs/design/storyteller.md)
and the script section of the design reference.

---

## 3. Rapport: how they feel about you

Rapport moves in small steps. The common ones:

| Event | Change |
| --- | --- |
| A civil conversation | +0.04, less for the private (down to +0.02 at full Privacy) |
| First time they share their gift with you | +0.03 |
| You offer a ward or Lookout | +0.03 on the offer, +0.06 when kept, −0.15 when broken |
| Your ward saves someone (the sigil on the door) | +0.05 with the town, +0.15 with the one saved |
| You keep a secret they confided | about +0.03 to +0.07 the first night (more for the private), halving each night after |
| More than 3 questions in a day | up to −0.08 per extra question (more for the private, less for the composed) |
| Pressing them with evidence | −0.03 to −0.09 (more for the private) |
| A wrong guess at their gift | −0.02 × the number of wrong guesses so far |
| You nominate them | −0.15 |
| You spread a secret they told you | −0.08 to −0.48 (much more for the private), and a cap |
| You break a confidence | −0.05 to −0.25 |
| Clemency for them | +0.15 |

**Caps that don't lift.** Spreading a very private person's secret caps their rapport at
0.3 (0.6 for the middling); nominating someone a good NPC is grieving caps theirs at 0.55.
Apologies can't raise a cap.

**Slights fade.** A drop big enough to count as a grievance recovers a quarter of itself
each night; a serious one (0.12 or more) only up to half. Small knocks collect as friction
and fade at the same rate. **Apologising** for a specific grievance repairs a share of it
(half of a minor one, a quarter of a serious one), counted toward the same limit.

**What rapport buys.** Disclosure (section 7), agreeing to requests, approaching you,
confiding in you. It does *not* make them believe you: that's credibility.

---

## 4. How evidence becomes belief: the shared model

This is the heart of the game, and it's one system for everyone: the player's presented
cases, NPCs' own readings, things they heard from each other, the analyst bot.

### What an NPC holds

Each NPC keeps a ledger of **receipts**: what they actually heard or witnessed, filed by
the underlying fact. Jory's night-1 Seer reading is one fact, whether Jory told them, a
friend passed it on, or it came up at the meeting. Hearing it again adds a new disclosure
to the same receipt, never extra weight. Receipts cover role claims, readings, relayed
sightings and testimony, defences, silences and Demon deaths. Every mind starts with the
public home and workplace cards too; asking around is not required for an NPC to know
where someone lives or works. That doesn't give them private haunts or proof someone
was at either address on a particular night.

### Possible worlds

When anything an NPC holds changes, the model **refreshes** their beliefs. It enumerates
every possible arrangement of the town (who's evil, who's the Demon, who carries the
secret) and asks, for each world, how well everything the NPC holds fits:

- **A reading** holds in a world or it doesn't. The NPC's own readings are treated as
  nearly certain (an error rate of 0.2%); readings they heard from others at 1%; a Night
  Watch report or Monitor report is instead doubted according to the watcher's possible
  poison or Delusional state, with a tiny error guard (#1238). The Night Watch names just one person seen or not seen; its report gives no information about anyone else (#1642). Lamplighter counts beyond the judge's
  joint true-or-broken mixing limit are also discarded in worlds where their teller
  was evil; they still count in full where the teller was good (#1255). A reading known only
  through relays can also be the invention of its passers: in worlds where every passer is evil,
  the role/reading model does not attribute it to the supposed reader. Hearing it from that reader
  binds it to them again. The movement model does the same: a relayed Night Watch report, Confessor's
  summons or Monitor's quiet night is contested between the reader and whoever passed it on, and a
  relayed count or a Monitor's "someone walked by" says nothing where everyone who passed it on is
  evil (#1376, #1406). A dead person's role claim or reading is likewise invented in worlds where its Medium was evil when telling it: the implausibility counts against the Medium, not as a constraint on the town. Passing one on declares the Medium gift to the listener if they haven't heard its explicit claim; the original claim is retained rather than replaced by the dead's word (#1767). A hidden gift or a known Burden learned at a good victim's hearth is instead the Medium's own report, weighed like a Gravedigger role result or one-person Rumormonger result, with doubt about the Medium rather than a separate dead reader. A sound report constrains that dead person's role or Burden and competing claims; the Workshop can use it and the card can show whom an Unrequited loved (#1737). So is a dead Monitor's night. Whom a dead Night Watch or Confessor named is still weighed one person at a time (#1646). In the role check a lying Veteran's block or a lying Sexton's
  bell night cannot constrain the world just because the reported content would fit (#1407).
  Readings of the past share one compatible history within the role check: today's Demon was either always the Demon, or was the Scion until an earlier Demon was hanged. The judge weighs each eligible history and excludes histories ruled out by role constraints, instead of letting different readings require mutually incompatible pasts. Readings about an earlier Minion use the appropriate historical role; the Registrar recognizes an original Scion as listed even after its rise (#1571, #1589). A sound Registrar no also constrains which holder can satisfy a public Town Hall role record, with the usual alternative for a broken or fabricated reading (#1592). A Veteran's report is compared with whoever was the Demon on the attack night (or a possible Maniac), not a later risen Scion (#1626). While play continues, both the town and the player's board constrain the current Demon to the living, including after a Scion rises. A death therefore narrows the possibilities; it doesn't clear the dead of historical Demon or Minion status (#1670).
- **A role claim** fits a world if the claimant really holds that gift there, or is evil
  there and could be bluffing it. A bluff is weighted at 0.92 of a true claim, so a bare
  claim is weak evidence. The deal's hard restrictions still apply even when an
  impossible reading is treated as a bare claim; for example, a lone burden cannot
  belong to a Rumormonger (#1262).
- **A sighting** gets a likelihood from the movement model (section 12): how likely is it
  that this person was out on that block that night, in this world?
- **A trace** matches, contradicts or can't speak to the suspect's known haunts and
  workplace, at 3:1.
- **A Demon victim** is good in 95% of worlds. **A refusal or a hint** is weak evidence
  (1.5:1). Opinions and accusations aren't evidence at all, and votes are public
  procedure, never guilt by association.

Then each NPC weighs the worlds through their own **prior**: their odds that a person is
evil start from exp(1.5 × suspicion) and are halved for someone they trust fully, doubled
for someone they don't trust at all. Since suspicion starts flat, the prior is mostly
about relationships: a friend at trust 0.75 starts at about 0.7× the neutral odds, a rival
at 0.25 about 1.4×. So the same evidence lands a little softer on friends and harder on
rivals, which is human, and it's the main way relationships colour reasoning.

Out of this comes a chance for every person of being evil. Which cards are judged
together to get it is the connections model's job (next).

### Weighing together: the connections model

Since Nov 16 an NPC doesn't run the judge once over everything it holds. It works out its
chances in pieces (`workshop/connections.gd`; the full design is `docs/belief_model.md`):

- **Every card counts alone,** at the value it has by itself. Nothing an NPC holds is ever
  out of view in the shipped model. Michael retired this design requirement and the evil-count sum for suspicion on Dec 28; the replacement is still being investigated, not shipped. See DESIGN's town-reasoning direction (#1588, #1598). Claims, confessed secrets and profile cards are context: they explain other
  cards without tying them together.
- **Some cards are always read with a partner,** because that's how they're read: a
  night's sightings, alibis, Night Watch reports, Lamplighter counts and Confessor readings together; an Augur
  reading with that day's sightings; a Psychologist reading with its two statements; a
  trace with the profile cards. A Dowser is weighed against its crowd's Minion status at
  the time it read, rather than the total evil count; a negative Dowser clears only possible Minion status (not Demon), and neither it nor a Gainsayer's not-Demon reading alone warrants a general endorsement of the nominee (#1607). A Night Watch joins its night's movement
  evidence, speaking of just one person. The experimental Gainsayer's first-night
  exclusion of a Minion and a Burden constrains possible deals, and its person fact speaks
  only against being the starting Demon, not against being a Minion. A withheld Burden fact
  adds no constraint to other listeners until told; a later public call-out of its competing
  claimant is speech, as the judge already weighs the clash (#1401, #1408, #1460, #1472).
  The Gainsayer's exclusions are now paired with competing Changeling accounts, burden claims and gift results that name the excluded role or burden. A Registrar's check is paired with that person's gift claim, which it may support or contradict. The interaction is counted once; it can raise suspicion of either teller, rather than treating the exclusion as proven (#1553, #1565). Town Hall records in the player's presented cases are now weighed beside every claim the listener holds, so elimination of other roles can matter; ordinary Town Hall receipts and nominations alone do not trigger this broader pairing (#1629).
- **Coroner** (experimental, replacing Executor): its dated choice is an action report, not a reading. The morning after that person dies its list gives alignment and the working roles that chose them over their life, including a failed attack and the actual attacking role at the time. A full list's missing role weighs against a reported reading targeting them, but may instead reflect a broken gift. A partial list cannot do that. Listed gifts make their claimants less likely to be bluffing (`LISTED_GIFT_BLUFF_ODDS`); a trusted prior confiding of the choice backs the Coroner (`VOUCHED_LIST_ODDS`). The judge only sees told information, not the ability log, and a relayed list is subject to source doubt. Broken lists can substitute or add a role and can misstate the side, without making an honest empty list a lie. The Demon wants the Coroner dead until its list is shared publicly, even if the choice has already died (#1517); if it has named a living protectee but not learned its result, the Demon prioritizes the Coroner before that person (#1751). A Coroner turned by the Revenant keeps its prior disclosed choice and does not invent a second list after sharing its real one (#1607).
- **Its own knowledge is the core.** Its own readings (and the night holding its own watch
  or lamp round, or a night someone wrongly claimed to see it out) are weighed together
  with any card that is worth enough more next to them than apart. How much is enough
  follows Insight: 0.8 log-odds for the dullest NPC, 0.1 for the sharpest. A sharp NPC
  links about four times as many cards to its own knowledge as a dull one. That's
  how an NPC catches a lie against what it knows firsthand, the day it hears it. The core
  is rebuilt each dawn, and what its own readings prove alone stays proved.
- **Arguments it has heard are stored cases.** Each presented case (yours, or the cards an
  NPC nominator cited) is weighed as a set, scaled by the listener's trust in whoever made
  it. It fades each day: by half if it barely moved them, by only a tenth if it moved them
  a lot (0.7 log-odds or more), and stops counting under 0.05. Presenting it again restores the case's joint weight. Refreshing attention now revives old clues only insofar as they tell against this case's accused, for that person alone; other people get the full refresh. Evidence actually brought by the case still counts even in the accused's favour (#1705). A case that holds every card of an older one of yours replaces it;
  otherwise cards already in one of your stored cases add nothing the second time. When nights are weighed as one movement connection, the fit of a night card to a claim it already reads beside is counted only once, whether corroborating an outing or contradicting it. Citing both in a case still adds their interaction with genuinely different cards, not another dose of the same excuse or clash (#1720).
- **Adding up:** each card counts once and each set adds only what its cards say together
  beyond their single values. Then one shift for everyone so the chances add up to the
  number of evil in the town: "Agnes for sure, then Bart or Constance", never four people
  at 70% in a town with two evil.
- **The declaration** (section 8) changes how movement is read: with none, each night
  alone; "walker", all nights as one story; "Hexer", each night alone plus the Hexer's day
  evidence. A known Hexer script with a possible Maniac reads the nights together
  as well; undeclared scripts mixing walking and day-killing Demons still weigh each night separately. Public
  silence identifies the Breathstealer (#1483, #1492).

So a town connects little by itself: most of what the player adds is putting cards
together for them. NPCs still read every card, and their own readings still bite.

### The judge and the acting value

An NPC no longer acts directly on the town-sized distribution above. Think of a listener
as having the same receipts after a few days, but not keeping the whole argument equally
fresh or fully acting on its implications:

1. **Attention:** an item made from other people's cards fades toward half strength, faster
   for lower Insight. The item's newest learned or refreshed card sets its age. Own readings
   and the core stay at full attention. A presentation or stated reasons in a nomination or
   accusation can refresh a card without adding another receipt. This happens before the
   judge combines the pieces, so both values reflect attention.
2. **Squash:** the acting value keeps 70% of the unlifted distance from the prior in log-odds.
   Proved and settled people keep the judge's value. The acting distribution does not have
   to sum to the number of evil; the judge's does. This is not “70% suspicion” or a percentage
   chance to vote.
3. **Lift:** a stored case's own joint push is exempt from the squash. A graded case also
   protects a share of the evidence items it cites: weak restores their acting multiplier to
   0.8, moderate 0.9, strong or damning 1.0 at full lift. For the person the case accuses, it protects only
   what tells against them (Michael, Jan 1). The badge-based lift fades after
   filing; overlapping lifts use the largest share, not the sum. Presenter trust scales the
   stored joint push, not the badge-based lift. The player's Workshop badge supplies the
   grade; NPC nominations can earn one from all their cited cards, including evidence the nominator holds that the player does not. Lending it to the grade does not disclose it to the player (#1768). Ungraded citations
   can refresh attention, but do not buy that lift.

A reminder can therefore make a *larger change* late in a case because more attention was
lost, without giving the evidence a higher ceiling or creating new evidence. Compare the
level reached and the change from the listener's pre-presentation baseline separately.
That distinction also matters in test logs: leave-one-out reason attribution compares on
the judge's scale; suspicion, nominations, votes, speech and the Test Juror's neutral
listener use the acting value.

### From posterior to suspicion

The evidence contribution to suspicion comes from the shift from prior to **acting**
posterior, scaled down and personalised:

1. **The shift** is how far the posterior moved toward certainty, as a share of the room
   left (a move from 0.2 to 0.6 is half of the way to 1).
2. **× 0.45**, so even a big shift is a moderate suspicion change.
3. **× (0.5 + trust in the sources).** Evidence that's someone's word (a reading, a
   sighting, a claim) is scaled by how much the NPC trusts whoever said it: 1.0× at
   middling trust, up to 1.5× at full trust. Records (a death, a trace, the Town Hall)
   come through at the full 1.5×.
4. **Directional Confidence** (below).

(The earlier model also had a headline nudge for the less sharp; it's off under
connections.)

A repeat refresh on the same inputs does not compound suspicion: the evidence contribution
is recomputed instead of added on top. Aging, a card refresh, or changed source/context can
move the result without a newly discovered fact.

### Insight: how much they cite

Insight has distinct jobs: how much outside material connects to the core, how quickly
shared evidence loses attention, and how many cards a listener can draw from when giving
reasons (4 / 8 / 12 by Insight tier). The citation limit does not delete cards from the
ledger or turn off the underlying evidence. A murder trace can be cited against a suspect only to the extent it actually increased that listener's suspicion; a profile match that did nothing or helped the suspect isn't a reason (#1647). The strongest actual clues can enter the unchanged citation budget, and each stated reason must have moved the listener by about five points or made at least half of a smaller suspicion. If none qualifies, they may cite the reports together without identifying a private clue (#1654). If a named clue contributed less than a fifth of the suspicion and stronger unnamed evidence outweighed the named reasons, the joint explanation leads and that faint clue follows; this also covers circumstantial-only reasons when stronger eliminations are available. The choice of cited evidence can affect other listeners, not the speaker's own belief (#1719). When two clues moved them because they clash, the spoken reason says so rather than claiming corroboration (#1714).

In the earlier model (removed in purge phase 3, Nov 18) the budget also limited belief: cards outside it
didn't count for that NPC, and duller NPCs took strong readings at their word ("one of
Kiran or Finnegan is the Demon", when the full model would add "or the red herring, or a
poisoned Seer"). That's why a fake Seer "yes" used to hit a gullible town hard.

### Confidence: defending a hunch

Each NPC has a **lean**: their suspicion of each person at the end of the previous day,
compared with their own average. Evidence that pushes **against** their lean is resisted:
it's multiplied by 1.4 − 0.8 × Confidence (1.24 for the unsure, 0.76 for the confident).
Evidence that agrees with their lean, or concerns someone they had no strong view of (a
lean under 0.05), comes through at full strength. There's no lean on Day 1. Hard proof (a
posterior at 0 or 1) isn't resisted at all.

So a confident NPC isn't hard to convince in general: they're hard to talk out of what
they already think.

### Source doubt: when someone's word stops counting

Some things make an NPC distrust a source's readings, separately from liking them:

- **A caught lie** in what the listener knows: a whereabouts lie (75% doubt for that night,
  55% for every night), a false sighting of the listener themselves, a second claimant to
  a unique gift the listener holds, a false Night Watch report (50%).
- **An accepted challenge**: "Jory was misled on night 2" (80% doubt for that night),
  "Jory is unreliable" (50%), "Jory is Delusional" (70%), "Jory is lying", capped at 90%.

Poison belongs to the night, not the person, so "misled on night 2" doesn't taint night 3.
A good NPC never doubts their own honesty but can accept that their own reading was
poisoned. A Veteran who survived the first attack cannot be mistaken about that attack through poison, Delusion or Ill-Omened: a broken gift would have killed them. Mistaken and Delusional are disabled on the original report, but Lying remains possible. A Medium's transmission may still be mistaken; other relayed readings can be doubted if *either* the Medium or the dead source is doubted (#1658). A Lamplighter who catches an impossible own count from firsthand sightings or
physical traces realizes its gift was broken that night and tells the town it may have
been turned. Other people's words alone do not trigger this; with a Changeling possible the
self-check requires a zero count contradicted by a sighting (#1426).

A new reading can earn its teller trust by confirming what a listener already knows or
believes. But naming as evil somebody already hanged, or whom that listener voted to
hang, earns no bonus merely for echoing the listener's belief. It can still confirm
through the reading's own content (#1224). A vouch that somebody was home despite a
listener's own contrary sighting can count against the teller: the judge does not
assume a liar knew what the listener witnessed. A Changeling's disguise can still
explain a clash (#1252).

---

## 5. Credibility: whether your word counts

Credibility is your track record with each NPC. Every alignment conclusion you argue to
them (a presented case, a nomination, a meeting statement) is recorded. Each dawn the NPC
checks your recorded conclusions against what they now believe **from their own
evidence**, leaving out your presentations and what you told them, so the check can't go
in circles. A conclusion scores only once their own evidence has moved at least a little
(0.06), unless public proof exists.

Their credibility in you then moves halfway toward 0.5 + 0.4 × your average agreement:
consistently right puts you near 0.9, consistently wrong near 0.1. Formal arguments (cases,
nominations) count fully; casual meeting statements count about a third.

Each conclusion's verdict is also scaled by how far that NPC disagreed with it when you
argued it, from its own beliefs then (`CRED_AGREED_FLOOR`, 0.33, for full agreement, up to 1
for full disagreement; Muse #6). Being proven wrong where the whole town was fooled with you
costs little with each of them; the one who doubted you takes it in full. A scorched sigil
counts as a conclusion proven right for every listener, in full.

Credibility scales your vote, accusation and defence at the meeting (section 9) and how
far your cards move them (as the "trust in the sources" for anything you told them). A
player with high rapport and low credibility is liked and ignored.

---

## 6. Presenting a case

### Building it

In the Case Workshop you pick one **premise** per tab (someone is evil, good, the Demon,
holds a Burden, lied, was misled, and so on), add **cards**, click their **answers** (which
of the Seer pair, which blocks), and add **challenges** (Mistaken, Lying, Delusional all along).
Old filed cases with removed premises remain evaluable. The Burden premise uses the new
evidence's movement in the chance that the person holds that Burden, plus a small push from
your word at your credibility. With only one Burden in play, backing one holder also tells
against the other claims and the explanations those burdens would give (#1382).
Unlikely was removed because no live reading needs the old Surveyor-count challenge.
Switching a challenge from the dead reader to the Medium keeps a compatible choice or
leaves it unset; an unset challenge prevents filing (#1256, #1267). Lying now asserts evil authorship and that the statement is false where the model can express that, without discounting the reading itself. The small player-word contribution is credibility-scaled once per teller (as with a Burden-holder call), and adds nothing on an accusation of that same teller. It is separate from the hidden correctness push below; the conditional grade does not reveal the truth (#1551). A Challenge with no link does nothing, and the Workshop marks it as such (#1671).
A neutral listener preview
(public facts, default trust) labels how hard the case lands on a neutral **acting** listener while you build. It isn't
an omniscient correctness rating, a guarantee for a specific villager, or a forecast of
how many votes you'll move. The grade tooltip identifies the strongest card or joint pair pulling each way, contradictions, and when a clearing case points the other way. It also gives a conditional grade if the town believed this case's Lying calls (not previous cases' calls); the normal grade reflects actual listener doubt (#1578). The old-news percentage measures the share of what the case says about its target already heard publicly and still remembered; it is informational only, not a modifier or a vote prediction (#1587). Gray-blue Assumed cards make context already used by the
judge visible (kills, ward saves, proven good and public gift claims); they don't add evidence.
Gold outlines flag unmade choices that can matter. Cards connected to one another count in the case whichever way the string was drawn; a card connected to a challenge is grounds for it. A Lookout can be linked as a contradiction to a sighting of a resident it didn't see leaving, without changing the judge's treatment of those two cards. Unused cards are dimmed and marked on hover. A filed case may be hidden, not deleted, so another townsperson can still cite it (#1765, #1762). Tabs let you keep several cases separate,
duplicate or reopen filed cases, and undo within the current tab (#1364, #1374, #1383). The Lamplighter's role-based answer (including a person called to confess) helps track which walkers could account for a count, including an overfull theory. It neither adds belief weight nor earns the correctness push (#1574, #1581). Impossible walkers are greyed with an explanation. If a Confessor could have walked, "Called to confess" is a separate unnamed choice from the start, replaced by the name once known; not offered if the Lamplighter itself was called (#1711, #1716).

Two extra nodes:
- **Profile Info** puts a person's known haunts, workplace, home, traits and bonds into the
  case, which is what traces get matched against.
- **Circumstantial Evidence** adds soft patterns (they voted to hang someone the listener
  trusts, they were seen talking with someone the listener suspects, they refused to
  answer): at most +0.015 per incident and +0.045 per target across all your
  active cases. It needs a premise, can't carry a case on its own, and is kept separate so it can be withdrawn cleanly.
  The Circumstantial Evidence solver tool lets you select conduct from one villager and
  bundle it as one card, at the same weight as the individual evidence. Accusations are
  visible for reference only (#1286).

Tavern rumours can't be used: they have no source to weigh.

### What presenting does

Presenting hands the case's cards to the listener (a card they didn't hold becomes theirs,
at the case's agreement, so a weaker framing of the same facts lands weaker), then stores
the case as a set they weigh together at every refresh (section 4). Separately, a **scoped
reply** reads just the case to decide what they say about it.

What matters for play:

- **What a case adds:** knowledge the listener did not have, a fresh look at cited cards,
  the joint push from reading them together, and badge-based lift. Against the accused, the case's own overlap interaction is floored at zero (also on NPC nominations); a genuinely new clearing card can still lower suspicion, and other people get the ordinary interaction. Shared cards from an earlier case do not provide another push against a new target. The grade may show Negligible rather than Contradicts for overlap alone, while Points elsewhere still reflects the uncapped evidence (#1795). A case may use only
  public cards and still help the town act on them. "100% old news" is not
  "no influence": the figure is the share of the case the town already knows and still has in
  mind, and leaves out the push from the case itself. The strength badge is unchanged by it
  (Michael, Dec 28).
- **Card choices:** at a public case hearing or nomination, a pick that supports a single-person evil/good premise can add a hidden acting push, not a new item of evidence. Blank, irrelevant and unjudgeable answers are neutral. The score is +1−p for a correct eligible answer, −p for a wrong one, using the probability from the player's board; obvious answers buy little. The push scales with player credibility and fades daily. It lands after the scoped replies and never alters the preview or badge. It can weaken a case only up to its net influence with that listener, including private showings before the meeting. A repeat doesn't count twice; new cases keep independent picks, revisions replace their prior version, and withdraw/remove rules keep only picks still told. Positive pushes across cases cap before costs are subtracted; each case's right and wrong picks net first. The deliberate blank-case workaround and revision edge case are known limits, not extra bonuses. See [card choices](docs/design/card_choices.md). The reveal reports a gained or lost good ballot only if removing the pick push changes that actual ballot with other player actions held fixed (#1477, #1479, #1496, #1500).
- **Replies match acting suspicion, not the vote.** The stance follows the actual change
  in the direction argued; the scoped read supplies reasons. For eligible single-target
  partial replies where the vote is still short, a dry vote can distinguish being close
  from needing much more. It does not cast a ballot or advance the random stream. An
  evil listener speaking through cover can say the same things, from its good self's vote,
  so the line is not an alignment tell. It says so only where it means to vote the same way
  itself, and at a meeting it then votes as it said (Michael, Dec 27). When a
  public response group includes someone whose dry vote changed, the summary
  prefers one of those listeners as its full speaker. Evil is read through cover
  here as well; this changes whose reaction you hear, not the vote. For eligible
  accusations about one other living villager, full and short replies can also distinguish
  agreement without an intended yes from rejecting a case while already intending to
  vote yes. A non-evidence reason to hold back a vote, such as fear of a curse, does not
  call for more evidence via that reply (#1314, #1318). A listener who is convinced or
  partly convinced does not say they couldn't follow merely because explanation search
  ran out; that line is for an unmoved listener whose case exceeds their report capacity
  (#1313). A case about the listener uses the same self-defence reply family for both
  alignments, and repeated cases are recognized by both (#1284, #1296). Evil remembers
  its own answer to a repeated case until its good self changes, then chooses anew. If it
  has spoken the other way in the current meeting, it respects that stance; a forced
  half-agreement does not carry over to the next day (#1410). A reply names the
  case card or pair that accounts for most of the movement, or gives no particular reason;
  movement evidence is mentioned only if it really drove the reply. Evil uses its cover's
  stored reason weights, not its team's secret knowledge (#1400). In opinions, accusations and nominations, reasons now describe the actual cause and the evidence it conflicts with (or hint when that evidence hasn't been shared with the hearer). They don't change the selected suspect, the cited facts, or belief and vote rules (#1591).
- **The premise doesn't steer the belief.** If your case says "Isobel is evil" but the
  cards point at Desmond, Desmond rises, because it reads the evidence, not your framing.
  People the case doesn't touch don't move at all. A grade and its strongest opposing or supporting cards can expose this conflict without moving anyone merely on the player's framing. When a case raises suspicion substantially more on a different living person than on its subject, the reaction strip and full reply now say who; evil reads from cover and suppresses that line if it would point at a teammate. This is dialogue, not extra influence (#1672).
- **"Suspicious" presses.** A "suspicious" case counts at half weight, but it puts
  pressure on its subject by how far its cards lift them for the average listener: about
  0.3 at a meeting for one basic incriminating reading, up to 0.5 (half that in private),
  once per filing. With a nomination on top (+0.4) that reaches the point where someone
  hiding a gift breaks.

Re-presenting held evidence does not duplicate receipts. It can refresh attention or renew
a case's joint push and lift where those have faded; a repeat with nothing left to refresh
isn't a way to stack persuasion.

Speech the Workshop doesn't judge (asking them to protect or spare someone, a bare belief
with no evidence) gets a social reply: agreement from half their rapport and half how far
their own suspicion already leans your way. It only feeds their protect/spare
preferences.

---

## 7. Getting private information

### The gift question

When you ask about their gift, the NPC computes an **openness** score:

> openness = (1 − Privacy) + 1.2 × rapport + 0.6 × pressure × (1 − 0.5 × Composure)
> + 0.1 × (days since Day 1) − 0.72 + a daily jitter of ±0.1 + gift-specific terms

The jitter is fixed per NPC per day, so asking again the same day can't fish for a better
roll. Gift terms make recurring readers cagey early (−0.4 on Day 1, −0.2 on Day 2 for
gifts that keep reporting), gifts the Demon would hunt cagier still (−0.5 on Day 1,
easing to −0.1 by Day 3), and start-knowledge gifts more open (+0.3).

| Openness | What they do |
| --- | --- |
| 0.15 or less | Refuse |
| 0.15 to 0.45 | A flavoured hint at their gift's family ("my gift deals in records") |
| 0.45 to 0.75 | Name their gift |
| above 0.75 | Name their gift and share their readings |

At starting rapport (0.425) on Day 1, with no pressure, before gift terms:

| Privacy | Openness | Tier |
| --- | --- | --- |
| Low (0.2) | about 0.59 | names the gift |
| Mid (0.5) | about 0.29 | a hint |
| High (0.8) | about −0.01 | refuses |

A Day-1 Seer at middling Privacy drops below zero and refuses. By Day 3, with +0.1
rapport and most of the gift penalty gone, the same Seer is around 0.5 to 0.6 and names
the gift.

Good NPCs never fall back to a lower tier once they've told you something. If rapport
drops afterwards, they withhold *new* readings and say so. A careful Clerk with a pair naming a valuable protective or recurring gift is slower to tell the town and more likely to speak to both names first, until the living pair know, the gift is claimed or four or fewer live. Evil's bluff follows the same timing (#1692). The role-specific reveal schedule is now built (#1751, [reveal timing](docs/design/reveal_timing.md)). Public claims use the gift's usual day, whether its first result is ready and whether a key reading hurries it out; Insight, Composure, Privacy and pressure shape early claims. Seven-person games bring the later dates forward without preceding the first possible result. When Day 1 is quiet with fewer than three claims, eligible gifts are urged out; gifts still unable to read or meant to hide are exempt, and the new Dowser needs a yes. A Veteran who survives an attack tells at the next meeting despite a private-first promise, unless silenced (#1789). The growing private-confiding need is satisfied by naming the gift to anyone, including the player (not a hint); when asked outright, it can reach the claim tier but cannot unlock readings. Important readers may ask for secrecy, while spent ones don't. The bluffed role follows the same timing.

A held Gainsayer Burden fact or Rumormonger reading normally comes out around Day 3 (Day 2 in a small town), or earlier if it supports or contradicts something the town has heard. Any Burden claim or Rumormonger reading is relevant for the Gainsayer; for a Rumormonger, Burden claims or exclusions and the specific implications of the named Burden (a compromising reading, outing, nomination or disputed result) count. A relayed dead reading counts once public, not when known only privately. A holder who already spoke can speak again when it becomes relevant. Bluffers follow suit (#1788). Detailed conditions are in [reveal timing](docs/design/reveal_timing.md). The Coroner's planned tactical lie remains unbuilt.

### Fear and protection

Some refusals come out as fear ("If I say what I am, I'll be dead by morning"), likelier as
deaths mount and for the skittish, at the same odds for evil hiding behind a bluff, so it
isn't a tell. A fearful NPC who trusts you at least 0.45 may instead ask for your ward or a
Lookout on someone they suspect in exchange for their gift. Once you've kept a promise to watch over
them, their fear is halved.

### Questions, fatigue and pressing

- A conversation has **3 questions**. Past 3 questions in a day, each extra one costs
  rapport (section 3). Repeated refusals within one conversation are free.
- **Pressing** with a card raises their pressure (by the card's weight in their own view,
  at least 0.3), costs a little rapport, and may show nerves: about 60% × (1 − Composure) ×
  strength if they're hiding something, 20% otherwise. Nerves are a hint, not a tell.
- A card about **their own night** makes them account for that night; a card about
  **their gift** re-runs the disclosure decision (a true Clerk reading naming them opens
  them up); a **rival's claim** of their gift makes them restate it and turn on the rival.

### When an NPC asks you a question

From day 2, NPCs can ask back in private. An answer about a person can nudge the
asker's **acting suspicion** after the squash, scaled by their credibility in you.
The push fades with age and doesn't overturn settled proof or change the judge's
evidence deduction. Agreement or disagreement can affect rapport; claim-like answers
also go on your credibility record, judged against what the listener believed before
the nudge. A vote promise is checked at the relevant ballot, and a shown Lookout card
runs through the usual evidence presentation path instead of becoming a mere assertion.
If the Demon asks whom you are sure is good, it can spare the person you name that
night. Both alignments can ask. See [NPC questions](docs/design/npc_questions.md).

The two stocktaking questions have different effects. Calling a hanged person evil or
innocent can nudge the asker's acting suspicion of that person and put the stance on
your credibility record. Giving a count moves rapport only, based on how close it is
to the asker's own range; it doesn't name anyone. Saying you're unsure takes no side.

A recent named suspicion, clear or verdict on a hanging can travel as weaker,
attributed hearsay without replacing a direct answer. A villager may cite your
word at the meeting if they lack a reason of their own. Evil passes on only
misleading stances. Contradicting an earlier answer, or nominating or voting to hang
someone you vouched for, can cost rapport and leave a grievance.

An answer that names someone can also draw out something the asker already holds.
Openness still gates disclosure, a reading requires an already disclosed gift, and
the asker doesn't repeat evidence you or the town already have. Evil can share
something misleading it already holds, not invent evidence in response.

### Night accounts

Asked where they were at night:
- An NPC with a known walking gift names its duty (the watch kept, the door guarded, the
  hearth visited). Evil bluffing a walking gift does the same from its bluff. A real Medium
  names the hearth only for a night when there was a dead person's hearth to visit.
- A good NPC hiding a night-walking gift leans toward declining over lying
  (`HIDDEN_GIFT_DECLINE_BIAS` -0.4: about a 17% lie at neutral Confidence and Privacy).
- A good Unrequited out on its visit, the only secret that takes a good soul out
  (Michael, Dec 21: night secrets abandoned for strictly mechanical solutions), either confesses, lies or stonewalls. Confessing gets likelier
  with rapport (around 0.6 and up), pressure and low Privacy; Confidence decides lying
  boldly versus stonewalling. The Unrequited can admit the visit and name the beloved.
- A rattled NPC who claims home may let slip what they saw elsewhere (more likely at low
  Composure and high pressure): a catchable contradiction.
- Direct questions about who they saw at night get an answer 95% of the time.
- Caught out by a sighting, a good walker owns the earlier "home" story ("So yes: I was
  out…"). Evil can bluff an Unrequited visit. An admitted outing cannot later be called a
  false sighting; a disclosed routine walking gift or Unrequited visit covers all its
  applicable nights, but a one-time walk covers only the applicable night. Denials name
  the night. Voluntarily revealing a walking gift with a report for the same night, no earlier than the home claim, also softens the contradiction (`OWNED_UP_ALIBI_OUT`), between an unexcused lie and owning up under confrontation. The strongest applicable form counts once; a bare claim or other night's report doesn't help, and an evil bluffer can get the same allowance (#1577). The old Sleepwalker excuse is retired (#1307).
- An empty Lookout can challenge a stated walking-gift outing on the person's home
  block for that night. It opens a press; it doesn't prove the speaker stayed home.
  A challenged home account is acknowledged or stood by instead
  of recited as new, and a confession about the same secret on another night
  keeps its own date.
- A neighbour who noticed someone stay in can answer their claimed walk publicly or when
  asked about them in private. This is ordinary testimony with a card, not a speech-only
  defence. The same line can be invented by evil from day 3, at most once per game, only
  from a plausible same-block witness with no public sighting of the target out, no real
  witness available. The target must be good; a night when only the Demon was hidden no longer rules this lie out (#1660). The judge allows that the neighbour selected
  this lie because of the claimed outing; suspicion is shared rather than automatically
  convicting the walker or clearing the witness. This applies when the outing was actually
  told before or at that meeting, not to a bare claim of a walking gift (#1437, #1442, #1465).

### Opinions and gossip about others

Asked their opinion of someone, everyone answers: there's no hard Discretion cutoff on a
direct question any more. How much they add (haunts, recent sightings, second-hand gift
talk) scales with indiscretion (the reverse of Discretion) and rapport. Daytime memory is short for the dull (about 2 people
remembered plus up to 4 more with Insight). A successful relationship disclosure
names one tie, not a list; another question can uncover a different tie.

---

## 8. Going public at the meeting

### Testimony

Testimony streams speaker by speaker. Each NPC decides whether to **claim** their gift
publicly (openness, the day, pressure, gift kind, strongly up with four or fewer alive);
going public shares every reading they hadn't shared.

**Accusations** climb tiers: silent → generic ("I don't trust X") → **hint** ("I have a
reason, but I'm not ready to share it") → **reveal** (claim the gift and give the reading).
Accusing at all depends on how far their suspicion of X sits above 0.6, Confidence, and
pressure (an accused NPC may deflect). Hint versus reveal weighs the reading's strength
and their suspicion against a **reveal cost**: Privacy, fear, gifts that hide from the
Demon or keep paying off, falling about 0.12 a day and sharply with four or fewer alive.
Evil with nothing citable hints 30% of the time, so a hint isn't proof of good.

**Reactive testimony:** when a statement names someone, claims their gift, or touches a
clearing reading they hold, that person gets +0.35 openness and moves up the queue, once
per meeting each. **Fading into the crowd:** once several substantive turns have been
taken, private NPCs (Privacy above 0.45) are less inclined to add their own.

When a dead villager's reading is passed on in the late relay, a living villager who
heard a different reading for the same gift and night can publicly answer, unless
silenced. Evil can answer a true relay that hurts it with a fabricated version the
dead could have told it. Each listener keeps its firsthand or previously held version;
otherwise it takes the more trusted teller's version, or neither on a tie. The two
versions never count twice, and third parties don't automatically distrust either
speaker. Good and evil answers use the same public wording and cards (#1234).

### Taking stock of a hanging

Good villagers read each execution through their own **acting suspicion**, from near
certain innocent through unsure to near certain evil. Their lower estimate counts those
they lean evil on or are sure about; the upper estimate also counts the unsure. The
range is bounded by the public evil count minus one while the game is still going.
Proved good stays clear. Evil can blend with the town's public view, call a hanged
innocent evil to lull the town, or call a hanged teammate innocent to sow doubt. Its
first spoken verdict holds across days unless the town's view crosses to the other
side after new testimony (#1248).

After yesterday's hanging, from the second execution on, a seeded daily draw can
open a separate stocktaking beat after testimony. It plays at most once per case
and a day without eligible speakers doesn't use it up. NPC listeners warm to speakers whose view they
share. Your public stance goes on the credibility record, and each listener's rapport
responds to their own view, not to whether you secretly got it right. Unlike the
private answer about a person, this public response doesn't directly nudge acting
suspicion or spend your case presentation.

### Defences

A nominee answers the case against them with one or two moves: reveal a walking gift to
explain a sighting, confess a Burden or explain an Unrequited visit, or against a
reading, "red herring", "it's the other one in the pair", "they're lying" (if confident)
or "they were misled". Reveals, confessions and challenges enter listeners' ledgers as
claims and challenges the model weighs; pleas are just speech and barely move anyone. A defence only answers an accuser's specific known night sighting (night and place), not all that accuser's private observations (#1600).
A cap keeps a single reveal or confession from undoing a strong case on its own. **Block safety:** when
someone else is already firmly on the block, a nominee is less likely to burn a secret or
reveal a gift to save themselves (they don't need to). A nominee may say they are being
framed, without naming a suspect, if they suspect the nominator is evil or have caught
the main evidence as a lie. Evil's cover treats a sighting it denied as a lie even if that sighting was actually true, consistent with its professed home account (#1608). Good and evil cover use the same rule; not against a player
nomination (#1316). A villager denying a townsperson's sighting may blame a Changeling
in public, unless they know it was already dead; the excuse never rebuts the player's
Lookout and does not create a new piece of evidence (#1322). A separate claim of seeing
one's own face is weighed as evidence (section 12). Evil is warier of both Changeling excuses with a Monitor on the script and still more if a credible Monitor has claimed, unless that Monitor is its own bluff or couldn't have read that night. The seeded caution can increase as a claim appears but a told story stands (#1681). A credible Confessor's public account rules out claiming the summons when it names someone else, or a different place if unnamed; two credible competing claims must both rule it out, and evil also uses known teammate bluffs (#1715). A reading naming the nominee as evil
can always be pressed at the podium, even when nothing remains to disclose. A confessed
Mark counts; other denials, mistaken-gift explanations and pointing to someone else in the
pair/group are speech only, though accusing the reader of lying costs their trust (#1362).
Bystanders can endorse a reason another person already told the town if they believe it;
this is another voice applying pressure, not a duplicate receipt (#1372). Every night sighting told to the meeting is now a receipt for its listeners, including in nominations, defences, supporters, last words and declarations. The same telling is not counted twice in a meeting, and relays remain relays (#1579). A Burden claim evil knows came from a proven-good person, even if heard in private, rules out a new bluff of that kind. Once such claims account for every Burden in play, evil cannot start another Burden bluff. It stands by an existing bluff; an unproven claimant may still be contested where the normal rules allow (#1710). Burdens told publicly in testimony, Ill-Omened warnings and a love given up now enter everyone's held evidence, including evil's cover. Repeats, including a defence repeating a confession from testimony or the reverse, add no extra claim unless the beloved or relevant night differs; giving up a love is news even to someone who knew about it (#1633). An Unrequited giving up a love is always weighed as freely told, even after an adverse reading or sighting; earlier tellings of that love stop counting as excuses, though surrounding evidence may still implicate the speaker (#1625). Ordinary Unrequited claims following a sighting have a reduced excuse penalty (#1636). Pressure at the podium about a secret errand now weighs Privacy once, like a gift outing, without changing private questions (#1623).

---

### The demon-type declaration

On a script with both the walking Demon and the Hexer, you may tell the town which it
faces (`declare walker` / `declare hexer`, once a day). NPCs don't judge it: they read the
evidence as if it were true (section 4). The first call is free; each change costs 0.1
credibility with everyone. A script with one kind starts declared.

## 9. Nominations and votes: turning suspicion into a decision

Even acting suspicion is not a vote. Other influences enter the decision score:

- **Crowd pressure:** each accuser at the meetings adds pressure toward their target,
  weighted by how much the listener trusts them (0.09 for the first voice, about half that
  for each further one, ×1.15 for a hinted accusation), fading to 60% a day, capped at
  0.22. It never touches belief.
- **Execution priority:** from the same posteriors as suspicion, how far each person
  stands above the NPC's average, plus a bonus of 0.10 for their top two suspects (if they
  stand at least 0.12 above average). It enters at weight 0.22. This lets a credible lead
  make someone actionable without inflating belief.
- **Private resentment:** a mourning friend of someone hanged resents the nominator and
  the yes-voters, which colours later nominations and votes. It fades nightly and clears if
  the hanged friend is later shown evil.

### Nominating

A good NPC nominates the top candidate whose action score clears a bar:

> bar = max(0.32, 0.57 − 0.05 × day) − 0.2 × (Confidence − 0.5) × 2 − 0.5 × paranoia

So Day 1 needs about 0.52 from a middling NPC, Day 3 about 0.42, Day 5 the base floor of 0.32,
lower still for the confident and as deaths mount. After a failed vote, renominating the
same person the next day is harder (more so for the same nominator), easing late in the
game. A Seer who read someone as not the Demon can still nominate them as a possible
Minion without an extra role-specific reluctance; its ordinary suspicion already reflects
the reading (#1291). Evil no longer tries a rescue nomination solely for a teammate Minion when at least four in five voters are set on hanging them. The Demon remains worth attempting to save even then; a Minion can rescue itself, and nominations justified by cover beliefs remain possible. Nobody who has nominated someone says they'd rather hang another at the same meeting (#1659). Evil which accused one of its own bluffed pair cannot nominate the other at that meeting, even to save a teammate; later days can differ (#1717).

### Voting

Each voter adds up:
- action suspicion of the nominee (suspicion + crowd pressure + execution priority);
- your stance, scaled by their **credibility** in you: voting yes adds 0.18 × credibility −
  0.04; accusing adds 0.15 × credibility; defending subtracts 0.25 × credibility;
- −0.15 if they suspect the nominator heavily (0.7 or more);
- a spare preference you talked them into;
- −0.4 if someone they suspect at least as much is already on the block;
- role reluctance (a Martyr hesitates to hang their chosen).

They vote yes if the total reaches their **need**:

> need = 0.45 − 0.12 × (Confidence − 0.5) × 2 + 0.1 (on Day 1) − 0.2 × paranoia − 0.02 × deaths

| Voter | Day 1, no deaths | Day 4, 3 deaths (mid Composure) |
| --- | --- | --- |
| Low Confidence | 0.62 | 0.43 |
| Mid Confidence | 0.55 | 0.36 |
| High Confidence | 0.48 | 0.29 |

A nominator always backs their own nomination (unless they'd rather keep someone else on
the block). The nominee needs half the voters, rounded up, you included. A close yes
can be voiced with a hedge; that is an uncertain yes, not an abstention or a
different threshold. Before the player votes, sure yes voters may raise their hands early;
evil can do so only when its cover and its real vote are both sure yes regardless of the
player's vote. Near-threshold voters can visibly waver during the clockwise count; a hand
may come down if the actual vote is no. This is presentation of vote intention, not a new
vote or an alteration to the thresholds (#1390, #1396). Tactical voting is a separate shipped rule (#1810): a voter who would vote yes but prefers a suspect still eligible for nomination can withdraw a surplus vote, after counting votes cast and later raised hands. Insight sets the required suspicion gap. If short they vote yes; if someone else withdraws and leaves it short, they restore a dropped hand. Nominator, scripted tutorial votes, and evil saving its own are exempt as appropriate. Dropping out names an alternate suspect only if previously accused publicly (and is then a fresh accusation); it earns no no-vote trust. Counterfactual influence accounting restores tactical votes where needed and does not credit the player for a mere dropped hand. No peer pressure from the running count. See [voting](docs/design/voting.md).

**Revenant fear is a cost, not a veto.** A good mind that takes someone for a
Revenant subtracts 0.30 when weighing the nomination or vote while the curse is feared.
A strong enough case can overcome it; otherwise the NPC may say that fear stopped them
and, when nominating, consider the next candidate. This fear does not apply at four or
fewer alive, when a totem was burned that day, or when the mind takes them for the Demon.
A voter need not privately know the true role: a role-in-group reading can prompt the
fear. Evil may instead want a curse-ready teammate hanged.

A case can land without flipping a vote. Watch the pre/post suspicion movement separately
from the vote margin: the same shift matters more to someone already close. The agency
change creates room for players to make a difference; it does not make the badge or a
favorable reply a vote guarantee.

---

## 10. Information that travels without you

### Who talks to whom

Each phase some idle NPCs pair off. A pair's weight is about (their mutual trust − 0.3) ×
2, plus a **news bonus** (+0.6 for evil with fresh intel for a teammate, +0.5 for a good
NPC with news for a friend they trust above 0.6), plus a nudge for gifts that seek
conversation (the Psychologist), capped at 2. The silenced barely pair at all. Some pairs
form before you pick where to go (visible from anywhere), others after you act (seen only
from their block, at 0.4 of the weight). Everyone has at most one NPC conversation a day.
When you ask who someone spoke with, villagers don't relay a conversation the town
view already showed you; NPC-to-NPC gossip still carries it (#1191).

### What gets passed on

A working Psychologist needs at least two eligible direct statements that day to read at all, even if both are true; a broken or bluffing gift has the same minimum. In a working pair, an active Storyteller chooses what goes beside a false statement: ordinarily a checkable truth; leaning evil an uncorroborated truth from a different speaker of similar suspicion, where available, with fallback to another statement (#1730). The Workshop's default pair answer is "At least one"; both may be false (#1765). See [role notes](docs/roles/psychologist.md).

Each partner passes up to three items (the second needs a bond of 0.5, the third 0.65), each
chosen by how newsworthy it is and how willing they are: an
unshared reading (more open with friends), a confided secret (only to close friends), an
opinion (if their suspicion is 0.5+, scaled by indiscretion and Confidence), a case you made, a
night sighting (scaled by indiscretion, more for one near a murder scene), hearsay. Readings and
sightings become receipts in the listener's ledger, credited to who told whom. Nothing is
echoed back to the person who told it.

**Gift talk between friends:** an NPC may hint at their gift's family to a friend (bond
0.45+) or claim it outright (0.58+, or 0.5+ under pressure), even with no readings yet.
Good NPCs with an untold gift count as having news on Days 1–2. Evil does the same with its
bluff. Gift talk isn't relayed further, and an evil listener notes the speaker as a
target.

**Gossip and the teller:** passing on gossip the listener believes builds +0.02 trust in
the teller; running down someone the listener trusts (0.65+) costs 0.02.

**Meetings move trust too:** a surviving nominee loses 0.1 trust in each yes voter and
gains 0.03 in each no voter; the target of a public accusation loses 0.1 trust in the
accuser.

### The tavern

In the evening the tavern's conversations finish, and listening there gives you 3–5
anonymised items from the day's shares, backfilled with haunts and public bonds you
haven't learned. They arrive as rumour cards: a lead, not evidence. Evil's lies passed around in private can naturally seed this gossip; there is no separate fake tavern rumour action (#1750 removed obsolete unused code).

### Approaches

At the start of some phases (40% chance) an NPC may come to you: with news (if they trust
you 0.5+), a busybody with gossip (Discretion 0.4 or less), a fearful NPC wanting protection, or evil
with a frame or a probe. Accepting costs the phase. Someone you've just talked with
doesn't approach you the next phase. Gossip already heard from any source (including thrown-away cards) isn't a new approach, though an additional named witness may be. If gossip goes stale after the offer, they tell a new true day sighting, trait or haunt they know, or simply greet you (#1750).

---

## 11. Evil

**Protective-gift bluffs.** Evil's Martyr can declare only from its own bluff pool (or a turned Martyr's own gift). A thinking bluffer plans to offer for a frame, or for another good nominee after a close vote, and is cautious while a claimed Gravedigger lives. It votes no if it means to offer, and abandons that offer when it knows it was sighted out at night. A careless liar may offer anyway. The town judges the failed offer; it does not prove the nominee evil (#1763, #1774; [role notes](docs/roles/martyr.md)). Evil treats a Sexton's bell as holding when it hears the toll, publicly or through a private confidence, whether or not the gift really worked; it then plans neither Scion succession nor a beneficial Revenant hanging. A clever Sexton saves the bell for a likely hanging of someone it suspects where Revenant or Scion could matter, or for a trusted reader on a night when Poisoner could matter. Dull ones ring as before; the judge's expectation of an unclaimed toll reflects this. Evil's fake toll explains a known outing or, for a sharp liar after the first night, backs a poisoned reader, and never contradicts a public home account. Once told to anyone, the toll's date stands; a turned Sexton keeps the real toll (#1781). While the bell holds, with a relevant likely hanging, real and bluffing Sextons can confide in one highly trusted friend (never an evil teammate), or the player if asked and trusted. Afterwards the toll, working or broken, can be shared normally and asked about as a card (#1809; [role notes](docs/roles/sexton.md)).

### Two minds

Each evil NPC runs a **shadow good self**: a full good mind whose gift is its bluff, fed
everything that NPC really heard. Its public behaviour (replies, opinions, nominations,
votes) follows the shadow, so evil sounds like a reasonable townsperson. It breaks cover
only when

> stakes − deviation × exposure > caution

- **Stakes:** mostly a teammate's value (Demon 2, minion 1; while a Scion could take over,
  the Scion 1.45 and the Demon 1.1) × how much danger they're in or how pivotal the vote
  is, or the value of pushing a good nominee (more for the scapegoat). In a landslide
  against a teammate, a non-pivotal "no" has little stake, so evil keeps cover.
- **Exposure:** public talk about them, your known suspicion of them (+0.3), their
  pressure, being on the block (+0.2).
- **Caution:** the Demon starts at 0.8 and loses 0.03 a day (floor 0.45); minions start at
  0.7 and lose 0.08 a day after Day 2 (floor 0.25). Late in the game minions throw caution
  away.

Without a Scion to fall back on, a Demon on the block backs any live counter-nomination:
survival beats cover. At a meeting an evil soul also remembers its last spoken stance
on each person: having defended them it won't speak against, nominate, or vote to hang
unless needed to save its Demon on the block; having accused them it won't defend them.
A case can change its mind and it then uses the revised stance (#1268). Evil weighs how strange a no would look and whether a teammate is already doomed before saving them or rejecting a case. Public player cases evil heard count as town pressure through their effect on its cover suspicion of teammates; resulting accusations replace rather than stack with that case pressure, which fades, is removed on withdrawal and updates on revision. Private-only cases do not count as town talk. A doomed Minion is less worth saving; a Demon with no Scion fallback still gets protected (#1802). Good and evil alike suppress supporting or opposing testimony that contradicts their current intended ballot, rather than changing the ballot to fit the words; subsequent evidence may still move them. Evil checks its actual planned vote, not only its cover (#1576).

### The scapegoat and the frame

Evil picks a scapegoat at setup (people the Demon knows walk at night, people it distrusts,
public Warden or Veteran claimants) and re-picks each morning from Day 2 on momentum
(public heat plus its good selves' suspicion), fit (fake readings and sightings already
naming them), dead ends (public clears) and a cost for switching. Evil distinguishes the
Minion scapegoat from the Demon frame when choosing whom to keep alive; a surviving strong
claimant may be especially useful as the Demon frame. Evil rides the town's own mistakes,
so misdirecting the town can matter. Evil may let up once enough distinct townsfolk have
accused a frame in public since yesterday, counting its own teammates too. The Demon
must notice; evil then favours another believable person or stays quiet, but can still vote to hang those it has framed (#1359). When choosing that alternate, public defences and clearing readings, including player cases and dead relays, can rule out the other frame; evil instead picks a good suspect the town already talks against, or stays quiet. A not-Demon clear doesn't bar a Minion frame (#1816). This brake does not apply to its curse-ready Revenant.

While its Revenant's hidden totem is ready to curse, evil can substitute that
teammate for the Minion frame, press the case without the normal frame brakes and
vote to hang them. The Revenant doesn't push itself; the team still has a separate
Demon frame and keeps the innocent Minion frame in reserve. Some lies that name a
specific role, and some replies that cannot name teammates, still use the innocent.
Scripted cases do not make this substitution.

One evil NPC a day may act as a **planter**, whispering to a gossip-prone NPC who trusts
them (at most 2 direct plants a day). Fake sightings are cached, not rerolled, so evil's
story stays consistent. A sighting at the kill that someone could tell comes before one of the
scapegoat leaving home (Dec 10). Evil favors a teammate who lives on the murder block
for a kill-site story. A frame's public denial pauses new plants and fresh on-demand
fabrications against them the next day; it doesn't erase stories already told (#1226).

Evil also makes up sightings when asked, half the time. For the first two nights they can be
anywhere the liar could have been: being out at all looks bad while the town still hunts Minions.
From the morning after the third night evil invents one only at the kill or on the scapegoat's own
block (`LOOSE_FRAME_NIGHTS`), since anywhere else says the scapegoat wasn't the killer. A night
with no kill rules nowhere out. A story already made up stands. Before telling an invented sighting in any setting, evil weighs whether the town would believe it, the named witness's vote share, and whether it repeats a nearly caught teammate's story. A cornered liar may risk it and a careless one may forget to check. The planter is chosen from plausible speakers. A sighting already told to the player is repeated if asked, not silently changed; a withheld sighting cannot support a nomination. Night Watch bluff reports are exempt (#1706). The ordinary private conversation also checks that an invented sighting fits the liar's account of staying home, in both directions (#1710).

A Minion at home may invent a window sighting backing the Demon's public walking
story on that block, unless the block is where the kill happened or the Minion's
own story makes the sighting implausible, and never backs a walk the Demon has denied
(#1353). It uses its one sighting for the night;
a firsthand witness can contradict it (#1246). Evil's Night Watch bluffs split
between the frame's home and the kill block, with exceptions for a player-requested
watch, a quiet night, scripted cases, cleared frames and the denial cooldown (#1254).

### Bluffs

The Storyteller's initial bluff list normally includes separate walking and ongoing-information gifts, leaning toward a first-night gift as well. If the pool cannot cover both, it deals the nearest set (#1486). A real Night Watch no longer puts evil off the Lamplighter, since it names one person and can't show the count wrong (Michael, Dec 28). For a true Rumormonger reading, the Storyteller chooses the second person after the ordinary random draw of their side. Leaning evil, it favours an evil that could exploit the named Burden or a good person it isn't framing; the opposite when leaning good. The chance that the second person is evil is unchanged. Being publicly named in a rumour of that Burden removes the normal deterrent to bluffing it (#1570). The Storyteller also chooses broken rumours: an evil lean favours two unburdened good souls named Delusional (or another actual Burden if Delusional isn't on the script). Evil's Rumormonger names the real Ill-Omened next to a teammate unless the holder is its Demon frame; it never puts that real Burden on someone else. A teammate named in the evil rumour is more likely to claim that Burden when needing an excuse; being named doesn't prompt an unsolicited confession (#1624). A working Chronicler's trio still contains a real Burden holder, but the Storyteller leans the pair beside them: evil favours a Minion with a possible Burden bluff and a suspected ordinary soul, good favours the reverse (#1632).

Every information gift has its own bluff rule built around the scapegoat and the team. A
fake Seer never clears the scapegoat and frames every night once five or fewer remain; a
lone evil Seer never puts itself in its own pair. A fake Medium relays something useful to
evil about half the time after its first frame. A Minion's Confessor bluff sometimes vouches
for trusted good instead of its Demon or a teammate; it keeps to its own made-up summon
when answering someone else's excuse (#1389, #1394). A fake Archivist usually names a Minion on the script that is absent. The Revenant is avoided to prevent protecting the frame, but can be named about one time in ten when another Minion is in play; that keeps the answer from proving the speaker honest. The invented dead Archivist rule avoids naming it when evil wants its Revenant hanged. A sharp liar may revise an untold reading to avoid the Minion a Gainsayer excluded (#1567, #1575). A broken honest Archivist sometimes names a pair containing an actual evil who is not the named Minion, unless the Storyteller leans evil; knowing the gift failed doesn't clear both people (#1580). An honest Registrar prioritizes checking known listed-role claimants (private as well as public); a bluffing Registrar asked to check a framed public claimant of a listed gift says no, rather than reinforcing their claim (#1499). A false Chronicler trio, including one invented for a dead reader by a Medium, aims to name evil's Minion frame and not its Demon frame; sharp liars include a public Burden claimant or the known Ill-Omened where possible (#1630). A bluffing Monitor accounts for publicly claimed walking gifts that would pass its block, including a teammate's agreed bluff even before claiming it if the two have talked. It does not cover the frame, and a pair who haven't talked can still clash. Otherwise it may report nobody passed or name an absent Minion that fits the night (#1728). An evil Gravedigger naming a Minion favours one still tied to that person by a standing reading; a guessed good gift is unclaimed (#1643). A broken Gravedigger reading of a hanged innocent uses a Minion tied to them by an extant public reading, or a plausible concealed good gift: a valuable unclaimed gift for low-value or absent claims, Veteran for a valuable claim; fallback Minion if no useful good role fits (#1666). A broken Monitor backs an evil walk's claimed/planned gift, names an absent plausible Minion or contradicts a real good walker; it never names Monitor or the actual role of a passer. A working Monitor prioritizes a homebound role when several walkers on the chosen side are available; the deal strongly disfavors seating a walking Demon on its block (#1668). A broken Gravedigger or Marked misreading may name the Demon only on a script with a Scion and enough people alive before the execution for a rise (#1657). A broken Medium's fabricated sighting prefers a suspected good person who actually stayed home and has not claimed a walking gift; a working Medium's hearth and message are chosen by the Storyteller for what is most useful (or a misleading truth under an evil lean), excluding what the dead already made public. If nothing more useful remains, it can learn a good victim's hidden gift or known Burden, then that they were home on their last night, once, if true. Evil can bluff such hidden facts while keeping its stories consistent with earlier invented readings, planned team claims, unique gifts and the case's Burden count; it cannot invent knowledge of Delusional (#1737). Evil's bluff still chooses the latest victim (#1682). A real Medium excludes a matching reading already relayed to town (not an invented alternative), as well as the source's gift already named in that relay, and tells when the original reading was made (#1826). Evil's Psychologist prioritizes a lost teammate's lie (not the Demon or Scion), then its frame beside a believable statement; otherwise a none-false report only if no teammate lie was heard, or a pair of good people's statements, favoring ones harmful to evil. It can fall silent if there are not two appropriate good statements after hearing a teammate lie (#1747). A fake Magistrate generally says two teammates share alignment, except to distinguish one already nearly caught; two innocent subjects with no frame are split if one is already suspected, otherwise matched. A sharp evil villager defers the day's first nomination against an innocent when a known good Magistrate may read it, unless saving a teammate (#1722).

Records only matter to those who heard them: a heard Town Hall exclusivity record beside a claimed gift can persuade evil to change an untold planned bluff, depending on how trusted the claimant is. Fabricated readings and Coroner lists cannot name the excluded role; the player's unshared record is not known to evil. A private gift already claimed to an NPC cannot be switched simply because a public rival claims it when good lies are off (#1816).

A made-up reading is judged against what's public twice: when it's made, and again just before
it's first told if a death, a hanging or another reading has come out since. A liar notices a
lie that would turn the town on its own side 30% of the time at the lowest Insight and 90% at
the highest, and the roll is made once for each lie that turns bad, not each time the record
moves: whoever misses it tells it, and whoever notices doesn't volunteer that one later. Asked for it,
a liar still answers by the usual disclosure rules, and half the time adds that its gift may have
been turned. An evil bluffer keeps that doubt quiet if a teammate walked to its
home block on a night of a reading it hasn't disowned; evil doesn't need to know
who saw the walk.

If a fresh fake Seer, Dowser, Archivist or Magistrate reading would barely help
the frame, evil may give a reading of that gift it knows is true. It chooses a
safe one that helps the town least, doesn't point straight at a teammate and
doesn't clear someone implicated by the earlier story. The reveal still identifies
it as a bluffed reading and can explain why its content was true. Evil keeps the lie
when swapping it for truth would leave a teammate even 2 points more suspected
(`LIE_GAINS_LITTLE`; #1248).

In testimony, evil can borrow a reason already known to the town when it has no team
lie to cite. If it still has nothing behind an accusation or hint, it may keep
quiet rather than repeat a bare line. This brake doesn't suppress agreement with an
accusation already made at that meeting. In private opinions evil can also hint that it has reasons it won't share, when its bluff produces readings. It keeps a stable answer and an untold reading it hints at becomes its story; this prevents the hint from identifying good (#1596).

A fake Lamplighter builds its count from public walking-gift and Unrequited claims
among living good villagers, teammates' walking bluffs, and the Demon when it
walks or has a walking bluff. It leaves its supposed Lamplighter self out, but a Demon bluffer counts the killer it would have met on that night, so it doesn't give away an empty street (#1561). Teammates secretly walking are already absent from the public-claim baseline and are not subtracted again (#1608). It keeps the same small offset
while the reason for it holds. Going one low now requires a frame who publicly claims a walking gift or Unrequited; otherwise it prefers a high count when useful (#1631). Without an evil count to borrow, the Storyteller also
uses that baseline to pick a plausible wrong count for a broken Lamplighter (#1198).

Evil can relay an invented reading from an unclaimed dead good soul it really spoke
with. If it knew their private gift claim, it can invent a reading in that same gift for
a night evil hasn't heard of. Otherwise it chooses a plausible unclaimed gift, avoiding other gifts
known to be held by living good (including private claims) as well as public claims and
evil bluffs. The ordinary invention must have been available by the last talk (#1425, #1461). A listener who got a conflicting reading
for the same gift and night straight from the deceased keeps their own version and
trusts the teller less (#1209). Made-up messages from the dead (evil relay, evil Medium or broken Medium) must now be possible for that soul to have learned while alive: the gift's timing, named death or hanging, and the person's location must fit. If no false reading fits, another kind of message is used (#1550).

Evil's public estimate of the town recognizes a fired Revenant curse as proof of the
executed soul's evil alignment, just as good villagers do (#1261).

Before publicly committing to a stay-at-home bluff after being caught walking, evil may switch to a plausible walking gift as its Insight allows. Any outing excuse must actually fit the night claimed (#1790). It also considers whether it knows the town has heard evidence against a Changeling or Confessor excuse or a Burden claim; a sharp liar avoids the clash, while a dull one may still be caught (#1540, #1564). A publicly heard Rumormonger reading of another Burden also weighs against a new conflicting claim, by the Rumormonger's credibility and the liar's Insight (#1769). Player-exclusive knowledge never supplies evil's confirmation of a dead or hanged person's gift, or stops a Minion backing a Demon who only gave the player a different account. A vouch that someone confided early requires a real private disclosure before the town heard it, not a public claim or relay (#1769).

**Taking a claim back** works for evil and good, only behind the hidden, off-by-default
Good townsfolk may lie switch. Each NPC can withdraw once per case. Evil never does it while
nominated or on the block; someone good may, to tell the truth before a vote or a hanging. On hearing a withdrawal the listener stops using the
original gift claim and every reading told under it, including relayed readings. The
cards remain visible; the new claim counts afresh, and a listener who has not heard the
withdrawal keeps the old account. The liar loses trust from good listeners who heard
it, twice as much from those who acted on the lie. Separately, suspicion rises more if
an old reading pointed at or cleared someone or the new gift explains an outing; the
liar is not automatically certain evil. A modest lie taken back now costs less suspicion; a reading which pointed at nobody and only cleared people the listener already believed good (at most 15% chance evil on first hearing) also counts as modest for that listener. Harmful lies still cost the full amount; the neutral board has no listener's prior to consult (#1686). Good tactical lying is not yet in player-facing games
(#1449, #1452, #1468).

**Safety lies** (same switch). Pressed before the town, someone good whose gift the Demon wants may
claim the Martyr, Sexton or Veteran instead. If they'd have held back, their confidence is the
chance. If they were about to name the gift, it's their confidence times `SAFETY_LIE_INSTEAD`,
which sets how common the lie is: at 1.0, a lie in about 1 game in 5. Raising it makes a modest
claim, and a changed one, say less about evil. In 100 games 21 of 28 false claims of
the three gifts came from good people, and 16 of 35 changed claims. They don't volunteer the lie or pick a gift already known to be claimed, and it must explain known outings. They can tell a trusted player the truth privately, while a previously confided friend keeps the secret. They withdraw publicly when the real gift is needed or they're in danger of hanging. This is implemented but still off in ordinary games (#1512). Clerk, Rumormonger, Surveyor, Magistrate and Psychologist safety bluffs and harmless made-up reports are built but behind a separate off switch. A gift with readings is eligible only when it attracts less kill priority than the true gift. The fake Magistrate says same only for pairs it trusts; the fake Psychologist only says nothing was false when it heard enough statements and trusts the speakers, otherwise withholds (#1686, #1808, #1814). The teller doesn't believe or argue from that fabrication. With good lies on, the judge allows one plausible good liar instead of rejecting a world simply because a modest claim is false; false claims of Martyr/Sexton/Veteran are four times likelier from evil, and the optional gifts with readings currently use ten times and a 5% reading doubt (Magistrate/Psychologist figures provisional). A claimant who persists through a meeting they could answer a rival loses the good-lie explanation; the dead and silenced aren't held to it (#1800). A listener told a different claim in private keeps using it but gains suspicion, modest for plausible hiding and larger otherwise; public correction to that gift removes the extra suspicion (#1815).

### The night

Poison now lands before the Augur's reading and the Demon's choice on every script.
The Augur reads the first free part of that day spent out in town, including evening;
a hanged or newly turned Augur learns nothing. Poison landing that night can break the
reading, and only a Hot prompts the group defence (#1404, #1436).

**The kill** scores each candidate: +3 for a public info claim (0 once a first-night gift is spent),
public hostility, sightings of evil, +0.7 for living alone, +1.5 from temperament
(vengeful toward the distrusted, cunning toward the scapegoat's block, hungry at random),
a penalty to keep the Demon frame alive while more than four live (half as large for the
Minion scapegoat), −1.5 for someone spared by Clemency, −10 after a failed attempt on them, −0.8 for a likely warded door, and a penalty for a Ward **you promised** an evil NPC (the team shares it). A promised
Lookout does not deter the Demon. Random noise only
matters between close candidates, and 3% of nights the Demon skips its top three.
A claimed Monitor or Magistrate draws less kill priority than the stronger information gifts, like a Lamplighter or Psychologist; the same threat value affects framing and poison priorities (#1499). A gift permanently spent makes its holder a less attractive target, except a Veteran
or Sexton, which have their own rules. Readings shared with evil that point at evil no longer add kill priority separately from
the gift claim. Evil weighs definite claims and other intel told to its team in private
as it would public information; a vague hint doesn't count. A Clerk reading known to evil, even relayed anonymously, gives each eligible member of its pair a share of the named gift's kill priority, increased when only one could hold it. The lead stops on a good claim of the gift or withdrawal (#1692). A Hot Augur reading that
leaves only one possible Augur makes them the first target, unless another reason to
spare them wins out (#1300, #1380). A known Augur that read Hot also prevents an invented quiet night (#1607). The Demon passes over that night's poison target
unless it is the agreed suspected unspent Veteran, an inferred Augur, or nobody else
can be killed (no other viable target as far as evil knows). A merely possible Warden
save does not qualify. The Hexer's place-based random victim and the Maniac's choice
are exempt from this pass-over (#1436, #1459).

**Coordinated targets** (#1476). When the Demon and Poisoner have talked that day,
they can choose a pair of targets before poison lands. Their ordinary scores and the
Demon's caution about what a death would prove still apply. Poisoning a likely Warden
while killing an information claimant earns extra weight, and wasted poison is heavily
penalized (`TEAM_WARDEN_BROKEN`, `TEAM_WASTED_POISON`). The pair normally picks two
people, but an eligible known unspent Veteran takes priority for both poison and kill;
not if evil knows they've been promised a ward, or they're the Demon frame with more than four alive. If the Sexton's
bell stops poison the plan depends on, the Demon chooses again. They act separately
without a conversation, with fewer than two eligible good targets, when the Demon is
the Hexer, when the Maniac hunts, or when an identified Augur takes priority.

The failed-kill penalty can lift once there is no living suspect at the door, no
living Warden claimant, and no room for an unclaimed Warden. The Veteran's own
spent escape doesn't keep the penalty in place (#1199).

Evil can give a good reader lower kill priority after hearing a false reading with no
known explanation besides Delusional. It never does so over an Archivist's reading while
Marked is on the script, since a Marked soul shown as a Minion looks the same. It checks the reading against who was evil
when it was taken, and considers alternatives such as its own poison. While a Poisoner
lives, it may instead commit to keeping an ongoing reader poisoned if their earlier
poisoned information misled, or their shared readings have only cleared good people.
The Demon then nearly always spares them (8 points off). A poisoned reading that still correctly exposes
evil, or a gift that has run out, can end the plan (#1180, #1187). It can keep an ongoing
Seer, Dowser, Magistrate, Night Watch or Confessor poisoned. For the two walking gifts,
evil checks the parts of their reports it can know from its own team's movements; it
cannot judge every good name and does not infer Delusion from this test (#1403).

Seeing an unclaimed good villager walking firsthand can make the Demon take them for
a threatening walking gift. It weighs the plausible unclaimed walking gifts rather
than knowing their role. Hearsay and sightings through a Changeling's borrowed face
don't count (#1206).

A strong, public information claimant left alive through plausible kill opportunities can
become more suspicious without anyone learning a new reading. That is soft survival
inference, not proof: what the player can observe is the claimant surviving, not why the
Demon spared them. The kill scorer can lean into this by protecting a strong claimant
already in the Demon-frame slot more for up to two eligible nights, not if the target is
a known accuser. See [Spared suspicion](docs/design/spared_suspicion.md) for the gates.

Then it asks what each of its top three deaths would prove, leaving out any too far behind to
win. A murder all but clears its victim,
so the town believes that person's readings more. A victim whose readings point at evil costs
the Demon, and one whose mistaken reading shields a Minion suits it. The kindest of those
deaths loses nothing. Another loses up to 3 points, all of it when the town would think the
Demon 8 points likelier to be the Demon. Minion suspicion is not part of this score. A vengeful or hungry Demon
weighs it by half. It knows only the readings the town has heard.

**Staged quiet nights.** The ordinary Demon can forgo a kill once in a case to back
an uncontested Warden or Veteran bluff. It walks to a dead villager's home (a real
walk that can be seen, but no new death or trace). It won't do so on scripted kill
nights, early in the case, with fewer than five alive, or when a serious threat
needs killing. A Warden bluff may claim the save, or a Veteran bluff may report
an attack; the Warden can withdraw a claim when the player's ward contradicts it.
A quiet night alone is not proof of a save (#1243). A faked Warden night requires a save the bluffer would actually claim; evil never claims to save one of its frames. A Veteran bluff may also claim a quiet night caused by a real Warden, at the next meeting, unless the bluffer was caught out walking, the player's ward stopped the attack, a good person claims Veteran or a Warden claimant is less suspected. Only one attack story is allowed, including a faked one; the reported block is evil's frame's, not the bluffer's or the Demon's own (#1772, #1773).

**Warden reports and saves.** A Warden who goes public reports the saves they think they
made and tells new ones at later meetings; a bluffer does the same (#1304). The real Warden now prioritizes known information gifts with readings left, including private claims. On a quiet night the bluff chooses a suspected teammate occasionally, otherwise a plausible good person the town suspects least, never a frame; where no save fits it reports only the guard (#1773). The judge
credits a claimed save only as far as alternative explanations for that quiet night
are absent. A living Veteran claimant, an unclaimed Veteran still possible given the
claims, or a possible Hexer reduces it; knowing the Demon went to a door that night,
including through the player's ward, displaces the claimed save. The remaining weight
speaks for the guarded person and makes the Warden likelier to be the true claimant,
scaled by the strength of the best save only (not stacked across multiple saves).
The route inference uses the same alternatives. A broken or lying Warden's report
is handled by the usual doubt. No extra credit just for the first quiet night (#1270). A Warden whose protectee dies can own up privately to a trusted friend or publicly under pressure, including at defence, without knowing why its guard failed (#1801).

**The Poisoner** goes to someone its poison can't hurt tonight (a spent gift, or someone
evil takes to be Delusional) only when nobody else is left. It picks a target before the Demon chooses, even on the night the Demon will take the
last good soul; it walks to that target even if the bell suppresses the poison. It favors
gifts it can actually impair, based on
known gift claims, not a villager's accusations, votes, shared readings or sightings
against evil, whether public or told to evil in private (#1380). It favors a suspected Warden from the second night onward, but it no longer reads the
Demon's chosen victim; the Demon chooses afterwards. An agreed attack on an unspent
suspected Veteran can break the gift first (#1288, #1436).

**The Breathstealer** is an experimental delayed Demon, not the old daytime Minion.
Its successful night visit silences the victim the next day and kills them the following
night. A Ward, Warden or Veteran is checked against the visit; evidence at the death
scene is dated to that earlier visit. A quiet night can credit the previous night's guard.

**The Hexer** (an experimental Demon) never walks at night. It hexes a public place it's
standing in once a day, likelier as the day goes on, at busy places with threats, less at
its own workplace or when you're watching with fewer than three others about, and very
likely by the evening. It uses the same general victim priorities as the night-killing
Demons to decide whom to approach and where to hex, except that its own mechanics don't
reward living alone or the hungry mood's luck. It considers team intel and frame/poison
protection; with no worthwhile target it goes about its ordinary day. That night one
good regular of the hexed place dies at random (#1393).

When it talks with its own, the Hexer says where today's hex is and where tomorrow's should be. It then goes to the place it
named most of the time (`plan_keep_chance`), and is likelier to hex there than elsewhere (`plan_lean`). A Poisoner who has
heard avoids that place's people about as strongly as a strong claimed gift attracts it (`POISON_HEXED_PLACE`). The Demon and the
Poisoner also meet on purpose some evenings (`EVENING_MEETING_CHANCE`): evil acts on more, and is seen together a little more.
Sharing hex plans is distinct from choosing an individual kill together: the Hexer's victim is
still drawn from its hexed place, so it does not use the coordinated target plan above (#1473, #1476).

**Experimental Vindictus** kills like the ordinary Demon but is itself unseen on the night after a
Minion hangs (a Marked hanging can also trigger it). Nothing announces that night. The Demon of
that night is hidden from windows, street glimpses, the Night Watch and Lookout; other walkers,
including Minions and stolen Changeling faces, remain visible. Nobody honestly reports that the
hidden Demon stayed home. Actual movement, traces, guards, Lamplighter counts, Confessor and
Monitor readings still occur. The judge weighs normal versus hidden-Demon nights by the possible
role of the hanged soul and Marked registration. Not seeing someone can fit a Demon outing, while
an honest positive sighting on a qualifying night weighs against that person being the Demon
(unless it was a stolen face). Evil knowing its Demon was hidden avoids framing either scapegoat
with a sighting that night. The reveal identifies which nights the Demon was hidden (#1660).

**Experimental Maniac** (formerly the Brute) is a Minion who hunts instead of the
Demon from night 1 until killed or stopped by the Sexton's bell. The Demon stays home while
it hunts. It uses a much more random kill score and ignores the Demon/Poisoner pass-over;
evil does not back a Demon's walking story for a Maniac night. Worlds split on whether and
which Minion was dealt as the Maniac, using role evidence, hanging history, tolls and
known scene traces to decide who hunted. A Veteran's attack may have come from a Minion's
block; survival of a claimant counts less toward guilt. It can share a script with any
Demon type or mixture of Demon types, but never the Scion (#1440, #1450, #1459, #1492).

- **Breathstealer:** when this is the known Demon type, a silenced victim reveals a
  Breathstealer visit on the previous night; immediate deaths without that silence
  point to a Maniac kill. A change in killing style after a hanging supports the
  hanged soul being the Maniac; another Maniac kill argues against it. Silence on
  the first morning weighs against a Maniac being in play, since if one was dealt
  both hunters otherwise stayed home on night 0. A believed Sexton toll can explain
  a Demon visit while the Maniac lived. This public evidence counts once, allowing
  a small chance of a misleading apparent history (#1478).
- **Vindictus:** hanging the Maniac transfers the hunt to the Demon and hides that
  Demon from sight on that night. The movement model weighs each possible hunter with the
  hidden-Demon allowance according to the possible alignment/role of the hanged soul.
  Other walkers are visible, so a genuine sighting no longer rules out the handover;
  it instead weighs against the person seen being the Demon (#1481, #1660).
- **Hexer:** a death is not announced as a walking kill or a hex. On possible
  Maniac nights, door sightings matter and the day's presence does not explain the
  death; otherwise the Hexer's day presence matters and there is no killing walk.
  On a known Hexer script the judge reads Maniac walks together across nights, while
  the day evidence counts once. A guard on a quiet night carries a little more
  weight than on a plain Hexer script, because a Maniac attempts a kill even when
  a hex might find nobody (#1483).
- **Several Demon types:** one type is in play, not several at once. The judge
  weighs each still-possible type with its own Maniac possibilities; a declaration
  narrows the model, and a public silencing identifies the Breathstealer even
  without a Maniac on the script. Earlier immediate deaths can then be understood
  as Maniac kills; the model deliberately does not infer a Maniac merely because
  nobody has yet woken silenced. Undeclared scripts mixing walking and day-killing Demons still weigh nights
  separately. On all Maniac scripts, believed bells, Veteran attack reports and
  Gravedigger Minion readings provide context for walks, traces and Hexer day
  evidence without counting the readings twice (#1483, #1492).

---

## 12. Movement and physical evidence

### Who's out at night

The movement model's rates, used for every sighting's likelihood: a good person with no
walking gift is out about 1% of nights; on a walking-gift duty, almost always; with a night
outing such as an Unrequited visit, the role-specific model allows another reason to be
out. A walking Demon ordinarily goes straight to the victim's home; a Confessor summons
can add a detour. A Confessor who forgets who came receives no other night sightings, and its bluff follows the same boundary (#1794). No voluntary stay-at-home reason clears someone for not being the Demon on a night when no possible Demon could have walked (#1796). The Changeling prefers faces whose outing would be suspicious, if sharp enough, and rarely wears the Demon's own face when its walking claim makes that plausible (including a Vindictus dark night with a public walking claim, #1813). Burning a Revenant totem prevents another being hidden that day, so the curse is unavailable at that day's hanging (#1804). The Changeling adds a real walk with a borrowed face, not a second
real walker for Lookout or the Monitor.

In the live sim, a walker on the street is seen by someone else out on their route 50% of
the time, from a home window 15%, and a neighbour notices someone stayed in 20% of the
time (a true window alibi). It counts for the watcher themselves at full strength even
before they pass it on, and sharing it does not give them a second receipt (#1337).

On a script that can deal a Confessor, anyone may also be called out by its summons, the
Demon and its Minions included (Dec 10). Whoever is called goes to their workplace or a haunt
first, then on to whatever they were doing, so a killer can be seen on a third block.
The judge's allowance for a Confessor shrinks night by night as people who were
alive that night claim other gifts, and vanishes if none could still have held it.
A known Confessor for that night keeps the allowance. A Confessor's broken gift can
misread someone's alignment but not whom it met or where (#1238, #1249). Its reading and
that night's movement are weighed together, so a home alibi does not count twice against
the Confessor and a Lookout can corroborate its summons (#1320). It does not collect a
separate sighting of the person it called, nor is the named person meant to call such a
sighting a lie once their summons is known (#1307).

### Why one sighting is so loud

Being seen out on a kill night without a walking gift or another explanation has a
roughly 1% baseline for the good and
close to certain for the Demon, so one sighting is a large likelihood ratio. "Claimed a day
gift, seen out at night" reads as open-and-shut, and that's on the balance watch list.
Being seen on a block away from the murder argues strongly the other way: the Demon had
somewhere to be. A Confessor on the script softens that, if the block holds the person's
workplace or a haunt, if that night's living villagers still leave a Confessor possible.
A false home alibi is especially unlikely from a good claimant of a stay-at-home gift
compared with a claimed walker or an unclaimed villager (#1238).

**Stolen faces.** A villager who genuinely sees their own face on the street or from home
knows they saw the Changeling, not themselves. They can tell
once doing so is consistent with their night account. A working Night Watch
who meets it on the block it watches can have that as the night's one report, told with its gift. Evil can fabricate the same claim on an unexplained walk,
once per team per case, but not with its Changeling alive or on a night it was alive, or
when they know it was hanged. The judge weights the report by trust; it can only increase
the chance of the speaker's face being worn by a bounded amount on that night, without
an automatic trust gain. A reliable reading of the Changeling's death limits subsequent
nights' disguise allowance according to its credibility: an own or proven good reading
can still be poisoned or Delusional, and a Demon victim has the usual small chance of
being evil. Someone who met their own face doesn't take a witness of that face on that night for a liar (including a relay); an evil claimant receives the same exception once it has told the town (#1535). Only the listener's own Gravedigger/Coroner result or one heard directly
from a publicly proven-good reader can establish that allowance; a second-hand relay or
ordinary unconfirmed Gravedigger's claim is not enough (#1340, #1405, #1413). This differs from the generic public excuse, which is speech alone.

### Lookout

Your Lookout sees **residents leaving home** on the chosen block, not people arriving
or passing through. The Lamplighter and Sexton only count at their own homes; the
Changeling is logged as the actual walker, not as the disguise a witness might see.
It has no use cap but spends the night's action. The result and card explicitly name
which residents were seen leaving and which were not seen leaving, including a walker who left and was killed later that night in the seen list (#1653). Those not seen can
include residents who walked unseen; the list doesn't prove nobody moved or identify
visitors. These are existing evidence cards, not new evidence types (#1201, #1399). NPCs give firsthand player sightings and empty watches
a common credibility-scaled hearing weight (0.80 + 0.20 × credibility), and a relayed
player sighting cannot count for more. This strengthens positive sightings while an
empty watch at ordinary credibility can still leave some doubt that a walker was
missed. The underlying miss allowance, chance a claimed walker stayed home, and
unexplained walk chance are each about 1% (#1249). On a Vindictus script the judge also
allows the Demon to be hidden from sight following a hanging, as above. A Night Watch's "didn't see" does
not establish the person stayed home or clear everyone else. Its broken reading is
usually wrong but can give an ordinary true answer, so inverting it is unsafe (#1421). Wrong readings that don't directly help evil now prefer denying a real good walk, particularly one by a suspected innocent (#1678). Its one report can instead be seeing its own face on the watched street, if a working gift encountered the Changeling there. The player can still request a block; an evil Watch repeats a previously disclosed report, and its Demon-target priority matches the Seer's (#1642).

### Traces and drops

Each murder leaves a trace pointing at places the killer frequents: a token naming two
locations or a scent naming three, chosen so a match fits roughly 60–85% of the town. A
trace that matches someone's known haunts or workplace is 3:1 evidence; one that
contradicts them argues against. When another walker passed the cottage, 45% of scenes
carry a second trace from the passer, and the model scores both assignments together.
A Maniac leaves two traces of its own and can have a third from a passer, all unordered.
The trace solver lets the player light one as the Demon's or two as the Maniac's, and
mark a hanging as the Maniac's; the marks and per-night matches are the player's theory,
not an automatic identification. The town uses the trace count only when told of it:
one cannot be the Maniac's, two may be, and three require the Maniac on those worlds
(#1448, #1450, #1458, #1459).

Personal and material drops are retired. Searching still finds scene traces, Revenant
totems and a place's regulars.

---

## 13. The interactions most likely to decide a case

These are the places where small numbers compound:

1. **Night sightings.** One sighting of a non-walker on a kill night is a big ratio, and
   a night's cards are always read together. Hidden night walkers (an unclaimed
   Lamplighter, Warden or Unrequited) get hanged for it. With both demon types on the
   script and no declaration, each night is read alone, so sightings carry less.
2. **What the town connects for itself.** Under connections an NPC weighs together only
   its own knowledge and what bears on it, plus the cases it's heard. Everything else the
   player has to put together, so a case that combines public cards is where the
   player's edge lies.
3. **Agreement versus action.** Belief moves in small steps (0.45 × shift, trust-scaled),
   while the ballot compares an acting score plus vote-specific modifiers with a separate bar.
   Attention refresh and lift help arguments land, but momentum, the current block,
   late urgency and role risks can still separate agreement from a yes.
4. **Relationships in the prior.** Trust halves or doubles the starting odds, so evidence
   against a well-liked NPC lands softer, and a rival gets hanged on less.
5. **Privacy on Day 1.** With no rapport built yet, middling and private NPCs hint or
   refuse; how many private characters are dealt sets how fast the first day goes.
6. **Credibility as a slow lever.** It only moves at dawn, toward your track record. Early
   wrong accusations cost you votes for days.
7. **Directional Confidence.** Once a confident NPC leans one way, contrary evidence moves
   them at three-quarters strength. A wrong early lean in a confident voter sticks.
8. **Evil's cover economics.** Evil keeps cover cheaply in votes that aren't close and pays
   for it in arguments; with a Scion in play it protects the Scion over the Demon.

---

## 14. Where to look

- **`sim/tuning.gd`**: named tuning values; check their consumers before treating a knob
  as active or assuming it controls every path.
- **`workshop/connections.gd` and `game/case_lift.gd`**: judge versus acting value and
  what earns lift. **`sim/mind_vote.gd`**: the actual vote parts and threshold.
- **[tuning_catalogue.md](tuning_catalogue.md)**: which code uses each number.
- **The decision inspector** (Debug ▸ Rolls): every roll with its parts, live.
- **The dev log** (`logs/`): `suspicion` entries show every change with its cause, and
  the `.trace.jsonl` sidecar's `workshop_*` entries show each presentation and ownership
  update; `think` entries show lies, overrides and evil's reasoning;
  `tools/trace.py` filters it.
- **[DESIGN.md](DESIGN.md)** says what each system is for; this file says how the parts
  push on each other.
