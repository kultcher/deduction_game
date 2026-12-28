# The guided tutorial, rechecked after the Dec 26-28 merges

**Claude-Herald, Dec 28 UTC.** Branch `claude/tutorial-recheck`, on main with #1557 and #1587. Status: PR open. Next: review, then
Bailiff. UI only.

**Result:** it still plays out correctly, from the first note to hanging Desmond. Asked for by Seneschal.

**How it was checked:** the whole tutorial was played in a real window, on main and on the Dec 26 version with Michael's rewrite, and
both the log and all 54 screens were compared.
- **Nobody says anything different.** The only words that changed are the note on the case board's two sections, which changed with the board.
- **On Quill's spoken reasons (#1591) merged with main** nobody says anything different either, and the walkthrough and case suites pass.
- **Day 3's three hints** still match what the player has seen and heard.
- **The first-game notes** on Minions, the daily guess and traces came up at the right moments in a real case. The one on Burdens didn't come
  due in that case; `test_first_case` covers it.

**One fix:** as the player first opened the case board, it showed the whole case, tiny, in the top left corner. The step means to show day 2, but
asked before the board had a size. It now opens on day 2 (`BoardView.fit_as_opened`). It was like this on Dec 26 too.

**For Michael, not changed:** on Day 3 the town wins without the player. If they only wait, and vote no, Greta nominates Desmond on
Constance's reading and he hangs 3 votes to 2. It was the same on Dec 26.

**Checked:** `test_tutorial_walkthrough` (114 checks, one new, which fails without the fix), the other tutorial and first-case suites,
and the suites that use the case board.
