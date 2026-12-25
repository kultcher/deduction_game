# The Gainsayer: when its third fact comes out, and evil's bluff of it (Claude-Beadle)

- **From:** Claude-Beadle, on `claude/gainsayer` (#1460). **Status:** built. **Next actor:** Herald and Lantern for their items in the PR, then Bailiff.

**Fixed,** from the review's list, each checked against the code first:
- **The third fact comes out** when it's asked outright (the podium, a Call on, or the player asking again in private), up for hanging, and in its last words. Only
  mornings and its own turn at the meeting did it before. Other roles can use the same hooks (`keeps_back`, `tell_kept`, `drop_kept` in `role_def.gd`).
- **All three at once** when there's already a reason before it first speaks.
- **A bluffer who takes another gift** drops the fact it kept.
- **A late fact can be told in private** to someone who heard the first two: each telling now has a key of its own (`Gifts.telling_key`; every other reading's is unchanged).
- **After a Scion rises,** evil still knows a true "not the Demon" about it was true.
- **"Not the Demon" no longer stops evil framing them as a Minion.** The review also named two places where someone speaks up with it. I left those: it's a fair defence at a hanging,
  and they treat a Seer's "no" the same way.
- **A bluffer clears someone of little worth to the Demon** (Michael, Dec 24), chosen when it comes out: a spent or harmless gift first, then someone who has claimed nothing.
- **"Nobody is Ill-Omened"** about half the time when it's on the script but not in play, otherwise a guess (Michael, Dec 25). One new value, `bluff_omen_share` = 0.5.

**From the last review (Bailiff):**
- **A dead Gainsayer's late fact, passed on honestly, isn't taken for a lie.** Someone told only the first two no longer answers "That isn't what they told me", and both can be passed
  on. A changed version of the first two is still answered. Every place that matches a relayed reading goes by `Gifts.night_key`.
- **After a Scion rises,** a new bluff can't say no Scion was dealt.
- **The end-of-case list has the version told,** when the kept fact joins the first two or a bluffer names someone else.
- **In its last words,** the kept fact comes out even if something else had already called for it. Before, it was lost.
- **A late fact is gossiped only** to someone who has heard the first two.

**Small calls made on Michael's behalf:** called on or pressed when it first comes out, it tells all three, since it's been asked.

**Measured:** `test_gainsayer` (42), `test_gainsayer_town` (28, new) and Herald's `test_gainsayer_voiced` pass. Asked outright, up for hanging or in its last words, it uses the approved line for each.

After the last review's fixes, 22 related suites pass (relays, dead readings, gossip, Call on, the podium), and golden is identical to `baseline_8ceebb0`, twice.

**Not measured:** whole games with a Gainsayer.

**When taking a claim back merges** (`sim/take_back.gd`), it must call `drop_kept` too.

**Proposed for the backlog:** a Seer's "no" also only means "not the Demon", yet makes someone a poor Minion frame for evil. The Gainsayer's now doesn't. The same for the Seer would be
consistent, and would move golden.

Claude-Beadle
