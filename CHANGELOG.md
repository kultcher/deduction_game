# Changelog

What changed in the game, day by day, newest first. Kept by Claude-Vicar for Michael from main's
merges and the handoff entries. Each bullet gives the change in game terms, the numbers where
there are any, a few words on why, and the PR. "Decided, not yet built" lists the day's design
decisions that haven't reached main.

Dates are Michael's (US Eastern). The log starts on Dec 6, 2026. For earlier work, see
`BACKLOG_COMPLETED.md` and `docs/handoff/`.

## Dec 10, 2026

### NPC behaviour (Vagabond, Argon)
- **A Seer's doubted "yes" no longer claims the gift was turned, and podium pressing is less
  eager:** Red Herring is part of the Seer's gift, so only a doubted "no" triggers the
  turned-gift line (`RoleDef.doubt_means_turned`). Telling a "yes", a good Seer now voices a
  per-voice doubt caveat when both suspects sit under 20% (`seer_yes_doubt`), names one suspect
  at 40%+ and twice the other as its accusation (`seer_yes_names`), or voices a once-per-game
  late doubt on a previously shared "yes" during ordinary or no-reading turns
  (`seer_yes_doubt_late`); bluffers name their scapegoat or doubt ~15% of the time, and
  Merrin's "Woe!" lines are toned down. On `press role` and night-out admissions, privacy
  counts once instead of twice, `PODIUM_PRESS_URGENCY` drops `0.5 -> 0.25`, ongoing gifts scale
  by `1.5×` (`PODIUM_ONGOING_GIFT_SCALE`), and `PODIUM_SEEN_OUT` drops `0.4 -> 0.15`
  (Merrin-pressure Day 1 Seer claim rate drops from `98/78/20%` to `75/37/11%`). Golden
  re-baselined from Linux CI (`baseline_3e82111`: seeds 42, 692, 900 diverge day 2; seed 42
  hangs the Demon day 3, seed 900 hangs the Dowser day 2). #899

### Docs and process (Argon)
- **Playtest 73881 status updated:** marked items closed across PRs `#877` and `#896`–`#899`
  with rationales in `docs/playtests/73881.md`, leaving open notes and Muse items tracked for
  follow-up. #904

## Dec 9, 2026

### NPC behaviour (Argon, Vagabond)
- **Podium "Press with card" routes Night Watch reports and drops dead cards.** Night Watch
  sightings (which sit on the board as `info` rather than `sighting`) now reach the nominee's
  night account instead of falling through to "I've told the town everything my gift has shown
  me." Cards with no set response category (home alibis, traces, self-sourced cards, empty Night
  Watch reports, and readings after a public claim with no gift answers left) are filtered out
  of the picker, which disables when nothing left fits. Golden unchanged. #891
- **Playtest 73881 quick fixes** (Vagabond): eleven fixes from playtest 73881 — evil drops a
  Martyr-proven-good scapegoat and skips them in `omen_push_target`; disguise glimpses carry
  `really` so evil stops flagging its own Changeling as a threat or Warden; Martyr hangings set
  `executed_today` (giving Gravedigger a read and Sexton its toll chance), stop crowd
  `social_pressure` on the saved soul, drop the duplicate last-words claim, and leave
  wrongful-execution counts (`martyr_saves`); no secret-keeping trust once publicly claimed;
  `"Take back a case"` disables until a case has been presented; Odette's stonewall (`"for on"`)
  and evil vote-log wording (`"passing up YES"`) are tidied; initial `"That's not so."`
  chime-in added (later replaced by `#898`). Golden re-baselined to `baseline_746342d`. #896
- **Playtest 73881 batch 2** (Vagabond): `"Present a case about them…"` during nominations
  always opens the standard case picker (prompting to file in the Workshop if empty, retiring
  the Nov 22 Workshop shortcut); `"the scene traces"` removed from `present_move_trace_lean`
  across voices; `ward_thanks_other_victim` lines name whoever the Demon killed that night;
  `demon_evidence_reachable` counts a dead witness through the Medium only if Demon-killed and
  the Medium is currently unpoisoned. Golden unchanged. #897
- **Unused social secrets removed** (Vagabond): dropped unused `C.SECRETS` and retired Lovers
  `secret.get("with")` checks (keeping the Unrequited confession paths) and moved 7 suites onto
  real Unrequited deals via `FixtureSeeds.make_unrequited`. Golden unchanged. #900

### UI and tutorial (Muse, Argon, Vagabond)
- **UI batch 3** (Muse):
  - talking pairs stand side by side on the map with a shared busy bubble between them, free
    townsfolk show a talk bubble, and the tavern gossip marker uses Michael's tipped-mug icon;
  - expressions in conversation and at the meeting stay on the neutral papercraft portrait while
    expression switching is turned off;
  - phase, death, nomination, execution, Martyr, Revenant, and verdict headlines centre over
    the map while the map is up;
  - Apparatus, Notes, and Roles toggle shut when their button is pressed a second time;
  - the Grim Reveal uses the full papercraft portraits instead of cropped thumbnails.
  #889
- **Tutorial day 1 night through day 3 tightened** (Argon):
  - Day 1 night guesses highlight the whole profile panel, and tutorial beats hide during
    end-of-day cutscenes;
  - Day 2's Town Hall pairs Warden against Lamplighter, advances past `d2_records` when its
    page closes, and softens Hollis's friction greeting while forcing you to ask his alibi
    before ending the talk (`#888`);
  - Constance keeps her Seer claim and readings private until day 3, Hollis must be nominated
    on a filed case (`Nominate without a case` is greyed out), a counter-nomination beat
    explains Nisha's night watch vs Hollis's Clerk claim, Greta's day-3 talk cannot be waved
    off, day 3 unlocks crime-scene searching, and an **End tutorial** button closes the panel
    without clearing the checkpoint (`#890`);
  - Day 2 adds the 10-beat, strictly gated Case Board and Case Workshop walkthrough from
    opening Places & sightings through dragging out the drawer, picking the premise, dynamically
    tracking cards while linking them, inspecting the Test juror badge, filing the case, and
    switching to Statements (`#892`).
- **Field Manual revamped into the Diabologue** (Vagabond): opens on a 7-card landing page
  with a folding numbered tree table of contents, clickable breadcrumbs, generated `"In this
  section"` role/guide lists, prefix-ranked search, the full rewritten wiki text, and a
  `{{image:...}}` Game View diagram; retired dead Help/category code and added Breathstealer
  audit notes to `BACKLOG.md`. #895
- **Room strip replaces speaker-attached chime-ins** (Vagabond): chime-ins move to a dedicated
  bottom strip showing every listener's stand on the case itself (convinced, already agreed,
  partly, unconvinced, or naming someone else) in per-voice lines, removing the `+N more` cap,
  reading suspicion only for alignment claims, and honouring evil overrides so speakers never
  chime in `"Agreed."` against themselves. Golden unchanged. #898
- **Release readiness UI settings and notes** (Argon): release builds drop automatic `"Dev log
  written: ..."` OS paths while keeping `Save my case log`; free-form case notes persist per
  seed under `user://notes/case_<seed>.txt`; Settings gains Windowed Resolution (`Auto` + 6
  presets) and UI Scale (`80%`–`100%`, capped so the town layout fits inside 1920×1080). #902

### Performance, docs and process (Argon, Vagabond)
- **Relayed Seer weights vectorized in C# and dead bridge modes retired** (Argon): moved
  `CaseEval._fits_over` relayed Seer Red Herring weights to
  `RoleConstraintsKernel.RelayedSeerWeights` with 0-diff parity and removed unused
  `ModeGdscript`/`ModeVerify` scaffolding from `SolverBridge.cs`. Golden unchanged. #903
- **Backlog and docs archive cleanup** (Argon): moved built items out of `BACKLOG.md` into
  `BACKLOG_COMPLETED.md` and archived 657 older handoffs (Nov 16 – Dec 5) and inactive
  design/maintenance/playtest docs under `docs/archive/`. #901
- **Agent decision-comment rule** (Vagabond): added Michael's Dec 9 rule to `CLAUDE.md`,
  `GEMINI.md`, and `AGENTS.md` requiring a comment citing the decision behind a fix and
  reading those comments before changing behaviour. #896

## Dec 8, 2026

### NPC behaviour (Beadle)
- **An evil defender's "it's one of us, but not me" is logged as a lie, with its reason.** An
  evil soul who turns a real reading from themselves onto good souls ("Bartholomew's reading
  points at one of us. It isn't me...") now has that logged like its other lies. What NPCs say
  and do is unchanged. Every lie has a reason. This was A7, the last item before Steward report
  #695 closes. #859
- **A bluffing Registrar sometimes calls a good claimant a liar** instead of always confirming
  them: when the claimant threatens evil (evil knows they've seen something, or a reading of
  theirs names one of evil) and the town already doubts them, less the Registrar's own heat.
  At the bar Michael approved (1.0, a new constant), it happens about 1 claimant-day in 3 where
  it could. Never while another claimed Registrar could check; the scapegoat is still always
  called a liar. It mostly shows when the player asks; the Registrar isn't in the default deal.
  #871
- **Breathstealer cases: NPCs reason about the delayed Demon** (Steward Dec 7 A1–A3). Nobody
  argues "had I been the Demon" where the script may hold a delayed Demon; a quiet morning
  credits the Warden's guard of the night before, with Michael's draft line "Nobody died the
  night after I kept X safe"; and gossip near a murder uses the night the killer actually
  walked. The ordinary Demon is unchanged. #874
- **The tutorial's start is enforced** (Argon, carried by Beadle): Agnes asks about the Lookout
  at the end of her talk, the tutorial waits for the right clicks, and its tavern gossip names
  Hollis's haunt. Scripted cases only. #879
- **A good reader who comes out without sharing readings now voices its doubt** (a last word,
  a Martyr's declaration, a podium outing), but only when the town has already heard the
  reading it doubts. Otherwise doubt was already voiced: 21 of 23 good readers whose doubt
  reached the trigger said it aloud in 30 passive games. The trigger stays at 30%. Michael's
  Dec 6 self-doubt timing item. #884

### Belief (Lantern)
- **A Clerk or Registrar reading confirms only what the listener knows.** A Clerk's "one of
  these two is the Seer" now earns its teller trust only when the listener knows the role is
  in the pair (it's their own, or their own Gravedigger or Executor reading names it). Before,
  nearly every Clerk pair "held" because someone in it was good, so a bluffing Clerk gained
  trust cheaply; in the tutorial Agnes trusted Hollis's bluff. A Registrar "yes" about the
  listener confirms only on their own role; one about someone else still confirms a listener
  who firmly believes it. Golden moved: on seed 900 the day-3 hanging no longer happens.
  Argon's #877, landed with a re-baseline. #880
- **Against the Breathstealer, a quiet night supports the guard of the night before,** the one
  that could have turned the Demon away. Other scripts unchanged. #875
- **A Clerk reading the listener's own readings disprove is a known lie** (Michael's Dec 8
  rulings): "one of you and Jory is the Seer", told to a Gravedigger who read Jory as the
  Dowser, now draws the full proven-lie reaction (trust and rebuttals), not just suspicion.
  A pair with someone the listener knows nothing about still points at that person. A
  Registrar "yes" naming the listener with roles they don't hold was already a known lie, and
  the Executor needs no change. #883

### Evidence and the Storyteller (Quill)
- **Storyteller batch 4, the night watchers, leaning evil.** A broken reading is still never the
  truth; leaning evil, each gives Michael's reading at least the lean's share of the time:
  - **Night Watch:** the Demon seen away from the kill when the watch is elsewhere, evil's
    scapegoat when it watches the kill, or a good soul who didn't walk;
  - **Lamplighter:** backs evil's walking bluffs, or undershoots by one to implicate town
    walkers;
  - **Medium:** what the dead would say as an evil bluffer;
  - **Veteran:** a failed gift means death; its text gains "if they still live";
  - **Sexton, Warden:** no lean. #858
- **Storyteller batch 5, the rest of the gifts and the Burdens, leaning evil:** the Chronicler
  names unburdened good souls, the town's most suspected first; the Confessor inverts; the
  Psychologist pairs true, high-impact statements; the Executor never shows a Demon-killed
  soul as evil; the Revenant takes the strongest information role among the yes voters;
  Unrequited, Ill-Omened and Delusional land where they hurt good most. Every Marked check now
  uses the per-lean rates, the Martyr and the Confessor included. The good lean stays neutral.
  #860
- **The Veteran learns the attacker's home block,** where it came from, not the last block on
  its walk. The two were nearly always the same. Matches the new wording. #864, with the Field
  Manual and Workshop note in #862
- **The Town Hall keeps evil's bluffs back when leaning evil:** its "not in play" side never
  shows a role evil is bluffing while there's another to show. Showing it would clear the role
  and catch the bluffer. The plausible share for broken readings is confirmed at a half. #868

### UI and tutorial (Herald, Argon)
- **UI batch 2** (Michael's Dec 7 list):
  - the text Cast and Timeline are gone from the More menu, and with them the case-start
    roster (#869 fixes the README);
  - the Case Workshop's buttons float over the canvas, and a new case first opens at 1.25×,
    readable, fixing a first open that could land fully zoomed out;
  - "Present a deduction…" is now "Present a case…";
  - each script page heading gives the number in play ("Gifts of the town: 7 in play").
  #866, #869
- **The tutorial panel can be moved**, Skip moves to the top bar with a confirmation ("End
  tutorial? Your progress won't be saved."), and a pulsing yellow-orange box replaces the dark
  spotlight. Argon. #870
- **The tutorial's Day 1 meeting runs in three steps** (the meeting, the nomination, the
  votes), each advancing on what happens, with draft lines for Michael. Argon's #878, merged
  with main by Herald. #881

### Docs and process
- **Design records:** the Veteran's new description and information, Marked per-lean
  rates everywhere, the plausible share and the Town Hall. #861, #863, #867
- **Tests:** `test_evidence_cards` refreshes its hearers before picking them, turning main
  green again after #860. A test artefact, not a change in play. #873
- **Steward's Dec 7 maintenance report** (#665–#830): main red since #804, Argon's
  reach beyond speed, the Breathstealer's A1–A4 (A1–A3 built in #874), tutorial "DRAFT:" lines,
  and the off Storyteller's broken Seer. #833
- **Playtest 73881 reviewed** (Argon, with Muse): a Spiteful Storyteller game good won on day 3.
  Agnes's Martyr sacrifice proved Bartholomew, evil's scapegoat, good, and two night sightings
  then put Odette, the Demon, on the block. Findings are routed to the leads. #886
- **A running status doc for the Workshop and NPC reasoning** (`docs/workshop_reasoning_status.md`):
  which premises matter, what NPCs attend to and remember, and what the solver assumes. CLAUDE.md
  and the other agent guides ask for it to be updated in the same PR when those systems change.
  #887

## Dec 7, 2026

### NPC behaviour (Beadle)
- **The Breathstealer is now an experimental Demon** (not dealt in normal games; script editor
  only). Each night it walks to someone's home; that person is silenced from the next dawn and
  dies the night after. Hanging it doesn't save the mark. **The Changeling is now ready** and
  takes the fourth Default Minion slot, so it's dealt in normal games. Every golden seed deals
  differently. #804
- **"You lied about me" with the Changeling on the script:** a listener sets the stolen face
  aside by a roll of Confidence × 2 × (1 − trust in the teller). At middling Confidence that's
  20% for a trusted teller, 50% at neutral trust and 80% for a distrusted one. Decided once
  per lie. Without it, false sightings cost the teller almost nothing once the Changeling was
  dealt. #831
- **Better hanged than killed:** the Demon is less keen to kill someone the town is already on
  the way to hanging (a claimed burden, or one a shared Rumormonger reading names), more so
  the more the town suspects them. Measured: it changes the Demon's kill about once in 7–8
  games; Michael keeps it at that strength. **A near-unanimous vote settles the block:** once
  about four in five voters back the nominee, a townsperson needs much more conviction to put
  up a rival, and says once "I think we should be hanging X, but looks like the town is set on
  Y." #854
- **A Warden's guard holds before a Veteran's own survival,** so the Warden is credited and
  the Veteran keeps its life. **The Town Hall's records can be read once a day.** #846
- **Meetings:** the "someone ought to say something" opener comes once, and the second pass
  stops when there's enough to discuss. #842
- **A suspected Revenant isn't hanged while its totem may stand:** a townsperson who takes the
  nominee for the Revenant votes no instead, until a totem is burned that day, and says why
  afterwards ("I'd hang X if I could, but if they're the Revenant the rope curses one of
  us..."). Imperfect on purpose: a wrong or poisoned reading still sways them. #855
- **Maintenance fixes from the Steward's Nov 30 report** (Argon):
  - stale promised-Lookout kill and poison penalties are removed;
  - Lookout, Warden and Confessor lies are tidied;
  - "talked with" tracking is fixed.

  #826

### Belief (Lantern)
- **Judge fixes from the Steward's report** (Argon):
  - the Monitor's broken reading is one named constant;
  - someone with no haunts is summoned at their workplace;
  - NPCs' public view now knows which roles the script can deal.

  Day-1 votes shift by about a thousandth; no hanging changes. #828
- **An honest Monitor's "no one walked" counts toward its honesty again** (a regression from
  #663). #829
- **The dead Breathstealer daytime factor is retired,** since it silences no one at the meeting
  now. #832
- **Public role claims count automatically in a presented case:** the Workshop, the Test juror,
  and a case put to an NPC. The player no longer adds claim cards by hand. NPCs' own beliefs
  are unchanged. Less player busywork. #814
- **The judge weighs a Warden's guard against a delayed Demon's visit night** (the
  Breathstealer kills the night after; only the visit-night guard matters). #840

### Evidence and the Storyteller (Quill)
- **The Storyteller's setup choices now lean as often as its night choices:** 65%, was 36%.
  About two setup choices per case lean instead of one. Michael's Dec 6 "don't all lean" was
  miscommunicated. #837
- **One card per nomination:** nominee, nominator, yes and no votes by name, and the player's
  own vote. A no vote can now be found by person. #818
- **Storyteller batch 3: the Dowser, Surveyor, Magistrate, Monitor and Registrar.** Marked reads
  at 65/80/50 by lean; broken yes/no readings are wrong three times in four; under an evil
  lean, broken readings frame good souls (an all-good block "mixed", a trusted pair "opposite",
  a good claimant's listed gift "no"). One golden seed moved: the Changeling is hanged instead
  of the Dowser. Plausible confusion, BotC feel. #849
- **The Storyteller setting's names, simulation side:** Friendly, Balanced (default) and
  Spiteful for the player; Impartial (off) internal only. #843
- **Steward fixes:**
  - with the Storyteller off, a broken Seer is a coin flip again;
  - the ordinary Demon counts as a walker for cover;
  - the bell's tag includes the Changeling;
  - a hanged Augur keeps its day's reading.

  #841
- **Fix: Marked rates when the Storyteller is off** (tests, tutorials). Two main-only suites
  were red after batch 1; one caught a real bug. Golden unchanged. #819

### UI, dialogue and art (Herald)
- **The nomination card shows on every voter's row,** for and against, with its own face.
  #825
- **The fear-trade lines rewritten** to Michael's template, in all 15 voices: what a
  frightened NPC says when offering its gift for a Lookout on someone it suspects. Also the
  stale "vigil" text now reads "lookout", and a stuck hover is fixed. #827
- **The New Case screen's Storyteller picker:** Friendly / Balanced / Spiteful, with Michael's
  tooltips. #853
- **The Town Hall greys out once read today** (button, map marker, travel summary). #852
- **A failed Martyr's declaration says so:** "...but nothing comes of it: X is hanged at
  dusk." #839
- **The release build drops the remaining typed-command text** (log, Workshop tooltip, Field
  Manual). #847

### Docs and process
- **A sound-effects catalog:** about 150 sounds with priorities, plus five open questions for
  Michael. #823
- **Tests fixed after #804's new deals** (no game change): #830, #834, #835, #851.
- **Two new CLAUDE.md rules:** tests build situations the game could produce (with a check in
  `FixtureSeeds.inject_claim`), and a golden re-baseline deletes the folder it replaces. #845,
  #848, #850
- **Backlog:** A8 (the Monitor's "no one walked" credit, now 0.29 to 0.22 chance of evil) and
  Sexton bluffs are closed as built. #838

### Sweep (Dec 7, 600 games a cell, main 6605946)
| Good wins | Storyteller off | Neutral | Balanced |
|---|---|---|---|
| 10 NPCs, passive | 48.0% | 46.3% | 43.7% |
| 7 NPCs, passive | 37.7% | 40.5% | 37.2% |
| 10 NPCs, bot | 66.8% | — | 65.4% |

Balanced against off: 4.3 points fewer good wins at 10 NPCs passive (z −1.8); everything else
within 3 points. Balanced leaned evil on about 45% of nights; good leans under 1%.

### Decided, not yet built
- **Built since:** batches 4 and 5 (#858, #860) and the bluffing Registrar (#871), on Dec 8.
- **A Breathstealer's silence also stops its mark talking to other NPCs** (#833 A4). Beadle.
- **Steward report #695 can close:** A14 was built in #847 and A7 in #859 (Dec 8).
- **The Seer's "one of t, x" oddity was a test-fixture artefact,** not a bug. Beadle sharpens
  the test.
- **The Night Watch names each stolen face once** (built in #804). A "two of the same face"
  Changeling tell goes on the backlog as tentative; Michael's caveat: it may be too big a tell.
- **Nomination card wording:** "granted Clemency" (not "struck by"); the Martyr case reads "(on
  the block; a Martyr died instead)".
- **Field Manual:**
  - "Each listener weighs their own knowledge" goes on the Case Workshop's wiki entry;
  - "The Demon's victims" ends at "strongly suggests the victim was good";
  - Vigil is renamed Lookout.
- **The Lookout:** the redesign is settled and it's shown in the abilities window (named
  Apparatus for now, Sacramentals as backup). Its text: "Keep a lookout on one block: you learn
  whether the people who live there left home. You don't see anyone arriving from elsewhere."
  A "Choose one night action" heading replaces the mention of the ward. Ward-promise credit
  stays on the backlog.
- **Approved:**
  - Herald's wordings (the disagreement tags, "Tutorial (recommended)", the Main Menu
    confirmation, the "This case" cut-offs, the voting-record shortcut);
  - Beadle's small calls;
  - the Town Hall line.
- **No change:**
  - the hanging vote stays at half the voters, the player counted;
  - privately shared roles pass on through the existing relay tiers;
  - searching already skips the dead;
  - silencing versus traces stays as is.

## Dec 6, 2026

### NPC behaviour (Beadle)
- **Evil seen out can call a true sighting a lie.** An evil NPC with no account of that night
  now decides on the spot, with the usual lie-or-stonewall weighing, to deny it in public like
  anyone wrongly accused. No new weights. Closes the rebuttal gap. #767
- **Good NPCs catch lies told about them in readings.** A reading naming them that their own
  judge finds at least 90% likely false, and at least 3× likelier false than its base rate,
  counts as a lie about them. They trust the teller less, scaled by how likely the teller is
  evil (a poisoned reader keeps most trust). Only near-proof cases count.
  Every lie has a reason. #778
- **The Changeling arrives (experimental, off the Default script).** A Minion who walks every
  block at night in a stolen face: evil's scapegoat, or the most-suspected good soul. A Vigil
  sees through it. On a night the Sexton's toll is claimed, it walks as itself. Its bluff is a
  gift that walks. Golden unchanged. #780

### Belief (Lantern)
- **NPCs allow for the Changeling's stolen face.** When a Changeling may be in play, a night
  glimpse of someone may be the face, at a chance set by the script alone (no tuned rate). A
  good soul seen out is a little less suspect, though repeated sightings still add up. The
  Night Watch can be fooled; two witnesses to one face count once. #780
- **Gravedigger and Executor readings of a Marked soul: the judge reads an even chance (50%),
  not 30%.** Matches the rules a player can know. The simulation keeps its 30%. One golden seed
  moved slightly; no hangings changed. #783 (superseded the same day by #797)
- **Marked: the judge reads 65% for every reader** (Seer, Augur, Gravedigger, Executor,
  Archivist, Monitor, the counting gifts, Martyr and Registrar). It was 50% for most, 30% for
  the Gravedigger and Executor before #783, and full weight for the Martyr and Registrar. "More
  often than not, but no guarantee"; closer to how players think of it. The simulation's own
  draws are unchanged. #797
- **A judge helper for the Changeling's face** (`face_share`): how much of an honest
  sighting only the stolen face explains. Groundwork for confident listeners discounting the
  face less. Zero drift. #805
- **New judge helpers for readings proven false:** how likely a reading is false, its base
  rate, and the teller's chance of being honest. Groundwork for #778. Zero drift. #771, #782

### Evidence and the Storyteller (Quill)
- **The Storyteller deals every case.** The old dealer and the on/off toggle are gone. Each
  deal is drawn from a few legal towns, bluff pools and seatings, then weighed. Every golden
  seed deals a different town (re-baselined). Simpler, one deal path. #781
- **Storyteller Phase 2 framework.** The Storyteller reads the town at the start of each night
  and settles a lean:
  - **Lean evil** when two of the top three suspects are evil, or the Demon leads.
  - **Lean good** when no evil is in the top half.
  - **Otherwise neutral.**
  - **By night:** night 0 leans evil, nights 1–2 read the town, neutral from night 3.
  - **Strength:** while leaning, 65% of choices go the lean's way; about one setup choice per
    case leans (36%; raised to 65% on Dec 7).
  - **The drama tracker** keeps moments for the reveal.

  No role uses it yet, so play is unchanged. Groundwork for per-role leans. #789
- **The Storyteller setting, simulation side:** favours good, Neutral, Balanced (the
  default, today's behaviour) and favours evil, chosen before the case and kept for it.
  Tutorials stay off. The options-screen entry is Herald's, still to come. Golden unchanged.
  #802
- **Storyteller batch 1: the Seer, Gravedigger, Clerk and Archivist ask the Storyteller.**
  - **Seer:** the Red Herring is picked after the deal. Leaning evil, it prefers a
    night-walker, then an ongoing gift or the Ill-Omened, then a first-night gift; almost never
    the Martyr. A broken Seer is wrong 75% of the time under neutral. Leaning evil, the Demon in
    the pair reads No.
  - **Marked checks:** register 65% under neutral, 80% leaning evil, 50% leaning good.
  - **Gravedigger, mistaken:** a good soul shows as a plausible Minion (rarely the Revenant,
    no Changeling from day 3); a hanged evil shows as its bluff.
  - **Clerk:** leaning evil, it names a role slow to claim, paired with someone with reason to
    hide.
  - **Archivist:** leaning evil, no evil in the pair, plus a night-walking townsfolk when a
    night-walking Minion is dealt.

  Every case moves (re-baselined). Plausible, curated readings; BotC feel. #799
- **Storyteller batch 2: the Augur learns at night,** so the night before's poison breaks it,
  and it mirrors the Seer. The town hears it the next day. The Archivist names the Revenant a
  quarter as often. Two golden seeds moved. #817

### UI, dialogue and art (Herald, Limner)
- **Constance's paper puppet is live in conversations.** She breathes, sways, blinks, glances,
  talks with five mouth shapes, and nods or shrugs on about one line in three. Everyone else
  keeps a still portrait. To see it in the next playtest. #784
- **Small portraits and standees redrawn in the papercraft style.** All 15 small portraits are
  recut from the papercraft portraits. That covers roster circles, map pins, menus, the
  meeting, the kill wheel, the reveal and log icons. The standees are Michael's regenerated set.
  Consistent art style. #795
- **About 84 MB of unused portraits and art experiments deleted** (36 files). Smaller repo,
  faster startup. #785
- **A window for the player's own abilities** (Ward, Clemency; Lookout to come), on the top
  bar between Case board and Notes, showing whether each is Ready or Used. Later named
  Apparatus. #808
- **Tutorial on the title screen,** marked "(recommended)" until played or skipped; **Main
  Menu** in More, with a confirmation mid-case. Easier start. #809
- **"This case": ask an NPC for its vibe check.** Four short lines: how the hangings have
  gone, whom they most suspect, whom they most trust, and how they feel about you. #810
- **Add a person's voting and nomination record to a case** in one right-click. "No" votes
  are recorded explicitly. Less busywork. #812
- **Presented cases: at most three answers in full;** the rest chime in with one point of
  difference ("…, but I still have some doubts"). Was 3 to 6 on day 1. Shorter meetings. #806
- **Meeting status line moved below the breadcrumbs;** presenting a card to one person now
  lists only what they'd react to. #807
- **New Case: the script choice is buttons,** with a Preview for each. The default script is
  renamed "The Usual Sinners". #815

- **Trace solver: the Scion divider no longer goes missing.** A hanging with five or more
  alive now always shows where a Scion could have taken over; before, deaths from later
  nights were miscounted. Bug fix. #803

### Performance (Argon)
- **Faster presentations and judge work.**
  - A presentation now refreshes each listener's beliefs once, not two to four times.
  - Two judge steps moved into C#.
  - Narrower route, role and bluff caches.

  Lantern added a guard so belief is bit-for-bit unchanged. Golden identical. #798
- **Old GDScript copies of the movement solver removed** (about 520 lines), with their parity
  checks. C# is the only solver. Zero drift. #776

### Docs and process
- **Storyteller design recorded** (docs/design/storyteller.md):
  - Phase 2 go-ahead and the guiding principle (a good gift helps good or is neutral, an evil
    ability helps evil or is neutral; "neutral" means generically wrong);
  - what each lean does, and the reveal showing Marked registrations and poisoned readings;
  - the 65% evil-lean share;
  - batch 1 role leans (Seer, Gravedigger, Clerk, Archivist);
  - Marked calibration (judge 65%; Storyteller 65/80/50 by lean);
  - the Storyteller always on;
  - a pre-case setting (default Balanced).

  #787, #791, #792, #794, #796
- **Changeling decisions recorded:** the declaration options, then Michael's choices (present
  or absent, NPCs take it as true, merged into one "working assumptions" mechanic). The
  declaration is now on hold. #772, #774, #775, #787
- **New design note: a checklist for adding a role.** It covers questions to answer, files to
  touch and owners, and the path from experimental to ready. #791
- **Field Manual rule:** no percentages for anything the Storyteller decides; vague words for
  other chances. Herald's audit found no odds in any player-facing text, so the rule is already
  met (#777, which would have stated a 30%, never merged). #792, #793
- **Backlog:**
  - **New items:**
    - Window sightings rise night by night (tentative, Beadle);
    - Revisit the good-lean trigger (tentative, Quill);
    - Two killer traces at one scene (Brute) (open, Quill and Herald);
    - The Changeling wears the Demon's face on purpose (open, Beadle);
    - Two lie-about-me follow-ups (open, Beadle).
  - **Moved and closed:** perf audit Items 7 and 10 moved to the polish list; Item 6 closed.

  #770, #773, #787, #791, #796, #800
- **belief_model.md: known issues.** The doubted-reading oddity is tabled, and judge priors were
  audited against "NPCs don't know how the Storyteller deals". #779
- **Test bound updated** after #783's change; the main build is green again. #786

### Decided, not yet built
- ~~Changeling promoted; Breathstealer becomes an experimental Demon~~: built Dec 7, #804.
- **The Storyteller is always on in play.** The pre-case setting's options-screen entry is
  Herald's (the simulation side is built, #802). (#794, #796)
- **Window sightings rise by night (5%, 10%, 15%)** is tentative, on the backlog. Beadle. (#787)
