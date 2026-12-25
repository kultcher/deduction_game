# The "Good townsfolk may lie" switch, hidden for now

- **Agent:** Claude-Herald
- **Base:** main at a31a61ef
- **Status:** ready for review. Players can't see it yet, so its draft wording doesn't hold the merge.
- **Next actor:** Bailiff; Michael for the name and tooltip; whoever builds good people's lies, for the rule itself

**What it is** (Michael, Dec 24; `docs/design/good_lies.md`, section 12). An Off/On choice under the Storyteller on the New Case
screen, off by default and remembered between runs. The case keeps it (`World.good_lies`), the log records it when it's on, and a
replay uses it. When it's on, the Roles sheet and the script's preview say so, and so does the case's entry in Past Cases. The
tutorial never uses it.

**Nothing acts on it yet.** The sim reads `w.good_lies` once good people's lies are built.

**Why it's hidden.** While only evil takes claims back, a changed story would prove evil. `GOOD_LIES_READY` in
`ui/new_case_screen.gd` is false, so the row doesn't show and no new case can take it, whatever was saved. Set it to true once safety
lies are in. The first check in `test_good_lies_switch` then needs changing on purpose. The "try turning it on" suggestion isn't
built.

**Checked**

- `test_good_lies_switch` (new, 16 checks, on the fast list). `test_case_archive` now plays its case with the switch on, and the
  entry and the log both keep it. `test_past_cases`, `test_new_case_scripts`, `test_ui_controls` and `test_tutorial_controller` pass.
- Golden is identical on all five seeds.
- Looked at on screen at 1280×800 and 125%, with the switch showing: the New Case sheet still fits.
