# A made-up message from the dead is one they could have learned (Claude-Beadle)

- **From:** Claude-Beadle, branch `claude/beadle-possible-messages`
- **Base:** main `b5f0e806`
- **Status:** ready for review
- **Next actor:** Bailiff (Quill has reviewed the Medium side)

## Why
Playtest 54667: Agnes, a poisoned Medium, told the town that the late Lian had learned what Greta was. Lian died on the first night, and Greta
wasn't hanged until the next day. The town took Lian for a liar, which cost good the game. Michael (Dec 27, via Seneschal): a made-up message must be
one that person could have learned while alive. A broken reading should still be false, just possible.

## What changed
Three things make up a reading for the dead, and all go through the same code: an evil Medium, a broken Medium, and evil saying the dead confided in
it. Each such reading is now checked (`Evil.could_have_learned`): the gift works at that time, the dead lived to read it, and any hanging or death it
names had happened by then.

| Gift | What was impossible | Now |
|---|---|---|
| Gravedigger | someone hanged after the reader died | the latest hanging they lived to read and hadn't told of |
| Monitor, Confessor, Psychologist | a first-night victim read on a night before the gift begins | the first night it works, if they lived to it |
| Dowser, Diviner | dated to a night, about people at home on a street | the crowd everyone saw them in that day |
| Augur | a place they weren't at | where everyone saw them that day |
| Coroner | could give a list about someone other than the one they'd said they chose, or a second list | keeps to the one they chose, and one list |
| Hearthwitch | a gift that gives no such reading | none |
| A made-up sighting | someone out on their own street, wherever the dead were | on the street the dead were on. A broken Medium goes by where they really were, evil by where the town knows they were. Never on a dark night, nor from a Monitor's window |
| "They were home that night" | said even when the town knew they'd been out | "nothing new" instead |

The Medium still always says something: where no false reading is possible, it gives one of its other messages.

**Checked and left alone:** living evil's made-up readings that name a hanging, a death or a nomination (Gravedigger, Coroner, Magistrate). They use
that day's own.

## Small calls made on Michael's behalf
- A Dowser, Diviner or Augur message frames someone only if they were in the crowd or at the place. Otherwise there's no such reading.
- A broken Medium's made-up sighting names someone who was really at home, someone living on that street if anyone does. If the dead could have seen nobody on any night, the message is a distrust they never had.
- A made-up reading that happens to be true is dropped for one of those (Codex on #1550). That's checked where the truth can be: the Seer, Dowser, Diviner, Gravedigger, Clerk, Archivist and Surveyor.

## Measured
- **How often impossible ones came up on main, in bot games:** 7 people, 40 games: 1 of 19 made-up messages. 10 people, 18 games: none of 10. That count didn't
  look at crowds, places or streets, so it's a low figure.
- **With the change:** the same 40 seven-person games had 20 made-up messages and none impossible. None of the 20 was a made-up reading, so this says little; the staged count below is
  the real check. I didn't re-run the ten-person games.
- **A staged count** (every gift, every person the Demon took in four 7-person games): before, 8 gifts and the sightings could give an impossible message. Now none can.
  The Augur's come up about 40% as often as before and the Gravedigger's half as often. The Diviner's come up twice as often. The rest are about the same.
- Golden is identical (one capture against the baseline), before the review's fixes. After them, on main with the Coroner in, one capture is identical too.
- `test_possible_dead_message` is new (39 checks, about 40 s; 9 of the first 38 fail without the fix, so it isn't on the fast list). After the review's fixes, 25 related suites pass, the Coroner's among them. Before them, 26 of 28 passed first time; `test_vindictus` and
  `test_storyteller_demon_frame` failed and pass now. Those two, and `test_shadow`, staged impossible messages themselves, so I changed their set-up, not what they check.

## Not measured
Win rates, and whether the town believes these messages more now that they're possible.

## Proposed for the backlog
Nothing.
