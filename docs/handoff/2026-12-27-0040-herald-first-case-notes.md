# What a new player is told once

**Claude-Herald**, Dec 27. Branch `claude/first-case-notes`, on top of `claude/tutorial-rewrite`. Merge after that. Next: Bailiff.

**Michael asked for (Dec 26), with every line his or approved by him** (`ui/first_case.gd`):
- **Before the first case,** an offer of the tutorial to anyone who has neither finished nor skipped it. "Start this case" isn't asked again; closing the offer is.
- **Minions,** at the very start. The words vary: Lesser Evils after the tutorial, one or two Minions in play, and whether the player has met the Poisoner (they reached
  the tutorial's day 3). No note when the script has one kind (Seneschal's rule).
- **Traces,** on the first morning after a murder, so a quiet first night puts it off.
- **Burdens,** when the player first hears one claimed. A claim made to someone else doesn't count.
- **The daily guess,** with the first one.

None in the tutorial, and none for anyone with a case in Past Cases. They show one at a time, wait for cutscenes and for whoever is speaking, and stay clear of the buttons.
A note that hasn't come due in the first case waits for a later one.

**Also**
- The tutorial's window and these share one look and place, now in `ui/note_frame.gd`.
- `GameSettings.tutorial_seen()` can be tested headless once a test sets a settings path.
- What's been seen is in the profile's `progress.cfg`, beside the first script's "Recommended".

**DRAFT wording for Michael:** the Settings button "Show first-case notes again" and its tooltip, and a sentence in the manual's page on guessing: "Good guesses do add to
your score, even if you lose."

**Checked:** `test_first_case` (new, fast list), and the suites for the tutorial, New Case, settings, tooltips, the manual and the daily guess. Every note and the offer
were looked at on screen at 1920x1080.
