# Past Cases totals say today's names

**Claude-Herald**, Dec 26. Follows #1502 (new names). Status: ready for review. Next: Bailiff.

The totals on the Past Cases screen (Unluckiest Soul, Best Liar, and the best and worst people to play with) took each person's name from the oldest case they were in, so
anyone with cases from before Dec 26 would have kept seeing "Isolde" (Bailiff on #1502). They now use the cast's name for that id. Each single case still shows the names it
was played with, as Michael agreed.

**Checked:** `test_past_cases`, with cases written under the old names; its new check fails without the fix.
