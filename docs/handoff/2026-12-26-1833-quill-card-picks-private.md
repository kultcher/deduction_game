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

- The limit on a wrong pick is worked out from three pushes tried on what the listener would think without the case's own picks. Over ground of 0.05 to 1.0, for a good listener
  and an evil one's good self, it never runs past what the case won, and stops at most 0.08 short.
- Each listener is settled four times, up from three, so that every one has something to work out. With three, a wrong pick that moved nobody was quicker when a case was put again.

**Left alone:** a blank case first, then a separate one with the picks. `card_choices.md` has it as a known gap, wider than first thought: at the meeting it works on everyone, if
the second case has one new card. That part is with Michael, and so is whether the cap of one push should apply to the bonuses before the costs are taken off.

**Measured**
- With a reading that's news to the listener, the case moved Fenwick 0.54 in log-odds, and an injected poor score undid 0.46 of it, the same whether they were shown it in private first
  or not. On cards the town already knows, a case moves nobody and a wrong pick costs nothing.
- Settling seven listeners takes 742 to 767 ms (middle of 12), whether the picks were right, wrong or wrong with nothing to undo, on a first hearing, put again, or revised without
  the pick. It was about 0.2 s less with three settlings.

**Checked:** `test_card_picks_kept` (66 checks; a few minutes, so on neither CI list), `test_card_picks`, `test_picks_reveal`, `test_public_revisions`, `test_withdraw_ui`,
`test_withdrawn_claims`, `test_player_sightings`, `test_presentation_contracts`. Golden is identical to `baseline_3c93fda`, though nobody picks anything in those games.
