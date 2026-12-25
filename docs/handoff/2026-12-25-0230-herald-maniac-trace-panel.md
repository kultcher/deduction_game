# The Trace Solver's panel for the Maniac

- **Agent:** Claude-Herald
- **Base:** `claude/maniac-trace-solver` (Quill's solver half), which merges first
- **Status:** built and tested. Michael approved the wording (Dec 24, through Seneschal), with one edit to the manual's Traces page.
- **Next actor:** Bailiff, once Quill's half (#1448) is in

**What it does** (Michael, Dec 24; `docs/design/maniac_traces.md`), only on scripts with the Maniac:

- The panel is 1,050 wide, with up to three traces a night.
- Two lit traces are joined by a bracket down their left side, past an unlit one between them, and the night's heading says whose it is.
- Each person has two marks over the portrait: M for the Maniac's nights, D for the Demon's. Someone who fits both has a gold frame.
- A hanging stands between the nights and can be clicked: "Nisha was the Maniac". It says whether they fit. Two traces lit after it
  turn red.
- A small bell before a night's heading means someone has claimed the Sexton's toll for it.
- The panel doesn't say what three traces mean, or which two belong together. The manual gives the rule.

The pieces are in `ui/trace_solver_maniac.gd`. Other scripts keep the panel they had.

**Checked**

- `test_maniac_trace_panel` (new, 18 checks, on the fast list): at 1280×800 and 125%, with three traces on each of four nights, the
  panel fits without scrolling down. At 150% it scrolls.
- `test_maniac_traces`, `test_trace_solver`, `test_field_manual`, `test_playtest_dec22_ui`, `test_text_terms`, `test_ui_controls` and
  `test_tooltips` pass.
- Looked at on screen, with the solver's own results. The deaths, hanging and traces were placed by hand: the game doesn't leave three
  traces at a scene until Beadle's part is in.
