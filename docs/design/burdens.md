# Burdens: the secrets rework, scoped (design note)

**Status: prototype stage 1 started (Michael approved, Nov 20), on `mock/burdens-slot`,
which never merges. The design questions are answered (sections 1 to 9).** Written by Claude-Vicar from a talk with Michael on Nov 20. It
builds on [secrets_rework.md](secrets_rework.md), which keeps the earlier reasoning: the two
kinds, the Saint and Baron worked examples, confidants and plain folk, and Argon's review.
Where the two disagree, this note is the newer one.

---

## 1. Decided so far (Michael)

- **"Secrets" become "burdens"** (Nov 20). The word contrasts with "gifts": a gift is what
  someone can do, a burden is what weighs on them. It covers things nobody hides, such as a
  hanging penalty. It's the player-facing name; code keeps "secret". NPCs name the specific
  burden ("I don't sleep easy"), never "my burden".
- **The script** (Nov 20):
  - **At most one hidden burden per script, and none is required.** A hidden burden is one
    its holder doesn't know about.
  - **What the script shows** (clarified Nov 20). As now, it lists up to four *possible*
    burdens, with the hidden one marked as hidden. The first slate's base script lists:
    Delusional (hidden), Marked, Unrequited, Ill-Omened.
    - It also says how many burdens are in play.
    - It doesn't say which one, or whether the one in play is the hidden one.
    - So if a good townsperson is secretly Delusional, nobody can claim the burden truthfully
      (only a Rumormonger or a Chronicler can point at it), and evil has more room to bluff.
      Evil doesn't know that either, so a bluff is always a risk. It can infer it, though:
      its chance of bluffing a burden rises as the days go by without anyone claiming one.
  - **Every other burden is known to its holder,** who doesn't volunteer it but doesn't really
    hide it either. Only the hidden one is enumerated by the judge.
  - **For now, both town sizes (7 and 10 NPCs) carry one burden.** It may or may not be the
    hidden one.
  - **A Baron-like Minion could add only known burdens.** That's out of scope for the first
    pass: no such Minion is planned.
- **Still standing from Nov 18** ([secrets_rework.md](secrets_rework.md) section 2):
  - every burden is unique: at most one holder per game, so a second claim means someone is
    lying;
  - good NPCs may lie about their gift, but only with a reason.
- **A burden holder is always good** (Nov 20). Evil can now bluff a burden, but a bluff is
  only a bluff. So the gifts that learn about secrets (the Rumormonger, the Chronicler's trio,
  and the role checks) stay as they are: they still confirm a real holder.
- **The Muddler is cut** (Nov 20).
- **Names** (Nov 20): **Carouser** is locked in, and **Ill-Omened** is settled for the
  hanging-penalty burden.
  - Set aside for Ill-Omened: Plagued, Omen, Haunted (too close to the Revenant), Forsaken,
    Sinless, Innocent (clashes with "innocent" meaning good), Beloved (collides with
    Unrequited).
  - Carouser's alternatives were Boon Companion, Reveller, Tippler and Barfly.
- **Scope** (Nov 20):
  - plain folk are a separate question;
  - the room freed in the solver most likely goes to larger towns.

## 2. The slate

### 2.1 The first slate (Michael, Nov 20)

| Burden | Kind | What it does, in short | Who it tends to help |
|---|---|---|---|
| **Delusional** | hidden | Stays exactly as built: the holder's gift gives false readings and the holder doesn't know. | evil |
| **Marked** | known | Kept as built (may read as evil to gifts), but the holder now knows. | evil, through the bluff |
| **Unrequited** | known | A one-sided infatuation with one person, who may be evil. Visits that person's home at night, and takes more to be swayed against them. | evil, if the beloved is evil |
| **Ill-Omened** | known | Hang them (after a claim at the nomination) and every good person is poisoned until the start of the next night. Evil is unaffected. | evil; its bluff is the risk to watch |

The test for each burden: on balance, it either helps evil a little or gives evil a bluff
worth making. Michael's read of the old set fails it twice: the Sleepwalker was too weak for
evil, and the Lovers too helpful to good.

**Delusional:** odd readings that are never explained, because the holder doesn't know. It
never reveals.

**Marked** (Nov 20). Its disclosure is tiered, like other disclosures:

| How it comes out | Share |
|---|---|
| announced publicly | about 15% |
| shared privately with a trusted NPC, or with the player (one tier, trust-based) | about 40% |
| held until the holder is nominated or named in an evil reading | about 45% |

- **Private sharing is trust-based,** so it goes most often to the friend the NPC starts the
  game with, the same person who may be its confidant.
- "I've carried the mark since birth" is the holder's answer to a reading that calls them
  evil. Evil can bluff the same line, and the real holder can counter it, because burdens are
  unique.
- The premise-centring problem in [secrets_rework.md](secrets_rework.md) section 7 comes due
  here. A case that argues no one's alignment ("Merrin is Marked") currently undoes the
  centring of the cards it shares with other cases. Lantern recommended that such a case
  leave the centring alone.

**Unrequited** (Nov 20):
- **The beloved** is assigned at random and doesn't know.
- **No single event turns them against the beloved.** Their trust in the beloved is near the
  maximum, which should naturally damp their suspicion of them: they just take more to be
  swayed. If that damping isn't strong enough to notice, add some of its own.
- **They defend within reason.** They don't fabricate evidence to clear the beloved, but they
  may hide evidence that would implicate them. That's a good NPC withholding, with a logged
  reason, as its own narrow rule rather than part of "Good NPCs lie tactically" (Nov 20). They
  give it up under pressure or when nominated.
- **The anomaly it explains:** odd night movement. They give the burden up when called out
  on those nights, or when their suspicion of the beloved grows enough to break the spell.
- **Night visits** stay at the beloved's home. Following them to wherever they walk was
  considered and dropped: if the beloved is the Demon, a follower would trail it to the
  kill, the same gift to good that the Lovers gave.

**Ill-Omened** (Nov 20). Michael wants to try the "everyone is poisoned" version first (it
was called "drunk" until Nov 21):
- **What it does:** when the holder is hanged, every good person is poisoned that night. Evil is
  unaffected.
- **Only a hanging sets it off,** and only if the holder **claimed Ill-Omened when
  nominated** (a hard rule, Nov 20). A night death doesn't set it off.
  - So the solver only has to account for the nights after a claimed Ill-Omened is hanged.
    It's never a hidden effect.
- **The Demon doesn't know** who holds it.
- **No anomaly to explain.** It's a deterrent. The holder always cites it before an
  execution, and sometimes earlier, if pressure is high or the town is already turning on
  them.
- It's in the Saint family: a cost at the hanging.
- **Michael's earlier lean was the other version**, in which the affected holders know their
  gifts failed. That makes the outcome public, so a claim can be checked after the hanging.
  The poisoned version is the one to try first.

### 2.2 On deck (mechanics deferred)

- **Carouser** (known): a night-walker who brings a guest to the tavern. Quill and Lantern
  assessed how the walk would work (Nov 20); that assessment is held for when the Carouser
  is picked up.
- **Sleepwalker 2.0** (hidden): it walks several blocks rather than going to one home. It
  would hold the hidden slot instead of Delusional, so a script carries one or the other,
  never both.

### 2.3 For later design

- **Night Caller:** visits a gifted neighbour, who loses that night's reading and knows why.
- **Objector:** won't vote or nominate until strongly convinced.
- **Grudge:** an old grievance against one person; votes against them readily.

Considered on Nov 20 and not taken forward for now: Vigilante (an unmodelled second night
killer; Hothead was the counter-pitch), Distractor (interrupting the player's night action),
Gambler (folds into the Carouser).

## 3. What leaves (Michael, Nov 20)

- **The Lovers retire.** That removes the landmine `Solver.lovers_needs`, which treats a
  Lovers confession as proof of both partners because evil never fakes one (#162).
- **Sleepwalker 1.0 retires.** Keep whatever of its code is useful for Sleepwalker 2.0.
- **The benched flavour secrets retire** (insomnia, smuggling, debt; `C.USE_FLAVOR_SECRETS`),
  and so does the no-gift denial (`Setup.ALLOW_NO_GIFT_DENIAL`).

## 4. The workstreams

These are the major pillars, with owners as the roster stands. They're described at the
level of what has to exist, not how to build it.

1. **Script and deal rules.** Mostly decided (section 1):
   - one burden per script at both sizes;
   - at most one hidden, and none required;
   - a hidden burden is named on the script.

   The script lists the possible burdens and how many are in play, not which one. Everything
   else builds on this. Quill, with Lantern.
2. **The solver.** The judge enumerates the one hidden burden and nothing else.
   - A known burden is an ordinary claim once it's made. Unclaimed, it's a general
     allowance.
   - The rough count in the earlier note: about a sixth of today's arrangements before the
     freed room is spent. Argon would measure.
   - The Lovers' special case goes.

   Lantern and Quill; Argon for speed.
3. **Retiring and migrating.**
   - Section 3.
   - The gifts that read secrets stay as they are (section 1): the Rumormonger, the
     Chronicler's trio, and the role checks (`sim/roles/*.gd`: Augur, Confessor, Coroner,
     Gravedigger, Magistrate, Martyr, Monitor, Registrar). Check that each one still reads
     the real burden, and never takes a bluff for one.
   - Also: the Mistaken call's honest causes (`HONEST_CAUSES` lists "marked"), Medium
     relays about a dead burden holder, and the Lamplighter count and Night Watch list
     against a hidden walker.

   Quill, with Lantern.
4. **How the town weighs burdens (belief).**
   - the general allowance: about 10% with nothing known, scaled by burden claims and
     Rumormonger reads (section 7);
   - how a known burden discounts what it explains, such as being out at night;
   - reading the Unrequited's refusal to vote as a bond, not as evidence about the person.

   Lantern.
5. **What a hanging would cost.** NPCs weigh the cost of a hanging as well as how suspicious
   the nominee is. Ill-Omened needs this, and the earlier note says to build it once,
   generally. Beadle for votes; Lantern where it enters belief.
6. **The new burdens' own behaviour.** What Unrequited, Ill-Omened and the known Marked do
   in play. Beadle, with Quill for the cards and outcomes.
7. **Reveals.**
   - **Forced:** to explain an anomaly the holder is confronted with (a sighting, a vote, a
     reading that names them), or when pressed or nominated.
   - **Voluntary:** paced by Privacy. A low-Privacy holder volunteers early, a high one only
     under pressure.
   - **Rumour-seeded:** a confidant knows the burden and can spread it (section 7). The
     Rumormonger is separate.
   - **The cost of revealing:** a small, town-wide trust cost, from those who only learn
     publicly (section 7).
   - **Per burden:** Marked's tiers and the triggers for Unrequited and Ill-Omened are in
     section 2.1.
   - **Delusional never reveals,** because the holder doesn't know.

   Reuses the claim-under-pressure path for hidden gifts. Beadle.
8. **Evil and burdens.**
   - **Bluffing** a known burden to explain an anomaly or deter a hanging, chosen from public
     knowledge (section 7), so every lie has a reason. The counter-claim ladder Michael set for
     gift double claims applies.
   - **Playing real burdens:** evil doesn't know who holds them (section 7), so it can only
     play a burden once it has been claimed or revealed.
   - The two existing secret bluffs (the evil Rumormonger's made-up reading, and the
     defender's sleepwalk excuse) are extended, not duplicated.

   Beadle.
9. **The player's tools.**
   - a case that argues an unclaimed burden (the per-case either/or, section 3a of the
     earlier note): tentative, built only if needed;
   - premises and cards for burdens;
   - the Test juror;
   - case-slate entries.

   Quill, with Herald for the Workshop.
10. **Wording, voices and the reveal.**
    - each burden's reveal, denial and counter-claim lines, in every voice;
    - the end-of-game grimoire reveal;
    - tooltips;
    - the in-game rename.

    Herald; wording is Michael's.
11. **Measurement.**
    - how much each burden tilts toward good or evil;
    - how often evil bluffs a burden, and whether the bluff becomes a tell;
    - golden re-baselines;
    - the case slate.

    Tally for sweeps; the owning lead for golden.

## 5. Order

1. **Script rules, migration and the solver together** (workstreams 1 to 3). They settle
   what the judge enumerates.
2. **Belief and the cost of a hanging** (4 and 5). Ill-Omened depends on both.
3. **Per burden: behaviour, reveals, bluffing and the player's tools** (6 to 9). Start with
   Marked and Unrequited, which need the least new machinery, then Ill-Omened.
4. **Wording and measurement** (10 and 11), alongside each burden as it lands.

The staged plan in the earlier note's section 9 still fits the first step: read-only
feasibility reports, then a `mock/` prototype with paired sweeps, then Michael playtests.

## 6. How it touches other items

- **Good NPCs lie tactically** (BACKLOG section 2, `[open]`): burdens give good NPCs new
  reasons to lie.
- **The Breathstealer overhaul** (section 4): the room freed in the solver could go to
  telling Minions apart.
- **The self-doubt Poisoner nudge** (#455): any burden that causes self-doubt must carry
  its cause, so listeners skip the Poisoner nudge for it.
- **Believable public revisions:** a holder who denies a burden, then admits it, is a
  public revision.

## 7. Reveals, bluffing and belief: decided (Michael, Nov 20)

- **The confidant:**
  - one person, chosen as a friend by the usual rules, has a chance to start the game
    knowing the holder's burden;
  - more chances come when the holder talks to someone it trusts.

  The Rumormonger stays separate, mechanically.
- **The cost of revealing:** a small, town-wide trust cost, from those who only learn of it
  publicly. Someone told in confidence doesn't pay it.
- **Evil bluffing:**
  - **Any known burden can be bluffed,** to explain an anomaly or to deter a hanging.
  - **The choice rests on public knowledge:** has anyone else claimed a burden, and is there
    a Rumormonger in play?
  - **Evil grows bolder with silence:** each day that passes with no burden claimed raises
    its chance of bluffing one, since the burden in play may be the hidden one, which no one
    can claim.
- **Evil doesn't know** who holds the real burden.
- **The general allowance** is roughly odds-based:
  - about 10% when nothing is known;
  - it scales with other burden claims, since the script's count is known, and with what the
    Rumormonger reads.
  - **Once someone claims the burden,** the allowance for everyone else drops only a little,
    since almost any claim could be a bluff (Nov 20).
  - **A Rumormonger or Chronicler reading** pushes it closer to zero, but never to certain:
    those readings can be lies or tampered with too.
- **The player arguing an unclaimed burden** (the per-case either/or): tentative, built only
  if needed.

## 7a. Carried in from other work

- **Delusional and Sleepwalker, one per world** (Michael, Nov 20, from seed 100002 via
  Lantern; deferred to this rework).
  - **The rule:** in a world where someone else holds a secret, the listener can't be the
    Sleepwalker.
  - **Frame it as open burden slots** (Michael, Nov 20). The listener can't be the
    Sleepwalker in a world with no open burden slot left. It is not a hard rule about
    someone else claiming or holding a burden. The script says how many burdens are in play,
    and each one held uses a slot. Framed this way, the rule still works with different town
    sizes and with a Baron-like Minion that adds slots.
  - **In the meantime:** #459's adjustment stands. A Rumormonger reading that names another
    secret makes the Sleepwalker surer she was home.
  - **Vicar's note, not checked against the code:** with one burden per script (section 1),
    the world-level exclusivity probably follows from the script rule. The solver work in
    workstream 2 should confirm it.

## 8. Still open

The feasibility reports (Nov 20) raised 24 build-level questions for Michael. They're in
[burdens_feasibility.md](../archive/design/burdens_feasibility.md), with Argon's detail in
[burdens_perf_feasibility.md](../archive/design/burdens_perf_feasibility.md). Answers are folded in here as
they arrive.

Before the reports, none were open. Michael answered the 24 on Nov 20 (section 9); only
the new constants they imply are left. Michael settled the five follow-ups on Nov 20; the answers are written into sections 1,
2.1 and 7. Next comes the staged plan (section 5): feasibility reports, then a `mock/`
prototype.

## 9. Michael's answers to the feasibility questions (Nov 20)

The numbers match the 24 questions in [burdens_feasibility.md](../archive/design/burdens_feasibility.md). These
add to sections 1 to 7, and win where they differ.

### The judge

1. **An unclaimed Marked is enumerated.** The judge places a possible holder in each world
   (exact, about 7 worlds per evil team), not a per-person allowance. This answers Quill's
   warning: a reading that names an unclaimed Marked person needn't look like a lie by the
   reader.
2. **The town reasons about which known burden is in play.** A true Rumormonger "Marked" rules
   out Unrequited, with the usual caveats about what can and can't actually be confirmed.
3. **The ~10% allowance:** Michael's answer was "Explained to the player? Not directly." It
   works inside NPC reasoning and isn't shown to the player as a number.
   - **Resolved with Lantern (Nov 20):** with Marked enumerated, the allowance covers only the
     Unrequited's night walks. It's per person, about 1 in 7, and only in worlds where
     Unrequited is in play.
   - The judge then weighs 2g + 2 worlds per evil team: 5,760 in total at 10 NPCs, against
     15,120 today. Details in [burdens_feasibility.md](../archive/design/burdens_feasibility.md).
4. **A script with no burden in play** (a "none" world): eventually, not now.

### Ill-Omened

5. **The readings are poisoned** (called "drunk" until Nov 21). DESIGN's Poisoner row: the gift "fails
   or lies until the next night". It covers everything good learns from the night after the
   hanging until the start of the following night: a Day 2 hanging affects Night 2 through
   the start of Night 3. The town can spot it only through contradictions.
6. **The poisoned readers don't know.** Hanging a bluffing Ill-Omened gives no poisoned night, and
   nobody can tell. That's intended: it gives evil power even with a bluff, because good has to
   consider that its information could be wrong.
7. **The claim must be restated at the nomination.** An earlier claim under pressure doesn't
   count on its own.
8. **Evil plays as its good self** when a real Ill-Omened is claimed. It doesn't push to hang
   them.
   - **Revised for Minions** (Michael, Nov 21): non-Scion Minions get a bump toward hanging an
     Ill-Omened claimant they believe is real, scaled down by their own exposure. They risk it
     when there's little heat on them, and blend in under scrutiny. The bump's size is a new
     constant, which Beadle proposes. See section 16.
9. **The cost of a hanging is one general vote term,** fed by the claim, and a reasonably
   strong deterrent: about enough to cancel the player's "yes" vote bump.
   - The bump scales with trust (`PLAYER_VOTE_YES_SLOPE` and `_OFFSET` in `sim/tuning.gd`),
     so the deterrent is sized at the bump for a median-trust listener.
10. **The player's own night actions aren't affected.** The board marks the possibly-poisoned
    night after any claimed Ill-Omened is hanged, real or bluffed. It's worded as a
    possibility, not a confirmation.

### Unrequited

11. **No reading or card names the beloved** before the reveal. Once the Unrequited reveals,
    it produces a card: "X admitted they have an unrequited love for Y".
12. **Evil can bluff Unrequited,** with a beloved whose home fits the sighting. The bluff only
    answers:
    - a sighting on the claimed beloved's block;
    - a "leaving home" sighting on the bluffer's own block.

    It never answers a sighting that puts the bluffer on some other block.

    **No bluff a judge would see through** (Michael, Nov 23). The beloved must fit that
    night by the judge's own visit rule: the walk from home to the beloved's block, to the
    hill if the beloved was already dead that night, and no walk at all for a beloved who
    shares the bluffer's home. Every block the bluffer could be seen on that night must lie
    on that walk: the sighting it's shown and where it really went, since another witness may
    have seen that. A Demon seen leaving home on a kill night can only name a love on the
    victim's block. With no one who fits, it uses another excuse or none.
13. **What the Unrequited withholds:** only evidence that implicates the beloved, and only a
    moderate-to-strong implication. A Dowser reading that puts the beloved as one evil among
    four isn't withheld.
14. **The reveal's trust cost** falls on good listeners (and evil's shadow listeners, who model
    good). Its size will be a new constant.
- **More on the beloved's death** (Michael, Nov 20):
  - If the beloved dies, the Unrequited visits the graveyard (Chapel Hill) instead of their
    home.
  - An evil bluffer keeps the same cover. Seen on a block other than Chapel Hill, it can't
    claim an unrequited love for a dead person who lived there.
- **The Unrequited shields its beloved from its sightings too** (Michael, Nov 29). A night
  sighting that implicates the beloved is withheld like any other evidence against them, under
  rule 13. Owner Beadle.

### Marked

15. **The private share scales directly with trust,** to the player as to a friend.

### Evil's burden bluffs

16. **"Bolder with silence" follows the same rules as good,** damped by caution, so a day 1
    bluff is extremely rare. Evil mostly, but not always, bluffs a burden reactively, as good
    NPCs reveal theirs.
17. **An evil NPC bluffing a burden also bluffs a gift,** and must: only good can truly carry
    a burden, and for good NPCs the burden sits on top of their gift.

### Sleepwalker 2.0 (held)

18. **She sees nothing while walking,** and honestly says "I was home". Work on Sleepwalker 2.0
    waits until later.
19. **The "I've been known to sleepwalk" excuse:** deferred.

### UI and wording

20. **The hidden tag** precedes the rules text: "**Hidden**: The holder of this burden does not
    know they carry it."
21. **Burden claims show on the sheet,** in exactly the place secrets have now.
22. **The Workshop's "private errand" retires.**
23. **The "Burden" tooltip** is approved as drafted: "Burden: something that weighs on a
    townsperson, on top of their gift. The script lists the possible burdens and how many are
    in play. A hidden burden's holder doesn't know they carry it."
24. **Later:** the Rumormonger phrases and the ~200 voice lines. (No "drink" Mistaken cause:
    see section 11.)

### The new constants (Michael, Nov 20)

No exact numbers yet: the builders estimate them, and they're tuned from data.
- **The hanging cost (Q9): the midpoint of the player's "yes" vote bump.** If the bump runs
  from 0 to 0.2 with trust, the cost is 0.1. If it were flat, the cost would equal it.
  - Today the bump is `PLAYER_VOTE_YES_SLOPE` × credibility + `PLAYER_VOTE_YES_OFFSET`
    (0.18 and −0.04, in `sim/mind_vote.gd`). Over credibility 0 to 1 that runs from −0.04 to
    0.14, so the starting cost would be about **0.05** (the bump at credibility 0.5). This
    reading of the code is Vicar's; the builder should confirm it.
- **The Unrequited reveal's trust cost (Q14):** the same as telling someone's secret. That
  reuses the existing broken-confidence and spread-secret losses (`Tuning.Social`
  `CONFIDENCE_BROKEN_*` and `SECRET_SPREAD_*`). The builder confirms which one is the match.
- **"Bolder with silence" (Q16):** Beadle estimates the two caution values so that a day 1
  bluff is extremely rare. They're tuned from data afterwards.

### The judge's world model: A (Michael, Nov 20)

Decided after Lantern's four worked scenarios (in
[burdens_feasibility.md](../archive/design/burdens_feasibility.md)).
- **A:** each known burden has its own place in a world, and an unclaimed Marked is
  enumerated. That's 2g + 2 per evil team: 5,760 worlds at 10 NPCs against 15,120 today,
  about 2.6× fewer.
- **Fallback: C**, if speed turns out to matter. C is per-kind, with Marked under the
  allowance: 3,600 worlds.
- **Why not B** (the "none" placement, 2,880 worlds): it can't tell which known burden is in
  play, so it misses burden bluffs that clash with another burden claim or with a true
  Rumormonger reading. In Lantern's scenarios 2 and 4, a bluff mostly works under B and is
  caught under A.
- **Speed under A** (Argon, Nov 20): 10–20% faster per refresh against main. C isn't needed
  at today's town sizes (section 10).

Nothing in the design is open now. Building waits on Michael's word to Seneschal.

## 10. The prototype (Michael approved, Nov 20)

It's on `mock/burdens-slot` and is compared against main with paired sweeps. It lands
through a `claude/` branch cut from it, never directly ("How it lands", below).
- **Stage 1:**
  - Lantern builds the model-A slot world domain, with Marked known, on the judge side.
  - Beadle builds Marked's tiered disclosure, the "carried the mark since birth" defence, and
    evil's reactive Marked bluff.
- **Retirements, by both:** the Lovers and Sleepwalker 1.0.
- **Stage 2:** Unrequited, Ill-Omened and the hanging cost.
- **Argon's speed re-estimate** under model A (Nov 20): about 10–20% faster per day-3+ refresh,
  and 15–30% on reading-heavy presentations, against main. The C fallback isn't needed below
  12+ NPCs with Minion identities. Details in [burdens_feasibility.md](../archive/design/burdens_feasibility.md).

### How it lands (Michael, Nov 21)

- **One PR with a single golden re-baseline.** It doesn't port to main stage by stage.
  Michael allowed two if Bailiff wanted the judge separate; Bailiff chose one PR, reviewed by
  area, so golden moves once (Nov 21).
- **When:** after Michael playtests the prototype.
- **History is kept** (Michael, Nov 21): it merges as a merge commit, not a squash, so the
  prototype's history survives. Bailiff's process applies:
  - one PR, reviewed by area, with the four owners signing off;
  - a golden freeze while it lands;
  - Bailiff's full local run.
- **How:** Lantern cuts `claude/burdens` from `mock/burdens-slot`, cleaned of scaffolding.
  This is an explicit exception to "`mock/` branches never merge": the code lands through a
  `claude/` branch.
- **Why:** it saves several days in the one-at-a-time golden queue. The paired sweeps against
  main serve as the behaviour check.
- **What's given up:** golden drift is harder to attribute, the review is heavier, and there's
  no partial rollback.

### Also settled on the prototype (Michael, Nov 21)

- **The Unrequited isn't dealt to a night-walking gift,** for now. It's a deal rule, like the
  ones the Lovers and Sleepwalker had.
- **The judge checks claims against the deal's placement rules** (Michael, Nov 21). A claimed
  burden that the deal can't give to the claimant's claimed role counts as a contradiction:
  for example, Unrequited with a night-walking gift, or a Rumormonger as the lone holder. It's
  one general rule, read from the placement table, not per-burden logic. Lantern is building it
  on the prototype.
- **The spell-break threshold stays as it is** until there are player-driven games. In 12
  passive games it never broke.
- **The stage-2 world model** is decided (section 15).

## 11. Wording approved (Michael, Nov 21)

Herald's burdens lines are approved. The Ill-Omened lines were revised the same day, when
Michael ruled that no NPC line may mention the effect.

**All burdens:**
- **Voices:** "honest gift" is fine in a voice. The fallback voice keeps "good gift".
- **"Good person" replaces "good gift" in rules text.**
- **The keys** (Herald). Drafts are in Seneschal's batch, a fallback plus Agnes for each key:
  - **Marked:** since birth, the counter-claim, the private share, the public announcement;
  - **Unrequited:** the reveal, defending within reason, the spell breaking, the graveyard (its
    own key);
  - **Ill-Omened:** the nomination warning, the early warning, the counter-claim;
  - **Shared:** the denial, and the double-claim challenge.
- **Burden gossip** goes through `gossip_secret`, with new phrases for each burden.
- **The script-sheet rules text** is approved for all four burdens, Ill-Omened in Michael's
  wording below.
- **When it's built:** only with the burdens work itself. Herald's lines for all 15 voices,
  burdens and anger alike, are written and held on `claude/herald-burden-anger-lines`.

**Ill-Omened** (revised, Nov 21):
- **The effect is "poisoned", not "drunk",** throughout the design.
- **NPC speech never mentions the effect.** It stays vague:
  - **The nomination warning:** "I am Ill-Omened. Hang me, and it'll come with a cost to us
    all."
  - **The early warning:** "Be careful where this goes. I'm Ill-Omened, and hanging me would
    cost the town."
  - **Gossip:** "…is Ill-Omened, and hanging them would cost the town dear".
  - **The Rumormonger:** "…is Ill-Omened, and their hanging would bring a cost".
  - **The counter-claim** is unchanged.
- **The script sheet** (final, Michael, Nov 21): "If hanged after claiming this burden, every
  good person is poisoned that night until the start of the next night."
  - **The window** is the night after the hanging plus the following day, and it ends when the
    next night begins. So that night's readings and the next day's day gifts are poisoned.
    This settles Quill's question about a daytime hanging.
- **The board marker** (Michael, Nov 21), after a claimed Ill-Omened is hanged: "The omen
  claimed by {name} may have fallen, poisoning the town's gifts." Its tooltip shows the
  script-sheet rules text.
- **No new Mistaken cause.** The existing poison cause covers it. The #455 Poisoner nudge still
  skips Ill-Omened poisoning, so a self-doubt on that night doesn't point at a Poisoner.

**Unrequited:** the Rumormonger phrase is approved as drafted.

## 12. Stage-1 values (Michael, Nov 21)

Michael approved Beadle's seven `Tuning.Burden` values as the stage-1 baseline, to be tuned in
testing:

| Constant | Value |
|---|---|
| `MARKED_PRIVATE_SHARE_SCALE` | 3.0 |
| `MARKED_PRIVATE_SHARE_FLOOR` | 0.5 |
| `BLUFF_REACTIVE` | 0.5 |
| `BLUFF_SILENCE_PER_DAY` | 0.1 |
| `BLUFF_RUMORMONGER_DAMP` | 0.5 |
| `SILENCE_START` | 0.05 |
| `SILENCE_PER_DAY` | 0.3 |

The names are as relayed; the code on the prototype branch is the authority. Beadle's
stage-1 NPC side is built on `mock/burdens-slot` (ea0ad8f).

## 13. Burden claims weigh by timing (Michael, Nov 20)

Relayed by Seneschal, refining what Seneschal called "option B". That label belongs to the
claim-weighting options; it isn't the judge's world model, which stays model A (section 9).

- **A claim that answers an evil reading leaves the claimant about where the reading left
  them** (revised by Michael, Nov 20). Claiming should be roughly neutral against staying
  silent. The weight comes from Beadle's measured rates: how often evil bluffs a burden
  reactively, against how often honest holders claim one.
  - **The first target was about 70% evil,** in the case where the Demon reads someone as evil
    and they then claim Marked. It was dropped because claiming then made the claimant far more
    suspicious than silence would have: 38% evil if silent, 69% after the claim. That made
    evil's reactive bluff a blunder and punished honest holders for speaking.
  - **Michael:** "if it keeps things neutral for the town, then it becomes mostly an obstacle
    for the player, which is fine."
  - **What still works against a bluffer:** the counter-claim and the clash.
- **An unprompted or corroborated claim stays neutral.**
- **Giving up a love always counts as unprompted** (Michael, Dec 28), whatever has been said of the person first. It changes his Nov 21 weights in that case.
- **It applies to any burden only one person can hold,** not just Marked.
- **Corroboration earns credit.** A holder who told someone privately before going public
  gets credit for it, so their later claim doesn't count as purely reactive.
- **Deferred to the "smarter evil" work:** evil faking that corroboration by lying privately
  first.
- **An option, not decided:** a Marked holder can't be the Seer's Red Herring. It's held until
  the timing results are in.
- **Open:** whether the town can recover from a bluff nobody contests now rests on how much a
  second reading is worth. That's a separate question.

## 14. Unrequited and trust values (Michael, Nov 21)

Relayed by Seneschal.

- **The Unrequited's night visit:** 65% a night, with a walk at least every other night.
- **The generic secret errand retires.** The judge's 10% per-person "secret errand" allowance
  goes, and the Unrequited is the only good burden holder who walks for a secret reason. This
  settles the allowance questions in sections 6 and 9: no general allowance is left. Night
  secrets as a whole are abandoned (Michael, Dec 21: night secrets abandoned for strictly mechanical solutions).
- **When an Unrequited reveals,** good listeners lose trust in them by the same amount as
  when a secret is spread.
- **When the spell breaks:** at the existing "truly suspects" level. Michael: "That feels a
  little low given how early NPCs can start, but I'll trust the recommendation for now."
- **The judge's world model for stage 2:** held at first, then decided (below). Lantern found
  that model A undercounts Unrequited and Ill-Omened by a factor of 5 to 7.

"Caught lying about me", from the same message, is a trust rule outside burdens. It's recorded in
the backlog item "Rapport and Warden-credit leftovers" (a).

## 15. The judge's world model for stage 2 (Michael, Nov 21)

Relayed by Seneschal. It resolves the hold in section 14.

- **With one burden in play (now): every burden places its holder.** Model A's unplaced
  layouts for Unrequited and Ill-Omened are dropped, because with them the judge would
  underweight those burdens 5 to 7 times. Argon found an over-split in the CoarseMask that
  made this slow, and Lantern is fixing it.
- **With two burdens in play** (once a Baron-type Minion is designed), as direction only:
  - one fixed universe per game, with Unrequited and Ill-Omened weighted and unplaced;
  - "which good person holds it" is summed exactly inside each world's likelihood, for
    claims, the omen window and the Unrequited walk, so there are no 1-in-g approximations;
  - Marked may also be unplaced at 12 to 13 NPCs.
- **Rejected:** the per-case "touched-set" hybrid. It fragments the single cached universe,
  and by days 3 to 4 it saves little.

## 16. More stage-2 decisions (Michael, Nov 21, later)

Relayed by Seneschal; the wording follows his message closely.

- **Ill-Omened:** the cost is weighted by belief, and split when claims clash. The poison should
  be able to fall in play; Beadle is measuring which levers make that happen.
- **The Unrequited bluff:** a claim that explains a sighting is roughly neutral, like a claim
  made after an evil reading (section 13).
  - **Giving it up always counts as unprompted** (Michael, Dec 28), whatever was already said against the claimant, and so does an earlier telling of the same love: evil never gives one up.
  - **Its own reactive bluff weight** (Michael, Nov 21): a new constant, set so that an
    Unrequited claim made after the claimant was seen out lands roughly neutral. Lowered from 0.85
    to 0.25 on Dec 28 (Michael), which is what that takes in real towns ([the study](unrequited_claim.md)).
- **Marked with four burdens on the script:** accepted for now. It's revisited after the role
  breakdown, along with the Unrequited numbers.
- **Impossible pairs** (the placement-rule check in section 10) also cover holders who haven't
  claimed.
- **Wording approved:** "carries a hidden burden", "For love (their Unrequited claim)", and
  "love".
- **Being lied about clears the liar:** decided (Michael, Nov 21). Firsthand means only what
  the NPC itself read, saw or did; see `docs/belief_model.md`.
- **Ill-Omened, evil's play** (Michael, Nov 21): non-Scion Minions get a bump toward hanging an
  Ill-Omened claimant they believe is real, scaled down by their own exposure, so they take the
  risk under little heat and blend in under scrutiny. This revises item 8 in section 9 for
  Minions only. The bump's size is a new constant, which Beadle proposes.
  - **Measured:** under the belief-weighted cost, the poison falls once in 40 passive games, so
    the cost is unchanged.
  - **The omen falls for a turned holder** (Michael, Nov 21): an Ill-Omened holder turned evil
    and then hanged still poisons the town, per the script text.
- **Ill-Omened claim timing** (Michael, Nov 22):
  - a real holder always claims at its first nomination, unless silenced;
  - so a claim made after an earlier nomination that went unclaimed and unsilenced is a lie,
    and evil won't bluff it late.
- **The evil team knows who the Ill-Omened is** (adopted, Michael, Nov 22; it goes into the
  burden's rules text):
  - the Demon is mildly reluctant to kill the holder, and evil mildly prefers scapegoating them;
  - Minions push to hang the holder only once the holder already has heat, and the normal
    cool-off after a failed vote applies. This refines the Nov 21 Minion bump;
    - **What counts as heat** (Michael, Nov 22): evil's own planted frames count when they rest on
      actual claims (fabricated readings, sightings, bluffs), but bare accusations don't;
  - evil bluffs Ill-Omened only when it isn't dealt, or after the holder's death. It goes ahead
    only 15% of the time if a Rumormonger has shown the burden in play, and never if the dead
    holder had already claimed it publicly.
  - **Measured** (40 passive games): the holder is framed more and killed less, and the poison
    falls a little more often. Good wins are unchanged.

## 17. Landed, and the Marked middle option (Nov 23–24)

- **Burdens landed on main** in #547 (Lantern's `claude/burdens`, cut from `mock/burdens-slot`).
- **The Marked "middle option"** (Michael, Nov 23; built by Argon, #555): once someone has
  claimed a burden, the player's word that they hold it counts at 0.70 of the player's usual
  weight (`Tuning.Workshop.PLAYER_WORD_CLAIMED_SCALE`). An unclaimed burden the player argues
  keeps full weight. Argon's probe (10 NPCs, seeds 1, 3 and 4): 0.70 sits between 0.65, where the
  player's word barely helps a real Marked, and 0.75.


## 18. A confessed secret names its night (Michael, Dec 20)

From playtest 58715 (the Coroner's review, note 4). Merrin explained her nights out with the same
Unrequited card (#114) for Night 2, Night 3 and her defences. Each press logged a new claim for that
night, but neither the line nor the card said which night it answered.

**Decided (Michael, Dec 20):**
- the night goes into the confessed secret's card;
- an answer matching an earlier night's gets a "same as before" prefix.

Beadle and Herald are building it.
