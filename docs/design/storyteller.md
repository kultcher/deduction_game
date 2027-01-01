# Storyteller

Design draft for Storyteller decisions on good roles, Burdens, and Minions.

**Prime directive.** Maximize drama and intrigue while keeping the case fair and solvable. Early choices will often favor evil by giving a bluff time to take hold or an innocent suspect a plausible case to answer. The town can still earn a decisive solve.

**Softer rules.** Evil abilities, Burdens, and drawbacks on good abilities generally favor evil. Sober and healthy good abilities generally help good. The role entries below describe opportunities in either direction. When several choices serve equally well, chance can decide among them.

Here, a *true reading* is the answer a sober, healthy ability gives after applying registration rules. A Marked villager can therefore produce a healthy reading that misleads the town about their actual role. A *mistaken reading* is misleading information given through a poisoned or delusional ability.

## How the Storyteller leans

The Storyteller decides how far to lean before it makes each choice, rather than choosing case by case (Michael, Nov 29).

- **Setup and first-night information lean evil.** This gives bluffs time to take hold and gives innocent suspects a case to answer.
- **After that, it reads the town.** It checks the good town's current suspicion: the living good NPCs' combined view, not the player's private guesses. The player's **public cases** (filed and presented) count towards that view (Michael, Dec 4).
  - **Evil is well represented among the town's top three suspects:** lean evil.
  - **Evil is mostly cleared in the town's eyes:** lean good.
  - **Otherwise:** choose close to arbitrarily, within plausibility.
- **Plausibility always comes first.** The role entries below describe paths the Storyteller can take when it wants a choice to help one side more. They are options, not rules. It weighs plausibility and avoids results that look obviously poisoned.
- **The odds needn't be exact.** Where a rule has a stated chance (Marked's half, for instance), the Storyteller's choices needn't reproduce it exactly. NPCs and the judge mimic how a person would read the situation, not the true odds (Michael, Nov 29).
- **Pure game logic first.** The Storyteller reads NPC suspicion and the public record directly. It calls the solver only in a few cases where nothing simpler will do.

**Settled (Michael, Nov 29):**
1. **The thresholds.** Lean evil when two of the town's top three suspects are evil, or the Demon is first. Lean good when no evil is in the top half. A hanged evil always counts as one of the top three.
2. **When it reads the town:** at the very start of each night, once. The lean then holds for every choice that night, and is seeded like everything else.
3. **Late in the case:** the Storyteller leans on nights 0, 1 and 2 (counting the first night as night 0), and is mostly neutral from night 3 on. Fewer choices remain by then in any case.
4. **The player's own guesses** are left out. Leaning against them would feel like the game cheating.
5. **The grim reveal doesn't explain the Storyteller's choices.** They all stay within the rules, so they need no explaining.

**Settled (Michael, Dec 4), after Vicar's review of Argon's Phase 1 prototype (`argon/storyteller-gentle-deal-proto`):**
- **Deal curation is part of the Storyteller.** It's a more deliberate replacement for the existing "bag shaping" guards and guidelines: the town's roles, the evil bluffs and the seating are drawn from a few legal candidates and weighed, rather than shaped by fixed rules.
- **The player's public cases** feed the town's suspicion the Storyteller reads (above). The rest of the Nov 29 rule stands.
- **No solver veto on the lean.** The prototype plan's idea of a nightly solver check that overrides the town's view isn't taken up.
- **A drama tracker, for the reveal.** The Storyteller keeps track of the choices it made and flags the ones that created interesting play, so those moments can go into the grim reveal. This isn't the Storyteller explaining its decisions (rule 5 stands); it's picking out the good moments.

**Settled (Michael, Dec 4, later):**
- **The judge knows nothing about the Storyteller:** neither what it does nor what it could do, and it never reads anything differently because of the Storyteller's lean.
  - **Curated reading content** (phase 2) is taken by the judge at face value, with no discount.
  - **Curated seating is left as it is.** In the 7-NPC town the judge over-rates "two neighbours could be the evil pair" by about 2×, and that's accepted for now.
- **Default leans are modest.** Leaning evil doesn't mean choosing for evil every time. It takes the form "while leaning evil, Y of every X choices favour evil". The values come later, once it's clear how many choices a setup actually makes.

**Settled (Michael, Dec 6): Phase 2, the per-role choices.** Quill builds it.
1. **Phase 2 goes ahead.** A framework PR comes first, then the roles in batches of three to
   five, each with its planned tuning. Roles where the Storyteller chooses nothing are left out
   of the batches (see "Minions" below).
2. **Guiding principle:** a good gift helps good or, at worst, is neutral. An evil ability
   helps evil or, at worst, is neutral. So even under a good lean, with evil winning, poison
   still helps evil or is neutral. Poison can show a true reading, so letting a poisoned gift
   simply work normally would make the Poisoner's ability do nothing. **"Neutral" therefore
   means generically wrong:** a mistaken reading that isn't aimed anywhere. It doesn't mean the
   gift works, and it doesn't mean a reading aimed at evil's preferred world (Michael, Dec 6).
3. **Under an evil lean:**
   - steer hangings toward good people;
   - help evil keep its cover: poisoned and Delusional readings feed the world evil is building,
     fitting its bluffed roles and claimed readings;
   - create confusion only through plausible readings, since plainly wrong information is easily
     ignored.
4. **Under a good lean,** the main effect is that a mistaken reading comes out obviously
   mistaken. It doesn't mean a broken gift works normally. Michael's example: a poisoned
   Gravedigger reads a hanged Minion who had claimed Clerk.
   - **Evil lean:** it sees "Clerk".
   - **Good lean:** it sees something plainly wrong, such as the role a trusted good NPC
     has claimed.
5. **The lean reads the town's suspicion only.** The player's cases count only through what
   they do to the town's suspicion (this restates the Dec 4 rule, with no separate input for
   the player).
6. **The feedback loop is accepted.** When the town is right, the lean turns evil; when it's
   wrong, good. Michael takes that as self-balancing.
7. **Setup choices lean by a threshold or a percentage,** not on every choice. The size depends
   on how many setup choices a deal actually makes. *(Dec 7: superseded. Setup choices lean at
   the same 65% as the rest, about two per case. Michael's "don't all lean" was
   miscommunicated.)*
8. **The grim reveal shows curated Marked registrations and broken readings,** along the lines
   of "On day X, the Seer saw Y as the Demon... but Y was Marked" or "...which was false, due
   to poison". The final wording is Michael's. This shows what happened, not why the
   Storyteller chose it, so the Nov 29 rule 5 (the reveal doesn't explain the Storyteller's
   choices) still stands.
9. **Under an evil lean, the "obviously poisoned" tell is lost on purpose.** Keep an eye on it in
   playtests.
10. **Night sightings: on hold.** Michael's clarified idea is to lower the chance of a window
    sighting under an evil lean (15% to 5%), so that no sighting is hidden, only made less
    likely. His alternative is a fixed rule: window sightings grow more likely each night as fear
    grows (5% on night 0, 10% on night 1, 15% from night 2). Beadle and Lantern are looking at
    the mechanics.

**Settled (Michael, Dec 6, later): batch 1 and the leans.** Quill builds them.
1. **The good-lean trigger stays as set, for now.** Good's win rates are high enough that it
   needs no help. As set, though, a good lean almost never fires: none of about 140 early nights
   in Quill's test games. So in practice the Storyteller leans evil or stays neutral, and there's
   no self-balancing. Quill's proposed alternative is to lean good when no evil is among the
   town's top three suspects. It's on the backlog as "Revisit the Storyteller's good-lean
   trigger" `[tentative]`.
2. **Under an evil lean, 65% of choices favour evil** to start, to "see how that feels".
3. **A neutral lean doesn't rule out a plausible result.** About half the time, a mistaken
   reading shows something plausible: a plausible Minion, or a real evil's bluff. The other half
   it shows something arbitrary but not wildly out of place. Michael's example, a mistaken
   reading of a dead Minion: the wrong Minion role, or the Demon. The Demon would suggest the
   person was still evil but a Scion took over. *Confirmed Dec 8 (Michael):* under no lean, a
   broken reading gives the evil-style, plausible answer about half the time
   (`MISTAKEN_PLAUSIBLE_SHARE` 0.5, no longer "proposed"). The per-role evil-lean rules apply
   only on evil-lean nights.
4. **The batch 1 role leans** are recorded under the Archivist, Clerk, Gravedigger and Seer
   entries below.
5. **The Field Manual gives no percentages for anything the Storyteller adjudicates** (Marked
   registrations, mistaken readings, the Red Herring and so on). For other chances, such as
   sightings, it uses vague words like "a small chance". This replaces the Dec 5 option of
   stating the Marked odds in the Field Manual. Herald builds it.

**Settled (Michael, Dec 6, latest): the Storyteller in play, calibration, and a setting.**
1. **The judge reads a Marked registration at 65% for every reader:** the Seer, Augur,
   Gravedigger, Coroner, Archivist, and the counting gifts (the Dowser and others). This
   replaces the Dec 5 even odds for the Gravedigger and Coroner. In the simulation, the rate is
   0.65 under a neutral lean, 0.80 under an evil lean and 0.50 under a good lean. Lantern builds
   the judge side.
2. **The Storyteller is always on in play.** "Off" exists only for tests, tutorials and sweeps.
3. **A neutral lean matches the judge wherever the judge has a rate.** For Marked:
   - neutral, 65%;
   - an evil lean, 80%;
   - a good lean, 50%.

   Choices with no judge rate are spread evenly under a neutral lean.
4. **A broken Seer or Augur under a neutral lean is wrong 75% of the time.** It isn't always
   wrong, so a player can't simply invert the answer. The Augur mirrors the Seer on both the
   Marked rate and broken readings.
5. **A new setting before the case**, with four choices:
   - **Storyteller favours good:** a full good lean all game.
   - **Neutral.**
   - **Balanced:** the dynamic lean described above.
   - **Storyteller favours evil:** a full evil lean all game.

   Quill builds the simulation side and Herald the UI. **The default is Balanced** (Michael,
   Dec 6). This settles the open "strength setting" question below.

**Settled (Michael, Dec 7): the setting's names.** The player chooses from three. Quill built
the mapping in #843.
- **Friendly:** always leans good.
- **Balanced:** reactive, the default. Michael's description: "The Storyteller presents a
  curated but fair challenge, ensuring evil isn't too easily defeated but helping good if they
  are struggling."
- **Spiteful:** always leans evil.

**Impartial** (off, the old pre-Storyteller random draws, so a broken Seer is a coin flip) is
internal only, for tests, tutorials and sweeps, not a player option. Item 2 above stands: the
Storyteller is always on in play. The player-facing "Neutral" is gone; the internal neutral lean
stays, for Balanced's quiet nights.

## Testing it

Michael's plan (Nov 29): run bot games three ways, with no Storyteller, with one that always leans fully evil whatever the case looks like, and with one that always leans fully good, and see how each plays out. That also gives the bounds for any later strength setting.

## Open questions

- **Strength setting:** settled (Michael, Dec 6; names Dec 7). There are three choices before the case: Friendly, Balanced and Spiteful (Impartial, off, is internal only). See the lists above. The default is Balanced.
- **Player knowledge:** the tutorial tells the player that a Storyteller exists.
- **Cost:** game logic first, with the solver in limited cases (above).
- **Golden:** to settle when it's built.

## Archivist

- **What does the Storyteller choose?** The two people named and the specific Minion role reported. Normally one member of a healthy pair holds that role. The proposed Marked interaction also lets one member register as that Minion for this reading.
- **When is it fixed?** Immediately, when the Archivist receives their starting information, including any Marked registration used to produce it.
- **How can a true reading help good?** It gives the town a reason to investigate two specific people for a particular Minion role. It lends mild support to a case against either individual, especially if that person's activity fits the role.
- **How can a true reading favor evil?** Pair the Minion with a high-priority townsfolk. That person must weigh disclosing their gift against letting the suspicion stand. A second option is to have a Marked villager register as the named Minion alongside another good NPC. The Archivist can then pursue two innocents in good faith.
- **How can a mistaken reading help evil?** Prefer two good people, especially townsfolk whose gifts make them valuable Demon targets if they disclose. When the choice doesn't lean evil, one of the two is evil one time in three, but never the Minion named, so a reading known to be broken doesn't prove both good (Michael, Dec 27).
- **Additional considerations.** For a night-walking Minion, prefer candidates who actually go out, including someone who goes out because of Unrequited. The Demon should appear only rarely in either a healthy or a mistaken reading. Making that an absolute exclusion would let the player treat an Archivist pair as a Demon clear.

When Marked registers as a specific Minion, favor a Minion role in play. Occasionally draw at random from the case script's Minion roles, including absent ones. A healthy Archivist therefore gives the town evidence that the named role is in play, with room for doubt. This extends the current Marked wording to cover registration as a specific Minion.

**Batch 1 lean (Michael, Dec 6):** under an evil lean, an Archivist reading generally names no evils at all. If the deal has a night-walking Minion, at least one of the pair is a night-walking townsfolk.

**Dec 7 (Michael):** the Archivist names the Revenant a quarter as often (approved).

**Dec 10 (Michael; playtest 73881, note 3): one role shouldn't solve another.** A Martyr proven by its save settles any reading it's in: the Archivist's other name is the Minion, the Clerk's reading is true. So the Martyr is about a tenth as likely as before to be put in either seat of an Archivist's or Clerk's pair, to be the role a Clerk hears, or to be in a Chronicler's trio. This holds under every lean, and for a broken gift too, or else a Martyr in a pair would mean poison. It's rare, not barred, so a pair doesn't rule the Martyr out. The Chronicler treats anyone already proven good before the town the same way. The Rumormonger is left as it was: a Martyr can bear a Burden. Evil's made-up readings are unchanged, since evil doesn't know who the Martyr is.

## Augur

The [Augur rework](../archive/design/augur_rework.md) uses the Augur's first free part of the day. At night the Augur learns **Hot** if the Demon shared their building, **Warm** if the Demon was elsewhere on their block or a Minion shared their building, and **Cold** otherwise. A day with no free period gives no reading. On a genuine Hot against the Demon, the Demon learns that it triggered a Hot that day and can act that same night.

- **What does the Storyteller choose?** Whether Marked registers as the Demon for this observation, giving Hot in the same building or Warm elsewhere on the same block. Optionally, if the Demon would be the Augur's only companion in the building, the Storyteller may move either of them to another legal destination, usually their other haunt.
- **When is it fixed?** No standing choice. Any movement adjustment belongs to scheduling, before the visit generates sightings. Resolve registration for that day's observation.
- **How can a true reading help good?** Hot narrows the Demon candidates to the people who shared the Augur's building, subject to Marked. Cold clears the block of the Demon and the building of Minions for that observation. Warm gives the town two leads to investigate.
- **How can a true reading favor evil?** Suppose a Minion shares the building and the Demon visits another building on the block. Finding the Minion fully explains the Warm. The town has little reason to keep looking for the Demon on that block, even though both explanations were true.
- **How can a mistaken reading help evil?** A false Cold can clear the real Demon. When the Demon was absent from the building, an isolated mistaken reading should almost always be Hot. This directs suspicion toward the people actually present. A Marked visitor makes a particularly plausible apparent Demon and can also cause a misleading Hot on a healthy day.
- **Additional considerations.** Consecutive mistaken readings should support a consistent possible Demon. If a false Hot points to Agnes or Bart, prefer another Hot only when at least one of them is present. If only Bart fits both Hots, he is the candidate a third mistaken reading should preserve. Choose a plausible Warm or Cold when the candidate is elsewhere. An empty building apart from the Augur offers no one for a false Hot to implicate.

**Dec 6 (Michael):** the Augur mirrors the Seer. The judge reads a Marked registration at 65%; the Storyteller uses 65%, 80% or 50% by lean. A broken Augur under a neutral lean is wrong 75% of the time.

**Dec 7 (Michael):** poison from the previous night breaks the Augur's reading (option a). The Augur's Field Manual entry says so. Quill builds it in batch 2.

**Dec 23 (Michael), replacing Dec 7:** the learning is the ability, so poison that lands that same night breaks the reading. Built Dec 24 ([augur.md](../roles/augur.md)).

## Chronicler

- **What does the Storyteller choose?** Three other people, presented together without identifying which person fills which slot. A healthy trio contains an ordinary townsfolk, a Burden holder, and a Minion, judged by who they were at case start. A named person can have died by the time the reading arrives.
- **When is it fixed?** At game start, with delivery on night three. The current role selects the trio on night three from case-start facts. Under the proposed timing, only setup information can guide the selection.
- **How can a true reading help good?** It narrows the possible Minions and Burden holders while partially corroborating an ordinary townsfolk. If one member independently substantiates a Burden claim, there are only two places left for the Minion.
- **How can a true reading favor evil?** Choose a suspicious ordinary townsfolk, the actual Burden holder, and a Minion whose planned bluff is a Burden. Once those two Burden claims surface, the reading gives the town a credible reason to suspect the innocent townsfolk. At setup, use starting suspicion or an existing bluff plan where available. The town's eventual favorite suspect is still unknown.
- **How can a mistaken reading help evil?** Choose a trio that fills only one or two of the three true categories. For example, two ordinary townsfolk and one Burden holder give the town a genuine Burden claim to corroborate while inviting it to look for a Minion among three good people.
- **Additional considerations.** The solver could help evaluate a mistaken trio or an evil Chronicler bluff. A useful check is whether someone working from the available evidence can still plausibly assign all three slots. One timing detail remains open: if the Chronicler can become poisoned by night three, should setup fix both a healthy trio and a mistaken alternative, with the gift's condition at delivery deciding which is heard?

**Batch 5 (decided Dec 7, built in #860), under the evil lean:** names three good NPCs with no burden, favouring suspected ones. Audibles: name an evil bluffing a burden; name the Demon if the Demon is trusted.

**Dec 10 (Michael):** the Martyr, and anyone already proven good, is rare in the trio (see the Archivist).

**Dec 28 (Michael), a working reading is chosen too.** Built (Quill). It's one choice over the Minion and the ordinary person together; the Burden's holder has to be there anyway.
- **Leaning evil:** a Minion who already claims a Burden, or failing that a living one who still could, beside the ordinary person the town suspects most.
- **Leaning good:** the other way round *(small call, Quill, after the Rumormonger's)*: a Minion with no such claim to make, beside the ordinary person the town trusts most.
- **Otherwise** anyone, evenly. How often it leans is the usual share.

## Clerk

- **What does the Storyteller choose?** The two people named and the good role the Clerk hears. In a true reading, choosing the actual holder also determines the role.
- **When is it fixed?** Immediately, when the Clerk receives their starting information. A later claim can change what the Clerk makes of it.
- **How can a true reading help good?** The Clerk can moderately corroborate a claim. If Agnes independently says she is the Warden before hearing that the Clerk saw her in a Warden pair, the Clerk has a reason to trust her. The other person in the pair could still be the Warden.
- **How can a true reading favor evil?** Choose a role the Demon would prioritize killing and a second person whose own gift gives them reason to hide. Disclosing the pair gives the Demon two leads. Even the second person has something to lose by explaining why the Clerk must have found the first. The Clerk can still use the information privately.
- **How can a mistaken reading help evil?** Prefer an evil NPC with an existing bluff, name their bluff role, and pair them with someone else who does not hold it. A planned bluff is enough at setup, before anyone has claimed publicly. Fall back to a random legal mistaken reading.
- **Additional considerations.** Prefer pairs whose behavior fits the named role. For a night-walking role, two actual night walkers make the claim harder to settle from a single sighting.

**Batch 1 lean (Michael, Dec 6):** an extra option under an evil lean, with no mistaken information: name a role whose holder doesn't want to claim early. That prevents early chains of confirmed claims, or makes them risky.

**Dec 10 (Michael):** the Martyr is rare in either seat and as the role named (see the Archivist).

## Confessor

Under the [Confessor rework](../archive/design/confessor_rework.md), the Confessor chooses whom to summon in the moment. The two meet at the target's workplace or one of their two haunts, a third of the time each. The person summoned doesn't remember it: they are taken as if in a trance and honestly say they stayed home, as on a Sleepwalker's night. A summoned evil NPC still takes its own night action afterward, and doesn't remember the summons either.

- **What does the Storyteller choose?** Little. The Confessor picks the target, and a Marked soul is forgotten at the shared rate (65%, or 80% or 50% by lean; Dec 6). Optionally, the Storyteller may choose which of the three meeting places is used, in place of the even draw.
- **When is it fixed?** The summons and its reading resolve that night.
- **How can a true reading help good?** A remembered confession proves the named person good if the Confessor was healthy. On "I forgot", the Confessor still knows the meeting place, so anyone seen out whose workplace or haunt fits it is a candidate. Once the Confessor reveals, it can explain a sighting that the person summoned can't: "I summoned Agnes" accounts for a walk Agnes honestly denies.
- **How can a true reading favor evil?** A good villager is seen out and truthfully says they were home, which looks like a lie until the Confessor speaks. If the Confessor stays hidden or dies, the sighting stays unexplained. When a Confessor is on the script, any evil NPC seen out can say "perhaps the Confessor called me", and only the real Confessor can confirm or deny it. On "I forgot", suspicion can also fall on an unrelated good villager seen near the meeting place.
- **How can a mistaken reading help evil?** Remembering an evil visitor as good gives them cover, and a real Confessor's word then backs them. Forgetting a good visitor leaves their unexplained sighting looking worse.
- **Additional considerations.** If the Storyteller chooses the meeting place, a place the visitor is known to use makes "I forgot" point at them; a less-known haunt spreads the doubt. In playtests, weigh the value of a good clear against two people walking and the unexplained sightings it leaves.

**Batch 5 (decided Dec 7, built in #860), under the evil lean:** inverted: evils read as good, and goods get "I don't remember".

**Dec 8 (Michael):** every Marked check follows the Storyteller's per-lean rates (65% neutral, 80% leaning evil, 50% leaning good), for consistency. Here that's the chance Marked triggers forgetting, which replaces the rework's flat 50%. Built in #860.

## Coroner

*Built (Michael, Dec 25 and 26); it replaces the Executor.* Once per case, before a meeting, it secretly chooses someone. The morning after they die, it learns their alignment and every role whose working ability chose them. The full design is in [docs/roles/coroner.md](../roles/coroner.md).

- **What does the Storyteller choose?** With a sound gift, only whether a Marked person reads as evil. With a broken one, how the list and the alignment go wrong. The Coroner picks its own person.
- **When is it fixed?** The morning after its person dies, if the Coroner is still alive. The gift is broken or not as it stands that morning.
- **How can a true reading help good?** It backs everyone who really read the dead person, and catches anyone who only says they did. For someone hanged, it says whether the town was right.
- **How can a true reading favor evil?** An honest reader who was poisoned each time isn't on the list, so they look like a liar. A Marked person can read as evil.
- **How can a mistaken reading help evil?** Leave out an honest reader evil is framing, or add the role a teammate claims.
- **Additional considerations.** Nobody holds a list of what's missing, so a false list is caught only by other people's words. It has to be one the town could believe.

**A sound gift's list is always true.** The Storyteller never changes it, and a Marked person's list isn't affected, since it reads abilities and not people. They read as evil at the usual rates: 65%, or 80% and 50% by lean.

**Broken, no evil lean (Michael, Dec 25 and 26):** one roll for the whole reading, wrong three times in four. The list is then wrong, with one real role swapped for a false one,
and in about half of those the alignment is wrong too. Otherwise all of it is true.

**Broken, leaning evil (Michael, Dec 25):** "skew closer to how evil would bluff it, using it specifically to implicate a frame or support a bluff".
- With such a lie to tell, the list always tells it. With none, it's wrong three times in four. This follows the Surveyor and Registrar (Quill).
- Best first: leave out a role that someone evil is framing claims to hold and to have used on the dead person; then add a role an evil teammate claims to have used on them.

**Whichever way it leans, it has to be believable (Michael, Dec 25):** if there are several roles on the list, at least one is right. From that (Michael, Dec 26):
- Someone the Demon killed always has their killer on the list. If that's the only role, a wrong list adds a false one beside it.
- If nothing is on the list, a wrong one just adds a false role. In ordinary games about a third of the Demon's victims have only their killer on it, and about a third of the hanged have nothing (Beadle, 60 games), so both are common.
- A second killer is never added, since that would suggest a Maniac who may not exist.
- A false role is always one on the script, and never the Coroner.

**The alignment** goes wrong only along with the list, about half the time it does (Michael, Dec 26). Leaning evil, it says whichever helps evil's lie. It's never "evil" for
someone the Demon killed, or someone the town saw proven good, as for the Gravedigger (Michael, Dec 11). Built in `sim/roles/coroner.gd` (`_go_wrong`), with `test_coroner_lists`.

## Diviner

*Experimental (Michael, Dec 24); the name is a placeholder.* The Dowser rework: learns only whether at least one of the crowd is a Minion.

- **What does the Storyteller choose?** Whether each Marked person in the group registers as a Minion, at the lean's usual Marked rate.
- **When is it fixed?** No standing choice. It is resolved when the Diviner reads that day's crowd.
- **Who counts?** A Scion does until it becomes the Demon. The Demon doesn't, nor does someone the Revenant turned.
- **How can a true reading help good?** A "no" clears the whole group of being Minions, though any of them could still be the Demon. A "yes" about a small group is a lead.
- **How can a true reading favor evil?** A "yes" about a big crowd says little, and casts doubt on everyone in it. A "no" can be mistaken for clearing the Demon.
- **Broken:** wrong three times in four, whichever way the Storyteller leans.

## Dowser

- **What does the Storyteller choose?** Whether each Marked person in the group registers as evil. The group comes from the Dowser's first qualifying daytime crowd on their block.
- **When is it fixed?** No standing choice. Resolve registration when the Dowser reads that crowd.
- **How can a true reading help good?** A zero clears the group of actual evil. A positive count narrows the possibilities, especially when the town can compare it with a zero or with another count over an overlapping group. Marked can account for some or all of a positive count.
- **How can a true reading favor evil?** Any positive count can spread suspicion to good people in the group. A Marked registration can create suspicion in an otherwise all-good group or leave suspicion on the rest of the group after the town has already accounted for a real evil.
- **How can a mistaken reading help evil?** In a small group, undercount to hide real evils or report a positive count that casts suspicion on several good people. In a larger group, consider adding an apparent evil. Reporting two among five when only one is evil keeps suspicion on the others even after the town identifies the actual evil.
- **Additional considerations.** A solver pass could compare candidate counts against overlapping readings and other available evidence. Prefer counts that leave a plausible wrong assignment. Check whether a new count accidentally singles out a real evil or creates an obvious contradiction.

**Batch 3 (built, #849; Michael, Dec 6–7):** a Marked soul reads as evil at the lean's Marked rate (65% neutral, 80% evil, 50% good; the old rate with the Storyteller off). Broken readings never lean good.
- **Broken, neutral:** never the true count. Half the time one off the truth, otherwise another count, never more evils than the town has.
- **Broken, leaning evil:** like a bluffing Dowser: one off the truth, and only one over in a crowd of four or more.

## Gainsayer

*Experimental (Michael, Dec 24). The role is in [docs/roles/gainsayer.md](../roles/gainsayer.md). Quill's draft, with Michael's Dec 24 rulings and the suggestions he adopted.*

- **What does the Storyteller choose?** Which absent Minion, which absent burden, and which person who isn't the Demon. Fixed at game start. A Marked soul can be the person only when the Mark doesn't register as the Demon, at the Mark's own rates.
- **How can a true reading help good?** It rules out a Minion and a burden, so a claim or reading that names either is a lie or a mistake, and takes one person off the list of possible Demons.
- **How can a true reading favor evil?** When the person is a Minion, who gets true cover.
- **How can a mistaken reading help evil?** By clearing the Demon, hiding the Poisoner or the Revenant, or telling a Delusional holder that nobody is Delusional.
- **Healthy, Balanced and Spiteful:** drawn evenly, whatever the lean. If the lean picked Minions, about 7 in 10 people it cleared would be Minions, and players would learn to suspect whoever it names. Drawn evenly, it's 1 in 4 in a town of ten and 1 in 5 in a town of seven.
- **Healthy, Friendly:** a weighted draw, never a certainty. It favours ruling out the Poisoner and Delusional, and clearing a good soul over a Minion.
- **Broken, Balanced and Spiteful:** two lies and a truth, or two truths and a lie. Each fact goes the lean's way 65% of the time, on Spiteful too. The burden is usually true, unless Delusional is the one in play, when it usually names Delusional. The Minion is usually false, naming a dealt Minion that's hard to confirm (the Poisoner and the Revenant first). The person is the Demon or a Minion, but about one time in four a good soul (Michael, Dec 24), and settles the count.
- **Broken, Friendly:** no lean. Each fact is wrong three times in four on its own. When it falsely rules out a Minion, it prefers one likely to show itself, the Changeling or the Scion.
- **Always:** a broken reading never clears the good soul evil is framing as the Demon.

## Gravedigger

- **What does the Storyteller choose?** Whether a hanged Marked person registers as evil for this reading and, if so, which Demon or Minion role they register as.
- **When is it fixed?** No standing choice. Resolve it when the Gravedigger reads the person hanged that day.
- **How can a true reading help good?** Identify the role of a hanged evil or exonerate a hanged good person. Confirming a good role claim can restore trust in the information they left behind.
- **How can a true reading favor evil?** Little direct benefit from an accurate role identification. The Marked exception can make a healthy reading implicate a hanged innocent.
- **How can a mistaken reading help evil?** Label a trusted townsfolk as a Minion after their death to discredit their information and make the town think one fewer evil is alive. Reporting a hanged Minion as good can keep the town looking for a threat it already removed.
- **Additional considerations.** Choose a role that fits what the town already knows. If the Archivist named the deceased as a possible Poisoner and the evidence still supports that, favor Poisoner. The Chronicler can support the possibility that the deceased was a Minion, with the specific role coming from other evidence.

**Dec 11 (Michael), a Martyr hanged in someone's place and so proven good:** an evil Gravedigger or Coroner bluffing always shows the Martyr. A poisoned or Delusional reader names the Martyr wrongly 1 time in 10 (`MARTYR_BROKEN_WRONG` 0.1). Under an evil lean it always reads true, to mislead the town into thinking the reader isn't broken, or that the Poisoner struck elsewhere. That misdirection is for the player only; the town doesn't model it. Built in #927.

**Batch 1 lean (Michael, Dec 6):** a poisoned Gravedigger reading a good person shows a plausible Minion. Usually not the Revenant. Not the Changeling once it's late enough that the lack of odd night sightings has likely ruled one out.

**Dec 6 (Michael):** the judge reads a Marked registration at 65%, replacing the Dec 5 even odds. The Storyteller uses 65%, 80% or 50% by lean.

**"The Demon" (Michael, Dec 28):** no reading of someone who wasn't the Demon says so unless a Scion could have risen: on the script, with five or more alive before the hanging. Built (`demon_roles` in `sim/roles/gravedigger.gd`).

**Whom a broken reading makes them (Michael, Dec 28):** its Minion is the one a reading the town heard has already tied to the dead person; and when it names another good role, it makes the dead person look like they were hiding a
valuable gift or baiting the Demon. Built (`mistaken_options`, `good_liar_roles` in `sim/roles/gravedigger.gd`). See [the role](../roles/gravedigger.md#making-the-reading).

## Lamplighter

- **What does the Storyteller choose?** Nothing about the route or who walks. A healthy reading counts the other people who went out that night.
- **When is it fixed?** N/A. The count resolves each night.
- **How can a true reading help good?** A count higher than the number of people who claim to have walked that night shows that at least one walker remains unexplained. The town can compare the count with claims and sightings for that night.
- **How can a true reading favor evil?** No direct benefit.
- **How can a mistaken reading help evil?** Inflate the count to make room for an evil NPC who claims a night-walking role but stayed home. Undercount to conceal an unexplained walker, or choose a plausible wrong count that makes it harder to reconcile claims and sightings.
- **Additional considerations.** None for now.

**Batch 4 (decided Dec 7, built in #858): a broken reading under the evil lean.** It supports evil's walking bluffs when there are several; when evil has one walker, it undershoots by one to implicate town walkers.

## Magistrate

- **What does the Storyteller choose?** Whether a Marked nominator or nominee registers as evil. The role uses the day's first eligible nomination and each person's alignment at the time of that nomination.
- **When is it fixed?** No standing choice. Resolve Marked registration when the Magistrate receives that night's reading.
- **How can a true reading help good?** “Opposite sides” means exactly one person registered as evil. If the town has independent evidence that one person was good and unmarked, it can focus on the other. The result can also corroborate that someone shares an alignment with a person the town already has good reason to trust.
- **How can a true reading favor evil?** On “opposite sides,” the town may suspect the wrong person. On “same side,” a trusted evil NPC can nominate a teammate and have the town take the reading as evidence that both are good. Marked can also make a good and an evil NPC register as being on the same side.
- **How can a mistaken reading help evil?** Report “opposite sides” for two good people, giving the town a reason to suspect one of them.
- **Additional considerations.** None for now.

**Batch 3 (built, #849; Michael, Dec 6–7):** a Marked soul reads as evil at the lean's Marked rate (65% neutral, 80% evil, 50% good; the old rate with the Storyteller off). Broken readings never lean good.
- **Broken, neutral:** wrong three times in four.
- **Broken, leaning evil:** a trusted good soul and an evil one "share an alignment". A trusted good soul nominating another good soul "do not", and so does a highly suspected good soul nominating a trusted or evil one. Other pairs are as under neutral. "Trusted" and "highly suspected" come from the town's own ranking (its less-suspected half and its top three).

## Martyr

The reworked Martyr can publicly declare once per case when the meeting settles on a hanging, provided the Martyr did not vote to hang that person. See the [Martyr rework](../archive/design/martyr_rework.md).

- **What does the Storyteller choose?** Whether a condemned Marked person registers as evil when the Martyr declares.
- **When is it fixed?** No standing choice. Resolve registration when the declaration is tested at the hanging.
- **How can a true reading help good?** If the save works, the Martyr dies in the condemned person's place. The condemned person survives, and the public sacrifice proves both people good.
- **How can a true reading favor evil?** A successful save gives evil no direct benefit. If Marked registers as evil, a healthy Martyr's save can fail and leave the town wrongly suspecting the hanged person was evil.
- **How can a mistaken reading help evil?** Poison or Delusion can make a real Martyr's declaration fail on a good person. The town then has reason to question both the deceased and the declarer. The condemned may have registered as evil, the declarer may be bluffing, or the real Martyr's gift may have failed.
- **Additional considerations.** None for now.

**Dec 8 (Michael):** every Marked check follows the Storyteller's per-lean rates (65% neutral, 80% leaning evil, 50% leaning good), for consistency. Here that's whether a condemned Marked soul registers as evil when the Martyr declares. Built in #860.

**Dec 10–11 (Michael), the Martyr in others' readings:** one role shouldn't immediately solve another (playtest 73881, note 3). The Martyr is about a tenth as likely to be in a Clerk's or Archivist's pair, to be the role a Clerk hears, or to be in a Chronicler's trio, under every lean, healthy or broken. Rare, not barred. Once a Martyr's save has happened, NPCs count a Clerk's pair naming them, or a Registrar's "yes" on them, as proven. Approved in direction Dec 11; Michael notes that related changes have widened the Martyr's interaction with other roles. Built in #908.

## Medium

- **What does the Storyteller choose?** Which single unshared piece of information from the visited Demon victim the Medium receives. Eligible material can include a reading, a sighting, a record of whom the victim guarded, or a suspicion. If nothing eligible remains, the visit yields no new information.
- **When is it fixed?** Immediately, when the Medium receives it at the hearth.
- **How can a true reading help good?** Use the source role's guidance for a relayed reading. Recover a lead the town lost when the source died, such as a Seer result that narrows the current suspects or a sighting that lets the town check an alibi.
- **How can a true reading favor evil?** A faithful relay carries forward the source's ambiguities and any errors the source already held. For example, a victim's healthy Seer Yes can still point to a Red Herring. A suspicion relayed from the victim remains their opinion.
- **How can a mistaken reading help evil?** Use the source role's guidance when fabricating a reading the victim could plausibly have received. A fabricated sighting can also put a scapegoat somewhere incriminating. Keep the item credible for that victim and the relevant day or night.
- **Additional considerations.** For a healthy Medium, favor the highest-impact information available for the current case. The Medium needs an eligible Demon victim with something left to share, so a successful visit should pay off. Consider what the town can act on now, since an unseen sighting may matter more than an unread gift result.

**Batch 4 (decided Dec 7, built in #858): a broken reading under the evil lean.** It reports what the dead would say as an evil bluffer.

**Dec 29 (Michael), built:** the Storyteller picks whose hearth, and what's learnt there: the most useful thing left, or leaning evil something true that misleads. A sighting the dead told the town is never repeated, and when nothing better is left, their gift or an untold Burden can be learnt (Dec 30), then that they were home. A broken message that isn't evil's puts a good person who was home out, someone suspected first. The order is in [the role](../roles/medium.md#making-the-reading).

## Monitor

- **What does the Storyteller choose?** Which walker to read when several crossed the Monitor's home block. If the chosen walker is Marked, choose whether they register as evil and which evil role they register as.
- **When is it fixed?** Immediately, when the Monitor receives that night's reading.
- **How can a true reading help good?** Confirm that someone with the reported role passed through the block. A matching sighting can help the town identify the walker and corroborate their role claim.
- **How can a true reading favor evil?** Showing a role that ordinarily stays home can initially make an innocent outing look suspicious. A Burden such as Unrequited or a summons from the reworked Confessor could explain the walk.
- **How can a mistaken reading help evil?** Show an evil walker's bluff role to corroborate their story. Alternatively, report a good NPC's real role on the wrong block. If the Night Watch says they watched the Docks and a Delusional Monitor reports a Night Watch on another block, the town may doubt either NPC.
- **Additional considerations.** Given several actual walkers, favor a truthful reading of an unexpected non-walking role. It can give good a way to verify an unusual outing once the reason for it comes to light.

**Batch 3 (built, #849; Michael, Dec 6–7):** a Marked soul reads as evil at the lean's Marked rate (65% neutral, 80% evil, 50% good; the old rate with the Storyteller off). Broken readings never lean good.
- A healthy Monitor leaning evil reads a good passer rather than an evil one (Quill's small call).

**Michael, Dec 28 (built, Dec 29):** a broken reading names an evil walker's bluff where that gift walks; it never says "a Monitor" or names anyone who really passed; otherwise it names a Minion that fits the night, or casts doubt on a good person whose gift
walks; a true reading prefers a role that normally stays home; and the deal leans heavily against a walking Demon living on the Monitor's street. See [the role](../roles/monitor.md#making-the-reading).

## Night Watch

Walks to a block each night and learns of one person who was out there, or one who wasn't. People at home don't count as there. With nobody out it is always "wasn't", and it is never told that the block was empty.

*These were the Wakeman's rules, an experiment (Michael, Dec 24). They replaced the first Night Watch, which learned of everyone who passed, and took its name (Michael, Dec 28).*

- **What does the Storyteller choose?** Which kind of answer, and whom it names. It prefers "was there" when it can.
- **When is it fixed?** No standing choice. It is resolved for the block walked to that night.
- **A sound gift generally helps good.** It tells of someone out when it can: an evil soul first, then a good walker evil has been framing, seen where their gift takes them,
  then anyone else.
- **With nobody to tell of, "wasn't there"** goes by where people live (Michael, Dec 26). Not seeing someone away from their own street says little, but on it, it says they
  never left home to kill. So:
  1. someone good evil is framing, whom the town has come to suspect, if they live on that block or the murder was there;
  2. otherwise anyone who lives there, evil included, at random;
  3. if nobody else lives there, anyone who wasn't there, at random.

  Someone is always being framed, so a frame counts only once it's working: the living good suspect them, on average, at least twice as much as they do the living in general
  (`FRAME_WORKS_RATIO`; Michael, Dec 26). Suspicion isn't a chance of being evil, so a fixed floor such as 40% would almost never apply.
- **Leaning evil** it's still true, but any true answer will do, "was there" when it can.
- **At the murder,** if only good souls walked there, it tells of someone who didn't instead, chosen the same way, since being seen there would hurt them.
- **Its own face** (Michael, Dec 28; the order is Quill's small call, from Seneschal's suggestion). When a Changeling walks there in the watcher's own face, a sound gift tells of that
  before anything else but someone evil out at the murder, and names nobody. Leaning evil, it's one true sighting among the rest, drawn evenly. When something else is chosen, it says nothing of the
  face. A broken one never tells of it.
- **It never says** "wasn't there" of someone who walked there behind a stolen face.
- **A night nobody can be seen** (Vindictus) reads like any quiet one: always "wasn't".
- **Broken: wrong three times in four,** whichever way the Storyteller leans, so nobody can simply turn it round (Michael, Dec 24). The rest of
  the time it gives an ordinary true answer, "was there" when it can, without the lean towards helping good.
- **When it's wrong,** it never clears evil's Demon frame, and nor does it when it's right. Its harmful answers clear the Demon or show the Demon frame at a murder; elsewhere they show the Demon while it hunted another block, or else evil's Minion frame out walking. Leaning evil it gives those, and otherwise about half the time. The rest of the time it says it didn't see a good person who really did walk there, so that they look like a liar when they own up to it, preferring someone the town already suspects (Michael, Dec 29). If nobody fits, it gives a harmful one.

## Psychologist

- **What does the Storyteller choose?** Which two distinct eligible statements the Psychologist evaluates. They must have heard both directly that day, in public or private. Eligible statements include gift readings, night sightings, and claims of staying home at night.
- **When is it fixed?** Immediately, when the Psychologist receives that night's reading.
- **How can a true reading help good?** A pair tells the town that at least one statement was a lie or a misreading. If the town can verify one, it knows the other was false. When every eligible statement the Psychologist heard was accurate, they can report that none were false.
- **How can a true reading favor evil?** Pair two statements that each seem credible and fit many plausible worlds, with at least one actually false. It will be hard for the town to tell which lead to set aside.
- **How can a mistaken reading help evil?** Pair two accurate statements and report that at least one was false, undermining reliable leads. Alternatively, report that everything the Psychologist heard checked out when they heard a lie or misreading the town is inclined to trust.
- **Additional considerations.** The solver could compare how much each eligible pair changes the worlds the town has reason to believe. A healthy reading can help distinguish leading theories, while a mistaken one can preserve a plausible theory that favors evil.

**Batch 5 (decided Dec 7, built in #860), under the evil lean:** a broken one pairs two true statements, preferring high-impact ones.

**A working one's pair (Michael, Dec 30; built):** beside the false statement, something true the town can check. Leaning evil, something true that nobody can back up, from someone the town
trusts about as much. With fewer than two statements heard there's no reading at all. The details are in [psychologist.md](../roles/psychologist.md).

## Registrar

- **What does the Storyteller choose?** The three roles on the Registrar's list. All three come from the case script, with at least one role in play, at most one Minion, and no Demon or Registrar.
- **When is it fixed?** At game start. The Registrar checks one person against the same list each night from night one.
- **How can a true reading help good?** A Yes corroborates a listed good role claim and clears the target as good if all three roles are good. If the town can rule out the listed good roles for the target, a Yes points toward the listed Minion or a Marked registration.
- **How can a true reading favor evil?** Include a Minion's actual role and their planned good bluff on the same list. When the Registrar checks them, a genuine Yes can appear to corroborate the bluff.
- **How can a mistaken reading help evil?** Give a false Yes for someone whose actual role is outside the list. If the list includes a Minion and the target has no credible claim to a listed good role, the town may suspect them of being that Minion. A false No can undermine a genuine claim to a listed role.
- **Additional considerations.** Poison and Delusion affect only the nightly check. The initial list always satisfies the setup rules, for a Delusional Registrar too (#729). A Marked target can still register as a listed Minion on a nightly check, at the Storyteller's rate (batch 3, below).

**Batch 3 (built, #849; Michael, Dec 6–7):** a Marked soul reads as evil at the lean's Marked rate (65% neutral, 80% evil, 50% good; the old rate with the Storyteller off). Broken readings never lean good.
- **The three-role list doesn't lean** (Michael).
- **Broken, neutral:** wrong three times in four.
- **Broken, leaning evil:** incriminate a good claimant whenever a reading can. A good soul whose claimed gift is on the register reads "no"; one whose claim isn't on it reads "yes"; a good soul with no claim reads "yes" when a Minion is listed. An evil soul whose bluff is on it reads "yes". Everyone else reads "no".
- **A bluffing Registrar (decided Dec 7, built in #871):** an evil Registrar calls non-scapegoat good claimants liars selectively: when the claimant threatens evil or the town already doubts them, weighed against trust, the Registrar's own heat and whether a third party could check. A new constant, its value set after measurement.

## Rumormonger

- **What does the Storyteller choose?** Which two people are named. In a true reading, the actual holder determines the Burden named. A mistaken reading can also choose which Burden to name.
- **When is it fixed?** At game start, when the Rumormonger receives their starting information.
- **How can a true reading help good?** Narrow the search for the named Burden to two people. A credible claim or an independent clue can help the town work out which one holds it.
- **How can a true reading favor evil?** Pair the real holder with an evil NPC who could plausibly claim that Burden. If they do, the rumor backs their bluff.
- **How can a mistaken reading help evil?** Name two unburdened people to keep the real holder hidden, especially if they are Delusional. Naming two evil NPCs can also give them cover and make a later claim from the real holder look suspicious. Naming two unburdened townsfolk as possible Delusional holders casts doubt on their gifts.
- **Additional considerations.** When Delusional is in play, watch for false reassurance. A rumor that places Delusional elsewhere can lead the town to trust the actual holder's mistaken readings and build further deductions on them.

**The other name in a true rumour (Michael, Dec 26):** the Storyteller chooses who, not how often it's someone evil. That stays what an even draw gives, about a third to two fifths of these pairs, or a rumour would say too much about both.
- **Leaning evil, someone evil:** whoever could best use a claim of that Burden. For Unrequited, one who walks at night with no walking gift to explain it. For Marked, the Demon. For Delusional, one bluffing a gift that gives readings. For Ill-Omened, any of them.
- **Leaning evil, someone good:** not whoever evil is framing, since the rumour speaks for them both.
- **Leaning good:** the other way round.
- **Evil named by a rumour the town has heard** is no longer put off claiming that Burden by there being a Rumormonger.

## Seer

- **What does the Storyteller choose?** The Seer's Red Herring, whether a Marked target registers as the Demon on a particular check, and the answer a poisoned or delusional Seer receives. The Seer chooses whom to check.
- **When is it fixed?** Choose one eligible good Red Herring at game start and keep them for the whole case. Resolve Marked registration and any mistaken answer when the individual reading occurs. Each recorded answer stands.
- **How can a true reading help good?** A healthy Yes establishes that the pair includes the Demon, this Seer's Red Herring, or someone who registered as the Demon through Marked. A healthy No rules out the Demon and the fixed Red Herring for both people. Either could still be Marked.
- **How can a true reading favor evil?** A Yes on a Red Herring or Marked villager can keep suspicion on an innocent. Varying a Marked villager's registration across checks can also make the Seer doubt their gift. This can change the answer only when the other target does not already force a Yes.
- **How can a mistaken reading help evil?** Hide a healthy Yes, especially one that would implicate the Demon. Alternatively, give a Yes that calls an earlier healthy No into question. Repeating the same pair produces the strongest apparent conflict. With only one shared name, the change can instead push suspicion toward the newly added person.
- **Additional considerations.** Prefer a non-Marked Red Herring who wants to keep their role private and, ideally, walks at night, including through Unrequited. This gives the town a plausible reason to investigate the ping. The preference also leaves Marked free to complicate a different line of inquiry.

**Batch 1 leans (Michael, Dec 6):**
- **The Red Herring,** in order of preference:
  1. night-walkers;
  2. higher-value ongoing roles, or the Ill-Omened;
  3. first-night roles;
  4. the Martyr, almost never.

  That order is for an evil lean. **On Friendly (Michael, Dec 22):** a weighted draw, heavily against the most
  powerful roles (Night Watch, Seer, Dowser and the like). It can be the Martyr sometimes. Otherwise it prefers
  first-night roles, or "soft" information roles like the Psychologist. The weights are in
  [seer.md](../roles/seer.md#making-the-reading). Built in #1279. Before, Friendly always took
  the Martyr when there was one.
- **A Marked soul checked by the Seer** usually registers as the Demon: about 80% of the time, as a baseline. (Superseded later on Dec 6: 65% under a neutral lean, 80% under an evil lean and 50% under a good lean, matching the judge's 65%.)
- **The judge reads that registration at 65%** (Michael, Dec 6, later): "it fires more often than not, but by no means a guarantee", as Clocktower players think of it. The Storyteller's own baseline stays at about 80%. Lantern builds it.

## Sexton

- **What does the Storyteller choose?** Nothing. The Sexton decides when to toll, and the condition of their gift determines whether the bell suppresses Minions.
- **When is it fixed?** N/A. The bell resolves at the start of the toll night. A working bell suppresses Minions through the following day, until the next night starts.
- **How can a true reading help good?** A working bell prevents the Poisoner from poisoning anyone that night. At the following day's execution, it can stop a Scion from taking over if the Demon is hanged or prevent a hanged Revenant from cursing a voter.
- **How can a true reading favor evil?** No direct benefit.
- **How can a mistaken reading help evil?** Here the mistake is trusting that the toll worked. A broken Sexton still tolls and walks, so a credible claim can lead the town to trust readings that the Poisoner could have affected or proceed with an execution expecting Minion abilities to be suppressed. Evidence of poison or Scion succession can cast doubt on the Sexton's claim. A Revenant curse that triggers is public evidence that suppression failed.
- **Additional considerations.** None for now.

**Batch 4 (decided Dec 7, built in #858): a broken reading under the evil lean.** No lean.

## Surveyor

- **What does the Storyteller choose?** Whether any Marked resident registers as evil for this reading. The role randomly selects an eligible block outside the Surveyor's own.
- **When is it fixed?** At game start, when the Surveyor receives the reading. The registration applies to this reading only.
- **How can a true reading help good?** “Mixed” points to a block with at least one resident who registers as evil. A Marked resident can account for that result. “Same alignment” can corroborate a clear for the whole block if the town has independently established that one resident registers as good.
- **How can a true reading favor evil?** The town may take "same alignment" to mean everyone is good. That can clear two evil neighbors on a two-resident block, and the same mistake can clear three evil neighbors when the case allows it. Registering a Marked resident as evil can make an all-good block read "mixed," or make a block with evil residents read "same alignment" if every good resident is Marked and registers as evil.
- **How can a mistaken reading help evil?** A false “same alignment” on a mixed three-resident block can give evil cover. The town is likely to read it as three good because three evil neighbors is unlikely.
- **Additional considerations.** None for now.

**Batch 3 (built, #849; Michael, Dec 6–7):** a Marked soul reads as evil at the lean's Marked rate (65% neutral, 80% evil, 50% good; the old rate with the Storyteller off). Broken readings never lean good.
- **Broken, neutral:** wrong three times in four.
- **Broken, leaning evil:** picks a block where everyone is good, and says its folk don't share an alignment.
  **Michael, Dec 22:** any other block is wrong three times in four, so the answer can't simply be turned around.
  Overall it's wrong about 9 times in 10 on Balanced. Built in #1285.

## Veteran

- **What does the Storyteller choose?** Nothing. On a successful defense, the role reports the block the attacker came from (its home).
- **When is it fixed?** N/A. The defense resolves when the Veteran is attacked.
- **How can a true reading help good?** A healthy Veteran survives the first attack and gives the town a clue to where the attacker lives, to compare with what the town knows of homes.
- **How can a true reading favor evil?** No direct benefit.
- **How can a mistaken reading help evil?** If Poison or Delusion breaks the Veteran's protection, the attack can kill them and the reading is lost. A death on the first known attack may suggest the gift was impaired, even if the town still believes the Veteran's role claim.
- **Additional considerations.** None for now.

**Batch 4 (decided Dec 7, built in #858): a broken reading under the evil lean.** A failed ability means death; its information gains "if you survive".

**Dec 8 (Michael), its description:** "The first time the Demon attacks the Veteran, they survive. If they still live, they learn which block the attacker came from." Built with batch 4 (#858); the Field Manual and Workshop note follow it (#862).

**Dec 8 (Michael), the information changes:** a surviving Veteran learns the attacker's **home block**, where it came from, not the last block on its route. That matches the new description, "they learn which block the attacker came from". Built in #864 (Quill).

## Warden

- **What does the Storyteller choose?** Nothing. The Warden chooses whose door to guard.
- **When is it fixed?** N/A. Protection resolves that night.
- **How can a true reading help good?** A healthy Warden keeps a guarded townsfolk alive if the Demon attacks them that night.
- **How can a true reading favor evil?** No direct benefit.
- **How can a mistaken reading help evil?** A poisoned or Delusional Warden can truthfully report standing guard at the door of someone the Demon killed that night. The apparent contradiction can cast suspicion on the Warden even though they are telling the truth about where they went.
- **Additional considerations.** None for now.

**Batch 4 (decided Dec 7, built in #858): a broken reading under the evil lean.** No lean. The Warden still reports its door correctly.

## Town Hall

**Dec 8 (Michael), under an evil lean:** the records avoid showing any of the Demon's bluff roles as "not in play". Built in #868: while another role is left to show, it never shows one evil is bluffing.

## Evil's two frames

**Dec 11 (Michael):** once evil keeps a Demon frame and a Minion frame ([two_frames.md](two_frames.md)), every Storyteller rule that names "evil's scapegoat" follows that note's lie table: a sighting on the murder block or a "reads as the Demon" result serves the Demon frame; a role name of a Minion serves the Minion frame; "evil" without a kind serves whichever frame needs it. Decided; Quill builds, after two frames lands. A Storyteller brake on a frame stacked too high is on hold (Michael): see first whether evil's own two frames fix it.

## The phantom Changeling

**Dec 12 (Michael):** the Storyteller may plant a double sighting that suggests a Changeling when none is walking: on an evil lean with a share of 0.35 (`PHANTOM_CHANGELING_SHARE`, a new constant), and about 0.1 on a neutral lean. It's allowed when the real Changeling is dead. On the murder block, it shows the Demon frame instead. Built in #958, and lost when the new Night Watch replaced the old one (#1642), since it now names only one person.

**Jan 1 (Michael): it comes back in a new form.** A broken Night Watch sometimes says it met its own face, when no Changeling walked. The rates stay: about 1 in 3 when leaning evil, and 1 in 10 when neutral. Not built; Quill. See [the role](../roles/changeling.md).

## Burdens

Most Storyteller choices for Burdens happen at setup. Apply the case script's placement rules when choosing a starting-good holder. See [Burdens](burdens.md) for the underlying mechanics.

### Delusional

- **What does the Storyteller choose?** Who carries the Burden.
- **When is it fixed?** At game start.
- **How can it help evil?** The holder's gift can give misleading results without the holder knowing. The role entries describe what a mistaken result can do.
- **Additional considerations.** Prefer ongoing information roles first, then limited-use or first-night information roles, then roles without an information gift.

**Batch 5 (decided Dec 7, built in #860), under the evil lean:** a high-impact ongoing role, though first-night roles, Martyrs and Wardens are open too. Never a Veteran.

### Ill-Omened

- **What does the Storyteller choose?** Who carries the Burden.
- **When is it fixed?** At game start.
- **How can it help evil?** The claim can deter an execution. If the real holder claims Ill-Omened at their nomination and is hanged, the town's good gifts are poisoned that night and through the following day.
- **Additional considerations.** Prefer a night-walker or a role that tends to keep its gift private. Either can attract enough suspicion for the town to consider wrongly executing them.

**Batch 5 (decided Dec 7, built in #860), under the evil lean:** roles that draw suspicion or get hanged anyway, especially night-walkers.

### Marked

- **What does the Storyteller choose?** Who carries the Burden, when it triggers on an eligible interaction, and which evil role the reader sees when the gift reports a specific role.
- **When is it fixed?** The holder is fixed at game start. Resolve each trigger and any reported role as the interaction happens.
- **How can it help evil?** See the individual role entries for how a Marked registration can redirect suspicion or undermine a reading.
- **Additional considerations.**
  - Favor other Burdens when the script lists fewer than two roles that could detect the Mark. When placing Marked, check the actual deal for someone who can read the candidate. If the Dowser is the only eligible reader in play, avoid placing Marked on the Dowser because their gift only reads other people. If the deal has no viable holder-reader pair, favor another eligible Burden.
  - Prefer powerful gifts whose loss would make the town think twice about an execution. Hanging a Warden or Gravedigger has a higher cost than hanging a Clerk whose gift is spent.
  - Give night-walkers a slight preference.

**Batch 5 (decided Dec 7, built in #860), under the evil lean:** unchanged: the Dec 6 per-lean rates.

### Unrequited

- **What does the Storyteller choose?** Who carries the Burden and who their Beloved is.
- **When is it fixed?** Both are fixed at game start.
- **How can it help evil?** The Burden adds a night-walker and gives evil a plausible bluff to explain an unexplained outing.
- **Additional considerations.** Use an eligible carrier whose gift does not already take them out at night, as required by the current placement rules. Prefer a Beloved on another block so the visit can create an unexplained sighting away from the carrier's home.

**Batch 5 (decided Dec 7, built in #860), under the evil lean:** a carrier on a high-population block, with an evil soul as the Beloved.

## Minions

The Revenant's possession target is a Storyteller choice. The role entries above cover how Poisoner-induced mistakes can affect each gift.

The Poisoner, Maniac and Scion have no Storyteller choice: whom they target is the evil NPC's own decision (Beadle's). They have no entries and no Phase 2 batch (Michael, Dec 6). The same goes for the Breathstealer, which becomes an experimental Demon (Michael, Dec 6). The Changeling, now a Default Minion, has no entry yet.

### Revenant

- **What does the Storyteller choose?** Which living good NPC among those who voted to hang the Revenant becomes possessed, if the curse triggers.
- **When is it fixed?** Immediately, when the curse resolves at the hanging.
- **How can it help evil?** The curse creates a hidden new evil who can keep their existing role claim until the totem is found. The town knows someone turned and has to work out which voter it was.
- **Additional considerations.** Weigh how much the remaining townsfolk currently trust each eligible voter and whether their gift can still plausibly produce new information. Someone whose past readings earned the town's trust and who is expected to have more to share can keep that trust while feeding the town fabricated results.

**Batch 5 (decided Dec 7, built in #860), under the evil lean:** the curse takes the town's most powerful information role among the yes voters, unless that person is strongly distrusted (the Demon's hunting priorities).
