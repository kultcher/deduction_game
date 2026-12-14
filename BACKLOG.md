# Demonologist backlog

The single to-do list, sorted by effort. DESIGN.md stays the record of how things work
and why. Built, settled and parked items move to [BACKLOG_COMPLETED.md](BACKLOG_COMPLETED.md);
presentation-only work (flavour, wording, visual flair) lives in
[BACKLOG_POLISH.md](BACKLOG_POLISH.md); exploratory mechanics (new roles, places, ideas
still being shaped) live in role_exploration.md. Items being watched, and knobs to reach for
only if needed (`[watch]`, `[knob]`), live in [BACKLOG_WATCH.md](BACKLOG_WATCH.md); tabled items are
in the Tabled section at the bottom.

**Priority (Michael, Dec 11):** the items in the [Priority section](#priority-michael-dec-11)
come first. They start once #913, #916 and #917 are merged (Michael, Dec 12).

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

- [Priority (Michael, Dec 11)](#priority-michael-dec-11): not started; waits for Vagabond's PRs and Michael's go
  1. NPC questions: the town asks back `[decided]`
  2. Psychologist `pair` inference for NPCs `[decided]` *
  3. Smarter evil, with the Demon's type and the Changeling wearing the Demon's face `[deferred]` / `[open]`
  4. Caught lying about others, and the public rebuttal of a false reading `[open]`
  5. The Changeling, with the Night Watch's same-face tell `[open]` / `[tentative]`
  6. Burdens: what's left after landing `[open]`
  7. Lookout (Vigil) redesign: what's left `[decided: direction; amounts open]`
  8. The Brute: hexes, hunts and two killer traces `[later]` / `[open]`
  9. Limit NPC narrowing by exclusion `[open]`, review and planning only (Dec 14)
- [1. Bugs and quick fixes (hours, low risk)](#1-bugs-and-quick-fixes-hours-low-risk)
- [2. Small features and tuning (a day or so each)](#2-small-features-and-tuning-a-day-or-so-each)
  - [Cases and the Workshop](#cases-and-the-workshop)
    1. A case-strength helper that names what would firm the case up `[decided: direction; not started, Michael, Nov 28]`
    2. "Spam all the evidence": does a kitchen-sink case solve the game for the player? `[tentative]`
  - [NPC behaviour](#npc-behaviour)
    1. Legwork that shapes the meeting `[open]`
    2. Evil seeds made-up information through a trusted townsperson `[tentative]`
    3. A gift-holder seeks protection before revealing `[decided: direction]`
    4. Good NPCs lie tactically `[open]`
    5. \* Pointing the player to who knows more `[decided]`
    6. Augur bluff tuning `[open]`
    7. Augur chime-ins `[open]`
    8. A "your story changed" press at the podium `[open]`
    9. Answering an accusing reading at the podium `[open]`
    10. A closed NPC still gives away a right gift guess `[decided]`
    11. Evil lies about alibi sightings to protect each other `[decided]`
  - [Numbers](#numbers)
    1. Window sightings rise as the town grows watchful `[tentative]`
    2. Revisit the Storyteller's good-lean trigger `[tentative]`
- [3. Medium features (several days; touch a few systems)](#3-medium-features-several-days-touch-a-few-systems)
  1. Expanded dialogue and trust management `[tentative]`
- [4. Major structural work (a week or more; design first)](#4-major-structural-work-a-week-or-more-design-first)
  1. What does Insight do now? `[deferred]`
  2. The Breathstealer overhaul `[open]`
  3. Additional burdens `[open]`
  4. New general roles `[open]`
  5. The "words matter" script `[open]`
  6. Learning resources: Diabologue polish and later tutorials `[decided: direction]`
  7. Player toolbox `[open]`
  8. A case archive `[decided: direction]`
  9. Scoring system `[open]`
  10. Storyteller/director and solvability check `[open]`
  11. Reasoning styles `[open]`
- [Release readiness](#release-readiness)
  1. Platforms and resolution `[decided: direction]`
  2. Credits, licences and a visible version `[decided: direction]`
  3. Mid-case save and resume `[decided: direction]`
  4. Basic UI sound effects `[decided: direction]`
  5. A "case history" module `[open]`
  6. Shrinking the assets `[decided: direction]`
  7. Sharp UI plaques at 1440p and 4K `[decided: direction]`
  8. Architecture cleanup `[decided: direction]`
- [5. From the Nov 13 playtest triage (moved Nov 16)](#5-from-the-nov-13-playtest-triage-moved-nov-16)
  1. An NPC defender's challenge isn't stored as a case `[deferred, Michael, Nov 13]`
  2. The Test juror reporting a condition separately `[later]`
- [6. The connections model: open items](#6-the-connections-model-open-items)
  1. Gift doubt for readings the judge doesn't check `[open]`
  2. Persistence Confidence: a working theory that colours new evidence `[tentative]`
  3. "Not being seen out" as evidence `[deferred, Michael, Nov 28]`
- [Tabled](#tabled)
- [Closed](#closed)

Tags: **[decided]** = direction agreed, ready to build; **[open]** = path not chosen yet;
**[watch]** = no change, keep an eye on it; **[tentative]** = proposal for later design or
tuning review; **[knob]** = not planned, a balancing tool to reach for only if needed. **[deferred]** = held
for the bigger design work (Michael, Nov 20).
Sources (playtest seeds, dates) are in parentheses.

**Performance tracking:** "Late-game meeting and presenting cost" lives in [BACKLOG_WATCH.md](BACKLOG_WATCH.md); Item 10 of [the Dec 1 performance audit](docs/archive/performance_audit_2026_12_01.md) lives in [BACKLOG_POLISH.md](BACKLOG_POLISH.md) (Items 1–9 landed in #711–#798, #903).

**Deferred (Michael, Nov 8)** and not on the active list: premises step 4 (Scion/Revenant
and movement premises, `docs/premises_plan.md`); contradiction callouts and poses on the
courtroom stage; the live seat-by-seat player vote (meeting plan stretch A); procedural
towns. The Minion premise was folded into "evil" (Michael, Nov 20); it may return with
step 4.

---

## Priority (Michael, Dec 11)

**Michael, Dec 11. Not started: starts once #913, #916 and #917 are merged (Michael, Dec 12).** These come
first, in this order. Each keeps its text, history and tags; a combined entry keeps each source
as a sub-point. Owners are as before; where none was named, Michael set one (Dec 11).

1. **NPC questions: the town asks back** (Michael, Dec 11; design decided the same day in
   [docs/design/npc_questions.md](docs/design/npc_questions.md)). NPCs ask the player questions in
   about half of conversations ("Would you vote for X?", "Did you see anyone out last night?",
   "Who's your top suspect?" and more), with no question cost and always a way to decline.
   Answers move rapport and, small to moderate, belief; NPCs remember, gossip about and cite them.
   The town takes stock of the dead: a meeting beat from the second execution, and in private
   after any execution. Evil uses both. Staged as in the note's section 3. Not started.

   Lead: **Beadle**; builders **Beadle**, **Lantern** (the player as a source; stock-taking from
   beliefs about the dead), **Herald** (pickers, the meeting beat, wording). `[decided]`

2. **Psychologist `pair` inference for NPCs** (section 2, Cases).

   - **Psychologist `pair` inference for NPCs** (Michael, Dec 2, from sweep `#46827664616`).
     `psychologist:<id>` + its two statements `[A, B]` are grouped as a unit in
     `workshop/connections.gd`, but `pair` readings ("one of these two statements was false")
     currently only fire when explicit case `answers` pick `false_slot` and `false_reason`.
     Because NPC evaluations carry no `answers`, Psychologist `pair` readings produce almost zero
     inference for NPCs (`-6.1` bot / `-8.5` passive `*`, `3/3,383` positive leans). Add a
     disjunctive `NOT (A_valid AND B_valid)` check when the Psychologist is healthy inside the
     cached `Connections` unit so each listener weighs both statements' truth and both speakers'
     trust without circularity. Owners: **Lantern** (belief model), with **Argon** reviewing
     cache/performance impact.

     [decided] * (Michael, Dec 12: F25, an evil speaker's statement true 0.35 of the time).
     Lantern's PR weighs the pair per world in CaseEval (`_psych_factors`, kernel kind 3), so
     every listener uses it with no answers.

   **Michael, Dec 12:** "possibly false" is broadly approved, reasoned as a person would: first
   whether B is truthful, then whether a false statement is a lie or a broken reading, a lie being
   more likely.

   **Michael, Dec 12 (later):** an evil speaker's statement is true 0.35 of the time (a new
   constant).

3. **Smarter evil, with the Demon's type and the Changeling wearing the Demon's face** (merged by Michael, Dec 11, from section 4, and section 2's NPC behaviour items 7 and 11). **Overlaps the two-frames build:** [docs/design/two_frames.md](docs/design/two_frames.md) decided the Changeling wears the Demon frame's face (Dec 11), so the face rule below is settled there in part.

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

   - **Mixed Demon scripts: evil coordinates the Demon's type** (Michael, Dec 4, via Seneschal).
     Once mixed-Demon scripts can include the Breathstealer (the solo-Breathstealer prototype is on
     `argon/breathstealer-demon-proto`), the evil team should coordinate not only who to scapegoat
     but whether to hide which kind of Demon theirs is. Owner: **Beadle**.

     [open]

   - **The Changeling wears the Demon's face on purpose** (Michael, Dec 6, via Seneschal; from the
     #769 review). Today `Changeling.pick_face()` (`sim/roles/changeling.gd`) picks the living
     scapegoat or the most-suspected good soul and explicitly skips `o.is_evil()`. A deliberate
     strategy would sometimes wear the Demon's face: when the Demon is under suspicion, being "seen"
     far from the kill block muddies the case against it, at the cost of drawing eyes to the Demon.
     It needs a rule for when that pays, and a logged reason. (See also Priority item 5, the
     Changeling.)

     Owner: **Beadle**.

     [open]

   **Michael, Dec 12:** the two-frames answers (evil's plants never clear the Demon frame, which is
   used opportunistically; the Demon frame a real claimed walker where possible; a known
   Ill-Omened a normal candidate; frame constants approved; frames on the reveal) are recorded in
   [two_frames.md](docs/design/two_frames.md).

   **Michael, Dec 12 (part 3):** Beadle's rule that nothing evil plants or the Storyteller breaks
   clears the Demon frame, and the preference for a claimed walker as the Demon frame, are approved
   (two_frames.md).

   *Step 1 (two frames) built: Beadle, claude/beadle-two-frames. Steps 2 (choosing from readings)
   and 3 (the brakes) are next.*

4. **Caught lying about others, and the public rebuttal of a false reading** (merged by Michael, Dec 11, from section 2's NPC behaviour items 9 and 10).

   - **Caught lying: lies about other people** (Michael, Dec 6, via Seneschal; out of scope of the
     reading-lie build). **Already built (`sim/social.gd` `caught_lying()`):** false night sightings
     naming the listener (with live meeting rebuttals) and firsthand readings naming the listener that
     their own judge all but proves false (`LieGuilt.reading_false` / `LIE_PROVEN_MIN`, `#771`, `#883`).
     **Still unbuilt:** `caught_lying()` exits early whenever `target` is not in `Gifts.subjects(e)`,
     so a claim about *someone else* that the listener can prove false — such as a reading clearing
     someone its own reading caught, or a sighting of a person it was with all night — doesn't
     register. Would reuse the same judge helper and guilt scaling; what makes it cheap enough to
     check every listener is the open question.

     **Michael, Dec 11-12:** a catch costs the same as a lie about oneself, on firsthand
     knowledge only. A sighting the listener contradicts (it saw them elsewhere that night; a
     night spent together is the same thing): a full catch, a rolled catch with a Changeling on
     the script (the "lied about me" face-aside roll), none for a Lamplighter or Sexton (real or
     claimed) or a claim fitting a claimed route. A vouch contradicted by a sighting of them out
     is approved too. Readings wait on Lantern's pre-filter. Herald's rebuttal lines approved.
     **Built (Beadle, Dec 12):** the sighting catch and its meeting rebuttal
     (`Social.caught_lying_about_other`, `MindMeeting._rebut_lie_about_other`), live once
     Lantern's `SourceDoubt.sighting_false_share` lands. The pair readings' Demon-death and
     proven-innocent rebuttals (`MindMeeting._queue_pair_rebuttals`, `_rebut_pair_reading`).
     The vouch (#997) and readings about others (`Social._caught_reading_about_others`, on
     Lantern's #985) are built too: item 4 is complete.

     Owner: **Beadle**, with **Lantern** for the judge helper.

     [decided]

   - **Public rebuttal of a false reading** (Michael, Dec 6, via Seneschal; out of scope of the
     reading-lie build). **Already built:** a sighting told at the meeting that puts someone out on a
     night they spent home is answered on the spot (lie-about-me part 3). **Still unbuilt:** a
     firsthand reading naming the listener proven false by `LieGuilt.reading_false` only drops trust
     and is told to friends (`caught_lying`), with no public meeting rebuttal yet ("A's reading says
     one of us is evil; it isn't me, and Y died to the Demon", in sure and unsure tones). Needs new
     lines from **Herald**.

     Owner: **Beadle**, with **Herald** for the wording.

     [open]

   **Michael, Dec 12:** evil rebuts only when its good cover would. Rebuttal variants (a) and (b)
   are approved; (c), indirect accusations such as a Dowser group, is open. The cost of a lie about
   others and the card weighting are follow-ups, open.

   **Michael, Dec 12 (later):** a lie about others is caught only on first-hand knowledge (own
   sighting, Lookout, a night together, own reading, public proof), at the same cost as a lie about
   oneself; everything else is ordinary trust-weighed doubt. A window sighting can't be a misread,
   so a listener whose window contradicts the lie reacts as the lied-about person would. The
   rebuttal card is record-keeping only, not submittable to cases. Rebuttals of group readings are
   still open.

   **Michael, Dec 12 (part 3):** one's own reading about someone else can be poisoned, so it is
   strong but not hard confirmation. No automatic rebuttal of a reading that names a group or a
   pair; a rarer line only when asked directly or at that person's nomination.

   **Michael, Dec 12 (later):** (c), a vouch that someone was home contradicted by a listener who
   saw them out, counts as firsthand. (d), the player's Lookout, is not an NPC's catch. (a), a
   listener's own sighting, isn't a hard fact when a Changeling is on the script, or the person
   could be (or claims to be) a Lamplighter or Sexton; how near a caught lie those count is open,
   and Beadle proposes. (b), a night spent together, may not be distinct from (a); Beadle checks.

   **Michael, Dec 12 (later still):** Beadle's rule for (a) is approved. A full catch when there's no
   room for doubt; with a Changeling on the script, the existing "lied about me" roll (following
   Lantern's Changeling measurement); no catch at all when the person is, or claims to be, a
   Lamplighter or Sexton, or the claim fits their claimed route. No new constant. (b) folds into
   (a). Herald's four rebuttal lines are approved, in 15 voices, sure and unsure; the reading
   variants fire only for pair readings.

5. **The Changeling, with the Night Watch's same-face tell** (merged by Michael, Dec 11, from section 3 and section 2's NPC behaviour item 12).

   - **The Changeling (Minion)** (Michael, Nov 30; accepted for the backlog the same day). Each
     night it walks every block, appearing as a different person on each, which sows distrust and
     puts decoys at murder scenes. Exploration in
     [docs/design/changeling.md](docs/design/changeling.md).
     - **Built (`#804`, `#759`–`#815`, `#896`):** promoted to `status = "ready"` in the fourth Default
       Minion slot (`sim/roles/changeling.gd`, dealt in normal games), `"lies about oneself"`
       softening is in, and disguise glimpses carry `really` on the belief (`#896`) so evil no
       longer logs `known_threat` or `"likely the Warden"` against its own Changeling.
     - **Still open:**
       - **Signature weakness:** `pick_face()` still selects evil's scapegoat or the most-suspected
         living good soul; Michael leans towards restricting faces to people it met that day so false
         sightings trace back to it.
       - **Wearing the Demon's face on purpose:** `pick_face()` currently skips `o.is_evil()` (see
         Priority item 3).
       - **Town legibility in play:** playtest `73881` (Muse `#8`, `docs/playtests/73881.md`) noted
         good NPCs did not connect a night sighting of Martyr-proven-good Bartholomew to the
         Changeling.
       - **The solver risk** (Michael): think carefully before changing how the judge weighs
         night sightings under Changeling scripts, so walking Demons don't gain too much cover.
       - **A player declaration** (Michael, Dec 6; on hold, Dec 6 later): the player can declare the
         Changeling present or absent, merged with demon-type declaration into one "working
         assumptions" mechanic ([docs/design/changeling_declaration.md](docs/design/changeling_declaration.md)
         §10: Lantern leads, Herald does the UI/wording, Quill grades Workshop cases).

     Owners: Beadle, Lantern. [open]

   - **Night Watch sees the same face twice: a possible Changeling tell** (Michael, Dec 7, via
     Seneschal; from #804). When the Changeling wears the face of someone also out on the watched
     block, `sim/roles/nightwatch.gd` still deduplicates faces (`if not (face in seen):
     seen.append(face)`), naming each face once ("I saw Isolde out") because repeated names made the
     judge reject the reading. Neither the duplicate-face report ("I saw Isolde out, twice, in two
     places at once") nor judge support exists yet. Michael's caveat: it may be too strong a tell.

     Owner: **Beadle**, with Lantern for the judge's reading.

     [tentative]

   **Michael, Dec 12:**
   - **The weakness is not decided.** Michael asks what happens when a Changeling is seen leaving
     its own home, and floats an alternative weakness: it shows as itself on its own block, or when
     leaving its home.
   - **The same face twice** is read literally, after measurement.
   - **A new Storyteller trick:** plant a double sighting to suggest a Changeling when there isn't
     one.
   - **The reveal** lists the Changeling's faces by night.

   **Michael, Dec 12 (later):** the Storyteller's phantom Changeling: an evil-lean share of 0.35
   (about 0.1 on neutral), allowed when the real Changeling is dead, the Demon frame shown instead on
   the murder block ([storyteller.md](docs/design/storyteller.md)). Still open: the Changeling
   walking as itself on its own block.

   **Michael, Dec 12 (part 3): the weakness is decided,** his alternative: the Changeling walks in
   its own face on its own block and puts on the stolen face as it leaves its street, so neighbours
   can see it leave home. The "talked with" variant is dropped.

   **Michael, Dec 12 (later still):**
   - **The Changeling's bluff:** the Dec 10 preference for a stay-at-home gift is dropped; it keeps
     whatever gift it's dealt. When evil's bluff pool holds exactly one gift that walks at night,
     the Demon takes it about 65% of the time (a new constant). **Beadle**, on the C14 branch.
   - **The Night Watch's "twice" line:** "I watched the Square: I saw Isolde out twice." / "…I saw
     Jory and Isolde out, Isolde twice.", followed by "One of those wasn't really Isolde. A
     Changeling, I'd wager." (with several doubled: "Not all of those were who they seemed. A
     Changeling, I'd wager."). Only with the Changeling on the script; one unvoiced line, in
     Lantern's #957.
   - **C14,** the Changeling walking as itself on its own block, is built by **Beadle**: the PR
     from `claude/beadle-changeling-own-block` (after #955).

6. **Burdens: what's left after landing** (section 4). Owner (Michael, Dec 11): **Beadle** leads, with **Lantern** and **Herald**.

   - **Burdens: what's left after landing** (from "The secrets rework", `#547`, Nov 23). Design in
     [docs/design/burdens.md](docs/design/burdens.md).
     - **Already built (`sim/content.gd`, `sim/tuning.gd`, `#860`):** the four active burdens in
       `SECRET_MOD_LIST` (`delusional`, `marked`, `unrequited`, `ill_omened`), Storyteller burden
       placement (`#860`), and nightly decay on secret-keeping rapport (`SECRET_KEPT_DECAY = 0.5`).
     - **Still open:**
       - **New burdens:** moved to "Additional burdens" (section 4; Michael, Dec 12).
       - **Ways to discover and confront secrets:** sightings that don't fit, confidants, a
         `"you have a secret"` card used as leverage (unbuilt; personal items were removed on Nov 19).
         `[open]`
       - **Softer secret breaches:** `CONFIDENCE_BROKEN_BASE = 0.05`, `CONFIDENCE_BROKEN_PRIVACY =
         0.20`, repeated breach losses, and permanent caps are still at their Nov values; review to
         keep a real betrayal consequence while allowing proportionate recovery with apologies and
         confidentiality promises. `[decided; values open]`

     [open]

   **Michael, Dec 12:**
   - **Softer breaches approved:** `CONFIDENCE_BROKEN_REPEAT_MULT` 0.4; an apology lifts the cap
     once; caps of 0.45 and 0.7; the confidentiality promise is deferred. *Built (Beadle,
     claude/beadle-softer-breaches).*
   - **Confronting a secret:** "Ask about [card]", for an evil reading against a Marked soul, or a
     sighting out at night against an Unrequited one, with the response options Michael listed.
   - **New burdens** move out of this entry to their own backlog item, "Additional burdens"
     (section 4), not Priority.

   **Michael, Dec 12 (part 4):** Herald's confront-a-secret lines (seven keys, 15 voices) are
   approved, with no separate line for an Unrequited on their beloved's block. *Built (Beadle,
   claude/beadle-confront-secret, `sim/confront.gd`).*

7. **Lookout (Vigil) redesign: what's left** (section 4).

   - **Lookout (Vigil) redesign: what's left** (Michael, Nov 29; core settled Dec 7). Suspect
     requests (`#662`), the player-facing rename to "Lookout" (`#692`), the abilities window
     display (`#812`), and the lighter broken-promise drop for suspect Lookouts
     (`SUSPECT_VIGIL_BROKEN_DROP = 0.08` vs `PROMISE_BROKEN_DROP = 0.15` in `sim/tuning.gd`) are
     built. What remains:
     - **Michael's watch concern:** if suspect-targeted requests point too strongly at evil in play,
       have NPCs ask less often.
     - **Ward promises should outrank vigil promises** (carried from Nov 20). `PROMISE_KEPT_BONUS`
       is still a flat `0.06` for both ward and vigil promises, with no plausible-success credit for a
       kept ward followed by a quiet night (Warden/Veteran intervention stays an alternative, not
       a reason to deny credit; avoid crediting promise, protection and outcome twice). Owners:
       **Beadle** + **Lantern**. `[decided: direction; amounts open]`
     - **A vigil-specific anger line** (Michael, Nov 21): broken promises still share the single
       `anger_broke_your_word` key across voices (`sim/voices/*.gd`). Once suspect requests settle in
       play, **Herald** writes a distinct broken-promise anger line for Lookout requests alongside
       the ward one.

     [decided: direction; amounts open]

   **Michael, Dec 12:** a kept Lookout earns a smaller flat credit than a kept ward. After a kept ward
   and a quiet night, rapport and credibility both rise. One anger line for both: "You promised to
   look here and didn't". The abilities-window item is dropped.

   **Michael, Dec 12 (later):** Herald's anger line naming the block is approved.

   **Michael, Dec 12 (final, replacing the scaled credibility idea of part 4):**
   - **Precedence:** player ward, then Warden, then Veteran (the code already does this). On a night
     the player's ward stopped the Demon at the same door, the Warden earns no credit, even in its
     own record. **Beadle.**
   - **A scorched sigil** (a stopped attack) is a hard, public fact: every listener's credibility in
     the player's claims rises by the existing "claim proven right" step. A quiet night gives no
     credibility. **Lantern.**
   - **Rapport from a ward** goes only to the warded NPC; the small bump every listener gets today on
     a stopped attack is removed. **Lantern.**
   - **A kept Lookout** gives the asking NPC half a quiet ward's rapport (a new constant, 0.025
     against 0.05), once per promise, to the asker only, with no credibility. Lookout requests drop
     from about one a day to about one every 2.5 days across the town. **Beadle** builds both. Basis:
     Beadle's measurement over 30 passive 10-NPC games (137 requests): good askers name evil 81% of
     the time, evil askers 14%. (Michael, Dec 12)

8. **The Brute, merged** (merged by Michael, Dec 11, from section 6 items 1 and 2 and section 2's Cases item 4). Brute kill scoring (hexes): **Lantern** (Michael, Dec 11), with the hunts.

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

9. **Limit NPC narrowing by exclusion** (Michael, Dec 12). NPCs reason their way to the right
   answer by elimination too readily. Cut the automatic spillover from clears and group readings
   onto people the readings don't name, and let the player's cases restore it, so building the
   elimination argument becomes the player's job. Michael's discussion with Argon, with Argon's
   measurements: [docs/design/exclusion_narrowing_argon.md](docs/design/exclusion_narrowing_argon.md).
   Argon's prototype is `mock/narrowing-suppression` (`9fdb20ee`, never merges); sweep results on
   `sweep-results/run-48426808454` (main) and `sweep-results/run-48426812647` (prototype).

   **Status: review and planning only (Michael, Dec 14).** Off hold for the leads to review and
   plan, not to build: Lantern leads, with Beadle, Quill and Herald, using Astra's design review
   [docs/design/npc_reasoning_player_agency_astra.md](docs/design/npc_reasoning_player_agency_astra.md),
   whose "unassigned suspicion" angle Michael finds worth exploring. The leads propose experiments
   and a concrete plan; nothing is built until Michael picks. (It was on hold from Dec 12 until the
   Priority slate finished.)
   Lantern reviewed Argon's prototype (Dec 12) and found it needs rebuilding:
   - direct readings (the Dowser, Hearthwitch, Chronicler, Gravedigger and Magistrate) are cut as
     if they were inference;
   - an "X is good" case pushes X toward evil;
   - the restoration cap isn't real, and the evil count sums short;
   - the listener's own readings are cut;
   - the baseline restores on any case;
   - it reverses premise centring (Michael, Nov 18).

   **Open questions for Michael when it resumes:**
   1. The cut's size, scaled by Insight (Lantern suggests 60% for the dullest down to 20% for the
      sharpest).
   2. Restoration by the player's cases only, not NPC nominators'.
   3. Block readings count their residents as named, for the Surveyor and the Monitor.
   4. Night sightings left uncut.
   5. Restoration scaled by the listener's trust in the player.
   6. Premise centring kept.

   Owner: **Lantern** (`workshop/connections.gd`), with **Quill** checking the Test juror and the
   "No new info" feel. `[open]`

---

## 1. Bugs and quick fixes (hours, low risk)

No known bug that moves golden is waiting. Fixed since Nov 17: a case with no cards answered
from an older compile (#192); an evil Medium's relay about the first victim naming night 0
(Beadle); a relayer cut from the sighter contest (#265) and a Night Watch list naming the
listener (#273), both Lantern's; defenders weighing secrets the game can't deal (#432,
Lantern); an honest Monitor's "nobody walked" earning almost no credit (A8, #829, Lantern).

## 2. Small features and tuning (a day or so each)

### Cases and the Workshop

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

- **A "your story changed" press at the podium** (Michael accepted, Dec 11; from the review of
  #891). The nominee told something different in private, a claim or an account of a night,
  from what it says publicly. Today no podium press answers that contradiction: the press card
  routes only to a night press, a gift press or a counter-claim. Owner: **Beadle**. [open]

- **Answering an accusing reading at the podium** (Michael accepted, Dec 11; from the review of
  #891). Once a claimed nominee has told everything, a reading that names it as evil has no
  podium press: the gift press only asks for what its own gift has shown. Owner: **Beadle**.
  [open]

- **A closed NPC still gives away a right gift guess** (Michael, Dec 12). A closed NPC's plain
  deflection on a right guess stands out against its "I'm not the X myself" plus hearsay on a wrong
  guess (`sim/social_approaches.gd`, `answer_is_role`; found on 2 of 30 deals in `test_guess_tell`).
  Options: (1) keep it; (2) deflect wrong guesses too, and share hearsay only through "have you
  heard of…"; (3) share hearsay only above some openness. Beadle leaned (2). **Michael chose (2)
  (Dec 12):** a closed NPC deflects a wrong guess the same way as a right one, and shares hearsay
  only through "have you heard of…". Owner: **Beadle**. [decided] *Built (Beadle,
  claude/beadle-gift-guess).*

- **Evil lies about alibi sightings to protect each other** (Michael, Dec 12). Today evil only
  leaves a teammate out of its own night account; it never invents "X stayed in". Rare, since they'd
  need to be on the same block, but Michael wants it included. Needs a short design first; Beadle
  writes the proposal (Michael, Dec 12).

  **Michael's design answers (Dec 12):** evil invents one only when plausible, when it shares a
  block with its Demon; it's gated by an Insight roll that also weighs how much pressure the Demon
  is under. It's a "he said, she said": risky only insofar as it can be traced to "these two are evil
  and colluding" rather than "two good souls vouching for each other against an evil frame". No
  special penalty; the existing catches apply. Beadle sends a short build plan (naming any new
  constant), then builds after confronting a secret (D20). Owner: **Beadle**. [decided]
  *Built (Beadle, claude/beadle-alibi-lie, `Evil.alibi_lies`): no new constant.*

### Numbers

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

## 4. Major structural work (a week or more; design first)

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

- **The Breathstealer overhaul** (Michael, Nov 17; Demon promotion built `#804` / `#832` / `#840`
  / `#874` / `#875`; notes in [docs/breathstealer_promotion.md](docs/breathstealer_promotion.md)). The
  experimental delayed Demon (Night 0 visit -> Day 1 dawn silence -> Night 1 death, Warden walking
  from Night 0, quiet-night support and delayed Warden save credits) is built. Still open:
  - **Silence still confirms the good.** Unless evil gets cover, a silenced person is proven good.
    Options: (a) silence a suspected teammate as cover; (b) silence goes quiet (no announcement,
    stonewalling with a private tell, evil can feign it); (c) both; or a good secret / optional
    silence. `[open]`
  - **Experimental → default promotion:** decide whether the Demon version replaces an ordinary
    script slot or stays on mixed-Demon scripts (`Mixed Demon scripts: evil coordinates the Demon's type`,
    Priority item 3).
  - **Remaining gaps after #804 / #840 / #874 / #875 (Argon audit, Dec 9):**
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

  [decided: direction]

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

- **Storyteller/director and solvability check:** Phase 1 gentle deal curation (`#732`–`#751`) and
  Phase 2 Friendly/Balanced/Spiteful director (`#843`–`#860`) are built. Still open: checking that a
  case can be solved, arbitrary plausible poisoned readings, and Storyteller-driven Medium visits
  ("I was called to Hollis's home to commune with his spirit" rather than visiting most-recent
  dead Demon victims first). `[open]`

- **Reasoning styles** (Michael, Dec 14). Let different NPCs approach the facts differently, beyond
  Insight. The core example is intuitive against analytical:
  - **Intuitive:** Occam's razor and simple pattern matching ("this person's name keeps coming up in
    evil reads").
  - **Analytical:** weighs all the data, including some narrowing by elimination.

  It relates to the narrowing and player-agency review
  (`docs/design/npc_reasoning_player_agency_astra.md`, Astra, Dec 14), which suggests reasoning
  styles by character wait until the shared behaviour is understood, and to Priority item 9,
  "Limit NPC narrowing by exclusion". Owner: **Lantern** (the judge), with **Beadle** (how a style
  shows in what NPCs say and vote). `[open]`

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
  - **Status (Dec 1):** the open-licence fonts are bundled, with their licences (#649, #652),
    and new screens are checked at 1280×800. The 720p and Deck readability pass and the
    window and ultrawide clamps aren't confirmed done.

  [decided: direction]
- **Larger UI scales: a layout that shrinks or scrolls** (Michael, Dec 11). The UI-scale setting
  (#902) is capped at 100% because the main screen has a fixed minimum height: the profile panel
  (721 px) and the log (160 px) don't give way, so at 110% or 125% the layout no longer fits a
  1920×1080 logical screen. The scope:
  - let the profile panel and the log shrink or scroll when the logical screen is shorter;
  - then offer 110% and 125%;
  - check it at 1280×800 and 720p.

  Until it's built, the scale stays at 80–100%. It's the route to the 720p and Deck readability in
  the item above. Build after the Vagabond PRs (#907, #912) clear. Owner Herald. [decided]
  - **Status (Dec 12):** built in the Herald PR on `claude/ui-scale-layout`. Settings now offers
    110% and 125%. The town profile scrolls only when the screen is short. A pinned script panel
    that doesn't fit becomes its window. The script, Notes and Apparatus windows shrink to fit.
    Checked at 1280×800 and 720p. The new-case screen, the reveal and the tutorial at 125% aren't
    checked yet.
- **Credits, licences and a visible version** (audit P1 item 9). Owners Herald, and Bailiff for
  the version. [decided: direction]
  - **Status (Dec 1):** the version shows in More and on the title screen (#624, #629), and the
    font licences ship with the build (#649). Left: a credits screen.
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
four groups on Nov 19; "Argon's audit: cleanup" closed on Dec 12 (BACKLOG_COMPLETED.md), except the
Tier 3 file splits, which closed on Dec 13 when #995 merged (BACKLOG_COMPLETED.md).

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
