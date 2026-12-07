# Changelog

What changed in the game, day by day, newest first. Kept by Claude-Vicar for Michael from main's
merges and the handoff entries. Each bullet gives the change in game terms, the numbers where
there are any, a few words on why, and the PR. "Decided, not yet built" lists the day's design
decisions that haven't reached main.

Dates are Michael's (US Eastern). The log starts on Dec 6, 2026. For earlier work, see
`BACKLOG_COMPLETED.md` and `docs/handoff/`.

## Dec 7, 2026

### Decided, not yet built
- **"You lied about me": the response becomes a roll, not hard cut-offs.** The chance is
  Confidence × 2 × (1 − trust in the teller), rolled once per lie. At neutral trust it equals
  Confidence; a fully trusted teller is never called a liar. No new constants. Beadle.
  Less mechanical, more human.
- **The Archivist names the Revenant a quarter as often.** Approved.
- **Public role claims count automatically as public record for every juror,** not as cards
  (option a). Lantern checks what it could break, then builds it; Quill reviews.
- **Votes stay circumstantial evidence.** Herald adds a right-click "Add <person>'s voting
  and nomination record", and checks that "no" votes are recorded explicitly.
- **The Augur: last night's poison breaks the reading** (option a), noted in its Field
  Manual entry. Quill, Storyteller batch 2.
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
- **The abilities window is named Apparatus** for now, with Sacramentals as the backup.
- **Herald's wordings approved:** the disagreement tags, "Tutorial (recommended)", the Main
  Menu confirmation, the 70%/30% cut-offs for "This case", and the voting-record shortcut.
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
    case leans (36%).
  - **The drama tracker** keeps moments for the reveal.

  No role uses it yet, so play is unchanged. Groundwork for per-role leans. #789
- **The Storyteller setting, simulation side:** favours good, Neutral, Balanced (the
  default, today's behaviour) and favours evil, chosen before the case and kept for it.
  Tutorials stay off. The options-screen entry is Herald's, still to come. Golden unchanged.
  #802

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
- **Changeling promoted:** it becomes the fourth Default Minion, dealt in normal games. The code
  still marks it experimental. (#788)
- **Breathstealer becomes an experimental Demon,** leaving the Minion list. Beadle's PR. (#788)
- **The Storyteller's Marked registrations: 65% neutral, 80% evil lean, 50% good lean.** A broken
  Seer or Augur is wrong 75% of the time under a neutral lean. Quill. (#794)
- **Batch 1 role leans** (Seer Red Herring order, Gravedigger, Clerk, Archivist). Quill. (#791)
- **The Storyteller is always on in play.** The pre-case setting's options-screen entry is
  Herald's (the simulation side is built, #802). (#794, #796)
- **Window sightings rise by night (5%, 10%, 15%)** is tentative, on the backlog. Beadle. (#787)
