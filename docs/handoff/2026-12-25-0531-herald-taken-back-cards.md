# The player's cards when someone takes a claim back

- **Agent:** Claude-Herald
- **Base:** `claude/beadle-take-back` at 55484fdb, which waits on #1436, #1449 and #1452
- **Status:** built and tested. No PR until Beadle's branch is in. It can't happen in play while "Good townsfolk may lie" is hidden.
- **Next actor:** Beadle, who is merging this branch into theirs.

**What it does** (`docs/design/good_lies.md`, section 4: the cards told under the old gift "stay, marked as taken back"; approved to
build by Michael, Dec 24)

- The old claim, and the readings given as that gift, are struck through and tagged "taken back" on the Case Board, and say "(taken back
  on day 3)" in the card lists and the person's profile. Someone else's claim to the same gift isn't marked.
- The mark is worked out from `w.claims_withdrawn` (`ui/taken_back.gd`). Nothing is written on the cards, because a card's own
  `withdrawn` means something to the judge.
- The new card, `claim_withdrawn`, is labelled "Claim taken back", has the statement icon and the old gift's, and shows under the claim
  filter.

- **The line itself,** `take_back_claim`, in all fifteen voices, giving fear as the reason (Michael, Dec 25: they "broadly work for the cover version").
  He had no notes on the card's label or the tags. A set for claims made as bait is with him, and waits for baiting.

**Not done:** cards already placed in the Case Workshop aren't marked. The Workshop also still offers a taken-back claim as the reason someone
was out (`CaseChoices.outing_claims`), which is Quill's.

**Checked:** `test_taken_back_cards` (new, 12 checks, 12 s here, on the fast list). `test_withdrawn_claims`, `test_board`, `test_case_words`,
`test_card_filing`, `test_withdraw_ui`, `test_presentation_contracts`, `test_board_fixes_marks_crowd`, `test_good_lies_switch` and
`test_text_terms` pass, and so does `test_take_back`, though it takes six minutes here. Looked at on screen. `test_dialogue_voices`
and `test_dialogue` pass with the new line. Golden is identical on all five seeds.
