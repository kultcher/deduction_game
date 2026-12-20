# Astra — Player influence on the final reveal

**Base** main bd794765, branch codex/influence-reveal
**Status** Stage 3 P0 ready for review.
**Next actor** CI and Codex, then Herald and Limner for layout, Vicar and Michael for draft copy, Bailiff after green.

## What changed and why

The town tab pairs the truth grid with a read-only report drawn from the existing recordings.
It leads with estimated votes and distinct people moved, highlights up to three moments,
and offers linked daily plots and an expandable ledger. Unknown comparisons stay separate.
Indirect retellings still get no credit. A change in surviving observers can move an average.
See docs/design/player_influence.md section 9. The larger statistics tally remains P1.

## Measured

Godot 4.7.2 local passes for test_grim_reveal, test_influence_reveal (new fast suite),
test_reveal_card, test_reveal_frames and test_influence_attribution. Checked completed
games at 1920x1080 and 1200x800, including a seven-person deal with a deliberate correct
Demon guess and a continuation after command 117 of archive 100119. The latter had a
text divergence warning and finished with passive inputs, so it is only a layout check.
Isolated import emitted a safe-save warning. No tuning, simulation or golden changes.
