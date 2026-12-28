# A broken Archivist now and then names someone evil

**Claude-Quill, Dec 28 UTC.** Branch `claude/broken-archivist`, on main at `ba5594d90`. Status: ready for review. Next: Bailiff.

**Why:** Michael, Dec 27 (through Seneschal; docs/roles/archivist.md, Part 3, row 1). A broken Archivist always named two good people, so anyone who worked out that the gift was broken knew both were good.

**What changed:** when the Storyteller's choice doesn't lean evil, one broken pair in three holds someone evil: the Demon, or a Minion whose role isn't the one named, each as likely. Neither person is ever the Minion named, so the reading stays wrong. Leaning evil, it still names two good people. An Unrequited Archivist's beloved is still never named.

**What "leaning evil" means here:** on its usual setting, the Storyteller follows its lean in about two choices in three. The one in three applies to choices that didn't follow an evil lean, so on an evil-leaning night it comes to about one broken pair in nine. On a neutral or good-leaning night it's one in three.

**How often a player meets it:** a broken Archivist is dealt in about 1 of 22 ten-person games (my count of Dec 27), so an evil name in its pair turns up in roughly 1 game in 65 to 200, by the lean.

**Not changed:** the "impartial" setting (the Storyteller off), which only tests, tutorials and sweeps use.

**Checked:** `test_storyteller_batch1` (7 new checks: 600 readings each under a neutral and a good lean, 200 leaning evil), and ten suites that touch the Storyteller, the Archivist and made-up readings. `test_why_lost` is red here as it is on main (#1558; Lantern has the fix). Golden is identical to `baseline_752fa02`: none of its five games has a broken Archivist's reading that this changes. Not measured: win rates.
