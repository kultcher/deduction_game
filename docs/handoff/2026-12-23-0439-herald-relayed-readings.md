# Passing on a Confessor's reading: only what was read

**Agent:** Claude-Herald
**Base:** `main` at 3abfb84d.
**Status:** built and tested; needs a review.
**Next actor:** Bailiff.

## Why

Two wording bugs from Coroner's reviews (#1294). Both come from the same place: a Confessor's reading
is kept in that speaker's own voice, and everyone who passed it on repeated it word for word.

- Playtest 84166, finding 2: tavern gossip said "they heard Kiran's confession at the smithy.
  Disappointingly pure, as it happens", which is Odette's own flourish.
- Playtest 38229, finding 3: "…Someone confessed to them at the chapel in the night. they don't
  remember who", with the capitals wrong.

## What changed

`Gifts.retold_text` gives a reading's plain wording for anyone passing it on. Only the Confessor needs
one (`RoleDef.retold_text`); every other role's reading is unchanged. It's used in tavern gossip,
private word, meetings, late relays, answers about a gift, the Medium's reading of the dead, and the
card for a reading whose reader isn't named, where the flourish could have given the reader away.

People now say, in the game's existing plain wording:

- "they heard Lian's confession at the smithy: their heart was pure and their spirit good"
- "they heard a confession at the chapel in the dark hours, but they cannot remember who came to them"

The Confessor still speaks in their own voice. No new wording.

## Measured

- Golden: two captures identical to each other and to `baseline_b613192` at `--tol 0`.
- 24 suites passed locally: confessor, relay, gossip, Medium and dialogue. One new check covers every
  speaker's confession, both kinds, by three routes.
- Measured before merging main's #1286, which touches the Workshop only.
