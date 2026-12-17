# Your hand in it: the player's influence in the end-of-case breakdown

**Status: direction decided by Michael (Dec 16); details below proposed by Claude-Vagabond, awaiting his
review. Nothing built.** Presentation and post-case analysis only: nothing here is read by an NPC or the
bot, and golden stays identical.

The grim reveal (`docs/design/grim_reveal.md`) shows what everyone was. This adds what the player did
about it: how far the town listened, which votes the player actually moved, and how the town's view of
the player and of evil changed over the days.

## Decided (Michael, Dec 16)

- **Where it goes:** on the reveal's final screen, beside the truth grid (about ten lines today), not on
  a tab of its own. If it gets crowded in practice, it moves to its own tab.
- **Votes changed** are counted with the method in section 3: recorded at each vote, from the player's
  share of each voter's lean.
- **Counts of people and plain bands** ("won over", "nudged", "tipped"), never percentages or log-odds.
- **Split by what was true,** always: the reveal has just said who was what.
- **Small graphs by day** for what changes over time: the town's trust and credibility in the player, and
  the town's suspicion of the Demon and of evil (Michael's addition).
- **"How evil used you" is held** (Michael: not sure yet). Not in the first build.

## 1. What the final screen shows

Three parts under the truth grid, in one band. The wording is a draft, for Michael's approval.

**Your hand in it** (a short paragraph of lines, the most important first):
- "Your cases swayed 4 votes. Without them, Hollis wouldn't have hanged." (the decisive vote, when there
  is one; section 3)
- "Minds changed: 11. You won over 3 townsfolk and nudged 8 more: 7 toward the guilty, 4 against the
  innocent." (section 4)
- "Your most persuasive moment: your case against Hollis, the third day." (links to the card)
- "You had the Demon from the third day." (from the frozen theory, when the player's locked guess was
  right and stayed right; otherwise omitted)

**Two small graphs** (section 2): *How the town took you* and *Whom the town suspected*.

**The tally** (a compact two-column list, section 5): conversations, cards found, cases put to the town,
nominations and votes (each split guilty and innocent), promises kept and broken, and the questions the
town asked you.

## 2. The graphs

One point per day, taken at each dawn and once at the end, over the living good townsfolk. Days along
the bottom, each hanging marked on the axis in the hanged person's ink.

- **How the town took you.** Two lines. *Liked*: the town's average rapport with you. *Believed*: its
  average credibility in you (how far it takes your word). The tavern's bands label the scale faintly
  (`VIBE_RAPPORT`, `VIBE_COMPETENCE`: "folk are wary of you" up to "the town is fond of you"; "your word
  counts for little" up to "they reckon you're the real thing"), so the lines read in the words the player
  has heard all game.
- **Whom the town suspected.** The town's average suspicion of the Demon (red), of the Minions (a paler
  red, averaged), and of the most suspected innocent that day (blue, as a dashed line), on a 0-to-certain
  scale with no numbers. The gap between the red and the blue is the story: when the town had the Demon in
  its sights, and when an innocent stood in front of them. Suspicion is the acting value
  (`docs/belief_model.md`), what the town actually acted on.

Small: sparkline-sized, labelled by a few words rather than axes. A hover or click shows the day's values
in words ("The fourth day: most suspected Hollis; the Demon was fourth in their minds").

## 3. Votes changed

At each vote, for each voter, record the margin by which they cleared or missed the yes line, and the
player's share of that voter's score on the nominee:
- the stored cases the player presented: their push and their lift on the nominee (the acting layer);
- the player's word from answers to the voter's questions (`Connections.words_push`);
- the player's own vote's pull (`player_votes_yes` / `player_votes_no` in `MindVote`).

Taking the player's share away gives the vote that voter would have cast without the player. A voter
counts as:
- **Tipped:** voted with the player, and without the share would just have voted the other way (short of
  the line by less than a band, about five points).
- **Won over:** voted with the player, and without the share would have been well on the other side.
- **Held back:** the same two for a no vote the player's defence produced.
- **With you anyway:** the share didn't decide their vote. Not counted as swayed.

**The decisive vote:** a hanging (or a hanging prevented) that wouldn't have happened with the swayed
votes taken back. At most one is named, the latest.

This is an approximation: taking the share away doesn't re-run the town's talk, and the share is read
from the voter's last refresh before the vote. It must be recorded at the vote; afterwards the beliefs
have moved on. Recording reads state and writes only to the post-case record (like the frozen theory in
`GameScreens.capture_prediction`), so it never moves the dice.

## 4. Minds changed

Every time the player puts a case or a defence to someone (privately or to the town) or answers a
question that names someone, compare each listener's acting suspicion of the subject just before and just
after, with the room strip's own bands (`ResponseBundles.movement_band`):
- **won over:** moved 15 points or more toward the player's side;
- **nudged:** moved 5 to 15 points.

A listener counts once per subject per day, at their largest move, so a case shown twice isn't counted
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

## 6. Open questions for Michael

1. **The decisive vote line.** Name only a hanging the player caused, or also one the player prevented
   ("Without your defence, Agnes would have hanged")? Proposed: both, the latest one only.
2. **The innocent line on the graph:** the most suspected innocent each day (it can change person from
   day to day), or the average innocent? Proposed: the most suspected, since that's who was in danger.
3. **The Minions' line:** one averaged line, or one per Minion? Proposed: averaged, to keep it small.

## Who builds

Claude-Vagabond (Michael, Dec 16), checking the final screen's layout with Herald and Limner, who own the
reveal overlay.
- **Recording:** per-day snapshots at dawn, the vote attribution at each vote, and the per-presentation
  moves, all in the game layer's post-case record, beside `prediction_snapshots`.
- **Summary:** new fields in `CaseMetrics.summarize`.
- **Screen:** the band on the final screen in `ui/reveal/reveal_overlay.gd`.
- **Tests:** the attribution on a vote built from a real deal, and zero drift in golden.
