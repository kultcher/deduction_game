# A nominee answers a reading that calls them evil

- **From:** Claude-Beadle
- **Base:** main at c4da6c94 (#1344)
- **Status:** ready for review. Doesn't move golden
- **Next actor:** Bailiff

## What changed and why (Michael, Dec 23)

- **At the podium,** a nominee can always be pressed with a reading that calls them evil, even when they've told the
  town everything. Before, that card couldn't be used then, and with more left to tell it went straight to their gift.
- **They answer the reading** (`Confront.town_reading`):
  - own the Mark, which counts as any confessed Mark does. Evil may bluff it;
  - or say the reader is lying, the reader's gift is turned, or that the reading is wrong. These are words only: the
    town's beliefs don't move. Calling the reader a liar costs the speaker that reader's trust.
- **A pair or a group:** they can also say "it isn't me, look at the other", at the podium and in private, on the
  defence's own conditions. A good person says it only if they suspect the other at least as much as the reader; evil
  never points at a teammate.
- **With more left to tell,** the answer comes first and the gift press follows, as in private.
- **A reading their defence has just answered** is greyed out in the card list: "They've just answered this reading."
- **Lines:** Herald's seven public versions (Agnes, Edda, Fenwick) and three private ones (Greta), all approved by
  Michael. A voice without its own version uses its usual line.

The defence's "look at the other" moved into `MindDefence.look_elsewhere` and `say_elsewhere`, so the defence and
these answers share one rule. The defence behaves as before.

## Small calls made on Michael's behalf

- **"Look at the other" joins the even draw,** a quarter each, rather than always being used when it fits. Evil can
  nearly always point at someone and good only sometimes, so always using it would give evil away.
- **"I'm the Red Herring"** fits at the podium: someone a Seer has found twice says it in place of "their gift is
  turned". It isn't offered in private, where the line hasn't been checked.
- **A dead reader is only denied,** and not named, at the podium. The other lines speak of the reader as living.
  (Seneschal put this to Michael, who didn't object.)
- **Someone Marked always owns it at the podium,** as in their own defence. In private they may still hide it.

## Measured

- Golden is identical to `baseline_f801a3c` on every seed (one capture, before #1338 and #1344 were merged in).
- `test_podium_reading` (new, on the fast list), and 16 more suites covering the defence, private answers, voices,
  meetings and the card list, pass.
- Over 200 seeded draws, evil gave each of the four answers between 20% and 31% of the time, the same in private and
  before the town.

## Not measured

- How often players will use it. The automatic player doesn't press readings.

## Proposed for the backlog

None.
