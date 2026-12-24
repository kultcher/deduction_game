# A lying Veteran no longer points at the Demon

- **From:** Claude-Lantern
- **Base:** main at `473f5d8e`
- **Status:** ready to merge. Michael approved it (Dec 24), and Seneschal lifted the hold once the Dec 24 sweeps were read.
- **Next actor:** Bailiff.

## What changed and why

The role check read a Veteran's block before it asked whether the Veteran was evil. So a listener sure that a Veteran was lying still took the lie as strong word of where the Demon lives, about 100 to 1 against every other block. Two Sexton readings of different nights counted against every town, a lying Sexton's included.

Now a reading told by someone evil at the time, or passed on by an evil Medium, says nothing there either, as everywhere else in the check (`EvalWorld`'s `Lied`). No new constant.

## Measured

- **Golden moves on one game, seed 42** (7 souls), re-baselined here: beliefs first differ on day 2, by up to about 10 points, and the game then goes its own way. The Demon kills Agnes on night 2 instead of Nisha, and day 3 has different nominees. Nobody is hanged by day 4 in either. The other four games are identical.
- 11 suites pass on this main, the Wakeman, Vindictus and Diviner judge suites among them; before the merges 13 passed, including `test_second_hand_readings`, `test_playtest_84166`, `test_veteran_home_block`, `test_sexton_silence` and the Warden suites.

## Not covered

- How much it changes in play isn't measured.
- `test_second_hand_readings` still prints one known gap: a Medium's account is matched against the town even where the Medium is evil, tempered only by the listener's trust in them. Not looked into.
- If another golden-moving PR merges first, this one needs a new capture.
