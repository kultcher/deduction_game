# Demonologist backlog

The to-do list for core and decided features and fixes, sorted by effort (Michael, Dec 20).
DESIGN.md stays the record of how things work and why. Open-ended, optional or unproven items, and
non-urgent balance changes, live in [BACKLOG_EXPLORATION.md](BACKLOG_EXPLORATION.md). New roles and
places being shaped live in role_exploration.md. Built, settled and closed items move to
[BACKLOG_COMPLETED.md](BACKLOG_COMPLETED.md). BACKLOG_POLISH.md and BACKLOG_WATCH.md were folded in
and removed on Dec 20.

**Hold on new backlog work (Michael, Dec 21):** no lead picks up a new backlog item until Michael
lifts the hold. Work already assigned continues. **Lifted for the Priority section only** (Michael,
Dec 23). Each priority item goes to Michael through Seneschal before it's built, since some still need
design work. It stays for everything else.

**Priority (Michael, Dec 23):** the items in the [Priority section](#priority-michael-dec-23)
come first. Six items: three left from Dec 23, and three Michael added on Dec 24: the scoring
system, the Maniac (was the Brute), and good NPCs lying tactically.

**State of play (Nov 16):** the connections belief model is on in play, and since purge
phase 3 (Nov 18) it's the only one (design and spec in [docs/belief_model.md](docs/belief_model.md)).
The Nov 13 playtest triage is closed: what's left of it is in
[section 5](#5-from-the-nov-13-playtest-triage-moved-nov-16), and the connections build's
own open items are in [section 6](#6-the-connections-model-open-items). The full triage
record is `docs/archive/playtest_triage_2026-11-13.md`.

**Contents** (every open item, by section; closed ones are in BACKLOG_COMPLETED.md, open-ended ones in BACKLOG_EXPLORATION.md; `*` = in progress)

- [Priority (Michael, Dec 23)](#priority-michael-dec-23)
  1. Making more Workshop choices count (on hold)
  2. Count-aware voting, and the vote's presentation *
  3. Storyteller: tailored evil bluff selection *
  4. Scoring system *
  5. The Maniac (was the Brute) *
  6. Good NPCs lie tactically *
- [1. Bugs and quick fixes (hours, low risk)](#1-bugs-and-quick-fixes-hours-low-risk)
- [2. Small features and tuning (a day or so each)](#2-small-features-and-tuning-a-day-or-so-each)
  - [NPC behaviour](#npc-behaviour)
    1. A gift-holder seeks protection before revealing
    2. More NPC questions
    3. What the player says at the meeting counts as their word
    4. What someone freed from the Revenant's curse says when told they were turned
    5. People say what they think about who holds the burden
- [3. Medium features (several days; touch a few systems)](#3-medium-features-several-days-touch-a-few-systems)
  1. The Coroner, replacing the Executor *
- [4. Major structural work (a week or more; design first)](#4-major-structural-work-a-week-or-more-design-first)
  1. Breathstealer integration and support
  2. Multi-demon script buildout
  3. Additional burdens
  4. New general roles
  5. The "words matter" script
  6. Learning resources: Diabologue polish and later tutorials
  7. Player toolbox
  8. Storyteller/director and solvability check
- [Release readiness](#release-readiness)
  1. Platforms and resolution
  2. Top bar and right-hand column run off the screen at 1280×800 and 150%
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
  1. Evil's invented content that echoes a public claim shouldn't count as a lucky hit
  2. A lying Medium's account still counts as evidence
  3. A false role counted twice
  4. Are NPCs harder to fool than they should be?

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

## Priority (Michael, Dec 23)

Michael moved six items here on Dec 23, and the scoring system joined them on Dec 24. They aren't ranked. The podium answer, Workshop
tabs, most of the Workshop cleanup, the case archive and gift doubt are built and closed, as is the Dec 11 slate (BACKLOG_COMPLETED.md).
Each item goes to Michael through Seneschal before it's built, since some still need design work.

1. **Making more Workshop choices count** (what's left of "Workshop cleanup and refinement"; the rest is built and closed, Dec 24).
   - **When a choice will count** (Michael, Dec 24): a pick counts if its card is in the case and the player's answer makes
     the case's claim clearly more likely (half again, in odds). It's worth 0.5 at the top, for "X is evil" and "X is good"
     alike.
   - **On hold: not cleared to build.**

   Owner **Quill**, with **Herald** (the UI). `[decided]`

2. **Count-aware voting, and the vote's presentation** (Michael, Dec 20).
   - **A more reactive tally:** voters watch how others intend to vote and change their decisions.
   - **A new kind of voter:** one who is willing to hang this person but not confident they're
     evil. They vote only until the minimum to put the nominee on the block is met. If it's already
     met, they withdraw their vote, to keep the nomination beatable.

   **Design note:** [docs/design/voting.md](docs/design/voting.md) (Michael and Vicar, Dec 23). Exploratory: anything that
   changes a vote is tested first. Presentation comes first, then tactical voting, then peer pressure; "wanting a hanging"
   is an option for later. **Step 1 is built (Dec 24; #1390, #1396):** raised
   hands, waffling and two tallies, with no change to votes. **Step 2, tactical voting, is cleared for a test** (Michael, Dec 24),
   with Beadle. It isn't cleared to merge. Peer pressure comes after.

   Owners **Beadle** (votes), with **Herald** (the tally's presentation). `[decided: direction]`

3. **Storyteller: tailored evil bluff selection** (Michael, Dec 21). The Storyteller chooses evil's
   bluffs to suit the case, instead of leaving them to the deal's draw.

   **Decided (Michael, Dec 24), but on hold while it's measured.** In seven-person towns with no player, the rules below didn't help evil: over 117
   deals where the bluffs changed, evil people were hanged 42% of the time, up from 33%. The Lamplighter lean alone didn't help either (39 deals).
   Michael approved ten-person sweeps with the bot before deciding, and today's bluffs stay until then. The rules replace the Dec 23
   directions for Friendly, Balanced and Spiteful.
   - **The goal** is to help evil, by not giving it bluffs that a good role in play easily counters.
   - **Every set** has at least one night-walking role and one ongoing-information role, as separate bluffs.
   - **Lean towards a first-night role too** (+2.5), without requiring it, so that a 7-person town's three bluffs can still
     include the Martyr, Veteran, Sexton, Gravedigger or Executor.
   - **Lean away from the Lamplighter bluff when a Night Watch is in play** (-5, about seven times less likely).
   - **The same on every Storyteller setting,** with no promise that one can be caught.
   - **Design note:** [docs/design/tailored_bluffs.md](docs/design/tailored_bluffs.md), with what catches each bluff.

   Owner **Beadle**. In progress. `[decided]`

4. **Scoring system** (moved here Dec 24): a score at the end of each case, and why the player lost. **Michael started it on Dec 24.** Herald
   is building the framework: a score screen between the grim reveal and the final tabbed screen, and the score in Past Cases.
   - **Only the actual score for now,** with no "possible score" (Michael, Dec 24). The numbers are placeholders.
   - **The screen and its wording are approved** (Michael, Dec 24; #1427). Missed bonuses aren't listed, and "Days to spare" is dropped.
   - **What it scores:** identification credit (separating evil alignment, the exact Minion gift and a useful execution), the
     accuracy of guesses, and why the player lost (wrong read, missed, never available, failed to persuade). Confidence marks were
     dropped (Michael, Nov 20).
   - It absorbs the removed voting prompt and the Scion credit rule. (61251: Jory identified as evil but guessed Breathstealer;
     executing the Revenant turned the last good NPC.)
   - **Design note:** [docs/design/scoring.md](docs/design/scoring.md).

   Owner **Herald**. In progress. `[decided: direction]`

5. **The Maniac (was the Brute)** (merged by Michael, Dec 11). **No longer held (Michael, Dec 24).**

   **Decided (Michael, Dec 24):**
   - **Renamed the Maniac.** Built (#1440).
   - **Never on a script with the Scion.** Built (#1440): dynamic scripts hold to it, and a custom script with both can't be used.
   - **Its purpose:** "Scion covers for a Demon who gets caught early, Maniac covers the Demon early by looking like the Demon."
   - **Where:** dynamic and custom scripts for now, in the end with any Demon.
   - **Killing:** it always kills like the ordinary Demon, with a much more random choice of victim. The real Demon's own rules start the night the
     Maniac is executed. On a night the bell tolls, the Demon hunts instead.
   - **Bluffs:** the Demon keeps the walking bluff if it walks; a Hexer prefers bluffs that don't.
   - **No faked quiet nights.** Passers can leave a third trace.
   - **Approved to build:** Lantern's plan for the judge ([maniac_judge.md](docs/design/maniac_judge.md)) and Quill's for the trace solver
     ([maniac_traces.md](docs/design/maniac_traces.md)). Michael's answers to them:
     - it goes only with the Demons the judge is ready for, in Lantern's order;
     - the solver doesn't say that three traces mean the Maniac. The manual says "The Maniac always leaves two Traces that point toward it. Someone
       passing by may also leave one there." The rest of the wording is approved too;
     - townsfolk use the number of traces once they've been told it;
     - start with the script's own odds;
     - it may kill someone just poisoned;
     - the message shown when a script has both the Maniac and the Scion is approved as written.
     - evil's cover lies are for the "true demon only". They never cover for the Maniac, and aren't told for the Demon on nights the Maniac hunts.
     - its choice of victim is much more random (Michael, Dec 25): about half the time it kills someone other than the Demon's first choice.
   - **Built so far:** its scenes and kills (#1459), the trace solver and its panel (#1448, #1458), and the judge beside the ordinary Demon (#1450)
     the Breathstealer (Lantern, Dec 25), the Vindictus, the Hexer and two Demons at once (Dec 26). That finishes Lantern's plan for the judge.

   Owners: **Quill** (the rename, the script rule and the trace solver) and **Lantern** (the judge, the hunts and kill scoring), with
   **Beadle** (the kill) and **Herald** (the panel). `[decided]`

   - **Maniac kills scored as hexes on custom scripts.** **Built** (Lantern, Dec 26): the hex accounts only for the nights no Maniac hunted.

   - **The Maniac's hunts in the movement model** (Codex on #737; Lantern's proposal, Michael
     made it open, Dec 4). **Built for the ordinary Demon (Lantern, Dec 25), the Breathstealer (Dec 25), the Vindictus, the Hexer and two Demons at once (Dec 26).** What it was: the judge had no Maniac handling: a Maniac's kill is recorded as a
     `demon_death`, and `LiveActivity.demon_visits` reads it as the Demon walking to the
     victim, on every script. Sightings on the Maniac's route then point at the Demon, though the
     Demon stayed home. With a Breathstealer on the script, the marked victim's delayed death is
     skipped but the Maniac's victim is still read as the Breathstealer's visit. No golden seed
     deals a Maniac. The fix: a Maniac hunt night as a walk of its own, possible only for the
     Maniac's holder. Owner Lantern. **[built]**

   - **Trace solver: let a scene hold two killer traces (Maniac)** (Michael, Dec 6, via Seneschal).
     Today the player can pick only one trace a night. A Maniac kill that leaves two killer traces at
     one scene can't be represented, and the tooltip calls the second trace a passer's. Low priority
     while the Maniac is experimental.

     Owners: **Quill** (evidence), with **Herald** (the Workshop panel).

     [open]

6. **Good NPCs lie tactically** (Michael moved it to Priority, Dec 24). **Approved to build (Michael, Dec 24)** in the design
   note's order, taking back a claim first: [docs/design/good_lies.md](docs/design/good_lies.md). Owners **Beadle** and **Lantern**, with **Herald** (the switch and
   wording). `[decided]`

   **Michael's plan (Dec 24):** two reasons, baiting and safety, gated by Confidence.
   - **Baiting,** mostly the Veteran for now: claim a role the Demon most wants dead, to be attacked.
   - **Safety:** under pressure, claim a lower-priority role instead of withholding, perhaps with a made-up reading, then claim the
     true role later.
   - **To work out:** taking a claim back, for good and evil; how the Demon tells truth, bait and hiding apart; sharing the true role
     in private; what else this changes.
   - **One switch for all of it,** off by default, on the New Case screen. It stays hidden from players until safety lies are in.
   - **One change of claim a game each.** Shielding a friend is left out for now.

   The earlier item, as it stood:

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

---

## 1. Bugs and quick fixes (hours, low risk)

No known bug that moves golden is waiting.

Nothing open. The last item, Log hiding and unhiding a card, was built Dec 24 (Herald).

## 2. Small features and tuning (a day or so each)

### NPC behaviour

- **A gift-holder seeks protection before revealing** (Michael, Nov 21). A Seer planning to
  reveal looks for protection first, from the player or a known Warden. Same source; it may
  generalise. Owner Beadle. [decided: direction]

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

- **What the player says at the meeting counts as their word** (Michael accepted, Dec 21, as an
  exception to the hold; from the Dec 21 maintenance report, A8). When the player publicly agrees or
  disagrees about whether a hanged soul was innocent (the town's taking-stock beat), it isn't recorded
  with their other answers (`game/game_meeting.gd`, `player_answers`). So they can privately tell the
  same NPC the opposite and nobody notices. NPCs who heard the public answer should be able to catch the
  contradiction, as they already do for private answers. Any new wording goes to Michael as a draft. Not
  scheduled. Owner: **Beadle**. `[decided]`
- **What someone freed from the Revenant's curse says when told they were turned** (Michael, Dec 22, from
  Herald). Once the totem is burned they're good again and remember nothing of it, so they can't own up
  unprompted. What's open is their answer when the player puts "you were turned by the curse" to them.
  - **Proposed, not decided (Vicar):** they admit to nights they can't account for, without confirming it, and
    evil can sometimes bluff the same answer once the curse has lifted. It rewards a player who worked it out,
    and stays a clue rather than proof.
  - **Until then,** they answer as now: like any other listener, speaking of themselves by name.

  Owners: **Herald** (the lines), with **Beadle** (evil's bluff). `[open]`
- **People say what they think about who holds the burden** (Michael, Dec 23). New lines for townsfolk's
  views on who the burden holder is, in conversation and wherever else it fits. It follows "X holds a
  Burden" (built, #1382), since that settles how easily a listener's view of the holder
  can be read. **No longer blocked** (Dec 24), but the hold on new work still applies. Owners:
  **Beadle** (when they say it), with **Herald** (wording). `[decided: direction]`

## 3. Medium features (several days; touch a few systems)

- **The Coroner, replacing the Executor** (Michael, Dec 25). Once per case, before a meeting, it secretly chooses someone. The morning after they
  die, it learns their alignment and every role whose working ability chose them. **Cleared to build (Michael, Dec 25),** as an exception to the
  hold. The role doc is [docs/roles/coroner.md](docs/roles/coroner.md). Owners: **Beadle**
  (choosing, the readings and evil's bluff), **Quill** (the rename, the record of who chose whom, the Storyteller's choices), **Lantern** (the judge) and **Herald**
  (cards, voices and wording). `[decided]`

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
  - **The Warden's own belief allows for a Hexer** (Michael accepted, Dec 22; from Lantern). A Warden takes a
    quiet night as its own save unless a Veteran has claimed or it knows of the player's ward. In five passive
    Hexer games, 4 of 6 quiet nights came from a hex that reached nobody, and the Warden was wrong about 2 of the
    3 saves it believed in. Lantern suggests it count a possible Hexer as listeners now do (#1270), which would
    usually stop it claiming saves on Hexer scripts. Owner: **Beadle**.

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
    - **A Case Workshop tutorial, separate from the main one** (Michael, Dec 22). It walks the player through
      building a few cases of varying complexity. Owner: **Herald**. `[open]`
      - **A candidate for the complex case:** #117 ("Odette is good") and #118 ("Edda is good") in playtest 84166.
        Michael: "a great candidate for a fairly complex case. It involves some interweaving Confessor claims +
        lookouts on the people summoned + rumormonger + chronicler proven-good-by-burden-exclusion business."
        The log is `playtest_inputs/case_84166.jsonl` on `claude/lucid-ptolemy-c9d27r` (not on main).
      - **Both use the same seven cards:** Odette's claim to be the Confessor; Odette hearing Edda's confession at
        the smithy on the first night, and Fenwick's at the chapel on the second, both pure; the player's lookouts,
        which saw Edda leave the Docks on the first night and Fenwick leave the Square on the second; Lian's
        Rumormonger reading, "one of Isolde and Fenwick is Delusional"; and Edda's Chronicler reading, that among
        Nisha, Odette and Isolde one was ordinary, one carried a secret and one was a Minion.
      - **The argument:** the lookouts back Odette's story of whom they summoned. The rumour puts the case's one
        burden on Isolde or Fenwick, so of the Chronicler's three, Isolde is the one with a secret. Nisha was
        already hanged as evil, which leaves Odette as the ordinary one. If Odette is good, their reading clears
        Edda.
      - **What each card added** (Astra, `astra_analysis_84166.txt`): weighed together, the cards put Odette 97% to
        99.9% likely good and Edda 93% to 97%. For Odette the rumour does the most work, and without it Fenwick's
        doubt of them goes from 3% to 42%. For Edda it's Odette's confession reading. On its own the first lookout
        makes Edda look *worse*, until the confession explains why they were out. That's a good lesson for a
        tutorial.
      - **Worth knowing first:** both cases were graded only Moderate, and Fenwick still thought Odette 89% likely
        evil after hearing theirs, since Fenwick doesn't remember being summoned.

  [decided: direction]

- **Player toolbox:** Autopsy, Séance, Scry, Binding circle; demon types with bestiary
  entries; exorcism / true-name alternate win. [open]
  - **Progression and the toolbox scoped** (Michael, Nov 21):
    [docs/design/progression.md](docs/design/progression.md). Score gives XP and levels,
    which unlock characters, roles, tools, perks and challenges. Two tool slots, and tools
    generate cards. Tool and perk pitches are listed, all with placeholder names.
  - **Per-user profiles** (Michael, Nov 21 and Dec 23; moved from the case archive, Dec 24). Progress lives in a profile, and so
    will saved cases. The archive already keeps them in a profile's folder, with one default profile for now. `[decided: direction]`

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

    **Left:** the check on Windows itself.

  [decided: direction]
- **Top bar and right-hand column run off the screen at 1280×800 and 150%** (Michael accepted, Dec 24, through Seneschal). The
  "More" button and the profile's Confidence pickers are cut off at the right edge. At 125%, the default there, everything
  fits. Low priority. Owner **Herald**. `[open]`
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

- **Evil's invented content that echoes a public claim shouldn't count as a lucky hit** (Michael,
  Dec 21). When a made-up reading or sighting from evil only repeats something already claimed in
  public, the judge shouldn't credit it as a true reading that happened to land. Owner
  **Lantern**. `[open]`

- **A lying Medium's account still counts as evidence** (Michael, Dec 24: "Backlog it"). When someone weighs the possibility that a
  Medium is evil, the dead person's reading that Medium passed on should tell them nothing about the town. It still does,
  softened only by their trust in the Medium. The same fault in a lying Veteran's reading, and in two Sextons', was fixed in
  #1407. First find out whether it was deliberate and how often it matters. Fixing it would help good.
  `test_second_hand_readings` prints it as a known gap, and the role check is in `workshop/cs/RoleConstraints.cs`. Owner
  **Lantern**. `[open]`

- **A false role counted twice** (Michael, Dec 24; left as it is, Dec 26). Someone whose own gift is claimed by another person counts the claim, and the
  readings given under it, as separate lies, when they're all one lie. Seen in seed 100106: Fenwick, the real Surveyor, on Isolde, who claims the same gift.
  - **Rare (Lantern, Dec 26):** in 60 towns with no player acting (30 of seven people, 30 of ten; days 2 to 4), someone claimed a living listener's own gift in 3, and had given a
    reading under it in 2. That's 4 of 611 listener-evenings, all of them evil claimants.
  - **Counting it as one lie wouldn't reliably make people less harsh.** Over those two towns and seed 100106, it softened two evenings of five (99.99% to 94%, 100% to 99.6%), hardened
    two (83% to 90%, 87% to 93%) and left one.
  - **Measure it again once good people lie for safety** in about 1 game in 5 or 6: one of them may claim a gift somebody else really holds.
  Owner **Lantern**. `[watch]`

- **Are NPCs harder to fool than they should be?** (Michael accepted, Dec 24.) An investigation told as a story: follow how suspicion shifts over several
  days, especially of people at zero suspicion, and judge whether NPCs are still a bit harder to fool than they should be. Start
  from Lantern's Dec 24 measurement of the zero floor (about 100 ten-person games), including the few replies that agree when
  nothing moved. Not a priority. Owner **Lantern**. `[open]`

## Closed

Closed items live in [BACKLOG_COMPLETED.md](BACKLOG_COMPLETED.md).
