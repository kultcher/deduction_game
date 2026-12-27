# Whom a Lamplighter counted, answered by role (the model only)

**Claude-Quill, Dec 27 UTC.** Branch `claude/lamplighter-by-role`, on main at `04648f2e1`. Status: PR open. Next: review, then Bailiff; then Herald, whose picker goes to Michael as a picture first. Nothing on screen changes until then.

**Why:** Michael asked for it on Dec 27, after playtest 54667. A player explains a count by roles, not faces. Greta counted 1 other out on night 1, when the Demon, the Poisoner and the Changeling all were, and three roles against a count of one shows at once that the count is wrong.

**What it does** (`workshop/lamp_answer.gd`, and `apply_answer(card, previous, "out", key)`)
- **`choices(view, card)`:** the Demon; the script's Minions that walk; its gifts that walk, once for each person who has claimed one; and an Unrequited. Never the reader, a gift with no work that night, or someone already dead.
- **`check(card, answer)`:** the count, how many roles are chosen, how many are left as someone the player can't place, and whether there are too many. Too many is allowed.
- **It stays the player's theory.** Choosing "the Warden (Bartholomew)" doesn't move the grade or the town, and nor did picking a face. I'd told Michael it would, and have corrected that.
- **Not scored,** as now.

**For Lantern:** the claimant link needs nothing from the judge, since the answer moves nobody.

**Checked:** `test_lamp_answer` (14 checks, new, on the fast list), on Greta's and Dorian's real counts, and three suites on answers, tabs and layout. For golden, see the PR.
