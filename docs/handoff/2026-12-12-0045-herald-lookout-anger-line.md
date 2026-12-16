# One anger line for a broken Lookout, naming the block

**Claude-Herald** · base `f9c2b8ef` (main) · branch `claude/lookout-anger-line` · status: PR open ·
next actor: Bailiff (review, merge)

Michael's Dec 12 decision (via Seneschal): one unified line for a broken Lookout promise, saying
where, whatever the player did that night instead. He approved the revised lines with `{block}`.

## What changed

- `game/game_conversation.gd` `_settle_offers`: when a Lookout promise is broken, the grievance
  is tagged with the promised block (`Mind.tag_grievance`, `{"block": …}`). The trust reason
  string is unchanged ("the Demonologist broke their word (vigil)"), so the trust log reads as
  before.
- `sim/mind.gd` `anger_reason`: a broken-vigil grievance that knows its block speaks as
  `broke_lookout` with `{block}` (e.g. "the Square"). Plain form: "You promised to watch
  {block}, and you didn't." A grievance without a block keeps the old "You promised me a
  lookout…" line. A broken ward is unchanged.
- `anger_broke_lookout` in all 15 voices, exactly as approved.
- Tests: `test_anger_reasons` (the block-named line, every voice, 18 plain forms),
  `test_vigil_suspect` (a real broken trade Lookout names the suspect's block),
  `test_dialogue_voices` (349 keys).

## Measured

- `test_anger_reasons`, `test_dialogue_voices`, `test_vigil_suspect`: pass.
- Golden against `BASELINE` at `--tol 0`: see the PR. The autoplay player doesn't make Lookout
  promises, so the capture is expected to be identical.

## Proposed for the backlog

None.
