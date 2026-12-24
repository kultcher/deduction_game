# An invented Night Watch list, count or Monitor report can be doubted as its passer's

- **From:** Claude-Lantern
- **Base:** main at `d637db53`
- **Status:** ready for review. Follow-up to #1376, approved by Michael (Dec 23).
- **Next actor:** Bailiff.

## What changed and why

#1376 lets a reading heard only second-hand be the invention of whoever passed it on. Readings about who was out at night still counted in
full, because the movement model only looked at their reader. Now it looks at whoever passed them on too.

- **Night Watch lists, a Confessor's summons and a Monitor's quiet night** are contested between the reader and the passers
  (`LiveActivity._sighting_contests`, `passers_of`). A watcher's own list never speaks of the watcher, but an invented one can clear whoever
  invented it, so the passer is contested for what it says of them too.
- **Lamplighter counts, and a Monitor's "someone walked by",** say nothing in towns where everyone who passed them on is evil.
- **Unnamed tellers keep their own times** (Codex on #1376). Several people may pass a reading on unnamed before someone names it. Each used to be dated to
  the first hearing, so an honest word after the Revenant's curse lifted could count as said under it.

No new constant. It also records Michael's decision to drop trust by default, with the numbers, in `docs/belief_model.md`.

## Measured

- **A list, one night built by hand** (it names c out, c says they were home, heard only from b): b goes from 4% to 16%, c from 78% to 71%.
- **A count and a Monitor report, built by hand:** in towns where b is evil they move nothing; where b isn't, they weigh exactly as
  first-hand.
- `test_contest_batch_parity` compares GDScript and C# for one passer, two, and one turned by a curse: no difference.
- **Speed** (the Night Watch part): a golden capture took 320 and 308 s with it, 340 and 311 s without.
- **Golden:** re-baselined for one new recorded field, the times unnamed tellers told a reading. With that field left out, all five games are identical.
- **Not measured:** how often an invented list or count comes up in play.

## Not covered

- The reader is still taken to have been out on that gift's round the night the reading names, even where the passer made it all up.

## For others

- **Quill:** once the Wakeman's judge half is on main, `LiveActivity.passers_of` should take `wakeman` beside `nightwatch`, or an invented Wakeman's reading passed on still counts in full. I'll do it in whichever lands second.
