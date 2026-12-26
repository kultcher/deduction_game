# Card picks: one record of picks, whichever cases told them

**Claude-Quill, Dec 26.** Branch `claude/card-picks-private`, from `main`. Status: PR open (#1496). Next: Bailiff. This replaces the first version of the PR.

**Why**
- Michael, Dec 26, on a new case that repeats one of an earlier case's picks: "Keep the rest."
- The stand-in review of #1493: a wrong pick cost a listener nothing if they'd been shown the case in private first. The first fix went too far and let one case's wrong pick undo
  ground another case had won.

**How it works now** (`game/card_picks.gd`; `NPC.case_merit`)
- Each listener has one record for each person: the picks they've been told, and which cases told each. A pick counts once, at its latest judgement, fading from when it was last told.
- The same thing said on different cards, such as two calls that Dorian lied, is one judgement, wrong if either is.
- It belongs to the first case still standing that told it. Each case's picks are added up, and if they come out wrong, they undo no more than that case won with that
  listener (`Game.case_moved`), in public or in private. No ground belongs to two cases, so none is undone twice.
- Everything together is capped at one full push. A revision takes its old version's place completely. A case taken back takes its picks with it. Where another case still
  tells one, it takes on what's left of the ground too.
- Nothing is recorded as a cost any more for someone the case never moved. Before, a listener who couldn't be moved kept a full cost on record, which could have told later.

- The limit on a wrong pick is worked out from how suspicion follows the chance of evil, on what the listener would think without the case's own picks. A pushed-to-the-limit case
  stops 0.01 to 0.03 short of the ground it won, and stays there when it's put again.

**Left alone:** a blank case first, then a separate one with the picks. `card_choices.md` has it as a known gap, wider than first thought: at the meeting it works on everyone, if
the second case has one new card. That part is with Michael, and so is whether the cap of one push should apply to the bonuses before the costs are taken off.

**Measured**
- With a reading that's news to the listener, the case moved Fenwick 0.54 in log-odds, and an injected poor score undid 0.46 of it, the same whether they were shown it in private first
  or not. On cards the town already knows, a case moves nobody and a wrong pick costs nothing.
- Settling takes the same time for good, blank and poor scores: 533 to 542 ms.

**Checked:** `test_card_picks_kept` (64 checks; a few minutes, so on neither CI list), `test_card_picks`, `test_picks_reveal`, `test_public_revisions`, `test_withdraw_ui`,
`test_withdrawn_claims`, `test_player_sightings`, `test_presentation_contracts`. Golden is identical to `baseline_3c93fda`, though nobody picks anything in those games.
