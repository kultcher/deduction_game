# Demonologist backlog

The single to-do list, sorted by effort. DESIGN.md stays the record of how things work
and why. Built, settled and parked items move to [BACKLOG_COMPLETED.md](BACKLOG_COMPLETED.md);
presentation-only work (flavour, wording, visual flair) lives in
[BACKLOG_POLISH.md](BACKLOG_POLISH.md); exploratory mechanics (new roles, places, ideas
still being shaped) live in role_exploration.md. Items being watched, and knobs to reach for
only if needed (`[watch]`, `[knob]`), live in [BACKLOG_WATCH.md](BACKLOG_WATCH.md); tabled items are
in the Tabled section at the bottom.

**Priorities (Michael, Nov 20 reprioritization):** clear section 2 (small features and
tuning) as far as possible, plus "Graded gossip". The rest of sections 3 and 4 waits.
(Nov 20, later: "Insight helps an NPC notice…" moved into the deferred "What does Insight do
now?".) Each lead has
its owners and order from Seneschal.

**State of play (Nov 16):** the connections belief model is on in play, and since purge
phase 3 (Nov 18) it's the only one (design and spec in [docs/belief_model.md](docs/belief_model.md)).
The Nov 13 playtest triage is closed: what's left of it is in
[section 5](#5-from-the-nov-13-playtest-triage-moved-nov-16), and the connections build's
own open items are in [section 6](#6-the-connections-model-open-items). The full triage
record is `docs/archive/playtest_triage_2026-11-13.md`.

**Contents** (every open item, by section; closed ones are in BACKLOG_COMPLETED.md; `*` = in progress: a lead is building it or its PR is open)

- [1. Bugs and quick fixes (hours, low risk)](#1-bugs-and-quick-fixes-hours-low-risk)
- [2. Small features and tuning (a day or so each)](#2-small-features-and-tuning-a-day-or-so-each)
  - [Cases and the Workshop](#cases-and-the-workshop)
    1. Argon's audit: cleanup `[decided]`
    2. A case-strength helper that names what would firm the case up `[decided: direction; not started, Michael, Nov 28]`
  - [NPC behaviour](#npc-behaviour)
    1. Legwork that shapes the meeting `[open]`
    2. \*Passing information on: hidden sources and deliberate seeding `[decided]`
    3. Evil seeds made-up information through a trusted townsperson `[tentative]`
    4. A gift-holder seeks protection before revealing `[decided: direction]`
    5. Good NPCs lie tactically `[open]`
    6. Pointing the player to who knows more `[decided]`
    7. Sexton bluffs: fake tolls, and a toll-less Sexton draws doubt `[decided]`
  - [Numbers](#numbers)
  - [Tentative social tuning (Oct 20–21 discussion)](#tentative-social-tuning-oct-2021-discussion)
  - [Performance](#performance)
- [3. Medium features (several days; touch a few systems)](#3-medium-features-several-days-touch-a-few-systems)
  1. Expanded dialogue and trust management `[tentative]`
  2. The Augur rework: Hot, Warm and Cold `[decided]`
  3. The Confessor rework: a summons at night `[decided]`
  4. The Martyr rework: a public declaration `[decided]`
  5. The Changeling (Minion) `[open]`
- [4. Major structural work (a week or more; design first)](#4-major-structural-work-a-week-or-more-design-first)
  1. Smarter evil `[deferred]`
  2. Vigil redesign: requests to watch a suspect `[decided: requests; rename open]`
  3. What does Insight do now? `[deferred]`
  4. The Breathstealer overhaul `[decided: add; option open]`
  5. Burdens: what's left after landing `[open]`
  6. Learning resources: tooltips, an in-game wiki and a tutorial `[decided: direction]`
  7. Player toolbox `[open]`
  8. A case archive `[decided: direction]`
  9. Scoring system `[open]`
  10. Storyteller/director and solvability check `[open]`
- [Release readiness](#release-readiness)
  1. Platforms and resolution `[decided: direction]`
  2. Developer tools in player builds `[decided]`
  3. A Settings menu `[decided: direction]`
  4. A title screen, or main menu `[decided: direction]`
  5. How to Play `[decided: direction]`
  6. Credits, licences and a visible version `[decided: direction]`
  7. Quit confirmation `[decided: direction]`
  8. Case notes that are actually saved `[decided: direction]`
  9. Mid-case save and resume `[decided: direction]`
  10. Basic UI sound effects `[decided: direction]`
  11. A "case history" module `[open]`
  12. Shrinking the assets `[decided: direction]`
  13. Sharp UI plaques at 1440p and 4K `[decided: direction]`
  14. Architecture cleanup `[decided: direction]`
- [5. From the Nov 13 playtest triage (moved Nov 16)](#5-from-the-nov-13-playtest-triage-moved-nov-16)
  1. An NPC defender's challenge isn't stored as a case `[deferred, Michael, Nov 13]`
  2. The Test juror reporting a condition separately `[later]`
- [6. The connections model: open items](#6-the-connections-model-open-items)
  1. Brute kills scored as hexes on custom scripts `[later]`
  2. Gift doubt for readings the judge doesn't check `[open]`
  3. Persistence Confidence: a working theory that colours new evidence `[tentative]`
  4. "Not being seen out" as evidence `[deferred, Michael, Nov 28]`
  5. Observable actions as evidence (Stage 1B) `[tentative]`
- [Tabled](#tabled)
- [Closed](#closed)

Tags: **[decided]** = direction agreed, ready to build; **[open]** = path not chosen yet;
**[watch]** = no change, keep an eye on it; **[tentative]** = proposal for later design or
tuning review; **[knob]** = not planned, a balancing tool to reach for only if needed. **[deferred]** = held
for the bigger design work (Michael, Nov 20).
Sources (playtest seeds, dates) are in parentheses.

**Tracked in [docs/meeting_flow_plan.md](docs/meeting_flow_plan.md)** (not repeated here):
rebuttals and excuses at the trial, outing yourself to defend someone, NPCs pushing back
on nominations their own information contradicts (supporters, slice M2c); vote talk and
vote resistance lines, including "when they agree and still vote no, they say why"
(M2d); the VN courtroom (M3a); the bot cutover and balance sweep
(M4).

**Deferred (Michael, Nov 8)** and not on the active list: premises step 4 (Scion/Revenant
and movement premises, `docs/premises_plan.md`); contradiction callouts and poses on the
courtroom stage; the live seat-by-seat player vote (meeting plan stretch A); procedural
towns. The Minion premise was folded into "evil" (Michael, Nov 20); it may return with
step 4.

---

## 1. Bugs and quick fixes (hours, low risk)

No known bug that moves golden is waiting. Fixed since Nov 17: a case with no cards answered
from an older compile (#192); an evil Medium's relay about the first victim naming night 0
(Beadle); a relayer cut from the sighter contest (#265) and a Night Watch list naming the
listener (#273), both Lantern's; defenders weighing secrets the game can't deal (#432,
Lantern). Nothing is open here.

## 2. Small features and tuning (a day or so each)

### Cases and the Workshop

- **Argon's audit: cleanup** (Michael, Nov 19, approving all four groups;
  `docs/maintenance/bloat_and_obsolescence_audit_2026-11-19.md`). Groups 1, 4, Tier 1–2 file
  splits, and the obsolete flags (`ALLOW_NO_GIFT_DENIAL`, `USE_FLAVOR_SECRETS`) are done
  (see `BACKLOG_COMPLETED.md`). **Still left:**
  - **Golden-moving:** removing `LEGACY_EXTRA_SHIFT_DRAW` (`sim/tuning.gd`, `sim/world.gd`) is
    deferred (Michael, Nov 20) — reshuffles every deal (~25–30 suite fixes). Decide whether to
    drop it or leave it permanently.
  - **Tier 3 file splits** (`workshop/jury.gd`, `reason_attribution.gd`, `live_assessment.gd`,
    `shared_ledger.gd`, `reasoner.gd`, `ui/case_workshop.gd`) — held until the Connections purge
    removes the remaining legacy code in those files.

  [decided]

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
  - **Not started, and stays on the backlog** (Michael, Nov 28).

  [decided: direction]

### NPC behaviour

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

- **Passing information on: hidden sources and deliberate seeding** (Michael, Nov 21; widened
  to every role Nov 28). It began as "a hidden Seer seeds its readings into the gossip
  network": before revealing, a Seer passes its information through someone it trusts, as
  hearsay, so the town is pointed the right way without exposing the Seer. Michael (Nov 28)
  made it general. The design is in
  [reading_interpretation.md](docs/design/reading_interpretation.md) section 1.7.
  - **The source is always hidden** when information is passed on: in private, to the player,
    and at the meeting. The exceptions are a dead person's reading, and anything the source has
    since said publicly.
  - **Deliberate seeding,** by any good role: a holder picks someone it trusts and passes its
    information on.

    | Constant | Value | What it does |
    |---|---|---|
    | `SEED_TRUST_MIN` | 0.7 | how much the holder must trust someone to seed through them |
    | `SEED_CHANCE` | 0.35 | the chance to seed, ×1.5 when the reading points at a suspected Demon |
    | `SEED_RELAY_CHANCE` | 0.4 | the chance the person seeded passes it on |

  - **"Ask about <person>" no longer depends on that person's gossip.** What surfaces goes by
    role:
    - asking "are you the Seer, or have you heard of one" surfaces a Seer reading the NPC has
      heard, always, with the source hidden; likewise for each role;
    - asking about the dead always surfaces their claim and readings, if the NPC knows them;
    - an evil NPC surfaces such information 25% of the time, and never if it incriminates the
      Demon.
  - **Hidden sources built** (Nov 28): Lantern's #599 and #607 (an unnamed relay in the belief
    model), Quill's #602 (unnamed sightings and private relays as evidence) and Beadle's #613
    (the NPC side: passing on unnamed, the player's tiers, the dead named, evil's 25%).
  - **Deliberate seeding built** (Nov 29, Beadle's seeding PR, `sim/social_seed.gd`).
  - **Evil access check built** (Nov 29, Beadle's evil-access PR): an evil NPC passes on a
    reading or claim only if it heard it, or has since talked with whoever heard, told or first
    said it. With that, the item is built.

  Owner Beadle. [decided]

- **Evil seeds made-up information through a trusted townsperson** (Michael, Nov 28). The evil
  mirror of deliberate seeding: an evil NPC passes a made-up reading through a good person who
  trusts it, so the lie spreads with the source hidden. A possibility for later. Owner Beadle.
  [tentative]

- **A gift-holder seeks protection before revealing** (Michael, Nov 21). A Seer planning to
  reveal looks for protection first, from the player or a known Warden. Same source; it may
  generalise. Owner Beadle. [decided: direction]

- **Good NPCs lie tactically.** (Nov 3 plan v8, zone 17; reframed Nov 18, Michael) Hiding a
  secret errand already exists (Beadle verified, Nov 18). Two cases are open:
  - **Shielding a friend:** not built. A good NPC bends the truth to cover someone it trusts.
  - **Lying about one's role:** may a good NPC lie about their gift, for example a Veteran
    falsely claiming another gift to draw the Demon's attack? Michael (Nov 18): yes, with a
    reason (avoiding or drawing the Demon's attention), fairly uncommon, possibly tied to
    Confidence. It doesn't volunteer the lie and picks the most harmless one available.
    Part of the secrets rework (`docs/design/secrets_rework.md`, sections 2 and 10.1).
  - **Retracting a public claim** to back into another gift, for good and evil, belongs here
    (Michael, Nov 19; see "More rebuttals after a caught lie").
  - **Gift-hiding fear should follow the gift's value to the Demon** (Beadle's idea, folded
    in Nov 20). How much a good NPC fears revealing its gift should follow the per-role
    kill-score table, not be the same for every info gift.
  A caught lie still implicates strongly, so both need care. The "holds their claimed
  gift" premise was merged into "is good" (Michael, Nov 20); revisit if this is decided.
  [open]

- **Pointing the player to who knows more** (Michael, Nov 29). When the player asks an NPC
  about someone, the NPC can point to who would know more: "{friend} would know more about
  them." It builds on the friendship reports NPCs already give, and pairs with friends knowing
  each other's haunts (Lantern's `known_haunts` extension). Michael expects it to be mostly
  wording. Owners Beadle (when it's said) and Herald (the wording, for Michael). [decided]

- **Sexton bluffs: fake tolls, and a toll-less Sexton draws doubt** (Michael, Nov 30; playtest
  90470, Coroner #665). An evil Sexton bluffer never claimed a toll, and nobody noticed a
  Sexton who never rang. Michael says yes to both:
  - **evil Sexton bluffers fake tolls;**
  - **the town grows doubtful of a Sexton that never tolls.**

  Not yet assigned (Michael). Likely Beadle for the bluff, with Lantern for the belief side.
  [decided]

### Numbers

### Tentative social tuning (Oct 20–21 discussion)

Candidates for a unified retuning proposal, not approved changes.

### Performance

The one performance item, "Late-game meeting and presenting cost", is in
[BACKLOG_WATCH.md](BACKLOG_WATCH.md) (Michael, Nov 18); performance work is Argon's.

## 3. Medium features (several days; touch a few systems)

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

- **The Augur rework: Hot, Warm and Cold** (Michael, Nov 21–22; released to build Nov 28).
  Design in [docs/design/augur_rework.md](docs/design/augur_rework.md). Each night the Augur
  learns how close it came to evil in its first free part of the day:
  - **Hot:** the Demon was in the same building. The Demon learns of it that night.
  - **Warm:** the Demon was on its block, or a Minion was in the same building.
  - **Cold:** neither.

  Marked can give a false Hot or Warm; a Scion that hasn't triggered gives no Hot. Whether
  Hot is too strong is checked in play. Owners: Lantern (the judge), Beadle (movement, and the
  Demon's targeting), Herald (the text). Moves golden. [decided]

- **The Confessor rework: a summons at night** (Michael, Nov 22 and 28; released to build
  Nov 28). Design in [docs/design/confessor_rework.md](docs/design/confessor_rework.md). Each
  night the Confessor summons one person to a place: the summoned person's workplace or either of
  their two haunts, a third each (Michael, Nov 28).
  - **The result:** a good person is learnt as good. Otherwise the Confessor forgets who came,
    but knows where. Marked triggers the forgetting half the time.
  - **The summoned person doesn't remember it** (Michael, Nov 28): out as if in a trance, it
    honestly says it was home, like a Sleepwalker. So the Confessor can be bluffed, and its
    reveal can explain someone's sighting.
  - **The choice is made in the moment:** it can't be announced in advance or asked for by
    the player.
  - **Not the same person two nights running.**
  - **An evil person summoned still acts:** the summons first, then its own action. It can
    be seen on its home block, the summons's block, or its own target's. It doesn't remember
    the summons either.

  Owners: Beadle (the choice, the accounts, evil's excuses), Lantern (being summoned as a
  reason to be out), Herald (the text and lines). Moves golden. [decided]

- **The Martyr rework: a public declaration** (Michael, Nov 22 and 28; released to build
  Nov 28). Design in [docs/design/martyr_rework.md](docs/design/martyr_rework.md).
  - **The declaration:** once per case, at the meeting's end, once a hanging is decided, the
    Martyr may declare. If the condemned is good, the Martyr hangs instead, proving both good.
  - **When it can't:** for a nomination it voted yes on.
  - **When it fails:** when the Martyr is poisoned or Delusional.
  - **Bluffing:** evil may bluff a declaration.
  - **When an NPC declares:** Beadle proposes the thresholds. They weigh its trust in the
    condemned, the value of the condemned's gift (a first-night-only gift, such as the
    Clerk's, rarely), and the state of the game (less picky as the town shrinks).
  - **It retires** today's Martyr-bluff behaviour (#412).
  - **Built (Nov 29, Beadle's Martyr PR, `sim/martyr_declare.gd`),** held for Michael's OK on
    the thresholds (`Tuning.Roles.MARTYR`). Still to come: Herald's cutscene and narration, and
    accusations that cite a failed declaration.

  Owners: Beadle (declaring and bluffing), Lantern ("nothing happened" in the judge), Herald
  (the declaration and its lines), Herald and Limner (the execution cutscene, for a save and
  for a failed or bluffed declaration). Moves golden. [decided]

- **The Changeling (Minion)** (Michael, Nov 30; accepted for the backlog the same day). Each
  night it walks every block, appearing as a different person on each, which sows distrust and
  puts decoys at murder scenes. Exploration in
  [docs/design/changeling.md](docs/design/changeling.md).
  - **The weakness is open.** Michael leans towards "the faces it wears are people it met that
    day", so the false sightings trace back to it.
  - **The solver risk** (Michael): think very carefully about how it affects the judge when
    it's on a script. It changes how NPCs read someone seen out at night when they shouldn't
    be. One risk is the judge deciding "it's probably the Changeling", so that every night
    sighting becomes meaningless. That would also give a walking Demon a lot of cover.
  - **Lies about oneself** (Michael): he wants a much stronger reaction when an NPC hears a
    lie about itself that it knows is false, such as "I saw you out" when it was home. With a
    Changeling on the script, that reaction has to soften, since a good soul could genuinely
    be mistaken about another good soul's night.

  Owners: Beadle, Lantern. [open]

## 4. Major structural work (a week or more; design first)

- **Smarter evil** (Michael, Nov 20: three items folded into one, deferred with the bigger
  design features). Options note: [docs/design/evil_truth_timing.md](docs/design/evil_truth_timing.md).

  - **Evil sometimes tells the truth (start by faking it).** (user + Claude, Oct 25) A
    reading from a source who is evil in a world is uninformative there, so a reading that
    checks out is near-proof its source is good. Make it partial: an evil source's content
    is true with probability t, noise otherwise. Correct readings then exonerate less;
    false readings still implicate strongly. Same cost. Set t from the simulation (how often
    fake readings happen to be true in a bot run), not by hand, and re-measure whenever
    evil's reading strategy changes. Quill (Nov 18, 40 bot games): fakes are true 38% of the
    time against 45% by chance, so the judge's side changes nothing today. Michael (Nov 18)
    wants evil smarter about *when* it lies; options in
    [docs/design/evil_truth_timing.md](docs/design/evil_truth_timing.md), awaiting his call.
    [decided: add; t measured]

  - **Throw a teammate under the bus:** a pressured minion distances themselves from the
    Demon; the Demon goes along with town conclusions to build trust. Michael (Nov 17):
    decided, but survey what's already built first (he believes a fair amount exists: a
    Minion distancing itself under pressure, the Demon going along with the town even
    against a Minion), and report what happens and what's missing before building the gaps.
    Owner Beadle. [decided: survey first]

  - **Revenant seeks execution** (draws suspicion on purpose) and **NPCs search for
    totems**. The Revenant is often invisible. (55774) [decided]

  - **Evil's fake self-doubt and the Poisoner nudge** (Beadle's proposal; Michael, Nov 20).
    Since "A reader's self-doubt points at the Poisoner", evil's fake gift self-doubt also
    nudges Poisoner suspicion toward whoever was seen on its block, its own teammate
    included. Smarter evil could aim it (voice the doubt when an innocent was near) or avoid
    it (stay quiet when a teammate was). Owner Beadle.

  - **Fewer bare accusations** (Michael, Nov 22): evil should make roughly 10% fewer accusations
    with no evidence behind them, since they still read a little obvious.

  [deferred]

- **Vigil redesign: requests to watch a suspect** (Michael, Nov 29, via Herald's tutorial
  session; it replaces the Nov 20 deferred "Vigil request and reward rework"). Owners Beadle (the
  requests) and Herald (the wording). Queued after Beadle's current work; the tutorial uses this
  request form on both nights, so it's built before Herald's tutorial controller needs it (timing
  with Herald).

  - **The requests** `[decided]`: an NPC asks the player to keep vigil on someone it suspects. This
    replaces the "watch my block" requests, which no longer make sense now that the Vigil sees only
    people leaving their homes.
  - **Michael's concern:** a request might point too strongly at evil. If it does in normal play,
    NPCs ask less often.
  - **The rename** `[decided]` (Michael, Nov 29, via Seneschal): the Vigil is "Lookout" in everything
    the player sees; internal names can stay. Herald does the player-facing rename.
  - **Carried over from the Nov 20 item:**
    - **Ward promises should outrank vigil promises.** Raise the value of a kept ward promise
      and add plausible-success credit for a kept ward followed by a deathless night.
      Warden/Veteran intervention stays an alternative, not a reason to deny credit. Base
      credit on what the listener can observe; avoid crediting promise, protection and
      outcome twice. [decided: direction; amounts open]
    - **A vigil-specific anger line** (Michael, Nov 21): the broken-promise anger line stays
      generic for wards and vigils until this rework settles how vigils are asked for; then
      Herald writes the vigil one.

  [decided: requests; rename open]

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

- **The Breathstealer overhaul** (Michael, Nov 17: needs a thorough rework before any
  more tuning; the items below feed it). **The Breathstealer confirms the good.** It only
  silences the good, so a silenced person is proven good. Options: (a) it may silence a suspected teammate as cover; (b)
  silence goes quiet: not announced, the victim stonewalls with a small private tell, and
  evil can feign it; (c) both. Two more routes: a good secret that inflicts the same
  silence (a vow, a sore throat), and an optional silence that may skip days. (96773,
  Oct 19) [open]

  **Measured Nov 14–15** (Tally's sweep and Bailiff's mocks;
  `docs/archive/project-docs/inert-breathstealer-sweep-2026-11-15.md`): Breathstealer deals
  favour good by 18–32 points over other deals, and the hunt (#157, silencing on about 90%
  of days) didn't change that. A Minion with no ability at all does 10–19 points *better*
  for evil than the Breathstealer. At 10 NPCs the "silenced, so likely good" factor
  (`PublicEvidence.factors`, ×0.66 on the odds) is about 40–45% of that gap; at 7 almost
  none. A remote Breathstealer that leaves no trail is hanged as rarely as an inert one but
  still loses about as often as the hunting one; silences that last until it dies barely
  help evil. Hunch: a silenced person keeps their vote and has usually spread what they
  knew already, so taking a voice costs good little. Not run: the remote and lasting
  versions in passive cells. No decision yet.

  **The judge lets a silencing victim be the Breathstealer** (Quill, Nov 17; playtest
  26532, case #90; details in Quill's handoff entries on #173 and #177). The "who was near
  each silencing" factor averages over a world's Minions without asking which one holds
  the gift, so every listener kept "Greta is the Breathstealer" alive although Greta had
  been silenced. A mock fix took the case against Isolde to 92–98% for every listener,
  but on the earlier belief model it also raised suspicion of Isolde before any case was
  presented (Bartholomew 12% → 43%, Fenwick 22% → 60%), so the town got there largely
  without the player. Not measured under connections. Not built: it folds into the
  overhaul.
  - **Seen with the silenced.** (user, Oct 25) Being somewhere with a person who was later
    breath-stolen should add a little suspicion, enough to reward noticing it, without the
    player linking every location card. Options: (a) a flat circumstantial amount for
    everyone who shared a location with the silenced that day, scaled by how many others
    were there (a deliberate exception to "NPCs only know what they can see"); (b) a
    presentable "town comings and goings" card sharing the player's sightings of the day at
    once. [decided: add; option open]

    Since Nov 10 the judge weighs "who was near each silencing" itself
    (`DayPresence.breath_factor`), and since #157 (Nov 14) it assumes a Breathstealer that
    hunts. Check what's still missing for the player before choosing an option. (Folded in Nov 18, Michael.)

- **Burdens: what's left after landing** (from "The secrets rework", which landed in #547,
  Nov 23). Design in [docs/design/burdens.md](docs/design/burdens.md). On deck there: Carouser and
  Sleepwalker 2.0; later, Night Caller, Objector and Grudge.
  - **Ways to discover and confront secrets:** sightings that don't fit, confidants, a
    "you have a secret" card used as leverage. (Personal items came out on Nov 19, when
    Michael decided to remove them.) [open] (Folded in Nov 18, Michael.)
  - **Softer secret breaches.** Secret-keeping rapport now decays nightly. Still to review:
    first-use and repeated breach losses and the permanent caps, keeping a real betrayal
    consequence while allowing proportionate recovery, with apologies and confidentiality
    promises. [decided; values open] (Folded in Nov 18, Michael.)

  [open]

- **Learning resources: tooltips, an in-game wiki and a tutorial.** (Nov 3 plan v8, zone
  18; restored Nov 8) Three layers, from one data registry so they never drift:
  1. **Tooltips and terms:** extend `ui/text_terms.gd` beyond roles and people to the
     mechanics (Marked, Delusional, On the Block, Vigil, Ward, Clemency, Traces,
     Circumstantial, traits, night order), plus tooltips on UI controls.
  2. **In-game wiki / field manual:** replaces the plain Help text with a searchable,
     hyperlinked codex, opened by clicking a term in the log, speech or cards.
  3. **Guided tutorial:** a curated 7-NPC case with light coach marks (moving between
     blocks, vigils and traces, building and framing a Workshop case, the trial). Build it
     after the meeting and premises work settles, so its steps don't churn.
     - **The introductory case is decided** (Michael, Nov 29), for the small playtest: a fixed
       three-day, 7-NPC case on settled roles, with no burden. It can be failed, and a wrong
       hanging resets to day 3. Traces get their own tutorial. Design in
       [docs/design/tutorial.md](docs/design/tutorial.md). Owner Herald, with Beadle scripting
       the NPCs.

  Layers 1 and 2 are UI and data only and can be built any time. [decided: direction]

- **Player toolbox:** Autopsy, Séance, Scry, Binding circle; demon types with bestiary
  entries; exorcism / true-name alternate win. [open]
  - **Progression and the toolbox scoped** (Michael, Nov 21):
    [docs/design/progression.md](docs/design/progression.md). Score gives XP and levels,
    which unlock characters, roles, tools, perks and challenges. Two tool slots, and tools
    generate cards. Tool and perk pitches are listed, all with placeholder names.

- **A case archive** (Michael, Nov 21). Past cases are kept per profile, with lifetime
  stats (Demons named, lies caught and so on), and each one can be replayed through the grim
  reveal. It's part of progression and shares the end screen with the reveal and scoring
  ([grim_reveal.md](docs/design/grim_reveal.md)). The details wait for the progression
  design note. Owner Herald. [decided: direction]
- **Scoring system:** identification credit (separating evil alignment, the exact minion
  gift and a useful execution), accuracy of guesses with confidence, and why the player
  lost (wrong read / missed / never available / failed to persuade). Absorbs the removed
  voting prompt and the Scion credit rule. (61251: Jory identified as evil but guessed
  Breathstealer; executing the Revenant turned the last good NPC.) [open]

- **Storyteller/director and solvability check:** poisoned readings become arbitrary
  (chosen plausibly) rather than inverted; check that a case can be solved. [open]
  - **Storyteller-driven Medium visits.** Today the Medium visits the most recent dead it
    hasn't visited (Demon victims first). Eventually: "I was called to Hollis's home to
    commune with his spirit", chosen by a director. (Oct 19) [open] (Folded in Nov 18, Michael.)

---

## Release readiness

From Argon's release audit ([the release audit](docs/maintenance/codebase_and_release_audit_2026-11-27.md), merged in #563). Michael accepted these on Nov 27. Each cites
the audit section it comes from. The fix-as-you-go bugs went straight to the leads, so they
aren't here. The UI ones are fixed (Herald, #579), and so is the Workshop cache reset
(Lantern, #574).

- **Platforms and resolution** (audit Part 2, and P2 item 11). Windows is the primary target, and
  the Steam Deck (1280×800, 16:10) is worth pursuing. The scope:
  - readable fonts at 720p and on the Deck;
  - a clamp for the ultrawide centre stage;
  - clamped windows;
  - bundled open-licence fonts.

  **From now on, new UI is checked at 1280×800 as well as 1080p.** Owner Herald.
  [decided: direction]
- **Developer tools in player builds** (audit P1 items 7 and 8).
  - **Hidden in release builds:** the Debug checkbox, Write dev log, and the raw command line.
  - **Kept:** the case seed box, since players may share seeds.
  - **Logging:** the logging itself stays, since Michael plans a case history that may build on
    it (below). The end-of-case file dumps stop going into the player's log with an OS path,
    and the heavy tracing is gated on a debug flag. How much feeds the case history is to decide
    with Michael.

  Owners Herald, with Bailiff. [decided]
- **A Settings menu** (audit P0 items 4 and 5): display mode, resolution, UI scale, music
  volume and mute, and reduced motion remembered. Owner Herald. [decided: direction]
- **A title screen, or main menu** (audit P1 item 9). Owner Herald. [decided: direction]
- **How to Play** (audit P1 item 9): after the mechanics settle, under onboarding ("Learning
  resources", section 4). Owner Herald. [decided: direction]
- **Credits, licences and a visible version** (audit P1 item 9). Owners Herald, and Bailiff for
  the version. [decided: direction]
- **Quit confirmation**, including the window's close button (audit P1 item 6). Owner Herald.
  [decided: direction]
- **Case notes that are actually saved** (audit P1 item 6). Today they say "saved as you type",
  but live only in memory. Owner Herald. [decided: direction]
- **Mid-case save and resume** (audit P1 item 6). A large item: Herald for the UI, and the sim
  state needs Lantern and Beadle. [decided: direction]
- **Basic UI sound effects** (audit P0 item 4). Owners Herald, and Limner for sourcing.
  [decided: direction]
- **A "case history" module** (Michael's idea, Nov 27): a post-game breakdown, possibly built on
  the logging (above). It's to shape with Vicar. Related: "A case archive" (section 4) and the
  grim reveal. [open]
- **Shrinking the assets** (audit P2 item 10). Compress and prune about 380 MB of lossless PNGs
  and unused prototype folders, likely much of it redundant. Do it late, and show Michael samples
  before any lossy step. It belongs to the final phases. Owner Limner. [decided: direction]

- **Sharp UI plaques at 1440p and 4K** (audit Part 2, item 5, the second half; Michael, Nov 27).
  Low priority.
  - **The problem:** plaques and signs are shrunk on the CPU to about 34 px at logical size,
    then stretched by the content scale, so they blur on high-DPI screens. The first half of
    that audit item, the cache leak, is fixed (Herald, #579).
  - **The fix:** keep the art at full or 2× resolution, and draw it as a nine-patch with
    separate source and screen margins, through a custom draw or RenderingServer's nine-patch.
    That drops the CPU resize.

  Owner Limner, with Herald consulted on `ui/theme.gd`. [decided: direction]

- **Architecture cleanup** (audit Part 4; Michael, Nov 27). It's opportunistic: do each part
  when a lead is already working in that code.
  - Retire the remaining GDScript solver mirrors, and the dead ModeGdscript and ModeVerify
    scaffolding.
  - Give the burden and modifier codes, and the GDScript↔C# wire strides, one definition.
  - Fold the scattered hard-coded role checks into RoleRegistry.
  - Flatten the deep `extends` chains and the runtime `load()` cycles, and fix the sim→workshop
    and workshop→game layer inversions.
  - Split the largest files.
  - Consolidate `ui/main.gd`'s modal state into one overlay stack, and unify the duplicated VN and
    courtroom stage (Herald).

  **Not part of this:** a single source for tuning values, done by Argon (#577): the C# kernels
  now take their tuning values from `sim/tuning.gd` rather than keeping copies.
  [decided: direction]

## 5. From the Nov 13 playtest triage (moved Nov 16)

Everything decided in the triage was built in #149–#162; the record, with the small calls
made on Michael's behalf, is `docs/archive/playtest_triage_2026-11-13.md`. These were left:

- **An NPC defender's challenge isn't stored as a case** (triage 4.5; step 4). With the
  connections model, a defender's challenge keeps today's small floor under the challenged
  teller and does nothing else, so NPC defences barely move belief. Storing the defence as
  a case of its own (the defender's cited cards and challenge, weighted by trust in the
  defender, fading) would make the meeting symmetric: defences start to work for good and
  evil alike, and a trusted evil defender can blunt a true reading. Separately, NPC
  defences should cite exonerating evidence the way accusers cite incriminating evidence;
  that may be a dialogue-level change. Needs a paired sweep cell before deciding.
  **[deferred, Michael, Nov 13: promising, after the connections build]**
- **The Test juror reporting a condition separately** (triage 5.1, the full version). #159
  built the cheap version: a premise → card link means "this card's line runs through that
  premise", labelled "given <premise>". The full version would have the juror say "if
  Fenwick is good, this is strong; Fenwick is good is moderate", which needs new juror
  machinery. **[later]**

## 6. The connections model: open items

From the belief-model doc's open items (`docs/belief_model.md`), as of Nov 16.

**The purge resumes (Michael, Nov 19).** Owner Lantern.
- Phase 7: **done** (#382).
- Phase 8: **done** (#386).
- Phase 6b: **done** (built Nov 17, 8fecdad). Re-measured on Nov 20: across 1,182 refreshes,
  reading attended cards against held cards changed no one's chance.
- Phase 6a waits for the reprioritization.

 **Argon's bloat and
obsolescence audit** (`docs/maintenance/bloat_and_obsolescence_audit_2026-11-19.md`) is to
be done "relatively soon, before we build any more larger features". Michael approved its
four groups on Nov 19; see "Argon's audit: cleanup" (section 2).

- **Brute kills scored as hexes on custom scripts.** **[later]**
- **Gift doubt for readings the judge doesn't check** (Lantern's proposal; Michael accepted,
  Nov 19). `OwnGiftDoubt` asks whether a reading's content holds, so it never fires for
  readings that hold in every world: a Warden's quiet night, a Lamplighter's count, a Night
  Watch list, a Psychologist's or Sexton's reading, or a Medium's relayed transmission. That
  was about 40% of own readings in the Nov 19 measurement. Their clash is weighed through
  movement, or not at all. Extending the doubt there would use the movement factor's own
  "this list or guard was broken" posterior. Owner Lantern. **[open]**
- **Persistence Confidence: a working theory that colours new evidence** (connections purge,
  Nov 17; Michael asked for it to be kept on the backlog). An experiment for live NPCs: a
  listener committed to a theory about someone (high Confidence) read new evidence through
  it, so moderate contrary evidence left the theory standing while a low-Confidence listener
  revised it. Tunnel vision of this kind fits "simulate a human mind". The connections
  refresh never read through a theory and live play didn't use it by default, so it is
  deleted with the purge. Revisit for the connections model. The code survives on the
  branch `archive/legacy-belief-final`. **[tentative]**
- **"Not being seen out" as evidence** (Michael, Nov 21). Today nothing clears someone for not
  having been seen out at night: the judge ignores the chance of being spotted, and only a
  complete watch list or coverage says someone wasn't out. It goes under the circumstantial
  hub, since it's hard to confirm and subject to chance. From
  [reading_interpretation.md](docs/design/reading_interpretation.md) section 1.3. Owner
  Lantern. **[deferred, Michael, Nov 28]**
- **Observable actions as evidence (Stage 1B)** (may scale with Insight, like the exact
  broken-reading weighing from Steward A3). Votes, nominations, who defended whom and
  tie-breaks as soft per-world likelihood factors: "voted to execute someone who is good in
  this world" needs only each world's evil mask, so it adds no hidden dimension. Each
  action's rates for evil and good actors come from bot runs, not hand-set values. (user,
  Oct 24)
  - **Michael (Nov 19): don't build it now.** Reading the vote, nomination and defence record
    as evidence is left to the player, who cites votes in cases through the circumstantial
    hub. Later, high-Insight NPCs might read the public record themselves, softly, from
    bot-measured rates.
  - **Today (Quill's report, Nov 19):** NPCs' actions move trust and inclination, not
    suspicion. The exception is votes the player cites through the hub. Quill is fixing a
    double count in the hub.

  **[tentative]**

## Tabled

Kept for the record and a later look; not on the active list (Michael, Nov 18).

- **NPC-to-NPC credibility.** The player now has two numbers with each NPC (rapport and
  credibility). Split NPC-to-NPC trust the same way, so liking someone and believing
  their word can differ; source doubt is the natural place it plugs in. (Nov 1) [open]

  > **Tabled Nov 18 (Michael):** the interpersonal side of NPC relationships is already a bit
  > hard to read, and a second NPC-to-NPC number would dilute it further.

- **Procedural town:** blocks, buildings and roads generated per case. [deferred, Nov 8]
  Tabled (Michael, Nov 18; deferred since Nov 8).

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

- **A false "their readings agree with what I know".** (Michael, Nov 19) An evil NPC says it of
  a teammate with no such confirmation behind it, to save them at a vote. It would be a lie
  logged with its reason ("cover a teammate"), through `evil_override`. Waits until the honest
  version is built and played. Owner Beadle.
  Tabled (Michael, Nov 19).

## Closed

Closed items live in [BACKLOG_COMPLETED.md](BACKLOG_COMPLETED.md).
