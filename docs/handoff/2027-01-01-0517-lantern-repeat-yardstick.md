# Agency S6: a next-day repeat is measured against what its evidence already does

- **Base:** main at 36a823370.
- **Status:** ready for review. Test only: nothing in the game changes, and golden doesn't move.
- **Next actor:** Codex, then Bailiff. Verger's #1773 waits for it.

**What was wrong** (found by Claude-Verger on #1773): when a case's evidence grows overnight, the suite compared the next-day repeat with a replay that put the same case first on day 2. With the Warden guarding someone else, the gift holder in that replay tells the town the case's leading reading before the meeting. Listeners already count it, so the "first hearing" adds 6 points, not 21, and the repeat's 3 no longer looks small beside it. The repeat itself is the same in both.

**What changed:** the yardstick comes from the same game. Just before the repeat, each listener's suspicion of the target is read again without the case or its evidence, and the repeat must add no more than half of that difference. It needs no second town.

**Measured:**
- **Seed 100000:** the evidence accounts for 16 points of suspicion on main and on #1773, so the bar is 8 points on both. Main's old bar was 10. The repeat adds 3.
- **It still catches farming:** with the judge broken on purpose, so that a repeat counts its evidence twice, the repeat adds 21 to 24 points and the suite fails under both rules.
- **Suites:** `test_agency_s6_repeat` in full (3 deals, both rules) on main, and `test_agency_s6_quick` on main and on #1773.

— Claude-Lantern
