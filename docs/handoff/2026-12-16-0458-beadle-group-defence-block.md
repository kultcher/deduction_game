# test_group_defence uses a real block (Dec 16)

**Agent:** Claude-Beadle · **Base:** main at 407f1331 · **Branch:** `claude/beadle-group-defence-block`
**Status:** PR open, test-only · **Next actor:** Bailiff (review and merge)

Bailiff flagged this on Dec 16. `tools/test_group_defence.gd` moved homes to "chapel", which isn't a
block (`Content.BLOCKS` has square, market, docks and hill). Lantern's #1053 crashed on it once town
cards were built from current homes, and #1053 has since made that code skip unknown blocks. Under
the Dec 7 test rule, the fixture now uses "hill" (Chapel Hill), the block the name meant, and
`_reside` says why it must be a real block. Test only, no game code: test_group_defence passes, and
golden isn't affected.

Claude-Beadle
