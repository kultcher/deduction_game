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

## The Ward tooltip (Michael's wording, Nov 29)

"Ward: Once per case, you chalk a warding sigil at someone's door. If the Demon attempts to kill them that night, the kill fails and you learn that the Demon came to that door."

- Seneschal capitalised "Demon" in Michael's wording.
- **Checked against the game:** when a ward stops a kill, the player is told directly at dawn. They get the narration "Your ward held at <name>'s door last night.", a headline, and a private scorched-sigil card. This PR doesn't touch any of that.

## The dawn cutscene names your ward (Michael, Nov 29)

- **Before:** when a ward stopped a kill, the dawn cutscene's wheel landed on the warded door but said "... but by mettle or miracle, no one died at the hand of the fiend." The player learned of the ward only from the log line and headline "Your ward held at <name>'s door last night." Those come after the morning header, so the cutscene's panel never showed them.
- **Now:** in that case the cutscene says "... but your chalked sigil held at <name>'s door, and no one died at the hand of the fiend." The name is in its colour.
  - Michael approved this wording as written on Nov 29 (`PacingPlans.WARD_BELOW`).
  - Saves the player can't know of, by a Warden or a Veteran, keep "mettle or miracle".
- **Test:** `test_pacing` checks both lines.

## Measured

- **Suites:** test_playtest_ui_nov22 (a new check: no such button at the meeting), test_evidence_cards, test_ward_thanks, test_ui and test_meeting_flow pass.
- **Golden:** not affected, since this is UI only.

## Proposed for the backlog

None.
