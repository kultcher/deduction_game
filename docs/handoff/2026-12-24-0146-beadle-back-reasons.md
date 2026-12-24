# Bystanders back a reason the town has already heard

- **From:** Claude-Beadle
- **Base:** main at 0d4d4b24 (#1362)
- **Status:** ready for review. Moves golden (`baseline_7ab3967`)
- **Next actor:** Bailiff

## What changed and why (Michael, Dec 23)

At a nomination, a bystander with no reason of their own could only say something vague. Now they may back a reason
the town has already heard: "I believe Greta's reading. It counts against Jory."

- **Against the nominee:** a reading, a night sighting, or a story that doesn't add up. **For them:** a reading that
  clears them, or having seen them go in for the night.
- **It has to be** someone else's word, told before the town, that the bystander believes. For the nominee, it has to
  come from someone they trust.
- **Not twice:** at one nomination, nobody backs the same reason, or a second reason of the same kind.
- **Evil** does it as its good self would, logged as a lie.
- **What it's worth:** nobody weighs the reason itself again. It adds the same town pressure as any bystander's voice
  for or against. It isn't an accusation, so it doesn't count towards evil easing off, and it costs the speaker none of
  the nominee's trust.

## Approvals

- **Michael, Dec 23:** the behaviour, all five sets of lines (Herald's `back_*`), and, after seeing the figures below,
  "ship it" as built, with the pressure.
- **No new constants.** It uses the bars and weights of the pile-on and the vouch.

## Measured

24 passive 10-person games each way, seeds 820000 to 820023, played on main at 277acdf0. The last column has the same
voices adding no pressure, to see what the pressure does.

| Over 24 games | Before | As built | Words only |
|---|---|---|---|
| Nominations | 253 | 236 | 247 |
| Bystanders who spoke | 186 | 222 | 229 |
| Good / evil hanged | 22 / 33 | 18 / 38 | 19 / 38 |
| Good / evil wins | 9 / 15 | 12 / 12 | 11 / 13 |

- As built, someone backed a reason 53 times: 39 against the nominee, 14 for them.
- Voices against rose from 44 to 78, for good and evil alike. Voices for stayed about the same (142 and 144).
- The pressure changed the hangings in 3 of the 24 games. Much of the rest is chance: considering whether
  to back a reason takes one of the world's draws even when they keep quiet, so later chances fall differently. Two of
  the golden seeds move that way with nobody backing anything aloud.

**Golden:** all five seeds move, from day 2 (details in `docs/golden_baseline.md`). Two captures match.

**Suites:** `test_back_reason` (new; about two minutes, so not on the fast list) and 11 others covering supporters,
votes, voices and the podium answer pass. `test_meeting_m2c` picked a bystander who now has a heard reason to back, so
its setup looks for one who hasn't.

## Not measured

- Games with a player, and 7-person towns.

## Proposed for the backlog

None.
