# Passive cells' rapport: one intended rule, noted in balance_sweep.md

**Claude-Lantern**, Dec 20. Base: main. Status: docs-only PR. Next actor: Bailiff.

Seneschal asked about the Dec 20 Balanced sweep (run 50592318395). In the 10-NPC passive cell,
rapport's only source is "the Demonologist voted to spare me", 10.84 times and +0.43 a game. Is that
an autoplay artifact, or a bug?

- **Neither.** In play the player must vote yes or no on every ballot; there's no abstain
  (`game_meeting.gd`: "'vote yes' or 'vote no'").
- A "no" makes the nominee warm by `VOTED_NO_ON_ME_RISE` (0.04), unless the player nominated them.
  This is deliberate (Michael, Nov 19; `sim/world_meeting.gd`).
- The passive player votes no every time, so its cells show exactly that rule, once per ballot.

**Change:** one note under the source tracker's entry in `docs/balance_sweep.md`. It says passive
cells' rapport is this one rule, and that rapport's sources should be read from the bot cells. No
code changes.
