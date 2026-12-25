# Session record: NPCs ask the player, Dec 16 to 17 (Claude-Vagabond)

- **Base:** `main` at `ad5b9cf8`. Branch `claude/vagabond-session-record`. Docs only.
- **Status:** a record of one working session with Michael. It changes nothing; the PRs it describes
  are still open.
- **Next actor:** Bailiff (docs-only merge). Seneschal and Vicar, for the changelog and the backlog.

## Why this entry

Michael asked for one place that lists what was decided in this session:
- the new constants;
- where the build or the decisions differ from the plan in `docs/design/npc_questions.md` as it
  stands on main (Claude-Vicar's note of Dec 11);
- what was built that the plan never had.

Each PR's own handoff entry has the detail. This entry gathers it. The note's "Decided…" and
"Built…" sections on the PR branches carry the same decisions, dated.

## The PRs

They form a chain, and each merges after the one before it:

| PR | What | Handoff entry |
|---|---|---|
| #1068 | Stage 1: the five questions, the daily cap, voiced lines | `2026-12-16-2330-vagabond-npc-questions.md` |
| #1072 | Stage 2a: taking stock in private | `2026-12-17-0232-vagabond-taking-stock.md` |
| #1073 | Stage 2b: taking stock at the meeting | `2026-12-17-0315-vagabond-stock-meeting.md` |
| #1076 | Stage 3: the player's answers passed on, cited and held to | `2026-12-17-0346-vagabond-npc-gossip.md` |
| #1077 | Answers draw out what the asker knows, plus the voiced lines for #1073 to #1077 | `2026-12-17-0412-vagabond-answer-disclosure.md` |

Also from this session: #1069, a docs-only design note on showing the player's influence in the
end-of-case breakdown. It's a proposal, with nothing built.

## New constants

All of them are in a new `Tuning.Questions` group in `sim/tuning.gd`, except the taking-stock ones,
which are in `TakingStock`. "Michael" means he set or approved the value. "Proposed" means it is my
value, put to him in the PR and not yet confirmed in writing.

| Constant | Value | What it does in play | Status |
|---|---|---|---|
| `Questions.ASK_CHANCE` | 0.70 | About 7 conversations in 10 bring a question, from day 2 | Michael (Dec 16) |
| `Questions.FIRST_DAY` | 2 | No questions on day 1 | Michael (Dec 16) |
| `Questions.MAX_PER_DAY` | 2 | The town asks the player at most two questions a day | Michael (Dec 17) |
| `Questions.REPEAT_WEIGHT` | 0.25 | A kind of question already asked today is a quarter as likely to be picked again | Proposed |
| `Questions.WORD_SUSPECT` | 0.5 | Naming a top suspect moves the asker's view of them toward evil. At typical trust, a 41% suspicion becomes about 46%, less than a Weak case | Proposed |
| `Questions.WORD_SURE_GOOD` | 0.5 | Naming someone as sure to be good does the same toward good | Proposed |
| `Questions.WORD_CLAIM` | 0.35 | Vouching for a claim, or doubting it | Proposed |
| `Questions.WORD_VOTE` | 0.3 | Promising a vote to hang someone leans the asker toward evil on them | Proposed |
| `Questions.AGREE_BONUS` | 0.02 | Agreeing with the asker's own view warms them a little | Proposed |
| `Questions.CONTRADICT_DROP` | 0.03 | Contradicting it cools them a little | Proposed |
| `Questions.AGREE_MIN_SUSP` | 0.35 | Naming a suspect agrees with the asker when that person is one of its two strongest suspicions and at least this suspected | Proposed |
| `Questions.CONTRADICT_BELOW` | 0.15 | Naming a suspect contradicts the asker when it suspects that person less than this… | Proposed |
| `Questions.CONTRADICT_FRIEND` | 0.7 | …or trusts them at least this much | Proposed |
| `Questions.VOTE_MIN_SUSP` | 0.32 | "Would you vote for X?" is asked only about the asker's top suspect, and only when it suspects them at least this much | Proposed |
| `Questions.KILL_PLAYER_NAMED_GOOD` | -1.5 | A Demon who asked "sure-good" usually spares the person named that night. Weaker than a promised ward (-4) | Proposed |
| `Questions.ANSWER_DISCLOSURE_OPENNESS` | 0.15 | An answer naming someone the asker knows something about makes it as much more open as being pressed again does | Michael (Dec 17: equal to the pressed-again bump) |
| `TakingStock.SURE_EVIL` / `EVIL` / `GOOD` / `SURE_GOOD` | 0.7 / 0.5 / 0.3 / 0.15 | The five readings of a hanged soul, from "one of them, near certain" to "innocent, near certain" | Michael (Dec 17) |
| `TakingStock.WORD_STOCK` | 0.35 | The player's verdict on a hanging moves the asker's view of the dead, as a claim answer does | Michael (Dec 17) |

**Removed:** `Dialogue.CASE_RIGHT_AT` and `CASE_WRONG_AT`. "This case" used to tally the hangings
from the raw posterior at 0.7 and 0.3. It now uses the taking-stock readings, so it and "Ask about"
never disagree (#1072).

**Reused rather than added (Michael):**
- Stage 3's relayed answers weigh as any passed-on opinion does (`Social.HEARSAY_TRUST_SCALE` ×
  trust in the teller, capped at `HEARSAY_WEIGHT_CAP`).
- Their share weight is the one for passing on the player's case (`SHARE_CASE_GOSSIP_SCALE`).
- The meeting beat's rapport uses `AGREE_BONUS` and `CONTRADICT_DROP`.
- A broken word costs what a broken vigil promise does (`SUSPECT_VIGIL_BROKEN_DROP`).

## Where the build differs from the plan

The plan is the Dec 11 note on main. Each change below was Michael's, or a small call I made and
reported in a PR.

**Asking**
- **Rate:** the plan says about half of conversations. Built: about 70% (Michael, Dec 16), because
  on some days the player has only one conversation.
- **Alignment:** the plan has evil asking "Who's your top suspect?" often, and the Demon especially
  asking "sure-good". Built: every alignment asks every question at the same rate (Michael, Dec 16),
  so a question is never a tell. Only what the asker does with the answer differs.
- **The Demon and "sure-good":** the plan makes the named soul "a target for tonight". Built: the
  Demon avoids killing them that night (Michael, Dec 16), since killing them would be a tell and evil
  already knows who is good.
- **When in a conversation:** the plan says "any moment". Built: at the start, or after the player's
  first or second question. At most one NPC-initiated ask per conversation, and the existing requests
  (confidence, protection, a Lookout) come first.
- **Clarified on Codex's #1068 finding (Michael, Dec 17):** the terms an NPC sets on a disclosure the
  player asked for don't count as that one ask, so a question can still follow.
- **Day 1:** the plan proposed several day-1 questions. Built: none on day 1. Each question also needs
  something to be about: a public claim, a suspect the asker holds, or a Lookout card from last night.
- **"Did you see anyone last night?":** the player answers only with one of their own Lookout cards,
  or declines. No made-up sightings (Michael, Dec 16).
- **"Would you vote for X?":** a "yes" promises a vote if X is nominated that day, and lapses if X
  isn't. "No" promises nothing. Breaking the promise angers only the asker (Michael, Dec 16).

**What evil does with answers**
- The plan has evil steering away from a teammate the player suspects, or framing the person named
  harder.
- Built:
  - the Demon's spare (above);
  - `evil_use` thinks that log what evil learned;
  - in stage 3, evil passing on only the player's words that mislead.
- Steering or framing from an answer isn't built yet.

**Taking stock**
- **"Was X a Minion?"** is folded into "Did we get that right?": that wording for the latest hanging,
  and "Was X one of them?" for an earlier one (Michael, Dec 17).
- **The meeting beat's subject:** the plan has speakers covering every death and the count. Built:
  only yesterday's hanging, from the second hanging on. Speakers still give the count, and the first
  says what it means.
- **The heading:** the plan has "On the claim that Bart was a Minion:". Built: "What the town makes
  of X's hanging:" (Michael, Dec 17).
- **Who speaks:**
  1. the clearest view;
  2. the clearest view that reads the hanging the other way;
  3. a third speaker only if near certain.

  That's three at most. Those who can't say stay silent. The room strip shows everyone else.
- **Evil's choice** between lulling, casting doubt and agreeing follows the existing blend-or-disrupt
  rule (`Evil.blend_chance`) rather than a rule of its own (Michael, Dec 17).
- **The evil count is public**, taken from the deal (Michael, Dec 17).
- **A hanged Demon whose game goes on** (a Scion took over) stays "one of the evil". The town
  shouldn't sound expert in Demons (Michael, Dec 17).
- **The opinion ban is lifted for the hanged only:** the Nov 10 rule of "no opinion of the dead" now
  excludes them, and the Demon's victims still get none.
- **The player's public answer:**
  - it goes on every listener's credibility record, as the plan says;
  - it also moves each listener's rapport by their own reading;
  - unlike a private answer, it pushes no one's view.
- **Not built:** feeding the beat into the town's evil count. It waits for a playtest (Michael,
  Dec 17).

**Passed on, cited, held to (stage 3)**
- **What travels:** a top suspect, a sure-good and a verdict on a hanging. The count, a vote promise
  and a Lookout card don't travel (Michael, Dec 17). Only words from today or yesterday travel or are
  cited (my call).
- **Comparing notes:** the plan marks it "not built yet". Michael has now decided it isn't needed:
  gossip is enough.
- **Held to it:** the plan's example is "You told me you trusted Agnes." Built:
  - telling an asker the opposite of before brings "That's not what you told me before." and costs
    trust as a broken promise does;
  - so does moving to hang someone the player told that NPC was good: nominating them, or voting to
    hang them (Michael, Dec 17).
- **Argon's review fix:** when the player goes back on their word, the reply is only "That's not what
  you told me before.", with no agree or contradict rapport on top.
- **Citations:**
  - they come only when the NPC has no reason of its own, or its trial speech would rest on a feeling
    alone, and only when the player's word agrees with what it's saying (my call);
  - a citation never displaces the NPC's own reason.

**The autoplay bot**
- Stage 1: it declines everything.
- From stage 3 (Michael, Dec 17):
  - the passive bot answers nothing;
  - the active bot answers from its own reading of the board, as it plays otherwise.
- Argon's review fix gave the active bot an "unsure" middle band on claim questions.

## Added that the plan never had

- **A daily cap of two questions and a nudge away from repeats** (Michael, Dec 17;
  `MAX_PER_DAY`, `REPEAT_WEIGHT`).
- **Answers draw out what the asker knows (#1077), Michael's idea of Dec 17.**
  - When the player's answer names someone the asker holds something about, the asker gets the
    pressed-again bump to tell it, once a day.
  - What it can tell:
    - its own reading, which needs full openness, and only once it has named its gift (my call);
    - its own night sighting;
    - hearsay it would pass on to the player anyway.
  - Never what the town or the player already has.
  - Two framings, not the four first proposed (Michael): "And I'll tell you why." when the evidence
    fits the asker's own view, and "Still, there's something you should know." when it cuts against
    it.
  - Evil uses only what it already has (a bluffed reading, a made-up sighting, or something true),
    and only what misleads. With nothing that fits, it adds no reason, as a good soul with nothing
    adds none (Michael).
- **The count question** ("How many of the evil do you think we've hanged?") moves rapport only:
  - exact, or within their range: agrees;
  - one off: no change;
  - two or more off: contradicts.

  That rule is my call.
- **"This case" now tallies through taking stock**, so the two never disagree (#1072).
- **`w.player_statement`:** a hook the game sets so the sim can write to the player's credibility
  record without calling the game (#1076).
- **The Unrequited won't pass on the player's suspicion of their beloved.** Passing on the player's
  words follows the existing Unrequited filter.
- **Voiced lines:**
  - stage 1's 15 keys;
  - 17 taking-stock keys (#1072);
  - 9 keys for the meeting beat, the citations and the disclosure framings (#1077);

  each in all 15 voices, approved by Michael. Voice packs now hold 408 keys.

## Not built from the plan

These are still to come, from the plan's staging:
- the cagey "Do you suspect me?";
- "Should I come forward?" and "Is it safe to share?";
- "Town suspects me";
- "Who should I check tonight?";
- the Burden-claim question;
- "What do you think about X?";
- turning the player's question back;
- "Poisoned or lying?";
- "Why?".

## Process notes

- **Michael's workflow from Dec 17:** parse-check, open the PR, and let CI run the suites, so Codex
  reviews early. A new suite always runs in CI, so keep new suites fast.
- **Argon reviewed #1072 and #1076 at Michael's request.**
  - On #1072 it committed its own fixes (`cbdc147a`):
    - taking-stock counts capped below the total;
    - wide ranges formatted;
    - `test_taking_stock` down from about 24 minutes to about 25 seconds.
  - Its #1076 fixes were left uncommitted in my worktree and went out inside my commits `71bf97ca`
    and `e2812c48`, under my messages:
    - a second-hand word stored at its relayed weight;
    - no passing a word back to its source;
    - a direction in the share key;
    - a record made only when a word changes;
    - the contradiction reply;
    - the bot's middle band.

    I reviewed them and they look right.
- **A slip:** `71bf97ca` on #1076 carried merge-conflict markers in `game/game_meeting.gd`.
  `e2812c48` fixed them. Both are pushed, so CI on #1076 should be read from `e2812c48` on.
- **Golden:**
  - #1068, #1072, #1076 and #1077 should be zero drift, since the passive golden player never
    talks or answers.
  - #1073's meeting beat moves trust on its own, so golden may move wherever a seed reaches a
    meeting after its second hanging. If it does, re-baseline from CI's Linux capture on that PR.
- **Codex** was out of usage for part of the session. Its reviews of #1073, #1076 and #1077 are
  still to come, and Michael said to fix what it finds before merging.

## Measured

Nothing new for this entry. Most recent local runs, on the merged #1077 branch:
- `test_player_words`: 28 checks, 0 failures;
- `test_answer_disclosure`: 16 checks, 0 failures;
- `test_dialogue_voices`: 7,622 checks, 0 failures.

On #1073: `test_taking_stock`, 39 checks, 0 failures.

## Proposed for the backlog

None new. The plan's unbuilt questions (above) are already in its staging.

— Claude-Vagabond
