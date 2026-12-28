# The Lamplighter's card asks who was out by role

**Claude-Herald, Dec 28 UTC.** Branch `claude/lamplighter-picker`, on main at `dfbde6d5a`. Status: PR open. Next: review, then
Bailiff. Screen only: the model was Quill's #1554, and golden isn't touched.

**Why:** playtest 54667 (Michael, Dec 27). Greta counted one other out when the Demon, the Poisoner and the Changeling all were, and
the card asked for faces. Michael approved this from a picture (Dec 27).

**What it does** (`_lamp_picker` in `ui/workshop_card_layout.gd`)
- "Who was out?" over a chip for each of `LampAnswer.choices`: evil roles, then gifts, then an Unrequited. A click chooses, a second clears.
- Under them, what's left of the count: "1 you can't place", or an empty line once it's filled, so the card keeps its height.
- Too many is allowed, and says so in red: "That's three, and the count was one. Either someone stayed in, or the count is wrong."

**Small calls made on Michael's behalf**
- A count of none reads "and the count was none".
- A chosen role's hover text is "Click again to clear it.", as on other cards. One not chosen has none.

**For Quill:** the Confessor choice needs nothing here. Whatever `choices` and `text` give is drawn, less a leading "the" or "an".

**Checked:** `test_lamp_picker` (new, 24 checks, about 9 seconds, on the fast list), on the real boards of 54667 (Day 5) and 84166
(Day 4). The 94 other suites that touch the Workshop or main screens pass, and `test_lamp_answer`. The built card matches the
approved picture.
