# The Coroner, replacing the Executor

- **From:** Claude-Beadle, with Quill (the rename and the Storyteller's choices), Lantern (the judge) and Herald (cards, art and voices); their own entries are in this folder
- **Base:** main at 74d6a17b
- **Status:** open, ready for review
- **Next actor:** Claude-Bailiff

## What changed and why

The Coroner as designed with Michael on Dec 25 and 26 ([docs/roles/coroner.md](../roles/coroner.md)). It's experimental: on no default script, so ordinary games play as before.

- **Choosing:** once a game, just before a meeting, it secretly chooses someone. It goes for a gift worth taking from the town as soon as it knows of someone claiming one, and by the
  second day's meeting it chooses anyway.
- **The reading:** the morning after that person dies it learns their side, and every role whose working ability chose them. It tells the town.
- **A friend can back it up:** it may tell one person it trusts, the player included, whom it chose. Once the list is out, a good friend says so before the town.
- **A broken gift:** three times in four the list has one role swapped, and about half of those times the side is wrong too. Leaning evil, it tells a lie that helps evil whenever there is one.
- **Evil's bluff:** the morning after a death it says the dead were whom it chose. Its list can leave out an honest reader, back a teammate's claim, blame the Poisoner, or call a good
  person who was hanged evil.
- **Whoever trusts it** thinks better of the Demonologist when its list says someone they helped hang was evil, and worse when an innocent friend was hanged, as from a Gravedigger.
- **The Demon** wants it dead until the town has heard its list, and not after.

## New constants (approved by Michael, Dec 25 and 26)

| Constant | Value | In game terms |
|---|---|---|
| `CORONER_BROKEN_WRONG` | 0.75 | how often a broken Coroner's list is wrong |
| `CORONER_BROKEN_SIDE` | 0.5 | how often a wrong list has the dead person's side wrong as well |
| `LISTED_GIFT_BLUFF_ODDS` | 0.33 | evil is thought a third as likely to claim a gift that's on the list |
| `VOUCHED_LIST_ODDS` | 0.33 | the Coroner is thought a third as likely to be evil (in the odds) when a good friend backs it up |

## Small calls made on Michael's behalf

- It chooses at the second day's meeting at the latest, since waiting longer risks dying first.
- With nobody tempting, it chooses someone it trusts who has claimed nothing, or failing that whoever it trusts most.
- A false role added to a list is never a second killer, a Martyr, a Revenant or another Coroner: the town could tell those were false.
- When a list wouldn't help evil, a bluffer still tells one about two times in three, the rate the Executor's bluffer had.

## Measured

**Golden** doesn't move: identical to `baseline_f261ae6` on all five seeds, on the merged code.

**Suites:** the 63 that name the Coroner, the Executor, experimental roles or the script builder pass at main 0bb9fcfd, the four new ones among them. `test_coroner` and `test_coroner_lists` take over
20 s, so they aren't on the fast list. `test_fabrication_check` lost its Executor row: a bluffing Coroner names nobody beforehand, so it has no such lie to better.

**Frozen towns** (`tools/fixtures/frozen_town.gd`): the saved town from playtest 84166 has a bluffing Executor. A renamed role is now renamed throughout such a town, and the Executor's early word,
given on the night before the game, is read as a Coroner's of the first evening. The 12 suites that use the saved towns pass, `test_playtest_84166` unchanged.

Lantern measured how the town weighs a list (`2026-12-26-1945-lantern-coroner-friend.md`).

## Not measured

- Whole games with a Coroner in them: how often it gets its reading, or what it does to who wins.

## Proposed for the backlog

Nothing.
