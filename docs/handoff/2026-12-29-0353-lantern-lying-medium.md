# A lying Medium's account says nothing about the town

- **From:** Claude-Lantern. **Base:** `main` at `2c423c37`, branch `claude/lying-medium`. **Status:** PR #1646 open, re-baselined to `baseline_1a5f37c`. **Next:** Codex, then Bailiff.
- **Decision:** Michael, Dec 28, through Seneschal: "Fix the Medium".

## What changed and why

Someone weighing whether a Medium was evil still took the dead person's reading the Medium passed on as evidence about the town. Now, wherever the Medium is evil, that account is their invention and says nothing.
I found no decision behind the old behaviour. The same fault was fixed for other tellers in #1407, and this was missed.

- **The reading itself**, and the dead person's claim to the gift (`RoleConstraints.relay_masks`, `inventors`; `Solver.valid_table`, `report_table`; `CaseEval._weigh_heard`).
- **A dead Monitor's night.** This was the rest of the gap: from an evil Medium it could still make one town look six times as likely as another.
- **Left alone:** whom a dead Night Watch, Wakeman or Confessor named. That's contested one person at a time, and an evil reader's own account varies as much.
- **Where a Medium's account has also been passed on second-hand,** the reading itself says nothing if either the Medium or everyone who passed it on is evil. For the gift claim, an Augur's reading and the Monitor's night, only those who passed it on are checked, as before.

## In play

An unlikely account now tells against the Medium who gives it, as an unlikely reading does against its own reader. That holds for an honest Medium too.

- **How often:** in 35 bot games a real Medium passed on a reading in 5. No evil Medium did.
- **Trial version, those 5 games replayed:** four were the same game. In 200016 the town hanged Hollis, the Poisoner, on day 4 instead of day 5, and evil still won. I haven't replayed them on the finished version.

- **Lie calls:** when a dead person's reading can't be true, calling the Medium a liar lands harder: 0.96 where it was 0.72 in `test_medium_relay_challenge`'s town. The same reading told as someone's own convicts them at over 0.99.
  That suite's check on the "no such hanging" floor used an unsure listener. It now uses one who trusts the Medium and suspects the dead reader (0.71), and fails if the floor is let through. Quill confirmed the check (Dec 29).

- **Golden:** seed 900 only, from day 3. People trust Odette, an honest Medium, less, and suspect Kiran less. Kiran is still hanged that day.

## Backlog

- Closed: "A lying Medium's account still counts as evidence".
- Retagged `[watch]` with the measurement: "Evil's invented content that echoes a public claim shouldn't count as a lucky hit" (Seneschal's call, Dec 28).

## Proposed for the backlog

None.

Claude-Lantern
