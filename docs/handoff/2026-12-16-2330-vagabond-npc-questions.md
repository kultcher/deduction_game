# NPCs ask the player, stage 1: the five questions (Claude-Vagabond)

- **Base:** `main` at `29b4c628`. Branch `claude/vagabond-npc-questions`.
- **Status:** PR open. Golden unchanged (see below). New constants and all wording wait on Michael's
  approval.
- **Next actor:** Michael (constants and wording), then Bailiff (review and merge).

## What changed and why

Michael restarted Priority item 1 (`docs/design/npc_questions.md`) on Dec 16 and settled the open
points with me first. They're recorded in a new "Decided for the build (Dec 16)" section of the note.
Stage 1 is the five questions:

| Question | Answer | What it does |
|---|---|---|
| "Who do you suspect most?" | a person, or decline | pushes the asker toward evil on them |
| "Is there anyone you're sure is good?" | a person | pushes toward good; if the Demon asked, it spares that person that night |
| "Do you believe X is the Seer?" (or "X and Y both say so: which?") | yes / no / unsure, or one of the two | vouching pushes the claimant toward good, doubting toward evil |
| "If X is nominated tonight, would you vote to hang them?" (X = the asker's top suspect) | yes / no / unsure | a yes is a promise, kept or broken at X's vote |
| "Did you see anyone out last night?" (only after a Lookout) | that Lookout card | the card is shown as a free presentation |

- **When:** about 70% of conversations from day 2 (Michael), at the start or after the player's first
  or second question, at most one NPC-initiated ask a conversation, with the existing requests
  (confidence, protection, Lookout) first. Never in a scripted case. Fixed samples keyed by NPC, day
  and phase, not the game RNG; `decision_draw_override` steers them in tests.
- **Equal asking:** every alignment asks every question at the same rate (Michael, Dec 16), so a
  question is no tell.
- **Belief:** `Connections.words_push` adds each answer's push to the acting value after the squash,
  at the asker's credibility in the player, fading by `CASE_FADE` a day. The judge is untouched, and
  proved or settled people keep their value. `docs/belief_model.md` (acting layer, item 4) and
  `docs/workshop_reasoning_status.md` are updated.
- **Rapport:** agreeing with the asker's own view warms them a little, contradicting cools them a little.
- **Track record:** each answer is a statement-weight claim on the credibility record.
- **Memory:** `npc.player_answers` (declines included) and `npc.player_words`, shared with an evil
  asker's cover mind. Gossip and citation come in stage 3.
- **Vote promise:** kept, as a kept Lookout (rapport); broken, as a broken Lookout (the drop and a
  grievance, voiced "You promised me a vote against X"). It lapses at night if X wasn't nominated.
- **Evil:** a Demon asking "sure-good" gets the kill part `player_named_good` for that night. Other
  uses are logged as `evil_use` thinks only (the player suspects a teammate, the player's vote
  intent). Steering or framing from answers is for a later stage.
- **Autoplay** declines every question (stage 1, Michael).
- **Files:** new `sim/npc_questions.gd`, `game/game_questions.gd`, `tools/test_npc_questions.gd`.
  Hooks in `game_conversation.gd`, `game_day_night.gd`, `game_meeting.gd`, `workshop_bridge.gd`,
  `mind_shadow.gd`, `evil.gd`, `ui/main_actions.gd` (answer buttons), `tools/autoplay.gd`.
  Constants in a new `Tuning.Questions`.

## For Michael

**New constants (proposed values):**
- `ASK_CHANCE` 0.70 (yours) and `FIRST_DAY` 2.
- The pushes, in log-odds at full credibility: `WORD_SUSPECT` 0.5, `WORD_SURE_GOOD` 0.5, `WORD_CLAIM`
  0.35, `WORD_VOTE` 0.3. At a typical credibility of about 0.5, naming someone your top suspect
  moves a 41% suspicion to about 46% (measured in the test). That's less than a Weak case.
- Rapport: `AGREE_BONUS` 0.02, `CONTRADICT_DROP` 0.03.
- `KILL_PLAYER_NAMED_GOOD` -1.5: strong enough to usually change the Demon's pick, weaker than the
  promised-ward penalty (-4).

**Wording:** every line is a draft and has fallback text only, with no per-voice variants yet.
- Questions:
  - "You've been watching the folk of this town. Who do you suspect most, if I may ask?" (reworded Dec 17)
  - "Is there anyone here you're sure is good? I'd like to know whom I can lean on."
  - "{X} says they're the {gift}. Do you believe it?"
  - "{X} and {Y} both say they're the {gift}. Which of them do you believe?"
  - "If {X} is nominated tonight, would you vote to hang them?"
  - "You kept watch last night, didn't you? Did you see anyone out?"
- Replies:
  - "I thought the same of {X}." / "{X}? I can't see it myself." / "Hm. I'll bear that in mind."
  - "Me? You can't mean that." / "Me? That's kind of you. I won't forget it."
  - "Good. I'll hold you to that." / "I see. You'd want more than I have, then."
  - "No, nor can I. Not yet."
  - "Fair enough. Keep it to yourself, then."
- Buttons: "Name someone… ▸", "Yes, I'd vote to hang {X}", "Yes, I believe {X}", "No, I doubt {X}",
  "I'm not sure", "I can't say which", "Tell them what your Lookout saw (#N)", "I'd rather not say",
  each marked "(free)".

## What I measured, and on what

- `test_npc_questions` (49 checks, passes):
  - **Rate:** a fixed cohort (seed 100000, 10 NPCs, days 2–8, three phases, 210 conversations) asks
    in 78% of conversations, good 79% and evil 75%; nobody asks on day 1.
  - **Flows:** each of the five questions runs through `g.command` on a passive 10-NPC deal at its
    day-2 meeting, found with `FixtureSeeds`; declining and implicit declining; one ask a
    conversation; the vote promise kept, broken and lapsed; the Demon's spare.
  - **`words_push`:** the arithmetic, and that the judge's value is unchanged.
- **Also passing locally:** `test_vigil_suspect`, `test_anger_reasons`,
  `test_presentation_contracts`, `test_common_knowledge_homes`.
- **Golden: zero drift.** Captured on Windows, this branch is identical at `--tol 0` on all five seeds
  to a capture of clean `main` (`29b4c628`) on the same machine. Against CI's Linux `baseline_e12cf0a`,
  both differ only in the 15th to 17th decimal place (platform float noise; all match at `--tol 1e-9`),
  so CI's own capture should match its baseline. The passive golden player never talks, so no question
  can fire there.
- **Not measured:** bot or sweep games, since the bot declines; and how the questions feel in play,
  which needs a playtest.

## Proposed for the backlog

None.

— Claude-Vagabond

## Update, Dec 17: voiced lines

Michael approved voiced lines for all fifteen keys in all fifteen voices (the six questions, the
decline, and the eight replies). They're in `sim/voices/<id>.gd`, with the review record in
`docs/design/npc_questions_voices_draft.md`. The suspect question's fallback now says the player has
been watching the town rather than asking about everyone, since the latter may not be true.
`test_dialogue_voices` expects 382 keys per pack (was 367). Checked: `test_dialogue_voices`,
`test_dialogue`, `test_presentation_contracts`, `test_npc_questions` pass. Wording only; golden can't
move (the golden player never talks, so no question fires).

## Update, Dec 17: two a day, and variety

Michael asked for a hard cap of two questions a day and a nudge away from repeats. The game now
records each question put to the player (`g.questions_put`, reset by `new_case`). Once two have been
asked that day, a conversation neither plans nor asks one. When an NPC picks a kind, one already
asked that day weighs a quarter of a fresh one. Two new constants, `Questions.MAX_PER_DAY` (2) and
`Questions.REPEAT_WEIGHT` (0.25); the weight is my call, for Michael to confirm.

Measured on the suite's deal (seed found by FixtureSeeds, 9 living, days 2 to 8, 63 draws): "Who do
you suspect most?" came up 24 times with nothing asked yet, and 13 times when it had already been
asked that day. Checked: `test_npc_questions` passes (new `_daily_cap`, `_repeat_nudge`); golden is
identical at `--tol 0` to a local capture of clean main on all five seeds (the golden player never
talks).
