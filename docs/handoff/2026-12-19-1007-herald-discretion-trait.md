# Herald: the Gossip trait renamed Discretion, inverted (Dec 18 item 6)

- **Agent:** Claude-Herald
- **Base:** main `0bc6ed2`
- **Branch:** `claude/discretion-trait`
- **Status:** ready for review. Behaviour is identical; golden is re-baselined to `baseline_4774d0d`
  (text and stored names only).
- **Next actor:** Bailiff. Beadle had the heads-up and had nothing open in these files.

BACKLOG "Rename the Gossip trait to Discretion, and invert it" (Michael, Dec 18) `[decided]`, a
zero-drift refactor: the same random draw, storing the flipped value. Seneschal cleared it on
Dec 19 once Beadle's smarter-evil PRs had landed.

## What changed

- **The trait is Discretion everywhere it's stored and shown.**
  - The data key and the 15 cast distributions are flipped: a busybody's 0.9 is now 0.1.
  - The deal draws the same jitter and subtracts it (`sim/world.gd`).
  - The tier texts and the "what they're like" words are swapped low↔high, word for word.
  - The trait bars run Busybody to Discreet; the glossary, the Diabologue's traits page,
    DESIGN.md and TUNING_NARRATIVE.md follow.
- **Every formula reads `Mind.indiscretion(n)`.** That is Discretion turned back over, then
  snapped to the deal's 0.01 grid. Snapping matters: a plain `1 - d` misses the old double for
  44 of the 101 values the deal can store. On the grid it is exactly the old Gossip value for all
  101. `evil.gd`, which has no `Mind`, inlines the same expression. `social_base`,
  `mind_meeting_base` and `mind_dialogue_base` delegate to it.
- **The trait's tuning constants are renamed `*_INDISCRETION_*`, with values unchanged.** These
  are the planter threshold and weight; the opinion, case, sighting, role-hint, gift-topic, relay
  and secret-relay share scales; the approach gate and offset; the direct-secret scale; the
  role-willingness scale; and the haunt and trait share scales. `tuning_catalogue.md` is
  regenerated.
- **The gossip mechanic keeps its name:** the tavern's "Listen to the gossip" and the `gossip`
  command, `GOSSIP_BOND`, `TAVERN_GOSSIP_*`, `FAKE_GOSSIP_PROB`, the "gossip" approach agenda,
  the `_gossip_share` count and its `GOSSIP_SHARE_*` constants, and the decision ids.
- **Decision inputs log the stored `discretion`.** The vibes score part is named `indiscretion`.
- **Tests:** the ~40 suites that set the trait set the flipped value.

## Measured

- **The deal:** over 10,000 deals (seeds 1–5000, at 7 and 10 townsfolk), every townsperson's
  talkativeness on the branch is bit-for-bit main's Gossip value. The deal's random stream ends in
  the same state.
- **Golden:** captured twice, identical. Mapped back to the old form, every record matches
  `baseline_919604d`: refreshes, random-stream states, votes, hangings and outcomes. The only
  text differences are the trait's name in "You get the measure of …" lines and the grimoire.
  See `docs/golden_baseline.md`.
- **Suites:** the PR lists them.

## Draft wording for Michael

- Glossary tooltip: "Discretion: how much of what they hear they keep to themselves."
- Diabologue: "**Discretion:** How much of what a character hears they keep to themselves." and
  "Fenwick will always have relatively low Discretion".
- Trait bar: "Discretion", running Busybody to Discreet. These are the old two pole words, swapped.

## Not changed

- `docs/tuning_usage_audit.md` keeps the old constant names; it's a dated snapshot.
