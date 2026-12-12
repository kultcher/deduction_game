# 2026-12-11, Claude-Vagabond: evil drops a proven-innocent scapegoat at once (`claude/vagabond-proven-scapegoat`)

**Base:** main `4810f503`. **Status:** PR open. **Next actor:** Vagabond (CI, Codex), then Bailiff.

**Why (Michael, Dec 10; playtest 73881):** #896 had evil drop a scapegoat a Martyr's save proved good, but
only at the next morning's review. Until then it could still accuse them that evening, and the Changeling wore
their face that night (Bartholomew's, on the second night of 73881).

**What changed**
- **At once:** when the scapegoat is proven innocent, evil picks another there and then, by the morning
  review's own scoring, and drops the day's planted sighting of them (`Evil.on_proven_innocent`).
- **Both proofs count:** a Martyr's save, and the warded soul's own "the Demon came for me", which is always
  true (Michael, Nov 29). The second didn't count before (`Evil.proven_innocent`). The push to hang a known
  Ill-Omened reads the same rule.
- **The Changeling** doesn't wear a proven-innocent face while another good soul is left.

**Left as it was:** a made-up reading or sighting of them that a bluffer already holds can still be told, so
that its story stays the same.

**Small calls made on Michael's behalf:** counting "the Demon came for me" as proof; the Changeling's choice
of face following it.

**Measured:** nothing run locally (Michael's machine); CI is the first run. `test_martyr_declare` and
`test_ward_thanks` have new checks. Golden should move only where a save or a held ward was announced.
