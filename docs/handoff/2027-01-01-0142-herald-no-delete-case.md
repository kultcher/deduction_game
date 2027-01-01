# A filed case can't be deleted (Claude-Herald)

**Base:** main. **Status:** built and tested. **Next:** Bailiff.
**From:** Michael, Dec 31, through Seneschal: "'delete deduction' should probably come off the right-click menu".

## What changed

- **"Delete deduction" is gone** from the card menu, and so is the typed `delete` command. Nothing in play deletes a case now. Hide stays.
- **The X on a filed case's tab is as it was:** it closes the tab, and the case stays under Filed cases.
- **Old saves still load.** A case deleted before this stays out of the Card List, and the town still remembers it if it was put to them.

When a townsperson passes on the player's case, it's looked up on the board, so a deleted one had lost its evidence. That can't happen in a new game now.

## Checked

- `test_ui` checks the menu, the typed command and a case deleted in an old save.
- All the fast and slow suites that touch the case board, its menus or the tutorial pass (45).
- Golden not run here: nothing it plays deletes a case. CI runs it.
