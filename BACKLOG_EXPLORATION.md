# Demonologist backlog: exploration

Items that are open-ended, optional, or of unclear value, and non-urgent balance changes (Michael,
Dec 20). The core and decided work is in [BACKLOG.md](BACKLOG.md); an item that gets decided and
worth building moves back there with its tag. New roles and places being shaped stay in
role_exploration.md. Each item keeps its original wording, tags and history.

Created Dec 20 from BACKLOG.md, with the items Michael kept from BACKLOG_WATCH.md and
BACKLOG_POLISH.md (both removed).

Tags as in BACKLOG.md: **[open]** = path not chosen; **[tentative]** = a proposal for later;
**[watch]** = no change, keep an eye on it; **[knob]** = a balancing tool to reach for only if
needed; **[deferred]** = held for bigger design work.

**Contents**

- [Interface](#interface)
  1. A case-board cue when two of the player's cards contradict each other
  2. A prompt at the meeting for an unpresented case
  3. A button overhaul
  4. "?" buttons for targeted help
- [Cases and the Workshop](#cases-and-the-workshop)
  1. A case-strength helper that names what would firm the case up
  2. "Spam all the evidence": does a kitchen-sink case solve the game for the player?
- [NPC behaviour](#npc-behaviour)
  1. Legwork that shapes the meeting
  2. Evil seeds made-up information through a trusted townsperson
  3. Pointing the player to who knows more
  4. A "your story changed" press at the podium
  5. NPCs accuse the player of lying
  6. A generic support statement
  7. Expanded tells and slips
  8. Ask people to corroborate gossip
  9. The Augur
  10. The Changeling wears the Demon's face on purpose
  11. NPCs search for totems
  12. Should a bus earn evil trust?
  13. Evil clears a good soul to gain credibility
  14. The Coroner lies about whom it chose
  15. A bluffing Archivist calls a teammate the Revenant
  16. A Chronicler's three hide the Demon
  17. Eavesdropping on conversations
  18. Peer pressure in votes
- [Numbers](#numbers)
  1. Storyteller control over trace types
  2. Window sightings rise as the town grows watchful
  3. Revisit the Storyteller's good-lean trigger
  4. Let the Demon go off-route?
  5. Let the player be poisonable?
  6. Expendability in votes
  7. The Martyr may need a nerf
  8. Evaluate lowering `SUSPECT_NAMING_FLOOR` to the new nomination floor
- [Medium features](#medium-features)
  1. Expanded dialogue and trust management
  2. Rapport expansion
  3. Should NPCs keep the same jobs?
  4. The player's working assumptions: declaring the Changeling (on hold)
- [Major structural work](#major-structural-work)
  1. How NPCs reason: Insight, reasoning styles and a working theory
- [From the Nov 13 playtest triage](#from-the-nov-13-playtest-triage)
  1. The Test juror reporting a condition separately
- [The connections model](#the-connections-model)
  1. "Not being seen out" as evidence
  2. Honest claims followed in full
  3. Doubt in an NPC's sighting means "they might be lying"
- [Social and exploration knobs (from BACKLOG_WATCH)](#social-and-exploration-knobs-from-backlog_watch)
  1. Occasional free arrival search
  2. Diminishing trust changes near extremes
  3. Larger towns (12–15)
  4. Dead NPCs
- [Performance (from BACKLOG_POLISH)](#performance-from-backlog_polish)
  1. Decouple 1-trace murder scenes from the joint movement factor
  2. Weigh a Lamplighter's count across every possible town
  3. Solver speed plan: additive night roles, fewer repeated sums
- [Formerly tabled](#formerly-tabled)
  1. NPC-to-NPC credibility
  2. Medium relays: later social consequences
  3. Role hints from workplaces and haunts
  4. Situational credence modifiers
  5. Talking to a group

## Interface

- **A case-board cue when two of the player's cards contradict each other** (Michael, Dec 21,
  from playtest 73956, #1189). In 73956 the player's lookouts and a Town Hall record contradicted
  Jory's claim, and nothing flagged it. Owners **Herald**, with **Quill**. `[open]`

- **A prompt at the meeting for an unpresented case** (Michael, Dec 21, from playtest 73956, #1189):
  when the player has a filed case they haven't presented. In 73956 the player filed the right case
  and never presented it or nominated all game. Owner **Herald**. `[open]`
  The same playtest's lookout could have spoken for Merrin at her nomination. Defending a nominee
  is already possible, by presenting an "X is good" case, so no new mechanic is needed (Michael,
  Dec 21). If players don't find it, that belongs with this prompt and onboarding.

- **A button overhaul** (Michael, Dec 20): larger buttons with icons directly on the map, possibly
  moving away from the bottom-left button layout. Related: the held "Conversation option buttons
  overflow at 1280×800" in BACKLOG.md. `[open]`

- **"?" buttons for targeted help** (Michael, Dec 20): in places like the Workshop, a "?" that opens
  the relevant tutorial step or Diabologue page. `[open]`

## Cases and the Workshop

- **A case-strength helper that names what would firm the case up** (Michael, Nov 27, via
  Seneschal; he discussed it with Argon earlier). When a case rests on several unverified
  claims or on people taken as good, the Workshop says which ones, and what kind of evidence
  would strengthen it. For example: "your case rests on Constance and Greta being good; a
  Confessor's yes or a Dowser clear on either would strengthen it."
  - **Owner:** Quill for what's computed: which premises, answers and people the case's
    strength leans on (the judge's pivotal cards and the case's assumptions), and which gifts
    or evidence kinds could settle each.
  - **Herald** owns how it's shown and worded.
  - **Not yet decided:** where it shows (the badge's words, a hover, the Why readout), how
    many items it names, and whether it names only gifts on the script.
  - **It also says what's holding a case back** (Michael, Dec 31). In playtest 54238 the Howell case was Weak for two reasons: Howell could honestly have seen the Changeling
    wearing Jory's face, and the town doesn't fully trust the player's own Lookout. With neither doubt it would have been Strong. Draft wording, not approved: "Howell may
    have seen the Changeling wearing Jory's face."
  - **Not started, and stays on the backlog** (Michael, Nov 28).

  [decided: direction]

- **"Spam all the evidence": does a kitchen-sink case solve the game for the player?**
  (Michael, Dec 7, via Seneschal.)
  - **The worry (Michael):** a player throws every card into one case and lets the town solve
    it, without knowing what they're proving.
  - **Defences already built:**
    - premise centring B (#246): a case brings full weight to its subject and a third to
      everyone else;
    - the trust cost when evidence argues against the premise;
    - listener attention.
  - **The bigger leak:** with every card in one case, the player can swap the premise from
    person to person until the Test juror reads "strongly".
  - **Step 1, measure first:**
    - compare how far a kitchen-sink case moves the town with a tight case on the same premise;
    - check whether swapping premises against the Test juror finds the Demon reliably.

    Nothing is built until this shows the strategy actually achieves something.
  - **Two fixes flagged, if it does:**
    1. unrelated or barely-moving cards make a case read as padded: lower agreement, or a small
       trust cost;
    2. coarser or limited Test juror feedback, such as reacting only to the card just added, or
       showing exact strength only after filing.
  - **Considered, not flagged:** a cap on cards per case, and a time cost for testing.
  - Michael is holding it until there's time to measure properly.

  Owner: **Quill** (cases, the Test juror), with **Lantern** measuring.

  [tentative]

## NPC behaviour

- **Legwork that shapes the meeting** (Michael, Nov 22). Today, who the player talks to during
  the day barely changes what's said at the meeting, so a day can feel anticlimactic when
  what NPCs told you comes out at the meeting anyway. The aim isn't to withhold more at
  meetings: hearing things early already helps the player plan and steer. The aim is for some
  of the player's legwork to go public *through* them. Three options, not yet chosen:
  1. **Headlines at the meeting, details from legwork.** Claims, readings and accusations still
     come out at the meeting. Small things (an incidental sighting, a remark, who someone spent
     the afternoon with) surface mostly when asked in private, as the connective tissue of a
     case. Some of this may already be how volunteered sightings work, so check first.
  2. **"You tell them": the confidant hands it to the player.** An NPC that trusts the player a
     lot may leave a private reveal for the player to raise. The player raises it and gets the
     credit, times it, or keeps the source hidden (it ties in with a hidden Seer seeding its
     readings through someone it trusts). The safeguard: if the player stays silent, the NPC
     speaks near the meeting's end ("Well, if you won't say it, I will…"). It's rare by design.
     Vicar's recommendation.
  3. **Private conversations shift what they push for:** an NPC the player has just shown a
     case to raises it itself, or backs the player's nomination.

  Owners when chosen: Beadle, with Herald for the lines. [open]

- **Evil seeds made-up information through a trusted townsperson** (Michael, Nov 28). The evil
  mirror of deliberate seeding: an evil NPC passes a made-up reading through a good person who
  trusts it, so the lie spreads with the source hidden. A possibility for later. Owner Beadle.
  [tentative]

- **Pointing the player to who knows more** (Michael, Nov 29). When the player asks an NPC
  about someone, the NPC can point to who would know more: "{friend} would know more about
  them." It builds on the friendship reports NPCs already give, and pairs with friends knowing
  each other's haunts (Lantern's `known_haunts` extension). Michael expects it to be mostly
  wording. Owners Beadle (when it's said) and Herald (the wording, for Michael). [decided]
  **Moved to exploration (Michael, Dec 20):** it's built (#686, held), but he's not sure it's
  necessary, useful or worth keeping.
  **Built and held:** Beadle's PR #686 (open since Nov 30) builds it; Michael has deliberately held
  that PR. (Corrected Dec 16: the "not started" note of #1050 was wrong.)

- **A "your story changed" press at the podium** (Michael accepted, Dec 11; from the review of
  #891). The nominee told something different in private, a claim or an account of a night,
  from what it says publicly. Today no podium press answers that contradiction: the press card
  routes only to a night press, a gift press or a counter-claim. Owner: **Beadle**. [open]
  *Related:* how townsfolk react to the same thing is proposed in [private_and_public_claims.md](docs/design/private_and_public_claims.md) (Jan 1).

- **NPCs accuse the player of lying** (Michael, Dec 20, from playtest 58715). NPCs accuse the player
  of lying as they do each other, when the player's claims or reports conflict with what an NPC
  knows or believes. In Michael's words: "we may also want to let NPCs accuse the player of lying
  as they do others." A new mechanic, so design first. Owner **Beadle** (no new backlog work for now: since Dec 20 he takes only the
  playtest 58715 fixes and reviews), with **Herald** for the wording. `[open]`

- **A generic support statement** (Michael, Dec 20): the inverse of an accusation, an NPC
  speaking up for someone without a specific defence. At a nomination, a bystander can already speak
  for the nominee, vaguely or by backing a reason the town has heard (#1372). What's left is doing
  it away from a nomination. `[open]`

- **Expanded tells and slips** (Michael, Dec 20). Today's composure slips are very basic. They
  could have more interesting behaviours, possibly with animations. `[open]`

- **Ask people to corroborate gossip** (Michael, Dec 20): an option for the player to ask someone
  whether a piece of tavern gossip is true. `[open]`

- **The Augur** (bundled by Michael, Dec 20).
  - **Make the Augur "blind"?** (Michael, Dec 20) It wouldn't see who else is on its block.
  - The two earlier Augur items, as they stood:

  - **Augur bluff tuning** (Michael, Dec 2, from sweep `#46827664616`). Augur bluffers were
    executed at roughly half the rate of other bluffs (`34.6%` bot / `31.6%` passive vs. `60–76%`
    for most roles) because `Augur.generate_bluff_reading` computes `true_level` from the
    bluffer's real daytime location (only altering it when softening a small-crowd Demon `hot`
    or framing the scapegoat) and skips `me` when the Demon bluffs Augur. Decide whether to make
    evil Augur bluffs fabricate more actively (covering teammates or steering toward good
    crowds), steer the Demon away from taking Augur, or leave the lower execution rate as an
    intended trade-off. Owner: **Beadle**.

    [open]

  - **Augur chime-ins** (Michael, Dec 4, via Seneschal; the reviewed design, recorded so it isn't
    lost). When an Augur's reading is told, people it touches may speak up:
    - **Every speaker needs a reason.** A Hot reading's suspects clear themselves. Witnesses use
      the existing day-sighting volunteering, bumped when the reading names their place and phase.
    - **Nobody speaks** just for being elsewhere on the block.
    - **Evil** never invents a chime-in, and stays quiet when the truth implicates it.
    - **The judge** enters chime-ins as the speaker's own testimony under the alibi lie model.
    - **Proposed constants:** `AUGUR_CHIME_BUMP` 0.3, `AUGUR_CHIME_MAX` 2.

    Owner: **Beadle**, with **Lantern** for the belief weight.

    [open]

- **The Changeling wears the Demon's face on purpose** (Michael, Dec 6). **Decided (Michael, Jan 1):** rarely, when the Demon has a night-walking
  role, or on a Vindictus's dark night. It's in [the role document](docs/roles/changeling.md), Part 3, with Verger. `[decided]`

- **NPCs search for totems** (from "Revenant seeks execution", playtest 55774; moved here from Smarter
  evil, Michael, Dec 21). Not built. Tentative (Michael, Dec 19). The Revenant can hide a new totem
  each day, and the burned-totem notice warns of it; whether the totem search can keep pace is a
  balance question (54875; folded in from BACKLOG_WATCH, Michael, Dec 20). A smaller version, where they only tell you where the Revenant was, is in BACKLOG.md (Michael, Jan 1). A Revenant re-hiding its
  totem where the last one was burned stays as is (Michael, Dec 21; playtest 73956). Owner
  **Beadle**. `[tentative]`

- **Should a bus earn evil trust?** Left for now (Michael, Dec 18). Lantern's sweep, passive and bot
  halves, agrees: a bus buys at most a day's small cover, and the Demon voting against its Minion
  costs it. Revisit after a playtest. Moved here with the three above when Smarter evil was narrowed
  (Dec 21; a small call, not Michael's). `[watch]`

- **Evil clears a good soul to gain credibility** (Michael, Dec 22, from playtest 84166). An evil bluffer, a false
  Confessor say, gives a reading that calls someone good, so that person and the town trust the bluffer more.
  Michael: "it would be a pretty dastardly play by an evil trying to gain credibility." It came up over Odette
  clearing Fenwick, though Odette really was the Confessor. Evil may already do some of this by accident when it
  makes up readings; nobody has checked. Owner **Beadle**, with **Lantern** on how a listener should weigh being
  cleared by someone. [tentative]

- **The Coroner lies about whom it chose** (Michael, Dec 25): "Coroner can lie about who it chose to trick the Demon." It's a
  kind of bait, so it goes with good people lying ([docs/design/good_lies.md](docs/design/good_lies.md), section 5) and its switch. The
  role is in [docs/roles/coroner.md](docs/roles/coroner.md). `[open]`

- **A bluffing Archivist calls a teammate the Revenant** (Michael, Dec 27). It names the Demon, or a Minion who isn't the Revenant, as the Revenant, "to make
  town afraid to execute them". People already hold back from hanging anyone a reading names as the Revenant. That fear gives way at four or fewer alive, when a totem
  has been burned that day, or when they take the person for the Demon. The role is in [docs/roles/archivist.md](docs/roles/archivist.md). `[open]`

- **A Chronicler's three hide the Demon** (Michael, Dec 28). Depending on how many are alive, a bluffing or broken Chronicler names the Demon beside a Burden
  holder and either a real Minion or the town's top suspect. None of a Chronicler's three can have been the Demon, so it "could plausibly protect the demon".
  **It needs testing, because it may backfire:** if the Chronicler is caught, its three point at the Demon. The role is in
  [docs/roles/chronicler.md](docs/roles/chronicler.md). Owners **Beadle** (the bluff) and **Quill** (the broken gift). `[open]`

- **Eavesdropping on conversations** (Michael, Jan 1): "something to add to the exploration backlog: Eavesdropping on conversations." Michael
  gave no details.
  - **What's there already:** you can see who is talking with whom by day, as a card, but not what they say. At the tavern in the evening you hear
    some of the day's talk, with no names on who said it. Nothing like listening in on one conversation has been tried.
  - **Questions, from Vicar:**
    - What does it cost, and how much do you hear: everything, a part, or only the subject?
    - Can they notice you? The Dec 31 rule is that what you know never affects how townsfolk deal with each other. Being seen listening would be
      something they noticed themselves, so they could act on that.
    - Would evil watch its words, or say something false for you to hear?
    - What's left for the tavern to do?

  `[open]`

- **Peer pressure in votes** (Michael, Dec 23; left out of count-aware voting, Jan 1: "Leave out peer pressure"). Someone just short of a yes who sees many
  hands up may go over, and someone just over the line who sees nobody committed may decide on no. The design, and what to watch, are in
  [docs/design/voting.md](docs/design/voting.md), section 7. Anything built starts as a trial.
  - **"Wanting a hanging"** (section 8 there) moved with it, as it was always to come last. That's Vicar's small call. Someone who isn't convinced might
    vote yes because they want somebody hanged today. Michael likes it as an option and hasn't decided.

  Owner **Beadle**. `[open]`

## Numbers

- **Storyteller control over trace types** (Michael, Dec 21, from playtest 35941): let the
  Storyteller steer which kinds of trace appear, or set an algorithmic limit so a case doesn't get
  too many scent traces. `[open]`

- **Window sightings rise as the town grows watchful** (Michael, Dec 6, via Seneschal; from the
  Storyteller Phase 2 discussion). The chance of a window sighting rises night by night, for
  example 5% on night 0, 10% on night 1 and 15% from night 2. Street sightings don't change.
  - **A fixed rule of the world, not a Storyteller lean.** It applies the same way whoever is
    ahead, so the judge needs no work.
  - **First, a probe:** what share of glimpses come from windows today. That tells us how much
    the change can move.
  - **Size:** about half a day, plus a sweep.
  - **Expected effect:** fewer early sightings, which likely lowers good's passive win rate (43.8%
    on the latest sweep).
  - **Watch:** that days 1 and 2 don't feel empty, since early sightings also feed the player's
    vigils and legwork.

  Owner: **Beadle**.

  [tentative]

- **Revisit the Storyteller's good-lean trigger** (Michael, Dec 6, via Seneschal). As set
  (lean good when no evil is in the top half of the town's suspects), a good lean almost never
  fires: none of about 140 early nights in Quill's test games. So the Storyteller leans evil or
  stays neutral, and there's no self-balancing.
  - **Left as is for now,** since good's win rates are high enough that it needs no help.
  - **Quill's proposed alternative:** lean good when no evil is among the town's top three.
  - Recorded in [docs/design/storyteller.md](docs/design/storyteller.md).

  Owner: **Quill**.

  [tentative]

- **Let the Demon go off-route?** (Michael, Dec 20) Being seen out away from the murder block is
  fairly clearing today. Letting the Demon detour would spread suspicion across more of the people
  seen out. This would revisit Michael's Nov 17 rule that the live Demon never detours, so the
  judge doesn't allow for one. `[open]`

- **Let the player be poisonable?** (Michael, Dec 20) Reconsider letting the Poisoner target the
  player. `[open]`

- **Expendability in votes** (Michael, Dec 20): NPCs vote more readily for someone whose gift is
  spent. `[open]`

- **The Martyr may need a nerf** (Michael, Dec 20): its double confirmation, plus protecting a
  valuable gift, is powerful. `[open]`

- **Evaluate lowering `SUSPECT_NAMING_FLOOR` to the new nomination floor** (Michael, Dec 16, via
  Seneschal). The agency move (landed Dec 16) lowered
  `NOMINATION_FLOOR` from 0.40 to 0.32 for the nominator's bar. The two other places that read it
  keep 0.40 under their own constant, `SUSPECT_NAMING_FLOOR`, so the PR matches what was gated:
  - a day-defence naming a companion as its suspect (`sim/mind_defence.gd`);
  - a good NPC warming to whoever nominates or accuses someone it suspects (`sim/social.gd`,
    backing trust).

  Both mean "suspects about as much as it takes to nominate", and they compare the acting layer's
  softer suspicion, so they may belong at 0.32 too. When it's picked up, sweep
  0.40 against 0.32 and report what changes in game terms (how often defenders deflect onto a suspect, and how
  often the town warms to an accuser). Owner: **Beadle**.

  `[decided]` (to evaluate). Moved from BACKLOG.md, Dec 24.

## Medium features

- **Expanded dialogue and trust management** (Oct 20; design candidates; reworded Nov 18).
  [tentative]
  - **Built:** apologising for a specific incident, and the NPC-asked confidentiality
    promise (verified Nov 18).
  - **General requests spread through town chats:** "Someone should check Nisha" or
    "Someone should watch the Wharf", without outing a gift-holder. Hearing a request
    isn't volunteering or completing it.
  - **NPC credit for completing tasks:** a meaningful accepted task earns a small,
    non-repeatable rapport gain; later credit depends on what the NPC believes was
    accomplished. Don't reward incriminating results by default; prevent request spam.
  - **Responsibility and remorse after a bad hanging:** an NPC may feel guilt when their
    information helps execute someone who later looks innocent, based on perceived
    responsibility and known outcomes. (Oct 21)
  - **Ask what would change their mind:** expose friendship, conflicting information,
    distrust of the player, or preference for another execution as actionable
    resistance.
  - **Explain an execution's purpose:** propose an information-seeking execution (for a
    Gravedigger read) without asserting the target is the Demon.

- **Rapport expansion** (Michael, Dec 20). Does rapport do enough today, or is it mostly
  cosmetic? `[open]`

- **Should NPCs keep the same jobs?** (Michael, Dec 20) Randomized occupations are fun, but
  consistent jobs might make the cast more interesting as characters, for lore. `[open]`

- **The player's working assumptions: declaring the Changeling** (Michael, Dec 6; on hold since
  Dec 6). The player can declare the Changeling present or absent, merged with the Demon-type
  declaration into one "working assumptions" mechanic
  ([docs/design/changeling_declaration.md](docs/design/changeling_declaration.md) §10: Lantern
  leads, Herald does the UI and wording, Quill grades Workshop cases). Moved out of the Changeling
  item when it closed (Dec 18). On hold, not dropped; moved from BACKLOG.md, Dec 24.
  `[open]`

## Major structural work

- **How NPCs reason: Insight, reasoning styles and a working theory** (merged by Michael, Dec 20,
  from three items). What Insight does now, NPCs who approach the facts differently, and a
  committed listener reading new evidence through its theory. The three entries, as they stood:

  - **What does Insight do now?** (Michael, Nov 20, deferred) A general pass on what Insight
    does. It bundles two items. Owners Lantern and Beadle.

    - **Insight helps an NPC notice its own readings don't fit** (what's left of "NPCs voice
      doubt about their own readings", Beadle, Nov 20). The doubt and the line are built (#320,
      #316). Lantern says the judge's clash signal already catches a repeated pair flipping yes
      and no. The trigger is a flat 30% for everyone, though, and the item asked for higher
      Insight to notice a mismatch sooner. **Kept, low priority** (Michael, Nov 20). Owners Beadle
      and Lantern. [decided; triggers open]

    - **Higher-Insight NPCs weigh more broken-reading combinations** (Michael, Nov 19, with the
      Steward A3 fix). When a case holds several readings the listener doubts, the role check
      now weighs them symmetrically: all genuine, or exactly one broken
      (`CaseEval._doubted_role_fits`). The exact fix also weighs two or more broken at once,
      at 2^k role checks instead of k. The idea: sharper NPCs take the exact fix, duller ones the
      symmetric approximation. In 2 ten-NPC games (Nov 19), 43% of the role checks holding any
      doubted reading held two or more, up to four. Owner Lantern. **[tentative]**

    [deferred]

  - **Reasoning styles** (Michael, Dec 14). **Being tested (Michael, Dec 29):** small modules on three axes, in
    [docs/design/reasoning_styles.md](docs/design/reasoning_styles.md). The original entry: let different NPCs approach the facts differently, beyond
    Insight. The core example is intuitive against analytical:
    - **Intuitive:** Occam's razor and simple pattern matching ("this person's name keeps coming up in
      evil reads").
    - **Analytical:** weighs all the data, including some narrowing by elimination.

    It relates to the narrowing and player-agency review
    (`docs/design/npc_reasoning_player_agency_astra.md`, Astra, Dec 14), which suggests reasoning
    styles by character wait until the shared behaviour is understood, and to the narrowing and
    agency work (built in #1059; closed Dec 18). Owner: **Lantern** (the judge), with **Beadle** (how a style
    shows in what NPCs say and vote). `[open]`

  - **Persistence Confidence: a working theory that colours new evidence** (connections purge,
    Nov 17; Michael asked for it to be kept on the backlog). An experiment for live NPCs: a
    listener committed to a theory about someone (high Confidence) read new evidence through
    it, so moderate contrary evidence left the theory standing while a low-Confidence listener
    revised it. Tunnel vision of this kind fits "simulate a human mind". The connections
    refresh never read through a theory and live play didn't use it by default, so it is
    deleted with the purge. Revisit for the connections model. The code survives on the
    branch `archive/legacy-belief-final`. **[tentative]**

## From the Nov 13 playtest triage

- **The Test juror reporting a condition separately** (triage 5.1, the full version). #159
  built the cheap version: a premise → card link means "this card's line runs through that
  premise", labelled "given <premise>". The full version would have the juror say "if
  Fenwick is good, this is strong; Fenwick is good is moderate", which needs new juror
  machinery. **[later]**

## The connections model

- **"Not being seen out" as evidence** (Michael, Nov 21). Today nothing clears someone for not
  having been seen out at night: the judge ignores the chance of being spotted, and only a
  complete watch list or coverage says someone wasn't out. It goes under the circumstantial
  hub, since it's hard to confirm and subject to chance. From
  [reading_interpretation.md](docs/design/reading_interpretation.md) section 1.3. Owner
  Lantern. **[deferred, Michael, Nov 28]**

- **Honest claims followed in full** (Michael, Dec 22, after Lantern's A/B test). When someone claims a gift,
  NPCs would fully expect them to walk or stay home as it would; today they only partly expect it. Lantern's
  test, the same eight ten-soul seeds each way:
  - Of 684 matched views, all but one moved by less than 2 points.
  - Good won 7 of 8 against 6 of 8, too few games to separate from luck.
  - Average suspicion of an evil soul claiming a night-walking gift was 55% against 63%, so it may help evil
    bluffers, though that isn't firm.
  - **Lantern wouldn't build it.** A sweep would settle it, but with beliefs moving this little it isn't worth
    the time. Owner **Lantern**. [tentative]

- **Doubt in an NPC's sighting means "they might be lying"** (Michael, Dec 21; added at his request
  during the hold). Today a doubted witness's sighting partly counts as "said nothing". The real
  version hears NPC sightings in full, and moves the doubted share onto worlds where the witness is
  lying. It needs a solver change. Lantern's approximation barely moved NPC sightings: listeners left
  at 80% or more by one sighting went from 6 of 107 to 2 of 167. See V2 in
  `docs/design/nothing_explains_it.md` §7. Owner **Lantern**. `[tentative]` Moved from BACKLOG.md, Dec 24.

## Social and exploration knobs (from BACKLOG_WATCH)

- **Occasional free arrival search.** Sometimes grant a free ordinary search when moving
  to a new location. Exclude evidence searches; limit per location and phase so
  revisiting can't farm free actions. (Oct 21) [knob]

- **Diminishing trust changes near extremes.** Keep a normal band of 0.30–0.70; soften
  further losses below 0.30 and further gains above 0.70, with recovery toward the middle
  at normal strength. Review permanent grief and confidence caps separately. [knob]

- **Larger towns (12–15):** only after the core loop works at 7/10. [watch]

- **Dead NPCs:** no ghost votes for now; keep the door open (a final-day Séance vote).
  [watch]

## Performance (from BACKLOG_POLISH)

- **Decouple 1-trace murder scenes from the joint movement factor** (Audit Item 10). Normal
  1-trace scenes multiply each world by a single `w1[demon]` weight with zero crossing math or
  trust discounting, yet still spin up the full movement-factor pipeline; split them into a
  lightweight factor (respecting Scion succession when on script) and bundle trace items
  uniformly across scripts. Owners: **Lantern** + **Argon** (needs Lantern sign-off on
  `Connections` item grouping). `[open]`

- **Weigh a Lamplighter's count across every possible town** (Michael, Jan 1: "we can drop the trial but let's add a note to the exploration backlog as
  something we can possibly consider later"). It would score the count inside `ScoreWorld`, and not through `forced_out` and `_list_mix`.
  - **What it could save:** at most about 13% of the time, or 16% with an estimate for some repeated C# work. Argon measured that on one slow town with a
    Vindictus and a Lamplighter bluff (seed 200088, main at `fa7caad17`, with #1740 and #1758 in). Its slowest step took 24.9 s.
  - **Why it was dropped for now:** it would change what people believe. Lantern expects that counts which pin nobody down would start to nudge beliefs, so
    townsfolk get sharper, and that a count which does pin people down would stop feeding into other clues. That's from reading the code. No trial was built.
  - **If it comes back:** Lantern would judge the same moments both ways in about 20 ten-person towns, half with a real Lamplighter and half with a
    bluff. That takes two to three hours.

  Owners **Argon** (speed) and **Lantern** (beliefs). `[open]`

- **Solver speed plan: additive night roles, fewer repeated sums** (Michael, Jan 1). **Waiting for Michael's go-ahead: start none of it until then.** It comes from an outside
  review of the solver, Argon's assessment of that, and Seneschal's reading of the code. The timings are Argon's.

  **The steps, in order:**
  1. **Take fresh timings first.** Good townsfolk lying (#1800) may change what's slow.
  2. **Small wins:**
     - In `CaseEvalKernel.ComputeClassMovementScores`, skip classes with `dead == 1`. From reading the code it's safe, since their likelihood is zeroed later, in the leave-one-out path too.
     - Reuse a `ScoreWorld` result for worlds that movement can't tell apart. The reuse key must include the Burden holders the factor reads (Unrequited, Ill-Omened, Marked),
       and not only evil, Demon and converted. `ScoreWorld` was 9% of one ordinary town and 3.6% of a Maniac town, so that's the most this could save.
     - The Monitor's O(N²) pass, and taking `Monitor.broken_chance` out of the shared cache key.
  3. **Profile `channel_sum_product`,** which is 26% to 30% of games without a Maniac.
  4. **The large rework:** move the Vindictus's hidden nights and the Maniac's home nights out of the GDScript branching (`_dark_mix`, `_home_variants_batch`) and into per-night
     work in C#, with the factor trees kept in C# behind handles. The Vindictus alone first, then the Maniac.
  5. **Later:** share compiled cases between listeners.

  **Cautions:**
  - **Nights aren't independent.** Invented sightings (contests), a broken Lamplighter, the Demon's type and the Maniac's bell each span nights. So the costs won't become purely additive, and a product over
    nights isn't automatically exact.
  - **Keep the rules in `_but_the_demon` and `dark_nights.gd`:** only the Demon is hidden (Michael, Dec 29), and the contest balance comes from the ordinary night, so evil lies as often on a dark night.
  - **Hidden and home nights also affect** contests' `alt[2]` and the Warden's `guard_alt` (Argon).
  - **Sharing between listeners mustn't let one person's private knowledge reach another's reasoning.** Lantern reviews that closely.
  - **Reordering sums can cause rounding drift,** so the speed-change rule in `CLAUDE.md` applies.

  **Not pursued:** replacing Connections with a small set of sampled theories for each person, or shrinking `WorldDomain` itself.

  Owner **Argon**, with **Lantern** reviewing. `[open]`

## Formerly tabled

- **NPC-to-NPC credibility.** The player now has two numbers with each NPC (rapport and
  credibility). Split NPC-to-NPC trust the same way, so liking someone and believing
  their word can differ; source doubt is the natural place it plugs in. (Nov 1) [open]

  > **Tabled Nov 18 (Michael):** the interpersonal side of NPC relationships is already a bit
  > hard to read, and a second NPC-to-NPC number would dilute it further.

- **Medium relays: later social consequences.** Relays keep both sources, the original
  and visit times and the original's health. Still open: who gains or loses trust, or is
  blamed, when a relay is challenged. (Oct 23) [open]
  - **Trust dynamics around sources.** A relayer may name their source outright, at the
    cost of that person's trust; evil may try to trace an unnamed source ("the Seer told
    me") back to a person, to kill or frame them. (Oct 19)
  Bundled and tabled (Michael, Nov 18).

- **Role hints from workplaces and haunts.** Occasionally reward searching an NPC's
  workplace or haunt with an attributed hint about their claimed or possible gift.
  Searches shouldn't become guaranteed hidden-role checks. (Oct 21) [open]
  Tabled (Michael, Nov 18).

- **Situational credence modifiers** still to settle: early disclosure, a quiet night as a
  credence boost, admission against interest, consistency over time, role-specific
  confirmations. [open]
  Tabled (Michael, Nov 18).

- **Talking to a group:** 3 questions per phase, split among anyone at the spot. [open]
  Tabled (Michael, Nov 18).

