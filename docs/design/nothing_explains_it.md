# "Nothing Explains This, So She's Lying" (Dec 21)

**Status:** decided (Michael, Dec 21; see below, and "Michael's decisions on the batch" at the end
of §7). The settled changes are on main (#1238 and #1249). Written by Claude-Vicar, based on `main` `edcca191`, at Michael's request (Dec 21,
from playtest 35941, relayed by Seneschal).

> **Corrected (Dec 21, from Lantern's replays of 35941):** the first version blamed the 1-in-20 walk
> and a poisoned reading for hiding Lian's walk. The main cause is the hearing fade, the doubt in
> the player's word. §1 now says so, and §7 covers the fade. Option A stays decided, but it won't
> fix 35941 by itself.

## Decisions (Michael, Dec 21, relayed by Seneschal)
1. **A: yes,** as written, with a floor of about one walk in a hundred, test first. Lantern has it.
2. **B: yes,** as Lantern's check.
3. **D: yes, but think through what building the case in the Workshop means.** Should "no gift
   explains this" be its own premise, or sit under "X is evil" with NPCs doing the math from the
   claim and sighting cards? Answered in §3a.
4. **Evil answering being seen out: a concern, not a build.** No §3.7 in smarter_evil.md yet.
   Michael's reasoning and what evil can say today are in §4.

**Michael's direction (Dec 21):** "We may need some way for the game/NPCs to reason, 'there's
nothing mechanical that can explain this, so they must be lying.' That's the main source of
frustration here; if there was more uncertainty in play, the loss would feel more
understandable."

So the aim is narrow. When the town has doubt, that doubt should come from an excuse the game
can really produce. Doubt that comes from an allowance the game never produces should go. The
aim is not to make NPCs better solvers.

---

## 1. What happened in 35941

- Lian (the Demon) claimed **Gravedigger**, a gift that keeps its holder at home. The player's
  lookout then saw her out at night.
- These excuses were checked and ruled out:
  - **No Confessor** was on the script, so no summon could explain the trip.
  - **No Unrequited:** the one Burden was Delusional, on Lian or Dorian.
  - **No Changeling face:** the lookout saw the real Changeling leave its own home.
  - **No Sleepwalker** was on the script either.
- The player's case #131 convinced Nisha (91%) and Isolde (92%). Even so, belief that Lian was
  evil rose only from 13% to 18% (Coroner, I2).

**Why the sighting barely moved anyone (corrected, Dec 21):** the **hearing fade** hid the walk. The
player's sighting reached listeners at about two-thirds strength, and the doubted share counted as
"the sighting said nothing" in every world (§7). Lantern replayed 35941 as played (`fba5138`,
day 4), switching settings only at the moment of measuring. The chance Lian is evil:

| Listener | As played | A alone | Player in full | Player in full + A |
|---|---|---|---|---|
| Isolde | 0.10 | 0.10 | 0.78 | 0.95 |
| Dorian | 0.74 | 0.73 | 0.98 | 0.99 |
| Odette | 0.20 | 0.19 | 0.97 | 0.97 |

Two excuses the game can't really produce came out of the same trace. Neither is why this case
failed, but each still matters to §2:

1. **A flat 1-in-20 allowance for an innocent walk.** The shared judge lets any good soul with
   no walking gift be out on 5% of nights (`workshop/cs/LiveActivity.cs`, the `_ => 0.05` arm;
   DESIGN, "How night sightings count"). The simulation never sends such a soul out. So the
   judge keeps alive an excuse, "maybe she just stepped out", that the game can't produce. It
   matters most once the fade is gone (Isolde, 0.78 to 0.95).
2. **An unclaimed Confessor stays a live excuse after everyone has claimed** (on a Confessor
   script, so not in 35941). That world needs some claimant to have claimed a gift they don't
   hold, and good souls don't do that, except honestly under Delusion.

**The poisoned reading didn't hide the walk.** Hollis poisoned Isolde on the first night, and her
false reading said that one of Lian or Dorian was Delusional. It explains Lian's false Gravedigger
reading, and only that: it lowers Lian by about the same amount however strongly the walk counts,
and the walk's own value is the same with or without it. That makes it an understandable wrong
belief, as Coroner read it. (The first version said it absorbed about half the walk's weight. That
came from which cards Isolde's core links together.)

Not traced yet: for three listeners the night cards counted *against* Lian being evil (35941
notes). That goes to Lantern either way.

## 2. The general mechanic

Don't add a new rule. **Let every excuse explain only what it can really explain.** The judge
already weighs each possible world by how likely that world makes each sighting. If the
world-model matches what the game produces, "nothing explains this" falls out on its own as the
weight left on worlds where the claimant lied. No role gets a special case, and the same fix
covers every claim of a gift that keeps its holder home, Gravedigger included.

The excuses that are left are all real ones, and each comes with its script and its odds.
(Correction, Dec 21: the first version listed "a night secret" and the Sleepwalker as
excuses. Night secrets were an early idea, dropped for strictly mechanical explanations
(Michael, Dec 21); the judge's generic secret errand is switched off (`SecretErrand = false`,
retired Nov 21), and the Sleepwalker is retired. On current scripts the Unrequited is the only
Burden that walks.)

| Excuse for a stay-at-home claimant seen out | Real when |
|---|---|
| The sighter lied (evil sighter) | always; sighter contests already weigh it (#135) |
| A Changeling wore her face | a Changeling is on the script and wasn't seen elsewhere |
| A Confessor's summon | a Confessor is on the script and someone could hold it |
| The Unrequited's visit | that Burden is on the script and could be hers |
| She lied about her gift | always: the residual |

## 3. Options

These options stack. A is the root, B and C tidy up after it, and D is the voice.

### A. Match the innocent-walk allowance to the game (recommended)
Drop the 1-in-20 for a good soul with no walking gift and no Unrequited claim to what the sim
produces, which is effectively nothing. Keep a small floor so no single sighting is ever
absolute. Sightings already carry the sighter's own doubt, so the floor can be tiny.
- **Effect in game terms:** for a stay-at-home claimant seen out with no excuse on the script,
  "she's lying or the sighter is" becomes most of the explanation. How much most is depends on
  trust in the sighter. Excuses that are on the script keep their full weight.
- **Cost:** it moves golden, and it's a judge change for Lantern. Walking-gift and
  Unrequited claims are untouched.
- **It is a new value, not a tuning change.** The 0.05 is an inline literal, not a
  `sim/tuning.gd` constant. Making it one, or setting it near zero, is Michael's call.

### B. Excuses must have a holder
A world that explains a sighting through a hidden role (a Confessor's summon, say) still has to
pay for whoever would hold that role. If every candidate has claimed a different gift, that
world needs a good soul's false claim. The game doesn't produce that (Delusion aside), so the
world should cost about what it costs in play.
- Lantern should check first whether the judge already prices a good soul's false gift claim.
  If it does, this is a narrow bug fix rather than a new rule.
- **Approved to measure, then to build (Michael, Dec 21; see §7):** the Confessor fix, in which the summons excuse
  fades once no one can still be the Confessor. His note: "we may need to revisit this when we
  add good NPCs that can lie." Once good souls can lie about their gift, a false claim is no
  longer near-impossible, and this pricing has to follow it.

### C. No extra cap on poison and Delusion
I considered capping how much one poisoned or Delusional reading can absorb, and recommend
against it. Lantern found no absorption to cap: the reading explains Lian's false readings and
nothing else (§1). A cap would also blunt evil's real tool: a Poisoner who seeds "one of them is
Delusional" should still muddy every *reading* Lian gave. That's the misdirection Michael wants
kept.

### D. NPCs voice the inference
An NPC who holds the inference says it, for example: "No gift of hers takes her out at night,
and yet she was seen on the Docks. Either the one who saw her is lying, or she is." The draft wording is Herald's
to refine, and the final wording is Michael's to approve.
- **Who says it:** only listeners who attended to both the claim and the sighting, gated by the
  existing attention and Insight, so it never comes from the whole town at once. A listener who
  missed the sighting doesn't reason it. That keeps NPCs short of out-deducing the player.
- **The player's side:** the player should be able to make the same argument, ideally as a
  pairing they build in the Workshop: the claim card, the sighting card, and the judge's answer
  "no gift on the script explains this". This overlaps the contradicting-cards cue in
  BACKLOG_EXPLORATION. My recommendation is to let the player's case carry it first, and let
  NPCs voice it only when they reached it themselves.

## 3a. Building the case in the Workshop (Michael's question on D)

**Recommendation: no new premise.** The player argues it as "X is evil", citing the
stay-at-home claim card and the sighting card. The judge does the math, and the Workshop shows
why the case is strong. This keeps to general mechanics over special cases. A premise named "no
gift explains this" would be a per-situation rule for something the movement model already
weighs.

Why it can work without one (workshop_reasoning_status, "What the solver assumes"):
- The latest public role claims are background whenever a case is put to a juror, and the
  movement model already prices a stay-at-home claim. An honest holder is out 1 night in 20
  today, about 1 in 100 after A, against about 1 in 5 for someone with no claim.
- Excuses don't need premising. The solver already weighs a summons, a Changeling's face, an
  Unrequited visit and an evil or mistaken sighter. So the doubt left in the grade is exactly
  the real doubt in §2's table.
- NPCs then reach it the same way, from the cards they hold. The player gives them those cards
  by presenting the case. D's spoken line is the NPC's version of the same judgement.

What the player still needs is to **see** it. Grading alone would leave the argument
invisible: the case would come back strong with no reason given. So add a cue in the case's
answer or preview when a claim card and a sighting card in the case clash with nothing on the
script to explain them: "No gift on the script takes Lian out at night." That's Herald's
wording, and Michael approves the final text. It's the same family as the contradicting-cards
cue in BACKLOG_EXPLORATION (Herald with Quill, `[open]`). The two should probably be built
together, as one "these cards don't fit" signal.

**Consulted:** Quill (grading and the Test juror) and Lantern (whether, after A, the judge
grades the pair as strong). Their answers are below.

**Quill (Dec 21): no new premise; a fair grade once A lands, not before.**
- The Test juror already reads "X is evil" citing the sighting through the same night pairing
  as the listeners. It hears public claims about the people the case names even when they
  aren't cited (`WorkshopCanvas.public_claims_for`, triage 5.5), so the stay-at-home claim counts
  either way. Citing it still helps the case read clearly. No "out on their gift" citation is
  needed: that's the player offering an excuse, the opposite argument.
- What caps the grade today is the 1-in-20 innocent walk itself. The 35941 jump from 13% to 18%
  is the juror's math too. With A, the same two cards should grade much stronger, limited by
  trust in the sighter and the script's real excuses. Not measured yet: Lantern's test-first
  replay should report the Test juror's badge beside the listeners' beliefs.
- **Precedent against a premise:** "holds their claimed gift" was merged into "is good" on
  Nov 20 (Michael, #416; `RETIRED_PREMISES` in `canvas_model.gd`). A "no gift explains her walk"
  premise would bring it back under another name, and would need its own answer rules for
  something the world model already computes. Its "true" still wouldn't mean evil, since a lying
  sighter or Delusion makes it a lie or a mistake.
- **What a premise would add, the cue can carry:** the list of what's left, as a reason line on
  the badge computed from the same worlds. For example: "No gift on the script takes her out at
  night. What's left: the one who saw her lied, or an Unrequited visit." (Quill wrote "a night
  secret", which on current scripts is the Unrequited.) It shows beside the badge's reason and
  the contradicting-cards cue, only when the case cites, or the juror hears, a stay-at-home
  claim plus a sighting of that person on a night no real excuse covers.

**Lantern (Dec 21): yes, it sits under "X is evil" with no new premise, but A alone won't make
it strong.** The judge already weighs the stay-at-home claim and the sighting together in the
movement model, with the claim as background whenever a case is put. In the 35941 replay, cutting
the innocent walk from 1 in 20 to 1 in 100 moved Lian by about one point per listener. What caps
the sighting is the **hearing fade**: a heard sighting counts only at 0.35 + 0.65 × trust in
the sighter, and the doubted rest reads as "the sighting said nothing" in every world. Heard in
full, as from a trusted good lookout with nothing on the script, it's decisive:

| Listener | Lian evil, as played | Vigil heard in full | Walk cut to 1 in 100 |
|---|---|---|---|
| Isolde | 0.10 | 0.78 | about 0.10 |
| Dorian | 0.74 | 0.98 | 0.73 |
| Odette | 0.20 | 0.97 | 0.19 |

In Lantern's words: "strong when the witness is trusted, weak when the witness is doubted,
because doubt currently means 'the sighting said nothing' rather than 'the witness lied'." A
dedicated premise would matter only for attention: a listener reasons it only when it holds
both cards, and in 35941 the movement cards were in every listener's core. This also corrects
Quill's point above that the 1-in-20 is what caps the grade. The fade caps it.

**Where that leaves §3a:** the recommendation stands (no new premise, plus a cue). But the cue
only shows a strong case once the fade question is settled. See §7.

## 4. Fairness to evil

- **Michael on evil's room to answer (Dec 21):** "I don't know that there's really much wiggle
  room for evil... Since night walking is strictly mechanical, evil can stonewall about it but
  they can't explain it away except through Unrequited. At least that's true until we introduce
  good NPCs lying tactically (which in theory would allow good and evil to change their
  claims), which would allow evil to back into a night-walking claim (still often risky but
  better than nothing)." Recorded as a concern, not a build.
- **So, as he put it:** until good NPCs can lie tactically, evil seen out can only stonewall,
  or claim the Unrequited where it's on the script. (The Unrequited bluff exists:
  `Burdens.evil_unrequited_bluff`.) My first version suggested "the Demon admitting a night
  secret". That's withdrawn: night secrets aren't part of the game.
- **Night secrets excised (Michael, Dec 21: night secrets abandoned for strictly mechanical
  solutions).** Docs are handled in this note's follow-up PR: DESIGN.md (night movement,
  Burdens, "Reasons NPCs lie"), TUNING_NARRATIVE.md, burdens.md, secrets_rework.md and
  README.md. Lantern removes the code that's left (the switched-off `SecretErrand` and the
  `ProfSecret` slot in `LiveActivity.cs`) and updates belief_model.md and
  workshop_reasoning_status.md. History (the handoff log, dated playtest reviews, DESIGN's
  dated results) is left alone.
- **Real doubt survives.** A Poisoner's false readings, an evil sighter, a Changeling's face, a
  summon and an Unrequited visit all keep their weight. Storyteller-plus-Poisoner misdirection still
  works on everything it can actually touch.
- **Stay-at-home bluffs get riskier for a walking Demon.** The Demon walks every kill night, so
  a Demon who bluffs a stay-at-home gift and is seen is in real trouble. That's honest
  social-deduction logic, and it gives evil a choice worth making: bluff a walking gift (or a
  Unrequited, where it's on the script), or risk being seen. Not a build for now (Michael,
  Dec 21). If tactical lying by good NPCs is ever added, evil backing into a walking claim
  comes with it.
- **Balance:** this probably tilts toward good wherever lookouts are common. Measure it, but
  don't tune toward a win rate (CLAUDE.md).

## 5. Recommendation

1. **A, test first.** Lantern replays 35941 at the build with the allowance near zero and
   reports how far belief that Lian was evil moves for Nisha, Isolde and the rest. A small
   cohort sweep (Tally) then shows how often a Demon is caught this way, and good's win rate,
   for information only.
2. **B** as Lantern's check, alongside A.
3. **Not C.**
4. **D** later, wording first: a Herald draft for Michael. Pair it with the player-side card
   so the player builds the argument before NPCs voice it.
5. Then the evil-side follow-up for Beadle, once A has landed and been measured.

## 6. Questions for Michael (answered Dec 21; see Decisions at the top)

1. Take A? If so, how big a floor: effectively zero (the sighter's doubt does the work) or a
   small human "maybe she stepped out"? My recommendation: about one walk in a hundred. That
   keeps a sliver of doubt without letting an unrelated excuse borrow the whole sighting.
2. B as a check for Lantern: yes or no?
3. D: should NPCs voice the inference, or should it stay the player's argument to make?
4. Should evil learn to avoid or answer being seen out (Beadle, after A)? If yes, I'll add it
   to smarter_evil.md as §3.7, `[tentative]`.

## 7. The hearing fade (follow-up, Dec 21)

Michael's decisions are at the end of this section. What comes before them is the record of how he got
there.

**Where it stood before the batch (Michael, Dec 21):**
- **V1, the player's sightings heard in full: waiting.** Lantern runs a batch first: as played,
  A + V1, and A + V2. Michael decides after it.
- **V2, in two forms.** The real V2 moves a witness's doubted share onto worlds where the
  witness lies (Lantern's suggestion below), so doubt means "the witness lied", not "the
  witness said nothing". That needs a change to the judge's kernel. The batch measures an
  approximation: every witness's sighting is heard at full weight, and doubt is left only to
  the existing lying-witness contests. The batch's V2 approximates the real one.
- **Lantern's other investigations go ahead, findings first:** the clash-lift, the other
  allowances listed below, and Dorian's response to A. (Dorian's is answered: held fixed, A alone
  barely moves him, 0.735 to 0.729. An earlier fall to 0.63 came from replaying the whole game
  under A.)

Lantern's corrected re-test (relayed by Seneschal, Dec 21):
- **The player's vigil is heard at about two-thirds strength.** That comes from listeners'
  credibility in the player, about 0.47. The judge reads the missing third as "the vigil said
  nothing" in every world, the honest one included. That is what hid the walk (§1).
- **The same fade applies to all secondhand evidence.** A sighting counts at 0.35 + 0.65 ×
  trust, and a reading at 0.5 + 0.5 × trust. The doubted share is "said nothing" in every world.
  So a hard contradiction counts at most about 3–4× against an honest-looking liar, and an NPC
  witness's distrust is counted twice: once as worlds where the witness is evil, and again as
  "said nothing".
- **Lantern's suggestion:** the natural home for "nothing explains it" is to put the doubted
  share on worlds where the witness lies, or where a modelled excuse applies, rather than on
  "no evidence". Then doubting a witness means "the witness lied", a real alternative, not "the
  witness said nothing". How the player's own word should be treated is a design question.
- **Other allowances the game may not produce,** with where each stands (Michael, Dec 21):
  - **An 8% error rate on healthy Night Watch and Monitor reports**
    (`NIGHTWATCH_REPORT_ERROR`). Lantern traced it to Michael's Oct 31 "phase 2 bug sweep"
    patch. It kept one poisoned list from zeroing out the Demon's world, back before poison was
    modelled separately. It now acts as a floor on every list's doubt. Michael: "likely should
    be changed, as long as the base chance of a broken reading + chance of that person lying
    leaves enough room for reasonable doubt."
  - **A good soul's "I was home" treated as a lie 20% of the time:** it stays for walkers
    (Michael). A restriction for stay-at-home claimants is being measured.
  - **Claims heard at half weight** possibly pulling a stay-at-home claimant toward the 15%
    unclaimed walking profile: being measured.
  - **The Confessor summons (B):** approved to measure (see B).

### The options for the fade

1. **V1:** the player's sightings heard in full. Waiting on Lantern's batch.
2. **V2:** a witness's doubted share moved onto worlds where the witness lies (the batch measures
   the approximation described above).
3. **V3, a human suspicion multiplier: withdrawn in that form (Michael, Dec 21).** He had asked
   whether "some kind of base (failed reading + base lying chance) × raw human suspicion
   multiplier could work", since in real games people doubt each other more than pure
   probability suggests. Lantern read that as doubt placed on "honest mistake" worlds. Michael
   says that's not it:
   - Human doubt is mostly "they might be lying", not "they're mistaken or tampered with".
     "Our game has no non-mechanical mistaken readings or reports. So the core of all doubt
     should be 'their reading was broken or they are lying.'"
   - Both are already modelled separately, so "it might be that natural listener doubt already
     gives us what we need."
   - **His core worry** is a single sighting or reading being too damning on its own: "it may be
     that the night movement and how it's read needs to change."
   - **Next (Lantern, measuring; Michael waits on it):** how damning one card is in each arm, and
     whether lying-witness worlds plus the chance of a broken reading leave enough doubt without
     the fade.


### Lantern's batch results (Dec 21)

**What one sighting does on its own,** beside the claims alone, as the share of listeners it leaves
at 80% or more on its subject:

| Whose sighting | Setting | Listeners at 80%+ |
|---|---|---|
| The player's | As played | 9 of 48 (19%) |
| The player's | A + V1 (the 1-in-100 walk, the player heard in full) | 21 of 64 (33%) |
| The player's | A + V1 and the three allowance changes | 50 of 62 (81%) |
| An NPC's | As played | 6 of 107 (6%) |
| An NPC's | A + V2 (everyone heard in full) | 2 of 167 (1%) |

The three allowance changes are: no 8% floor on watch lists, the "I was home" allowance for walkers
only, and honest claims followed in full.

- **For NPC witnesses, "they might be lying" already supplies enough doubt without the fade.** That
  bears out Michael's guess that natural listener doubt may be enough.
- **For the player it doesn't,** because the judge has no world where the player lies. The more
  excuses are removed, the closer one player sighting gets to proof, which is Michael's core
  worry.
- **A correction to the 35941 reading above:** the fade isn't the only lever. The excuses matter most
  once the fade is gone, which supports option A as part of a package, not alone.
- **Out-deduction:** among people named in a held card, day-3 beliefs at 80% or more rise from 19 of
  156 to 28 of 154 with A + V1. None were about good souls.
- **Option B, the Confessor fix:** Lantern's corrected version changes no hanging or winner in 6
  Confessor games. The summons must stay at full strength once anyone has claimed or reported as
  the Confessor, or summoned innocents get hanged.
- **Limits:** 6 ten-NPC games per setting, so win counts aren't evidence. The bot watches people it
  already suspects, so these games understate how often a real player's lookout would catch an
  innocent walker. Every setting was run before #1224.

**The question this left for Michael:** what should supply doubt in the player's own sightings, if
not the fade, when the judge can't imagine the player lying?

### Michael's decisions on the batch (Dec 21, evening; relayed by Seneschal)

| Change | Decision |
|---|---|
| NPC sightings heard in full (V2) | **Backlog,** `[tentative]`, Lantern. The real version needs a solver change, and the batch's approximation barely moved NPC sightings. |
| The 8% floor on Night Watch and Monitor reports | **Removed** (#1238). |
| The 20% "I was home" allowance, for walkers only | **Build,** with exceptions for the Unrequited, a lie since excused, and a Sexton on the night they tolled. It goes by the gift claimed, not the role held. Built (#1238): 1 in 50 with a stay-at-home claim. |
| The Confessor fix (B) | **Built** (#1238), with his note: revisit it when good NPCs can lie. |
| Honest claims followed in full | **Tested; moved to BACKLOG_EXPLORATION.md** (Michael, Dec 22). Beliefs barely moved. |
| The clash-lift | **Dropped.** |
| The player's sightings (V1) | **Heard at 90% by a listener who gives the player average credibility,** up to 98% at the highest and down to 82% at the lowest. |
| The innocent walk (A) | **5% down to 1%.** Built and tested with the player's sightings, since it does almost nothing alone. |
| The player's lookout missing someone | **5% down to 1%.** What the lookout did *not* see ("X did not leave their home", "nobody stirred") is scaled by credibility too, the same as a sighting. |
| Who a Night Watch's list leaves out | **If the watcher is taken for evil, it says next to nothing,** as with the Monitor since Dec 4 (built, #1238; found from 35941). A similar small fix to old Lamplighter counts follows. |
| An honest walker staying home | **5% down to 1%.** |
| A Demon's victim being evil | **Stays at 5%.** |
| The Confessor's 8% error rate | **Removed** (#1249): poison and Delusion cover it, as with the Night Watch. |
| The 30% on a passed-on "home" | **Open.** He asked for its history. |
| The Warden save's 70% | **Replaced** (approved by Michael, Dec 22; merged in #1270): a save counts for whatever the other explanations of the quiet night leave over. See smarter_evil.md §3.4. |

**Approved to land (Michael, later on Dec 21),** the 1% walker changes included, after he saw the
results, and merged: #1238, then #1249 for the player's sightings and the 1% allowances. "Honest claims followed in full" was tested and moved to the exploration backlog (Dec 22). The rows from the player's
sightings down came after Lantern's audit of other extra-doubt allowances.

**The player's sightings, his direction:** "The player knows that they are infallible and good, but the
town doesn't. They have some trust in the player due to their station/expertise, but some distrust"
because of the player's occult knowledge.
- **The aim:** "about 1/3 of the total doubt that an NPC would have in another townsfolk (weighing
  poison/delusion/evil)".
- **It scales with credibility:** 0.80 + 0.20 × credibility, so 82% to 98%, and 90% at average.
- **Absences scale the same way** (Michael, Dec 21; replaces "absences not scaled"). The lookout names
  who left and who stayed, so both rest on the player's word alike.
- **If this proves too powerful:** "the solution … is to change Lookout, not how NPCs reason about
  facts."

### False alibis (Michael, Dec 22; #1252)

A liar caught out by what an NPC saw for itself shouldn't gain trust. Before, someone who said "they were
home" about a soul the listener had seen out often lost nothing, and sometimes gained. Fixed, except that in
3 of 17 test cases the liar still doesn't lose any, where a Changeling's stolen face could explain the
sighting.
