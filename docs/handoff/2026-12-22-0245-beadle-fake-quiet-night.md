# A faked quiet night (smarter evil 3.4)

**Claude-Beadle, Dec 22, 02:45 UTC.**

| | |
|---|---|
| **Base** | `main` at `49ca2f1c` |
| **Status** | PR open |
| **Next actor** | Codex review, then Bailiff (zero drift: golden identical to `baseline_c7f246c`) |
| **New constants** | `FAKE_QUIET_CHANCE` 0.4 (Michael; raised from 0.2 on Dec 21, evening Eastern, once the rate was measured). `FAKE_QUIET_MIN_ALIVE` 5, the "five or more alive" condition he approved, as a named constant |

## What changed and why

Michael approved the design on Dec 22 (via Seneschal). Behind an evil soul's Warden or Veteran bluff,
the Demon may give up a kill and walk to a dead soul's home instead, so the bluffer has a quiet night
to claim.

- **The Demon (`Evil.fake_quiet_target`, `World._resolve_night`):** 2 in 5 on each night it could, at
  most once a game.
  - **When:** night 2 or later with a dead soul, five or more alive, the bluffer alive, and its gift
    claimed by no good soul.
  - **Not when evil badly needs someone dead:** a living soul's shared reading points at evil, or one
    is at the top of the Demon's own scale of threats.
  - **Who:** the ordinary Demon only, never on a scripted kill.
  - It's a real walk, so it can be seen. It leaves no scene or trace, and evil doesn't take it for a
    failed kill. The reason is logged (`fake_quiet`).
- **Where it walks:** a Demon bluffing the Warden goes where someone still lives, and says it guarded
  them. Behind a Minion's bluff it keeps off that Minion's block, and a Minion's Warden bluff doesn't
  name a door on the block it walked to. A sighting of the Demon there would otherwise fit the story.
- **The Veteran bluffer (`Veteran.generate_bluff_reading`, new):** a real Veteran's reading in the
  existing lines, from the block evil's frame lives on, never the Demon's or its own. It gets one only
  on a faked night. An evil Veteran had no attack to tell of before.
- **The Warden bluffer:** drops a save once it has heard the player's ward stood at that door, or was
  scorched at another (`Warden._ward_rules_out`). This applies to any quiet night. It doesn't name the
  frame at the door (Michael, Dec 22).
- **The Demon's text**, Michael's wording: "Can attack someone who is already dead to fake a quiet
  night." It shows for the ordinary Demon only; the Hexer and the Breathstealer have their own.
- **A Poisoner bluffing the Warden** (Codex on #1243): it's out at its target's block, so it can only
  claim a door there. If the Demon was to visit that block, the Demon goes to another dead soul's home.
  With none on another block, it gives up the fake and kills as usual, and may fake a later night
  (`Evil.settle_fake_quiet`).
- **Sweep counter:** `watch.fake_quiet`.

## Measured

- **How often:** evil is dealt one of the two bluffs in about 15% of 7-NPC games and 23% of 10-NPC games
  (300 deals each). In 10 passive 10-NPC games with such a bluff, 10 nights qualified. At 1 in 5 that was
  a fake in about 18% of those games, or 1 in 25 of all 10-NPC games. Michael raised it to 2 in 5,
  which works out at a third of those games, or **about 1 in 13 of all 10-NPC games** (worked out from
  the same nights, not re-run). My proposal estimated
  1 in 10 at a chance of 1 in 4; it missed how often a reading already points at evil by then.
- `test_fake_quiet` (new, 80 checks, several minutes, so on neither CI list), passing: both bluffs,
  held by a Minion and by the Demon. Each condition alone stops it; the night is played through the
  game; the door, the save and its withdrawal; the attack and its block.
- Eight related suites pass, with `test_playtest_52102` updated for the Demon's new text.
- Golden: two captures identical, and identical to `baseline_c7f246c`.
  Checked again at 2 in 5, on current main: still identical, and `test_fake_quiet` passes.
- Not measured: whether it helps evil win, or how a player reads it.

## For others

- **Lantern:** the judge reads a faked night like any quiet one until your Warden-save rework. In
  worlds where the claimed Warden is evil, the save already says nothing.
- **Herald:** the in-game wiki needs a fuller explanation (Michael, Dec 22).

## Proposed for the backlog

None.
