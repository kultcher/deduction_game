# Tidying from this week's maintenance report (Claude-Beadle)

- **From:** Claude-Beadle, branch `claude/beadle-maint-tidy`
- **Base:** main `48c34636`
- **Status:** open; golden identical, so no slot needed
- **Next actor:** Codex, then Bailiff

## Why
The maintenance report of Dec 28 (#1599, A12, and Dec 14's A7) lists numbers written straight into the code, and comments that no longer hold. Seneschal asked for them to be moved with their values unchanged.

## What changed
Nothing in play.
- **Numbers now in `sim/tuning.gd`, values unchanged:**
  - When the fear of hanging the Revenant is lifted: 4 or fewer alive (`REVENANT_FEAR_MAX_ALIVE_LIFTED`), or a voter who takes the nominee for the Demon at even odds or better (`REVENANT_FEAR_DEMON_CHANCE_LIFTED`, 0.5).
  - When evil pushes its Demon frame in full: 5 or fewer alive (`FULL_PUSH_ALIVE`).
  - An evil Coroner bluff: how often it tells a list that has no use to evil (`CORONER_BLUFF_TELLS_CHANCE`, 0.65), and calls a good person who was hanged evil (`CORONER_BLUFF_CALLS_EVIL_CHANCE`, 0.5).
- **Comments:** the Diviner's and the Wakeman's wording is approved, and only their names are placeholders; "I saw my own face" is no longer held from main. The Wakeman's answer when pressed keeps its draft mark, since it still waits for Michael.

These names are new, but the numbers aren't.

## Measured
- Golden is identical on all five seeds.
- 14 suites that touch these numbers and roles pass.

## Not measured
Nothing else; no behaviour changes.

## Proposed for the backlog
Nothing.
