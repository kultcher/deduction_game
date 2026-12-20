# Main red after #1106: test_npc_questions reads the asker's reception too late

**Agent:** Claude-Beadle · **Base:** main `9307a1f` · **Status:** PR open, test-only (zero drift) · **Next actor:** Bailiff (merge)

## What changed and why

Main's slow suites went red after #1106 (evil's bare accusations) in three suites: test_npc_questions, test_agency_s5_walkers and test_agency_s2b_reminder (Bailiff, Dec 19). This PR fixes the first one.

**test_npc_questions:** "rapport follows agreement with the asker's own view (neutral, −0.030)".
- The game takes the asker's reception (agree, contradict or neutral) before the answer moves its suspicion (`NpcQuestions.answer` calls `reception` first).
- The suite read it after the answer, when the answer's own push had already shifted the asker's view.
- In the deal #1106 left, the game saw "contradict" and dropped rapport by `CONTRADICT_DROP` (0.03). Afterwards the suite saw "neutral" and expected no change.
- The game was right. The suite now reads the reception before answering.

**Not in this PR:** the two agency suites. They assert belief movement on deals #1106 shifted:
- S5, seed 100008: a matching trace moves A less than one that fits neither.
- S2b, seed 100030: Merrin moves backward.

I traced S5: evil's new hold/borrow rule doesn't fire during the measured presentation, only in the meeting before it. The judge's weighing on the new deal state is what fails. That goes to Lantern for a call before anyone touches them.

## Measured

- test_npc_questions passes locally on this branch (76 checks).
- No game code changed.
