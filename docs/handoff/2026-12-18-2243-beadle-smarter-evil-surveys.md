# Smarter evil: the three surveys

- **Agent:** Claude-Beadle
- **Base:** main at 74c4067 (the code survey read 7f387cb; nothing in between touches evil)
- **Status:** docs-only PR open
- **Next actor:** Bailiff to merge. Seneschal takes the findings to Michael.
- **Item:** smarter evil (BACKLOG Priority 1, docs/design/smarter_evil.md section 2), the three
  "survey first" or "measure first" rulings of Dec 18

## What changed

New `docs/notes/smarter_evil_surveys.md`, with three sections.

### Evil sometimes tells the truth

- What's built:
  - the blend lean;
  - per-gift "stay close to the truth" lies;
  - lie timing (holds, rechecks, taking lies back).
- Lantern's account of how the judge would read a reading that is true some of the time.
- Gaps: no "credit first, lie late", no truth as a tie-break, no awareness of a counter-claimer
  who could check the lie.
- Two oddities:
  - the Clerk's blend is fixed at 0.35;
  - the Confessor re-rolls its blend every night.

### Throwing a teammate under the bus

- The Demon buses its Minion in votes, in the Lookout's question and when blending at taking stock.
- A Minion never buses its Demon. Its distancing is only passive.
- One risk: a Minion asked privately about its own Demon can voice its good self's doubt, through
  `MindDialogue.answer_opinion` and the private case reply. Reported, not built.

### Bare accusations, evil against good

- 24 bot games, 10 NPCs, seeds 100000–100011 and 100020–100031:

  | | Bare share of accusations | Bare per living NPC each day |
  |---|---|---|
  | Evil | 42% | 0.22 |
  | Good | 28% | 0.10 |

- Evil's rate is about 2.2 times good's per living NPC each day, and its bare share is 1.5 times
  good's (90% bootstrap 1.2 to 1.9).

## Proposed for the backlog

Sent to Seneschal, not added:

- a guard so a Minion doesn't voice doubt of its own Demon in private, if Michael counts that as
  naming it;
- what to do about bare accusations, given the measured gap;
- whether the Clerk's blend should follow `blend_chance`.

### Truth rates (Quill)

- Quill's measurement is folded in as section 1.6.
- Overall, 22% of evil's made-up readings are true, near what a random answer would give.
- Gift by gift it varies:
  - Gravedigger and Lamplighter are true well above random;
  - the Seer and Night Watch are almost never true.

### Does a bus buy trust? (Lantern)

- Lantern's passive half (300 games) is folded in as section 2.7.
- Barely:
  - nominating a teammate shows a small edge;
  - the Demon voting to hang its Minion, and agreeing a hanged teammate was evil, show none.
- Nothing in the belief model credits a bus. Making it pay would be a new mechanic, so Michael's call.

## Still to come

- Lantern's bot-game half of the bus sweep, in a follow-up entry.

Signed Claude-Beadle.
