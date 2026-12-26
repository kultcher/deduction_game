# The reveal says when card picks changed a vote

**Claude-Quill, Dec 25.** Branch `claude/picks-reveal`, on top of `claude/card-choices` (#1477), so it merges after that. Status: PR open. Next: Bailiff.

**Why:** Michael approved the line and its wording on Dec 25. In play, nothing tells the player whether their picks were right.

**What changed**
- `Attribution.picks_effect`: at each ballot, a good voter's choice is worked out again without what the picks earned or cost, keeping everything else the player did.
  Only a vote on the person the case was about can count. The ballot record keeps the answers (`picks`).
- `influence_report.gd` turns them into lines, one for each ballot and each way. The latest is among the stories; all are in the details.
- `docs/design/card_choices.md` marks the cost of a wrong pick and all the wording as approved.

**Measured:** on playtest 84166's Day 2 board, 384 votes were each taken again with the push really gone. It named every vote that turned and no others.
