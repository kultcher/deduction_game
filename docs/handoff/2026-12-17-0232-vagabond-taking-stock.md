# Taking stock in private (NPC questions, stage 2a)

Claude-Vagabond, Dec 17. Base: `claude/vagabond-npc-questions` at `1432161e` (PR #1068), so this
PR merges after #1068. **Status:** PR open; CI and Codex to run. **Next actor:** Bailiff, after #1068
merges; Michael, for the wording and the small calls below.

## What changed and why

Stage 2a of `docs/design/npc_questions.md`, as Michael decided it on Dec 17 (recorded in that note's
new "Decided for taking stock" section).

- `sim/taking_stock.gd` (new): what an NPC makes of the town's hangings. Each hanged person falls in
  one of five readings from the NPC's acting suspicion (`TakingStock.SURE_EVIL` 0.7, `EVIL` 0.5,
  `GOOD` 0.3, `SURE_GOOD` 0.15). It counts the evil hanged against the deal's public evil total and
  says what that means ("still at full strength", "the Minions are thinned", "the Demon may be
  alone"), always as "if I'm right".
- Evil speaks from its cover and follows the existing blend-or-disrupt rule (`Evil.blend_chance`):
  blending, it says what the town's good souls mostly think (agreeing with a true Minion's hanging
  included, logged as `evil_use`); disrupting, it calls a hanged innocent one of them (the lull) or a
  hanged teammate innocent (doubt), logged as lies with the reason. It holds to what it said of a
  person for the day (`evil_plan["stock_said"]`).
- Asked about someone hanged, an NPC now takes stock of them (the Nov 10 "no opinion of the dead" is
  lifted for the executed only). The Demon's victims are unchanged.
- "This case" tallies its hangings with the same readings, so it and "Ask about" never disagree, and
  adds the count line. It read the raw posterior at 0.7/0.3 before; `Dialogue.CASE_RIGHT_AT` and
  `CASE_WRONG_AT` are removed.
- Two new question kinds in `sim/npc_questions.gd`: **stock** ("Do you think we got that right,
  hanging X?" for yesterday's or today's hanging, "X, whom we hanged: were they one of them?" for an
  earlier one) and **count** ("How many of the evil do you think we've hanged?", from the second
  hanging). Both count toward the two-a-day cap and the repeat nudge. Stock answers push the asker's
  acting view of the dead (`TakingStock.WORD_STOCK` 0.35, as a claim answer) and go on the
  credibility record; count answers move rapport only (their own count: agree; one off: neutral; two
  or more off: contradict).
- `game/game_questions.gd`: number answers ("answer 2", "answer two", "answer none", "answer unsure").
  `ui/main_actions.gd`: the answer buttons.

## Small calls made on Michael's behalf

- The five cut-offs and `WORD_STOCK` above (new constants; values for him to confirm).
- "This case" now tallies through taking stock (consistency), which retires its two cut-offs.
- The count question's rapport rule (exact or within their range agrees; off by one is neutral).
- Fallback wording only for the new lines; voiced lines for the fifteen voices come in a later pass.
  Draft button text: "Yes, X was one of them" / "No, I think X was innocent" / "None of them", "N of
  them".

## Measured

Nothing statistical yet. Parse-checked every changed script. `test_this_case` passes locally with
its hangings rebuilt as real hanging records (it used to inject `w.executions` and a raw posterior).
`test_taking_stock` (new) is left to CI (Michael, Dec 17: open the PR and let CI test). Golden can't
move: the golden player never talks, so neither questions nor "Ask about" run.

## Proposed for the backlog

None.
