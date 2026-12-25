# No broken reading clears the Demon frame: Augur, Registrar, Rumormonger, Medium

**Claude-Quill**, Dec 12. Base: main at ee093ed. Branch `claude/storyteller-demon-frame-rest`.
**Status:** PR open, **golden-moving** (seed 692 only), queued with Bailiff. The committed
baseline isn't updated yet: Bailiff calls the turn, then I re-baseline. **Next actor:** Bailiff.

## What changed and why

This is the rest of Michael's Dec 12 rule (#970 did the Seer, Clerk, Hearthwitch, Magistrate and
Surveyor). His go came through Seneschal on Dec 12. It applies only with the Storyteller at work,
in every lean. Off mode keeps the world's own draws.

- **Augur** (`sim/roles/augur.gd`, `_not_clearing`): a broken Cold or Warm where the Demon frame
  spent that part of the day (`EvilFrames.clears_demon_frame`) becomes the nearest level that
  doesn't clear it, other than the healthy one: Warm, then Hot. With none left, the healthy level
  (the fallback, as the Dowser's A1).
- **Registrar** (`sim/roles/registrar.gd`): a broken "yes" on the frame, against a register with no
  Minion, reads "no". That may be the truth.
- **Rumormonger** (`sim/roles/rumormonger.gd`): a broken pair never names the frame. It's the same
  shuffle as before with the frame passed over, so the world's draws don't shift.
- **Medium** (`sim/roles/medium.gd` `_broken_item`): an evil-bluffer message that relays a clearing
  reading falls back to the arbitrary message, a sighting, which clears nobody.
- **Confessor:** no change needed. A broken Confessor already forgets any good soul, the frame
  included. A check confirms it.

## Golden

- Only seed 692 moves. On the first night, Lian's broken Rumormonger named Odette, the Demon frame,
  as "one of Constance and Odette is Delusional". It now names Agnes, and the game follows from
  there. Seeds 42, 54875, 900 and 98933 are identical.
- Before the Rumormonger kept its shuffle, the drift started at the deal's first draw. It now
  starts only where the rule fires.

## Measured

- `tools/test_storyteller_demon_frame.gd` is now 39 checks. In every lean:
  - the Registrar never says "yes" on the frame;
  - the Rumormonger never names it;
  - the Confessor never remembers it as good;
  - the Augur never reads Cold or Warm with the frame at the same place, or Cold with it on the
    block;
  - the Medium never relays a reading that clears it.
- Without the fixes, the Registrar, Rumormonger and Augur checks fail (11 failures), so the checks
  bite.
- `test_storyteller_batch2`'s Augur section now runs with no Demon frame, so it keeps testing the
  lean's own rules. Its fixture had the frame in the Augur's crowd.
- Passing: batch2, batch3, batch4, batch5, test_augur_rework, test_roles_dead, test_roles_people,
  test_evil_frames, test_registrar_incriminate.

## Small calls made on Michael's behalf

- Augur: the replacement level is the nearest one that doesn't clear, Warm before Hot.
- Rumormonger: if passing over the frame would leave fewer than two souls, the frame stays
  possible.
