# Demonologist backlog

The to-do list for core and decided features and fixes, sorted by effort (Michael, Dec 20).
DESIGN.md stays the record of how things work and why. Open-ended, optional or unproven items, and
non-urgent balance changes, live in [BACKLOG_EXPLORATION.md](BACKLOG_EXPLORATION.md). New roles and
places being shaped live in role_exploration.md. Built, settled and closed items move to
[BACKLOG_COMPLETED.md](BACKLOG_COMPLETED.md). BACKLOG_POLISH.md and BACKLOG_WATCH.md were folded in
and removed on Dec 20.

**Hold on new backlog work (Michael, Dec 21):** no lead picks up a new backlog item until Michael
lifts the hold. Work already assigned continues.

**Priority (Michael, Dec 11):** the items in the [Priority section](#priority-michael-dec-11)
come first. What's left: smarter evil's undesigned ideas and follow-ups (no new backlog work for Beadle, Dec 20)
and the Brute (held).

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

**Contents** (every open item, by section; closed ones are in BACKLOG_COMPLETED.md, open-ended ones in BACKLOG_EXPLORATION.md; `*` = in progress)

- [Priority (Michael, Dec 11)](#priority-michael-dec-11)
  1. Smarter evil
  2. The Brute, merged
- [1. Bugs and quick fixes (hours, low risk)](#1-bugs-and-quick-fixes-hours-low-risk)
  1. Log hiding and unhiding a card
- [2. Small features and tuning (a day or so each)](#2-small-features-and-tuning-a-day-or-so-each)
  - [Interface](#interface)
    1. Ensure most buttons have tooltips
    2. Move the block headers on the map
    3. A card icon in the VN dialogue window
  - [NPC behaviour](#npc-behaviour)
    1. A gift-holder seeks protection before revealing
    2. Good NPCs lie tactically
    3. Answering an accusing reading at the podium
    4. More NPC questions
  - [Numbers](#numbers)
    1. Evaluate lowering `SUSPECT_NAMING_FLOOR` to the new nomination floor
- [3. Medium features (several days; touch a few systems)](#3-medium-features-several-days-touch-a-few-systems)
  1. Workshop cleanup and refinement
  2. Count-aware voting, and the vote's presentation
  3. The player's working assumptions: declaring the Changeling
- [4. Major structural work (a week or more; design first)](#4-major-structural-work-a-week-or-more-design-first)
  1. Breathstealer integration and support
  2. Multi-demon script buildout
  3. Additional burdens
  4. New general roles
  5. The "words matter" script
  6. Learning resources: Diabologue polish and later tutorials
  7. Player toolbox
  8. A case archive and case history
  9. Scoring system
  10. Storyteller: tailored evil bluff selection
  11. Storyteller/director and solvability check
- [Release readiness](#release-readiness)
  1. Platforms and resolution
  2. Conversation option buttons overflow at 1280×800
  3. Music licences: check before release
  4. Mid-case save and resume
  5. Remaining sound effects
  6. Character voice sounds
  7. Shrinking the assets
  8. Sharp UI plaques at 1440p and 4K
  9. Architecture cleanup
- [5. From the Nov 13 playtest triage (moved Nov 16)](#5-from-the-nov-13-playtest-triage-moved-nov-16)
  1. An NPC defender's challenge isn't stored as a case
- [6. The connections model: open items](#6-the-connections-model-open-items)
  1. Gift doubt for readings the judge doesn't check
  2. Evil's invented content that echoes a public claim shouldn't count as a lucky hit
  3. Doubt in an NPC's sighting means "they might be lying"

Tags: **[decided]** = direction agreed, ready to build; **[open]** = path not chosen yet;
**[watch]** = no change, keep an eye on it; **[tentative]** = proposal for later design or
tuning review; **[knob]** = not planned, a balancing tool to reach for only if needed. **[deferred]** = held
for the bigger design work (Michael, Nov 20).
Sources (playtest seeds, dates) are in parentheses.

**Performance tracking:** Item 10 of [the Dec 1 performance audit](docs/archive/performance_audit_2026_12_01.md) lives in [BACKLOG_EXPLORATION.md](BACKLOG_EXPLORATION.md) (Items 1–9 landed in #711–#798, #903).

**Deferred (Michael, Nov 8)** and not on the active list: premises step 4 (Scion/Revenant
and movement premises, `docs/premises_plan.md`); contradiction callouts and poses on the
courtroom stage; the live seat-by-seat player vote (meeting plan stretch A). Procedural towns
were cut (Michael, Dec 20). The Minion premise was folded into "evil" (Michael, Nov 20); it may return with
step 4.

---

## Priority (Michael, Dec 11)

**Michael, Dec 11; cleaned Dec 18 and Dec 19.** The rest of the Dec 11 slate is built and closed
(in BACKLOG_COMPLETED.md). What's left: smarter evil's undesigned ideas and follow-ups, and the
Brute, held.

1. **Smarter evil** (merged by Michael, Dec 11). Design note, with every ruling:
   [docs/design/smarter_evil.md](docs/design/smarter_evil.md). The decided pieces are built and
   closed (BACKLOG_COMPLETED.md, "Built, Dec 19"). **Beadle takes no new backlog work until Michael
   says (Dec 19); since Dec 20 he's off hold only for the playtest 58715 fixes and reviews.** What's left:

   - **More ideas (Michael, Dec 18).** Awaiting design.
     - **Spare the Delusional.** When evil works out that someone is likely Delusional, it avoids
       killing them. This is usually noticeable on gifts that track evil, since evil knows who else is
       evil. Today evil already spares a soul who has *publicly claimed* a Burden, Delusional
       included (`Evil._hangable_lead`, Michael, Dec 6); this extends it to Delusion evil infers.
     - **Poison rather than kill a strong ongoing gift.** With a Poisoner in play and a good soul who
       has revealed a strong ongoing gift, evil leans toward poisoning them night after night
       instead of killing them. Today the Poisoner already poisons a suspected Warden when the Demon
       goes for someone prominent, and can poison a claimed Veteran first so the kill lands.
     - **A reading invented for the dead.** When someone dies without having shared one or more of
       their readings, evil has a small chance to invent a reading it could plausibly have heard
       from them. It must really have talked with that person when they would have had the reading.
       This overlaps with, and needs checking against, the Medium's relays of the dead.
     - **A faked quiet night, behind a Warden or Veteran bluff.** When an evil soul is bluffing the
       Warden or the Veteran, the Demon has a small chance to fake a quiet night, as in Clocktower:
       it still uses its ability, so it still leaves home, chooses someone and visits their block,
       but "kills" someone already dead. A Veteran bluffer can then claim the save and point toward
       the Demon frame's block; a Warden bluffer can claim whom they guarded. Optional:
       - the visit leaves an extra trace at that place, if it needs no major restructuring (held
         otherwise);
       - a Warden bluffer also names the Demon frame as a night sighting. A walker is seen by
         someone out on its route about half the time, so this fits only when the guarded door is
         on the frame's plausible route.
     - **Reading an unclaimed walker.** When evil sees an unclaimed, non-evil soul out at night (a
       street or window sighting), it narrows their likely gift (at least a Lamplighter, possibly a
       Night Watch, Confessor or Medium) and adjusts its kill and poison priorities to match.

     Owner: **Beadle**.

   - **The Changeling wears the Demon's face on purpose** (Michael, Dec 6, via Seneschal; from the
     #769 review). Today `Changeling.pick_face()` (`sim/roles/changeling.gd`) picks the living
     scapegoat or the most-suspected good soul and explicitly skips `o.is_evil()`. A deliberate
     strategy would sometimes wear the Demon's face: when the Demon is under suspicion, being "seen"
     far from the kill block muddies the case against it, at the cost of drawing eyes to the Demon.
     It needs a rule for when that pays, and a logged reason. The rest of the Changeling's work is
     built and closed (Dec 18); this piece folded into smarter evil (Michael, Dec 18).

     Owner: **Beadle**.

     [tentative] (Michael, Dec 18)

   - **Evil corroborates a teammate's walking claim with a made-up sighting** (Michael, Dec 21). For
     example, a Demon bluffing the Night Watch says it watched the Square while really killing on the
     Docks, and a Minion who lives on the Square says "yes, I saw them on the Square". **Test first**
     whether this ever helps the bluff, or only makes the Demon look more suspicious; build it only
     if it helps. Owner **Beadle**. `[decided: test first]`

   - **The Revenant frame's follow-ups,** after a playtest: the Revenant that "stops defending"
     itself, or "provokes". Not chosen yet (Michael, Dec 18). Owner: **Beadle**.

   - **NPCs search for totems** (from "Revenant seeks execution", playtest 55774). Not built. Kept
     on the backlog as tentative (Michael, Dec 19). Owner: **Beadle**. Folded in from BACKLOG_WATCH (Michael, Dec 20): the Revenant
     can hide a new totem each day, and the burned-totem notice warns of it; whether the totem
     search can keep pace is a balance question (54875). [tentative] A Revenant re-hiding its totem where the last
     one was burned stays as is (Michael, Dec 21; playtest 73956).

   - **Should a bus earn evil trust:** left for now (Michael, Dec 18). Lantern's sweep, passive and
     bot halves, agrees: a bus buys at most a day's small cover, and the Demon voting against its
     Minion costs it. Revisit after a playtest.

   **Kept as is:** the Clerk's evil blend at a fixed 0.35 (Michael, Nov 18 on #264; kept Dec 18).

2. **The Brute, merged** (merged by Michael, Dec 11, from section 6 items 1 and 2 and section 2's Cases item 4). Brute kill scoring (hexes): **Lantern** (Michael, Dec 11), with the hunts. **Held, unchanged (Michael, Dec 15).**

   - **Brute kills scored as hexes on custom scripts.** **[later]**

   - **The Brute's hunts in the movement model** (Codex on #737; Lantern's proposal, Michael
     made it open, Dec 4). The judge has no Brute handling: a Brute's kill is recorded as a
     `demon_death`, and `LiveActivity.demon_visits` reads it as the Demon walking to the
     victim, on every script. Sightings on the Brute's route then point at the Demon, though the
     Demon stayed home. With a Breathstealer on the script, the marked victim's delayed death is
     skipped but the Brute's victim is still read as the Breathstealer's visit. No golden seed
     deals a Brute. The fix: a Brute hunt night as a walk of its own, possible only for the
     Brute's holder. Owner Lantern. **[open]**

   - **Trace solver: let a scene hold two killer traces (Brute)** (Michael, Dec 6, via Seneschal).
     Today the player can pick only one trace a night. A Brute kill that leaves two killer traces at
     one scene can't be represented, and the tooltip calls the second trace a passer's. Low priority
     while the Brute is experimental.

     Owners: **Quill** (evidence), with **Herald** (the Workshop panel).

     [open]

---

## 1. Bugs and quick fixes (hours, low risk)

No known bug that moves golden is waiting. Fixed since Nov 17: a case with no cards answered
from an older compile (#192); an evil Medium's relay about the first victim naming night 0
(Beadle); a relayer cut from the sighter contest (#265) and a Night Watch list naming the
listener (#273), both Lantern's; defenders weighing secrets the game can't deal (#432,
Lantern); an honest Monitor's "nobody walked" earning almost no credit (A8, #829, Lantern).

The last item before Dec 21, Succession breaks earlier clears, was checked and closed Dec 20
(Lantern): the shared model already held it (BACKLOG_COMPLETED.md).

- **Log hiding and unhiding a card** (Michael, Dec 21, from playtest 35941), so a playtest review can
  tell when a case was hidden. Owner **Herald**. `[open]`

## 2. Small features and tuning (a day or so each)

### Interface

- **Ensure most buttons have tooltips** (Michael, Dec 20). Owner **Herald**. `[decided]` * With
  Herald (Dec 20).

- **Move the block headers on the map** (Michael, Dec 20): the Square, Chapel Hill and the Market
  headers go below their blocks; the Docks header stays above. Owner **Herald**. `[decided]` *
  With Herald, mock-up first (Dec 20).

- **A card icon in the VN dialogue window** (Michael, Dec 20), with an animation of the card being
  "filed away" when the player gains one. Owners **Herald**, with **Limner** for the animation.
  `[decided]` * With Herald, mock-up first (Dec 20).

### NPC behaviour

- **A gift-holder seeks protection before revealing** (Michael, Nov 21). A Seer planning to
  reveal looks for protection first, from the player or a known Warden. Same source; it may
  generalise. Owner Beadle. [decided: direction]

- **Good NPCs lie tactically.** (Nov 3 plan v8, zone 17; reframed Nov 18, Michael) Hiding a
  walk (a hidden walking gift, or the Unrequited's visit) already exists (Beadle verified,
  Nov 18; night secrets are abandoned, Michael, Dec 21). Two cases are open:
  - **Shielding a friend:** not built. A good NPC bends the truth to cover someone it trusts.
  - **Lying about one's role:** may a good NPC lie about their gift, for example a Veteran
    falsely claiming another gift to draw the Demon's attack? Michael (Nov 18): yes, with a
    reason (avoiding or drawing the Demon's attention), fairly uncommon, possibly tied to
    Confidence. It doesn't volunteer the lie and picks the most harmless one available.
    Part of the secrets rework (`docs/design/secrets_rework.md`, sections 2 and 10.1).
  - **Retracting a public claim** to back into another gift, for good and evil, belongs here
    (Michael, Nov 19; see "More rebuttals after a caught lie"). It would also let evil seen out
    at night back into a walking claim, its only answer today besides stonewalling or the
    Unrequited (Michael, Dec 21; `docs/design/nothing_explains_it.md` §4).
  - **When this is built, revisit the judge's excuse pricing** (Michael, Dec 21): the Confessor
    fix fades the summons excuse once no one can still be the Confessor. That assumes good souls
    don't claim gifts they don't hold (`docs/design/nothing_explains_it.md`, option B).
  - **Gift-hiding fear should follow the gift's value to the Demon** (Beadle's idea, folded
    in Nov 20). How much a good NPC fears revealing its gift should follow the per-role
    kill-score table, not be the same for every info gift.
  A caught lie still implicates strongly, so both need care. The "holds their claimed
  gift" premise was merged into "is good" (Michael, Nov 20); revisit if this is decided.
  [open]

- **Answering an accusing reading at the podium** (Michael accepted, Dec 11; from the review of
  #891). Once a claimed nominee has told everything, a reading that names it as evil has no
  podium press: the gift press only asks for what its own gift has shown. Owner: **Beadle**.
  [open]

- **More NPC questions** (Michael, Dec 11 and Dec 18). The planned stages of "the town asks back"
  are built and closed (#1068, #1072, #1073, #1076, #1077, with the guards #1080 and #1085). The
  questions from [docs/design/npc_questions.md](docs/design/npc_questions.md) not yet built:
  - the cagey "Do you suspect me?";
  - "Should I come forward?" and "Is it safe to share?";
  - "Town suspects me. Will you speak up?";
  - "Who should I check tonight?";
  - "What do you think about X?", and turning the player's question back;
  - "Poisoned or lying?";
  - the counter-claim and Burden questions;
  - "Why?".

  Also left over: feeding the meeting beat into the town's evil count, after a playtest (Michael,
  Dec 17). Owners: **Beadle** (lead), with **Herald** (wording). `[decided]`

### Numbers

- **Evaluate lowering `SUSPECT_NAMING_FLOOR` to the new nomination floor** (Michael, Dec 16, via
  Seneschal). The agency move (Lantern's combined PR on `claude/agency-acting-layer`) lowers
  `NOMINATION_FLOOR` from 0.40 to 0.32 for the nominator's bar. The two other places that read it
  keep 0.40 under their own constant, `SUSPECT_NAMING_FLOOR`, so the PR matches what was gated:
  - a day-defence naming a companion as its suspect (`sim/mind_defence.gd`);
  - a good NPC warming to whoever nominates or accuses someone it suspects (`sim/social.gd`,
    backing trust).

  Both mean "suspects about as much as it takes to nominate", and they compare the acting layer's
  softer suspicion, so they may belong at 0.32 too. After the agency PR lands: sweep 0.40 against
  0.32 and report what changes in game terms (how often defenders deflect onto a suspect, and how
  often the town warms to an accuser). Owner: **Beadle**.

  `[decided]` (to evaluate)

## 3. Medium features (several days; touch a few systems)

- **Workshop cleanup and refinement** (Michael, Dec 20).
  - Remove or merge some of the more niche premises.
  - Communicate the Workshop's shortcuts to the player.
  - Make clear when, and whether, selecting things on cards matters.
  - Include built-in assumptions as cards automatically. For example, when a case cites evidence
    from someone the Demon killed, add their death card, to show it's being weighed.
  - Remove "Test juror" and other systems-level wording from what the player reads (Michael,
    Dec 21).
  - Remove the answer/inspect option on cards, with its plumbing (Michael, Dec 21).

  Owners **Quill** (the Workshop and the Test juror), with **Herald** (the UI). `[decided: direction]`

- **Count-aware voting, and the vote's presentation** (Michael, Dec 20).
  - **A more reactive tally:** voters watch how others intend to vote and change their decisions.
  - **A new kind of voter:** one who is willing to hang this person but not confident they're
    evil. They vote only until the minimum to put the nominee on the block is met. If it's already
    met, they withdraw their vote, to keep the nomination beatable.

  Owners **Beadle** (votes), with **Herald** (the tally's presentation). `[decided: direction]`

- **The player's working assumptions: declaring the Changeling** (Michael, Dec 6; on hold since
  Dec 6). The player can declare the Changeling present or absent, merged with the Demon-type
  declaration into one "working assumptions" mechanic
  ([docs/design/changeling_declaration.md](docs/design/changeling_declaration.md) §10: Lantern
  leads, Herald does the UI and wording, Quill grades Workshop cases). Moved out of the Changeling
  item when it closed (Dec 18). On hold. `[open]`

## 4. Major structural work (a week or more; design first)

- **Breathstealer integration and support** (Michael, Dec 16). Replaces "The Breathstealer
  overhaul", whose Demon promotion is built (`#804` / `#832` / `#840` / `#874` / `#875`; closed Dec
  16). **Settled (Michael, Dec 16): the Breathstealer will not be the default Demon;** it stays an
  experimental Demon for its own and mixed-Demon scripts. Notes:
  [docs/breathstealer_promotion.md](docs/breathstealer_promotion.md). What's left, in one item:
  - **Mixed-Demon scripts:** evil coordinating the Demon's type moved to "Multi-demon script
    buildout" (Michael, Dec 18).
  - **The four code gaps from Argon's audit (Dec 9):**
    - *Sim Warden peeks at the dealt Demon on mixed scripts:* `World._resolve_night`
      (`sim/world_night.gd`) keys `delayed_demon` off `demon().role` rather than what's publicly
      known, so on a mixed Demon + Breathstealer script a quiet Night 1 immediately credits the
      Night 0 guard (and logs `credits: 0` for evil bluffs) even before any silencing occurs.
    - *Night 0 quiet guards skipped by the route model:* `LiveActivity.quiet_guard_cards`
      (`workshop/live_activity_factors.gd`) still filters `night < 1`, so a Night 0 Warden guard
      behind a quiet Night 1 never enters the `GuardedDemon` route check.
    - *Mixed-script Night 0 Warden walk rate in C#:* `LiveActivity.cs` scales the Warden's Night 0
      `ProfGift` walk rate by `delayedShare`, whereas the sim (`Warden.first_guard_night`) walks
      the Warden on Night 0 100% of the time whenever Breathstealer is on the script.
    - *Passer-by trace trade-off:* death-night passers-by no longer mix into delayed-kill scenes
      (`sim/world_night.gd` skips passers when `tn != day`), which avoids cross-night mixing by
      leaving Breathstealer scenes with zero passer-by traces (visit-night `night_walkers` aren't
      archived). Decide later if visit-night passers-by should be archived so Breathstealer scenes
      can still carry red-herring traces.
  - **More silence-based roles and Burdens,** so a silence isn't a sure sign of the
    Breathstealer, as listed in [docs/breathstealer_promotion.md](docs/breathstealer_promotion.md),
    "Silence Source Expansion": the Burden Hush-Fever, the Minion Anathema, the Townsfolk Anchorite,
    and a Confessor silenced the next day instead of forgetting; also evil feigning silence, and
    silence that comes on through the day. Each is still an idea, not a commitment.

  Owners: **Beadle** (evil's play), **Lantern** (the route model and the C# walk rate), **Quill**
  (traces), new roles through Michael. `[open]`

- **Multi-demon script buildout** (Michael, Dec 18). Scripts with more than one Demon type.
  - **Evil coordinates the Demon's type** (Michael, Dec 4; moved from smarter evil and from
    "Breathstealer integration and support", Dec 18). On a script with more than one Demon type,
    the evil team coordinates not only whom to scapegoat but whether to hide which kind of Demon
    theirs is. Owner: **Beadle**.
  - **The Breathstealer and the "near the murder" tag** (Michael, Dec 20). Limner is building a
    presentation-only tag on sighting cards whose block is the murder block on the same night. It
    uses the public death night. With the Breathstealer's delayed death, the visit happens on an
    earlier night (`scene.trace_day`), so the tag can miss the sighting that matters. The
    Breathstealer-specific handling is built with this item. Owner: **Limner**, with **Herald**.

  `[open]`

- **Additional burdens** (Michael, Dec 12; moved out of the Priority entry on Burdens). `Carouser`
  and `Sleepwalker 2.0` on deck; later `Night Caller`, `Objector` and `Grudge` (none built yet;
  retired `lovers` and `sleepwalker` entries also still sit in `C.SECRET_MODS`). Design in
  [docs/design/burdens.md](docs/design/burdens.md). Not Priority. `[open]`
  - **The parked cleanup of the retired Lovers and Sleepwalker** moves here (Michael, Dec 12): wider
    than the stubs, it touches game code and about 15 tests, and is done with Sleepwalker 2.0.

- **New general roles** (Michael, Dec 11; from his Dec 7–8 brainstorm with Vagabond). Roles for
  dynamic scripts: gifts, minions, Demons, burdens, execution survival, the gaol and the Apothecary,
  Claude's ideas Michael flagged, and the principles that came out of the talk. Brainstorm only;
  nothing is decided. Notes in
  [docs/design/general_roles_brainstorm.md](docs/design/general_roles_brainstorm.md). Design stage:
  Vicar with Michael; no build owner yet. Not Priority. `[open]`

- **The "words matter" script** (Michael, Dec 11; from his Dec 7 brainstorm). A script where
  words, letters and numbers matter: the parish roll, letter and roll readings, keepers for gifts,
  burdens, minions and Demons, and new status effects. Brainstorm only. Notes in
  [docs/design/words_script_keepers.md](docs/design/words_script_keepers.md). **Prerequisite:** the
  cast-name rework (the note's section 1.3), before any letter role can be tuned. Design stage:
  Vicar with Michael; no build owner yet. Not Priority. `[open]`

- **Learning resources: Diabologue polish and later tutorials.** (Dec 9 update)
  - **Built:** the Diabologue wiki revamp with landing page, folding ToC, and integrated master
    wiki text (`#677`–`#699`, `#895`), plus the guided 3-day introductory tutorial (`#670`–`#892`).
  - **Still open:**
    - Final Diabologue section thumbnails, draft blurb pass (`ui/wiki/guide_defs.gd`), and the
      "Character List" vs "Townsfolk" label mismatch (`#895`).
    - Later tutorials named in [docs/design/tutorial.md](docs/design/tutorial.md) (traces, burdens,
      poison and Delusion, the toolbox, evil's play, the Workshop's deeper features).
    - **The tutorial recheck after recent changes** (Michael, Dec 16): the suites pass (Dec 18),
      but it hasn't been played through by hand.

  [decided: direction]

- **Player toolbox:** Autopsy, Séance, Scry, Binding circle; demon types with bestiary
  entries; exorcism / true-name alternate win. [open]
  - **Progression and the toolbox scoped** (Michael, Nov 21):
    [docs/design/progression.md](docs/design/progression.md). Score gives XP and levels,
    which unlock characters, roles, tools, perks and challenges. Two tool slots, and tools
    generate cards. Tool and perk pitches are listed, all with placeholder names.

- **A case archive and case history** (merged by Michael, Dec 20).
  - **The archive** (Michael, Nov 21): past cases are kept per profile, with lifetime stats (Demons
    named, lies caught and so on), and each one can be replayed through the grim reveal. It's part
    of progression and shares the end screen with the reveal and scoring
    ([grim_reveal.md](docs/design/grim_reveal.md)). The details wait for the progression design note.
  - **The case history** (Michael's idea, Nov 27): a post-game breakdown, possibly built on the
    logging. The player's influence in it is designed in
    [docs/design/player_influence.md](docs/design/player_influence.md) (#1069), and its first
    screen, "Your hand in it" on the reveal, is built (#1081, #1083, #1086, #1109).

  Owner **Herald**. [decided: direction]
- **Scoring system:** identification credit (separating evil alignment, the exact minion
  gift and a useful execution), accuracy of guesses with confidence, and why the player
  lost (wrong read / missed / never available / failed to persuade). Absorbs the removed
  voting prompt and the Scion credit rule. (61251: Jory identified as evil but guessed
  Breathstealer; executing the Revenant turned the last good NPC.) [open]

- **Storyteller: tailored evil bluff selection** (Michael, Dec 21). The Storyteller chooses evil's
  bluffs to suit the case, instead of leaving them to the deal's draw. Design first. Owner
  **Beadle** (evil's bluffs), with **Lantern** (the Storyteller's choices). `[decided: direction]`

- **Storyteller/director and solvability check:** Phase 1 gentle deal curation (`#732`–`#751`) and
  Phase 2 Friendly/Balanced/Spiteful director (`#843`–`#860`) are built. Still open: checking that a
  case can be solved, arbitrary plausible poisoned readings, and Storyteller-driven Medium visits
  ("I was called to Hollis's home to commune with his spirit" rather than visiting most-recent
  dead Demon victims first). `[open]`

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
  - **Status (Dec 19):**
    - every screen checked at 1080p, 1280×800 and 21:9, and the meeting ring capped on ultrawide
      (#1110);
    - a first run on a screen 800 px tall or less starts at 125% UI scale (#1118);
    - Settings shows the scale as "100% (Standard)" (#1120).

    **Left:** the check on Windows itself. See also "Conversation option buttons overflow at
    1280×800", the next item.

  [decided: direction]
- **Conversation option buttons overflow at 1280×800** (Michael accepted, Dec 19). On the Steam
  Deck's resolution, the conversation's option buttons ("Offer…", "Present a card…") run past the
  right edge of the panel. It's already like that on main; Limner spotted it while building #1126.
  **Held:** Michael is thinking of reworking the button formatting anyway, and wants to see whether
  that changes it first. Related: "Platforms and resolution", above. Owner **Herald**. `[held]`
- **Music licences: check before release** (left from "Credits, licences and a visible version",
  closed Dec 20). The credits are finished (#1149, #1152), but the music licences (Scott Buckley,
  Alexander Nakarada, and the Google Flow track) weren't checked: the artists' sites are blocked
  from the cloud sessions. Owner **Herald**, with Michael. [decided]
- **Mid-case save and resume** (audit P1 item 6). A large item: Herald for the UI, and the sim
  state needs Lantern and Beadle. [decided: direction]
- **Remaining sound effects** (Michael, Dec 20, via Herald). Everything the sfx catalog still
  needs beyond what's built, apart from the voices (their own item, below). Details, priorities and
  sources: [docs/audio/remaining_sounds.md](docs/audio/remaining_sounds.md). The largest piece is the
  ambience, tabled Dec 20: the morning and night beds, the wind after the nightfall bell, and the
  nine buildings. Then the priority-2 moments (meeting outcomes, the Field Manual as a book, the
  case board's smaller actions), polish, and the engine work (music ducking, the crowd dipping under
  speech, ambience and voice sliders). Owner **Herald**, with Michael shortlisting the recordings.
  `[decided: direction]`
- **Character voice sounds** (Michael, Dec 20, via Herald). Voice sets from the sfx catalog §8 for
  the 15 characters, in three batches:
  1. Neutral, Warm, Harsh, Concerned and Sorrowful;
  2. then Surprised, Thinking and Agree;
  3. then Laugh and Nervous.

  It needs a plan first: how many voice sets the cast shares, what composure does to them, and how
  music ducks under voices. For later: "it'll be a while before we get to them" (Michael). Owner
  **Herald**. `[tentative]`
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
  when a lead is already working in that code. (`ModeGdscript` and `ModeVerify` scaffolding retired
  in `#903`.)
  - Retire any remaining GDScript solver mirrors.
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
  **[deferred, Michael, Nov 13: promising, after the connections build]** Kept in BACKLOG (Michael,
  Dec 20): a real gap to be sure about before sidelining. Checked Dec 20: not built; a defence
  enters listeners' facts as a card, but isn't stored as a case.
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
four groups on Nov 19; "Argon's audit: cleanup" closed on Dec 12 (BACKLOG_COMPLETED.md), except the
Tier 3 file splits, which closed on Dec 13 when #995 merged (BACKLOG_COMPLETED.md).

- **Gift doubt for readings the judge doesn't check** (Lantern's proposal; Michael accepted,
  Nov 19). `OwnGiftDoubt` asks whether a reading's content holds, so it never fires for
  readings that hold in every world: a Warden's quiet night, a Lamplighter's count, a Night
  Watch list, a Psychologist's or Sexton's reading, or a Medium's relayed transmission. That
  was about 40% of own readings in the Nov 19 measurement. Their clash is weighed through
  movement, or not at all. Extending the doubt there would use the movement factor's own
  "this list or guard was broken" posterior. Owner Lantern. Kept in BACKLOG (Michael, Dec 20):
  minor, but a gap worth closing. Checked Dec 20: not built. **[open]**

- **Evil's invented content that echoes a public claim shouldn't count as a lucky hit** (Michael,
  Dec 21). When a made-up reading or sighting from evil only repeats something already claimed in
  public, the judge shouldn't credit it as a true reading that happened to land. Owner
  **Lantern**. `[open]`

- **Doubt in an NPC's sighting means "they might be lying"** (Michael, Dec 21; added at his request
  during the hold). Today a doubted witness's sighting partly counts as "said nothing". The real
  version hears NPC sightings in full, and moves the doubted share onto worlds where the witness is
  lying. It needs a solver change. Lantern's approximation barely moved NPC sightings: listeners left
  at 80% or more by one sighting went from 6 of 107 to 2 of 167. See V2 in
  `docs/design/nothing_explains_it.md` §7. Owner **Lantern**. `[tentative]`

## Closed

Closed items live in [BACKLOG_COMPLETED.md](BACKLOG_COMPLETED.md).
