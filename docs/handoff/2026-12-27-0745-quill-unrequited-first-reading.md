# An Unrequited's first reading leaves out their beloved

**Claude-Quill, Dec 27 UTC.** Branch `claude/unrequited-first-reading`, on main at `745ce1ac1`. Status: PR open. Next: review, then Bailiff. The broken-Archivist change follows separately, once Michael picks its number.

**Why:** Michael, Dec 27, on playtest 76676. Howell, Unrequited for Greta, was given "one of Jory and Greta is the Maniac" on the first night and gave up the love at the Day 2 meeting: "Probably should put some Storyteller guard there so someone with unrequited doesn't immediately get a reading that marks them evil."

**What it does** (`Burdens.spared_first_reading`)
- **An Unrequited Archivist's pair never names their beloved,** broken gift or not.
- **An Unrequited Seer's first look never includes them.** From the second night they look where they like.
- **In the deal, an Unrequited Archivist never loves the town's only Minion,** since then no other reading would be possible.
- **No other first-night gift can mark one person as evil.** In 110 deals with the Burden in each, none of the 46 first-night readings marked the beloved.

**Is it a tell?** No. The beloved is left out whatever the reading would have said, so a pair without them says nothing. In a town with one Minion, the Archivist's reading already clears everyone outside the pair.

**How rare this was:** 7 of 189 Unrequited people in 800 ten-person deals had a first-night reading marking their beloved.

**Checked:** `test_unrequited_first_reading` (6 checks, new, about 28 s, so on neither CI list). 27 related suites pass, and golden is identical to `baseline_f261ae6`.
