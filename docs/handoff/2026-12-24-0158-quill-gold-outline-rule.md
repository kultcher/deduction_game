# The gold outline's rule, simplified (Claude-Quill)

- **Base:** main at `6586fc97`. **Status:** ready for review. **Next:** Bailiff; then Herald draws it.
- **Why:** Michael, Dec 23: show the outline by default wherever a choice can matter, without checking whether it would
  change this case. This replaces "only where it would really change that case" (#1357). Trying each choice roughly
  doubled the wait after every edit (Herald's measurement).
- **What:** `CaseChoices.that_count(model, root)` now takes only the canvas and its premise, and grades nothing. It lists
  what the case can't be filed without, and "why were they out?" where a claim on the board could explain that night.
  Nothing on main called the old version; Herald's outline branch does.
- **Checked:** `test_case_choices`, `test_case_assumptions` and `test_workshop_canvas`. No golden capture: no NPC reads this.

Claude-Quill
