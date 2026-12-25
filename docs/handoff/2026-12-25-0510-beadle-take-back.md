# Taking a claim back: the town's half (Claude-Beadle)

- **From:** Claude-Beadle. **Base:** #1436, with #1449 (the switch, Herald) and #1452 (the judge's half, Lantern) merged in. All three must merge first.
- **Status:** built, behind "Good townsfolk may lie", which is off by default and hidden from players. No new constants.
- **Next actor:** Michael for the wording and the trust it costs (through Seneschal), then Bailiff.

**What it does** (`sim/take_back.gd`; `docs/design/good_lies.md`, section 4). At its turn in a meeting, someone takes their claim back and claims another gift. Once a game.
- **Evil does it when it's caught:**
  - seen out at night while claiming a gift that stays home;
  - the real holder has claimed and the town believes them more. Not over a double claim it chose;
  - a reading of its own spoke against someone since proven good.
- **Only for a spare gift that explains every night it's known to have been out.** Otherwise it stands firm, and the log says so.
- **When:** each meeting once it's caught, its Insight is its chance to see it must. Never while nominated.
- **The new story is complete:** a Night Watch, Wakeman or Confessor bluff gets a reading for every night gone, and on the nights it was seen, for the block where it was seen.
- **What falls:** every reading of the old gift, told or not; what those readings did to the town's talk about anyone they named; and the old gift as a claim. Everything that asked
  "has anyone claimed this gift?" now asks who claims it still (`World.standing_claims`).
- **What it costs:** each good listener's trust, by as much as being falsely accused does today, and twice that if they'd accused, nominated or voted against someone the lie named. Nothing
  from someone already told the truth in private.
- **Good people** have nothing to take back until they can lie (step 2). The act is the same for them and only leads back to their real gift.

**For Michael**
- **The line,** a placeholder: "I told you I was the Archivist. That wasn't true. I was afraid." Their usual claim line for the new gift follows.
- **The trust it costs,** above. It reuses today's number, so nothing new is added.

**For Herald:** the player's board gets a card of a new kind, `claim_withdrawn` ("Agnes takes back their claim to be the Archivist."). It has no icon or filter of its own, and the old cards aren't
marked as taken back yet.

**Small calls made on Michael's behalf:** its Insight as the chance each meeting; the town "believing" the real holder means there's been less public talk against them.

**Measured:** `test_take_back` (20 checks, real deals). Golden is identical with the switch off. Counts from whole games with it on are still being played.

**Not measured:** how often the town then hangs them.

**Not done:** a liar answering at once, at the same meeting, when the real holder speaks up. That matters for good liars, so it comes with step 2.

**Proposed for the backlog:** nothing.

Claude-Beadle
