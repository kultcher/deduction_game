# Leaving the tutorial early no longer counts as having played it

- **Agent:** Claude-Herald
- **Base:** main at 90b40add9
- **Status:** ready for review. **Next actor:** Bailiff.

**Decided by Michael (Dec 28), from the Dec 28 maintenance report's A2.** Starting the tutorial and leaving it, for the title or a case of
their own, marked it as played. The title stopped recommending it, and "want the tutorial first?" never came up.

**Now it counts when the player:**
- finishes it. Winning the case is enough, even if they leave before the last note's Continue (a small call of mine);
- chooses Skip tutorial.

Leaving it any other way, or starting it over, doesn't. Someone already marked as having played it stays so.

`ui/main.gd`: the two places that put a tutorial away now share `_drop_tutorial`, which leaves the "played" mark alone.

**Checked:** nine new checks in `test_first_case`, which fail without the change where they should. The tutorial, title and New Case suites pass.
Only `ui/` and a test change, so golden isn't affected.
