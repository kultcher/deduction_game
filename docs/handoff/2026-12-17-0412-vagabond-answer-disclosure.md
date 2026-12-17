# The player's answers draw out what the asker knows

Claude-Vagabond, Dec 17. Base: `claude/vagabond-npc-gossip` at `07983d91` (PR #1076), so this PR
merges after #1076 (after #1073, #1072 and #1068). **Status:** PR open; CI to run. **Next actor:**
Bailiff, after #1076 merges; Michael, for the two framing lines.

## What changed and why

Michael's Dec 17 expansion of the private questions (recorded in `docs/design/npc_questions.md`,
"Decided: answers draw out what the asker knows").

- `sim/answer_disclosure.gd` (new). When the player's answer names someone the asker holds something
  about, the asker may tell it.
  - **What:** its own reading (once its gift is named to the player), its own night sighting, or
    hearsay it would pass on anyway.
  - **The chance:** its openness today plus `Questions.ANSWER_DISCLOSURE_OPENNESS` (0.15, the "pressed
    again" bump; Michael). A reading needs the full tier; a sighting or hearsay the partial one.
  - **The framing:** said after the reply, as one of two lines. "And I'll tell you why." when it fits
    the asker's own view; "Still, there's something you should know." when it cuts against it.
  - **Evil** tells only what misleads, from what it already has. It never makes anything up on the
    spot.
  - **Limits:** once a day per asker; never what the town or the player already has.
- `sim/npc_questions.gd`: answers return the facts drawn out. `game/game_questions.gd` puts them on
  the board.
- `sim/social_approaches.gd`: `tell_hearsay` split out of `gossip_item`, unchanged in behaviour.
- `sim/tuning.gd`: the new constant. `tuning_catalogue.md` is regenerated.
- `tools/test_answer_disclosure.gd` (new): 16 checks.

## Why the framing follows the asker's view

The first run read "Merrin? I can't see it myself. And I'll tell you why. I saw Merrin out…". The
framing had followed the player's word, so it backed a view the asker had just rejected. Michael's
four framings pair the evidence with the asker's own view ("I knew… when I learned", "I wouldn't
have thought…, but"), so the two lines now do too.

## Golden

This should leave golden unchanged. The passive golden player answers nothing, and `gossip_item`
behaves as before.

## Draft wording (Michael's)

"And I'll tell you why." / "Still, there's something you should know." These are fallbacks; voiced
lines can follow.

## Small calls made on Michael's behalf

- Readings are told this way only once the asker has named its gift. A reading would name it.
- Sightings and hearsay need the partial openness tier; readings the full one, as "ask gift".
- A reply with no view of its own takes "Still, there's something you should know."

## Measured

`test_answer_disclosure`: 16 checks, 0 failures (21 s locally). Parse checks on every changed script.
Nothing else run locally, as Michael asked: CI runs the suites.

## Voiced lines (Dec 17, follow-up commit)

Michael approved voiced lines for all nine keys from #1073, #1076 and this PR
(`docs/design/npc_questions_meeting_voices_draft.md`, with Odette's "since you asked" changed). They
are in all 15 voice files here, at the top of the chain, so the earlier PRs merge with their fallbacks
and need no change. `test_dialogue_voices`' key count goes from 399 to 408.
`test_dialogue_voices`: 7622 checks, 0 failures. `test_answer_disclosure`: passes.
