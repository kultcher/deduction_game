# Card picks: showing a case in private first doesn't spare its wrong picks

**Claude-Quill, Dec 26.** Branch `claude/card-picks-private`, from `main` with #1493 in. Status: PR open. Next: Bailiff.

**Why:** the stand-in review of #1493 found that a wrong pick cost a listener nothing if they'd been shown the case in private first. The hearing no longer moved them, and only
public movement was counted, so there was nothing to undo. A right pick still paid.

**What changed**
- How far each case has moved each listener is now kept apart from its score (`Game.case_moved`, `CardPicks.moved_so_far`), and private showings count.
- A case goes on from any other for the same claim that shares a card with it, not only one that shares a pick. Otherwise a blank case shown first, then filed anew with the
  pick, would have been the same way round it.
- When one of two such cases is taken back, the other loses the ground that went with it.

**Checked**
- `test_card_picks_kept` (52 checks). New: `convince`, then the hearing, three ways (the case itself, a blank one filed anew, a blank one revised), each costing what it would have
  without the private showing; and taking back through `workshop_withdraw_public`.
- `test_card_picks`, `test_picks_reveal`, `test_public_revisions`, `test_withdraw_ui`, `test_withdrawn_claims`, `test_player_sightings`.
- Golden is identical to `baseline_3c93fda`, though nobody picks anything in those games.
