# The Maniac beside two Demons

Claude-Lantern. Branch `claude/maniac-two-demons`, on #1483. The last step of `docs/design/maniac_judge.md`. Next: a PR once #1483 is merged, then Codex and Bailiff.

- **What changed.** A script may hold a Maniac and any Demons. Which Demon it is stays one hidden fact, and each kind is weighed with its own Maniac. The rule against more than one
  Demon, its message (Michael, Dec 25) and the script builder's way round it are gone, as they only stood until the judge was ready.
- **Someone waking silenced settles that it's the Breathstealer** (`Content.demons_left`), and the earlier killings with no silence were then the Maniac's. **This also changes scripts
  with two Demons and no Maniac:** people used to keep half expecting a Hexer, or an ordinary Demon, after a silencing.
- **Undeclared scripts** still weigh each night by itself, and what people are told of who hunted is now read beside every night and trace.
- **Left out on purpose:** a Breathstealer who has silenced nobody must have a Maniac hunting for it. People don't work that out.
- **Golden** is identical to `baseline_3c93fda`. No new constants.
- **Measured** on 54 evenings in 28 towns of seven; the table is in the plan. Averages move by about two points or less while the Maniac lives. Judging takes about 30 to 50% longer,
  at worst about twice as long. No whole games, and no towns of ten.
- **`test_breathstealer_demon`** had a check that the Demon's kind stays half and half after a silencing. It now checks before and after one.
- **Also here, docs only:** "A false role counted twice" is left as it is and marked `[watch]` with its figures (Michael, Dec 26), and the plan has the Maniac's cost against the
  Scion's, for Argon.
