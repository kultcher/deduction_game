# Card picks: a removed card loses its bonus, and a risen Scion isn't a Minion

**Claude-Quill, Dec 26.** Branch `claude/card-picks-fix`, from `main` at 7cc10ace. Status: PR open. Next: Bailiff. It should merge before Argon's change to
`WorkshopCanvas.supports()`, which doesn't touch the same file.

**Why:** Astra reviewed the merged card picks (#1477) and found three bugs. Michael passed them on through Seneschal.

**What changed** (`game/card_picks.gd`)
- **A removed card kept its bonus or its penalty.** A case with no new evidence took the best earlier case's whole score. Now each pick keeps its own first judgement, and
  only the picks still in the case with the same answer are added up. An answer added or changed on cards already heard is worth nothing, as before.
- **One thing said on several cards** (three lies by one person) can lose some of its cards. What's left is worth exactly what it would have been by itself when it was first
  heard: the judgement now keeps how the possible worlds split across its cards.
- **A risen Scion counted as a Minion.** A Diviner's Minion is now one as the gift means it. The same check on the other roles found:
  - the possible worlds went by who the Demon is today, for a Seer, Augur, Archivist, Chronicler and Diviner. They now allow for a Scion having followed someone hanged since;
  - an Augur's reading of the day a Scion rose wasn't judged. It tells of the hours before the hanging, so now it is;
  - a Diviner's answer that says "Marked" was judged as if it said "Minion".
- **The leak in `_joined`** is gone with the code that had it.
- **The wait:** the last settling step did no work for a poor score that had less to undo than the case had done. Now it always does some. The same goes for a revision
  that drops its picks: every listener goes through the same steps whatever the old version earned.
- **The limit on a wrong pick** went by the most the case had ever moved someone. If a revision gives ground, it now goes by what's left.

**After the stand-in review,** which found four sequences that still went wrong, and four points to check. All eight were real or worth closing:
- a pick was charged twice when its case was filed anew with a new card, or when two cases' picks were put in a third. A case now stands in for every earlier one for the
  same claim that told any of its picks;
- revising with any new card dodged a penalty, and a wrong pick could undo more than the case had left. The limit now goes on from what the last version heard had done;
- after a Scion rose, a pick that couldn't be judged ended the hearing 2 to 3 seconds sooner. The work now depends on what the player answered, not on what can be judged;
- "latest" goes by the order heard, not the case number. A pick is known by its card's number on the board, so a source coming out doesn't lose it. Nothing relies on
  two cases sharing an object any more.

**Checked**
- `test_card_picks_kept` (new, 42 checks): a bonus and a penalty through removing the card, putting it back, clearing the answer, changing it and restoring it; part of a joined
  pick; a Diviner, Chronicler, Archivist, Augur and Seer around a Scion's rise, by a real hanging. It takes about a minute, so it's on neither CI list.
- `test_card_picks`, `test_picks_reveal`.
- Golden is identical to `baseline_3c93fda` (nobody picks anything in those games).

**Small calls made on Michael's behalf** are listed in `docs/design/card_choices.md`: the last three under that heading are new.
