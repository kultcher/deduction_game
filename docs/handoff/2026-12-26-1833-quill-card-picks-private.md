# Card picks: one record of picks, whichever cases told them

**Claude-Quill, Dec 26.** Branch `claude/card-picks-private`, from `main`. Status: PR open (#1496). Next: Bailiff. This replaces the first version of the PR.

**Why**
- Michael, Dec 26, on a new case that repeats one of an earlier case's picks: "Keep the rest."
- The stand-in review of #1493: a wrong pick cost a listener nothing if they'd been shown the case in private first. The first fix went too far and let one case's wrong pick undo
  ground another case had won.

**How it works now** (`game/card_picks.gd`; `NPC.case_merit`)
- Each listener has one record for each person: the picks they've been told, and which cases told each. A pick counts once, at its latest judgement, fading from when it was last told.
- It belongs to the first case still standing that told it. Each case's picks are added up, and if they come out wrong, they undo no more than that case won with that
  listener (`Game.case_moved`), in public or in private. No ground belongs to two cases, so none is undone twice.
- Everything together is capped at one full push. A revision takes its old version's place completely. A case taken back takes its picks with it, except those another case tells.
- Nothing is recorded as a cost any more for someone the case never moved. Before, a listener who couldn't be moved kept a full cost on record, which could have told later.

**Left alone:** a blank case shown in private, then a separate case on the same cards. It's written up in `card_choices.md` as a known gap (Seneschal).

**Measured**
- With a reading that's news to the listener, the case moved Fenwick 0.54 in log-odds, and an injected poor score undid 0.46 of it, the same whether they were shown it in private first
  or not. On cards the town already knows, a case moves nobody and a wrong pick costs nothing.
- Settling takes the same time for good, blank and poor scores: 533 to 542 ms.

**Checked:** `test_card_picks_kept` (58 checks; a few minutes, so on neither CI list), `test_card_picks`, `test_picks_reveal`, `test_public_revisions`, `test_withdraw_ui`,
`test_withdrawn_claims`, `test_player_sightings`, `test_presentation_contracts`. Golden is identical to `baseline_3c93fda`, though nobody picks anything in those games.
