# Your hand in it: the player's influence in the end-of-case breakdown

**Michael, Dec 18.** The recorder, ballot estimates and first reveal panel are in place.
The remaining tally and longer-term highlights are in section 6. Nothing here feeds NPC decisions, the bot or the dice.

The grim reveal (`docs/design/grim_reveal.md`) shows what everyone was. This adds what the player did
about it: how far the town listened, which votes the player actually moved, and how the town's view of
the player and of evil changed over the days.

## Decisions (Michael, Dec 16â€“17)

- **Where it goes:** on the reveal's final screen, beside the truth grid (about ten lines today), not on
  a tab of its own. Treat space as a constraint. Add a tab only if indispensable detail cannot fit.
- **Votes changed** are counted with the method in section 3: estimated at the ballot with the voting rules reapplied.
- **Counts of people and plain bands** ("won over", "nudged", "tipped"), never percentages or log-odds.
- **Split by what was true,** always: the reveal has just said who was what.
- **Small graphs by day** for what changes over time: the town's trust and credibility in the player, and
  the town's suspicion of the Demon and of evil (Michael's addition).
- **"How evil used you" is held** (Michael: not sure yet). Not in the first build.

## 1. What the final screen shows

Keep two headlines, around three short stories and the two graphs on the existing screen.
Use links or expansion for the tally and detail. Player-facing examples are drafts.

- **Votes swayed.** Separate pushes to hang and to spare, split by truth. Name the latest decisive intervention when supported.
- **Minds changed.** "You changed six people's minds on eleven occasions. Eight changes brought them closer to the truth."
- **Highlights.** Rank eligible moments by consequence. Prefer variety, suppress duplicate accounts of one event and leave slots empty when nothing merits them. A mistake competes equally with a success. No obligatory criticism or overall grade.
- **Deduction milestones.** Use the existing frozen guesses. Recognize identifying the Demon early, holding the correct theory or abandoning it. Silence while gathering evidence is neutral. No daily guess table.
- **Evidence.** Highlight a specific discovery only with a strong link to a later argument or nomination. A case can stand as a whole. Recognize allies through their support, without ranking informants by whose cards the player used.

## 2. The graphs

Record dawn, meeting close before execution, and the end. Prefer one visible point per day,
with details on demand. Mark executions and public cases. Use living good observers,
excluding self from each target's mean. Keep missing values absent. Distinguish a change
among surviving listeners from the death of an observer. Retain each day's target identity.

- **How the town took you.** Two lines. *Liked*: the town's average rapport with you. *Believed*: its
  average credibility in you (how far it takes your word). The tavern's bands label the scale faintly
  (`VIBE_RAPPORT`, `VIBE_COMPETENCE`: "folk are wary of you" up to "the town is fond of you"; "your word
  counts for little" up to "they reckon you're the real thing"), so the lines read in the words the player
  has heard all game.
- **Whom the town suspected.** The town's average suspicion of the Demon (red), of each Minion (a paler
  red, one line each; Michael, Dec 17), and of the most suspected innocent that day, whoever it is (blue,
  as a dashed line), on a 0-to-certain
  scale with no numbers. The gap between the red and the blue is the story: when the town had the Demon in
  its sights, and when an innocent stood in front of them. Suspicion is the acting value
  (`docs/belief_model.md`), what the town actually acted on.

Small: sparkline-sized, labelled by a few words rather than axes. A hover or click shows the day's values
in words ("The fourth day: most suspected Hollis; the Demon was fourth in their minds").

## 3. Votes changed

Keep actual votes and unrounded good-voter margins. Compare with the same ballot
without the player's case push and lift, answers, direct vote pull and facts supported
solely by the player's cases. Recompute dependent modifiers where possible, including block preference,
trust damping and nominator commitment. A log-odds push cannot be subtracted from a vote margin.
Treat missing inputs and unsupported special votes as unknown. Never reroll evil decisions.

Count a crossing even if an earlier argument now opposes the player's vote. Count each voter
once per ballot. Distinguish tipped (within about five points before the push), won over
and held back. Exclude those who would vote the same way. Check the block, ties, later ballots
and substitutions before naming decisive votes. Say "Your influence supplied the deciding votes"
only when supported. Reconstructing a different conversation belongs in the Inspector.

## 4. Minds changed

Every time the player puts a case or a defence to someone (privately or to the town) or answers a
question that names someone, compare each listener's acting suspicion of the subject just before and just
after, with the room strip's own bands (`ResponseBundles.movement_band`):
- **won over:** moved 15 points or more toward the player's side;
- **nudged:** moved 5 to under 15 points. Track movement against the claim separately.

Count distinct listeners separately. For occasions a listener counts once per subject per day, at their largest move, so a case shown twice isn't counted
twice. Each is split by what was true: toward the guilty (a case against evil, a defence of the innocent)
or against the innocent (a case against the innocent, a defence of evil). "Most persuasive moment" is the
single presentation with the most people won over and nudged.

## 5. The tally

Simple counts from what the game already logs:

| Line | From |
|---|---|
| Conversations | `player_talk` |
| Cards found (sightings, readings, traces) | the board, by kind |
| Cases filed, cases put to the town | the board's filed cases; `public_presentations` |
| Nominations: of the guilty, of the innocent | `player_nominated` on the executions record and the nomination cards |
| Votes to hang: the guilty, the innocent; votes to spare: the same | the nomination cards' `player_vote` |
| Promises kept and broken (wards, Lookouts, votes) | `player_offer_settled` |
| Wards that turned a kill away | the night record (a kill on the warded) |
| Questions the town asked you: answered, declined | `npc_question_answer` (NPC questions, stage 1) |

## 6. Delivery order

- **P0.** Record events, then attribute influence, then build the constrained screen with Herald
  and Limner. Include votes, belief shifts, highlights, both graphs, deduction milestones,
  successful wards and Clemency. Include private answers and separate declines.
- **P1.** Later adoption of arguments, answer propagation, a consequential piece of evidence
  when warranted, supporters and skeptics, turning points, and the compact tally.
- **P2.** How evil used the player (held), chains of lies and discoveries, unheard warnings,
  close calls and information lost at death. The Grim Reveal can select from these same events
  without depending on the Storyteller. Full alternate meetings remain Inspector work.

## 7. First implementation boundary

`Game.influence.events` is ordered per case. Each entry has an ID, day, kind and detached data.
Dawn, meeting_close and final store the living cast and each living good listener's rapport,
credibility and bounded suspicion. The meeting_close and ballot events reference the existing
prediction snapshots. Use the final locked prediction even if an overnight ending follows.
Read ward outcomes from `w.ward_saves`, which records actual saves.

Presentation entries cover the named headline of a filed case and each unique named target
of a direct presentation to a good listener. They record before/after values at assessment, prior to subsequent
backlash. Cached unchanged repeats skip assessment. Selected fact IDs and newly endorsed
IDs are evidence references, not proof of first disclosure. NPC nominations retain both case
and spoken facts plus the cited IDs distributed to listeners, even for public recaps. Ballots keep the game's existing voter breakdown and block context.
Clemency, the condemned person and any Martyr substitution are distinct from voting.

Answers keep the reply, rapport change and named good-listener belief moves, including both
sides of a pair. A Lookout card goes through normal presentation after the answer. Declines
distinguish explicit refusal from moving on. No attribution is inferred for evil listeners.

This record stays in memory alongside the live game. No new developer-log events, save
format or changes to the logged case summary. A matching
citation establishes reuse, not that the player's case caused a nomination.


## 8. Attribution (Michael, Dec 17)

Read `g.influence.summarize()` on demand. This is private end-of-case data, never an
input for a decision. Event IDs link the result back to `g.influence.events`.

- `people` counts unique listeners. `movements` retains the largest absolute move per
  listener, subject and day, breaking ties in chronological order. Track direction relative
  to the claim separately from truth at the time. A backfire can help the town. A bundled
  answer and disclosure stays on the record but is omitted from the movement tally because
  the effects may share a refresh. Direct presentations count each distinct subject once.
  The nomination's `card` is the selected case number, or zero for a bare nomination.
- `votes` contains good voters who crossed the line. Compare their actual vote with a
  second score without the direct pull of the player's hand, then a third without that
  pull, the player's stored cases, exclusive evidence or answer contributions. If removing the hand alone
  crosses the line, the source is `hand`. Otherwise the source is `belief`. This ordered
  breakdown counts a joint crossing once. The player's own hand stays in both tallies.
  `with_player` is independent of whether the earlier persuasion helped or hurt.
- `unknown` counts eligible good voters lacking a supported comparison. A scripted hand,
  a possible Martyr intervention or a failed reconstruction is never assumed to be a flip.
  Self votes and evil strategy are outside the estimate.
- `decisive` is the latest completed meeting with a different final block in the recount.
  Apply majority, previous high count and ties in order. Suppress this claim if any eligible
  vote was unknown or a Martyr substituted. Either name may be empty (no execution).
  Present it as an estimate with the same nominations and other hands held fixed.

### Evidence credit (Michael, Dec 18)

Consider the sources of each fact for each voter when they vote. A private Seer reading
presented to Greta may already be familiar to Hollis. If the Seer later reports it
independently to Greta, keep it in her next comparison. Do the same when another source
corroborates it before this vote. Multiple cases, the per-subject copies of a group
presentation and a townsperson explicitly relaying a player case all trace to the player.
Unrecognized routes are retained. The reward system's newly endorsed list cannot
establish whether a fact still depends on the player.

Observe the vote after the voter decides and before the next voter acts. Reconstruct
the actual posterior, requested suspicion and vote margin as a control. When no fact
would disappear, recombine the cached contributions without player lift, case weight,
challenge floors and the direct answer push. Otherwise, use the detached plan and
ledger in game/influence_evidence.gd. First run that same assessment with all evidence,
presentations, words, withdrawals and attention focus intact. Its probabilities, requested
suspicion and execution priorities must reproduce the stored result. A mismatch marks
the comparison unknown and prevents a decisive claim for that meeting. Only after
this check passes, remove all player cases and their dependent
routes together. Rebuild attention, source doubt, the joint assessment and the acting
layer. Drop NPC nominations with no remaining grounds. Regrade a partially retained
nomination on its surviving cards with the same test juror, leaving the live badge
cache and unchanged nominations alone. Check the surviving fact IDs
against the expected set. A missing or inconsistent reconstruction yields unknown.

Reapply living-town priorities and the threshold calculation, including block
preference, social damping and nomination commitment. The comparison's removed IDs
record what was omitted. A crossing credited to belief can reflect the combination of
evidence and argument. No individual card is declared decisive from this alone.

Keep social history, prior memory, recency on surviving cards, role-specific voting
rules, circumstantial adjustments, the nomination and the actual block fixed. Do not
reroll decisions or simulate alternate testimony. An unmarked retelling that appears
independent can still understate the player's influence. For example, a listener passing
on your case explicitly retains its origin. Someone repeating a sighting as ordinary
hearsay can lose that link. We keep the sighting when the route is ambiguous.
This is a local estimate.


## 9. The town tab (stage 3)

The final reveal builds a fresh read-only report from the influence record, frozen
predictions and successful wards. See ui/reveal/influence_report.gd for selection
and ui/reveal/influence_panel.gd for display. At normal width the report sits beside
the truth grid. It moves below the grid when the columns need more room.

- Lead with the estimates for good voters and the number of distinct people whose
  suspicion moved. Show excluded votes. If there were no supported comparisons, say
  so instead of reporting zero votes swayed.
- Show up to three moments. A decisive change leads. Favor a case that reached several
  listeners, a Demon theory, successful wards and Clemency. A vote against the
  player's own hand can also feature. A Scion succession suppresses the deduction
  milestone when the final Demon was previously observed in a different role.
- The two plots share a day selection. A point uses the meeting close before execution,
  falling back to the last available sample. Hover for the other phases. Day details
  identify the leading innocent, rank living evils, mark public presentations and deaths
  at the gallows, and list observers lost since the previous point. A broken series has
  no observation. An observer change can move the average on its own.
- Expand the ledger for the individual estimates, changes of mind, saves, and counts
  of questions answered, explicitly declined or implicitly passed over. The broader
  tally in section 5 remains P1. All player-facing wording here is draft copy.


## 10. Deferred vote comparisons (Michael, Dec 21)

UI votes keep the live no-removal control and grade any surviving nomination
grounds against the board as it stands at the ballot. A failed control stays
unknown. A comparison without exclusive player evidence still runs immediately.

For the expensive comparisons the record owns a detached copy of the listener's
evidence, belief inputs, actual hand and scoring terms. The voting rule is shared
with the immediate path. The Gravedigger's reluctance depends only on the voter
today. If a future role changes reluctance based on alternate suspicion, make
that dependence part of the frozen scoring rule before deferring that role.

During the Grim Reveal a single worker removes player evidence and recomputes
one voter at a time. The solver has shared scratch storage, so these jobs stay
out of live conversation and meeting processing. Skipping shows the grimoire
right away. The influence panel appears once all comparisons are accounted for.
Closing joins the current voter and leaves the others for reopening. Starting a
new game replaces the record. Headless callers keep immediate, complete events.
