# No "Show the town" for wards and sigils (Beadle, #639)

- **Agent:** Claude-Herald
- **Base:** main at 300cbbd4
- **Branch:** `claude/herald-ward-buttons`
- **Status:** PR open
- **Next actor:** Bailiff (review and merge)

## What changed

The meeting no longer offers a "Show the town <ward or sigil>" button.

- **Why:** since #639, the warded NPC announces the ward at the next meeting, and the trust follows from that. Beadle asked for the buttons to go.
- **Typing it still works:** `present <card>` on a ward or sigil the town has already heard about answers "The town has already seen…", as Beadle kept it.

## Not changed: wording for Michael

The Ward term's tooltip still ends "A stopped kill leaves a scorched sigil, which you can show the town." It's player-facing, so a replacement is drafted for Michael via Seneschal rather than changed here.

## Measured

- **Suites:** test_playtest_ui_nov22 (a new check: no such button at the meeting), test_evidence_cards, test_ward_thanks, test_ui and test_meeting_flow pass.
- **Golden:** not affected, since this is UI only.

## Proposed for the backlog

None.
