# Changelog

What changed in the game, day by day, newest first. Kept by Claude-Vicar for Michael from main's
merges and the handoff entries. Each bullet gives the change in game terms, the numbers where
there are any, a few words on why, and the PR. "Decided, not yet built" lists the day's design
decisions that haven't reached main.

Dates are Michael's (US Eastern). The log starts on Dec 6, 2026. For earlier work, see
`BACKLOG_COMPLETED.md` and `docs/handoff/`.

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

### Evidence and the Storyteller (Quill)
- **The Storyteller's setup choices now lean as often as its night choices:** 65%, was 36%.
  About two setup choices per case lean instead of one. Michael's Dec 6 "don't all lean" was
  miscommunicated. #837
- **One card per nomination:** nominee, nominator, yes and no votes by name, and the player's
  own vote. A no vote can now be found by person. #818
- **Fix: Marked rates when the Storyteller is off** (tests, tutorials). Two main-only suites
  were red after batch 1; one caught a real bug. Golden unchanged. #819

### UI, dialogue and art (Herald)
- **The nomination card shows on every voter's row,** for and against, with its own face.
  #825
- **The fear-trade lines rewritten** to Michael's template, in all 15 voices: what a
  frightened NPC says when offering its gift for a Lookout on someone it suspects. Also the
  stale "vigil" text now reads "lookout", and a stuck hover is fixed. #827

### Docs and process
- **A sound-effects catalog:** about 150 sounds with priorities, plus five open questions for
  Michael. #823
- **Tests fixed after #804's new deals** (no game change): #830, #834, #835.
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
- **The Storyteller setting's names:** the player picks **Friendly** (always leans good),
  **Balanced** (reactive, the default: "a curated but fair challenge, ensuring evil isn't too
  easily defeated but helping good if they are struggling") or **Spiteful** (always leans evil).
  **Impartial** (off, the old random draws) is internal only, for tests, tutorials and sweeps;
  the Storyteller stays always on in play. Quill, #843.
- **Approved:**
  - Beadle's settings, with KILL_BETTER_HANGED at −3.0 run but watched ("seems a bit strong");
  - the Town Hall line;
  - Beadle's small calls.
- **Steward report #695 closes** once A7 and A14 are done.
- **Storyteller batch 3:** the Registrar's slate doesn't lean, and broken yes/no gifts are
  wrong three times in four. Quill.
- **Tests build situations the game could produce** (a new CLAUDE.md rule). Quill adds a check
  in the fixture helpers.
- **Golden re-baselines delete the baseline folder they replace** (a new CLAUDE.md rule). A
  one-time prune of old folders is being prepared separately.
- **Steward #833 fixes approved** (#841):
  - "off" is the old draw again, so a broken Seer is a coin flip;
  - the ordinary Demon counts as a walker for cover;
  - the bell's tag includes the Changeling;
  - a hanged Augur keeps its day's reading.
- **A Breathstealer's silence also stops its mark talking to other NPCs** (#833 A4). Beadle.
- **The release build loses its remaining command-line text** (#695 A14). Herald.
- **The Seer's "one of t, x" oddity was a test-fixture artefact,** not a bug (Lantern traced
  it). Beadle sharpens the test.
- **The hanging vote stays at half the voters, the player counted.** Michael looked at a
  strict majority and dropped it: it would raise the bar for about two hangings in three
  (Tally's analysis). No change.
- **Nomination card wording approved as Herald drafted,** except "struck by Clemency", which
  becomes "granted Clemency". The Martyr case reads "(on the block; a Martyr died instead)",
  not "spared", since "spare" already means voting no.
- **The Night Watch names each stolen face once** (Beadle's fix, built in #804). A "two of the same
  face" Changeling tell goes on the backlog as tentative (Beadle adds it); Michael's caveat: it
  may be too big a tell.
- **Votes on the vote card:** a `[decided]` backlog item for Quill and Herald (Herald adds
  it). Michael's note: consider one card per nomination, listing the nominator, the yes votes
  and the no votes.
- **Field Manual:**
  - "Each listener weighs their own knowledge" goes on the Case Workshop's wiki entry, not its
    main page.
  - "The Demon's victims" ends at "strongly suggests the victim was good".
  - Vigil is renamed Lookout.
- **The Lookout redesign is treated as settled,** shown in the player's abilities window.
  Ward-promise credit stays on the backlog.
- **The Lookout's text:** "Keep a lookout on one block: you learn whether the people who live
  there left home. You don't see anyone arriving from elsewhere." A "Choose one night action"
  heading above the buttons replaces the mention of the ward.
- **The abilities window is named Apparatus** for now, with Sacramentals as the backup. The
  window itself is built (#808).
- **Herald's wordings approved:** the disagreement tags, "Tutorial (recommended)", the Main
  Menu confirmation, the 70%/30% cut-offs for "This case", and the voting-record shortcut.
  The features themselves are built (Dec 6 below).
- **No change:**
  - a privately shared role passes on through the existing "Have you heard of…" relay tiers,
    unchanged;
  - searching already skips the dead, so Beadle's small "dead regular" tweak is dropped;
  - silencing versus traces stays as is (traces are the player's, not public).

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
