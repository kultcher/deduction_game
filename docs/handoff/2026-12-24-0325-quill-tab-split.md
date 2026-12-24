# Workshop tabs: splitting canvases (Claude-Quill)

- **Base:** main at `83646ac9`. **Status:** ready for review. **Next:** Bailiff, then Herald builds the tabs on it.
- **Why:** Michael approved Workshop tabs (Dec 23): one case per tab, exactly one premise in each.
- **What** (`workshop/canvas_tabs.gd`; nothing calls it yet, so play doesn't change):
  - `split(view, canvas)` turns a saved canvas into `[{"root", "canvas"}]`, one per premise. Shared cards are in both
    tabs, unlinked cards in the first. A supporting premise gets its own tab, and its cards are linked straight into
    the main one. Ids don't change, so filed numbers and put-away cards still match.
  - `rebuild(view, workshop_case)` gives `{"root", "canvas", "missing"}` for a filed case with no saved canvas. Layout and
    card groupings aren't kept with a filed case, so they aren't restored. Circumstantial cards and challenges are.
  - `CanvasModel.one_premise` (off) refuses a second premise, and `can_add_premise()` asks first. Herald turns it on with
    the tabs. Once it's on, premises can't support each other, and the twelve-premise cap no longer matters.
- **Small call:** a circumstantial card made against one person isn't moved to a premise about another. It stays in its own tab.
- **Checked:** `test_canvas_tabs` (new): each split tab compiles to the same case as before, and the main premise's badge is
  unchanged on playtest 84166's Day 4 board. Also `test_workshop_canvas`, `test_premise_migration`,
  `test_case_assumptions` and `test_case_choices`. No golden capture: nothing calls the new code in play.

Claude-Quill
