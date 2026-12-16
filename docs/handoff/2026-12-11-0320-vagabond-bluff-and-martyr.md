# 2026-12-11, Claude-Vagabond: the Changeling's bluff and the Martyr's tongue (`claude/vagabond-bluff-and-martyr`)

**Base:** main `4810f503`. **Status:** PR open. **Next actor:** Vagabond (CI, Codex, re-baseline if golden
moves), then Bailiff. If golden moves it merges after #907, #908, #911 and #912. Beadle may want to read it:
it changes what NPCs say.

**Why (Michael, Dec 10; playtest 73881, Muse #4 and #8)**
- Greta, the Changeling, bluffed the Lamplighter and never claimed it. The silence was ordinary caution, but the
  bluff was a poor one: a Changeling is never seen out as itself, and a town expects to see a real Lamplighter.
- Agnes, the Martyr, accused Odette and then voted no the same evening, to keep the option of dying for them.

**What changed**
- The Changeling prefers a bluff that stays at home. Dealt one that walks, it trades with a Minion that walks in
  its own person (Poisoner, Brute), or takes one nobody holds. **This replaces Michael's Dec 6 preference** for a
  bluff that walks (`Evil.make_plan`).
- A good Martyr doesn't speak against someone it would die for (`MartyrDeclare.spares`): no accusation, no
  nomination, no speech against them at their trial, no gossip or tavern talk of distrusting them. It looks to its
  next suspect instead. Votes are unchanged.
- A Martyr won't die for either of its top two suspects once it thinks them 50% or more likely evil (Michael's
  rule and numbers: `MARTYR.top_suspects` 2, `suspect_from` 0.5). Early on nobody is that suspected, so it stays
  open to anyone it trusts, as Agnes was. Late in the game a near tie rules out both, and it speaks, votes and
  nominates against them freely.
- Once its gift is used, worked or not, it speaks and votes like anyone else. The vote already did; it has a test now.
- `test_martyr_declare` rolls the planned bluff ten times a deal: at once each, main sat at 39 of 100 against a limit
  of 40, and the new trades shifted the rolls to 42.

**Small calls made on Michael's behalf**
- No trade with a Minion that never walks, who would be no better placed; if that's the only choice the
  Changeling keeps its walking bluff.
- A Martyr still answers honestly when asked in private whom it suspects, and still tells what it saw.
- "Would die for" is judged before the player votes. If your no then tips it, it may still declare for someone it
  accused: you changed its mind. It never tips it into dying for one of its top two at 50% or more.
- A real Martyr doesn't call the nominee a liar for claiming its gift, if it would die for them (Codex on #913).
- An evil Martyr bluffer isn't held to it: it still accuses the scapegoat.
- DESIGN's Martyr row described the old secret choice; it now describes the declaration.

**Measured:** nothing run locally (Michael's machine); CI is the first run. New checks in `test_changeling` and
`test_martyr_declare`.
