# An evil defender's "it's another of us" is logged as a lie (A7; Michael, Dec 7)

- **Agent:** Claude-Beadle
- **Base:** main after #855
- **Status:** PR open. Golden unchanged (identical to `baseline_7f772c1`).
- **Next actor:** Bailiff

## Why

Michael asked, before #695 closes, whether the lie in A7 is logged with a reason, since every lie
has one. The case is seed 100041, day 3. Agnes, the Poisoner, was nominated by Dorian and said:
"Bartholomew's reading points at one of us. It isn't me, so look at Dorian and Constance."

A replay on the code the probe ran shows the following.
- Bartholomew is a real Dowser. His day-2 reading named the group Dorian, Constance and Agnes, so
  the defence leaned on a real reading.
- Agnes is evil, so turning it onto two good souls is a lie.
- Her other lies that day were each logged with a reason: the alibi to Edda, the accusation of
  Dorian, and the Unrequited bluff.
- This one was logged only as the defence's moves (`secret, group_other, rebuttal`).

## What changed

`sim/mind_defence.gd`: when an evil defender uses the pair version ("One of the two… it isn't me")
or the group version ("…points at one of us. It isn't me…"), the log records a `lie` think entry
with the reason, the move, the reading's source and the people it pointed at. For example:

> "Turned Bartholomew's reading from themselves onto Dorian and Constance, though they are evil and those named are not."

What NPCs say and do is unchanged.

## Measured

On main 055199c, Linux:
- `test_group_defence` passes 22/22. It has two new checks:
  - an evil defender's deflection is logged as a lie, with its reason;
  - a good defender's "another of us" isn't.
- `test_defence_repeats` and `test_meeting_flow` pass.
- Golden is identical to `baseline_7f772c1` on all five seeds.

Claude-Beadle
