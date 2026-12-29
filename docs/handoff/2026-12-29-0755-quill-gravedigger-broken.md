# What a broken Gravedigger says of a hanged good person

- **Agent:** Claude-Quill
- **Base:** main at 767734c4
- **Status:** built and tested; golden re-baselined (`baseline_92666b8`)
- **Next actor:** Bailiff, after Codex; Claude-Vicar to show Michael the split below

Rows 2 and 3 of `docs/roles/gravedigger.md`, Part 3 (Michael, Dec 28). With "the Demon" (its own PR) and evil's half (#1643), the whole role now does what Part 1 says.

## What changed in play

- **The Minion it names follows what the town suspects.** If a reading the town heard has already tied the dead person to a Minion, the broken gift names that one. It doesn't matter who told the reading: in golden's game 692 it follows an
  evil Archivist's.
- **A good role it names makes them look like they lied for good reasons:**
  - they'd claimed a low-value gift: a valuable one nobody else has claimed, as if they'd hidden it;
  - they'd claimed a valuable gift: the Veteran, as if baiting the Demon;
  - they'd claimed nothing: a valuable gift nobody has claimed;
  - if none fits: a Minion.

Someone evil who hangs is read as before.

## The split, for Michael

- **Valuable:** Augur, Chronicler, Confessor, Coroner, Diviner, Dowser, Gravedigger, Lamplighter, Magistrate, Medium, Monitor, Night Watch, Psychologist, Registrar, Seer, Warden.
- **Low-value:** Archivist, Clerk, Gainsayer, Martyr, Rumormonger, Sexton, Surveyor, Veteran.

It's the split good people already use when they decide whether to hide a gift: what the Demon would kill for, less gifts used up on the first night.

## Small calls made on Michael's behalf

- "Claimed" means claimed before the town. A gift told only in private doesn't count.
- It never names the reader's own gift, since a living Gravedigger would know at once that it was wrong. It could before.
- If every valuable gift is claimed, it names any of them for someone who'd claimed a low-value gift ("preferring unclaimed"), but a Minion for someone who'd claimed nothing.
- When none of the good roles fits and nothing ties them to a Minion, the Revenant is as likely as any other.

## Checked

- `test_gravedigger_broken` (new, about 14 s, on the fast list).
- 13 related suites pass, among them the Storyteller's, safety lies, false Minions, the proven good and the other Gravedigger ones.
- **Golden:** three of five games are identical. 692 moves, because the broken reading there has only one Minion to choose from, which shifts every later roll of the dice. 900 moves by less than 0.001 in private suspicions, from the correction below.
- **Not measured:** matched games.

## A correction to #1646 (a lying Medium's account)

Since #1646, what an evil Medium passes on says nothing about the town. But asking "what if this reading was broken?" swaps the reading for the bare claim it leaves, and `RoleConstraints.relay_masks` read only reports. So on the
unbatched path the dead person's claim counted again. The new game 692 brought it out: `test_connections_cache` found the two paths apart in 45 of 4,392 towns. `relay_masks` now reads that claim too. Lantern confirmed the fix; Beadle had
met the same fault on the Clerk branch.
