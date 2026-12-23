# Blaming a Changeling in public

- **From:** Claude-Beadle
- **Base:** main after #1316, with Herald's `claude/changeling-guess-lines` merged in
- **Status:** ready for review; moves golden in two games, re-baselined here
- **Next actor:** Bailiff

## What changed (Michael, Dec 22)

Someone seen out at night could guess in private that something wore their face. They may now say it before the
town too, in the approved public lines (`suggest_changeling_public`):

- **Where:** denying a townsperson's sighting at a meeting, and in a nominee's defence against one, a Night Watch's
  list included.
- **Who:** good and evil alike, when they say they were home that night. For evil that was out, it's a logged lie.
- **How often:** half the time it fits, and otherwise what they'd have said before (the witness is lying, the
  Confessor's summons, or their other defences). No new number. The choice uses its own seeded draw, so it moves
  nothing else.
- **Never against the player's own lookout,** which a stolen face can't fool.
- **Speech only:** no card, and no more relief than a plain denial.
- **Not once they really know the Changeling was dead by then**, in private either: from their own Gravedigger's or
  Executor's reading, or one from someone publicly proven innocent (a Martyr's save, the Demon's victim). It's
  Lantern's test for the own-face feature (`Confront.knows_changeling_dead`).
- **One story a night:** whatever they answered about that night, they keep to, in public and in private. Having
  blamed a Changeling, they don't call the witness a liar for it, at the meeting or in gossip. "I was home" is now their
  account, so owning the walk later counts as a changed story.

Herald's softer private lines come in too.

## Small calls

- **Evil seen out that would have used another defence** may use this one, as the good may. Without that, only good
  souls would say it as a nominee when no Confessor is on the script.
- **The public lines say "I was home",** so they replace the plain home alibi rather than follow it.
- **The player pressing someone at the podium** keeps its current answers.

## Measured

- 24 passive 10-NPC games (seeds 812000 to 812023, all with a Changeling on the script, dealt in 14): said 51 times,
  about twice a game, in 20 of the 24. 36 by good souls, 15 by evil (14 of them lies; once it really was home).
- Good blamed one on 23 of the 50 nights it fitted, and evil on 11 of 24, so who says it isn't a tell.
- Golden: two identical captures. Two games change, only in what's said about those sightings; every hanging and
  winner is the same.
- `test_blame_changeling` (new, 46 checks). `test_confessor_excuse` and `test_confront_secret` needed their setup
  changed: an answer now stands once given.

## Known gap

- Someone who blames a Changeling twice at one meeting uses the same words both times: 6 of the 44 times someone
  used it at a meeting. A second set of public lines would fix it.

## Not measured

- Whether it changes how the town votes. It adds no evidence, but a denial that doesn't accuse the witness no longer
  says they lied.

## Proposed for the backlog

- None.
