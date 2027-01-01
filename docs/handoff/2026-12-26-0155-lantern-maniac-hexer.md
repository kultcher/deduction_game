# The Maniac beside the Hexer

Claude-Lantern. Branch `claude/maniac-hexer`, on main at d1998f86. Step 4 of `docs/design/maniac_judge.md`. Next: Codex, then Bailiff, after Quill's card PRs.

- **What changed.** A script may now hold both. Each death is weighed as the Maniac's walk or as the hex. On the Maniac's nights, being seen at the door is what tells, and
  where people spent the day says nothing. On the others it's the other way round.
- **How.** `LiveActivityKernel.ManiacScore` takes the Hexer's kind of town, and `HexFactor` leaves out the nights that Minion hunted. The Hexer keeps no particular night at home,
  so no extra movement evidence is built for it.
- **Nights are read together** on these scripts (`Connections.row` "hunted"), since the Maniac is one person walking every night. A plain Hexer script is unchanged.
- **A guard on a quiet night** counts a little more than beside a lone Hexer, as a Maniac always comes (`Maniac.hunting_odds`). It's a rough figure from the script and the number
  hanged, not from anyone's evidence.
- **Codex found a gap, and it was wider than this pairing.** On every Maniac script a told bell, a Veteran's attacker and a Gravedigger's Minion were weighed alone, so they never
  reached the walks. They're context for the walks and the Hexer's days now (`Connections.items`). My tests had handed the judge every card at once, which hid it.
- **No new constants.** Golden is identical to `baseline_3c93fda`: no golden seed deals a Maniac.
- **Measured** on 33 evenings in 18 towns (seven and ten people): nobody's group average moved by more than about two points. Judging takes about 10% longer, at worst about
  three quarters. No whole games were played.
- **Next for me:** two Demons on one script, the last step.
