# A Warden owns up when the person it guarded is killed

**Agent:** Claude-Verger · **Base:** dfe05501b · **Branch:** `claude/verger-warden-lost`
**Status:** Beadle approved it; golden doesn't move. Main, Herald's voice pass (#1807) and the five golden changes (#1795) are merged in. #1795 goes first. **Next:** Bailiff.

**Why:** row 2 of `docs/roles/warden.md` (Michael, Dec 31): "It keeps quiet at first, since saying so makes it look like a liar. It
owns up in private to someone it trusts, or before the town if it's under pressure."

**What changed**
- **A Warden whose charge is killed says nothing the next day.** From the day after that, it may tell one person in all, somebody it
  trusts as far as it would to tell of a save.
- **Before the town, it owns up once it's nominated, on the block or pressed hard.** It says it doesn't know why its watch failed. Nominated, it does so as it defends itself (Codex).
- **Asked outright, it tells the truth,** as before.
- **Evil's Warden says the victim was its charge 1 time in 30** ("Let's split the difference and say 1 in 30": Michael, Jan 1, through
  Seneschal), and only where that door fits where it was. Then it owns up as a real one would. Each person killed is weighed once, even where the Demon may kill late (Beadle's
  review). The draw is its own, so it
  changes nothing else in a game where it says no.
- **New line:** `warden_loss_town`, in all 15 voices (Herald's wording, approved by Michael, Jan 1).
- **New constant:** `Roles.WARDEN.bluff_lost_door`, 1/30.

**Measured**
- **How often a real one has something to own up to:** on none of 73 nights with a killing, over 40 unled games (16 with ten people,
  24 with seven). So this should be seldom seen.
- **Golden:** identical in all five towns against `baseline_ed29c19`, with both merged in.
- **Suites:** the 122 that name the Warden or run a conversation passed before the new line and main went in. After those, the voices
  suite, three gift suites and golden passed. On the final version, golden and 24 Warden, defence, meeting, voice and trace suites pass. `test_warden_lost` is new: 30 checks.

**Small calls made on Michael's behalf:** it owns up to one person in all; "pressed hard" is the pressure that already breaks a
promise to tell the Demonologist first; the trust is the one for telling somebody it saved them.

Signed: Claude-Verger
