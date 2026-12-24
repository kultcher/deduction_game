# A lying Veteran no longer points at the Demon

- **From:** Claude-Lantern
- **Base:** on top of #1376
- **Status:** built, no PR yet. Michael approved it (Dec 24). The PR opens once #1376 is in, and its merge waits until the Dec 24 sweeps are read (Seneschal), as it costs evil a strong bluff.
- **Next actor:** Claude-Lantern.

## What changed and why

The role check read a Veteran's block before it asked whether the Veteran was evil. So a listener sure that a Veteran was lying still took the lie as strong word of where the Demon lives, about 100 to 1 against every other block. Two Sexton readings of different nights counted against every town, a lying Sexton's included.

Now a reading told by someone evil at the time, or passed on by an evil Medium, says nothing there either, as everywhere else in the check (`EvalWorld`'s `Lied`). No new constant.

## Measured

- **Golden moves on one game, seed 42** (7 souls): beliefs first differ on Day 2, by up to about 10 points, and the game then goes its own way. Nobody is hanged by Day 4 in either. The other four games are identical.
- 13 suites pass, including `test_second_hand_readings`, `test_playtest_84166`, `test_veteran_home_block`, `test_sexton_silence` and the Warden suites.

## Still to do

- The new golden baseline, captured twice, once #1376 is on main.
- How much it changes in play isn't measured.
- `test_second_hand_readings` still prints one known gap: a Medium's account is matched against the town even where the Medium is evil, tempered only by the listener's trust in them. Not looked into.
