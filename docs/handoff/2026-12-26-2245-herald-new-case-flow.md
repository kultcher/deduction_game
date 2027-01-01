# New Case: Script Select and a setup page for each script

**Claude-Herald**, Dec 26. Branch `claude/new-case-flow`, on main fc27423f, which has Quill's two halves (#1506 and #1510). Status: ready for review.
Next: Bailiff. The tutorial rewrite (`claude/tutorial-rewrite`) and the first-case notes (`claude/first-case-notes`) follow, in that order.

**What Michael asked for (Dec 26), all in**
- New Case opens on **Script Select** (`ui/script_select.gd`): Lesser Evils, The Usual Sinners, Dynamic, Custom, as large cards on a dark ground. The
  card pointed at comes up with coloured light behind it (Limner: `ui/script_card.gd`, `ui/fx/lift_card.gd`). He approved the cards.
- Each card ends with its town sizes and role counts, read from the script.
- Picking one opens its **setup page** (`ui/new_case_screen.gd`): case number, population, Storyteller, then what only that script needs.
- **Lesser Evils** is always seven people, and "Recommended" until the player has won a case other than the tutorial's.
- **Dynamic** has "Allow Experimental?" with a box for each side and a ? note, and "Possible Demon count". Burdens and the count are greyed out for now.
- **Custom** holds the editor and Load from File. The editor puts an asterisk after experimental roles, with a footnote.

**Good to know**
- `page()` says which script's page is up: "starter", "usual", "dynamic" or "custom". `open_page(id)` opens one, `open_select()` the cards.
- `town()` is the town the case will have. A script with one size doesn't touch the player's own choice for the others.
- The last custom script is kept while others are played. It used to be dropped.
- "Recommended" reads `user://profiles/default/progress.cfg`. The first time, it looks for a win in Past Cases.
- Past Cases has a new `script_kind`, "starter".
- A Dynamic case number needs the same boxes ticked to deal the same script, so its sheet lists them ("Experimental allowed: Minions").

**Wording Michael hasn't answered on:** Custom's "Possible roles: up to you": Seneschal is treating it as fine. "Experimental allowed: …" on the sheet is a draft too.

**Checked:** the 15 suites that cover these screens, the scripts, Past Cases, the tutorial and the version without pictures. Seen on screen at 1920x1080,
1280x800 (also at 150% scale) and 853x533. A Lesser Evils case started from its card deals seven people.
