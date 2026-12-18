# Taking stock at the meeting (NPC questions, stage 2b)

Claude-Vagabond, Dec 17. Base: `claude/vagabond-taking-stock` at `f40fc0eb` (PR #1072), so this PR
merges after #1072 (which merges after #1068). **Status:** PR open; CI to run; Codex was out of
usage when this opened, so its review comes later. **Next actor:** Bailiff, after #1072 merges;
Michael, for the draft wording below.

## What changed and why

Stage 2b of `docs/design/npc_questions.md`, as Michael decided it on Dec 17 (that note's "Decided for
taking stock", and the new "Built in 2b").

- `sim/taking_stock.gd`: the meeting beat. From the second hanging on, the meeting takes stock of
  yesterday's hanging after the testimony: up to three speakers (the clearest view, the clearest
  opposite one, one more if near certain) say what they make of it and the count; the room strip shows
  where everyone else stands. A listener who reads it as a speaker does warms to that speaker, as with
  an accusation (Michael, Dec 17). Logged as `stock_beat`.
- `game/game_meeting.gd`: runs the beat between the testimony and the floor opening, and takes the
  player's "agree" / "disagree": a statement on every listener's credibility record, and rapport up or
  down by each listener's own reading. Any other meeting verb keeps quiet (cleared too on the present
  and nominate path in `game/game.gd`). Logged as `player_stock`.
- `ui/main_actions.gd`: "Agree: X was one of them" / "Disagree: X was innocent" while the beat waits.
- `tools/test_taking_stock.gd`: beat checks (target, speakers, room strip, agree, keeping quiet). The
  main deal's search now also needs yesterday's hanging to be the second or later; the evil checks
  forget the stance the beat already fixed that day.

## Golden

The golden player is passive and never answers, but the beat itself moves trust, so golden moves
wherever a seed reaches a meeting the day after its second hanging. CI's capture decides; if it
moves, the re-baseline comes from CI's Linux capture in a follow-up commit on this PR.

## Wording (approved by Michael, Dec 17)

- Room-strip heading: "What the town makes of X's hanging:"
- Room strip: "One of them, I'd say." / "Hard to say." / "Innocent, I fear." (voiced lines to follow)
- Narration: "The talk turns to X's hanging." and "You tell the town you believe X was one of them /
  was innocent."
- Prompt: "Say where you stand: 'agree' if X was one of them, 'disagree' if X was innocent. Anything
  else, and you keep your counsel."
- Buttons: "Say X was one of them" / "Say X was innocent"

## Small calls made on Michael's behalf

- Only yesterday's hanging is taken stock of, and only from the second hanging (a single hanging
  says little about the count).
- The player's public answer reuses the private rapport sizes (`AGREE_BONUS`, `CONTRADICT_DROP`) and
  the statement weight on the record; it pushes no one's view, unlike the private answer.
- No new constants.

## Measured

Parse checks on every changed script. `test_taking_stock` run locally once (see the PR for the
result). Nothing else run locally, as Michael asked (Dec 17): CI runs the suites.
