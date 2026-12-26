# Card picks: the limit on a wrong pick follows every kind of revision

**Claude-Quill, Dec 26.** Branch `claude/card-picks-limit`, from `main` with #1489 in. Status: PR open. Next: Bailiff.

**Why:** the stand-in review of #1489 found one rare way left for a wrong pick to undo more than the case had done, and two things to check. Both of those were real.

**What changed** (`game/card_picks.gd`)
- **A version that argued the other way, or about something the picks don't score,** is no longer skipped when working out how far the case has moved someone. A case now keeps one running
  total for each listener, toward evil or toward good. A version about someone else starts it again.
- **Taking a case back** clears what it had done to each listener, so a smaller case filed later can't undo more than it did itself.
- **A revision shown in private** isn't scored, but the ground it loses or wins now counts when it's put to the town.
- **An old card id** is looked up with `GameBoard.receipt_by_number`, since profile cards have negative numbers.

**Not changed:** a case filed anew with one of an earlier case's picks still stands in for all that case earned or cost. Bailiff has put that to Michael.

**Checked:** `test_card_picks_kept` (46 checks; the profile card lookup has none), `test_card_picks`, `test_picks_reveal`, `test_public_revisions`, `test_withdrawn_claims`, `test_withdraw_ui`. Golden is identical to `baseline_3c93fda`.
