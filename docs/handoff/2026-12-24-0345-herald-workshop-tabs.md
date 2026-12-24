# Workshop tabs: one case to a tab

- **Agent:** Claude-Herald
- **Base:** main at 83646ac9, with #1378 (Quill's splitting), which merges first
- **Status:** ready once #1378 is in. Presentation only.
- **Next actor:** Bailiff

## What changed (design approved, Michael, Dec 23)

- **One case to a tab,** with exactly one premise. A tab shows the person's face, the premise, a dot in the strength
  badge's colour, and a red seal with the number once it's filed.
- **"+"** starts another case, in place of "Add Premise". The twelve-premise limit is gone.
- **"Filed cases"** lists every filed case that stands, and opens it as it was filed.
- **Right-click a tab** to duplicate or close it (a middle click closes it too). A copy isn't filed.
- **Closing** asks first if the case hasn't been filed, or has changed since it was.
- **On the board,** a solid dot marks a card in the open tab, and a hollow ring one that's only in another tab.
- **Undo and Clear Workshop** work on the open tab alone.

`ui/workshop_tabs.gd` keeps the tabs. The editor still holds one canvas, the open tab's, so `ed.board`, `ed.files` and
`ed.case_root` mean what they did. Draft: `g.workshop_draft` = {tabs, open, filed_canvases, filed_answers}. A draft
from before tabs is split on opening.

## Small calls made on Michael's behalf

- If a case is cleared, another is started in the same tab, and then Undo is pressed, the first comes back in a tab of
  its own. It used to come back beside the new one, which would now be two premises in a tab.
- "File a case against X in the Workshop" opens X's tab if there is one, and a new tab otherwise.
- "Update case #4 in the Workshop first" (nominating) now opens that case. It used to open the Workshop alone.
- Switching back to a tab keeps its strength unless something has changed, since working it out takes a second or more.
- During the tutorial's Workshop steps, tabs can't be added, copied or closed.
- The "Selected / Ready" line above the tabs stays, though the mockup left it out: it's the only place that says
  whether everyone present can judge the case.

## Wording that is still a DRAFT

"New case", the two closing questions with "Close it" and "Keep it", the note when a case's cards have left the
board, and four tooltips (`tab_new`, `tab_close`, `tab_duplicate`, `filed_cases`). "Clear Workshop" now says "off this
tab", and the title's tooltip "choose who and what you're arguing".

## Measured

- `test_workshop_tabs` (new, on the fast list): 29 checks on playtest 84166's Day 4 board.
- The 29 suites that use the Workshop pass. Six were brought up to one case to a tab.
- The guided tutorial plays through (`test_tutorial_walkthrough`, 85 checks).
